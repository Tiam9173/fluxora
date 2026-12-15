import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import '../support/phase_acceptance.dart';

class _LocalTransport extends Fake implements ClashHandlerInterface {
  final calls = <String>[];
  @override
  bool get hasLiveProcess => true;

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.meshControl);
    final request = jsonDecode(data as String) as Map;
    calls.add(request['op'] as String);
    return jsonEncode({'state': 'disconnected', 'id': request['id']}) as T;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('cancel invalidates a pending vault read before IPC dispatch', () async {
    await initializePhaseAcceptance();
    final previous = clashCore.clashInterface;
    final fake = _LocalTransport();
    clashCore.clashInterface = fake;
    addTearDown(() => clashCore.clashInterface = previous);
    final node = MeshNode.create(
      'Test',
    ).copyWith(enabled: true, protocolConfig: {'auth-key': 'synthetic'});
    await meshManager.update((_) => [node], apply: false);
    for (final op in ['start', 'login']) {
      fake.calls.clear();
      final pending = clashCore.meshControl(op, id: node.id, revision: 'a');
      await clashCore.meshControl('cancel', id: node.id, revision: 'a');
      final result = await pending;
      expect(fake.calls, ['cancel']);
      expect(result.error, 'cancelled');
      await clashCore.meshControl(op, id: node.id, revision: 'a');
      expect(fake.calls, ['cancel', op]);
    }
  });

  test('Mesh requests never recreate an unavailable Android service', () async {
    System.platformOverride = 'android';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final nativeCalls = <String>[];
    final received = <String>[];
    final peer = ReceivePort();
    var failProbe = true;
    var engineRunning = false;
    peer.listen((raw) {
      final action = jsonDecode(raw as String) as Map<String, dynamic>;
      received.add(
        (jsonDecode(action['data'] as String) as Map)['op'] as String,
      );
      IsolateNameServer.lookupPortByName(mainIsolate)!.send(
        jsonEncode({
          ...action,
          'code': 0,
          'data': jsonEncode({'state': 'disconnected'}),
        }),
      );
    });
    messenger.setMockMethodCallHandler(const MethodChannel('service'), (
      call,
    ) async {
      nativeCalls.add(call.method);
      if (call.method == 'isServiceEngineRunning') {
        if (failProbe) throw PlatformException(code: 'fixture-unavailable');
        return engineRunning;
      }
      if (call.method == 'reconnectIpc' || call.method == 'init') {
        IsolateNameServer.lookupPortByName(mainIsolate)!.send(peer.sendPort);
      }
      return true;
    });
    final bridge = ClashLib();
    addTearDown(() {
      peer.close();
      bridge.receiverPort.close();
      IsolateNameServer.removePortNameMapping(mainIsolate);
      messenger.setMockMethodCallHandler(const MethodChannel('service'), null);
      System.platformOverride = null;
    });
    expect(await bridge.preload(), isFalse);
    nativeCalls.clear();
    failProbe = false;
    final previous = clashCore.clashInterface;
    clashCore.clashInterface = bridge;
    addTearDown(() => clashCore.clashInterface = previous);
    expect(clashCore.canProbeHop, isFalse);
    expect(
      await clashCore.getHopDelay(
        'https://example.test/204',
        'Entry',
        'Source',
        isCurrent: () => true,
      ),
      isNull,
    );
    const operations = [
      'status',
      'capabilities',
      'start',
      'login',
      'logout',
      'cancel',
      'forget',
    ];
    Future<String> request(String op) => bridge.invoke<String>(
      method: ActionMethod.meshControl,
      data: jsonEncode({'op': op, 'id': 'fixture', 'revision': 'r'}),
      timeout: const Duration(seconds: 1),
    );
    final results = <Object>[];
    for (final op in operations) {
      results.add(
        await request(op).then<Object>((v) => v, onError: (Object e) => e),
      );
    }
    expect(
      nativeCalls,
      isEmpty,
      reason: 'Mesh must not reconnect or initialize the service',
    );
    expect(received, isEmpty);
    expect(results, everyElement(isA<StateError>()));
    expect(bridge.callbackCompleterMap, isEmpty);

    // Only the existing explicit service lifecycle may restore the transport.
    engineRunning = true;
    await bridge.refreshIpc();
    expect(clashCore.canProbeHop, isTrue);
    nativeCalls.clear();
    for (final op in operations) {
      expect(jsonDecode(await request(op)), {'state': 'disconnected'});
    }
    expect(received, operations);
    expect(nativeCalls, isEmpty);
    await bridge.destroy();
    expect(clashCore.canProbeHop, isFalse);
    nativeCalls.clear();
    await expectLater(request('status'), throwsA(isA<StateError>()));
    expect(nativeCalls, isEmpty);
  });
}
