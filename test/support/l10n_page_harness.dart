import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/state.dart';

import 'l10n_acceptance_fonts.dart';
import 'recording_app_controller.dart';
import 'render_capture.dart';

const acceptanceLocales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TC'),
  Locale('ja'),
  Locale('ko'),
  Locale('ru'),
  Locale('fa'),
];

/// Mounts production widgets without application managers, native services or
/// networking. Only the view platform, in-memory providers and controller are
/// substituted. Locale updates preserve the page's State and Navigator.
Future<void> pumpL10nPage(
  WidgetTester tester,
  Widget page, {
  Locale locale = const Locale('en'),
  ValueNotifier<Locale>? localeUpdates,
  double width = 390,
  double scale = 1.3,
  Brightness brightness = Brightness.light,
  bool settle = true,
  GlobalKey<NavigatorState>? navigatorKey,
}) async {
  final size = Size(width, 960);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  System.platformOverride = width < 600 ? 'android' : 'windows';
  addTearDown(() => System.platformOverride = null);
  globalState.appState = globalState.appState.copyWith(
    viewSize: size,
    brightness: brightness,
  );
  final selected = localeUpdates ?? ValueNotifier(locale);
  if (localeUpdates == null) addTearDown(selected.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      child: ValueListenableBuilder<Locale>(
        valueListenable: selected,
        builder: (context, current, _) => MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: materialLocale(current),
          localizationsDelegates: const [
            FluxoraLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
          theme: fluxoraMaterialTheme(
            ThemeData(
              platform: width < 600
                  ? TargetPlatform.android
                  : TargetPlatform.windows,
              fontFamily: l10nAcceptanceFontFamily(current),
              fontFamilyFallback: l10nAcceptanceFontFallback,
              colorScheme: fluxoraSchemeFromSeed(
                brightness: brightness,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: RepaintBoundary(
              key: const ValueKey('l10n-primary-capture'),
              child: child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.theme = CommonTheme.of(context, scale);
              globalState.measure = Measure.of(context, scale);
              globalState.appController = RecordingAppController(context, ref);
              return Scaffold(body: page);
            },
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // Some production pages show an indeterminate loading indicator while
    // their test fixture performs asynchronous file reads. Let the initial
    // frame render and allow the caller to wait for that operation explicitly.
    await tester.pump();
  }
}

Future<void> captureL10nPage(WidgetTester tester, String name) async {
  final output = Platform.environment['FLUXORA_L10N_SCREENSHOTS'];
  if (output == null) return;
  final target = find.byKey(const ValueKey('l10n-primary-capture'));
  if (!canCaptureL10nLocale(Localizations.localeOf(tester.element(target)))) {
    return;
  }
  await captureFlutterFrame(tester, target, '$output/$name.png');
}
