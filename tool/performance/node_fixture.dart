import 'dart:convert';

/// Deterministic, non-routable input shared by the native and Flutter runners.
class NodeScaleFixture {
  NodeScaleFixture(this.count) {
    if (count < 1) throw ArgumentError.value(count, 'count');
  }

  final int count;

  late final List<Map<String, dynamic>> nodes = [
    for (var i = 0; i < count; i++)
      {
        'name': 'Node-${(count - i).toString().padLeft(5, '0')}',
        'type': i.isEven ? 'trojan' : 'vless',
        'server': 'node-$i.example.invalid',
        'port': 443,
        if (i.isEven) 'password': 'synthetic-only-$i',
        if (i.isOdd) 'uuid': '00000000-0000-4000-8000-000000000000',
        'skip-cert-verify': false,
      },
  ];

  late final Map<String, dynamic> config = {
    'proxies': nodes,
    'proxy-groups': [
      for (var i = 0; i < 4; i++)
        {
          'name': 'Group-$i',
          'type': 'select',
          'proxies': nodes.map((node) => node['name']).toList(),
        },
    ],
    'rules': ['MATCH,Group-0'],
  };

  late final String json = jsonEncode(config);

  // Generate block YAML outside the timed operations; do not time our encoder.
  late final String yaml = (() {
    final text = StringBuffer('proxies:\n');
    for (final node in nodes) {
      var first = true;
      for (final entry in node.entries) {
        text.writeln(
          '${first ? '  - ' : '    '}${entry.key}: ${jsonEncode(entry.value)}',
        );
        first = false;
      }
    }
    text.writeln('proxy-groups:');
    for (var i = 0; i < 4; i++) {
      text.writeln('  - name: Group-$i\n    type: select\n    proxies:');
      for (final node in nodes) {
        text.writeln('      - ${jsonEncode(node['name'])}');
      }
    }
    return '$text'
        'rules:\n  - MATCH,Group-0\n';
  })();
}

Map<String, Object> nodeSampleSummary(List<int> raw) {
  if (raw.isEmpty) throw ArgumentError('At least one sample is required.');
  final sorted = [...raw]..sort();
  int percentile(double quantile) =>
      sorted[(quantile * sorted.length).ceil().clamp(1, sorted.length) - 1];
  return {
    'samples_us': raw,
    'p50_us': percentile(.50),
    'p95_us': percentile(.95),
    'p99_us': percentile(.99),
    'sample_count': raw.length,
  };
}
