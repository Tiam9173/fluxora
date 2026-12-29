import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';

import 'package:fluxora/models/node_cleanup.dart';
import 'package:yaml/yaml.dart';

import 'diagnostic_redaction.dart';
import 'proxy_name_normalizer.dart';

enum SubscriptionChangeStatus {
  compared,
  partial,
  firstImport,
  missingBaseline,
  invalidBaseline,
  encrypted,
  sourceChanged,
  resourceLimit,
  unavailable,
}

enum SubscriptionChangeKind { added, removed, modified, renamed }

enum SubscriptionChangeCategory {
  server,
  port,
  protocol,
  authentication,
  tls,
  sni,
  alpn,
  reality,
  transport,
  webSocket,
  grpc,
  udp,
  dialer,
  other,
}

/// Only display-safe labels and change categories may leave the comparison.
class SubscriptionNodeChange {
  SubscriptionNodeChange({
    required this.kind,
    required this.label,
    this.previousLabel,
    Set<SubscriptionChangeCategory> categories = const {},
  }) : categories = Set.unmodifiable(categories);

  final SubscriptionChangeKind kind;
  final String label;
  final String? previousLabel;
  final Set<SubscriptionChangeCategory> categories;
}

/// Counts describe comparable inline nodes, never expanded remote providers.
/// Unknown counts remain null, rather than looking like a successful zero diff.
class SubscriptionChangeSummary {
  const SubscriptionChangeSummary({
    required this.status,
    this.beforeCount,
    this.afterCount,
    this.added,
    this.removed,
    this.modified,
    this.renamed,
    this.unchanged,
    this.groupChanges,
    this.affectedReferences,
    this.selectedRemoved,
    this.selectedChanged,
    this.manualPreserved,
    this.orderOnly = false,
    this.groupOrderChanged = false,
    this.detailsTruncated = false,
    this.changes = const [],
    this.updatedAt,
    this.providerDefinitionsChanged = false,
    this.manualExcluded = 0,
    this.duplicateNames = false,
    this.uncompared = 0,
    this.confirmedNodeChanges,
  });

  final SubscriptionChangeStatus status;
  final int? beforeCount;
  final int? afterCount;
  final int? added;
  final int? removed;
  final int? modified;
  final int? renamed;
  final int? unchanged;
  final int? groupChanges;
  final int? affectedReferences;
  final int? selectedRemoved;
  final int? selectedChanged;
  final int? manualPreserved;
  final bool orderOnly;
  final bool groupOrderChanged;
  final bool detailsTruncated;
  final List<SubscriptionNodeChange> changes;
  final DateTime? updatedAt;
  final bool providerDefinitionsChanged;
  final int manualExcluded;
  final bool duplicateNames;
  final int uncompared;
  final int? confirmedNodeChanges;

  bool get isComparable =>
      status == SubscriptionChangeStatus.compared ||
      status == SubscriptionChangeStatus.partial;

  bool get hasChanges =>
      (confirmedNodeChanges ??
                  (added ?? 0) +
                      (removed ?? 0) +
                      (modified ?? 0) +
                      (renamed ?? 0)) +
              (groupChanges ?? 0) >
          0 ||
      orderOnly ||
      groupOrderChanged ||
      providerDefinitionsChanged;

  SubscriptionChangeSummary copyWith({
    DateTime? updatedAt,
    int? manualPreserved,
    bool clearSelectionImpact = false,
  }) => SubscriptionChangeSummary(
    status: status,
    beforeCount: beforeCount,
    afterCount: afterCount,
    added: added,
    removed: removed,
    modified: modified,
    renamed: renamed,
    unchanged: unchanged,
    groupChanges: groupChanges,
    affectedReferences: affectedReferences,
    selectedRemoved: clearSelectionImpact ? null : selectedRemoved,
    selectedChanged: clearSelectionImpact ? null : selectedChanged,
    manualPreserved: manualPreserved ?? this.manualPreserved,
    orderOnly: orderOnly,
    groupOrderChanged: groupOrderChanged,
    detailsTruncated: detailsTruncated,
    changes: changes,
    updatedAt: updatedAt ?? this.updatedAt,
    providerDefinitionsChanged: providerDefinitionsChanged,
    manualExcluded: manualExcluded,
    duplicateNames: duplicateNames,
    uncompared: uncompared,
    confirmedNodeChanges: confirmedNodeChanges,
  );
}

/// Raw data is transaction-local. Do not retain this input in a Provider,
/// receipt, diagnostic, history or log.
class SubscriptionChangeInput {
  const SubscriptionChangeInput({
    this.beforeYaml,
    required this.afterYaml,
    this.manualStoreJson,
    this.savedSelections = const {},
    this.firstImport = false,
    this.encrypted = false,
    this.manualStoreUncertain = false,
    this.manualPreserved,
    this.hasScriptOrOverrides = false,
    this.maxDetails = 300,
  });

  final String? beforeYaml;
  final String afterYaml;
  final String? manualStoreJson;
  final Map<String, String> savedSelections;
  final bool firstImport;
  final bool encrypted;
  final bool manualStoreUncertain;
  final int? manualPreserved;
  final bool hasScriptOrOverrides;
  final int maxDetails;
}

const subscriptionChangeMaxDocumentBytes = 8 * 1024 * 1024;
const subscriptionChangeMaxNodes = 20000;

/// Parsing and comparison stay outside the UI isolate and publication lock.
Future<SubscriptionChangeSummary> analyzeSubscriptionChanges(
  SubscriptionChangeInput input,
) => Isolate.run(() => compareSubscriptionChanges(input));

/// This synchronous entry point is also used for deterministic unit benchmarks.
SubscriptionChangeSummary compareSubscriptionChanges(
  SubscriptionChangeInput input,
) {
  SubscriptionChangeSummary unavailable(SubscriptionChangeStatus status) =>
      SubscriptionChangeSummary(
        status: status,
        manualPreserved: input.manualPreserved,
      );
  if (input.encrypted) {
    return unavailable(SubscriptionChangeStatus.encrypted);
  }
  if (input.manualStoreUncertain) {
    return unavailable(SubscriptionChangeStatus.unavailable);
  }
  final beforeText = input.beforeYaml;
  if (beforeText == null || beforeText.trim().isEmpty) {
    return unavailable(
      input.firstImport
          ? SubscriptionChangeStatus.firstImport
          : SubscriptionChangeStatus.missingBaseline,
    );
  }
  try {
    _checkTextSize(beforeText);
    _checkTextSize(input.afterYaml);
    if (input.manualStoreJson case final String manualText) {
      _checkTextSize(manualText);
    }
    late final Map before;
    try {
      before = _readConfig(beforeText);
    } on _ResourceLimit {
      rethrow;
    } catch (_) {
      return unavailable(SubscriptionChangeStatus.invalidBaseline);
    }
    final after = _readConfig(input.afterYaml);
    final privateText = _PrivateTextIndex()
      ..collect(before)
      ..collect(after);
    final manualFields = _configIndex();
    if (input.manualStoreJson case final String json
        when json.trim().isNotEmpty) {
      final rawStore = jsonDecode(json);
      if (rawStore is! List || rawStore.length > subscriptionChangeMaxNodes) {
        return unavailable(SubscriptionChangeStatus.unavailable);
      }
      final decoded = _boundedPlain(rawStore) as List;
      for (final node in decoded) {
        if (node is! Map || node['name'] is! String) {
          return unavailable(SubscriptionChangeStatus.unavailable);
        }
        if (_isRetired(node)) continue;
        manualFields[_withoutName(node)] = const [];
        privateText.collect(node);
      }
    }

    final oldNodes = _Nodes.read(before, manualFields);
    final newNodes = _Nodes.read(after, manualFields);
    final ambiguousNames = {
      ...oldNodes.duplicateNames,
      ...newNodes.duplicateNames,
    };
    // A duplicated name cannot establish a same-source one-to-one identity.
    final oldByName = Map.of(oldNodes.byName)
      ..removeWhere((name, _) => ambiguousNames.contains(name));
    final newByName = Map.of(newNodes.byName)
      ..removeWhere((name, _) => ambiguousNames.contains(name));
    final oldByConfig = _configIndex();
    final newByConfig = _configIndex();
    for (final node in oldByName.values) {
      (oldByConfig[node.fields] ??= []).add(node);
    }
    for (final node in newByName.values) {
      (newByConfig[node.fields] ??= []).add(node);
    }

    var added = 0;
    var removed = 0;
    var modified = 0;
    var renamed = 0;
    var unchanged = 0;
    final removedNames = <String>{};
    final modifiedNames = <String>{};
    final renamedTargets = <String>{};
    final details = <SubscriptionNodeChange>[];
    final maxDetails = input.maxDetails.clamp(0, 300);
    void addDetail(SubscriptionNodeChange change) {
      if (details.length < maxDetails) details.add(change);
    }

    for (final old in oldByName.values) {
      final current = newByName[old.name];
      if (current != null) {
        if (nodeConfigEquality.equals(old.fields, current.fields)) {
          unchanged++;
        } else {
          modified++;
          modifiedNames.add(old.name);
          if (details.length < maxDetails) {
            addDetail(
              SubscriptionNodeChange(
                kind: SubscriptionChangeKind.modified,
                label: privateText.safeLabel(old.name),
                categories: _changedCategories(old.fields, current.fields),
              ),
            );
          }
        }
        continue;
      }
      final oldMatches = oldByConfig[old.fields]!;
      final newMatches = newByConfig[old.fields];
      if (newNodes.missingNames.contains(old.name)) {
        // The same name exists but its new protocol is unavailable, so this
        // is incomparable rather than a confirmed removal or rename.
        continue;
      }
      if (oldMatches.length == 1 &&
          newMatches?.length == 1 &&
          !oldByName.containsKey(newMatches!.single.name)) {
        final replacement = newMatches.single;
        renamed++;
        removedNames.add(old.name);
        renamedTargets.add(replacement.name);
        if (details.length < maxDetails) {
          addDetail(
            SubscriptionNodeChange(
              kind: SubscriptionChangeKind.renamed,
              label: privateText.safeLabel(replacement.name),
              previousLabel: privateText.safeLabel(old.name),
            ),
          );
        }
      } else {
        removed++;
        removedNames.add(old.name);
        if (details.length < maxDetails) {
          addDetail(
            SubscriptionNodeChange(
              kind: SubscriptionChangeKind.removed,
              label: privateText.safeLabel(old.name),
            ),
          );
        }
      }
    }
    for (final node in newByName.values) {
      if (oldByName.containsKey(node.name) ||
          renamedTargets.contains(node.name)) {
        continue;
      }
      if (oldNodes.missingNames.contains(node.name)) continue;
      added++;
      if (details.length < maxDetails) {
        addDetail(
          SubscriptionNodeChange(
            kind: SubscriptionChangeKind.added,
            label: privateText.safeLabel(node.name),
          ),
        );
      }
    }

    final (groupChanges, groupsPartial, groupOrderChanged) = _groupChanges(
      before,
      after,
    );
    final hasProviders = _hasProviders(before) || _hasProviders(after);
    final providersChanged = !nodeConfigEquality.equals(
      before['proxy-providers'],
      after['proxy-providers'],
    );
    final affected = {...removedNames, ...modifiedNames};
    // Keep inline node maps in the scan so dialer-proxy/proxy fields are
    // counted as static references; node names themselves are not emitted by
    // nodeReferences, and group/rule references retain their existing rules.
    final references = {
      ...nodeReferences(before),
      ...nodeReferences(after),
    }.intersection(affected).length;
    final selections = input.savedSelections.values.toSet();
    final manualExcluded = oldNodes.manualExcluded + newNodes.manualExcluded;
    final manualIdentityUncertain = manualExcluded > 0;
    final partial =
        hasProviders ||
        groupsPartial ||
        oldNodes.partial ||
        newNodes.partial ||
        manualFields.isNotEmpty ||
        ambiguousNames.isNotEmpty ||
        input.hasScriptOrOverrides;
    final missingType =
        oldNodes.missingTypeCount + newNodes.missingTypeCount > 0;
    final nodeChanges = added + removed + modified + renamed;
    final nodeOrderChanged = !nodeConfigEquality.equals(
      oldByName.keys.toList(),
      newByName.keys.toList(),
    );
    final orderOnly =
        !manualIdentityUncertain &&
        nodeChanges == 0 &&
        groupChanges == 0 &&
        !providersChanged &&
        (nodeOrderChanged || groupOrderChanged);
    return SubscriptionChangeSummary(
      status: partial
          ? SubscriptionChangeStatus.partial
          : SubscriptionChangeStatus.compared,
      beforeCount: oldNodes.manualExcluded > 0 ? null : oldNodes.validCount,
      afterCount: newNodes.manualExcluded > 0 ? null : newNodes.validCount,
      added: partial ? null : added,
      removed: partial ? null : removed,
      modified: partial ? null : modified,
      renamed: partial ? null : renamed,
      unchanged: partial ? null : unchanged,
      groupChanges: groupChanges,
      affectedReferences: manualIdentityUncertain ? null : references,
      selectedRemoved: partial
          ? null
          : selections.intersection(removedNames).length,
      selectedChanged: partial
          ? null
          : selections.intersection(modifiedNames).length,
      manualPreserved: input.manualPreserved,
      orderOnly: orderOnly,
      groupOrderChanged: groupOrderChanged,
      detailsTruncated:
          !manualIdentityUncertain && nodeChanges > details.length,
      confirmedNodeChanges: manualIdentityUncertain ? null : nodeChanges,
      changes: missingType || manualIdentityUncertain ? const [] : List.unmodifiable(details),
      providerDefinitionsChanged: providersChanged,
      manualExcluded: manualExcluded,
      duplicateNames: ambiguousNames.isNotEmpty,
      uncompared:
          (oldNodes.uncertainCount +
                  newNodes.uncertainCount +
                  ambiguousNames.fold<int>(
                    0,
                    (total, name) =>
                        total +
                        (oldNodes.nameCounts[name] ?? 0) +
                        (newNodes.nameCounts[name] ?? 0),
                  ) +
                  manualExcluded)
              .toInt(),
    );
  } on _ResourceLimit {
    return unavailable(SubscriptionChangeStatus.resourceLimit);
  } catch (_) {
    // Parser failures can contain private source excerpts. They never escape.
    return unavailable(SubscriptionChangeStatus.unavailable);
  }
}

void _checkTextSize(String text) {
  if (text.length > subscriptionChangeMaxDocumentBytes ||
      utf8.encode(text).length > subscriptionChangeMaxDocumentBytes) {
    throw const _ResourceLimit();
  }
}

class _ResourceLimit implements Exception {
  const _ResourceLimit();
}

Map _readConfig(String text) {
  final loaded = loadYaml(text);
  if (!isProfileDocument(loaded)) throw const FormatException();
  final result = _boundedPlain(loaded) as Map;
  final proxies = result['proxies'];
  if (proxies is List && proxies.length > subscriptionChangeMaxNodes) {
    throw const _ResourceLimit();
  }
  return result;
}

Object? _boundedPlain(Object? root) {
  var remaining = 600000;
  Object? plain(Object? value, int depth) {
    if (depth > 48 || --remaining < 0) throw const _ResourceLimit();
    if (value is Map) {
      return {
        for (final entry in value.entries)
          plain(entry.key, depth + 1): plain(entry.value, depth + 1),
      };
    }
    if (value is List) {
      return [for (final item in value) plain(item, depth + 1)];
    }
    return value;
  }

  return plain(root, 0);
}

Map _withoutName(Map config) => Map.of(config)..remove('name');

HashMap<Map, List<_Node>> _configIndex() => HashMap<Map, List<_Node>>(
  equals: nodeConfigEquality.equals,
  hashCode: nodeConfigEquality.hash,
);

class _Node {
  _Node(this.name, this.fields);
  final String name;
  final Map fields;
}

class _Nodes {
  final byName = <String, _Node>{};
  final nameCounts = <String, int>{};
  final duplicateNames = <String>{};
  var partial = false;
  var manualExcluded = 0;
  var validCount = 0;
  var uncertainCount = 0;
  var missingTypeCount = 0;
  final missingNames = <String>{};

  _Nodes.read(Map config, Map<Map, List<_Node>> manualFields) {
    for (final raw in config['proxies'] as List? ?? const []) {
      if (raw is! Map) {
        partial = true;
        uncertainCount++;
        continue;
      }
      if (_isRetired(raw)) {
        partial = true;
        continue;
      }
      if (raw['name'] is! String || raw['name'] == '') {
        partial = true;
        uncertainCount++;
        continue;
      }
      // A present but unknown protocol remains comparable as raw fields; a
      // missing protocol cannot establish a reliable node identity or diff.
      if (raw['type'] is! String || (raw['type'] as String).trim().isEmpty) {
        partial = true;
        uncertainCount++;
        missingTypeCount++;
        if (raw['name'] is String && (raw['name'] as String).isNotEmpty) {
          missingNames.add(raw['name'] as String);
        }
        continue;
      }
      final name = raw['name'] as String;
      final fields = _withoutName(raw);
      if (manualFields.containsKey(fields)) {
        manualExcluded++;
        continue;
      }
      validCount++;
      nameCounts.update(name, (count) => count + 1, ifAbsent: () => 1);
      if (byName.containsKey(name)) duplicateNames.add(name);
      byName[name] = _Node(name, fields);
    }
  }
}

bool _isRetired(Map node) => const {
  'tor',
  'psiphon',
  'aether-wg',
  'shadow-tls',
  'shadowtls',
  'juicity',
}.contains(node['type']?.toString().toLowerCase());

bool _hasProviders(Map config) =>
    config['proxy-providers'] is Map &&
    (config['proxy-providers'] as Map).isNotEmpty;

(int, bool, bool) _groupChanges(Map before, Map after) {
  var partial = false;
  (Map<String, Map>, List<String>) groups(Map config) {
    final raw = config['proxy-groups'];
    if (raw == null) return ({}, []);
    if (raw is! List) {
      partial = true;
      return ({}, []);
    }
    final result = <String, Map>{};
    final order = <String>[];
    for (final group in raw) {
      if (group is! Map ||
          group['name'] is! String ||
          result.containsKey(group['name'])) {
        partial = true;
        continue;
      }
      final name = group['name'] as String;
      result[name] = group;
      order.add(name);
    }
    return (result, order);
  }

  final (oldGroups, oldOrder) = groups(before);
  final (newGroups, newOrder) = groups(after);
  var count = 0;
  for (final name in {...oldGroups.keys, ...newGroups.keys}) {
    if (!nodeConfigEquality.equals(oldGroups[name], newGroups[name])) count++;
  }
  final sameNames =
      oldGroups.length == newGroups.length &&
      oldGroups.keys.toSet().containsAll(newGroups.keys);
  final orderChanged =
      !partial && sameNames && !nodeConfigEquality.equals(oldOrder, newOrder);
  return (count, partial, orderChanged);
}

Set<SubscriptionChangeCategory> _changedCategories(Map before, Map after) {
  final result = <SubscriptionChangeCategory>{};
  for (final key in {...before.keys, ...after.keys}) {
    if (before.containsKey(key) == after.containsKey(key) &&
        nodeConfigEquality.equals(before[key], after[key])) {
      continue;
    }
    final field = key.toString().toLowerCase().replaceAll('_', '-');
    final category = switch (field) {
      'server' ||
      'address' ||
      'host' ||
      'hostname' => SubscriptionChangeCategory.server,
      'port' => SubscriptionChangeCategory.port,
      'type' => SubscriptionChangeCategory.protocol,
      'tls' ||
      'skip-cert-verify' ||
      'fingerprint' ||
      'client-fingerprint' => SubscriptionChangeCategory.tls,
      'sni' || 'servername' => SubscriptionChangeCategory.sni,
      'alpn' => SubscriptionChangeCategory.alpn,
      'reality-opts' => SubscriptionChangeCategory.reality,
      'network' => SubscriptionChangeCategory.transport,
      'ws-opts' => SubscriptionChangeCategory.webSocket,
      'grpc-opts' => SubscriptionChangeCategory.grpc,
      'udp' ||
      'udp-over-tcp' ||
      'udp-over-stream' => SubscriptionChangeCategory.udp,
      'dialer-proxy' || 'proxy' => SubscriptionChangeCategory.dialer,
      _ when isDiagnosticSecretKey(field) =>
        SubscriptionChangeCategory.authentication,
      _ => SubscriptionChangeCategory.other,
    };
    result.add(category);
    if (_secretChanged(before[key], after[key])) {
      result.add(SubscriptionChangeCategory.authentication);
    }
  }
  return result.isEmpty ? {SubscriptionChangeCategory.other} : result;
}

bool _secretChanged(Object? before, Object? after) {
  if (before is Map || after is Map) {
    final old = before is Map ? before : const {};
    final next = after is Map ? after : const {};
    for (final key in {...old.keys, ...next.keys}) {
      if (isDiagnosticSecretKey(key.toString()) &&
          (old.containsKey(key) != next.containsKey(key) ||
              !nodeConfigEquality.equals(old[key], next[key]))) {
        return true;
      }
      if (_secretChanged(old[key], next[key])) return true;
    }
  } else if (before is List || after is List) {
    final old = before is List ? before : const [];
    final next = after is List ? after : const [];
    for (var index = 0; index < old.length || index < next.length; index++) {
      if (_secretChanged(
        index < old.length ? old[index] : null,
        index < next.length ? next[index] : null,
      )) {
        return true;
      }
    }
  }
  return false;
}

/// Index strings by length, rather than scanning every node's secrets for each
/// label. Labels have a fixed size bound; secret values never leave this scope.
class _PrivateTextIndex {
  final _byLength = <int, Set<String>>{};
  void collect(Object? value, [bool sensitive = false]) {
    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString().toLowerCase();
        collect(
          entry.value,
          sensitive ||
              isDiagnosticSecretKey(key) ||
              const {
                'server',
                'address',
                'host',
                'hostname',
                'sni',
                'servername',
              }.contains(key),
        );
      }
    } else if (value is List) {
      for (final item in value) {
        collect(item, sensitive);
      }
    } else if (sensitive && value != null) {
      final text = value.toString();
      if (text.isNotEmpty && text.length <= 256) {
        (_byLength[text.length] ??= {}).add(text.toLowerCase());
      }
    }
  }

  String safeLabel(String value) {
    final label = value.trim();
    if (label.isEmpty ||
        label.length > 256 ||
        redactDiagnosticText(label) != label ||
        label.contains(RegExp(r'[\x00-\x1f\\/?=&@:]')) ||
        label.contains(
          RegExp(
            r'\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}\b|'
            r'\b[a-z0-9-]+(?:\.[a-z0-9-]+)*\.[a-z]{2,63}\b|'
            r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b|'
            r'[a-z0-9._~+-]{32,}|'
            r'\b(?:bearer|basic|token|password|credential|authorization|cookie)\b',
            caseSensitive: false,
          ),
        )) {
      return '';
    }
    final lower = label.toLowerCase();
    for (final entry in _byLength.entries) {
      if (entry.key > lower.length) continue;
      for (var index = 0; index + entry.key <= lower.length; index++) {
        if (entry.value.contains(lower.substring(index, index + entry.key))) {
          return '';
        }
      }
    }
    return label;
  }
}
