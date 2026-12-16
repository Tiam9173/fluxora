/// Serverless Aether nodes. Only ArasClient links may carry a source-local
/// listener hint. It is never persisted, reused or included in exports.
abstract final class CarrierNode {
  static bool isType(Object? type) => type == 'psiphon' || type == 'tor';

  static final _scheme = RegExp(r'^(psiphon|tor)://', caseSensitive: false);
  static final _region = RegExp(r'^[A-Z]{2}$');
  static final _port = RegExp(r'^[0-9]{1,5}$');
  static final _controls = RegExp(r'[\x00-\x1f\x7f-\x9f]');

  static bool isLink(String text) => _scheme.hasMatch(text);

  static bool validRegion(String region) =>
      region.isEmpty || _region.hasMatch(region);

  static bool valid(Map node) {
    final name = node['name'];
    if (name is! String || name.trim().isEmpty || _controls.hasMatch(name)) {
      return false;
    }
    return switch (node['type']) {
      'psiphon' =>
        node.keys.every(const {'name', 'type', 'region', 'mode'}.contains) &&
            (!node.containsKey('region') ||
                node['region'] is String && validRegion(node['region'])) &&
            (!node.containsKey('mode') ||
                const {'auto', 'cdn', 'direct'}.contains(node['mode'])),
      'tor' =>
        node.keys.every(const {'name', 'type', 'bridges', 'relays'}.contains) &&
            (!node.containsKey('bridges') ||
                const {'auto', 'first', 'never'}.contains(node['bridges'])) &&
            (!node.containsKey('relays') ||
                const {'auto', 'only', 'off'}.contains(node['relays'])),
      _ => false,
    };
  }

  static Map<String, String> options(Map node) => node['type'] == 'psiphon'
      ? {'region': node['region'] ?? '', 'mode': node['mode'] ?? 'auto'}
      : {
          'bridges': node['bridges'] ?? 'auto',
          'relays': node['relays'] ?? 'auto',
        };

  static Map<String, dynamic>? fromLink(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !isType(uri.scheme) ||
        uri.authority.isNotEmpty ||
        uri.path.isNotEmpty ||
        !uri.hasQuery && !uri.hasFragment) {
      return null;
    }
    final params = uri.queryParametersAll;
    const supportedKeys = {'listen', 'region', 'mode', 'bridges', 'relays'};
    if (params.entries.any(
      (p) => p.value.length != 1 || !supportedKeys.contains(p.key),
    )) {
      return null;
    }
    final fields = {for (final e in params.entries) e.key: e.value.single};
    final listen = fields.remove('listen');
    if (listen != null &&
        (!_port.hasMatch(listen) ||
            int.parse(listen) < 1 ||
            int.parse(listen) > 65535)) {
      return null;
    }
    if (fields.containsKey('region')) {
      fields['region'] = fields['region']!.toUpperCase();
    }
    final fragment = Uri.decodeComponent(uri.fragment);
    if (_controls.hasMatch(fragment)) return null;
    final label = uri.scheme == 'tor' ? 'Tor' : 'Psiphon';
    final name = fragment.trim().isNotEmpty
        ? fragment.trim()
        : [
            label,
            ...fields.values.where((v) => v.isNotEmpty && v != 'auto'),
          ].join(' ');
    final node = {'name': name, 'type': uri.scheme, ...fields};
    if (!valid(node)) return null;
    return <String, dynamic>{
      'name': name,
      'type': uri.scheme,
      for (final field in options(node).entries)
        if (field.value.isNotEmpty) field.key: field.value,
    };
  }

  static String? toLink(Map node) {
    if (!valid(node)) return null;
    final fields = options(node)..removeWhere((key, value) => value.isEmpty);
    final query = Uri(queryParameters: fields).query;
    return '${node['type']}://?$query#${Uri.encodeComponent(node['name'])}';
  }
}
