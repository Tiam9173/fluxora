import 'dart:convert';

import 'package:yaml/yaml.dart';

import 'diagnostic_redaction.dart';

/// Plaintext export is opt-in. Inspect the bytes being archived, including
/// extensionless provider files. Never rewrite the user's source documents.
bool backupRequiresEncryption(String name, List<int> bytes) {
  final settings = name == 'config.json';
  if (!settings && !name.startsWith('profiles/')) return false;
  final previous = yamlWarningCallback;
  try {
    // Parser diagnostics can include entire lines of the source.
    yamlWarningCallback = (_, [span]) {};
    final text = utf8.decode(bytes);
    if (!settings && _secretText.hasMatch(text)) return true;
    final value = settings ? jsonDecode(text) : loadYaml(text);
    // Opaque subscriptions, malformed data and binary caches cannot be
    // inspected reliably. Keep them intact in an encrypted backup only.
    if (value is! Map && value is! List) return true;
    final seen = Set<Object>.identity();
    bool sensitive(Object? item, int depth) {
      if (depth > 64) return true;
      if (item is String) return _secretText.hasMatch(item);
      if (item is Map) {
        if (!seen.add(item)) return false;
        for (final entry in item.entries) {
          final key = entry.key;
          if (key is! String) return true;
          final field = key.toLowerCase().replaceAll(_separators, '');
          final v = entry.value;
          if (v == null ||
              v == '' ||
              (v is List && v.isEmpty) ||
              (v is Map && v.isEmpty)) {
            continue;
          }
          // Most settings use the same key conventions as diagnostics.
          // URL settings also include public defaults (e.g. GeoX mirrors).
          if ((isDiagnosticSecretKey(key) &&
                  (!settings || !_publicSettings.contains(field))) ||
              field == 'content' ||
              field == 'loginurl') {
            return true;
          }
          if (sensitive(v, depth + 1)) return true;
        }
      } else if (item is List && seen.add(item)) {
        return item.any((v) => sensitive(v, depth + 1));
      }
      return false;
    }

    return sensitive(value, 0);
  } on Object {
    return true;
  } finally {
    yamlWarningCallback = previous;
  }
}

const _publicSettings = {
  'geoxurl',
  'networkdetectionurl',
  'externaluiurl',
  'testurl',
  'overridetesturl',
  'subscriptioninfo',
  'skipauthprefixes',
};
final _separators = RegExp(r'[-_\s]');
// Covers comments and embedded documents as well as structured fields.
final _secretText = RegExp(
  r'(?:network[-_ ]?secret|identity[-_ ]?secret|auth[-_ ]?key|login[-_ ]?url|'
  r'private[-_ ]?key|api[-_ ]?key|password|token|authorization)'
  r'''["']?\s*[:=]|[?&](?:token|key|secret)='''
  r'|-----BEGIN [^-]*PRIVATE KEY-----|\btskey-|\bAGE-SECRET-KEY-'
  r'|\b(?:vless|vmess|ss|ssr|trojan|tuic|hysteria2?)://'
  r'''|\b[a-z][a-z0-9+.-]*://[^/\s"']+@''',
  caseSensitive: false,
);
