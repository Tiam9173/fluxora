import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/proxy_name_normalizer.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';

void main() {
  const output = String.fromEnvironment('NODE_AUDIT_BENCHMARK');
  test(
    'bounded 1k 5k 10k node import and normalization',
    () async {
      final rows = <Map<String, Object>>[];
      for (final count in [1000, 5000, 10000]) {
        final config = <String, dynamic>{
          'proxies': [
            for (var i = 0; i < count; i++)
              {
                'name': 'Node-$i',
                'type': 'trojan',
                'server': 'node-$i.example.invalid',
                'port': 443,
                'password': 'synthetic-only-$i',
                'skip-cert-verify': false,
              },
          ],
          'proxy-groups': [
            {
              'name': 'Main',
              'type': 'select',
              'proxies': [for (var i = 0; i < count; i++) 'Node-$i'],
            },
          ],
          'rules': ['MATCH,Main'],
        };
        final json = jsonEncode(config);
        for (final operation in ['json-import', 'duplicate-normalization']) {
          final duplicate = <String, dynamic>{
            'proxies': [
              for (final node in config['proxies'] as List)
                {...node as Map<String, dynamic>, 'name': 'Node'},
            ],
            'proxy-groups': [
              {
                'name': 'Main',
                'type': 'select',
                'proxies': ['Node'],
              },
            ],
          };
          final samples = <int>[];
          final rssBefore = ProcessInfo.currentRss;
          for (var iteration = 0; iteration < 18; iteration++) {
            final watch = Stopwatch()..start();
            final result = operation == 'json-import'
                ? ManualProxyHelper.parseMultipleLinks(json)
                : normalizeDuplicateProxyNamesInConfig(
                        duplicate,
                      ).config['proxies']
                      as List;
            watch.stop();
            expect(result, hasLength(count));
            expect(
              result.last['name'],
              operation == 'json-import'
                  ? 'Node-${count - 1}'
                  : 'Node ($count)',
            );
            if (iteration >= 3) samples.add(watch.elapsedMicroseconds);
          }
          final sorted = [...samples]..sort();
          rows.add({
            'operation': operation,
            'nodes': count,
            'inputBytes': utf8.encode(json).length,
            'samples_us': samples,
            'p50_us': sorted[7],
            'p95_us': sorted[14],
            'processRssBefore': rssBefore,
            'processRssAfter': ProcessInfo.currentRss,
          });
        }
      }
      final file = File(output);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'mode':
              'Flutter host JIT; synthetic nodes; 3 warmups and 15 samples; RSS includes VM and GC, not retained allocations',
          'platform': Platform.operatingSystem,
          'dart': Platform.version,
          'rows': rows,
        }),
      );
    },
    skip: output.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
