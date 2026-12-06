import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/warp_config.dart';

const _names = ['Entry [1]+`.*', 'Transit', 'Exit'];
Map<String, dynamic> _fixture() => {
  'proxy-providers': {
    'remote': {
      'type': 'inline',
      'payload': [
        for (final name in _names)
          {
            'name': name,
            'type': 'socks5',
            'server': '127.0.0.1',
            'port': 1080,
            'udp': true,
          },
      ],
    },
  },
  'proxy-groups': [
    {
      'name': 'Main',
      'type': 'select',
      'use': ['remote'],
    },
  ],
  'rules': ['MATCH,Main'],
};
Future<List<Map<String, dynamic>>> _read(Map source) async =>
    (source['payload'] as List).cast<Map<String, dynamic>>();

void main() {
  test(
    'ordinary nodes, groups and DIRECT do not read unrelated providers',
    () async {
      final raw = _fixture()
        ..['proxies'] = [
          {'name': 'local'},
        ];
      final before = jsonEncode(raw);
      await bindProviderRouteNodes(raw, [
        'local',
        'Main',
        'DIRECT',
        '',
      ], (_) => throw StateError('unnecessary read'));
      expect(jsonEncode(raw), before);
    },
  );

  test(
    'binds all selected hops with one source read and preserves sources',
    () async {
      final raw = _fixture();
      final original = jsonEncode(raw['proxy-providers']);
      var reads = 0;
      await bindProviderRouteNodes(raw, _names, (source) {
        reads++;
        return _read(source);
      });
      expect(reads, 1);
      expect(jsonEncode(raw['proxy-providers']), original);
      final groups = (raw['proxy-groups'] as List).whereType<Map>().skip(1);
      expect(groups.map((g) => g['name']), unorderedEquals(_names));
      expect(
        groups.every(
          (g) => g['hidden'] == true && g['empty-fallback'] == 'REJECT',
        ),
        true,
      );
      expect(
        groups.singleWhere((g) => g['name'] == _names.first)['filter'],
        r'\AEntry \[1\]\+\x60\.\*\z',
      );
    },
  );

  for (final failure in ['missing', 'ambiguous', 'unavailable', 'cycle']) {
    test('$failure fails before changing the configuration', () async {
      final raw = _fixture();
      final sources = raw['proxy-providers'] as Map;
      if (failure == 'ambiguous') sources['second'] = sources['remote'];
      if (failure == 'cycle') {
        final nodes = sources['remote']['payload'] as List;
        nodes[0]['dialer-proxy'] = _names.last;
        nodes[2]['dialer-proxy'] = _names.first;
      }
      final before = jsonEncode(raw);
      await expectLater(
        bindProviderRouteNodes(
          raw,
          [failure == 'missing' ? 'absent' : _names.first],
          failure == 'unavailable'
              ? (_) => Future.error(StateError('source unavailable'))
              : _read,
        ),
        throwsA(anyOf(isA<FormatException>(), isA<StateError>())),
      );
      expect(jsonEncode(raw), before);
    });
  }

  for (final scenario in [
    'two-hop',
    'three-hop',
    'multi-hop',
    'follow-chain',
    'follow-warp',
    'warp-direct',
    'warp-over-proxy',
    'proxy-over-warp',
    'both',
    'provider-group-collision',
    'provider-override',
    'provider-renamed',
  ]) {
    test('provider route: $scenario', () async {
      final raw = _fixture();
      var selectedNames = _names;
      if (scenario == 'provider-renamed') {
        raw['proxy-providers']['remote']['override'] = {
          'additional-prefix': '机场 · ',
          'override-expr': ['.name += " [脚本]"'],
        };
        selectedNames = [for (final name in _names) '机场 · $name [脚本]'];
      }
      if (scenario == 'provider-override' || scenario == 'proxy-over-warp') {
        raw['proxy-providers']['remote']['override'] = {
          'override-expr': [
            scenario == 'provider-override'
                ? '.["dialer-proxy"] = "DIRECT"'
                : '(select(.name == "Exit") | .["dialer-proxy"]) = "DIRECT"',
          ],
        };
      }
      if (scenario == 'provider-group-collision') {
        (raw['proxy-groups'] as List).single['name'] = 'remote';
        raw['rules'] = ['MATCH,remote'];
      }
      final chain = ChainProxyConfig(
        enable:
            !scenario.startsWith('warp-') &&
            scenario != 'proxy-over-warp' &&
            scenario != 'follow-warp',
        hop1Node: scenario == 'follow-chain' ? '' : selectedNames.first,
        hop2Node: scenario == 'three-hop'
            ? selectedNames[1]
            : selectedNames.last,
        hop3Node: scenario == 'three-hop' ? selectedNames.last : '',
        hopMode: scenario == 'three-hop'
            ? ChainHopMode.threeHop
            : ChainHopMode.twoHop,
        frontHops: scenario == 'multi-hop'
            ? selectedNames.take(2).toList()
            : const [],
        preventDnsLeak: false,
        preventWebRtcLeak: false,
      );
      final warp = WarpConfig(
        enable: !chain.enable || scenario == 'both',
        privateKey: base64Encode(List.filled(32, 1)),
        routingMode: scenario == 'proxy-over-warp'
            ? WarpRoutingMode.proxyOverWarp
            : scenario == 'warp-direct'
            ? WarpRoutingMode.direct
            : WarpRoutingMode.warpOverProxy,
        defaultDialerProxy: scenario == 'follow-warp'
            ? ''
            : selectedNames.first,
      );
      await bindProviderRouteNodes(
        raw,
        [
          if (chain.enable) ...[
            ...chain.effectiveFrontHops,
            chain.hop2Node,
            chain.hop3Node,
          ],
          if (warp.enable && warp.routingMode == WarpRoutingMode.warpOverProxy)
            warp.defaultDialerProxy,
        ],
        (definition) async => [
          for (final node in await _read(definition))
            {
              ...node,
              if (scenario == 'provider-renamed')
                'name': '机场 · ${node['name']} [脚本]',
            },
        ],
      );
      chain.applyToClashConfig(raw);
      warp.applyToClashConfig(raw);
      final groups = (raw['proxy-groups'] as List).whereType<Map>();
      for (final g in groups.where((g) => g[fixedProviderNodeKey] == true)) {
        expect(
          g['proxies'] ?? [],
          isEmpty,
          reason: 'a fixed provider hop must not gain an alternate exit',
        );
      }
      if (scenario == 'proxy-over-warp') {
        expect(
          raw['proxy-providers']['remote']['override']?['override-expr'],
          isNotEmpty,
          reason: 'provider nodes must also use WARP as their entry',
        );
      }
      if (scenario == 'provider-group-collision') {
        expect(
          (raw['proxy-providers'] as Map).containsKey('remote'),
          false,
          reason:
              'Mihomo creates an implicit provider for explicit group members',
        );
      }
      const fixtureDir = String.fromEnvironment('PROVIDER_ROUTE_FIXTURES');
      if (fixtureDir.isNotEmpty) {
        final dir = await Directory(fixtureDir).create(recursive: true);
        await File('${dir.path}/$scenario.json').writeAsString(jsonEncode(raw));
      }
    });
  }
}
