import 'dart:convert';

import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/carrier_node.dart';
import 'package:fluxora/models/aether_wg_node.dart';
import 'package:fluxora/models/clash_config.dart';
import 'package:yaml/yaml.dart';

enum ConfigReviewScope { raw, effectiveCandidate }

enum ConfigIssueSeverity { error, warning, unknown, info }

final _spacedRuleParam = RegExp(r', +(src|no-resolve) *(?=,|$)');
final _hoppingPort = RegExp(r'^[\[\] ]*([0-9]+)[\[\] ]*$');

// Core X accepts port 0 for Hysteria2 when NewUnsignedRanges supplies
// the actual server ports. Check the bounds without expanding the ranges.
bool _hasHysteria2Ports(Object? value) {
  if (value is int) return value >= 1 && value <= 65535;
  if (value is! String) return false;
  final ranges = value.trim().split(RegExp(r'[,/]'));
  if (ranges.length > 28) return false;
  var found = false;
  for (final range in ranges) {
    if (range.isEmpty) continue;
    final bounds = range.trim().split('-');
    if (bounds.length > 2) return false;
    for (final bound in bounds) {
      final digits = _hoppingPort.firstMatch(bound)?[1];
      final port = digits == null ? null : int.tryParse(digits);
      if (port == null || port < 1 || port > 65535) return false;
    }
    found = true;
  }
  return found;
}

class ConfigPreflightIssue {
  const ConfigPreflightIssue({
    required this.severity,
    required this.code,
    required this.path,
    required this.message,
    required this.suggestion,
    this.line,
    this.column,
  });

  final ConfigIssueSeverity severity;
  final String code;
  final String path;
  final String message;
  final String suggestion;
  final int? line;
  final int? column;
}

class ConfigPreflightResult {
  const ConfigPreflightResult({
    required this.scope,
    required this.config,
    required this.issues,
    required this.totalIssues,
    required this.errorCount,
    this.issueCodes = const {},
  });

  final ConfigReviewScope scope;

  /// Internal parsed input; it may contain credentials. Never render or log it.
  final Map<String, dynamic>? config;
  final List<ConfigPreflightIssue> issues;
  final int totalIssues;
  final int errorCount;

  /// All observed issue kinds, including diagnostics omitted by the display cap.
  final Set<String> issueCodes;

  bool get isParsed => config != null;
  bool get hasErrors => errorCount > 0;
  bool get truncated => totalIssues > issues.length;
}

// package:yaml preserves merge keys. Core X resolves them before validating
// fields. Explicit keys win, followed by templates in declaration order.
Object? _expandTemplates(Object? value) {
  if (value is YamlList) return value.map(_expandTemplates).toList();
  if (value is! YamlMap) return value;
  final result = <String, dynamic>{};
  for (final entry in value.nodes.entries) {
    final key = entry.key as YamlScalar;
    final item = _expandTemplates(entry.value.value);
    if (key.value == '<<' && key.style == ScalarStyle.PLAIN) {
      for (final source in item is List ? item : [item]) {
        if (source is! Map<String, dynamic>) {
          throw const FormatException('Expected a YAML mapping.');
        }
        source.forEach((name, field) => result.putIfAbsent(name, () => field));
      }
    } else {
      result[key.value as String] = item;
    }
  }
  return result;
}

/// Read-only structural checks using the existing YAML library and ParsedRule.
/// No Core validation, provider downloads, scripts, file writes or global state.
ConfigPreflightResult preflightConfig(
  String content, {
  ConfigReviewScope scope = ConfigReviewScope.raw,
  bool scriptPending = false,
  bool effectiveConfigIncomplete = false,
  int maxIssues = 400,
}) {
  final issues = <ConfigPreflightIssue>[];
  final issueCodes = <String>{};
  var totalIssues = 0;
  var errorCount = 0;
  void add(
    ConfigIssueSeverity severity,
    String code,
    String path,
    String message,
    String suggestion, {
    int? line,
    int? column,
  }) {
    totalIssues++;
    issueCodes.add(code);
    if (severity == ConfigIssueSeverity.error) errorCount++;
    if (issues.length >= maxIssues.clamp(1, 2000)) {
      // A full list of notices must not hide the first blocking diagnostic.
      if (severity != ConfigIssueSeverity.error || errorCount != 1) return;
      issues.removeLast();
    }
    issues.add(
      ConfigPreflightIssue(
        severity: severity,
        code: code,
        path: path,
        message: message,
        suggestion: suggestion,
        line: line,
        column: column,
      ),
    );
  }

  ConfigPreflightResult result(Map<String, dynamic>? config) =>
      ConfigPreflightResult(
        scope: scope,
        config: config,
        issues: List.unmodifiable(issues),
        totalIssues: totalIssues,
        errorCount: errorCount,
        issueCodes: Set.unmodifiable(issueCodes),
      );

  if (content.length > 16 * 1024 * 1024) {
    add(
      ConfigIssueSeverity.error,
      'input_limit',
      r'$',
      'The configuration exceeds the 16 MiB review limit.',
      'Split the configuration or reduce its size before review.',
    );
    return result(null);
  }
  if (content.trimLeft().startsWith('age-encryption.org/v1') ||
      content.trimLeft().startsWith('-----BEGIN AGE ENCRYPTED FILE-----')) {
    add(
      ConfigIssueSeverity.unknown,
      'encrypted_input',
      r'$',
      'This saved profile is encrypted and was not decrypted during review.',
      'Keep its decryption key with the backup; structural checks need a decrypted candidate.',
    );
    return result(null);
  }
  Map<String, dynamic> config;
  try {
    final raw = loadYaml(content);
    if (raw is! Map || raw.keys.any((key) => key is! String)) {
      add(
        ConfigIssueSeverity.error,
        'root_mapping',
        r'$',
        'A configuration must be a mapping with text keys.',
        'Use a YAML mapping or a JSON object at the document root.',
      );
      return result(null);
    }
    // JSON conversion follows decodeNodeConfig and detaches YAML collection
    // wrappers. It also rejects aliases with cycles and non-JSON scalar values.
    final resolved = content.contains('<<') ? _expandTemplates(raw) : raw;
    config = Map<String, dynamic>.from(jsonDecode(jsonEncode(resolved)) as Map);
  } on YamlException catch (error) {
    add(
      ConfigIssueSeverity.error,
      'syntax',
      r'$',
      'The YAML or JSON document could not be parsed.',
      'Check indentation, quotes, brackets and duplicate mapping keys.',
      line: error.span?.start.line == null ? null : error.span!.start.line + 1,
      column: error.span?.start.column == null
          ? null
          : error.span!.start.column + 1,
    );
    return result(null);
  } catch (_) {
    // Parser exceptions include source excerpts; never expose them to the UI.
    add(
      ConfigIssueSeverity.error,
      'unsupported_document',
      r'$',
      'The document contains unsupported or recursive values.',
      'Use plain mappings, lists and scalar values without recursive aliases.',
    );
    return result(null);
  }

  const error = ConfigIssueSeverity.error;
  const warning = ConfigIssueSeverity.warning;
  const unknown = ConfigIssueSeverity.unknown;
  const info = ConfigIssueSeverity.info;
  List listAt(Map value, String key, String path) {
    final data = value[key];
    if (data == null) return [];
    if (data is List) return data;
    add(
      error,
      'list_type',
      path,
      'This field must be a list.',
      'Replace the value with a YAML list or remove the optional field.',
    );
    return [];
  }

  Map mapAt(String key) {
    final data = config[key];
    if (data == null) return {};
    if (data is Map) return data;
    add(
      error,
      'mapping_type',
      key,
      'This field must be a mapping.',
      'Use named entries with their settings.',
    );
    return {};
  }

  bool text(Object? value) => value is String && value.trim().isNotEmpty;
  void requiredText(Map item, String key, String path) {
    if (!text(item[key])) {
      add(
        error,
        'required_text',
        '$path.$key',
        'A non-empty text value is required.',
        'Supply the required field.',
      );
    }
  }

  void requiredEndpointValue(Map item, String key, String path) {
    final value = item[key];
    // Mihomo's adapter decoder uses WeaklyTypedInput. Numeric YAML scalars
    // (including numeric passwords) are accepted as strings at that boundary.
    if (value is num || value is bool) return;
    requiredText(item, key, path);
  }

  final nodes = listAt(config, 'proxies', 'proxies');
  final groups = listAt(config, 'proxy-groups', 'proxy-groups');
  final providers = mapAt('proxy-providers');
  final ruleProviders = mapAt('rule-providers');
  final subRules = mapAt('sub-rules');
  final names = <String, String>{};
  final graph = <String, Set<String>>{};
  final builtins = {
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'PASS',
    'PASS-RULE',
    'COMPATIBLE',
    'GLOBAL',
  };

  void register(List entries, String section) {
    for (var i = 0; i < entries.length; i++) {
      final path = '$section[$i]';
      final item = entries[i];
      if (item is! Map) {
        add(
          error,
          'entry_mapping',
          path,
          'An entry must be a mapping.',
          'Provide a name, type and the settings for this entry.',
        );
        continue;
      }
      requiredText(item, 'name', path);
      requiredText(item, 'type', path);
      final name = item['name'];
      if (!text(name)) continue;
      if (names.containsKey(name)) {
        add(
          error,
          'duplicate_name',
          '$path.name',
          'This node or group name is already defined at ${names[name]}.',
          'Give every node and group a unique name and update its references.',
        );
      } else {
        names[name as String] = path;
        graph[name] = {};
      }
      if (builtins.contains(name)) {
        add(
          warning,
          'builtin_name',
          '$path.name',
          'This name overlaps a built-in policy.',
          'Use a distinct name to avoid ambiguous policy references.',
        );
      }
    }
  }

  register(nodes, 'proxies');
  register(groups, 'proxy-groups');
  if (config.isEmpty) {
    add(
      warning,
      'empty_config',
      r'$',
      'The configuration is empty.',
      'Confirm that this is intentional before applying it.',
    );
  }
  var providerIndex = 0;
  for (final entry in providers.entries) {
    final path = 'proxy-providers[${providerIndex++}]';
    if (entry.value is! Map) {
      add(
        error,
        'provider_mapping',
        path,
        'A provider must be a mapping.',
        'Provide a provider type and its source.',
      );
      continue;
    }
    final provider = entry.value as Map;
    requiredText(provider, 'type', path);
    if (provider['type'] == 'http') requiredText(provider, 'url', path);
    if (provider['type'] == 'file') requiredText(provider, 'path', path);
    if (provider['type'] == 'inline') {
      listAt(provider, 'payload', '$path.payload');
    }
    add(
      unknown,
      'provider_unloaded',
      path,
      'Provider contents and runtime name expansion were not loaded.',
      'Review the provider contents separately; this check does not fetch them.',
    );
  }
  var ruleProviderIndex = 0;
  for (final entry in ruleProviders.entries) {
    final path = 'rule-providers[${ruleProviderIndex++}]';
    if (entry.value is! Map) {
      add(
        error,
        'provider_mapping',
        path,
        'A rule provider must be a mapping.',
        'Provide its type, behavior and source.',
      );
      continue;
    }
    final provider = entry.value as Map;
    requiredText(provider, 'type', path);
    requiredText(provider, 'behavior', path);
    if (provider['type'] == 'http') requiredText(provider, 'url', path);
    if (provider['type'] == 'file') requiredText(provider, 'path', path);
  }

  void reference(Object? target, String path, {String? owner}) {
    if (!text(target)) {
      add(
        error,
        'reference_type',
        path,
        'A policy reference must be non-empty text.',
        'Select an existing node, group or built-in policy.',
      );
      return;
    }
    if (target == owner) {
      add(
        error,
        'self_reference',
        path,
        'This policy references itself.',
        'Remove the self-reference.',
      );
      return;
    }
    if (names.containsKey(target)) {
      if (owner != null) graph[owner]?.add(target as String);
    } else if (!builtins.contains(target)) {
      add(
        providers.isEmpty && !scriptPending ? error : unknown,
        scriptPending
            ? 'script_reference_unknown'
            : providers.isEmpty
            ? 'missing_reference'
            : 'provider_reference_unknown',
        path,
        scriptPending
            ? 'The reference may be generated by the active script, which was not executed.'
            : providers.isEmpty
            ? 'The referenced node or group is not defined.'
            : 'The reference is absent locally and may depend on a provider.',
        'Check the target spelling and the configured provider contents.',
      );
    }
  }

  final aetherIdentities = <String, int>{};
  for (var i = 0; i < nodes.length; i++) {
    final node = nodes[i];
    if (node is! Map) continue;
    final path = 'proxies[$i]';
    final type = node['type'];
    if (CarrierNode.isType(type) && !CarrierNode.valid(node)) {
      add(
        error,
        'carrier_invalid',
        path,
        'Invalid Psiphon or Tor settings. Custom Tor bridges are unsupported.',
        'Check the protocol options. Omit server, port and listener fields.',
      );
    }
    if (AetherWgNode.isType(type)) {
      if (!AetherWgNode.valid(node)) {
        add(
          error,
          'aether_wg_invalid',
          path,
          'Invalid Aether/WireGuard node identity.',
          'Create or import an Aether/WireGuard node through Fluxora so it receives a valid local identity.',
        );
      } else {
        final id = node[AetherWgNode.idField] as String;
        final previous = aetherIdentities[id];
        if (previous != null) {
          add(
            error,
            'aether_wg_duplicate_identity',
            '$path.${AetherWgNode.idField}',
            'This Aether/WireGuard identity is already assigned to proxies[$previous].',
            'Give each Aether/WireGuard node a unique local identity.',
          );
        } else {
          aetherIdentities[id] = i;
        }
      }
    }
    // Protocol-specific validation belongs to Core. Only enforce the common
    // fields for protocols whose endpoint contract is known here.
    const endpointTypes = {
      'ss',
      'ssr',
      'vmess',
      'vless',
      'trojan',
      'http',
      'socks5',
      'hysteria',
      'hysteria2',
      'tuic',
      'snell',
      'anytls',
    };
    if (endpointTypes.contains(type)) {
      requiredEndpointValue(node, 'server', path);
      final port = node['port'];
      final parsedPort = port is int
          ? port
          : port is String
          ? int.tryParse(port.trim())
          : null;
      final validPort =
          parsedPort != null && parsedPort >= 1 && parsedPort <= 65535;
      final hoppingPorts = switch (type) {
        'hysteria' => port == null && text(node['ports']),
        'hysteria2' =>
          (port == null || parsedPort == 0) &&
              _hasHysteria2Ports(node['ports']),
        _ => false,
      };
      if (!validPort && !hoppingPorts) {
        add(
          error,
          'port_range',
          '$path.port',
          'The port must be an integer from 1 to 65535.',
          'Set a valid endpoint port.',
        );
      }
    }
    if (const {'trojan', 'anytls'}.contains(type) ||
        type == 'tuic' && !text(node['token'])) {
      requiredEndpointValue(node, 'password', path);
    }
    if (const {'vmess', 'vless'}.contains(type) ||
        type == 'tuic' && !text(node['token'])) {
      requiredEndpointValue(node, 'uuid', path);
    }
    if (const {'ss', 'ssr'}.contains(type)) {
      requiredEndpointValue(node, 'cipher', path);
    }
    if (type == 'snell') requiredEndpointValue(node, 'psk', path);
    if (node['dialer-proxy'] != null && node['dialer-proxy'] != '') {
      reference(
        node['dialer-proxy'],
        '$path.dialer-proxy',
        owner: node['name'] is String ? node['name'] as String : null,
      );
    }
    if (node['skip-cert-verify'] == true) {
      add(
        warning,
        'tls_verification_disabled',
        '$path.skip-cert-verify',
        'TLS certificate verification is disabled.',
        'Enable certificate verification when the endpoint supports it.',
      );
    }
  }

  const groupTypes = {
    'select',
    'url-test',
    'fallback',
    'load-balance',
    'relay',
  };
  for (var i = 0; i < groups.length; i++) {
    final group = groups[i];
    if (group is! Map) continue;
    final path = 'proxy-groups[$i]';
    final members = listAt(group, 'proxies', '$path.proxies');
    final uses = listAt(group, 'use', '$path.use');
    for (var j = 0; j < members.length; j++) {
      reference(
        members[j],
        '$path.proxies[$j]',
        owner: group['name'] is String ? group['name'] as String : null,
      );
    }
    for (var j = 0; j < uses.length; j++) {
      if (!text(uses[j]) || !providers.containsKey(uses[j])) {
        add(
          error,
          'missing_provider',
          '$path.use[$j]',
          'The referenced proxy provider is not defined.',
          'Add the provider definition or remove this reference.',
        );
      }
    }
    if (!groupTypes.contains(group['type']) && text(group['type'])) {
      add(
        unknown,
        'group_type_unknown',
        '$path.type',
        'This group type is not covered by the local checks.',
        'Confirm that the installed Core supports this type.',
      );
    }
    final dynamicMembers =
        group['include-all'] == true ||
        group['include-all-proxies'] == true ||
        group['include-all-providers'] == true;
    if (members.isEmpty && uses.isEmpty && !dynamicMembers) {
      add(
        scriptPending ? unknown : error,
        'empty_group',
        path,
        'The group has no member source.',
        'Add nodes, groups or a provider to the group.',
      );
    }
    if (dynamicMembers) {
      add(
        unknown,
        'dynamic_members',
        path,
        'The final members depend on runtime expansion and filters.',
        'Check the expanded group after applying the configuration.',
      );
    }
    if (group['type'] == 'relay' && uses.isNotEmpty) {
      add(
        warning,
        'relay_provider',
        '$path.use',
        'A provider-driven relay may change hop order when its nodes change.',
        'Review the actual chain order before use.',
      );
    }
  }

  // Iterative DFS keeps deeply nested user groups off the Dart call stack.
  void checkCycles(Map<String, Set<String>> edges, Map<String, String> paths) {
    final states = <String, int>{};
    for (final start in edges.keys) {
      if (states[start] != null) continue;
      final stack = <(String, Iterator<String>)>[
        (start, edges[start]!.iterator),
      ];
      states[start] = 1;
      while (stack.isNotEmpty) {
        final frame = stack.last;
        if (!frame.$2.moveNext()) {
          states[frame.$1] = 2;
          stack.removeLast();
          continue;
        }
        final target = frame.$2.current;
        if (states[target] == 1) {
          add(
            error,
            'reference_cycle',
            paths[frame.$1]!,
            'The policy or sub-rule references form a cycle.',
            'Remove one of the references to make the dependency graph acyclic.',
          );
        } else if (states[target] == null) {
          states[target] = 1;
          stack.add((target, edges[target]!.iterator));
        }
      }
    }
  }

  checkCycles(graph, names);

  final knownActions = RuleAction.values.map((item) => item.value).toSet();
  final subGraph = <String, Set<String>>{
    for (final key in subRules.keys) key.toString(): {},
  };
  final subPaths = <String, String>{};
  void checkRules(List rules, String prefix, {String? subOwner}) {
    for (var i = 0; i < rules.length; i++) {
      final path = '$prefix[$i]';
      final rule = rules[i];
      if (rule is! String || rule.trim().isEmpty) {
        add(
          error,
          'rule_type',
          path,
          'A rule must be non-empty text.',
          'Use a supported rule action, matching value and policy.',
        );
        continue;
      }
      final action = rule.split(',').first.trim();
      if (!knownActions.contains(action)) {
        add(
          unknown,
          'rule_action_unknown',
          path,
          'This rule action is not recognized by the local parser.',
          'Check the Core documentation for this action; its target was not inferred.',
        );
        continue;
      }
      // Core trims rule fields, including optional ", no-resolve" and ", src".
      final parsed = ParsedRule.parseString(
        rule.replaceAllMapped(_spacedRuleParam, (match) => ',${match[1]}'),
      );
      if (parsed.ruleAction == RuleAction.SUB_RULE) {
        if (!subRules.containsKey(parsed.subRule)) {
          add(
            error,
            'missing_sub_rule',
            path,
            'The referenced sub-rule is not defined.',
            'Add the sub-rule definition or correct the reference.',
          );
        } else if (subOwner != null) {
          subGraph[subOwner]!.add(parsed.subRule!);
        }
      } else {
        reference(parsed.ruleTarget, path);
      }
      if (parsed.ruleAction != RuleAction.MATCH &&
          !text(parsed.content ?? parsed.ruleProvider)) {
        add(
          error,
          'rule_value',
          path,
          'The rule is missing its matching value.',
          'Supply the domain, network, condition or provider required by this rule.',
        );
      }
      if (parsed.ruleAction == RuleAction.RULE_SET &&
          !ruleProviders.containsKey(parsed.ruleProvider)) {
        add(
          error,
          'missing_rule_provider',
          path,
          'The referenced rule provider is not defined.',
          'Add the rule provider definition or correct the reference.',
        );
      }
    }
  }

  checkRules(
    listAt(config, config.containsKey('rules') ? 'rules' : 'rule', 'rules'),
    'rules',
  );
  var subIndex = 0;
  for (final entry in subRules.entries) {
    final path = 'sub-rules[${subIndex++}]';
    subPaths[entry.key.toString()] = path;
    if (entry.value is List) {
      checkRules(entry.value as List, path, subOwner: entry.key.toString());
    } else {
      add(
        error,
        'sub_rule_list',
        path,
        'A sub-rule must contain a list of rules.',
        'Replace this value with a rule list.',
      );
    }
  }
  checkCycles(subGraph, subPaths);
  if (config.containsKey('rule') && config.containsKey('rules')) {
    add(
      warning,
      'rule_alias_conflict',
      'rules',
      'Both legacy and current rule fields are present.',
      'Keep one rules field so the source of routing rules is unambiguous.',
    );
  }
  if (config.containsKey('dns')) {
    final dns = mapAt('dns');
    if (dns.containsKey('enable') && dns['enable'] is! bool) {
      add(
        error,
        'dns_enable_type',
        'dns.enable',
        'DNS enable must be a boolean.',
        'Use true or false without quotes.',
      );
    }
    for (final key in [
      'nameserver',
      'fallback',
      'default-nameserver',
      'proxy-server-nameserver',
      'direct-nameserver',
      'fake-ip-filter',
    ]) {
      final values = listAt(dns, key, 'dns.$key');
      if (values.any((value) => !text(value))) {
        add(
          error,
          'dns_list_entry',
          'dns.$key',
          'DNS list entries must be non-empty text.',
          'Check each resolver address or filter entry.',
        );
      }
    }
    if (dns['enable'] == true &&
        (dns['nameserver'] == null ||
            (dns['nameserver'] is List &&
                (dns['nameserver'] as List).isEmpty))) {
      add(
        warning,
        'dns_nameserver_empty',
        'dns.nameserver',
        'Enabled DNS has no explicit nameserver.',
        'Review the app DNS override and Core defaults before applying.',
      );
    }
  }
  if (config['allow-lan'] == true && !config.containsKey('authentication')) {
    add(
      warning,
      'lan_without_auth',
      'allow-lan',
      'LAN access is enabled without explicit proxy authentication.',
      'Review the bind address and authentication for your network.',
    );
  }
  if (scriptPending) {
    add(
      unknown,
      'script_not_executed',
      'overrides.script',
      'An active script was not executed during review.',
      'Treat this as a partial candidate; the final script output is not verified.',
    );
  }
  if (effectiveConfigIncomplete) {
    add(
      unknown,
      'effective_config_partial',
      'overrides',
      'Runtime, aggregate or platform patches are not included in this candidate.',
      'Review these settings separately; this is not the final Core configuration.',
    );
  }
  add(
    info,
    'runtime_not_verified',
    r'$',
    'Read-only preflight does not prove runtime success.',
    'After your explicit apply action, verify the actual Core and provider behavior.',
  );
  return result(config);
}
