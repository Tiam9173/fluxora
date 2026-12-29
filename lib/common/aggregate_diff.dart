import 'package:collection/collection.dart';
import 'package:fluxora/models/node_cleanup.dart';

/// Request-local parsed data. Never retain a snapshot as application history.
class AggregateConfigSummary {
  final Map<String, Map>? _nodes;
  final Map<String, Map>? _groups;
  final List<String>? _rules;

  const AggregateConfigSummary._(this._nodes, this._groups, this._rules);

  factory AggregateConfigSummary.fromConfig(Map<String, dynamic> config) {
    Map<String, Map>? named(String key) {
      if (!config.containsKey(key)) {
        return {};
      }
      final values = config[key];
      if (values is! List) return null;
      final output = <String, Map>{};
      for (final item in values) {
        if (item is! Map) return null;
        final name = item['name'];
        if (name is! String || name.isEmpty || output.containsKey(name)) {
          return null;
        }
        output[name] = item;
      }
      return output;
    }

    final rules = config['rules'];
    return AggregateConfigSummary._(
      named('proxies'),
      named('proxy-groups'),
      !config.containsKey('rules')
          ? const []
          : rules is List && rules.every((item) => item is String)
          ? rules.cast<String>()
          : null,
    );
  }
}

class AggregateConfigDiff {
  final bool comparable;
  final int addedNodes;
  final int removedNodes;
  final int modifiedNodes;
  final bool nodeOrderChanged;
  final int addedGroups;
  final int removedGroups;
  final int modifiedGroups;
  final int reorderedGroupMembers;
  final bool groupOrderChanged;
  final int addedRules;
  final int removedRules;
  final bool ruleOrderChanged;

  const AggregateConfigDiff({
    this.comparable = true,
    this.addedNodes = 0,
    this.removedNodes = 0,
    this.modifiedNodes = 0,
    this.nodeOrderChanged = false,
    this.addedGroups = 0,
    this.removedGroups = 0,
    this.modifiedGroups = 0,
    this.reorderedGroupMembers = 0,
    this.groupOrderChanged = false,
    this.addedRules = 0,
    this.removedRules = 0,
    this.ruleOrderChanged = false,
  });

  bool get isEmpty =>
      comparable &&
      addedNodes + removedNodes + modifiedNodes == 0 &&
      addedGroups + removedGroups + modifiedGroups + reorderedGroupMembers == 0 &&
      addedRules + removedRules == 0 &&
      !nodeOrderChanged &&
      !groupOrderChanged &&
      !ruleOrderChanged;

  factory AggregateConfigDiff.between(
    AggregateConfigSummary previous,
    AggregateConfigSummary current,
  ) {
    final oldNodes = previous._nodes;
    final newNodes = current._nodes;
    final oldGroups = previous._groups;
    final newGroups = current._groups;
    final oldRules = previous._rules;
    final newRules = current._rules;
    if (oldNodes == null || newNodes == null || oldGroups == null ||
        newGroups == null || oldRules == null || newRules == null) {
      return const AggregateConfigDiff(comparable: false);
    }
    const order = IterableEquality<String>();
    bool reordered(Map<String, Map> oldItems, Map<String, Map> newItems) =>
        !order.equals(
          oldItems.keys.where(newItems.containsKey),
          newItems.keys.where(oldItems.containsKey),
        );
    var modifiedGroups = 0;
    var reorderedGroupMembers = 0;
    for (final entry in oldGroups.entries) {
      final old = entry.value;
      final next = newGroups[entry.key];
      if (next == null || nodeConfigEquality.equals(old, next)) {
        continue;
      }
      var membersReordered = false;
      var modified = old.length != next.length;
      for (final field in old.keys) {
        if (next.containsKey(field) &&
            nodeConfigEquality.equals(old[field], next[field])) {
          continue;
        }
        final a = old[field];
        final b = next[field];
        if ((field == 'proxies' || field == 'use') &&
            a is List && b is List &&
            a.every((item) => item is String) &&
            b.every((item) => item is String) &&
            _sequenceChanges(a.cast<String>(), b.cast<String>()) == (0, 0)) {
          membersReordered = true;
        } else {
          modified = true;
        }
      }
      if (membersReordered) reorderedGroupMembers++;
      if (modified) modifiedGroups++;
    }
    final (addedRules, removedRules) = _sequenceChanges(oldRules, newRules);
    return AggregateConfigDiff(
      addedNodes: newNodes.keys.where((name) => !oldNodes.containsKey(name)).length,
      removedNodes: oldNodes.keys.where((name) => !newNodes.containsKey(name)).length,
      modifiedNodes: oldNodes.entries.where((entry) {
        final next = newNodes[entry.key];
        return next != null && !nodeConfigEquality.equals(entry.value, next);
      }).length,
      nodeOrderChanged: reordered(oldNodes, newNodes),
      addedGroups: newGroups.keys.where((name) => !oldGroups.containsKey(name)).length,
      removedGroups: oldGroups.keys.where((name) => !newGroups.containsKey(name)).length,
      modifiedGroups: modifiedGroups,
      reorderedGroupMembers: reorderedGroupMembers,
      groupOrderChanged: reordered(oldGroups, newGroups),
      addedRules: addedRules,
      removedRules: removedRules,
      // shortcut: separate order from edits only for the same rule multiset;
      // duplicates with different counts have no unambiguous pairing.
      ruleOrderChanged: addedRules == 0 && removedRules == 0 &&
          !order.equals(oldRules, newRules),
    );
  }
}

(int added, int removed) _sequenceChanges(List<String> old, List<String> next) {
  final remaining = <String, int>{};
  for (final entry in old) {
    remaining.update(entry, (count) => count + 1, ifAbsent: () => 1);
  }
  var added = 0;
  var matched = 0;
  for (final entry in next) {
    final count = remaining[entry] ?? 0;
    if (count == 0) {
      added++;
    } else {
      matched++;
      remaining[entry] = count - 1;
    }
  }
  return (added, old.length - matched);
}
