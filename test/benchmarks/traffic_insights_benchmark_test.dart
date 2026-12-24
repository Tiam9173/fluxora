import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_analysis.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/traffic_application.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import '../support/phase_acceptance.dart';
import '../support/traffic_fixture.dart';

// Synthetic data and isolated Debug widget timings, not device frame rates.
void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  test('synthetic 100/500/1000 apps and 1k/5k/10k connection index', () async {
    int median(List<int> values) {
      final sorted = [...values]..sort();
      return sorted[sorted.length ~/ 2];
    }

    final appResults = <Map<String, int>>[];
    for (final count in [100, 500, 1000]) {
      final repo = FixtureTrafficRepository();
      final template =
          (repo.data['apps'] as Map)['demo-browser'] as Map<String, dynamic>;
      repo.data['apps'] = {
        for (var i = 0; i < count; i++)
          'synthetic-$i': {
            ...template,
            'key': 'synthetic-$i',
            'name': 'Synthetic app $i',
          },
      };
      final ledger = TrafficLedger.fromJson(repo.data);
      final range = TrafficRange(TrafficPeriod.month, DateTime.now());
      final rankingSamples = <int>[];
      final comparisonSamples = <int>[];
      for (var round = 0; round < 7; round++) {
        var watch = Stopwatch()..start();
        final ranked = ledger.appReports(range);
        rankingSamples.add(watch.elapsedMicroseconds);
        expect(ranked, hasLength(count));
        watch = Stopwatch()..start();
        final deltas = TrafficUsageAnalysis.compareApps(
          ledger,
          range,
          now: DateTime.now(),
        );
        comparisonSamples.add(watch.elapsedMicroseconds);
        expect(deltas, hasLength(count));
      }
      appResults.add({
        'apps': count,
        'ranking_p50_us': median(rankingSamples),
        'comparison_p50_us': median(comparisonSamples),
      });
    }

    final connectionResults = <Map<String, int>>[];
    for (final count in [1000, 5000, 10000]) {
      final connections = [
        for (var i = 0; i < count; i++)
          TrackerInfo(
            id: 'synthetic-$i',
            start: DateTime.utc(2026, 1, 1),
            metadata: Metadata(
              uid: 1000 + i,
              processPath: 'C:\\Synthetic\\App$i.exe',
            ),
            chains: const ['DIRECT'],
            rule: 'MATCH',
            rulePayload: '',
            uploadSpeed: 0,
            downloadSpeed: 0,
          ),
      ];
      final keyCount = connections.length;
      final samples = <int>[];
      for (var round = 0; round < 7; round++) {
        final watch = Stopwatch()..start();
        final index = TrafficApplicationIndex(
          connections,
          os: 'windows',
          available: true,
        );
        expect(index.keys, hasLength(keyCount));
        for (final key in index.keys) {
          expect(
            index.forKey(key)?.observation,
            TrafficApplicationObservation.observed,
          );
        }
        samples.add(watch.elapsedMicroseconds);
      }
      connectionResults.add({
        'connections': count,
        'index_and_lookup_p50_us': median(samples),
      });
    }

    final result = jsonEncode({
      'mode': 'synthetic Flutter test Debug microbenchmark; machine-specific',
      'apps': appResults,
      'connections': connectionResults,
    });
    // ignore: avoid_print
    print('TRAFFIC_SCALE_BENCH $result');
    final outputRoot =
        Platform.environment['TRAFFIC_BENCH_DIR'] ??
        'build/traffic_insights_v3';
    await Directory(outputRoot).create(recursive: true);
    await File('$outputRoot/scale_benchmark.json').writeAsString(result);
  });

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
          find.text('全部'),
          200,
          scrollable: find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(find.text('全部'));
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
        final outputRoot =
            Platform.environment['TRAFFIC_BENCH_DIR'] ??
            'build/traffic_insights_v3';
        final file = File('$outputRoot/${label}_benchmark.json');
        await file.parent.create(recursive: true);
        await file.writeAsString(report);
      });
    },
  );
}
