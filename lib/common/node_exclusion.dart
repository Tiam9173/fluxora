import 'package:fluxora/common/app_localizations.dart';
import 'provider_script.dart';

/// Excludes matching node names without deleting subscription definitions.
void applyNodeExclusion(Map<String, dynamic> config, String pattern) {
  if (pattern.trim().isEmpty) return;
  final filters = proxyNameFilters(pattern);
  final groups = (config['proxy-groups'] as List?) ?? const [];
  final protected = <String>{
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'COMPATIBLE',
    'PASS',
    for (final group in groups.whereType<Map>())
      if (group['name'] is String) group['name'] as String,
  };
  void appendFilter(Map target, {bool protectGroups = false}) {
    final previous = target['exclude-filter'];
    final excluded = protectGroups
        ? pattern
              .split('`')
              .map((expression) {
                // Mihomo uses regexp2. Anchor only the guard, then retain search
                // semantics and scoped flags of each user expression.
                final names = protected
                    .map((name) => RegExp.escape(name).replaceAll('`', r'\x60'))
                    .join('|');
                return '\\A(?!(?:$names)\\z)[\\s\\S]*?(?:$expression)';
              })
              .join('`')
        : pattern;
    // Backticks separate independent expressions in Mihomo, preserving flags
    // and precedence in an existing subscription filter.
    target['exclude-filter'] = previous is String && previous.isNotEmpty
        ? '$previous`$excluded'
        : excluded;
  }

  // Validate before editing any group so a rejected filter leaves it intact.
  final replacements = <Map, List>{};
  for (final group in groups.whereType<Map>()) {
    final dynamicMembers =
        group['include-all'] == true ||
        group['include-all-proxies'] == true ||
        group['include-all-providers'] == true ||
        (group['use'] is List && (group['use'] as List).isNotEmpty);
    if (group['proxies'] case final List nodes) {
      final kept = nodes
          .where(
            (name) =>
                name is! String ||
                protected.contains(name) ||
                !filters.any((filter) => filter.hasMatch(name)),
          )
          .toList();
      if (kept.isEmpty && !dynamicMembers && nodes.isNotEmpty) {
        throw FormatException(
          appLocalizations.uiExclusionEmptyGroup(group['name'] ?? ''),
        );
      }
      replacements[group] = kept;
    }
  }
  for (final group in groups.whereType<Map>()) {
    if (replacements[group] case final nodes?) group['proxies'] = nodes;
    if (group['use'] != null ||
        group['include-all'] == true ||
        group['include-all-proxies'] == true ||
        group['include-all-providers'] == true) {
      appendFilter(group, protectGroups: true);
      // An emptied provider must not silently become a DIRECT connection.
      group.putIfAbsent('empty-fallback', () => 'REJECT');
    }
  }
  if (config['proxy-providers'] case final Map providers) {
    for (final provider in providers.values.whereType<Map>()) {
      appendFilter(provider);
    }
  }
}
