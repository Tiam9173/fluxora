import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/network_speed.dart';
import 'package:fluxora/views/dashboard/widgets/network_speed_small.dart';
import 'package:fluxora/views/dashboard/widgets/speed_test_card.dart';
import 'package:fluxora/widgets/widgets.dart';

import '../../support/render_capture.dart';

class _StoppedCore implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => false;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected core call: ${invocation.memberName}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface originalCore;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    for (final font in {
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      'HarmonyOS_Sans': 'assets/fonts/HarmonyOS_Sans_SC_Regular.ttf',
      'JetBrainsMono': 'assets/fonts/JetBrainsMono-Regular.ttf',
    }.entries) {
      await (FontLoader(font.key)..addFont(rootBundle.load(font.value))).load();
    }
  });

  setUp(() {
    originalCore = clashCore.clashInterface;
    clashCore.clashInterface = _StoppedCore();
  });
  tearDown(() {
    clashCore.clashInterface = originalCore;
    dashboardRefreshManager.stop();
  });

  Future<ProviderContainer> show(
    WidgetTester tester, {
    Size cardSize = const Size(358, 134),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
    bool compact = false,
    bool running = false,
  }) async {
    globalState.appState = AppState(
      viewSize: const Size(440, 340),
      brightness: brightness,
      runTime: running ? 1 : null,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          themeAnimationDuration: Duration.zero,
          theme: fluxoraMaterialTheme(
            ThemeData(
              fontFamily: 'HarmonyOS_Sans',
              colorScheme: fluxoraSchemeFromSeed(
                brightness: brightness,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, textScale);
              globalState.measure = Measure.of(context, textScale);
              return Scaffold(
                body: Center(
                  child: RepaintBoundary(
                    key: const ValueKey('network-speed-capture'),
                    child: SizedBox.fromSize(
                      size: cardSize,
                      child: compact
                          ? const NetworkSpeedSmall()
                          : const NetworkSpeed(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(NetworkSpeed)));
  }

  for (final brightness in Brightness.values) {
    for (final scenario in [
      (name: 'normal', size: const Size(358, 134), compact: false, scale: 1.0),
      (
        name: 'two-by-one',
        size: const Size(164, 84),
        compact: true,
        scale: 1.0,
      ),
      (
        name: 'four-by-one',
        size: const Size(358, 84),
        compact: false,
        scale: 1.0,
      ),
      (
        name: 'two-by-two',
        size: const Size(164, 184),
        compact: false,
        scale: 1.0,
      ),
      (
        name: 'four-by-two',
        size: const Size(358, 184),
        compact: false,
        scale: 1.0,
      ),
      (
        name: 'small-large-text',
        size: const Size(148, 84),
        compact: true,
        scale: 2.0,
      ),
      (
        name: 'normal-large-text',
        size: const Size(358, 134),
        compact: false,
        scale: 2.0,
      ),
    ]) {
      testWidgets(
        'idle chart stays flat and rates fit ${scenario.name} $brightness',
        (tester) async {
          await show(
            tester,
            cardSize: scenario.size,
            compact: scenario.compact,
            textScale: scenario.scale,
            brightness: brightness,
          );
          expect(find.text('0 B/s'), findsNWidgets(2));
          expect(find.text(appLocalizations.download), findsNothing);
          expect(find.text(appLocalizations.upload), findsNothing);
          expect(
            find.byType(LineChart),
            scenario.compact ? findsNothing : findsOneWidget,
          );
          if (!scenario.compact) {
            final chart = tester.widget<LineChart>(find.byType(LineChart));
            expect(chart.points.every((point) => point.y == 0), isTrue);
            expect(chart.duration, Duration.zero);
            expect(
              tester.getSize(find.byType(LineChart)).height,
              greaterThanOrEqualTo(24),
            );
          }
          expect(tester.takeException(), isNull);
          expect(tester.binding.hasScheduledFrame, isFalse);
          final cardBox = tester.renderObject<RenderBox>(
            find.byKey(const ValueKey('network-speed-capture')),
          );
          for (var i = 0; i < 2; i++) {
            final valueBox = tester.renderObject<RenderBox>(
              find.text('0 B/s').at(i),
            );
            final painted = MatrixUtils.transformRect(
              valueBox.getTransformTo(cardBox),
              Offset.zero & valueBox.size,
            );
            expect(painted.height, greaterThanOrEqualTo(12));
            expect(painted.left, greaterThanOrEqualTo(0));
            expect(painted.right, lessThanOrEqualTo(scenario.size.width));
            expect(painted.bottom, lessThanOrEqualTo(scenario.size.height));
          }
          if (const bool.fromEnvironment('NETWORK_SPEED_CAPTURE')) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('network-speed-capture')),
              'build/network_speed/captures/chart-${brightness.name}-${scenario.name}.png',
            );
          }
        },
      );
    }
  }

  testWidgets(
    'first live sample replaces unknown rates and creates the chart',
    (tester) async {
      final container = await show(tester, running: true);
      expect(find.text('—'), findsNWidgets(2));
      expect(find.byType(LineChart), findsNothing);
      final idlePlot = tester.getRect(
        find.byKey(const ValueKey('network-speed-idle-chart')),
      );
      container
          .read(trafficsProvider.notifier)
          .addTraffic(Traffic(down: 32768, up: 4096));
      dashboardRefreshManager.tick1s.value++;
      await tester.pumpAndSettle();
      expect(find.text('32.0 KB/s'), findsOneWidget);
      expect(find.text('4.0 KB/s'), findsOneWidget);
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.points.last.y, 36864);
      expect(tester.getRect(find.byType(LineChart)), idlePlot);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('idle card opens the speed test without starting a test', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(NetworkSpeed));
    await tester.pumpAndSettle();
    expect(find.byType(SpeedTestCard), findsOneWidget);
    expect(find.byKey(const ValueKey('speed-test-start')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('speed-test-close')));
    await tester.pumpAndSettle();
    expect(find.byType(SpeedTestCard), findsNothing);
  });
}
