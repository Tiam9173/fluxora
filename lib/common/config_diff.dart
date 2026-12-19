import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';

enum ConfigDiffCategory { nodes, groups, members, rules, dns, overrides, other }

enum ConfigDiffKind { added, removed, modified, reordered, formatOnly }

class ConfigDiffEntry {
  const ConfigDiffEntry({
    required this.category,
    required this.kind,
    required this.path,
    this.before,
    this.after,
    this.secretChanged = false,
    this.orderMayAffectBehavior = false,
  });

  final ConfigDiffCategory category;
  final ConfigDiffKind kind;
  final String path;
  final String? before;
  final String? after;
  final bool secretChanged;
  final bool orderMayAffectBehavior;
}

class ConfigDiffResult {
  const ConfigDiffResult({
    required this.entries,
    required this.totalChanges,
    this.formatOnly = false,
  });

  final List<ConfigDiffEntry> entries;
  final int totalChanges;
  final bool formatOnly;
  bool get hasChanges => totalChanges > 0 || formatOnly;
  bool get truncated => totalChanges > entries.length;
}

const _redacted = '[REDACTED]';
const _equality = DeepCollectionEquality();

class _SecretPatternNode {
  final children = <int, _SecretPatternNode>{};
  String? replacement;
}

/// Replaces all known secret values in one pass instead of rescanning each
/// rendered preview once for every credential in the configuration.
class _SecretScrubber {
  _SecretScrubber(Iterable<String> secrets) {
    for (final secret in secrets) {
      _insert(jsonEncode(secret), jsonEncode(_redacted));
    }
    // Add raw patterns after JSON-encoded patterns so collisions keep JSON
    // string delimiters and do not make a rendered preview invalid.
    for (final secret in secrets) {
      if (secret.length > 2) {
        _insert(secret, _redacted);
      } else {
        _shortSecrets.add(secret);
      }
    }
  }

  final _root = _SecretPatternNode();
  final _shortSecrets = <String>{};

  void _insert(String pattern, String replacement) {
    var node = _root;
    for (final codeUnit in pattern.codeUnits) {
      node = node.children.putIfAbsent(codeUnit, _SecretPatternNode.new);
    }
    // Prefer the JSON-string replacement when patterns collide so previews
    // remain valid JSON.
    node.replacement ??= replacement;
  }

  String scrub(String value) {
    if (_shortSecrets.contains(value)) return _redacted;
    if (_root.children.isEmpty) return redactConfigText(value);

    final units = value.codeUnits;
    StringBuffer? output;
    var segmentStart = 0;
    var offset = 0;
    while (offset < units.length) {
      var node = _root;
      var cursor = offset;
      var matchEnd = -1;
      String? replacement;
      while (cursor < units.length) {
        final next = node.children[units[cursor]];
        if (next == null) break;
        node = next;
        cursor++;
        if (node.replacement != null) {
          matchEnd = cursor;
          replacement = node.replacement;
        }
      }
      if (matchEnd < 0) {
        offset++;
        continue;
      }
      output ??= StringBuffer();
      output
        ..write(value.substring(segmentStart, offset))
        ..write(replacement);
      offset = matchEnd;
      segmentStart = matchEnd;
    }
    if (output == null) return redactConfigText(value);
    output.write(value.substring(segmentStart));
    return redactConfigText(output.toString());
  }
}

bool _secretKey(String key) {
  // Reuse the diagnostic export's secret policy, adding config-specific keys.
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[-_\s]'), '');
  return isDiagnosticSecretKey(key) ||
      normalized.contains('privatekey') ||
      normalized.contains('presharedkey') ||
      normalized.contains('secretkey') ||
      normalized.contains('clientkey') ||
      normalized.contains('apikey') ||
      normalized.contains('cookie') ||
      normalized == 'script' ||
      normalized == 'content' ||
      normalized == 'psk' ||
      normalized == 'key' ||
      normalized == 'username' ||
      normalized == 'content' ||
      normalized == 'script';
}

/// Safe for display of user labels or diagnostics. Parser and filesystem error
/// messages must still be replaced by fixed messages, since they contain source.
String redactConfigText(String text) {
  var safe = text.replaceAll(
    RegExp(
      r'-----BEGIN [^-]*(?:PRIVATE KEY|KEY)-----[\s\S]*?(?:-----END [^-]+-----|$)',
      caseSensitive: false,
    ),
    _redacted,
  );
  safe = safe.replaceAll(
    RegExp(r'''[a-zA-Z][a-zA-Z0-9+.-]*://[^\s<>"']+'''),
    _redacted,
  );
  safe = safe.replaceAll(
    RegExp(
      r'''(?:password|passwd|token|secret|authorization|cookie|private[-_]?key|psk|uuid)\s*[:=]\s*[^\n,;]+''',
      caseSensitive: false,
    ),
    _redacted,
  );
  safe = safe.replaceAll(
    RegExp(r'\b(?:Bearer|Basic)\s+\S+', caseSensitive: false),
    _redacted,
  );
  safe = safe.replaceAll(
    RegExp(r'\bAGE-SECRET-KEY-[A-Z0-9]+\b', caseSensitive: false),
    _redacted,
  );
  return safe.length <= 512 ? safe : '${safe.substring(0, 512)}…';
}

/// Recursively redacts credentials, private keys, auth headers and URL values.
/// Bounded previews avoid materializing an entire large config in a widget.
Object? redactConfigValue(Object? value) {
  Object? walk(Object? item, int depth) {
    if (depth > 24) return '[DEPTH LIMIT]';
    if (item is Map) {
      final output = <String, Object?>{};
      for (final entry in item.entries.take(40)) {
        final key = entry.key.toString();
        output[redactConfigText(key)] = _secretKey(key)
            ? _redacted
            : walk(entry.value, depth + 1);
      }
      if (item.length > 40) output['…'] = '${item.length - 40} more fields';
      return output;
    }
    if (item is List) {
      return [
        for (final element in item.take(40)) walk(element, depth + 1),
        if (item.length > 40) '… ${item.length - 40} more entries',
      ];
    }
    return item is String ? redactConfigText(item) : item;
  }

  return walk(value, 0);
}

Set<String> _configSecrets(Iterable<Object?> sources) {
  final secrets = <String>{};
  void collect(Object? value, [bool secret = false, int depth = 0]) {
    if (depth > 64) return;
    if (value is Map) {
      for (final entry in value.entries) {
        collect(
          entry.value,
          secret || _secretKey(entry.key.toString()),
          depth + 1,
        );
      }
    } else if (value is List) {
      for (final item in value) {
        collect(item, secret, depth + 1);
      }
    } else if (secret && value != null && value.toString().isNotEmpty) {
      secrets.add(value.toString());
    }
  }

  for (final source in sources) {
    collect(source);
  }
  return secrets;
}

/// An exception can echo a bare password without its original field name.
/// Check before truncation so a partial credential cannot escape.
String redactConfigDiagnostic(String message, Map<String, dynamic> config) {
  if (message.length > 512 || message.contains(RegExp(r'[\r\n]'))) {
    return _redacted;
  }
  for (final secret in _configSecrets([config])) {
    if (message.contains(secret) ||
        (message.contains('\\') && message.contains(jsonEncode(secret)))) {
      return _redacted;
    }
  }
  return redactDiagnosticText(redactConfigText(message));
}

/// Compares parsed snapshots without mutating either one. Entry values and paths
/// are safe to render; the original maps must never be logged or shown directly.
ConfigDiffResult diffConfigs(
  Map<String, dynamic> current,
  Map<String, dynamic> candidate, {
  Object? currentOverrides,
  Object? candidateOverrides,
  String? currentText,
  String? candidateText,
  int maxEntries = 300,
}) {
  final entries = <ConfigDiffEntry>[];
  var total = 0;
  late final scrubber = _SecretScrubber(
    _configSecrets([current, candidate, currentOverrides, candidateOverrides]),
  );

  String? preview(Object? value) {
    if (value == null) return null;
    final safe = scrubber.scrub(jsonEncode(redactConfigValue(value)));
    return safe.length > 512 ? '${safe.substring(0, 512)}…' : safe;
  }

  bool secretDifference(Object? before, Object? after, [int depth = 0]) {
    if (depth > 64 || _equality.equals(before, after)) return false;
    if (before is Map || after is Map) {
      final a = before is Map ? before : const {};
      final b = after is Map ? after : const {};
      for (final key in {...a.keys, ...b.keys}) {
        if (_secretKey(key.toString()) && !_equality.equals(a[key], b[key])) {
          return true;
        }
        if (secretDifference(a[key], b[key], depth + 1)) return true;
      }
    } else if (before is List || after is List) {
      final a = before is List ? before : const [];
      final b = after is List ? after : const [];
      final length = a.length > b.length ? a.length : b.length;
      for (var i = 0; i < length; i++) {
        if (secretDifference(
          i < a.length ? a[i] : null,
          i < b.length ? b[i] : null,
          depth + 1,
        )) {
          return true;
        }
      }
    }
    return false;
  }

  bool sameMembers(List a, List b) {
    if (a.length != b.length) return false;
    // Names and rule strings are by far the common case. Comparing their
    // multiplicities directly avoids canonical-map creation and JSON encoding
    // for every element in large configs.
    if (a.every((item) => item is String) &&
        b.every((item) => item is String)) {
      final counts = <String, int>{};
      for (final item in a) {
        final value = item as String;
        counts[value] = (counts[value] ?? 0) + 1;
      }
      for (final item in b) {
        final value = item as String;
        final count = counts[value] ?? 0;
        if (count == 0) return false;
        if (count == 1) {
          counts.remove(value);
        } else {
          counts[value] = count - 1;
        }
      }
      return counts.isEmpty;
    }
    // Multiset matching via canonical JSON is linear after key sorting, unlike
    // matching each element against the whole list for large rule sets.
    Object? canonical(Object? value) {
      if (value is Map) {
        final keys = value.keys.map((key) => key.toString()).toList()..sort();
        return {for (final key in keys) key: canonical(value[key])};
      }
      if (value is List) return value.map(canonical).toList();
      return value;
    }

    final counts = <String, int>{};
    for (final item in a) {
      final key = jsonEncode(canonical(item));
      counts[key] = (counts[key] ?? 0) + 1;
    }
    for (final item in b) {
      final key = jsonEncode(canonical(item));
      final count = counts[key] ?? 0;
      if (count == 0) return false;
      counts[key] = count - 1;
    }
    return true;
  }

  void add(
    ConfigDiffCategory category,
    String path,
    Object? before,
    Object? after, {
    bool beforePresent = true,
    bool afterPresent = true,
    bool orderMatters = false,
  }) {
    if (beforePresent == afterPresent && _equality.equals(before, after)) {
      return;
    }
    total++;
    if (entries.length >= maxEntries.clamp(1, 2000)) return;
    final reorder =
        before is List && after is List && sameMembers(before, after);
    entries.add(
      ConfigDiffEntry(
        category: category,
        kind: !beforePresent
            ? ConfigDiffKind.added
            : !afterPresent
            ? ConfigDiffKind.removed
            : reorder
            ? ConfigDiffKind.reordered
            : ConfigDiffKind.modified,
        path: scrubber.scrub(path),
        before: beforePresent ? preview(before) : null,
        after: afterPresent ? preview(after) : null,
        secretChanged: _secretKey(path) || secretDifference(before, after),
        orderMayAffectBehavior: reorder && orderMatters,
      ),
    );
  }

  void namedList(String key, ConfigDiffCategory category) {
    final a = current[key];
    final b = candidate[key];
    if (a is! List || b is! List) {
      add(
        category,
        key,
        a,
        b,
        beforePresent: current.containsKey(key),
        afterPresent: candidate.containsKey(key),
      );
      return;
    }
    Map<String, Map>? indexed(List list) {
      final output = <String, Map>{};
      for (final item in list) {
        if (item is! Map ||
            item['name'] is! String ||
            output.containsKey(item['name'])) {
          return null;
        }
        output[item['name'] as String] = item;
      }
      return output;
    }

    final left = indexed(a);
    final right = indexed(b);
    if (left == null || right == null) {
      add(category, key, a, b);
      return;
    }
    final leftNames = left.keys.toList();
    final rightNames = right.keys.toList();
    if (sameMembers(leftNames, rightNames)) {
      add(category, '$key.order', leftNames, rightNames);
    }
    for (final name in {...left.keys, ...right.keys}) {
      final before = left[name];
      final after = right[name];
      final path = '$key[$name]';
      if (category != ConfigDiffCategory.groups ||
          before == null ||
          after == null) {
        add(
          category,
          path,
          before,
          after,
          beforePresent: before != null,
          afterPresent: after != null,
        );
        continue;
      }
      final beforeFields = Map.of(before)
        ..remove('proxies')
        ..remove('use');
      final afterFields = Map.of(after)
        ..remove('proxies')
        ..remove('use');
      add(category, path, beforeFields, afterFields);
      for (final memberKey in ['proxies', 'use']) {
        add(
          ConfigDiffCategory.members,
          '$path.$memberKey',
          before[memberKey],
          after[memberKey],
          beforePresent: before.containsKey(memberKey),
          afterPresent: after.containsKey(memberKey),
          orderMatters: true,
        );
      }
    }
  }

  namedList('proxies', ConfigDiffCategory.nodes);
  namedList('proxy-groups', ConfigDiffCategory.groups);
  for (final key in {...current.keys, ...candidate.keys}) {
    if (key == 'proxies' || key == 'proxy-groups') continue;
    final category = switch (key) {
      'rules' ||
      'rule' ||
      'sub-rules' ||
      'rule-providers' => ConfigDiffCategory.rules,
      'dns' => ConfigDiffCategory.dns,
      'proxy-providers' => ConfigDiffCategory.nodes,
      'script' || 'override' || 'overrides' => ConfigDiffCategory.overrides,
      _ => ConfigDiffCategory.other,
    };
    add(
      category,
      key,
      current[key],
      candidate[key],
      beforePresent: current.containsKey(key),
      afterPresent: candidate.containsKey(key),
      orderMatters:
          category == ConfigDiffCategory.rules ||
          category == ConfigDiffCategory.dns,
    );
  }
  add(
    ConfigDiffCategory.overrides,
    'overrides',
    currentOverrides,
    candidateOverrides,
    beforePresent: currentOverrides != null,
    afterPresent: candidateOverrides != null,
  );
  final formatOnly =
      total == 0 &&
      currentText != null &&
      candidateText != null &&
      currentText != candidateText;
  return ConfigDiffResult(
    entries: List.unmodifiable(entries),
    totalChanges: total,
    formatOnly: formatOnly,
  );
}
