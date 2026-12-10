import 'package:fluxora/common/app_localizations.dart';

const fixedProviderNodeKey = 'x-fluxora-fixed-provider-node';
const providerNodeDialerKey = 'x-fluxora-provider-node-dialer';

/// Explicit group members create an implicit Mihomo provider with the group's
/// name. Move a colliding source and update all references before parsing.
void separateProviderGroupNames(
  List groups,
  Map providers,
  Iterable<String> proxyNames,
) {
  final names = {
    ...proxyNames,
    ...providers.keys,
    for (final group in groups.whereType<Map>()) group['name'],
  };
  for (final group in groups.whereType<Map>()) {
    final name = group['name'];
    if (((group['proxies'] as List?) ?? []).isEmpty ||
        !providers.containsKey(name)) {
      continue;
    }
    final base = '$name · 订阅源';
    var alias = base;
    for (var i = 2; names.contains(alias); i++) {
      alias = '$base $i';
    }
    names.add(alias);
    providers[alias] = providers.remove(name);
    for (final target in groups.whereType<Map>()) {
      if (target['use'] case final List use) {
        target['use'] = [
          for (final source in use) source == name ? alias : source,
        ];
      }
    }
  }
}

/// Provider leaves are selectable in the UI, but Mihomo's named dialer registry
/// only contains static outbounds and groups. Bind selected leaves to an exact
/// provider filter, retaining source updates without allowing node substitution.
Future<void> bindProviderRouteNodes(
  Map<String, dynamic> config,
  Iterable<String> selected,
  Future<List<Map<String, dynamic>>> Function(Map) readNodes,
) async {
  final groups = List<dynamic>.from(config['proxy-groups'] as List? ?? []);
  final proxies = (config['proxies'] as List? ?? []).whereType<Map>();
  final defined = {
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'PASS',
    'COMPATIBLE',
    'GLOBAL',
    for (final p in proxies) p['name'],
    for (final g in groups.whereType<Map>()) g['name'],
  };
  final missing = selected
      .map((n) => n.trim())
      .where((n) => n.isNotEmpty && !defined.contains(n))
      .toSet();
  final providers = (config['proxy-providers'] as Map?) ?? const {};
  if (missing.isEmpty || providers.isEmpty) return;

  final sources = <String, List<({String provider, Map node})>>{};
  final entries = providers.entries.toList();
  // Bound concurrent downloads on a first start. Subsequent applies reuse the
  // provider cache; each source is read only once for all selected hops.
  for (var start = 0; start < entries.length; start += 4) {
    final batch = entries.skip(start).take(4);
    final loaded = await Future.wait(
      batch.map((entry) async {
        if (entry.value is! Map) {
          throw FormatException(appLocalizations.uiProviderInvalid);
        }
        return (
          provider: entry.key.toString(),
          nodes: await readNodes(entry.value),
        );
      }),
    );
    for (final source in loaded) {
      for (final node in source.nodes) {
        if (node['name'] case final String name) {
          sources.putIfAbsent(name, () => []).add((
            provider: source.provider,
            node: node,
          ));
        }
      }
    }
  }

  final added = <Map<String, dynamic>>[];
  final dialers = <String, String>{
    for (final p in proxies)
      if (p['name'] is String && p['dialer-proxy'] is String)
        p['name'] as String: p['dialer-proxy'] as String,
  };
  final pending = missing.toList();
  final visited = <String>{};
  while (pending.isNotEmpty) {
    final name = pending.removeLast();
    if (defined.contains(name) || !visited.add(name)) continue;
    final matches = sources[name] ?? const [];
    if (matches.isEmpty) {
      throw FormatException(appLocalizations.uiProviderNodeMissing(name));
    }
    if (matches.length != 1) {
      throw FormatException(appLocalizations.uiProviderNodeAmbiguous(name));
    }
    final source = matches.single;
    final dialer = source.node['dialer-proxy'];
    if (dialer is String && dialer.isNotEmpty) {
      dialers[name] = dialer;
      pending.add(dialer);
    }
    // Mihomo separates filter alternatives with a literal backtick, even when
    // it is escaped. Encode it rather than allowing it to widen the match.
    final escaped = RegExp.escape(name).replaceAll('`', r'\x60');
    added.add({
      'name': name,
      'type': 'select',
      'hidden': true,
      'use': [source.provider],
      'filter': r'\A' + escaped + r'\z',
      'empty-fallback': 'REJECT',
      fixedProviderNodeKey: true,
      if (dialer is String && dialer.isNotEmpty) providerNodeDialerKey: dialer,
    });
  }
  for (final root in visited) {
    final path = <String>{};
    String? current = root;
    while (current != null) {
      if (!path.add(current)) {
        throw FormatException(appLocalizations.uiProviderNodeCycle(root));
      }
      current = dialers[current];
    }
  }
  config['proxy-groups'] = groups..addAll(added);
}
