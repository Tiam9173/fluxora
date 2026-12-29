import 'dart:collection';

import 'package:collection/collection.dart';
import 'package:fluxora/models/models.dart';

// Maps are unordered; list order and scalar types (including int vs double)
// are part of the configuration. Never serialize a fingerprint into logs.
final nodeConfigEquality = DeepCollectionEquality(
  EqualityBy<Object?, (Type, Object?)>((value) => (value.runtimeType, value)),
);

/// The confirmation only needs names. Credentials stay in the source maps.
class NodeCleanupPlan {
  final keep = <String>{};
  final protected = <String>{};
  final different = <String>{};
  final remove = <String>{};

  NodeCleanupPlan(
    Iterable<ProfileNode> nodes, {
    required Set<String> references,
    Set<String>? failed,
  }) {
    final seen = <String>{};
    final blocked = {...references};
    final endpoints = <(String, int), List<String>>{};
    final groups = LinkedHashMap<Map, List<String>>(
      equals: nodeConfigEquality.equals,
      hashCode: nodeConfigEquality.hash,
    );
    for (final node in nodes) {
      if (node.name.isEmpty) continue;
      if (!seen.add(node.name)) blocked.add(node.name);
      if (!node.isEditable || node.retired || node.storedOnly) continue;
      if (failed == null) {
        final fields = Map.of(node.config)..remove('name');
        (groups[fields] ??= []).add(node.name);
        if (fields case {'server': String host, 'port': int port}) {
          (endpoints[(host, port)] ??= []).add(node.name);
        }
      }
    }
    if (failed != null) {
      for (final node in nodes) {
        if (!node.isEditable ||
            node.retired ||
            node.storedOnly ||
            node.name.isEmpty ||
            !failed.contains(node.name)) {
          continue;
        }
        (blocked.contains(node.name) ? protected : remove).add(node.name);
      }
      return;
    }
    for (final group in groups.values) {
      if (group.length < 2) continue;
      // A protected row may have a distinct runtime override. Never use
      // it as evidence that a second, unreferenced row is disposable.
      protected.addAll(group.where(blocked.contains));
      final eligible = group.whereNot(blocked.contains);
      if (eligible.isEmpty) continue;
      keep.add(eligible.first);
      remove.addAll(eligible.skip(1));
    }
    // Endpoint matches are explanatory only. They never authorize removal.
    for (final names in endpoints.values) {
      if (names.length < 2) continue;
      for (final name in names) {
        if (!remove.contains(name) &&
            !keep.contains(name) &&
            !protected.contains(name)) {
          (blocked.contains(name) ? protected : different).add(name);
        }
      }
    }
  }
}

bool sameNodeSnapshot(List<ProfileNode> original, List<ProfileNode> current) {
  if (original.length != current.length) return false;
  for (var i = 0; i < original.length; i++) {
    final before = original[i];
    final after = current[i];
    if (before.provider != after.provider ||
        before.storedOnly != after.storedOnly ||
        !nodeConfigEquality.equals(before.config, after.config)) {
      return false;
    }
  }
  return true;
}

Set<String> nodeReferences(Map config) {
  final names = <String>{};
  // DNS URL fragments contain bare proxy names alongside key=value options.
  void collectDns(Object? value) {
    if (value is Map) {
      value.values.forEach(collectDns);
    } else if (value is List) {
      value.forEach(collectDns);
    } else if (value is String && value.contains('#')) {
      var fragment = value.substring(value.indexOf('#') + 1);
      try {
        // Normalize literal Unicode before decoding mixed escaped names.
        fragment = Uri.decodeComponent(Uri.parse('#$fragment').fragment);
      } on FormatException {
        // Preserve literal names even in an invalid URL.
      }
      names.addAll(
        fragment
            .split('&')
            .where((part) => part.isNotEmpty && !part.contains('=')),
      );
    }
  }

  void collect(Object? value) {
    if (value is List) {
      value.forEach(collect);
    } else if (value is Map) {
      for (final entry in value.entries) {
        final field = entry.value;
        switch (entry.key) {
          case 'dns':
            collectDns(field);
          case 'proxies' when field is List &&
              field.every((item) => item is String):
            names.addAll(field.cast<String>());
          case 'dialer-proxy' || 'proxy' when field is String:
            names.add(field);
          case 'rule' || 'rules' when field is List:
            for (final rule in field.whereType<String>()) {
              final target = ParsedRule.parseString(rule).ruleTarget;
              if (target != null) names.add(target);
            }
          case 'sub-rules' when field is Map:
            for (final rules in field.values) {
              collect({'rules': rules});
            }
        }
        if (field is Map || field is List) collect(field);
      }
    }
  }

  collect(config);
  return names;
}
