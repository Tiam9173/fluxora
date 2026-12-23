/// Advisory checks on local rules in priority order. A policy may also name
/// a node, so a missing group is a warning, never grounds for discarding it.
enum RuleCheck {
  clear, duplicate, shadowed, unknownTarget, unknown;

  bool get isIssue => this != clear && this != unknown;
}

List<RuleCheck> checkLocalRules(
  Iterable<String> rules, {
  Iterable<String> sourceRules = const [],
  Set<String> groupNames = const {},
}) {
  final seen = {for (final value in sourceRules) value.trim()};
  final prior = <(String, String)>{};
  final suffixes = <String>{};
  var catchAll = false;
  const builtIns = {
    'DIRECT', 'REJECT', 'REJECT-DROP', 'REJECT-TIN', 'PASS', 'GLOBAL', 'COMPATIBLE',
  };
  RuleCheck check(String line) {
    final value = line.trim();
    final duplicate = !seen.add(value);
    if (catchAll) return duplicate ? RuleCheck.duplicate : RuleCheck.shadowed;
    final parts = value.split(',').map((s) => s.trim()).toList();
    final kind = parts.first;
    final match = kind == 'MATCH' && parts.length == 2;
    final simple = parts.length == 3 && const {
      'DOMAIN', 'DOMAIN-SUFFIX', 'DOMAIN-KEYWORD', 'IP-CIDR', 'IP-CIDR6',
      'PROCESS-NAME', 'PROCESS-PATH', 'DST-PORT', 'SRC-PORT', 'NETWORK',
    }.contains(kind);
    if ((!match && !simple) || parts.contains('')) {
      return duplicate ? RuleCheck.duplicate : RuleCheck.unknown;
    }
    final policy = parts.last;
    final missing = groupNames.isNotEmpty &&
        !builtIns.contains(policy) && !groupNames.contains(policy);
    final domain = kind == 'DOMAIN' || kind == 'DOMAIN-SUFFIX';
    final payload = domain ? parts[1].toLowerCase() : parts[1];
    var shadowed = false;
    // PASS may continue evaluation. Optional flags and compound predicates
    // are intentionally not interpreted as unconditional matches.
    if (!missing && policy != 'PASS') {
      catchAll = match;
      shadowed = !prior.add((kind, payload));
      if (domain && payload.length <= 253) {
        var name = payload;
        while (!shadowed) {
          if (suffixes.contains(name)) {
            shadowed = true;
            break;
          }
          final dot = name.indexOf('.');
          if (dot < 0) break;
          name = name.substring(dot + 1);
        }
        if (kind == 'DOMAIN-SUFFIX') suffixes.add(payload);
      }
    }
    if (duplicate) return RuleCheck.duplicate;
    if (missing) return RuleCheck.unknownTarget;
    if (shadowed) return RuleCheck.shadowed;
    return policy == 'PASS' || groupNames.isEmpty && !builtIns.contains(policy)
        ? RuleCheck.unknown : RuleCheck.clear;
  }
  return rules.map(check).toList(growable: false);
}
