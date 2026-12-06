import 'package:fluxora/common/aggregate_plan.dart';
import 'package:fluxora/common/print.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';

class AggregateGroupRename {
  final String alias;
  final String from;
  final String to;

  const AggregateGroupRename({
    required this.alias,
    required this.from,
    required this.to,
  });
}

class AggregateMergeReport {
  final List<AggregateGroupRename> groupRenames = [];
  final List<String> droppedRules = [];
  final List<String> droppedGroupProxies = [];
  final List<String> skippedProviders = [];

  bool get isEmpty =>
      groupRenames.isEmpty &&
      droppedRules.isEmpty &&
      droppedGroupProxies.isEmpty &&
      skippedProviders.isEmpty;
}

class AggregateMemberConfig {
  final Profile profile;
  final Map<String, dynamic> config;
  final String alias;

  const AggregateMemberConfig({
    required this.profile,
    required this.config,
    required this.alias,
  });
}

/// A node pool still needs the groups used as a node's transport. Keep that
/// dependency closure without importing unrelated member selectors or rules.
List<Map> aggregateDialerGroups(Map<String, dynamic> config) {
  final nodes = (config['proxies'] as List? ?? const []).whereType<Map>();
  final nodeNames = nodes.map((node) => node['name']).toSet();
  final groups = <String, Map>{
    for (final group
        in (config['proxy-groups'] as List? ?? const []).whereType<Map>())
      if (group['name'] is String) group['name'] as String: group,
  };
  final needed = <String>{};
  void visit(String name) {
    if (nodeNames.contains(name) || isBuiltInAggregateTarget(name)) return;
    final group = groups[name];
    if (group == null) {
      throw FormatException('Unknown aggregate dialer target: $name');
    }
    if (!needed.add(name)) return;
    for (final target
        in (group['proxies'] as List? ?? const []).whereType<String>()) {
      visit(target);
    }
  }

  for (final node in nodes) {
    final dialer = node['dialer-proxy'];
    if (dialer is String && dialer.isNotEmpty) visit(dialer);
  }
  return [
    for (final entry in groups.entries)
      if (needed.contains(entry.key)) entry.value,
  ];
}

/// Extend the base subscription's node-bearing groups without adding groups or
/// changing routing rules. Group-only selectors retain their existing hierarchy;
/// relay chains and DIRECT/REJECT-only selectors are not node pools.
void extendAggregateNodePool(
  Map<String, dynamic> config, {
  required Set<String> baseNodeNames,
  required Map<String, Map<String, dynamic>> memberNodes,
  required Map<String, String> originalNames,
  required List<Map> baseGroups,
}) {
  final options = {for (final group in baseGroups) group['name']: group};
  for (final group in config['proxy-groups'] as List? ?? const []) {
    if (group is! Map ||
        !const {
          'select',
          'url-test',
          'fallback',
          'load-balance',
        }.contains(group['type'])) {
      continue;
    }
    final source = options[group['name']] ?? group;
    final names = <String>{
      ...(group['proxies'] as List? ?? const []).whereType<String>(),
    };
    final hasNodeSource =
        names.any(baseNodeNames.contains) ||
        (source['use'] is List && (source['use'] as List).isNotEmpty) ||
        source['include-all'] == true ||
        source['include-all-proxies'] == true ||
        source['include-all-providers'] == true;
    if (!hasNodeSource) continue;
    // Materialization adds an empty fallback only when no source nodes match.
    // Remove that placeholder as soon as a member supplies a real node.
    final emptyPlaceholder =
        names.length == 1 &&
        names.single == (source['empty-fallback'] ?? 'COMPATIBLE') &&
        !(source['proxies'] as List? ?? const []).contains(names.single);
    final include = proxyNameFilters(source['filter']);
    final exclude = proxyNameFilters(source['exclude-filter']);
    final excludedTypes = (source['exclude-type'] as String? ?? '')
        .toLowerCase()
        .split('|');
    for (final entry in memberNodes.entries) {
      final name = originalNames[entry.key] ?? entry.key;
      if (include.isNotEmpty &&
          !include.any((filter) => filter.hasMatch(name))) {
        continue;
      }
      if (exclude.any((filter) => filter.hasMatch(name))) continue;
      if (excludedTypes.contains(
        entry.value['type']?.toString().toLowerCase(),
      )) {
        continue;
      }
      names.add(entry.key);
    }
    if (emptyPlaceholder && names.length > 1) {
      names.remove(source['empty-fallback'] ?? 'COMPATIBLE');
    }
    group['proxies'] = names.toList();
  }
}

/// Removes rules whose proxy target disappeared after scripts or profile
/// switching. Mihomo rejects the whole config for one stale target, which can
/// otherwise leave the previous subscription active and make the new one look
/// like it failed to switch.
List<String> removeRulesWithUnknownTargets(
  Map<String, dynamic> rawConfig, {
  Set<String> knownStaleTargets = const {},
  void Function(String message)? log,
}) {
  final rules = rawConfig['rules'];
  if (rules is! List) return const [];
  final writeLog = log ?? commonPrint.log;
  final nodes = <String, String>{
    for (final node in (rawConfig['proxies'] as List? ?? const []))
      if (node is Map && node['name'] is String)
        node['name'] as String: node['name'] as String,
  };
  final groups = <String, String>{
    for (final group in (rawConfig['proxy-groups'] as List? ?? const []))
      if (group is Map && group['name'] is String)
        group['name'] as String: group['name'] as String,
  };
  final subRules =
      (rawConfig['sub-rules'] as Map?)?.keys
          .map((name) => name.toString())
          .toSet() ??
      const <String>{};
  final hasDynamicProxyProviders =
      (rawConfig['proxy-providers'] as Map?)?.isNotEmpty == true;
  final dropped = <String>[];
  final validRules = <dynamic>[];
  for (final rule in rules) {
    if (rule is! String || rule.isEmpty) {
      validRules.add(rule);
      continue;
    }
    final parsed = ParsedRule.parseString(rule);
    final target = parsed.ruleAction == RuleAction.SUB_RULE
        ? parsed.subRule
        : parsed.ruleTarget;
    final missing =
        target != null &&
            (parsed.ruleAction == RuleAction.SUB_RULE
                ? !subRules.contains(target)
                : mapAggregateRuleTarget(
                        target,
                        nodeNames: nodes,
                        groupNames: groups,
                        baseGroups: groups.keys.toSet(),
                      ) ==
                      null)
        ? target
        : null;
    if (missing != null &&
        (!hasDynamicProxyProviders || knownStaleTargets.contains(missing))) {
      dropped.add(rule);
      writeLog('config: drop rule with missing proxy target "$missing"');
    } else {
      validRules.add(rule);
    }
  }
  if (dropped.isNotEmpty) rawConfig['rules'] = validRules;
  return dropped;
}

typedef AggregateRuleProviderPathResolver =
    Future<String?> Function(String profileId, Map<String, dynamic> provider);

/// Merges member groups/rules/rule-providers into [rawConfig].
///
/// This is deliberately independent of Flutter state so the merge semantics can
/// be covered by unit tests. The caller owns provider path resolution.
Future<AggregateMergeReport> mergeAggregateMembers(
  Map<String, dynamic> rawConfig,
  List<AggregateMemberConfig> members, {
  required AggregateRuleProviderPathResolver resolveRuleProviderPath,
  bool mergeGroups = true,
  bool mergeRules = true,
  bool mergeRuleProviders = true,
  void Function(String message)? log,
}) async {
  final report = AggregateMergeReport();
  if (members.isEmpty) return report;
  final writeLog = log ?? commonPrint.log;

  final groups = rawConfig['proxy-groups'] is List
      ? List<dynamic>.from(rawConfig['proxy-groups'] as List)
      : <dynamic>[];
  rawConfig['proxy-groups'] = groups;
  final usedGroupNames = <String>{
    for (final group in groups)
      if (group is Map && group['name'] is String) group['name'] as String,
  };
  final baseRules = rawConfig['rules'] is List
      ? (rawConfig['rules'] as List).whereType<String>().toList()
      : <String>[];
  final baseHasMatch = baseRules.any(
    (rule) => ParsedRule.parseString(rule).ruleAction == RuleAction.MATCH,
  );
  final mergedRules = <String>[];
  // Membership must not rescan growing rule lists for every member. Keep the
  // ordered lists for output and use this set only for duplicate detection.
  final seenRules = baseRules.toSet();
  String? fallbackMatch;

  for (final member in members) {
    final memberGroups = member.config['proxy-groups'];
    final memberProxies = member.config['proxies'];
    final nodeMap = <String, String>{
      for (final node in (memberProxies is List ? memberProxies : const []))
        if (node is Map && node['name'] is String)
          node['name'] as String: '[${member.alias}] ${node['name']}',
    };
    final groupMap = <String, String>{};
    final requiredGroups = aggregateDialerGroups(
      member.config,
    ).map((group) => group['name']).toSet();
    if (memberGroups is List) {
      for (final group in memberGroups) {
        if (group is! Map || group['name'] is! String) continue;
        final original = group['name'] as String;
        if (!requiredGroups.contains(original) &&
            (!mergeGroups || member.profile.groupSwitches[original] == false)) {
          continue;
        }
        final candidate = '[${member.alias}] $original';
        final unique = uniqueAggregateGroupName(candidate, usedGroupNames);
        if (unique != candidate) {
          report.groupRenames.add(
            AggregateGroupRename(
              alias: member.alias,
              from: candidate,
              to: unique,
            ),
          );
        }
        groupMap[original] = unique;
        usedGroupNames.add(unique);
      }
    }

    final ruleProviderMap = mergeRuleProviders
        ? await _mergeRuleProviders(
            rawConfig,
            member,
            resolveRuleProviderPath: resolveRuleProviderPath,
            report: report,
            log: writeLog,
          )
        : const <String, String>{};

    final mergedNodes = {
      for (final node
          in (rawConfig['proxies'] as List? ?? const []).whereType<Map>())
        node['name']: node,
    };
    for (final node in (memberProxies as List? ?? const []).whereType<Map>()) {
      final dialer = node['dialer-proxy'];
      final mappedDialer = nodeMap[dialer] ?? groupMap[dialer];
      if (mappedDialer != null) {
        mergedNodes[nodeMap[node['name']]]?['dialer-proxy'] = mappedDialer;
      }
    }
    if (memberGroups is List) {
      for (final group in memberGroups) {
        if (group is! Map || group['name'] is! String) continue;
        final mappedName = groupMap[group['name'] as String];
        if (mappedName == null) continue;
        final copy = Map<String, dynamic>.from(group);
        copy['name'] = mappedName;
        final proxies = copy['proxies'];
        if (proxies is List) {
          final mappedProxies = proxies
              .map<String?>((item) {
                if (item is! String) return null;
                final mapped = nodeMap[item] ?? groupMap[item];
                if (mapped != null) return mapped;
                if (isBuiltInAggregateTarget(item) ||
                    usedGroupNames.contains(item)) {
                  return item;
                }
                writeLog(
                  'aggregate: drop unknown proxy "$item" from group $mappedName',
                );
                report.droppedGroupProxies.add('$mappedName: $item');
                return null;
              })
              .whereType<String>()
              .toList();
          copy['proxies'] =
              mappedProxies.isEmpty &&
                  (copy['use'] is! List || (copy['use'] as List).isEmpty)
              ? ['DIRECT']
              : mappedProxies;
        }
        final use = copy['use'];
        if (use is List && use.isNotEmpty) {
          // Full merge has no member provider to point at. Expand the group to
          // the member's direct nodes instead of leaving a dangling provider.
          // Keep filter/exclude-filter semantics while expanding.
          copy.remove('use');
          final existing = copy['proxies'];
          if (existing is! List || existing.isEmpty) {
            copy['proxies'] = _filterUseNodes(nodeMap, copy);
          }
        }
        groups.add(copy);
      }
    }

    if (!mergeRules) continue;
    final memberRules = member.config['rules'];
    if (memberRules is! List) continue;
    final baseGroupNames = {
      for (final group in groups)
        if (group is Map && group['name'] is String) group['name'] as String,
    };
    for (final rule in memberRules) {
      if (rule is! String || rule.isEmpty) continue;
      final parsed = ParsedRule.parseString(rule);
      if (parsed.ruleAction == RuleAction.MATCH) {
        // The base profile owns the catch-all rule. If it has none, keep one
        // member fallback at the very end so later member rules stay reachable.
        if (baseHasMatch) continue;
        var target = parsed.ruleTarget;
        if (target != null) target = groupMap[target] ?? target;
        fallbackMatch ??= parsed.copyWith(ruleTarget: target).value;
        continue;
      }
      var target = parsed.ruleTarget;
      if (target != null) {
        final mapped = mapAggregateRuleTarget(
          target,
          nodeNames: nodeMap,
          groupNames: groupMap,
          baseGroups: baseGroupNames,
        );
        if (mapped == null) {
          writeLog(
            'aggregate: skip rule with unknown target "$target" from ${member.profile.id}',
          );
          report.droppedRules.add(rule);
          continue;
        }
        target = mapped;
      }
      var subRule = parsed.subRule;
      if (subRule != null) {
        final mapped = mapAggregateRuleTarget(
          subRule,
          nodeNames: nodeMap,
          groupNames: groupMap,
          baseGroups: baseGroupNames,
        );
        if (mapped == null) {
          writeLog(
            'aggregate: skip SUB-RULE with unknown target "$subRule" from ${member.profile.id}',
          );
          report.droppedRules.add(rule);
          continue;
        }
        subRule = mapped;
      }
      var provider = parsed.ruleProvider;
      if (provider != null) {
        final mapped = ruleProviderMap[provider];
        if (mapped == null) {
          writeLog(
            'aggregate: skip rule with unmerged provider "$provider" from ${member.profile.id}',
          );
          report.droppedRules.add(rule);
          continue;
        }
        provider = mapped;
      }
      final next = parsed.copyWith(
        ruleTarget: target,
        subRule: subRule,
        ruleProvider: provider,
      );
      final value = next.value;
      if (seenRules.add(value)) {
        mergedRules.add(value);
      }
    }
  }

  if (fallbackMatch != null && !baseHasMatch) {
    mergedRules.add(fallbackMatch);
  }
  if (mergedRules.isEmpty) return report;
  final matchIndex = baseRules.indexWhere(
    (rule) => ParsedRule.parseString(rule).ruleAction == RuleAction.MATCH,
  );
  final nextRules = List<String>.from(baseRules);
  if (matchIndex == -1) {
    nextRules.addAll(mergedRules);
  } else {
    nextRules.insertAll(matchIndex, mergedRules);
  }
  rawConfig['rules'] = nextRules;
  return report;
}

List<String> _filterUseNodes(
  Map<String, String> nodeMap,
  Map<String, dynamic> group,
) {
  RegExp? include;
  RegExp? exclude;
  try {
    final filter = group['filter'];
    if (filter is String && filter.isNotEmpty) include = RegExp(filter);
    final excludeFilter = group['exclude-filter'];
    if (excludeFilter is String && excludeFilter.isNotEmpty) {
      exclude = RegExp(excludeFilter);
    }
  } catch (_) {
    // Invalid regex: keep all member nodes instead of producing an empty group.
  }
  final names = nodeMap.entries
      .where((entry) {
        if (include != null && !include.hasMatch(entry.key)) return false;
        if (exclude != null && exclude.hasMatch(entry.key)) return false;
        return true;
      })
      .map((entry) => entry.value)
      .toList();
  return names.isEmpty ? ['DIRECT'] : names;
}

Future<Map<String, String>> _mergeRuleProviders(
  Map<String, dynamic> rawConfig,
  AggregateMemberConfig member, {
  required AggregateRuleProviderPathResolver resolveRuleProviderPath,
  required AggregateMergeReport report,
  required void Function(String message) log,
}) async {
  final source = member.config['rule-providers'];
  if (source is! Map) return const {};
  final target = rawConfig['rule-providers'] is Map
      ? Map<String, dynamic>.from(rawConfig['rule-providers'] as Map)
      : <String, dynamic>{};
  final mapping = <String, String>{};
  for (final entry in source.entries) {
    final key = 'agg_${member.profile.id}_${entry.key}';
    final value = entry.value;
    if (value is! Map) continue;
    final copy = Map<String, dynamic>.from(value);
    final resolvedPath = await resolveRuleProviderPath(member.profile.id, copy);
    if (resolvedPath == null && copy['type'] == 'file') {
      log(
        'aggregate: skip file rule-provider "${entry.key}" from ${member.profile.id}, path not found',
      );
      report.skippedProviders.add('${member.alias}: ${entry.key}');
      continue;
    }
    if (resolvedPath != null) copy['path'] = resolvedPath;
    target[key] = copy;
    mapping[entry.key.toString()] = key;
  }
  if (target.isNotEmpty) rawConfig['rule-providers'] = target;
  return mapping;
}
