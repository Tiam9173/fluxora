import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:collection/collection.dart';

enum ConfigStage { subscription, aggregate, script, user, client, privateDns }

enum SectionChange { added, removed, changed }

typedef SectionEdit = ({ConfigStage stage, SectionChange kind, int count});

/// Exists only during one generation. The receipt contains no values, scripts,
/// URLs or provider payloads. Compare at boundaries, including in-place edits.
class ConfigTrace {
  static const sections = [
    'dns',
    'rules',
    'rule-providers',
    'proxy-groups',
    'proxy-providers',
  ];
  final _previous = <String, Object>{};
  final _changes = <String, List<SectionEdit>>{};
  final stages = <ConfigStage>{};
  Digest? _digest;
  Set<String> _scriptAdditions = {};
  Set<int> _scriptRuleIndexes = const {};

  // Attribute only unique lines first introduced at the script boundary.
  // Never carry removed, duplicated or subsequently user-replaced lines.
  void _observeScriptRules(ConfigStage stage, Object? before, Object? after) {
    if (after is! List || after.length > 10000 || stage == ConfigStage.user) {
      _scriptAdditions.clear();
      return;
    }
    if (stage == ConfigStage.script) {
      if (!stages.contains(ConfigStage.subscription) ||
          (before != null && (before is! List || before.length > 10000))) {
        _scriptAdditions.clear();
        return;
      }
      _scriptAdditions = after.cast<String>().toSet();
      if (before is List) _scriptAdditions.removeAll(before);
    }
    if (_scriptAdditions.isEmpty) return;
    final seen = <String>{};
    for (final line in after.cast<String>()) {
      if (!seen.add(line)) _scriptAdditions.remove(line);
    }
    _scriptAdditions.retainAll(seen);
  }

  void observe(
    ConfigStage stage,
    Map config, {
    Iterable<String> keys = sections,
  }) {
    stages.add(stage);
    for (final key in keys) {
      final value = config[key] ?? (key == 'rules' ? config['rule'] : null);
      final previous = _previous[key];
      if (value == null && previous == null) continue;
      // Rules are usually the largest section. Strings are immutable;
      // compare the ordered list before copying instead of encoding it per stage.
      Object? encoded;
      if (key == 'rules' && value is List && value.every((e) => e is String)) {
        if (previous is List && const ListEquality().equals(value, previous)) {
          continue;
        }
        encoded = List.of(value, growable: false);
      } else if (value != null) {
        encoded = jsonEncode(value, toEncodable: (v) => v.toString());
      }
      if (encoded == previous) continue;
      if (key == 'rules') _observeScriptRules(stage, previous, encoded);
      if (encoded == null) {
        _previous.remove(key);
      } else {
        _previous[key] = encoded;
      }
      (_changes[key] ??= []).add((
        stage: stage,
        kind: previous == null
            ? SectionChange.added
            : encoded == null
            ? SectionChange.removed
            : SectionChange.changed,
        count: value is Map
            ? value.length
            : value is List
            ? value.length
            : 0,
      ));
    }
  }

  void written(String content) {
    final rules = _previous['rules'];
    if (_scriptAdditions.isNotEmpty && rules is List) {
      _scriptRuleIndexes = Set.unmodifiable({
        for (final (index, line) in rules.indexed)
          if (_scriptAdditions.contains(line)) index,
      });
    }
    _scriptAdditions = {};
    _previous.clear();
    _digest = sha256.convert(utf8.encode(content));
  }

  AppliedConfig accepted(
    String id,
    int generation, {
    bool warnings = false,
    String? profileScope,
  }) => AppliedConfig._(
    id,
    generation,
    DateTime.now(),
    Set.unmodifiable(stages),
    {
      for (final e in _changes.entries)
        e.key: List<SectionEdit>.unmodifiable(e.value),
    },
    _digest!,
    warnings,
    profileScope,
    _scriptRuleIndexes,
  );
}

class AppliedConfig {
  const AppliedConfig._(
    this.id,
    this.generation,
    this.at,
    this.stages,
    this.changes,
    this._digest,
    this.warnings,
    this.profileScope,
    this.scriptRuleIndexes,
  );
  final String id;
  final int generation;
  final DateTime at;
  final Set<ConfigStage> stages;
  final Map<String, List<SectionEdit>> changes;
  final Digest _digest;
  final bool warnings;
  final String? profileScope;
  final Set<int> scriptRuleIndexes;

  bool matches(List<int> bytes) => sha256.convert(bytes) == _digest;
}
