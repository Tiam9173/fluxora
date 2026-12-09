import 'dart:async';

import 'package:fluxora/common/system.dart';
import 'package:fluxora/common/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('service');

  setUp(() {
    System.platformOverride = 'android';
  });

  tearDown(() {
    System.platformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'distinguishes no strict resolver from a failed platform read',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => '');
      expect(await utils.getAndroidPrivateDnsServerName(), '');

      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'unavailable'),
      );
      expect(await utils.getAndroidPrivateDnsServerName(), isNull);
    },
  );

  test(
    'required reads fail visibly and do not reuse an earlier provider',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => 'private.example',
      );
      expect(
        await utils.requireAndroidPrivateDnsServerName(),
        'private.example',
      );
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      await expectLater(
        utils.requireAndroidPrivateDnsServerName(),
        throwsStateError,
      );
    },
  );

  test('unresponsive channel has a bounded failure', () async {
    final response = Completer<String>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) => response.future);
    expect(await utils.getAndroidPrivateDnsServerName(), isNull);
    response.complete('too-late.example');
  });

  test('desktop does not consult the Android service', () async {
    System.platformOverride = 'windows';
    var calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          calls++;
          return '';
        });
    expect(await utils.getAndroidPrivateDnsServerName(), isNull);
    expect(calls, 0);
  });
}
