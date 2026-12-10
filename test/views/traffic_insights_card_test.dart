import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/views/dashboard/widgets/traffic_detail.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/widgets/tab.dart';

import '../support/phase_acceptance.dart';
import '../support/traffic_fixture.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  Widget home(FixtureTrafficRepository repo) => Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Material(child: Text('DEMO_DATA · Flutter render')),
        const Padding(padding: EdgeInsets.all(20), child: Text('Fluxora · 首页')),
        Center(
          child: FilledButton(
            onPressed: () => unawaited(
              showTrafficDetailDialog(context: context, repository: repo),
            ),
            child: const Text('流量统计'),
          ),
        ),
      ],
    ),
  );
  Finder scroll() => find
      .descendant(
        of: find.byKey(const ValueKey('traffic-scroll')),
        matching: find.byType(Scrollable),
      )
      .first;
  Future<void> tap(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(target, 200, scrollable: scroll());
    }
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('card overlay ${platform.name} ${brightness.name}', (
        tester,
      ) async {
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        final repo = FixtureTrafficRepository();
        await pumpPhasePage(
          tester,
          home(repo),
          size: mobile ? const Size(390, 844) : const Size(1280, 900),
          platform: platform,
          brightness: brightness,
          reduceMotion: false,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('流量统计'));
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
        expect(find.byType(TrafficInsightsCard), findsOneWidget);
        expect(find.byType(TrafficInsightsView), findsOneWidget);
        expect(find.text('Fluxora · 首页'), findsOneWidget);
        final bounds = tester.getRect(
          find.byKey(const ValueKey('traffic-insights-card')),
        );
        expect(bounds.width, lessThan(tester.view.physicalSize.width));
        expect(bounds.height, lessThan(tester.view.physicalSize.height));
        await tap(tester, find.byKey(const ValueKey('period-week')));
        expect(
          tester
              .widget<CommonTabBar<TrafficPeriod>>(
                find.byType(CommonTabBar<TrafficPeriod>),
              )
              .groupValue,
          TrafficPeriod.week,
        );
        expect(find.text('原始字节明细'), findsNothing);
        expect(find.text('代理用量提醒'), findsNothing);
        expect(find.text('统计范围与准确性'), findsNothing);
        expect(find.textContaining('Core X'), findsNothing);
        expect(repo.actions, isEmpty);
        expect(tester.takeException(), isNull);
        await capturePhasePage(
          tester,
          'card_${platform.name}_${brightness.name}',
        );
        await tap(tester, find.text(appLocalizations.allApps));
        await tap(tester, find.text('DEMO Browser'));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('traffic-search')), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TrafficInsightsCard), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TrafficInsightsCard), findsNothing);
        await tester.tap(find.text('流量统计'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(3, 3));
        await tester.pumpAndSettle();
        expect(find.byType(TrafficInsightsCard), findsNothing);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('duplicate entry, settings, pause and close stay in one card', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    await pumpPhasePage(tester, home(repo), size: const Size(960, 720));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(FilledButton));
    unawaited(showTrafficDetailDialog(context: context, repository: repo));
    unawaited(showTrafficDetailDialog(context: context, repository: repo));
    await tester.pumpAndSettle();
    expect(find.byType(TrafficInsightsCard), findsOneWidget);
    await tap(tester, find.byTooltip('统计选项'));
    await tap(tester, find.byKey(const ValueKey('traffic-recording-switch')));
    expect(repo.data['enabled'], isFalse);
    expect((repo.data['apps'] as Map).length, 3);
    await capturePhasePage(tester, 'card_settings_paused');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TrafficInsightsCard), findsOneWidget);
    await tap(tester, find.byTooltip('关闭'));
    expect(find.byType(TrafficInsightsCard), findsNothing);
    final reads = repo.reads;
    await tester.pump(const Duration(seconds: 30));
    expect(repo.reads, reads);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('320px card with large text and keyboard remains scrollable', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository();
    await pumpPhasePage(
      tester,
      home(repo),
      size: const Size(320, 640),
      scale: 2,
      platform: TargetPlatform.android,
      viewInsets: const EdgeInsets.only(bottom: 190),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('流量统计'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tap(tester, find.text(appLocalizations.allApps));
    await tap(tester, find.byKey(const ValueKey('traffic-search')));
    await tester.enterText(
      find.byKey(const ValueKey('traffic-search')),
      'DEMO',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'card_large_text_keyboard');
    await tester.pumpWidget(const SizedBox());
  });
}
