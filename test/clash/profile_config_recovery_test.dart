import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'subscription read rebinds a stale IPC port and preserves parse errors',
    () async {
      System.platformOverride = 'android';
      final oldPort = ReceivePort();
      final livePort = ReceivePort();
      var port = oldPort.sendPort;
      final calls = <String>[];
      var rejectConfig = false;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('service'), (
        call,
      ) async {
        calls.add(call.method);
        if (call.method == 'isServiceEngineRunning') return true;
        if (call.method == 'reconnectIpc') {
          IsolateNameServer.lookupPortByName(mainIsolate)!.send(port);
          return true;
        }
        throw StateError('Unexpected service restart: ${call.method}');
      });
      final bridge = ClashLib();
      addTearDown(() {
        oldPort.close();
        livePort.close();
        bridge.receiverPort.close();
        IsolateNameServer.removePortNameMapping(mainIsolate);
        messenger.setMockMethodCallHandler(
          const MethodChannel('service'),
          null,
        );
        System.platformOverride = null;
      });
      await bridge.preload();
      oldPort.close();
      port = livePort.sendPort;
      livePort.listen((raw) {
        final action = jsonDecode(raw as String) as Map;
        IsolateNameServer.lookupPortByName(mainIsolate)!.send(
          jsonEncode({
            ...action,
            'code': rejectConfig ? -1 : 0,
            'data': rejectConfig
                ? 'invalid YAML'
                : {
                    'proxies': [
                      {'name': 'restored'},
                    ],
                  },
          }),
        );
      });
      final result = await bridge.getConfig('subscription.yaml');
      expect(result.isSuccess, true);
      expect(result.data['proxies'][0]['name'], 'restored');
      final reconnects = calls.where((c) => c == 'reconnectIpc').length;
      expect(reconnects, 2);
      rejectConfig = true;
      final invalid = await bridge.getConfig('broken.yaml');
      expect(invalid.isSuccess, false);
      expect(invalid.message, 'invalid YAML');
      expect(calls.where((c) => c == 'reconnectIpc').length, reconnects);
      expect(bridge.callbackCompleterMap, isEmpty);
    },
  );
}
