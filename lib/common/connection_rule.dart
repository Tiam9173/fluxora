import 'dart:io';
import 'dart:isolate';
import 'dart:convert';
import 'package:yaml/yaml.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/dns_query.dart';

final _invalidGroup = RegExp(r'[,\x00-\x1F]');
bool validRuleGroup(String target) =>
    target.isNotEmpty &&
    target.trim() == target &&
    !_invalidGroup.hasMatch(target);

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
        p[1].toLowerCase() == match[1] &&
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
    if (rules is! List ||
        groups is! List ||
        groups.whereType<Map>().where((g) => g['name'] == target).length != 1 ||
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

/// Only unambiguous, top-level rules with an exact type, payload and target
/// qualify. Never use the index alone or treat a counter as a connection.
int? confirmedRuleHits(
  Object? json,
  List<String> rules,
  String type,
  String payload,
  String observedPolicy,
) {
  if (json is! Map ||
      rules.isEmpty ||
      rules.length > 10000 ||
      payload.isEmpty) {
    return null;
  }
  final entries = json['rules'];
  if (entries is! List || entries.length != rules.length) return null;
  int? result;
  for (final (i, e) in entries.indexed) {
    if (e is! Map || e['index'] != i) return null;
    if (e['type'] != type || e['payload'] != payload) continue;
    if (result != null) return null;
    final line = rules[i].split(',').map((s) => s.trim()).toList();
    if (line.length < 3 ||
        line[0].replaceAll('-', '').toLowerCase() != type.toLowerCase() ||
        line[1] != payload ||
        line[2] != observedPolicy ||
        line[2] != e['proxy']) {
      return null;
    }
    final extra = e['extra'];
    if (extra is! Map ||
        extra['disabled'] != false ||
        extra['hitCount'] is! int) {
      return null;
    }
    result = extra['hitCount'] as int;
    if (result < 0) return null;
  }
  return result;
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
