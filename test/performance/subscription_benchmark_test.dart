// Bounded opt-in host benchmark; never measures a live subscription or core.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/proxy_name_normalizer.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:yaml/yaml.dart';

import '../support/manual_profile_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'bounded subscription production workloads',
    () async {
      final rows = <Map<String, Object?>>[];
      Future<void> sample(
        String operation,
        int size,
        Future<Map<String, int>> Function() run,
      ) async {
        for (var i = 0; i < 3; i++) {
          await run();
        }
        final samples = [for (var i = 0; i < 15; i++) await run()];
        final sorted = samples.map((s) => s['us']!).toList()..sort();
        rows.add({
          'operation': operation,
          'size': size,
          'samples': samples,
          'p50_us': sorted[sorted.length ~/ 2],
          'p95_us': sorted[(sorted.length * .95).ceil() - 1],
          'max_us': sorted.last,
        });
      }

      for (final count in [100, 500, 1000, 5000]) {
        for (final duplicate in [false, true]) {
          final source = <String, dynamic>{
            'proxies': [
              for (var i = 0; i < count; i++)
                {'name': duplicate ? 'Node' : 'Node-$i', 'port': i},
            ],
            'proxy-groups': [
              {
                'name': 'Select',
                'proxies': duplicate
                    ? ['Node']
                    : [for (var i = 0; i < count; i++) 'Node-$i'],
              },
            ],
          };
          await sample(
            duplicate ? 'duplicate-names' : 'unique-names',
            count,
            () async {
              final watch = Stopwatch()..start();
              final result = normalizeDuplicateProxyNamesInConfig(source);
              watch.stop();
              expect(result.renamedCount, duplicate ? count - 1 : 0);
              final nodes = result.config['proxies'] as List;
              expect(nodes.map((n) => n['name']).toSet(), hasLength(count));
              expect(
                nodes.last['name'],
                duplicate ? 'Node ($count)' : 'Node-${count - 1}',
              );
              expect(
                (result.config['proxy-groups'] as List).single['proxies'],
                nodes.map((n) => n['name']).toList(),
              );
              expect(
                (source['proxies'] as List).last['name'],
                duplicate ? 'Node' : 'Node-${count - 1}',
              );
              return {'us': watch.elapsedMicroseconds};
            },
          );
        }
      }

      final fixture = ManualProfileFixture('subscription-bench');
      await fixture.init();
      try {
        for (final count in [100, 200, 500, 1000, 5000]) {
          final selected = {for (var i = 0; i < count ~/ 2; i++) 'node-$i'};
          await sample('manual-batch-delete', count, () async {
            await fixture.seed(count);
            final io = CountedStoreFile(fixture.storeFile);
            final watch = Stopwatch()..start();
            final result = await io.track(
              () => ManualProxyHelper.deleteProxiesFromProfile(
                fixture.profile,
                selected,
              ),
            );
            watch.stop();
            expect(result.removed, count ~/ 2);
            expect(fixture.core.validations, 1);
            final stored = await fixture.readStore();
            final config =
                loadYaml(await fixture.configFile.readAsString()) as Map;
            expect(stored, hasLength(count ~/ 2));
            expect(config['proxies'], stored);
            expect(stored.map((p) => p['name']), [
              for (var i = count ~/ 2; i < count; i++) 'node-$i',
            ]);
            return {
              'us': watch.elapsedMicroseconds,
              'reads': io.reads,
              'writes': io.writes,
            };
          });
        }
      } finally {
        await fixture.dispose();
      }
      final label = Platform.environment['FLUXORA_BENCH_LABEL'] ?? 'sample';
      if (!RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(label)) {
        throw ArgumentError(label);
      }
      final outputPath = Platform.environment['FLUXORA_BENCH_OUTPUT'];
      final file = File(
        outputPath ?? 'build/comprehensive-subscriptions/$label.json',
      );
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'mode':
              'Flutter host JIT; synthetic data, real temporary file I/O, Fake Core validation; not release or VPN latency',
          'dart': Platform.version,
          'platform': Platform.operatingSystem,
          'rows': rows,
        }),
      );
    },
    skip: Platform.environment['FLUXORA_SUBSCRIPTION_BENCH'] != '1',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
