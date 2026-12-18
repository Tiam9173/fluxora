import 'dart:async';
import 'dart:collection';
import 'dart:convert';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

/// Models the native 50-worker delay batch without opening sockets or a core.
class _QueuedCore extends ClashHandlerInterface {
  final _queue = Queue<Action>();
  final budgetsMs = <int>[];
  int active = 0;
  int peak = 0;
  int dispatched = 0;
  int? timeoutMilliseconds;

  @override
  void sendMessage(String message) {
    final action = Action.fromJson(jsonDecode(message));
    if (action.method != ActionMethod.asyncTestDelay) {
      scheduleMicrotask(
        () => handleResult(
          ActionResult(id: action.id, method: action.method, data: true),
        ),
      );
      return;
    }
    dispatched++;
    final data = jsonDecode(action.data as String) as Map<String, dynamic>;
    budgetsMs.add(data['timeout'] as int);
    timeoutMilliseconds = data['timeout'] as int;
    if ((data['proxy-name'] as String).startsWith('silent-')) {
      return;
    }
    _queue.add(action);
    _drain();
  }

  void _drain() {
    while (active < 50 && _queue.isNotEmpty) {
      final action = _queue.removeFirst();
      active++;
      if (active > peak) peak = active;
      Timer(const Duration(seconds: 4), () {
        active--;
        final data = jsonDecode(action.data as String);
        handleResult(
          ActionResult(
            id: action.id,
            method: action.method,
            data: jsonEncode(
              Delay(
                name: data['proxy-name'],
                url: data['test-url'],
                value: 4000,
              ),
            ),
          ),
        );
        _drain();
      });
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SlowTransportCore extends ClashHandlerInterface {
  _SlowTransportCore({this.sendDelay = const Duration(seconds: 9)});
  final Duration sendDelay;

  @override
  Future<void> sendMessage(String message) async {
    final action = Action.fromJson(jsonDecode(message));
    if (action.method != ActionMethod.asyncTestDelay) return;
    await Future<void>.delayed(sendDelay);
    final params = jsonDecode(action.data as String) as Map<String, dynamic>;
    Timer(const Duration(seconds: 4), () {
      handleResult(
        ActionResult(
          id: action.id,
          method: action.method,
          data: jsonEncode(
            Delay(
              name: params['proxy-name'] as String,
              url: params['test-url'] as String,
              value: 123,
            ),
          ),
        ),
      );
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FailedTransportCore extends ClashHandlerInterface {
  @override
  Future<void> sendMessage(String message) async {
    throw StateError('transport unavailable');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PendingTransportCore extends ClashHandlerInterface {
  final sending = Completer<void>();

  @override
  Future<void> sendMessage(String message) => sending.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ResponseCore extends ClashHandlerInterface {
  _ResponseCore(this.response);
  final Delay response;

  @override
  void sendMessage(String message) {
    final action = Action.fromJson(jsonDecode(message));
    scheduleMicrotask(
      () => handleResult(
        ActionResult(
          id: action.id,
          method: action.method,
          data: jsonEncode(response),
        ),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BatchDispatchCore extends ClashHandlerInterface {
  final actions = <Action>[];
  bool respondToBatch = true;
  bool failBatchSend = false;

  @override
  void sendMessage(String message) {
    final action = Action.fromJson(jsonDecode(message));
    actions.add(action);
    if (action.method == ActionMethod.asyncTestDelays) {
      if (failBatchSend) throw StateError('batch transport unavailable');
      if (respondToBatch) {
        final params =
            jsonDecode(action.data as String) as Map<String, dynamic>;
        final targets = (params['targets'] as List)
            .cast<Map<String, dynamic>>();
        scheduleMicrotask(
          () => handleResult(
            ActionResult(
              id: action.id,
              method: action.method,
              data: jsonEncode([
                for (final target in targets)
                  Delay(
                    name: target['name'] as String,
                    url: target['url'] as String,
                    value: 42,
                  ),
              ]),
            ),
          ),
        );
      }
      return;
    }
    scheduleMicrotask(
      () => handleResult(
        ActionResult(id: action.id, method: action.method, data: true),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('batch probes use one Core request and retain target order', () {
    fakeAsync((clock) {
      final core = _BatchDispatchCore();
      String? response;
      core
          .asyncTestDelays(
            jsonEncode({
              'targets': [
                {'name': 'first', 'url': 'https://one.test/204'},
                {'name': 'second', 'url': 'https://two.test/204'},
              ],
              'timeout': 8000,
              'concurrency': 2,
            }),
            const Duration(seconds: 20),
          )
          .then((value) => response = value);

      clock.flushMicrotasks();

      expect(core.actions.map((action) => action.method), [
        ActionMethod.asyncTestDelays,
      ]);
      final request = jsonDecode(core.actions.single.data as String);
      expect(request['timeout'], 8000);
      expect(request['concurrency'], 2);
      expect(
        (jsonDecode(response!) as List).map(
          (item) => (item as Map<String, dynamic>)['name'],
        ),
        ['first', 'second'],
      );
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('batch timeout retires its callback and ignores a late response', () {
    fakeAsync((clock) {
      final core = _BatchDispatchCore()..respondToBatch = false;
      String? response;
      core
          .asyncTestDelays(
            jsonEncode({
              'targets': [
                {'name': 'silent', 'url': 'https://silent.test/204'},
              ],
              'timeout': 10000,
              'concurrency': 1,
            }),
            const Duration(seconds: 5),
          )
          .then((value) => response = value);
      clock.flushMicrotasks();
      final action = core.actions.single;
      expect(core.callbackCompleterMap, hasLength(1));

      clock.elapse(const Duration(seconds: 5));
      clock.flushMicrotasks();
      expect(response, '');
      expect(core.callbackCompleterMap, isEmpty);

      core.handleResult(
        ActionResult(
          id: action.id,
          method: action.method,
          data: jsonEncode([
            const Delay(
              name: 'silent',
              url: 'https://silent.test/204',
              value: 25,
            ),
          ]),
        ),
      );
      clock.flushMicrotasks();
      expect(response, '');
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('stopping retires an in-flight batch before its late response', () {
    fakeAsync((clock) {
      final core = _BatchDispatchCore()..respondToBatch = false;
      String? response;
      core
          .asyncTestDelays(
            jsonEncode({
              'targets': [
                {'name': 'pending', 'url': 'https://pending.test/204'},
              ],
              'timeout': 10000,
              'concurrency': 1,
            }),
            const Duration(minutes: 1),
          )
          .then((value) => response = value);
      clock.flushMicrotasks();
      final batchAction = core.actions.single;
      final stopped = core.stopListener();
      clock.flushMicrotasks();

      expect(response, '');
      expect(core.callbackCompleterMap, isEmpty);
      var stopResult = false;
      stopped.then((value) => stopResult = value);
      clock.flushMicrotasks();
      expect(stopResult, isTrue);

      core.handleResult(
        ActionResult(
          id: batchAction.id,
          method: batchAction.method,
          data: 'stale batch response',
        ),
      );
      clock.flushMicrotasks();
      expect(response, '');
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('failed batch transport retires its callback', () async {
    final core = _BatchDispatchCore()..failBatchSend = true;
    await expectLater(
      core.asyncTestDelays(
        jsonEncode({
          'targets': [
            {'name': 'offline', 'url': 'https://offline.test/204'},
          ],
          'timeout': 10000,
          'concurrency': 1,
        }),
        const Duration(seconds: 20),
      ),
      throwsA(isA<StateError>()),
    );
    expect(core.callbackCompleterMap, isEmpty);
  });

  test(
    'unresponsive transport releases delay callbacks within a bounded wait',
    () {
      fakeAsync((clock) {
        final core = _PendingTransportCore();
        Object? failure;
        core
            .asyncTestDelay('https://example.test/204', 'waiting')
            .then<void>((_) {}, onError: (Object error) => failure = error);
        clock.elapse(const Duration(seconds: 31));
        expect(failure, isA<TimeoutException>());
        expect(core.callbackCompleterMap, isEmpty);
        core.sending.complete();
        clock.flushMicrotasks();
      });
    },
  );

  test(
    'failure diagnostics distinguish Core and RPC timeouts without secrets',
    () async {
      final messages = <String>[];
      final originalPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) messages.add(message);
      };
      addTearDown(() => debugPrint = originalPrint);
      const privateName = 'private-node-name';
      const privateUrl = 'https://private.test/204?token=private-token';
      for (final timedOut in [true, false]) {
        final result = Delay(
          name: privateName,
          url: privateUrl,
          value: -1,
          timedOut: timedOut,
        );
        final core = _ResponseCore(result);
        expect(
          await core.asyncTestDelay(privateUrl, privateName),
          jsonEncode(result),
        );
      }
      fakeAsync((clock) {
        _QueuedCore().asyncTestDelay(privateUrl, 'silent-$privateName');
        clock.elapse(const Duration(seconds: 13));
      });
      expect(
        messages.where((m) => m.contains('outcome=core_probe_timeout')),
        hasLength(1),
      );
      expect(
        messages.where((m) => m.contains('outcome=core_failure_unclassified')),
        hasLength(1),
      );
      expect(
        messages.where((m) => m.contains('outcome=rpc_timeout')),
        hasLength(1),
      );
      for (final message in messages) {
        expect(message, isNot(contains(privateName)));
        expect(message, isNot(contains('private.test')));
        expect(message, isNot(contains('private-token')));
        expect(message, contains('queue_ms='));
      }
    },
  );

  test('cold and warm probes keep their full budget across five runs', () {
    for (var run = 0; run < 5; run++) {
      for (final sendDelay in [const Duration(seconds: 9), Duration.zero]) {
        fakeAsync((clock) {
          final core = _SlowTransportCore(sendDelay: sendDelay);
          final oldBudgetCore = _SlowTransportCore(sendDelay: sendDelay);
          String? response;
          String? oldBudgetResponse;
          oldBudgetCore
              .invoke<String>(
                method: ActionMethod.asyncTestDelay,
                data: jsonEncode({
                  'test-url': 'https://example.test/204',
                  'proxy-name': 'slow-transport',
                  'timeout': 10000,
                }),
                timeout: const Duration(seconds: 12),
                onTimeout: () => jsonEncode(
                  const Delay(
                    name: 'slow-transport',
                    url: 'https://example.test/204',
                    value: -1,
                  ),
                ),
              )
              .then((value) => oldBudgetResponse = value);
          core
              .asyncTestDelay('https://example.test/204', 'slow-transport')
              .then((value) => response = value);

          clock.flushMicrotasks();
          clock.elapse(sendDelay);
          clock.flushMicrotasks();
          clock.elapse(const Duration(seconds: 4));
          clock.flushMicrotasks();

          expect(Delay.fromJson(jsonDecode(response!)).value, 123);
          expect(
            Delay.fromJson(jsonDecode(oldBudgetResponse!)).value,
            sendDelay == Duration.zero ? 123 : -1,
          );
          expect(core.callbackCompleterMap, isEmpty);
          expect(oldBudgetCore.callbackCompleterMap, isEmpty);
        });
      }
    }
  });

  test('failed transport sends retire their pending delay callback', () async {
    final core = _FailedTransportCore();
    await expectLater(
      core.asyncTestDelay('https://example.test/204', 'offline'),
      throwsA(isA<StateError>()),
    );
    expect(core.callbackCompleterMap, isEmpty);
  });

  test('stopping retires pending probes before a new batch starts', () {
    fakeAsync((clock) {
      final core = _QueuedCore();
      for (var i = 0; i < 80; i++) {
        core.asyncTestDelay('https://example.test/204', 'silent-$i');
      }
      clock.flushMicrotasks();
      expect(core.dispatched, 50);
      core.stopListener();
      clock.flushMicrotasks();
      Delay? fresh;
      core.asyncTestDelay('https://example.test/204', 'healthy').then((raw) {
        fresh = Delay.fromJson(jsonDecode(raw));
      });
      clock.elapse(const Duration(seconds: 4));
      expect(fresh?.value, 4000);
      expect(
        core.dispatched,
        51,
        reason: 'queued obsolete nodes must never reach the new Core',
      );
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('a closed picker yields its queued slot without dispatching a hop', () {
    fakeAsync((clock) {
      const url = 'https://example.test/204';
      final core = _QueuedCore();
      var open = true;
      String? cancelled;
      for (var i = 0; i < 50; i++) {
        core.asyncTestDelay(url, 'active-$i');
      }
      core
          .asyncTestHopDelay(url, 'gone', 'provider', isCurrent: () => open)
          .then((raw) => cancelled = raw);
      open = false;
      clock.elapse(const Duration(seconds: 4));
      expect(cancelled, '');
      expect(core.dispatched, 50);
      for (var i = 0; i < 50; i++) {
        core.asyncTestDelay(url, 'new-$i');
      }
      expect(core.dispatched, 100);
      clock.elapse(const Duration(seconds: 4));
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('uses the configured timeout for the core and the RPC deadline', () {
    final previous = globalState.config;
    addTearDown(() => globalState.config = previous);
    globalState.config = previous.copyWith(healthCheckTimeout: 12000);

    fakeAsync((clock) {
      final core = _QueuedCore();
      String? result;
      core.asyncTestDelay('https://example.test/204', 'silent-0').then((raw) {
        result = raw;
      });
      expect(core.timeoutMilliseconds, 12000);
      clock.elapse(const Duration(seconds: 12));
      expect(result, isNull);
      clock.elapse(const Duration(seconds: 2));
      expect(Delay.fromJson(jsonDecode(result!)).value, -1);
    });
  });

  test('real request deadlines release slots for queued healthy nodes', () {
    fakeAsync((clock) {
      final core = _QueuedCore();
      var failed = 0;
      for (var i = 0; i < 50; i++) {
        core.asyncTestDelay('https://example.test/204', 'silent-$i').then((
          raw,
        ) {
          if (Delay.fromJson(jsonDecode(raw)).value == -1) failed++;
        });
      }
      Delay? recovered;
      core.asyncTestDelay('https://example.test/204', 'healthy').then((raw) {
        recovered = Delay.fromJson(jsonDecode(raw));
      });
      clock.flushMicrotasks();
      expect(core.dispatched, 50);
      expect(core.budgetsMs, everyElement(10000));
      clock.elapse(const Duration(seconds: 11));
      clock.flushMicrotasks();
      expect(failed, 0);
      // The healthy request only enters the native queue after the first
      // batch's 12-second deadlines, then keeps its own cleanup timer.
      clock.elapse(const Duration(seconds: 14));
      clock.flushMicrotasks();
      expect(failed, 50);
      expect(recovered?.value, 4000);
      expect(core.callbackCompleterMap, isEmpty);
    });
  });

  test('manual probes allow the DNS budget plus a short node handshake', () {
    fakeAsync((clock) {
      final core = _QueuedCore();
      String? result;
      core.asyncTestDelay('https://example.test/204', 'node').then((raw) {
        result = raw;
      });
      clock.flushMicrotasks();
      expect(core.budgetsMs, [10000]);
      clock.elapse(const Duration(seconds: 10));
      clock.flushMicrotasks();
      expect(result, isNotNull);
      expect(Delay.fromJson(jsonDecode(result!)).value, 4000);
    });
  });

  for (final count in [100, 250, 500]) {
    test(
      '$count healthy nodes do not time out while waiting for a native slot',
      () {
        fakeAsync((clock) {
          final core = _QueuedCore();
          final results = <Delay>[];
          for (var i = 0; i < count; i++) {
            core.asyncTestDelay('https://example.test/204', 'node-$i').then((
              raw,
            ) {
              results.add(Delay.fromJson(jsonDecode(raw)));
            });
          }
          clock.flushMicrotasks();
          core.forceGc(); // Control actions must stay independent of the delay queue.
          clock.elapse(const Duration(seconds: 60));
          expect(results, hasLength(count));
          expect(results.every((r) => r.value == 4000), isTrue);
          expect(core.peak, 50);
          expect(core.callbackCompleterMap, isEmpty);
        });
      },
    );
  }
}
