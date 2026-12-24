import 'dart:io';
import 'dart:isolate';
import 'dart:convert';
import 'package:yaml/yaml.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/dns_query.dart';

final _invalidGroup = RegExp(r'[,\x00-\x1F]');
final _invalidProcessPath = RegExp(r'[,\x00-\x1F\x7F*?]');
bool validRuleGroup(String target) =>
    target.isNotEmpty &&
    target.trim() == target &&
    !_invalidGroup.hasMatch(target);

/// Builds an exact process-path rule only for an absolute, unambiguous path.
/// Core X compares paths case-insensitively and does not restrict the UID.
/// Keep the observed spelling; the preview must explain this wider scope.
String? exactProcessPathRule(String path, String target) {
  final absolute =
      path.startsWith('/') ||
      RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path) ||
      RegExp(r'^\\\\[^\\]+\\[^\\]+(?:\\.*)?$').hasMatch(path);
  if (!validRuleGroup(target) ||
      path.isEmpty ||
      path.trim() != path ||
      !absolute ||
      _invalidProcessPath.hasMatch(path)) {
    return null;
  }
  return 'PROCESS-PATH,$path,$target';
}

/// Only single addresses and literal DNS names are accepted. An input must
/// never supply another rule parameter, an action or an expanded network.
String? exactRule(String value, String target) {
  if (!validRuleGroup(target)) return null;
  final ip = InternetAddress.tryParse(value);
  if (ip != null && !value.contains('%')) {
    return ip.type == InternetAddressType.IPv4
        ? 'IP-CIDR,${ip.address}/32,$target,no-resolve'
        : 'IP-CIDR6,${ip.address}/128,$target,no-resolve';
  }
  if (!isDnsQueryName(value) ||
      value.contains('*') ||
      value.startsWith('.') ||
      value.endsWith('.') ||
      RegExp(r'^[\d.]+$|[,\s/:%]').hasMatch(value)) {
    return null;
  }
  return 'DOMAIN,${normalizeDnsQueryName(value)},$target';
}

bool ruleConflict(String proposed, List<String> existing, int position) {
  final match = proposed.split(',');
  for (final (i, line) in existing.indexed) {
    if (line == proposed) return true;
    if (i >= position) continue;
    final p = line.split(',').map((s) => s.trim()).toList();
    if (p.length == 2 && p.first == 'MATCH') return true;
    if (p.length < 3) continue;
    if (p[0] == match[0] &&
        (match[0] == 'PROCESS-PATH'
            ? RegExp(
                '^${RegExp.escape(p[1])}\$',
                caseSensitive: false,
                unicode: true,
              ).hasMatch(match[1])
            : p[1].toLowerCase() == match[1]) &&
        !p.skip(3).contains('src')) {
      return true;
    }
    if (match.first == 'DOMAIN' &&
        p.first == 'DOMAIN-SUFFIX' &&
        (match[1] == p[1].toLowerCase() ||
            match[1].endsWith('.${p[1].toLowerCase()}'))) {
      return true;
    }
  }
  return false;
}

OverrideData withExactRule(OverrideData before, Rule rule, bool first) {
  if (!before.enable &&
      (before.rule.addedRules.isNotEmpty ||
          before.rule.overrideRules.isNotEmpty)) {
    throw StateError('Inactive overrides require review');
  }
  final target = before.enable
      ? before.rule
      : before.rule.copyWith(type: OverrideRuleType.added);
  return OverrideData(
    enable: true,
    rule: target.updateRules(
      (rules) => first ? [rule, ...rules] : [...rules, rule],
    ),
  );
}

class ConnectionRuleEdit {
  const ConnectionRuleEdit({
    required this.receipt,
    required this.profile,
    required this.next,
    required this.rule,
    required this.target,
    this.undo = false,
  });
  final AppliedConfig receipt;
  final Profile profile;
  final OverrideData next;
  final Rule rule;
  final String target;
  final bool undo;

  bool get isBuiltinTarget => target == 'DIRECT' || target == 'REJECT';

  bool targetIsAvailable(Iterable<String> groupNames) =>
      isBuiltinTarget || groupNames.contains(target);

  bool current(Profile? active, AppliedConfig? applied, int generation) =>
      applied == receipt &&
      receipt.id == profile.id &&
      receipt.generation == generation &&
      active == profile &&
      !profile.isUpdating &&
      !receipt.warnings;

  void verify(Map<String, dynamic> candidate) {
    final rules = candidate['rules'];
    final groups = candidate['proxy-groups'];
    final fields = rule.value.split(',');
    if (rules is! List ||
        groups is! List ||
        fields.length < 3 ||
        fields[2] != target ||
        (!isBuiltinTarget &&
            groups.whereType<Map>().where((g) => g['name'] == target).length !=
                1) ||
        rules.where((e) => e == rule.value).length != (undo ? 0 : 1)) {
      throw StateError('Rule changed');
    }
    if (!undo &&
        ruleConflict(
          rule.value,
          rules.take(rules.indexOf(rule.value)).whereType<String>().toList(),
          rules.length,
        )) {
      throw StateError('An earlier rule takes precedence');
    }
  }
}

/// Match all counters in one pass so a workbench never scans the entire
/// controller response once per visible row. A repeated type + payload is
/// ambiguous even if the policies differ. Never infer a connection from hits.
Map<int, int> confirmedRuleCounts(Object? json, List<String> rules) {
  if (json is! Map || rules.isEmpty || rules.length > 10000) return const {};
  final entries = json['rules'];
  if (entries is! List || entries.length != rules.length) return const {};
  final seen = <(String, String), int>{};
  final results = <int, int>{};
  for (final (i, e) in entries.indexed) {
    if (e is! Map || e['index'] is! int || e['index'] != i) return const {};
    final type = e['type'];
    final payload = e['payload'];
    if (type is! String || payload is! String) return const {};
    if (payload.isEmpty || type.isEmpty) continue;
    final identity = (type.toLowerCase(), payload);
    final first = seen.putIfAbsent(identity, () => i);
    if (first != i) {
      results.remove(first);
      continue;
    }
    final line = rules[i].split(',').map((s) => s.trim()).toList();
    if (line.length < 3 ||
        line[0].replaceAll('-', '').toLowerCase() != identity.$1 ||
        line[1] != payload ||
        line[2].isEmpty ||
        line[2] != e['proxy']) {
      continue;
    }
    final extra = e['extra'];
    if (extra is Map && extra['disabled'] == false) {
      final hits = extra['hitCount'];
      if (hits is int && hits >= 0) results[i] = hits;
    }
  }
  return results;
}

int? confirmedRuleHits(
  Object? json,
  List<String> rules,
  String type,
  String payload,
  String observedPolicy,
) {
  if (json is! Map || payload.isEmpty) return null;
  final counts = confirmedRuleCounts(json, rules);
  for (final entry in counts.entries) {
    final row = json['rules'][entry.key];
    if (row['type'] == type &&
        row['payload'] == payload &&
        row['proxy'] == observedPolicy) {
      return entry.value;
    }
  }
  return null;
}

Future<List<String>> readAcceptedRules(String path, AppliedConfig receipt) =>
    Isolate.run(() async {
      final file = File(path);
      if (await file.length() > 16 * 1024 * 1024) throw const FormatException();
      final bytes = await file.readAsBytes();
      if (!receipt.matches(bytes)) throw const FormatException();
      final parsed = loadYaml(utf8.decode(bytes));
      final rules = parsed['rules'];
      if (rules is! List ||
          rules.length > 10000 ||
          rules.any((r) => r is! String)) {
        throw const FormatException();
      }
      return rules.cast<String>().toList(growable: false);
    });

// One undo slot per controller. No profile, subscription URL or secret is kept.
class RuleUndo {
  const RuleUndo(this.receipt, this.before, this.after, this.rule, this.target);
  final AppliedConfig receipt;
  final OverrideData before, after;
  final Rule rule;
  final String target;

  // A counter cannot prove this. Require the new tracker's own match, its
  // observed outermost group and the configuration acceptance timestamp.
  bool observed(TrackerInfo info) {
    if (info.start.isBefore(receipt.at) ||
        info.chains.isEmpty ||
        info.chains.last != target) {
      return false;
    }
    final fields = rule.value.split(',');
    if (fields.length < 3 ||
        fields[2] != target ||
        fields[1] != info.rulePayload) {
      return false;
    }
    return switch (fields.first) {
      'DOMAIN' => info.rule == 'Domain',
      'IP-CIDR' || 'IP-CIDR6' => info.rule == 'IPCIDR',
      'PROCESS-PATH' => info.rule == 'ProcessPath',
      _ => false,
    };
  }

  ConnectionRuleEdit edit(Profile active) {
    if (active.id != receipt.id || active.overrideData != after) {
      throw StateError('Rule changed');
    }
    return ConnectionRuleEdit(
      receipt: receipt,
      profile: active,
      next: before,
      rule: rule,
      target: target,
      undo: true,
    );
  }
}
