import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/warp_config.dart';

Map<String, dynamic> fixture() => {
  'tcp-concurrent': false,
  'unified-delay': false,
  'keep-alive-idle': 60,
  'keep-alive-interval': 30,
  'dns': {
    'enable': true,
    'enhanced-mode': 'redir-host',
    'ipv6': true,
    'nameserver': ['https://dns.example/dns-query'],
    'proxy-server-nameserver': ['tls://1.1.1.1'],
  },
  'proxies': [
    for (final name in ['Entry', 'Relay', 'Exit'])
      {
        'name': name,
        'type': 'socks5',
        'server': '127.0.0.1',
        'port': 1080,
        'udp': true,
      },
  ],
  'proxy-groups': [
    {
      'name': 'Main',
      'type': 'select',
      'proxies': ['Entry', 'Exit'],
    },
  ],
  'rules': ['MATCH,Main'],
};

const chain = ChainProxyConfig(
  enable: true,
  hop1Node: 'Entry',
  hop2Node: 'Exit',
);
const warp = WarpConfig(
  enable: true,
  privateKey: 'fixture',
  routingMode: WarpRoutingMode.direct,
);

void main() {
  test('Chain preserves explicit global settings and DNS bootstrap', () {
    final raw = fixture();
    chain.applyToClashConfig(raw);
    expect(raw['tcp-concurrent'], false);
    expect(raw['unified-delay'], false);
    expect(raw['keep-alive-idle'], 60);
    expect(raw['keep-alive-interval'], 30);
    expect(raw['dns']['enhanced-mode'], 'redir-host');
    expect(raw['dns']['proxy-server-nameserver'], ['tls://1.1.1.1']);
  });
  test(
    'invalid/missing/repeated Chain references fail without partial writes',
    () {
      for (final c in [
        chain.copyWith(hop1Node: 'Missing'),
        chain.copyWith(hop2Node: 'Missing'),
        chain.copyWith(hop2Node: 'Entry'),
        chain.copyWith(frontHops: ['Entry', 'Entry']),
      ]) {
        final raw = fixture();
        final before = jsonEncode(raw);
        expect(
          () => c.applyToClashConfig(raw),
          throwsFormatException,
          reason: jsonEncode(c.toJson()),
        );
        expect(jsonEncode(raw), before);
      }
    },
  );
  test('disabled injectors preserve user names resembling generated nodes', () {
    final raw = jsonDecode(jsonEncode(fixture())) as Map<String, dynamic>;
    (raw['proxies'] as List).addAll(<dynamic>[
      {'name': '🔗出口·User', 'type': 'socks5'},
      {'name': warp.proxyName, 'type': 'socks5'},
    ]);
    final before = jsonEncode(raw);
    chain.copyWith(enable: false).applyToClashConfig(raw);
    warp.copyWith(enable: false).applyToClashConfig(raw);
    expect(jsonEncode(raw), before);
  });
  test('generated name collisions reject rather than overwrite user nodes', () {
    for (final name in [
      '🔗出口·Exit',
      chain.dedicatedGroupName,
      warp.proxyName,
    ]) {
      final raw = fixture();
      (raw['proxies'] as List).add({'name': name, 'type': 'socks5'});
      final before = jsonEncode(raw);
      expect(
        () => name == warp.proxyName
            ? warp.applyToClashConfig(raw)
            : chain.applyToClashConfig(raw),
        throwsFormatException,
      );
      expect(jsonEncode(raw), before);
    }
  });
  test('Chain enable, repeat, disable restores all owned changes', () {
    final raw = fixture();
    final before = jsonDecode(jsonEncode(raw));
    chain.applyToClashConfig(raw);
    final once = jsonDecode(jsonEncode(raw));
    chain.applyToClashConfig(raw);
    expect(raw, once);
    chain.copyWith(enable: false).applyToClashConfig(raw);
    expect(raw, before);
  });
  for (final routing in WarpRoutingMode.values) {
    test('Chain + WARP $routing keeps the intended dialer path', () {
      final raw = fixture();
      const chained = ChainProxyConfig(
        enable: true,
        hopMode: ChainHopMode.threeHop,
        hop1Node: 'Entry',
        hop2Node: 'Relay',
        hop3Node: 'Exit',
      );
      final transit = ChainProxyConfig.transitShadowName('Relay');
      final w = warp.copyWith(
        routingMode: routing,
        defaultDialerProxy: transit,
      );

      chained.applyToClashConfig(raw);
      w.applyToClashConfig(raw);

      Map<String, dynamic> proxy(String name) => (raw['proxies'] as List)
          .whereType<Map<String, dynamic>>()
          .firstWhere((item) => item['name'] == name);

      final warpDialer = switch (routing) {
        WarpRoutingMode.direct => 'DIRECT',
        WarpRoutingMode.warpOverProxy => transit,
        WarpRoutingMode.proxyOverWarp => 'DIRECT',
      };
      expect(proxy(w.proxyName)['dialer-proxy'] ?? 'DIRECT', warpDialer);
      expect(proxy(transit)['dialer-proxy'], 'Entry');
      expect(
        proxy(ChainProxyConfig.exitShadowName('Exit'))['dialer-proxy'],
        transit,
      );
      if (routing == WarpRoutingMode.proxyOverWarp) {
        expect(proxy('Entry')['dialer-proxy'], w.proxyName);
      } else {
        expect(proxy('Entry').containsKey('dialer-proxy'), isFalse);
      }
      expect(raw['tcp-concurrent'], false);
      expect(raw['unified-delay'], false);
    });

    test('Chain + WARP $routing restores independently in either order', () {
      for (final disableChainFirst in [true, false]) {
        final raw = fixture();
        final before = jsonDecode(jsonEncode(raw));
        final w = warp.copyWith(
          routingMode: routing,
          defaultDialerProxy: 'Entry',
        );
        chain.applyToClashConfig(raw);
        w.applyToClashConfig(raw);
        expect(raw['tcp-concurrent'], false);
        expect(raw['unified-delay'], false);
        if (disableChainFirst) {
          chain.copyWith(enable: false).applyToClashConfig(raw);
          expect(
            (raw['proxies'] as List).any((p) => p['name'] == w.proxyName),
            true,
          );
          w.copyWith(enable: false).applyToClashConfig(raw);
        } else {
          w.copyWith(enable: false).applyToClashConfig(raw);
          expect(
            (raw['proxies'] as List).any((p) => p['name'] == '🔗出口·Exit'),
            true,
          );
          chain.copyWith(enable: false).applyToClashConfig(raw);
        }
        expect(raw, before);
      }
    });

    test(
      'Chain + WARP $routing has the same config regardless of apply order',
      () {
        Map<String, dynamic> providerFixture() => {
          'proxies': [
            {
              'name': 'Entry',
              'type': 'socks5',
              'server': '127.0.0.1',
              'port': 1080,
            },
            {
              'name': 'Exit',
              'type': 'socks5',
              'server': '127.0.0.1',
              'port': 1081,
            },
          ],
          'proxy-providers': {
            'Feed': {
              'type': 'inline',
              'payload': [
                {
                  'name': 'Dynamic node',
                  'type': 'socks5',
                  'server': '127.0.0.1',
                  'port': 1082,
                },
              ],
            },
          },
          'proxy-groups': [
            {
              'name': 'Provider policy',
              'type': 'select',
              'use': ['Feed'],
              'filter': 'Dynamic',
            },
            {
              'name': 'Main',
              'type': 'select',
              'proxies': ['Entry', 'Provider policy'],
            },
          ],
          'rules': ['MATCH,Main'],
        };

        final chained = ChainProxyConfig(
          enable: true,
          hop1Node: 'Entry',
          hop2Node: 'Provider policy',
        );
        final w = warp.copyWith(
          routingMode: routing,
          defaultDialerProxy: 'Entry',
        );
        final chainFirst = providerFixture();
        chained.applyToClashConfig(chainFirst);
        w.applyToClashConfig(chainFirst);
        final warpFirst = providerFixture();
        w.applyToClashConfig(warpFirst);
        chained.applyToClashConfig(warpFirst);

        expect(warpFirst, chainFirst);
        final providers = chainFirst['proxy-providers'] as Map;
        final policyName = ChainProxyConfig.exitShadowName('Provider policy');
        final policy = (chainFirst['proxy-groups'] as List).firstWhere(
          (group) => group['name'] == policyName,
        );
        final providerName = (policy['use'] as List).single;
        expect(providers[providerName]['override']['dialer-proxy'], 'Entry');
        if (routing == WarpRoutingMode.proxyOverWarp) {
          // Provider leaves follow the same WARP entry setting as inline
          // nodes; the cloned chain provider still keeps its explicit dialer.
          expect(providers['Feed']['override']['override-expr'], hasLength(1));
        } else {
          expect(providers['Feed'].containsKey('override'), isFalse);
        }
      },
    );
  }
  test('explicit missing WARP hop cannot be replaced by a pool or DIRECT', () {
    final raw = fixture();
    final before = jsonEncode(raw);
    expect(
      () => warp
          .copyWith(
            routingMode: WarpRoutingMode.warpOverProxy,
            defaultDialerProxy: 'Missing',
          )
          .applyToClashConfig(raw),
      throwsFormatException,
    );
    expect(jsonEncode(raw), before);
  });
}
