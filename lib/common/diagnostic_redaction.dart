const _hiddenDiagnosticValue = '[REDACTED]';

bool isDiagnosticSecretKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[-_\s]'), '');
  return const [
        'pass',
        'pwd',
        'uid',
        'key',
        'psk',
        'username',
      ].contains(normalized) ||
      const [
        'password',
        'passwd',
        'secret',
        'token',
        'uuid',
        'subscription',
        'url',
        'credential',
        'auth',
        'header',
        'privatekey',
        'presharedkey',
        'apikey',
        'clientkey',
        'cookie',
      ].any(normalized.contains);
}

final _diagnosticUrls = RegExp(r'''[a-zA-Z][a-zA-Z0-9+.-]*://[^\s<>"']+''');
final _diagnosticAuth = RegExp(
  r'\b(?:Bearer|Basic)\s+\S+',
  caseSensitive: false,
);
final _diagnosticSecrets = RegExp(
  r'''(?:password|passwd|token|secret|credential|auth[-_]?key|authorization|cookie|private[-_]?key|psk|uuid)["']?\s*[:=]\s*[^\n,;]+''',
  caseSensitive: false,
);
final _diagnosticPrivateKeys = RegExp(
  r'-----BEGIN [^-]*(?:PRIVATE KEY|KEY)-----[\s\S]*?(?:-----END [^-]+-----|$)',
  caseSensitive: false,
);

final _encodedLink = RegExp(
  r'%(?:25)*3a%(?:25)*2f%(?:25)*2f',
  caseSensitive: false,
);

/// Keep regular log messages intact. Never decode a nested URL into a log.
String redactLogText(String value) {
  if (value.contains('%') && _encodedLink.hasMatch(value)) {
    return _hiddenDiagnosticValue;
  }
  if (value.contains('-----')) {
    value = value.replaceAll(_diagnosticPrivateKeys, _hiddenDiagnosticValue);
  }
  if (value.contains('://')) {
    value = value.replaceAll(_diagnosticUrls, _hiddenDiagnosticValue);
  }
  value = value.replaceAll(_diagnosticAuth, _hiddenDiagnosticValue);
  if (value.contains(':') || value.contains('=')) {
    value = value.replaceAll(_diagnosticSecrets, _hiddenDiagnosticValue);
  }
  return value;
}

/// Applies the same privacy and size bounds to diagnostic keys and values.
String redactDiagnosticText(String value) {
  final safe = redactLogText(value);
  return safe.length > 256 ? '${safe.substring(0, 256)}...[TRUNCATED]' : safe;
}

/// Produces a detached, bounded JSON value before telemetry is retained or
/// exported. Nested collections must not bypass redaction or mutate afterwards.
Object? redactDiagnosticValue(Object? value) {
  var remaining = 512;
  Object? visit(Object? item, int depth) {
    if (depth > 16 || remaining-- <= 0) return '[TRUNCATED]';
    if (item is Map) {
      final result = <String, dynamic>{};
      for (final entry in item.entries.take(100)) {
        if (remaining <= 0) break;
        final key = entry.key.toString();
        final safeKey = redactDiagnosticText(key);
        var outputKey = safeKey;
        var suffix = 1;
        while (result.containsKey(outputKey)) {
          outputKey = '$safeKey (${++suffix})';
        }
        result[outputKey] = isDiagnosticSecretKey(key)
            ? _hiddenDiagnosticValue
            : visit(entry.value, depth + 1);
      }
      return Map<String, dynamic>.unmodifiable(result);
    }
    if (item is Iterable) {
      final result = <Object?>[];
      for (final element in item.take(100)) {
        if (remaining <= 0) break;
        result.add(visit(element, depth + 1));
      }
      return List<Object?>.unmodifiable(result);
    }
    if (item is String) {
      return redactDiagnosticText(item);
    }
    if (item == null || item is bool || (item is num && item.isFinite)) {
      return item;
    }
    return '[UNSUPPORTED]';
  }

  return visit(value, 0);
}
