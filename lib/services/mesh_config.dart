import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/services/runtime_config_patch.dart';

final _meshPatches = RuntimeConfigPatch();

/// Runs after profile-chain cloning, before the existing strict DNS policy.
Future<void> applyMeshConfig(
  Map<String, dynamic> config,
  List<MeshNode> nodes,
  String profileId,
  Future<List<Map<String, dynamic>>> Function(Map) readNodes,
) async {
  final active = nodes
      .where(
        (n) => n.enabled && n.bindings.any((b) => b.profileId == profileId),
      )
      .toList();
  if (active.isEmpty) {
    _meshPatches.apply(config, owner: 'mesh', inject: null);
    return;
  }
  if (active.length != 1) {
    throw const FormatException('Only one active mesh network is supported');
  }
  final node = active.single;
  final binding = node.bindings.singleWhere((b) => b.profileId == profileId);
  Map<String, dynamic>? providerNode;
  if (binding.front.isNotEmpty && binding.provider.isNotEmpty) {
    final source = (config['proxy-providers'] as Map? ?? {})[binding.provider];
    if (source is! Map) {
      throw FormatException('Missing mesh provider: ${binding.provider}');
    }
    final matches = (await readNodes(
      source,
    )).where((p) => p['name'] == binding.front).toList();
    if (matches.length != 1) {
      throw FormatException(
        'Missing or ambiguous mesh front: ${binding.front}',
      );
    }
    providerNode = matches.single;
  }
  _meshPatches.apply(
    config,
    owner: 'mesh',
    inject: (value) => _injectMesh(value, node, binding, providerNode),
  );
}

void _injectMesh(
  Map<String, dynamic> config,
  MeshNode node,
  MeshBinding binding,
  Map<String, dynamic>? providerNode,
) {
  final proxies = List<dynamic>.from(config['proxies'] as List? ?? []);
  final groups = List<dynamic>.from(config['proxy-groups'] as List? ?? []);
  final names = {
    for (final p in [...proxies, ...groups].whereType<Map>()) p['name'],
  };
  if (names.contains(node.outboundName)) {
    throw const FormatException('Mesh outbound name is reserved');
  }
  for (final target in binding.groups) {
    final matches = groups.whereType<Map>().where((g) => g['name'] == target);
    if (matches.length != 1 ||
        matches.single['type'] != 'select' ||
        target == 'GLOBAL') {
      throw FormatException('Invalid mesh binding: $target');
    }
  }
  // Freeze includes before insertion: unrelated automatic groups must not
  // probe an internal-only Tailnet against a public HTTP endpoint.
  freezeProxyGroupIncludes(
    config,
    groups.whereType<Map>().map((g) => g['name'].toString()),
  );
  final nextGroups = List<dynamic>.from(config['proxy-groups'] as List? ?? []);
  var front = binding.front;
  if (front.isNotEmpty && binding.provider.isNotEmpty) {
    final providers = config['proxy-providers'] as Map? ?? {};
    final source = providers[binding.provider];
    if (source is! Map) {
      throw FormatException('Missing mesh provider: ${binding.provider}');
    }
    if (providerNode == null) {
      throw FormatException('Missing mesh front: $front');
    }
    final alias = '${node.outboundName}:front';
    if (names.contains(alias)) {
      throw const FormatException('Mesh front name is reserved');
    }
    final escaped = RegExp.escape(front).replaceAll('`', r'\x60');
    nextGroups.add({
      'name': alias,
      'type': 'select',
      'hidden': true,
      'use': [binding.provider],
      'filter': r'\A' + escaped + r'\z',
      'empty-fallback': 'REJECT',
      fixedProviderNodeKey: true,
      if (providerNode['dialer-proxy'] != null)
        providerNodeDialerKey: providerNode['dialer-proxy'],
    });
    front = alias;
  } else if (front.isNotEmpty) {
    final p = proxies.whereType<Map>().where((p) => p['name'] == front);
    final g = nextGroups.whereType<Map>().where((g) => g['name'] == front);
    if (p.length + g.length != 1 ||
        (g.isNotEmpty && g.single['type'] != 'select')) {
      throw FormatException('Invalid mesh front: $front');
    }
  }
  for (final group in nextGroups.whereType<Map>()) {
    if (binding.groups.contains(group['name'])) {
      group['proxies'] = [
        ...(group['proxies'] as List? ?? []),
        node.outboundName,
      ];
    }
  }
  proxies.add({
    'name': node.outboundName,
    'type': node.type.name,
    'mesh-id': node.id,
    'udp': node.type != MeshProtocol.easytier,
    ...node.publicConfig,
    if (node.hasCredential) 'mesh-credential-ref': node.credentialRef,
    if (node.type == MeshProtocol.tailscale)
      'accept-routes': node.protocolConfig['accept-routes'] ?? false,
    if (front.isNotEmpty) 'dialer-proxy': front,
  });
  if (front.isNotEmpty &&
      proxyDependencyClosure(
        [front],
        nextGroups,
        proxies,
        config['proxy-providers'] as Map? ?? {},
      ).contains(node.outboundName)) {
    throw const FormatException('Mesh front creates a dependency cycle');
  }
  config['proxies'] = proxies;
  config['proxy-groups'] = nextGroups;
}
