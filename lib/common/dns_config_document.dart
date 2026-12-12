import 'dart:convert';

import 'package:fluxora/models/clash_config.dart';
import 'package:yaml/yaml.dart';

class DnsConfigDocumentException implements Exception {
  const DnsConfigDocumentException([this.field = 'dns']);
  final String field;
}

/// Accept a DNS section or a document containing only that section. Reject
/// unknown fields rather than silently discarding part of the user's file.
Dns parseDnsConfigDocument(String content) {
  if (content.length > 1024 * 1024) throw const DnsConfigDocumentException();
  dynamic document;
  try {
    // Detach YAML wrappers and reject recursive aliases without exposing source
    // excerpts (resolver URLs may contain credentials) in error messages.
    document = jsonDecode(jsonEncode(loadYaml(content)));
  } catch (_) {
    throw const DnsConfigDocumentException();
  }
  if (document is! Map || document.isEmpty) {
    throw const DnsConfigDocumentException();
  }
  final raw = document.containsKey('dns') ? document['dns'] : document;
  if (document.containsKey('dns') && document.length != 1) {
    throw const DnsConfigDocumentException();
  }
  if (raw is! Map || raw.keys.any((key) => key is! String)) {
    throw const DnsConfigDocumentException();
  }
  final json = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
  final schema = jsonDecode(jsonEncode(const Dns().toCoreJson())) as Map;
  void validate(Map values, Map defaults, String path) {
    for (final entry in values.entries) {
      final field = '$path${entry.key}';
      if (!defaults.containsKey(entry.key) || entry.value == null) {
        throw DnsConfigDocumentException(
          defaults.containsKey(entry.key) ? field : path,
        );
      }
      final value = entry.value;
      final expected = defaults[entry.key];
      final valid = switch (expected) {
        bool() => value is bool,
        int() =>
          value is int && (entry.key == 'listen-routing-mark' || value >= 0),
        String() => value is String,
        List() => value is List && value.every((v) => v is String),
        Map() => value is Map && value.keys.every((v) => v is String),
        _ => false,
      };
      if (!valid) throw DnsConfigDocumentException(field);
      if (expected is Map && value is Map) {
        if (entry.key == 'fallback-filter') {
          validate(value, expected, '$field.');
        } else {
          for (final resolver in value.values) {
            if (!(resolver is String && resolver.isNotEmpty) &&
                !(resolver is List &&
                    resolver.isNotEmpty &&
                    resolver.every((v) => v is String && v.isNotEmpty))) {
              throw DnsConfigDocumentException(field);
            }
          }
        }
      }
    }
  }

  validate(json, schema, 'dns.');
  try {
    return Dns.fromJson(json).copyWith(configurationVersion: 1);
  } catch (_) {
    throw const DnsConfigDocumentException();
  }
}

Map<String, String> dnsPolicyFormValues(Dns dns) => {
  for (final entry in dns.nameserverPolicy.entries)
    entry.key: entry.value is List
        ? (entry.value as List).join(', ')
        : entry.value as String,
};

Map<String, dynamic> updateDnsPolicyFromForm(
  Dns dns,
  Map<String, String> edited,
) {
  final displayed = dnsPolicyFormValues(dns);
  return {
    for (final entry in edited.entries)
      entry.key: displayed[entry.key] == entry.value
          ? dns.nameserverPolicy[entry.key]
          : entry.value
                .split(RegExp(r'[,;\s]+'))
                .where((s) => s.isNotEmpty)
                .toList(),
  };
}
