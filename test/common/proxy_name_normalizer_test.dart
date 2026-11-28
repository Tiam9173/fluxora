import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/proxy_name_normalizer.dart';
import 'package:yaml/yaml.dart';

void main() {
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
}
