import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/node_details.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';

import '../../tool/performance/node_fixture.dart';
import '../../tool/performance/node_parse_aot.dart' as parser_benchmark;

void main() {
  test('scale fixtures keep all nodes and references across JSON and YAML', () {
    for (final count in [100, 1000, 5000]) {
      final fixture = NodeScaleFixture(count);
      final parsed = decodeNodeConfig(fixture.yaml);
      final nodes = parsed['proxies'] as List;
      final names = nodes.map((node) => (node as Map)['name']).toSet();
      expect(nodes, hasLength(count));
      expect(names, hasLength(count));
      for (final group in parsed['proxy-groups'] as List) {
        expect((group as Map)['proxies'], hasLength(count));
        expect((group['proxies'] as List).every(names.contains), isTrue);
      }
      final fromJson = ManualProxyHelper.parseMultipleLinks(fixture.json);
      final fromYaml = ManualProxyHelper.parseMultipleLinks(fixture.yaml);
      expect(fromJson, nodes);
      expect(fromYaml, nodes);
    }
  });

  test(
    'sample summaries retain raw order and use nearest-rank percentiles',
    () {
      final samples = [4, 1, 3, 2];
      final summary = nodeSampleSummary(samples);
      expect(samples, [4, 1, 3, 2]);
      expect(summary['p50_us'], 2);
      expect(summary['p95_us'], 4);
      expect(summary['p99_us'], 4);
      expect(() => nodeSampleSummary([]), throwsArgumentError);
    },
  );

  test('AOT runner rejects output in the repository before measuring', () {
    final output = File('build/node-scale-forbidden.json');
    expect(
      () => parser_benchmark.main([output.absolute.path, '1']),
      throwsArgumentError,
    );
    expect(output.existsSync(), isFalse);
  });
}
