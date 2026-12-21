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
    _previous.clear();
    _digest = sha256.convert(utf8.encode(content));
  }

  AppliedConfig accepted(String id, int generation, {bool warnings = false}) =>
      AppliedConfig._(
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
  );
  final String id;
  final int generation;
  final DateTime at;
  final Set<ConfigStage> stages;
  final Map<String, List<SectionEdit>> changes;
  final Digest _digest;
  final bool warnings;

  bool matches(List<int> bytes) => sha256.convert(bytes) == _digest;
}
