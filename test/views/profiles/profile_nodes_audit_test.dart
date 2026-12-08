import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';

import '../../support/manual_profile_fixture.dart';
import '../../support/render_capture.dart';

class _RejectingCore extends Fake implements ClashHandlerInterface {
  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async =>
      'Synthetic config rejected';
}

class _VisualBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

void main() {
  _VisualBinding();
  const output = String.fromEnvironment('NODE_AUDIT_OUTPUT');
  late ManualProfileFixture fixture;
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    if (output.isNotEmpty) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      await (FontLoader(
            'monospace',
          )..addFont(rootBundle.load('assets/fonts/JetBrainsMono-Regular.ttf')))
          .load();
    }
  });
  setUp(() async {
    fixture = ManualProfileFixture('node-view-audit');
    await fixture.init();
    await fixture.seed(1);
  });
  tearDown(() async {
    ProfileNodesView.proxiesOverrideForTest = null;
    System.platformOverride = null;
    await fixture.dispose();
  });

  Future<void> open(
    WidgetTester tester, {
    String platform = 'android',
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double scale = 1,
    int count = 3,
  }) async {
    System.platformOverride = platform;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    ProfileNodesView.proxiesOverrideForTest = [
      for (var i = 0; i < count; i++)
        {
          'name': '节点 $i · 旅行与办公的长名称',
          'type': 'trojan',
          'server': 'node-$i.example.invalid',
          'port': 443,
        },
    ];
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              navigatorKey: globalState.navigatorKey,
              locale: const Locale('zh', 'CN'),
              supportedLocales: const [Locale('zh', 'CN')],
              localizationsDelegates: const [
                AppLocalizationDelegate(),
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: fluxoraMaterialTheme(
                ThemeData(
                  fontFamily: 'HarmonyOS_Sans',
                  colorScheme: ref.read(genColorSchemeProvider(brightness)),
                ),
                FluxoraSurfaceStyle.hybrid,
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: RepaintBoundary(
                  key: const ValueKey('node-audit'),
                  child: child!,
                ),
              ),
              home: ProfileNodesView(profile: fixture.profile),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('manual TLS nodes validate certificates by default', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text(appLocalizations.manualAddNode));
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(
      SwitchListTile,
      appLocalizations.skipCertVerify,
    );
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pumpAndSettle();
  });

  testWidgets('rejected batch import leaves the node page usable', (
    tester,
  ) async {
    await open(tester);
    clashCore.clashInterface = _RejectingCore();
    await tester.tap(find.byTooltip(appLocalizations.batchImportLinks));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      ),
      'socks5://localhost:1080#New',
    );
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.confirmImport));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('socks5://localhost:1080#New'), findsOneWidget);
    expect(find.text('节点 0 · 旅行与办公的长名称'), findsOneWidget);
    if (output.isNotEmpty) {
      await tester.pumpAndSettle();
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('node-audit')),
        '$output/nodes-import-rejected.png',
      );
    }
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pump(const Duration(seconds: 5));
  });

  for (final platform in ['windows', 'macos', 'linux', 'android', 'ios']) {
    for (final brightness in Brightness.values) {
      testWidgets('$platform ${brightness.name} node management layout', (
        tester,
      ) async {
        final mobile = platform == 'android' || platform == 'ios';
        await open(
          tester,
          platform: platform,
          brightness: brightness,
          size: mobile ? const Size(390, 844) : const Size(1050, 800),
        );
        expect(tester.takeException(), isNull);
        if (output.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('node-audit')),
            '$output/nodes-$platform-${brightness.name}.png',
          );
        }
      });
    }
  }

  for (final size in [const Size(320, 740), const Size(800, 1000)]) {
    testWidgets('node page at 200 percent text $size', (tester) async {
      await open(tester, size: size, scale: 2);
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/nodes-text200-${size.width.toInt()}.png',
        );
      }
    });
  }

  testWidgets('10k nodes stay lazy and searchable', (tester) async {
    await open(tester, count: 10000);
    expect(find.byType(Card).evaluate().length, lessThan(30));
    await tester.fling(find.byType(ListView), const Offset(0, -1800), 2500);
    await tester.pumpAndSettle();
    expect(find.byType(Card).evaluate().length, lessThan(30));
    await tester.enterText(find.byType(TextField).first, '节点 9999');
    await tester.pumpAndSettle();
    expect(find.text('节点 9999 · 旅行与办公的长名称'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    expect(tester.takeException(), isNull);
    if (output.isNotEmpty) {
      await tester.runAsync(
        () => File('$output/list-stress.json').writeAsString(
          jsonEncode({
            'nodes': 10000,
            'visibleCardBound': 30,
            'filteredCards': 1,
            'mode':
                'Flutter widget JIT; synthetic nodes; not native frame timing',
          }),
        ),
      );
    }
  });
}
