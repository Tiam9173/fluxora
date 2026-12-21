import 'package:flutter/material.dart';
import 'package:fluxora/widgets/tab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_chart.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import '../support/phase_acceptance.dart';
import '../support/render_capture.dart';
import '../support/traffic_fixture.dart';
import '../support/test_localizations.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      finder.toString().contains('period-') ? -250 : 250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('traffic-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  } else {
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pump();
  }
  await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
  await tester.pump();
  await tester.tap(finder);
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  Widget page(FixtureTrafficRepository repo) => Column(
    children: [
      const Material(child: Text('DEMO_DATA · Flutter render')),
      Expanded(child: TrafficInsightsView(repository: repo)),
    ],
  );
  testWidgets(
    'observed app totals include unknown and stay fixed while searching',
    (tester) async {
      final repo = FixtureTrafficRepository();
      await pumpPhasePage(tester, page(repo), size: const Size(390, 820));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(appLocalizations.allApps));
      await tester.pumpAndSettle();
      final coverage = find.textContaining(
        '${appLocalizations.trafficUnknownBytes} ·',
      );
      await tapVisible(tester, coverage);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.trafficScopeLedger), findsOneWidget);
      final label = tester.widget<Text>(coverage).data;
      expect(label, contains('%'));
      await capturePhasePage(tester, 'traffic-coverage');
      final field = find.byType(TextField).first;
      await tester.enterText(field, 'DEMO');
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(coverage).data, label);
      expect(repo.actions, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('T17 T18 A28 ${platform.name} ${brightness.name}', (
        tester,
      ) async {
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        final size = mobile ? const Size(360, 780) : const Size(1040, 800);
        final repo = FixtureTrafficRepository();
        await pumpPhasePage(
          tester,
          page(repo),
          size: size,
          brightness: brightness,
          platform: platform,
        );
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byKey(const ValueKey('period-week')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('phase-capture')),
          'build/traffic_insights_v3/${platform.name}_${brightness.name}_overview.png',
        );
        await tapVisible(tester, find.text(appLocalizations.allApps));
        await tester.pumpAndSettle();
        expect(find.text('DEMO Browser'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('phase-capture')),
          'build/traffic_insights_v3/${platform.name}_${brightness.name}_apps.png',
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
  testWidgets('T17 320dp at 200 percent and tablet landscape', (tester) async {
    for (final size in [
      const Size(320, 640),
      const Size(900, 600),
      const Size(800, 360),
    ]) {
      await pumpPhasePage(
        tester,
        page(FixtureTrafficRepository()),
        size: size,
        scale: 2,
        platform: TargetPlatform.android,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/narrow_${size.width.toInt()}_200.png',
      );

      await tapVisible(tester, find.text(appLocalizations.allApps));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('DEMO Browser'),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('traffic-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/narrow_${size.width.toInt()}_200_apps.png',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });
  testWidgets('T11 T12 A24 clear and reset confirmation scopes', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    await pumpPhasePage(tester, page(repo), size: const Size(900, 1000));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('统计选项'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('重置本次'),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('traffic-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapVisible(tester, find.text('重置本次'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('取消'));
    await tester.pumpAndSettle();
    expect(repo.actions, isEmpty);
    await tapVisible(tester, find.text('重置本次'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(repo.actions, ['resetSession']);
    await tapVisible(tester, find.text('清空统计历史'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('取消'));
    await tester.pumpAndSettle();
    expect(repo.actions, ['resetSession']);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('T16 empty offline history and storage error are renderable', (
    tester,
  ) async {
    for (final error in [null, 'storage_unavailable']) {
      await pumpPhasePage(
        tester,
        page(
          FixtureTrafficRepository(empty: true, online: false, error: error),
        ),
        size: const Size(320, 640),
      );
      await tester.pumpAndSettle();
      expect(find.text('未连接'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('period-today')));
      await tester.pumpAndSettle();
      expect(find.text('离线历史'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/offline_${error ?? 'empty'}.png',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'A21 A22 A23 app opt-in, inherited month and disable retain records',
    (tester) async {
      final repo = FixtureTrafficRepository(apps: false);
      await pumpPhasePage(tester, page(repo), size: const Size(900, 1100));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(appLocalizations.allApps));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('开启按应用记录'));
      await tester.pumpAndSettle();
      expect(repo.actions, ['apps']);
      expect(repo.data['appsEnabled'], isTrue);
      repo.data = trafficFixture();
      await tapVisible(tester, find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('period-month')));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('DEMO Browser'));
      await tester.pumpAndSettle();
      expect(
        tester
                .widget<CommonTabBar<TrafficPeriod>>(
                  find.byType(CommonTabBar<TrafficPeriod>),
                )
                .groupValue ==
            TrafficPeriod.month,
        isTrue,
      );
      expect(find.text('流量趋势'), findsOneWidget);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/app_month_details.png',
      );
      await tapVisible(tester, find.byTooltip('返回排行榜'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byTooltip('统计选项'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.widgetWithText(SwitchListTile, '按应用记录'));
      await tester.pumpAndSettle();
      expect(repo.data['appsEnabled'], isFalse);
      expect((repo.data['apps'] as Map).length, 3);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('A24 clear selected app confirmation leaves global bytes', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    final before = repo.data['global'];
    await pumpPhasePage(tester, page(repo), size: const Size(1040, 1400));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(appLocalizations.allApps));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('DEMO Browser'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('应用信息'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('清除此应用记录'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(repo.actions, ['clearApps']);
    expect((repo.data['apps'] as Map).containsKey('demo-browser'), isFalse);
    expect(repo.data['global'], same(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('T18 English narrow layout and chart keyboard semantics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          supportedLocales: testSupportedLocales,
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...testLocalizationsDelegates,
          ],
          theme: fluxoraMaterialTheme(
            ThemeData(
              fontFamily: 'HarmonyOS_Sans',
              colorScheme: fluxoraSchemeFromSeed(
                brightness: Brightness.light,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          home: RepaintBoundary(
            key: const ValueKey('english-capture'),
            child: Scaffold(
              body: Column(
                children: [
                  const Text('DEMO_DATA'),
                  Expanded(
                    child: TrafficInsightsView(
                      repository: FixtureTrafficRepository(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.trafficUsage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await captureFlutterFrame(
      tester,
      find.byKey(const ValueKey('english-capture')),
      'build/traffic_insights_v3/english_320.png',
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: testLocale,
        supportedLocales: testSupportedLocales,
        localizationsDelegates: testLocalizationsDelegates,
        home: Scaffold(
          body: TrafficChart(
            points: const [TrafficPoint('Observed', TrafficBytes(100, 200))],
            upload: true,
            download: true,
            upColor: Colors.teal,
            downColor: Colors.purple,
            emptyLabel: 'No samples',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.textContaining('100 B'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('T04 disposal stops UI reads and preserves repository', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    await pumpPhasePage(tester, page(repo));
    await tester.pumpAndSettle();
    final before = repo.reads;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
    expect(repo.reads, before);
    expect(repo.actions, isEmpty);
    await pumpPhasePage(tester, page(repo));
    await tester.pumpAndSettle();
    expect(repo.reads, before + 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A24 app history and status survive clearing global history', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    repo.data['global'] = trafficFixture(empty: true)['global'];
    await pumpPhasePage(
      tester,
      page(repo),
      size: const Size(900, 1000),
      reduceMotion: false,
    );
    await tester.pumpAndSettle();
    final reads = repo.reads;
    await tapVisible(tester, find.byKey(const ValueKey('period-month')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(appLocalizations.allApps));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('DEMO Browser'), findsOneWidget);
    expect(find.byTooltip('部分记录，仅统计已观察到的流量'), findsOneWidget);
    expect(find.text('尚未记录'), findsNothing);
    await tapVisible(tester, find.byTooltip(appLocalizations.uiPreviousPeriod));
    await tester.pumpAndSettle();
    expect(find.text('DEMO Browser'), findsOneWidget);
    expect(repo.reads, reads);
    expect(repo.actions, isEmpty);
    final previousMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month - 1,
    );
    final periodLabel = '${previousMonth.year}年${previousMonth.month}月';
    expect(find.text(periodLabel), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('刷新'),
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('traffic-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapVisible(tester, find.byTooltip('刷新'));
    await tester.pumpAndSettle();
    expect(repo.reads, reads + 1);
    await tester.scrollUntilVisible(
      find.text(periodLabel),
      -250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('traffic-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text(periodLabel), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
