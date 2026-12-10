import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/traffic_detail.dart';
import 'package:fluxora/views/traffic_insights/traffic_chart.dart';
import 'package:fluxora/views/traffic_insights/traffic_composition.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_live_panel.dart';

import '../support/phase_acceptance.dart';
import '../support/traffic_fixture.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  void seedRates() {
    final now = DateTime.now().millisecondsSinceEpoch;
    globalState.appState = globalState.appState.copyWith(
      runTime: 9368000,
      traffics: FixedList(
        60,
        list: [
          for (var i = 0; i < 60; i++)
            Traffic(
              up: (1400000 + (math.sin(i / 5) + 1) * 2200000).toInt(),
              down: (2000000 + (math.sin(i / 7) + 1) * 3800000).toInt(),
            )..id = now - (59 - i) * 1000,
        ],
      ),
      totalTraffic: Traffic(up: 40000000, down: 80000000),
    );
  }

  Widget home(FixtureTrafficRepository repo) => Column(
    children: [
      const Material(child: Text('DEMO_DATA · Flutter render')),
      const Padding(padding: EdgeInsets.all(20), child: Text('Fluxora · 首页')),
      Builder(
        builder: (context) => FilledButton(
          onPressed: () => unawaited(
            showTrafficDetailDialog(context: context, repository: repo),
          ),
          child: const Text('流量统计'),
        ),
      ),
    ],
  );

  Future<void> tap(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        -200,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('traffic-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.android,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('distinct periods ${platform.name} ${brightness.name}', (
        tester,
      ) async {
        seedRates();
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        final repo = FixtureTrafficRepository();
        await pumpPhasePage(
          tester,
          home(repo),
          size: mobile ? const Size(390, 844) : const Size(1280, 900),
          brightness: brightness,
          platform: platform,
          reduceMotion: false,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('流量统计'));
        await tester.pumpAndSettle();
        expect(find.text('实时'), findsOneWidget);
        expect(find.byType(TrafficRateChart), findsOneWidget);
        expect(find.text('连接时长'), findsOneWidget);
        expect(find.text('02:36:08'), findsOneWidget);
        await capturePhasePage(
          tester,
          'live_${platform.name}_${brightness.name}',
        );
        final reads = repo.reads;
        for (final period in [
          TrafficPeriod.today,
          TrafficPeriod.week,
          TrafficPeriod.month,
          TrafficPeriod.all,
        ]) {
          await tap(tester, find.byKey(ValueKey('period-${period.name}')));
          expect(find.byType(TrafficRateChart), findsNothing);
          if (period == TrafficPeriod.week) {
            expect(
              tester.widget<TrafficChart>(find.byType(TrafficChart)).stacked,
              isTrue,
            );
            expect(find.text('每日用量'), findsOneWidget);
          }
          if (period == TrafficPeriod.today) {
            expect(find.text('时段分布'), findsOneWidget);
          }
          if (period == TrafficPeriod.month) {
            expect(
              find.descendant(
                of: find.byType(TrafficComposition),
                matching: find.text(appLocalizations.download),
              ),
              findsWidgets,
            );
            expect(
              tester
                  .widget<TrafficComposition>(find.byType(TrafficComposition))
                  .lifetime,
              isFalse,
            );
          }
          if (period == TrafficPeriod.all) {
            expect(find.text('累计总流量'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
          await capturePhasePage(
            tester,
            '${period.name}_${platform.name}_${brightness.name}',
          );
        }
        expect(repo.reads, reads);
        expect(repo.actions, isEmpty);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets(
    'live updates when recording is off; stale and stopped rates are distinct',
    (tester) async {
      seedRates();
      final repo = FixtureTrafficRepository()..data['enabled'] = false;
      var now = DateTime.now();
      await pumpPhasePage(
        tester,
        TrafficInsightsView(repository: repo, now: () => now),
        size: const Size(1040, 1100),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TrafficLivePanel)),
      );
      final sample = Traffic(up: 1048576, down: 2097152)
        ..id = now.millisecondsSinceEpoch;
      container.read(trafficsProvider.notifier).addTraffic(sample);
      await tester.pumpAndSettle();
      expect(find.text('1.00 MiB/s'), findsOneWidget);
      expect(find.text('2.00 MiB/s'), findsOneWidget);
      final reads = repo.reads;
      now = now.add(const Duration(seconds: 6));
      container.read(runTimeProvider.notifier).value = 9374000;
      await tester.pumpAndSettle();
      expect(find.text('等待采样'), findsOneWidget);
      expect(find.text('1.00 MiB/s'), findsNothing);
      expect(repo.reads, reads);
      container.read(runTimeProvider.notifier).value = null;
      await tester.pumpAndSettle();
      expect(find.text('未连接'), findsOneWidget);
      expect(find.text('0 B/s'), findsNWidgets(3));
      expect(
        tester.widget<TrafficRateChart>(find.byType(TrafficRateChart)).samples,
        isEmpty,
      );
      expect(repo.actions, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('live session reset preserves rates and period history', (
    tester,
  ) async {
    seedRates();
    final repo = FixtureTrafficRepository();
    final history = repo.data['global'];
    await pumpPhasePage(
      tester,
      TrafficInsightsView(repository: repo),
      size: const Size(1040, 1100),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('重置本次'));
    await tap(tester, find.text(appLocalizations.confirm));
    expect(repo.actions, ['resetSession']);
    expect(repo.data['global'], same(history));
    expect(
      tester.widget<TrafficRateChart>(find.byType(TrafficRateChart)).samples,
      isNotEmpty,
    );
    expect(find.text('0 B'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('live and monthly card at 320px with 200 percent text', (
    tester,
  ) async {
    seedRates();
    await pumpPhasePage(
      tester,
      home(FixtureTrafficRepository()),
      size: const Size(320, 640),
      scale: 2,
      platform: TargetPlatform.android,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('流量统计'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'live_large_text');
    await tap(tester, find.byKey(const ValueKey('period-month')));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(TrafficComposition));
    await tester.pumpAndSettle();
    await capturePhasePage(tester, 'month_large_text');
    await tester.pumpWidget(const SizedBox());
  });
}
