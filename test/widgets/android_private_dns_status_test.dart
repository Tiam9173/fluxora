import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/system.dart';
import 'package:fluxora/views/config/dns.dart';

import '../support/render_capture.dart';
import '../support/test_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const output = String.fromEnvironment('PRIVATE_DNS_CAPTURE');
  const channel = MethodChannel('service');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  String? host;
  setUpAll(() async {
    if (output.isEmpty) return;
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    final font = File('C:/Windows/Fonts/msyh.ttc');
    if (await font.exists()) {
      await (FontLoader(
        'DnsFixture',
      )..addFont(font.readAsBytes().then(ByteData.sublistView))).load();
    }
  });
  setUp(() {
    System.platformOverride = 'android';
    host = 'private.example';
    messenger.setMockMethodCallHandler(channel, (_) async => host);
  });
  tearDown(() {
    System.platformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> show(WidgetTester tester, Brightness brightness) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh')],
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...testLocalizationsDelegates,
        ],
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff4285f4),
            brightness: brightness,
          ),
          fontFamily: 'DnsFixture',
        ),
        home: RepaintBoundary(
          key: const ValueKey('capture'),
          child: Scaffold(
            appBar: AppBar(title: const Text('DNS')),
            body: const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: AndroidPrivateDnsItem(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets('strict provider and limitations wrap in ${brightness.name}', (
      tester,
    ) async {
      await show(tester, brightness);
      expect(find.textContaining('private.example'), findsOneWidget);
      expect(find.textContaining('局域网域名'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('capture')),
          '$output/dns-${brightness.name}.png',
        );
      }
    });
  }

  testWidgets('unknown can retry without claiming DNS is off', (tester) async {
    host = null;
    await show(tester, Brightness.dark);
    expect(find.textContaining('暂时无法读取'), findsOneWidget);
    if (output.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('capture')),
        '$output/dns-unavailable.png',
      );
    }
    host = '';
    await tester.tap(find.text('Android 私人 DNS'));
    await tester.pumpAndSettle();
    expect(find.textContaining('未指定提供商'), findsOneWidget);
    expect(find.textContaining('已关闭'), findsNothing);
  });

  testWidgets('desktop does not display Android settings', (tester) async {
    System.platformOverride = 'windows';
    await show(tester, Brightness.light);
    expect(find.text('Android 私人 DNS'), findsNothing);
  });
}
