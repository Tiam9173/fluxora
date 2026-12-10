import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/chain_proxy_view.dart';
import 'package:fluxora/views/proxies/warp_view.dart';

import '../support/phase_acceptance.dart';
import '../support/l10n_acceptance_fonts.dart';
import '../support/recording_app_controller.dart';

const _locales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TC'),
  Locale('ja'),
  Locale('ko'),
  Locale('ru'),
  Locale('fa'),
];

void main() {
  PhaseAcceptanceBinding();
  late Directory temp;
  late ProviderContainer container;

  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
    temp = await Directory.systemTemp.createTemp('fluxora_l10n_ui_');
    ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
    ChainProxyManager.fallbackPoolFilePathOverride = '${temp.path}/pool.json';
    ChainProxyManager.reliabilityStatsFilePathOverride =
        '${temp.path}/stats.json';
    ChainProxyManager.coreRunningOverride = false;
    ChainProxyManager.capabilityProbeSourceOverride = const [];
    WarpManager.configFilePathOverride = '${temp.path}/warp.json';
    await chainProxyManager.init();
    await warpManager.init();
    container = ProviderContainer();
  });

  setUp(() async {
    resetPhaseAcceptance();
    await chainProxyManager.updateConfig(
      (_) => const ChainProxyConfig(),
      reloadCore: false,
    );
    await warpManager.updateConfig(
      (_) => const WarpConfig(mode: WarpMode.custom),
      reloadCore: false,
    );
  });

  tearDownAll(() async {
    container.dispose();
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    WarpManager.configFilePathOverride = null;
    await temp.delete(recursive: true);
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page,
    Locale locale,
    Brightness brightness,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.appState = globalState.appState.copyWith(
      viewSize: const Size(320, 900),
      brightness: brightness,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: materialLocale(locale),
          supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
          localizationsDelegates: const [
            FluxoraLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: fluxoraMaterialTheme(
            ThemeData(
              brightness: brightness,
              fontFamily: l10nAcceptanceFontFamily(locale),
              fontFamilyFallback: l10nAcceptanceFontFallback,
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.6),
              disableAnimations: true,
            ),
            child: RepaintBoundary(
              key: const ValueKey('phase-capture'),
              child: child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.theme = CommonTheme.of(context, 1.6);
              globalState.measure = Measure.of(context, 1.6);
              globalState.appController = RecordingAppController(context, ref);
              return Scaffold(body: page);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final locale in _locales) {
    testWidgets('chain and WARP narrow layout follows $locale', (tester) async {
      final brightness = _locales.indexOf(locale).isEven
          ? Brightness.light
          : Brightness.dark;
      await pumpPage(tester, const ChainProxyView(), locale, brightness);
      expect(find.text(appLocalizations.enableChainProxy), findsOneWidget);
      expect(
        tester.getSize(find.text(appLocalizations.enableChainProxyDesc)).width,
        greaterThan(180),
      );
      expect(
        Directionality.of(tester.element(find.byType(ChainProxyView))),
        locale.languageCode == 'fa' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      await captureL10nPhasePage(
        tester,
        locale,
        'l10n-chain-${locale.toString()}-320-${brightness.name}',
      );

      await pumpPage(tester, const WarpView(), locale, brightness);
      expect(find.text(appLocalizations.warpStr48), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(WarpView))),
        locale.languageCode == 'fa' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      await captureL10nPhasePage(
        tester,
        locale,
        'l10n-warp-${locale.toString()}-320-${brightness.name}',
      );
      await tester.tap(find.byTooltip(appLocalizations.warpStr35));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(appLocalizations.uiWarpGuideDirect),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await captureL10nPhasePage(
        tester,
        locale,
        'l10n-warp-guide-${locale.toString()}-320-${brightness.name}',
      );
      await tester.tap(find.byTooltip(appLocalizations.warpStr35));
      await tester.pumpAndSettle();
      final rules = find.text(appLocalizations.warpStr87);
      await tester.scrollUntilVisible(
        rules.hitTestable(),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(rules.hitTestable(), findsOneWidget);
      await tester.tap(rules.hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).textDirection,
        TextDirection.ltr,
      );
      expect(find.textContaining('DOMAIN-SUFFIX,openai.com,'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureL10nPhasePage(
        tester,
        locale,
        'l10n-warp-rules-${locale.toString()}-320-${brightness.name}',
      );
    });
  }
}
