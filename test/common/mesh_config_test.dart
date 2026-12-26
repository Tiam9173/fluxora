import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/services/mesh_config.dart';

void main() {
  Map<String, dynamic> config() => {
    'proxies': [
      {'name': 'front', 'type': 'ss'},
    ],
    'proxy-groups': [
      {
        'name': 'A',
        'type': 'select',
        'proxies': ['front'],
      },
      {
        'name': 'B',
        'type': 'select',
        'proxies': ['front'],
      },
      {'name': 'Auto', 'type': 'url-test', 'include-all': true},
    ],
    'rules': ['MATCH,A'],
  };
  Future<List<Map<String, dynamic>>> read(Map value) async =>
      List<Map<String, dynamic>>.from(value['payload'] as List);
  MeshNode node(
    List<String> groups, {
    String front = '',
    String provider = '',
  }) => MeshNode.create('Home').copyWith(
    enabled: true,
    bindings: [
      MeshBinding(
        profileId: 'profile',
        groups: groups,
        front: front,
        provider: provider,
      ),
    ],
  );
  test(
    'one identity shared by selected groups, excludes unrelated automatic groups',
    () async {
      final value = config(), n = node(['A', 'B'], front: 'front');
      await applyMeshConfig(value, [n], 'profile', read);
      expect(
        (value['proxies'] as List).where((p) => p['mesh-id'] == n.id).length,
        1,
      );
      final groups = value['proxy-groups'] as List;
      expect(groups[0]['proxies'], contains(n.outboundName));
      expect(groups[1]['proxies'], contains(n.outboundName));
      expect(groups[2]['include-all'], isNull);
      expect((value['proxies'] as List).last['accept-routes'], false);
      expect((value['proxies'] as List).last['dialer-proxy'], 'front');
    },
  );
  test('managed Tailscale forwards advertise tags without auth material', () async {
    final value = config();
    final mesh = node(['A']).copyWith(
      credentialRef: '00000000-0000-4000-8000-000000000001',
      protocolConfig: const {
        'auth-key': 'synthetic-secret',
        'advertise-tags': ['tag:infra', 'tag:remote-access'],
      },
    );

    await applyMeshConfig(value, [mesh], 'profile', read);

    final injected = (value['proxies'] as List).last as Map;
    expect(injected['type'], 'tailscale');
    expect(injected['advertise-tags'], ['tag:infra', 'tag:remote-access']);
    expect(injected.containsKey('auth-key'), isFalse);
    expect(injected['mesh-credential-ref'], mesh.credentialRef);
  });
  test('missing targets/front and direct or indirect cycles reject', () async {
    for (final n in [
      node(['missing']),
      node(['Auto']),
      node(['A'], front: 'missing'),
      node(['A'], front: 'A'),
    ]) {
      await expectLater(
        applyMeshConfig(config(), [n], 'profile', read),
        throwsFormatException,
      );
    }
  });
  test(
    'provider binding uses explicit source even with a colliding top-level node',
    () async {
      final value = config(),
          n = node(['A'], front: 'front', provider: 'chosen');
      value['proxy-providers'] = {
        'chosen': {
          'type': 'inline',
          'payload': [
            {'name': 'front', 'type': 'ss'},
          ],
        },
        'other': {
          'type': 'inline',
          'payload': [
            {'name': 'front', 'type': 'ss'},
          ],
        },
      };
      await applyMeshConfig(value, [n], 'profile', read);
      final fixed = (value['proxy-groups'] as List).last;
      expect(fixed['use'], ['chosen']);
      expect(fixed['empty-fallback'], 'REJECT');
      expect((value['proxies'] as List).last['dialer-proxy'], fixed['name']);
    },
  );
  test('unbound subscription receives no mesh configuration', () async {
    final value = config();
    final unchanged = value['proxies'];
    await applyMeshConfig(
      value,
      [
        node(['A']),
      ],
      'other',
      read,
    );
    expect((value['proxies'] as List).length, 1);
    expect(
      identical(value['proxies'], unchanged),
      true,
      reason: 'disabled mesh must not copy a whole subscription at startup',
    );
  });
  test('binding preserves strict DNS, TUN routes and script output', () async {
    final value = config();
    final dns = {
      'enable': true,
      'enhanced-mode': 'fake-ip',
      'nameserver': ['tls://private.example'],
      'fallback': <String>[],
      'nameserver-policy': {'internal.example': 'tls://private.example'},
    };
    final tun = {
      'enable': true,
      'route-address': ['10.20.0.0/16'],
      'dns-hijack': <String>[],
    };
    value['dns'] = dns;
    value['tun'] = tun;
    value['rules'] = ['DST-PORT,853,DIRECT', 'MATCH,A'];
    value['proxy-groups'] = [
      ...(value['proxy-groups'] as List),
      {
        'name': 'Script group',
        'type': 'select',
        'proxies': ['A'],
      },
    ];
    final mesh = node(['Script group'], front: 'front');
    await applyMeshConfig(value, [mesh], 'profile', read);
    expect(value['dns'], dns);
    expect(value['tun'], tun);
    expect(value['rules'], ['DST-PORT,853,DIRECT', 'MATCH,A']);
    expect((value['proxy-groups'] as List).last['proxies'], [
      'A',
      mesh.outboundName,
    ]);
    final refreshed = config();
    refreshed['proxy-groups'] = [
      ...(refreshed['proxy-groups'] as List),
      {
        'name': 'Script group',
        'type': 'select',
        'proxies': ['A'],
      },
    ];
    // A refreshed subscription receives the same identity, never a new device.
    await applyMeshConfig(refreshed, [mesh], 'profile', read);
    expect((refreshed['proxies'] as List).last['mesh-id'], mesh.id);
    expect((refreshed['proxies'] as List).last['accept-routes'], false);
  });
}
