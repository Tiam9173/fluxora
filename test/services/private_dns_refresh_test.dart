import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/generated/clash_ffi.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/common/system.dart';

class _Bindings extends Fake implements ClashFFI {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('service');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  String? host;
  setUp(() {
    System.platformOverride = 'android';
    host = 'first.example';
    messenger.setMockMethodCallHandler(channel, (_) async => host);
  });
  tearDown(() {
    System.platformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test(
    'queued setup uses the latest provider after a background update',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final calls = <Map>[];
      final handler = ClashLibHandler.withBindings(
        _Bindings(),
        dispatch: (raw, _) async {
          final action = jsonDecode(raw) as Map;
          calls.add(action);
          if (calls.length == 1) {
            entered.complete();
            await release.future;
          }
          return jsonEncode({...action, 'data': '', 'code': 0});
        },
      );
      final first = handler.refreshAndroidPrivateDns();
      await entered.future;
      final setup = handler.invokeAction(
        jsonEncode({
          'id': 'setup',
          'method': 'setupConfig',
          'data': jsonEncode({'android-private-dns': 'stale.example'}),
        }),
      );
      host = 'latest.example';
      release.complete();
      await Future.wait([first, setup]);
      expect(calls, hasLength(2));
      expect(calls.first['data'], 'first.example');
      expect(
        jsonDecode(calls.last['data'])['android-private-dns'],
        'latest.example',
      );
    },
  );

  test(
    'one hundred network events coalesce and read the final provider',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final values = <String>[];
      final handler = ClashLibHandler.withBindings(
        _Bindings(),
        dispatch: (raw, _) async {
          final action = jsonDecode(raw) as Map;
          values.add(action['data'] as String);
          if (values.length == 1) {
            entered.complete();
            await release.future;
          }
          return jsonEncode({...action, 'data': '', 'code': 0});
        },
      );
      final pending = handler.refreshAndroidPrivateDns();
      await entered.future;
      final updates = List.generate(
        100,
        (_) => handler.refreshAndroidPrivateDns(),
      );
      host = 'last.example';
      release.complete();
      await Future.wait([pending, ...updates]);
      expect(values, ['first.example', 'last.example']);
    },
  );

  test(
    'unknown state is not published and a later retry can succeed',
    () async {
      var calls = 0;
      var reject = true;
      final handler = ClashLibHandler.withBindings(
        _Bindings(),
        dispatch: (raw, _) async {
          calls++;
          return jsonEncode({'code': 0, 'data': reject ? 'invalid DNS' : ''});
        },
      );
      host = null;
      await expectLater(handler.refreshAndroidPrivateDns(), throwsStateError);
      expect(calls, 0);
      host = 'next.example';
      await expectLater(handler.refreshAndroidPrivateDns(), throwsStateError);
      reject = false;
      await handler.refreshAndroidPrivateDns();
      expect(calls, 2);
    },
  );
}
