// Bounded, opt-in host benchmarks. These measure production data operations,
// not release UI frame times: FLUXORA_COMPREHENSIVE_BENCH=1 flutter test ...
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'bounded comprehensive production workloads',
    () async {
      final rows = <Map<String, Object?>>[];
      Future<void> sample(
        String name,
        int size,
        Future<int> Function() run,
        int expected,
      ) async {
        final cold = Stopwatch()..start();
        final first = await run();
        cold.stop();
        expect(first, expected);
        for (var i = 0; i < 3; i++) {
          expect(await run(), expected);
        }
        final times = <int>[];
        for (var i = 0; i < 15; i++) {
          final watch = Stopwatch()..start();
          final value = await run();
          watch.stop();
          expect(value, expected);
          times.add(watch.elapsedMicroseconds);
        }
        times.sort();
        final row = <String, Object?>{
          'operation': name,
          'size': size,
          'samples': times.length,
          'cold_us': cold.elapsedMicroseconds,
          'p50_us': times[times.length ~/ 2],
          'p95_us': times[(times.length * .95).ceil() - 1],
          'max_us': times.last,
          'samples_us': times,
        };
        rows.add(row);
        // ignore: avoid_print
        print(jsonEncode(row));
      }

      for (final count in [1000, 5000]) {
        Map<String, dynamic> config(bool changed) => {
          'proxies': [
            for (var i = 0; i < count; i++)
              {
                'name': 'node-$i',
                'type': 'ss',
                'server': 'host-$i.example.test',
                'port': changed && i < 300 ? 8443 : 443,
                'cipher': 'aes-128-gcm',
                'password': 'synthetic-credential-$i',
              },
          ],
          'proxy-groups': [
            {
              'name': 'Main',
              'type': 'select',
              'proxies': [for (var i = 0; i < count; i++) 'node-$i'],
            },
          ],
          'rules': ['MATCH,Main'],
        };
        final before = config(false), after = config(true);
        final encoded = jsonEncode(before);
        await sample(
          'config-diff',
          count,
          () async => diffConfigs(before, after).totalChanges,
          300,
        );
        await sample(
          'config-preflight',
          count,
          () async => preflightConfig(encoded).errorCount,
          0,
        );
        final baseRules = [
          for (var i = 0; i < count; i++) 'DOMAIN,base$i.example.test,DIRECT',
          'MATCH,DIRECT',
        ];
        final member = AggregateMemberConfig(
          profile: const Profile(
            id: 'bench',
            label: 'bench',
            autoUpdateDuration: Duration.zero,
          ),
          alias: 'bench',
          config: {
            'rules': [
              for (var i = 0; i < count; i++)
                'DOMAIN,base$i.example.test,DIRECT',
              for (var i = 0; i < count; i++)
                'DOMAIN,member$i.example.test,DIRECT',
              for (var i = 0; i < count; i++)
                'DOMAIN,member$i.example.test,DIRECT',
            ],
          },
        );
        await sample('aggregate-rules', count, () async {
          final raw = <String, dynamic>{'rules': List<String>.of(baseRules)};
          await mergeAggregateMembers(
            raw,
            [member],
            resolveRuleProviderPath: (_, _) async => null,
            log: (_) {},
          );
          final result = raw['rules'] as List;
          if (result.last != 'MATCH,DIRECT') {
            throw StateError('Rule order changed');
          }
          return result.length;
        }, count * 2 + 1);
      }

      for (final count in [256, 2048]) {
        final events = [
          for (var i = 0; i < count; i++)
            TrackerInfo(
              id: '$i',
              start: DateTime.utc(2026),
              metadata: const Metadata(),
              chains: const ['DIRECT'],
              rule: 'MATCH',
              rulePayload: '',
            ),
        ];
        final publications = <int>[];
        await sample('connection-history-burst', count, () async {
          globalState.appState = AppState(
            viewSize: Size.zero,
            brightness: Brightness.dark,
            version: 1,
            requests: FixedList(maxLength),
            logs: FixedList(maxLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          );
          final container = ProviderContainer();
          var updates = 0;
          container.listen(requestsProvider, (_, _) => updates++);
          final requests = container.read(requestsProvider.notifier);
          for (final event in events) {
            requests.addRequest(event);
          }
          await Future<void>.delayed(Duration.zero);
          final result = container.read(requestsProvider).list;
          if (result.first.id != '${count - math.min(count, maxLength)}' ||
              result.last.id != '${count - 1}') {
            throw StateError('History lost');
          }
          publications.add(updates);
          container.dispose();
          return result.length;
        }, math.min(count, maxLength));
        rows.last['notifications'] = publications;
      }

      final directory = await Directory.systemTemp.createTemp('fluxora_perf_');
      try {
        final file = File('${directory.path}/preferences.json');
        final store = PortablePrefsStore(file);
        final value = List.filled(512 * 1024, 'x').join();
        var revision = 0;
        await sample('portable-write-flushed', value.length, () async {
          final next = '$value${revision++}';
          if (!await store.setValue('String', 'flutter.fixture', next)) {
            throw StateError('Write failed');
          }
          final restored = jsonDecode(await file.readAsString()) as Map;
          return restored['flutter.fixture'] == next ? 1 : 0;
        }, 1);
      } finally {
        await directory.delete(recursive: true);
      }
      final label = Platform.environment['FLUXORA_BENCH_LABEL'] ?? 'sample';
      if (!RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(label)) {
        throw ArgumentError(label);
      }
      final file = File('build/comprehensive/$label.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'mode': 'Flutter test host JIT; not release frame timing',
          'dart': Platform.version,
          'platform': Platform.operatingSystem,
          'rss_at_end_bytes': ProcessInfo.currentRss,
          'rows': rows,
        }),
      );
    },
    skip: Platform.environment['FLUXORA_COMPREHENSIVE_BENCH'] != '1',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
