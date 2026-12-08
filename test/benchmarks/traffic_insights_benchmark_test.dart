import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import '../support/phase_acceptance.dart';
import '../support/traffic_fixture.dart';

// Synthetic data and isolated Debug widget timings, not device frame rates.
void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  testWidgets(
    '256 apps: repeatable open, period, ranking and scroll workload',
    (tester) async {
      final samples = <Map<String, int>>[];
      for (var run = 0; run < 7; run++) {
        final repo = FixtureTrafficRepository();
        final template = (repo.data['apps'] as Map)['demo-browser'] as Map;
        repo.data['apps'] = {
          for (var i = 0; i < 256; i++)
            'demo-$i': {...template, 'key': 'demo-$i', 'name': 'DEMO App $i'},
        };
        final watch = Stopwatch()..start();
        await pumpPhasePage(
          tester,
          TrafficInsightsView(repository: repo),
          size: const Size(1280, 900),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final open = watch.elapsedMicroseconds;
        watch.reset();
        await tester.tap(find.byKey(const ValueKey('period-month')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final period = watch.elapsedMicroseconds;
        watch.reset();
        await tester.scrollUntilVisible(
          find.text('应用'),
          200,
          scrollable: find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(find.text('应用'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final ranking = watch.elapsedMicroseconds;
        watch.reset();
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -600));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final scroll = watch.elapsedMicroseconds;
        expect(tester.takeException(), isNull);
        final ledger = TrafficLedger.fromJson(repo.data);
        watch.reset();
        for (var j = 0; j < 3; j++) {
          for (final app in ledger.apps) {
            ledger.report(
              TrafficRange(TrafficPeriod.month, DateTime.now()),
              app: app,
            );
          }
        }
        samples.add({
          'open_us': open,
          'period_us': period,
          'ranking_us': ranking,
          'scroll_us': scroll,
          'reports_256x3_us': watch.elapsedMicroseconds,
          'reads': repo.reads,
          'mounted_app_labels': find
              .textContaining('DEMO App')
              .evaluate()
              .length,
        });
        await tester.pumpWidget(const SizedBox());
      }
      final label = Platform.environment['TRAFFIC_BENCH_LABEL'] ?? 'after';
      final report = jsonEncode({
        'mode': 'isolated Debug widget; synthetic data; not frame timings',
        'warm_samples': samples.skip(1).toList(),
        'cold': samples.first,
      });
      // ignore: avoid_print
      print('TRAFFIC_BENCH $label $report');
      await tester.runAsync(() async {
        final file = File('build/traffic_insights_v3/${label}_benchmark.json');
        await file.parent.create(recursive: true);
        await file.writeAsString(report);
      });
    },
  );
}
