import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/utils/frame_codec.dart';
import 'package:flutter_test/flutter_test.dart';

/// P9B-D2 — a core that never connects must fail the start.
///
/// No core binary is launched: the transport is skipped and the "core became
/// ready" signal is a loopback socket pair the test owns.
void main() {
  setUp(() {
    ClashService.skipTransportForTest = true;
    ClashService.skipCoreSpawnForTest = true;
    ClashService.resetForTest();
    // Production budget is 5 s; no test should wait for it.
    ClashService.coreReadyTimeout = const Duration(milliseconds: 30);
  });

  tearDown(() {
    ClashService.coreReadyTimeout = const Duration(seconds: 5);
    ClashService.skipTransportForTest = false;
    ClashService.skipCoreSpawnForTest = false;
    ClashService.resetForTest();
  });

  test(
    'helper health requires a reply and socket failures release pending requests',
    () async {
      final service = ClashService()..coreStartedViaHelperForTest = true;
      expect(service.hasLiveProcess, isFalse);
      expect(await service.checkCoreHealth(), isFalse);
      final socket = _HealthSocket();
      service.socketCompleter.complete(socket);
      socket.onSend = (frame) {
        final payload = FrameDecoder().decode(Uint8List.fromList(frame)).single;
        final action = Action.fromJson(jsonDecode(payload));
        expect(action.method, ActionMethod.getIsInit);
        unawaited(
          service.handleResult(
            ActionResult(id: action.id, method: action.method, data: true),
          ),
        );
      };
      expect(service.hasLiveProcess, isTrue);
      expect(await service.checkCoreHealth(), isTrue);
      socket.onSend = (_) {};
      expect(
        await service.checkCoreHealth(
          timeout: const Duration(milliseconds: 20),
        ),
        isFalse,
      );
      socket.onSend = (_) => throw StateError('fixture socket closed');
      expect(
        await service.checkCoreHealth().timeout(const Duration(seconds: 1)),
        isFalse,
      );
      expect(service.callbackCompleterMap, isEmpty);
    },
  );

  test(
    'desktop shutdown asks Core to stop listeners while the app is exiting',
    () async {
      final service = ClashService();
      final socket = _HealthSocket();
      service.socketCompleter.complete(socket);
      final previous = globalState.isExiting;
      final methods = <ActionMethod>[];
      socket.onSend = (frame) {
        final payload = FrameDecoder().decode(Uint8List.fromList(frame)).single;
        final action = Action.fromJson(jsonDecode(payload));
        methods.add(action.method);
        unawaited(
          service.handleResult(
            ActionResult(id: action.id, method: action.method, data: true),
          ),
        );
      };
      globalState.isExiting = true;
      try {
        expect(await service.shutdown(), isTrue);
        expect(methods, [ActionMethod.shutdown]);
        expect(service.callbackCompleterMap, isEmpty);
      } finally {
        globalState.isExiting = previous;
      }
    },
  );

  test(
    'a core that never connects fails instead of reporting success',
    () async {
      final service = ClashService();
      service.isStarting = true;
      service.socketCompleter = Completer<Socket>(); // never completes

      await expectLater(
        service.ensureCoreReadyOrThrowForTest(),
        throwsA(isA<StateError>()),
      );

      expect(
        service.isStarting,
        isFalse,
        reason: 'a failed start must not leave the service stuck in "starting"',
      );
    },
  );

  test('a core that connects passes', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() async => server.close());
    final socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      server.port,
    );
    addTearDown(() async => socket.close());

    final service = ClashService();
    service.isStarting = true;
    service.socketCompleter = Completer<Socket>()..complete(socket);

    await service.ensureCoreReadyOrThrowForTest();

    expect(service.isStarting, isTrue, reason: 'the caller resets it');
  });

  test(
    'an exited core fails readiness without waiting for the deadline',
    () async {
      ClashService.coreReadyTimeout = const Duration(seconds: 5);
      final child = _ReadinessProcess();
      final service = ClashService()
        ..process = child
        ..isStarting = true;
      final ready = service.ensureCoreReadyOrThrowForTest();
      child.exited.complete(23);
      await expectLater(
        ready.timeout(const Duration(milliseconds: 250)),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'exit cause',
            contains('exited before readiness (code 23)'),
          ),
        ),
      );
      expect(service.isStarting, false);
      // Ownership is retained for the existing cleanup path.
      expect(service.process, same(child));
    },
  );

  test('an old process exit cannot fail the replacement readiness', () async {
    final old = _ReadinessProcess();
    final service = ClashService()..process = old;
    service.socketCompleter.complete(_HealthSocket());
    await service.ensureCoreReadyOrThrowForTest();

    service.process = _ReadinessProcess();
    service.socketCompleter = Completer<Socket>();
    final ready = service.ensureCoreReadyOrThrowForTest();
    old.exited.complete(0);
    service.socketCompleter.complete(_HealthSocket());
    await ready;
  });

  test('a timeout does not poison the next attempt', () async {
    final service = ClashService();
    service.isStarting = true;
    service.socketCompleter = Completer<Socket>();

    await expectLater(
      service.ensureCoreReadyOrThrowForTest(),
      throwsA(isA<StateError>()),
    );
    expect(service.isStarting, isFalse);

    // Second attempt: this time the core does connect.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() async => server.close());
    final socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      server.port,
    );
    addTearDown(() async => socket.close());
    service.socketCompleter = Completer<Socket>()..complete(socket);

    await service.ensureCoreReadyOrThrowForTest();

    // The gate never sets `isStarting` back to true on success — that belongs to
    // the caller. What matters is that the second attempt is not poisoned by the
    // first failure: it returns instead of throwing.
    expect(service.isStarting, isFalse);
  });
}

class _HealthSocket extends Fake implements Socket {
  late void Function(List<int>) onSend;
  @override
  void add(List<int> data) => onSend(data);

  @override
  void destroy() {}
}

class _ReadinessProcess extends Fake implements Process {
  final exited = Completer<int>();

  @override
  Future<int> get exitCode => exited.future;
}
