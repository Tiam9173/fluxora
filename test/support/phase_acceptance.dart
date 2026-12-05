import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'recording_app_controller.dart';
import 'render_capture.dart';

/// Capture application shadows rather than the test binding's hard outlines.
class PhaseAcceptanceBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

Future<void> initializePhaseAcceptance() async {
  PathProviderPlatform.instance = _PhasePaths();
  SharedPreferences.setMockInitialValues({});
  await AppLocalizations.load(const Locale('zh', 'CN'));
  await (FontLoader(
        'HarmonyOS_Sans',
      )..addFont(rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf')))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

class _PhasePaths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

void resetPhaseAcceptance() {
  globalState.config = const Config(themeProps: ThemeProps());
  globalState.appState = AppState(
    viewSize: const Size(390, 844),
    brightness: Brightness.light,
    requests: FixedList(20),
    logs: FixedList(20),
    traffics: FixedList(20),
    version: 1,
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
}

Future<void> pumpPhasePage(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.light,
  double scale = 1,
  EdgeInsets viewInsets = EdgeInsets.zero,
  EdgeInsets safePadding = EdgeInsets.zero,
  TargetPlatform? platform,
  bool reduceMotion = true,
  bool highContrast = false,
  FluxoraSurfaceStyle surfaceStyle = FluxoraSurfaceStyle.hybrid,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  globalState.appState = globalState.appState.copyWith(
    viewSize: size,
    brightness: brightness,
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduceMotion,
            highContrast: highContrast,
            viewInsets: viewInsets,
            padding: safePadding,
          ),
          child: RepaintBoundary(
            key: const ValueKey('phase-capture'),
            child: child!,
          ),
        ),
        theme: fluxoraMaterialTheme(
          ThemeData(
            platform: platform,
            fontFamily: 'HarmonyOS_Sans',
            colorScheme: fluxoraSchemeFromSeed(
              brightness: brightness,
              seed: FluxoraColors.brandSeed,
              variant: DynamicSchemeVariant.tonalSpot,
            ),
          ),
          surfaceStyle,
        ),
        home: Consumer(
          builder: (context, ref, _) {
            globalState.theme = CommonTheme.of(context, scale);
            globalState.measure = Measure.of(context, scale);
            globalState.appController = RecordingAppController(context, ref);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
                disableAnimations: reduceMotion,
              ),
              child: Scaffold(body: page),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> capturePhasePage(WidgetTester tester, String name) async {
  final output = Platform.environment['FLUXORA_PHASE_ACCEPTANCE_DIR'];
  if (output == null) return;
  await captureFlutterFrame(
    tester,
    find.byKey(const ValueKey('phase-capture')),
    '$output/$name.png',
  );
}
