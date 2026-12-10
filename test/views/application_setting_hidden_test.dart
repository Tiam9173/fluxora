import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/android_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/application_setting.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/render_capture.dart';
import '../support/test_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Config previousConfig;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader('HarmonyOS_Sans')..addFont(
          rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
        ))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    previousConfig = globalState.config;
    globalState.config = previousConfig.copyWith(
      appSetting: previousConfig.appSetting.copyWith(hidden: false),
    );
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
      brightness: Brightness.dark,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    globalState.config = previousConfig;
  });

  Widget scene() => ProviderScope(
    child: AndroidManager(
      child: MaterialApp(
        locale: testLocale,
        supportedLocales: testSupportedLocales,
        localizationsDelegates: testLocalizationsDelegates,
        home: Builder(
          builder: (context) {
            globalState.theme = CommonTheme.of(context, 1);
            globalState.measure = Measure.of(context, 1);
            return const Scaffold(body: HiddenItem());
          },
        ),
      ),
    ),
  );

  testWidgets('applies recent-task visibility through Android', (tester) async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });

    await tester.pumpWidget(scene());
    await tester.pumpAndSettle();
    calls.clear();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'updateExcludeFromRecents');
    expect((calls.single.arguments as Map)['value'], isTrue);
    expect(globalState.config.appSetting.hidden, isTrue);
  });

  testWidgets('rolls back when Android cannot apply the setting', (
    tester,
  ) async {
    final appliedValues = <bool>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final value = (call.arguments as Map)['value'] as bool;
      appliedValues.add(value);
      return !value;
    });

    await tester.pumpWidget(scene());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(globalState.config.appSetting.hidden, isFalse);
    expect(find.text(appLocalizations.syncFailed), findsOneWidget);
    expect(appliedValues, [false, true, false]);
  });

  testWidgets('failed hide rolls back even after leaving the setting page', (
    tester,
  ) async {
    final reply = Completer<bool>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      return (call.arguments as Map)['value'] == true ? reply.future : true;
    });
    final visible = ValueNotifier(true);
    addTearDown(visible.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: AndroidManager(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            home: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return Scaffold(
                  body: ValueListenableBuilder(
                    valueListenable: visible,
                    builder: (_, show, _) =>
                        show ? const HiddenItem() : const SizedBox(),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    visible.value = false;
    await tester.pump();
    reply.complete(false);
    await tester.pumpAndSettle();
    expect(globalState.config.appSetting.hidden, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('recent task setting stays readable: $brightness', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => (call.arguments as Map)['value'] != true,
      );
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: AndroidManager(
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              theme: ThemeData(
                brightness: brightness,
                fontFamily: 'HarmonyOS_Sans',
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: Builder(
                builder: (context) {
                  globalState.theme = CommonTheme.of(context, 1);
                  globalState.measure = Measure.of(context, 1);
                  return RepaintBoundary(
                    key: captureKey,
                    child: Scaffold(
                      appBar: AppBar(title: const Text('应用设置')),
                      body: const SingleChildScrollView(child: HiddenItem()),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(captureKey),
        'build/android-recents-audit/setting-${brightness.name}.png',
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(globalState.config.appSetting.hidden, isFalse);
      expect(find.text(appLocalizations.syncFailed), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(captureKey),
        'build/android-recents-audit/setting-${brightness.name}-failure.png',
      );
    });
  }
}
