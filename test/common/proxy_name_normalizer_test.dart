import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/proxy_name_normalizer.dart';
import 'package:yaml/yaml.dart';

void main() {
  test(
    'background-update preflight accepts supported provider and YAML shapes',
    () async {
      final documents = [
        '\uFEFFproxy-providers: {}',
        'dns: {enable: true}',
        'rules: [MATCH, DIRECT]',
        'rule-providers: {}',
        '''
custom-metadata: &metadata
  vendor-field: retained
proxies:
  - name: fixture
    type: socks5
    server: 127.0.0.1
    port: 1080
    <<: *metadata
''',
      ];
      for (final document in documents) {
        final normalized = await normalizeDuplicateProxyNames(
          document,
          requireConfig: true,
        );
        expect(normalized.content, document);
        expect(normalized.renamedCount, 0);
      }
    },
  );

  test('renames collisions and keeps every group member reachable', () async {
    const input = '''
proxies:
  - {name: DIRECT, type: socks5, server: direct-node.test, port: 1080}
  - {name: Tokyo, type: socks5, server: one.test, port: 1080}
  - {name: Tokyo, type: socks5, server: two.test, port: 1080}
proxy-groups:
  - name: Select
    type: select
    proxies: [DIRECT, Tokyo]
''';

    final normalized = await normalizeDuplicateProxyNames(input);
    final config = loadYaml(normalized.content) as YamlMap;
    final proxies = (config['proxies'] as YamlList)
        .cast<YamlMap>()
        .map((proxy) => proxy['name'])
        .toList();
    final members =
        ((config['proxy-groups'] as YamlList).single as YamlMap)['proxies']
            as YamlList;

    expect(normalized.renamedCount, 2);
    expect(proxies, ['DIRECT (2)', 'Tokyo', 'Tokyo (2)']);
    expect(members, ['DIRECT', 'DIRECT (2)', 'Tokyo', 'Tokyo (2)']);
  });

  test('leaves a config with unique names byte-for-byte unchanged', () async {
    const input = '''
proxies:
  - {name: Tokyo, type: socks5, server: one.test, port: 1080}
proxy-groups: [{name: Select, type: select, proxies: [Tokyo]}]
''';

    final normalized = await normalizeDuplicateProxyNames(input);

    expect(normalized.content, input);
    expect(normalized.renamedCount, 0);
  });

  test(
    'normalizes script-generated duplicate names and keeps references valid',
    () {
      final source = <String, dynamic>{
        'proxies': [
          {'name': 'Hong Kong', 'type': 'socks5', 'server': 'one.test'},
          {'name': 'Hong Kong', 'type': 'socks5', 'server': 'two.test'},
        ],
        'proxy-groups': [
          {
            'name': 'Auto',
            'type': 'url-test',
            'proxies': ['Hong Kong'],
          },
        ],
      };

      final normalized = normalizeDuplicateProxyNamesInConfig(source);

      expect(normalized.renamedCount, 1);
      expect(
        (normalized.config['proxies'] as List)
            .map((proxy) => proxy['name'])
            .toList(),
        ['Hong Kong', 'Hong Kong (2)'],
      );
      expect(
        ((normalized.config['proxy-groups'] as List).single as Map)['proxies'],
        ['Hong Kong', 'Hong Kong (2)'],
      );
      expect((source['proxies'] as List).last['name'], 'Hong Kong');
    },
  );

  test('does not copy configs without duplicate node names', () {
    final config = <String, dynamic>{
      'proxies': [
        {'name': 'Hong Kong'},
        {'name': 'Singapore'},
      ],
    };

    final normalized = normalizeDuplicateProxyNamesInConfig(config);

    expect(normalized.config, same(config));
    expect(normalized.renamedCount, 0);
  });

  for (final fixture in [
    (
      ['Node', 'Node', 'Node (2)', 'Node'],
      ['Node', 'Node (2)', 'Node (2) (2)', 'Node (3)'],
    ),
    (
      ['Node (2)', 'Node', 'Node', 'Node (4)', 'Node', 'Node'],
      ['Node (2)', 'Node', 'Node (3)', 'Node (4)', 'Node (5)', 'Node (6)'],
    ),
    (
      ['DIRECT (2)', 'DIRECT', 'DIRECT', 'DIRECT (3)', 'DIRECT'],
      [
        'DIRECT (2)',
        'DIRECT (3)',
        'DIRECT (4)',
        'DIRECT (3) (2)',
        'DIRECT (5)',
      ],
    ),
  ]) {
    test('preserves collision order for ${fixture.$1}', () {
      final source = <String, dynamic>{
        'proxies': [
          for (var i = 0; i < fixture.$1.length; i++)
            {
              'name': fixture.$1[i],
              'port': i,
              'extra': {'udp': true},
            },
        ],
        'proxy-groups': [
          {'name': 'Select', 'proxies': fixture.$1.toSet().toList()},
        ],
      };
      final result = normalizeDuplicateProxyNamesInConfig(source);
      final nodes = result.config['proxies'] as List;
      expect(nodes.map((n) => n['name']), fixture.$2);
      expect(
        nodes.map((n) => n['port']),
        List.generate(nodes.length, (i) => i),
      );
      expect((source['proxies'] as List).map((n) => n['name']), fixture.$1);
      final expectedMembers = <String>{};
      for (final original in fixture.$1.toSet()) {
        expectedMembers.add(original);
        for (var i = 0; i < fixture.$1.length; i++) {
          if (fixture.$1[i] == original) expectedMembers.add(fixture.$2[i]);
        }
      }
      expect(
        (result.config['proxy-groups'] as List).single['proxies'],
        expectedMembers.toList(),
      );
      (nodes.first['extra'] as Map)['udp'] = false;
      expect((source['proxies'] as List).first['extra']['udp'], isTrue);
    });
  }

  test('large duplicate run keeps every node and group reference in order', () {
    final source = <String, dynamic>{
      'proxies': List.generate(5000, (i) => {'name': '東京', 'port': i}),
      'proxy-groups': [
        {
          'name': 'Select',
          'proxies': ['東京', 'DIRECT', '東京'],
        },
      ],
    };
    final result = normalizeDuplicateProxyNamesInConfig(source);
    final expected = ['東京', for (var i = 2; i <= 5000; i++) '東京 ($i)'];
    expect(result.renamedCount, 4999);
    expect((result.config['proxies'] as List).map((n) => n['name']), expected);
    expect((result.config['proxy-groups'] as List).single['proxies'], [
      ...expected,
      'DIRECT',
    ]);
    expect((source['proxies'] as List).map((n) => n['name']).toSet(), {'東京'});
  });
}
