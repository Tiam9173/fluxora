import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <String>[];
  final ports = <ReceivePort>[];
  late ClashLib bridge;
  late ReceivePort current;
  late SendPort advertised;
  bool reply = true;
  bool initialized = true;
  bool shutdownAccepted = true;
  Completer<void>? requestSeen;
  Completer<bool>? destroyGate;
  Completer<void>? destroySeen;
  Completer<bool>? engineStateGate;
  Completer<void>? engineStateSeen;

  ReceivePort peer() {
    final port = ReceivePort();
    ports.add(port);
    port.listen((raw) {
      final action = jsonDecode(raw as String) as Map<String, dynamic>;
      if (requestSeen?.isCompleted == false) requestSeen!.complete();
      if (!reply) return;
      IsolateNameServer.lookupPortByName(mainIsolate)!.send(
        jsonEncode({
          ...action,
          'data': action['method'] == ActionMethod.shutdown.name
              ? shutdownAccepted
              : initialized,
          'code': 0,
        }),
      );
    });
    return port;
  }

  setUpAll(() async {
    System.platformOverride = 'android';
    current = peer();
    advertised = current.sendPort;
    messenger.setMockMethodCallHandler(const MethodChannel('service'), (
      call,
    ) async {
      calls.add(call.method);
      if (call.method == 'isServiceEngineRunning') {
        final gate = engineStateGate;
        engineStateGate = null;
        if (engineStateSeen?.isCompleted == false) engineStateSeen!.complete();
        return gate?.future ?? true;
      }
      if (call.method == 'reconnectIpc') {
        IsolateNameServer.lookupPortByName(mainIsolate)!.send(advertised);
        return true;
      }
      if (call.method == 'destroy') {
        if (destroySeen?.isCompleted == false) destroySeen!.complete();
        return destroyGate?.future ?? true;
      }
      throw StateError('Unexpected native operation: ${call.method}');
    });
    bridge = ClashLib();
    await bridge.preload();
  });

  setUp(() async {
    reply = initialized = shutdownAccepted = true;
    destroyGate = null;
    destroySeen = requestSeen = null;
    engineStateGate = null;
    engineStateSeen = null;
    current = peer();
    advertised = current.sendPort;
    await bridge.refreshIpc();
    calls.clear();
  });

  tearDown(() async {
    if (destroyGate?.isCompleted == false) destroyGate!.complete(true);
    for (final pending in bridge.callbackCompleterMap.values.toList()) {
      if (!pending.isCompleted) pending.complete(false);
    }
    await Future<void>.delayed(Duration.zero);
  });

  tearDownAll(() {
    for (final port in ports) {
      port.close();
    }
    bridge.receiverPort.close();
    IsolateNameServer.removePortNameMapping(mainIsolate);
    messenger.setMockMethodCallHandler(const MethodChannel('service'), null);
    System.platformOverride = null;
  });

  test(
    'initialization rebinds a silent old port without restarting the VPN',
    () async {
      current.close();
      current = peer();
      advertised = current.sendPort;
      expect(await bridge.isInit.timeout(const Duration(seconds: 5)), isTrue);
      expect(calls.where((m) => m == 'reconnectIpc'), hasLength(1));
      expect(calls, isNot(contains('destroy')));
      expect(calls, isNot(contains('init')));
      expect(bridge.callbackCompleterMap, isEmpty);
    },
  );

  test(
    'IPC replacement fails old requests and accepts a fresh query',
    () async {
      reply = false;
      requestSeen = Completer<void>();
      final pending = bridge
          .invoke<bool>(method: ActionMethod.getIsInit)
          .then<Object>((v) => v, onError: (Object e) => e);
      await requestSeen!.future;
      advertised = peer().sendPort;
      await bridge.refreshIpc();
      expect(
        await pending.timeout(const Duration(milliseconds: 500)),
        isA<StateError>(),
      );
      reply = true;
      expect(await bridge.isInit.timeout(const Duration(seconds: 1)), isTrue);
      expect(calls, isNot(contains('destroy')));
    },
  );

  test(
    'shutdown waits for native engine destruction before allowing relaunch',
    () async {
      destroySeen = Completer<void>();
      destroyGate = Completer<bool>();
      var finished = false;
      final stop = bridge.shutdown().whenComplete(() => finished = true);
      await destroySeen!.future;
      await Future<void>.delayed(Duration.zero);
      try {
        expect(finished, isFalse);
      } finally {
        destroyGate!.complete(true);
        await stop;
      }
    },
  );

  test('shutdown preserves a refused Core acknowledgement', () async {
    shutdownAccepted = false;
    expect(await bridge.shutdown(), isFalse);
    expect(calls.where((m) => m == 'destroy'), hasLength(1));
  });

  test(
    'application exit still sends the final Core shutdown acknowledgement',
    () async {
      final previous = globalState.isExiting;
      requestSeen = Completer<void>();
      globalState.isExiting = true;
      try {
        expect(await bridge.shutdown(), isTrue);
        expect(requestSeen!.isCompleted, isTrue);
      } finally {
        globalState.isExiting = previous;
      }
    },
  );

  test(
    'completed engine destruction rejects passive reinitialization',
    () async {
      await bridge.destroy();
      expect(await bridge.preload(), isFalse);
      calls.clear();
      await expectLater(
        bridge.isInit.timeout(const Duration(milliseconds: 500)),
        throwsA(isA<StateError>()),
      );
      expect(calls, isEmpty);
    },
  );

  test(
    'an unresponsive replacement gets one bounded read-only retry',
    () async {
      current.close();
      await expectLater(
        bridge.isInit.timeout(const Duration(seconds: 5)),
        throwsA(isA<TimeoutException>()),
      );
      expect(calls.where((m) => m == 'reconnectIpc'), hasLength(1));
      expect(calls, isNot(contains('destroy')));
      expect(bridge.callbackCompleterMap, isEmpty);
    },
  );

  test('relaunch waits for an obsolete connection attempt to unwind', () async {
    final gate = engineStateGate = Completer<bool>();
    engineStateSeen = Completer<void>();
    final old = bridge.refreshIpc().then<Object>(
      (_) => 'ready',
      onError: (Object e) => e,
    );
    await engineStateSeen!.future;
    await bridge.destroy();
    final fresh = bridge.refreshIpc();
    gate.complete(false);
    expect(await old, isA<StateError>());
    await fresh;
    expect(await bridge.isInit, isTrue);
    expect(calls.where((m) => m == 'destroy'), hasLength(1));
    expect(calls, isNot(contains('init')));
  });

  test('a valid not-initialized reply does not trigger IPC recovery', () async {
    initialized = false;
    expect(await bridge.isInit, isFalse);
    expect(calls, isEmpty);
  });
}
