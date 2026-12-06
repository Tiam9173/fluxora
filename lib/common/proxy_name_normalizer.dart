import 'dart:isolate';

import 'package:yaml/yaml.dart';

import 'task.dart';

/// Assigns stable, unique names to colliding inline nodes before core validation.
/// Group references expand to every node that previously shared that name.
Future<({String content, int renamedCount})> normalizeDuplicateProxyNames(
  String content,
) async {
  final result = await Isolate.run(() {
    try {
      final yaml = loadYaml(content);
      if (yaml is! Map || yaml['proxies'] is! List) return null;
      final result = normalizeDuplicateProxyNamesInConfig(_toPlainMap(yaml));
      if (result.renamedCount == 0) return null;
      return (config: result.config, renamedCount: result.renamedCount);
    } catch (_) {
      return null;
    }
  });

  if (result == null) return (content: content, renamedCount: 0);
  return (
    content: await encodeYamlTask(result.config),
    renamedCount: result.renamedCount,
  );
}

/// Makes duplicate inline names unique after a script or aggregate has
/// generated the final proxy list, while keeping every group reference valid.
({Map<String, dynamic> config, int renamedCount})
normalizeDuplicateProxyNamesInConfig(Map<String, dynamic> source) {
  final proxies = source['proxies'];
  if (proxies is! List) return (config: source, renamedCount: 0);

  // Most profiles have unique names. Avoid cloning their full configuration.
  final used = _reservedNames.toSet();
  var hasDuplicate = false;
  for (final proxy in proxies) {
    if (proxy is! Map || proxy['name'] is! String) continue;
    if (!used.add(proxy['name'] as String)) {
      hasDuplicate = true;
      break;
    }
  }
  if (!hasDuplicate) return (config: source, renamedCount: 0);

  final config = _toPlainMap(source);
  final normalizedProxies = config['proxies'] as List;
  final assignedBySource = <String, List<String>>{};
  final assigned = _reservedNames.toSet();
  final nextSuffix = <String, int>{};
  var renamedCount = 0;

  for (var index = 0; index < normalizedProxies.length; index++) {
    final value = normalizedProxies[index];
    if (value is! Map || value['name'] is! String) continue;
    final proxy = Map<String, dynamic>.from(value);
    final original = proxy['name'] as String;
    var name = original;
    if (!assigned.add(name)) {
      // Assigned names are never released; resume after the previous collision.
      var suffix = nextSuffix[original] ?? 2;
      do {
        name = '$original ($suffix)';
        suffix++;
      } while (!assigned.add(name));
      nextSuffix[original] = suffix;
      proxy['name'] = name;
      normalizedProxies[index] = proxy;
      renamedCount++;
    }
    assignedBySource.putIfAbsent(original, () => [original]);
    final names = assignedBySource[original]!;
    // The original is already present; every assigned alias is globally unique.
    if (name != original) names.add(name);
  }

  final groups = config['proxy-groups'];
  if (groups is List) {
    for (final group in groups.whereType<Map>()) {
      final members = group['proxies'];
      if (members is! List) continue;
      final seen = <String>{};
      final normalizedMembers = <String>[];
      for (final member in members.whereType<String>()) {
        if (seen.add(member)) normalizedMembers.add(member);
        for (final name in assignedBySource[member] ?? const []) {
          if (seen.add(name)) normalizedMembers.add(name);
        }
      }
      group['proxies'] = normalizedMembers;
    }
  }

  return (config: config, renamedCount: renamedCount);
}

const _reservedNames = [
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'COMPATIBLE',
  'PASS',
  'PASS-RULE',
];

Map<String, dynamic> _toPlainMap(Map source) => {
  for (final entry in source.entries)
    entry.key.toString(): _toPlainValue(entry.value),
};

dynamic _toPlainValue(dynamic value) {
  if (value is Map) return _toPlainMap(value);
  if (value is List) return value.map(_toPlainValue).toList();
  return value;
}
