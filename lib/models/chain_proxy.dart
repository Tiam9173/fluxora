import 'package:fluxora/common/app_localizations.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/services/runtime_config_patch.dart';

typedef ChainPolicyAliases =
    Map<String, ({String source, Map<String, String> members})>;

/// Only subscription-owned, visible manual groups can be explicitly targeted.
bool isInjectionSelector(Map group) {
  final name = group['name'];
  return name is String &&
      name.trim().isNotEmpty &&
      !const {
        'GLOBAL',
        'DIRECT',
        'REJECT',
        'REJECT-DROP',
        'PASS',
        'COMPATIBLE',
      }.contains(name) &&
      group['type'] == 'select' &&
      group['hidden'] != true &&
      group[fixedProviderNodeKey] != true &&
      group['x-fluxora-warp-default'] == null;
}

/// Mihomo puts static members before providers and defaults to the first one.
/// Keep the source selector (including filters and default-selected) intact.
String preserveProviderDefault(
  Map group,
  List<dynamic> groups,
  Set<String> names, {
  String? warpProxy,
}) {
  final base = '${group['name']} · 订阅默认';
  var name = base;
  for (var i = 2; names.contains(name); i++) {
    name = '$base $i';
  }
  names.add(name);
  groups.add({
    ...group,
    'name': name,
    'hidden': true,
    if (warpProxy != null)
      'x-fluxora-warp-default': warpProxy
    else
      'x-fluxora-chain-default': true,
  });
  return name;
}

// These keys exist only in the app's JSON. Localized aggregate selectors
// change their display name with the language or the member alias.
const aggregateSelectorKey = '\u0000aggregate';
const memberSelectorPrefix = '\u0000member:';

Set<String>? resolveInjectionGroups(
  List<String>? selected,
  Map<String, String> labels,
) => selected == null
    ? null
    : {
        for (final key in selected)
          if (key == aggregateSelectorKey ||
              key.startsWith(memberSelectorPrefix))
            ?labels[key]
          else
            key,
      };

/// Missing profile = legacy automatic injection. Empty = no ordinary groups.
Map<String, List<String>> parseInjectionGroups(Object? value) {
  if (value is! Map) return const {};
  return {
    for (final entry in value.entries)
      if (entry.key case final String id when id.isNotEmpty)
        id: entry.value is List
            ? (entry.value as List)
                  .whereType<String>()
                  .where((name) => name.trim().isNotEmpty)
                  .toSet()
                  .toList()
            : const [],
  };
}

Map<String, List<String>> updateInjectionGroups(
  Map<String, List<String>> current,
  String profileId,
  List<String>? groups,
) {
  final next = {...current}..remove(profileId);
  if (groups != null) next[profileId] = groups;
  return next;
}

Set<String> proxyDependencyClosure(
  Iterable<String> roots,
  Iterable<dynamic> groups,
  Iterable<dynamic> proxies, [
  Map providers = const {},
]) {
  final dependencies = <Object, Iterable<Object>>{};
  for (final group in groups.whereType<Map>()) {
    final members = group['proxies'];
    if (group['name'] case final String name) {
      if (group[fixedProviderNodeKey] == true) {
        dependencies[name] = [
          if (group[providerNodeDialerKey] case final String dialer) dialer,
        ];
        continue;
      }
      dependencies[name] = [
        if (members is List) ...members.whereType<String>(),
        for (final provider in (group['use'] as List?) ?? const [])
          (provider: provider.toString()),
        if (group['include-all'] == true ||
            group['include-all-proxies'] == true)
          for (final p in proxies.whereType<Map>())
            if (p['name'] is String) p['name'] as String,
        if (group['include-all'] == true ||
            group['include-all-providers'] == true)
          for (final p in providers.keys) (provider: p.toString()),
      ];
    }
  }
  for (final entry in providers.entries) {
    final value = entry.value;
    if (value is! Map) continue;
    final override = value['override'];
    final dialer =
        (override is Map ? override['dialer-proxy'] : null) ??
        value['dialer-proxy'];
    dependencies[(provider: entry.key.toString())] = [
      if (dialer is String)
        dialer
      else
        for (final p
            in ((value['payload'] as List?) ?? const []).whereType<Map>()) ...[
          if (p['name'] is String) p['name'] as String,
          if (p['dialer-proxy'] is String) p['dialer-proxy'] as String,
        ],
    ];
  }
  for (final proxy in proxies.whereType<Map>()) {
    if (proxy case {
      'name': final String name,
      'dialer-proxy': final String dialer,
    }) {
      dependencies[name] = [dialer];
    }
  }
  final visited = <Object>{};
  final pending = <Object>[...roots];
  while (pending.isNotEmpty) {
    final name = pending.removeLast();
    if (visited.add(name)) pending.addAll(dependencies[name] ?? const []);
  }
  return visited.whereType<String>().toSet();
}

// Mark only the in-memory source snapshots. A provider cloned for a different
// dialer is a distinct route, even when it carries the same payload.
final _staticSnapshots = Expando<bool>();

bool isStaticSnapshot(Object? provider) =>
    provider is Map && _staticSnapshots[provider] == true;

/// Freeze include-all before injecting exits, so an entry group cannot include
/// its own new exit. An inline provider preserves filters on the original names.
void freezeProxyGroupIncludes(
  Map<String, dynamic> config,
  Iterable<String> roots, {
  bool rejectEmpty = false,
}) {
  // Go orders names by UTF-8, including full-width text and supplementary emoji.
  int compareNames(String a, String b) {
    final left = a.runes.iterator;
    final right = b.runes.iterator;
    while (left.moveNext()) {
      if (!right.moveNext()) return 1;
      final order = left.current.compareTo(right.current);
      if (order != 0) return order;
    }
    return right.moveNext() ? -1 : 0;
  }

  final groups = (config['proxy-groups'] as List?) ?? const [];
  final proxies = (config['proxies'] as List?) ?? const [];
  final providers = Map<String, dynamic>.from(
    (config['proxy-providers'] as Map?) ?? const {},
  );
  final originalProviderNames = providers.keys.toList()..sort(compareNames);
  final reachable = proxyDependencyClosure(roots, groups, proxies, providers);
  String? snapshot;
  for (final group in groups.whereType<Map>().where(
    (g) => reachable.contains(g['name']),
  )) {
    final allProxies =
        group['include-all'] == true || group['include-all-proxies'] == true;
    final allProviders =
        group['include-all'] == true || group['include-all-providers'] == true;
    if (!allProxies && !allProviders) continue;
    var use =
        (allProviders
                ? originalProviderNames
                : (group['use'] as List?) ?? const [])
            .toSet();
    if (allProxies && proxies.isNotEmpty) {
      if (snapshot == null) {
        final base = '🔗快照·${roots.join(' · ')}';
        snapshot = base;
        for (var i = 1; providers.containsKey(snapshot); i++) {
          snapshot = '$base $i';
        }
        final provider = {
          'type': 'inline',
          'payload':
              ([
                for (final p in proxies.whereType<Map>())
                  Map<String, dynamic>.from(p),
              ]..sort(
                (a, b) =>
                    compareNames(a['name'].toString(), b['name'].toString()),
              )),
        };
        _staticSnapshots[provider] = true;
        providers[snapshot!] = provider;
      }
      // Mihomo sorts include-all nodes and places them before subscriptions.
      use = {snapshot, ...use};
      if (group['type'] != 'select' &&
          (group['interval'] == null || group['interval'] == 0)) {
        group['interval'] = 300;
      }
    }
    group
      ..remove('include-all')
      ..remove('include-all-proxies')
      ..remove('include-all-providers')
      ..['use'] = use.toList();
    // A restricted exit must not silently turn an empty wildcard into DIRECT.
    if (rejectEmpty) group['empty-fallback'] ??= 'REJECT';
    if (use.isEmpty && ((group['proxies'] as List?) ?? const []).isEmpty) {
      group['proxies'] = [group['empty-fallback'] ?? 'COMPATIBLE'];
    }
  }
  if (snapshot != null) config['proxy-providers'] = providers;
}

/// Makes an isolated outbound (or policy subtree) dial through an earlier hop.
/// A group itself cannot have `dialer-proxy` in Mihomo.
String chainProxyWithDialer(
  Map<String, dynamic> config, {
  required String name,
  required String dialer,
  required String outputName,
  Map<String, Map<String, dynamic>> extraProxies = const {},
  Map<String, String> selectedMap = const {},
  ChainPolicyAliases? policyAliases,
}) {
  final proxies = List<dynamic>.from((config['proxies'] as List?) ?? const []);
  final groups = List<dynamic>.from(
    (config['proxy-groups'] as List?) ?? const [],
  );
  final providers = (config['proxy-providers'] as Map?) ?? const {};
  final proxyByName = <String, Map>{
    ...extraProxies,
    for (final p in proxies.whereType<Map>()) p['name'].toString(): p,
  };
  final groupByName = {
    for (final g in groups.whereType<Map>()) g['name'].toString(): g,
  };
  final addedProxies = <Map<String, dynamic>>[];
  final addedGroups = <Map<String, dynamic>>[];
  final addedProviders = <String, dynamic>{};
  final visiting = <String>{};
  final aliases = <String, String>{};
  final addedPolicies =
      <String, ({String source, Map<String, String> members})>{};
  String copy(String source) {
    if (source == 'DIRECT' || source == 'COMPATIBLE') return dialer;
    if (source == 'REJECT' || source == 'REJECT-DROP' || source == 'PASS') {
      return source;
    }
    if (source == 'GLOBAL' || !visiting.add(source)) {
      throw FormatException(appLocalizations.domainProxyCycle(source));
    }
    try {
      if (aliases[source] case final existing?) return existing;
      final alias = source == name ? outputName : '$outputName › $source';
      if (proxyByName.containsKey(alias) || groupByName.containsKey(alias)) {
        throw FormatException(appLocalizations.domainNameCollision(alias));
      }
      final group = groupByName[source];
      if (group != null) {
        final clone = Map<String, dynamic>.from(group);
        final members =
            (group['proxies'] as List?)?.whereType<String>().toList() ??
            <String>[];
        if (members.isNotEmpty &&
            (group['exclude-filter']?.toString().isNotEmpty ?? false)) {
          // Renaming explicit members would change anchored exclusion rules.
          throw FormatException(
            appLocalizations.domainGroupStaticFilter(source),
          );
        }
        final mapped = {for (final member in members) member: copy(member)};
        final use =
            (group['use'] as List?)?.whereType<String>().toList() ?? <String>[];
        if (group['include-all'] == true ||
            group['include-all-providers'] == true) {
          use.addAll(
            providers.keys.whereType<String>().where(
              (key) => !use.contains(key),
            ),
          );
        }
        final clonedUse = <String>[];
        if (group['include-all'] == true ||
            group['include-all-proxies'] == true) {
          final payload = proxies
              .whereType<Map>()
              .where(
                (p) => !ChainProxyConfig.isShadowNodeName(
                  p['name']?.toString() ?? '',
                ),
              )
              .toList();
          if (payload.isNotEmpty) {
            final providerAlias = '$outputName › 全部节点';
            addedProviders[providerAlias] = {
              'type': 'inline',
              'payload': payload,
              'override': {'dialer-proxy': dialer},
            };
            clonedUse.add(providerAlias);
          }
        }
        for (final providerName in use) {
          final provider = providers[providerName];
          if (provider is! Map) {
            throw FormatException(
              appLocalizations.domainProviderMissing(providerName),
            );
          }
          final providerAlias = '$outputName › $providerName';
          final clonedProvider = Map<String, dynamic>.from(provider);
          // Provider nodes keep their names: anchored filters and saved
          // selections must still match after applying this override.
          clonedProvider['override'] = {
            ...?provider['override'] as Map?,
            'dialer-proxy': dialer,
            if ((provider['override'] as Map?)?['override-expr']
                case final List expressions when expressions.isNotEmpty)
              'override-expr': [
                ...expressions,
                '.["dialer-proxy"] = ${jsonEncode(dialer)}',
              ],
          };
          addedProviders[providerAlias] = clonedProvider;
          clonedUse.add(providerAlias);
        }
        clone
          ..remove('include-all')
          ..remove('include-all-proxies')
          ..remove('include-all-providers')
          ..['name'] = alias
          ..['proxies'] = mapped.values.toList()
          ..['use'] = clonedUse;
        if (clone[fixedProviderNodeKey] == true) {
          clone[providerNodeDialerKey] = dialer;
        }
        final selected = selectedMap[source] ?? group['default-selected'];
        if (selected is String) {
          clone['default-selected'] = mapped[selected] ?? selected;
        }
        addedGroups.add(clone);
        addedPolicies[alias] = (source: source, members: mapped);
      } else {
        final original = proxyByName[source];
        if (original == null) {
          throw FormatException(appLocalizations.domainNodeMissing(source));
        }
        final clone = Map<String, dynamic>.from(original)..['name'] = alias;
        if (dialer == 'DIRECT') {
          clone.remove('dialer-proxy');
        } else {
          clone['dialer-proxy'] = dialer;
        }
        addedProxies.add(clone);
      }
      aliases[source] = alias;
      return alias;
    } finally {
      visiting.remove(source);
    }
  }

  final result = copy(name);
  policyAliases?.addAll(addedPolicies);
  config['proxies'] = proxies..addAll(addedProxies);
  config['proxy-groups'] = groups..addAll(addedGroups);
  if (addedProviders.isNotEmpty) {
    config['proxy-providers'] = {...providers, ...addedProviders};
  }
  return result;
}

String _generateUuidV4() {
  final Random random = Random();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0F) | 0x40;
  bytes[8] = (bytes[8] & 0x3F) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
}

enum ChainProxyProtocol {
  socks5('SOCKS5', 1080),
  http('HTTP', 8080),
  ss('Shadowsocks', 8388),
  trojan('Trojan', 443),
  vless('VLESS', 443),
  vmess('VMess', 443);

  final String displayName;
  final int defaultPort;

  const ChainProxyProtocol(this.displayName, this.defaultPort);

  static ChainProxyProtocol fromString(String? val) {
    if (val == null) return ChainProxyProtocol.socks5;
    final lower = val.toLowerCase().trim();
    return switch (lower) {
      'socks5' || 'socks' || 'socks5h' => ChainProxyProtocol.socks5,
      'http' || 'https' => ChainProxyProtocol.http,
      'ss' || 'shadowsocks' => ChainProxyProtocol.ss,
      'trojan' => ChainProxyProtocol.trojan,
      'vless' => ChainProxyProtocol.vless,
      'vmess' => ChainProxyProtocol.vmess,
      _ => ChainProxyProtocol.socks5,
    };
  }
}

class LandingProxy {
  final String id;
  final String name;
  final ChainProxyProtocol protocol;
  final String server;
  final int port;
  final String username;
  final String password;
  final String? cipher;
  final bool tls;
  final String? sni;
  final bool udp;
  final String? dialerProxy;
  final bool enable;

  const LandingProxy({
    required this.id,
    required this.name,
    this.protocol = ChainProxyProtocol.socks5,
    required this.server,
    required this.port,
    this.username = '',
    this.password = '',
    this.cipher,
    this.tls = false,
    this.sni,
    this.udp = true,
    this.dialerProxy,
    this.enable = true,
  });

  factory LandingProxy.create({
    String? name,
    ChainProxyProtocol protocol = ChainProxyProtocol.socks5,
    required String server,
    required int port,
    String username = '',
    String password = '',
    String? cipher,
    bool tls = false,
    String? sni,
    bool udp = true,
    String? dialerProxy,
    bool enable = true,
  }) {
    final cleanServer = server.trim();
    final defaultName = name?.trim().isNotEmpty == true
        ? name!.trim()
        : '住宅IP-$cleanServer:$port';
    return LandingProxy(
      id: _generateUuidV4(),
      name: defaultName,
      protocol: protocol,
      server: cleanServer,
      port: port,
      username: username.trim(),
      password: password.trim(),
      cipher: cipher?.trim(),
      tls: tls,
      sni: sni?.trim(),
      udp: udp,
      dialerProxy: dialerProxy?.trim(),
      enable: enable,
    );
  }

  LandingProxy copyWith({
    String? id,
    String? name,
    ChainProxyProtocol? protocol,
    String? server,
    int? port,
    String? username,
    String? password,
    String? cipher,
    bool? tls,
    String? sni,
    bool? udp,
    String? dialerProxy,
    bool? enable,
  }) {
    return LandingProxy(
      id: id ?? this.id,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      server: server ?? this.server,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      cipher: cipher ?? this.cipher,
      tls: tls ?? this.tls,
      sni: sni ?? this.sni,
      udp: udp ?? this.udp,
      dialerProxy: dialerProxy ?? this.dialerProxy,
      enable: enable ?? this.enable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'protocol': protocol.name,
      'server': server,
      'port': port,
      'username': username,
      'password': password,
      if (cipher != null && cipher!.isNotEmpty) 'cipher': cipher,
      'tls': tls,
      if (sni != null && sni!.isNotEmpty) 'sni': sni,
      'udp': udp,
      if (dialerProxy != null && dialerProxy!.isNotEmpty)
        'dialerProxy': dialerProxy,
      'enable': enable,
    };
  }

  factory LandingProxy.fromJson(Map<String, dynamic> json) {
    return LandingProxy(
      id: json['id']?.toString() ?? _generateUuidV4(),
      name: json['name']?.toString() ?? '住宅IP',
      protocol: ChainProxyProtocol.fromString(json['protocol']?.toString()),
      server: json['server']?.toString() ?? '',
      port: (json['port'] is int)
          ? json['port'] as int
          : int.tryParse(json['port']?.toString() ?? '') ?? 1080,
      username: json['username']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      cipher: json['cipher']?.toString(),
      tls: json['tls'] == true,
      sni: json['sni']?.toString(),
      udp: json['udp'] != false,
      dialerProxy: json['dialerProxy']?.toString(),
      enable: json['enable'] != false,
    );
  }

  Map<String, dynamic> toMihomoProxyMap(String effectiveDialer) {
    final map = <String, dynamic>{
      'name': name,
      'server': server,
      'port': port,
      'udp': udp,
    };

    switch (protocol) {
      case ChainProxyProtocol.socks5:
        map['type'] = 'socks5';
        if (username.isNotEmpty) map['username'] = username;
        if (password.isNotEmpty) map['password'] = password;
        break;
      case ChainProxyProtocol.http:
        map['type'] = 'http';
        if (username.isNotEmpty) map['username'] = username;
        if (password.isNotEmpty) map['password'] = password;
        if (tls) {
          map['tls'] = true;
          map['skip-cert-verify'] = true;
          if (sni != null && sni!.isNotEmpty) map['sni'] = sni;
          map['alpn'] = ['h2', 'http/1.1'];
        }
        break;
      case ChainProxyProtocol.ss:
        map['type'] = 'ss';
        map['cipher'] = (cipher != null && cipher!.isNotEmpty)
            ? cipher
            : 'aes-256-gcm';
        map['password'] = password;
        break;
      case ChainProxyProtocol.trojan:
        map['type'] = 'trojan';
        map['password'] = password;
        map['skip-cert-verify'] = true;
        if (sni != null && sni!.isNotEmpty) map['sni'] = sni;
        break;
      case ChainProxyProtocol.vless:
        map['type'] = 'vless';
        map['uuid'] = password;
        if (tls) {
          map['tls'] = true;
          map['skip-cert-verify'] = true;
          if (sni != null && sni!.isNotEmpty) map['servername'] = sni;
        }
        break;
      case ChainProxyProtocol.vmess:
        map['type'] = 'vmess';
        map['uuid'] = password;
        map['alterId'] = 0;
        map['cipher'] = 'auto';
        if (tls) {
          map['tls'] = true;
          map['skip-cert-verify'] = true;
          if (sni != null && sni!.isNotEmpty) map['servername'] = sni;
        }
        break;
    }

    final hop = (dialerProxy != null && dialerProxy!.trim().isNotEmpty)
        ? dialerProxy!.trim()
        : effectiveDialer.trim();

    if (hop.isNotEmpty && hop.toUpperCase() != 'DIRECT') {
      map['dialer-proxy'] = hop;
    }

    return map;
  }
}

enum ChainHopMode {
  twoHop(2),
  threeHop(3);

  String get label => switch (this) {
    twoHop => appLocalizations.domainTwoHop,
    threeHop => appLocalizations.domainThreeHop,
  };
  final int hopCount;

  const ChainHopMode(this.hopCount);

  static ChainHopMode fromString(String? val) {
    if (val == null) return ChainHopMode.twoHop;
    final lower = val.toLowerCase().trim();
    return switch (lower) {
      'threehop' || '3hop' || 'three_hop' || 'three' => ChainHopMode.threeHop,
      _ => ChainHopMode.twoHop,
    };
  }
}

class ValidationResult {
  final bool isValid;
  final String errorCode;
  final String _message;
  final String Function()? messageBuilder;
  String get message => messageBuilder?.call() ?? _message;
  final int? affectedHop;

  const ValidationResult._({
    required this.isValid,
    required this.errorCode,
    String message = '',
    this.messageBuilder,
    this.affectedHop,
  }) : _message = message;

  factory ValidationResult.valid() => ValidationResult._(
    isValid: true,
    errorCode: 'NONE',
    messageBuilder: () => appLocalizations.domainTopologyValid,
  );

  factory ValidationResult.error({
    required String errorCode,
    String message = '',
    String Function()? messageBuilder,
    int? affectedHop,
  }) => ValidationResult._(
    isValid: false,
    errorCode: errorCode,
    message: message,
    messageBuilder: messageBuilder,
    affectedHop: affectedHop,
  );

  @override
  String toString() => isValid
      ? 'ValidationResult(valid)'
      : 'ValidationResult(error: $errorCode, hop: $affectedHop, message: $message)';
}

class ChainTopologyValidator {
  static const Set<String> _reservedSystemNames = {
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'PASS',
    'GLOBAL',
    '🔗 链式代理',
    '✈️ 链式跳板',
  };

  /// Validates a chain proxy configuration topology.
  static ValidationResult validate({
    required ChainHopMode mode,
    required String hop1,
    required String hop2,
    String? hop3,
    List<String>? availableProxyNames,
    Map<String, String>? dialerProxyMap,
    String? dedicatedGroupName,
    bool generatedEntryGroup = false,
  }) {
    final h1 = hop1.trim();
    final h2 = hop2.trim();
    final h3 = hop3?.trim() ?? '';

    // 1. Empty checks
    if (h1.isEmpty) {
      return ValidationResult.error(
        errorCode: 'EMPTY_HOP',
        messageBuilder: () => appLocalizations.domainHopRequired(
          appLocalizations.domainHop1Entry,
        ),
        affectedHop: 1,
      );
    }

    if (h2.isEmpty) {
      return ValidationResult.error(
        errorCode: 'EMPTY_HOP',
        messageBuilder: () => mode == ChainHopMode.threeHop
            ? appLocalizations.domainHopRequired(
                appLocalizations.domainHop2Relay,
              )
            : appLocalizations.domainHopRequired(
                appLocalizations.domainHop2Exit,
              ),
        affectedHop: 2,
      );
    }

    if (mode == ChainHopMode.threeHop && h3.isEmpty) {
      return ValidationResult.error(
        errorCode: 'EMPTY_HOP',
        messageBuilder: () =>
            appLocalizations.domainHopRequired(appLocalizations.domainHop3Exit),
        affectedHop: 3,
      );
    }

    // 2. Reserved system names & self-reference checks
    final reserved = {..._reservedSystemNames};
    if (dedicatedGroupName != null && dedicatedGroupName.trim().isNotEmpty) {
      reserved.add(dedicatedGroupName.trim());
    }

    // Note: DIRECT is allowed as a dialer if user intentionally wants direct connection for hop1
    if (reserved.contains(h1) &&
        h1 != 'DIRECT' &&
        !(generatedEntryGroup && h1 == '✈️ 链式跳板')) {
      return ValidationResult.error(
        errorCode: 'SELF_REFERENCE',
        messageBuilder: () => appLocalizations.domainHopReserved(1, h1),
        affectedHop: 1,
      );
    }
    if (reserved.contains(h2)) {
      return ValidationResult.error(
        errorCode: 'SELF_REFERENCE',
        messageBuilder: () => appLocalizations.domainHopReserved(2, h2),
        affectedHop: 2,
      );
    }
    if (mode == ChainHopMode.threeHop && reserved.contains(h3)) {
      return ValidationResult.error(
        errorCode: 'SELF_REFERENCE',
        messageBuilder: () => appLocalizations.domainHopReserved(3, h3),
        affectedHop: 3,
      );
    }

    // 3. Duplicate hops checks
    if (h1 == h2) {
      return ValidationResult.error(
        errorCode: 'DUPLICATE_HOP',
        messageBuilder: () => appLocalizations.domainHopsDuplicate(1, h1, 2),
        affectedHop: 2,
      );
    }

    if (mode == ChainHopMode.threeHop) {
      if (h1 == h3) {
        return ValidationResult.error(
          errorCode: 'DUPLICATE_HOP',
          messageBuilder: () => appLocalizations.domainHopsDuplicate(1, h1, 3),
          affectedHop: 3,
        );
      }
      if (h2 == h3) {
        return ValidationResult.error(
          errorCode: 'DUPLICATE_HOP',
          messageBuilder: () => appLocalizations.domainHopsDuplicate(2, h2, 3),
          affectedHop: 3,
        );
      }
    }

    // 4. Availability checks (if available list provided)
    if (availableProxyNames != null && availableProxyNames.isNotEmpty) {
      final availableSet = availableProxyNames.toSet();
      if (h1 != 'DIRECT' && !availableSet.contains(h1)) {
        return ValidationResult.error(
          errorCode: 'NODE_NOT_FOUND',
          messageBuilder: () => appLocalizations.domainHopUnavailable(1, h1),
          affectedHop: 1,
        );
      }
      if (!availableSet.contains(h2)) {
        return ValidationResult.error(
          errorCode: 'NODE_NOT_FOUND',
          messageBuilder: () => appLocalizations.domainHopUnavailable(2, h2),
          affectedHop: 2,
        );
      }
      if (mode == ChainHopMode.threeHop && !availableSet.contains(h3)) {
        return ValidationResult.error(
          errorCode: 'NODE_NOT_FOUND',
          messageBuilder: () => appLocalizations.domainHopUnavailable(3, h3),
          affectedHop: 3,
        );
      }
    }

    // 5. Explicit DAG Cycle Detection (DFS)
    final edges = <String, Set<String>>{};
    void addEdge(String from, String to) {
      if (to.isEmpty || to == 'DIRECT') return;
      edges.putIfAbsent(from, () => <String>{}).add(to);
    }

    // In chain proxy:
    // Hop 2 dials Hop 1: Hop 2 -> Hop 1
    addEdge(h2, h1);
    if (mode == ChainHopMode.threeHop) {
      // Hop 3 dials Hop 2: Hop 3 -> Hop 2
      addEdge(h3, h2);
    }

    // Add any external dialer proxy edges if provided
    if (dialerProxyMap != null) {
      for (final entry in dialerProxyMap.entries) {
        addEdge(entry.key, entry.value);
      }
    }

    // DFS with 3-color cycle detection
    // 0: unvisited, 1: visiting (in current path), 2: visited
    final state = <String, int>{};
    final path = <String>[];
    String? cycleReport;

    bool dfs(String node) {
      state[node] = 1;
      path.add(node);

      final neighbors = edges[node] ?? const <String>{};
      for (final next in neighbors) {
        final nextState = state[next] ?? 0;
        if (nextState == 1) {
          final cycleStart = path.indexOf(next);
          final cycleNodes = path.sublist(cycleStart)..add(next);
          cycleReport = cycleNodes.join(' ➜ ');
          return true;
        } else if (nextState == 0) {
          if (dfs(next)) return true;
        }
      }

      path.removeLast();
      state[node] = 2;
      return false;
    }

    for (final node in edges.keys) {
      if ((state[node] ?? 0) == 0) {
        if (dfs(node)) {
          return ValidationResult.error(
            errorCode: 'CIRCULAR_DEPENDENCY',
            messageBuilder: () =>
                appLocalizations.domainProxyCycle(cycleReport!),
            affectedHop: mode == ChainHopMode.threeHop ? 3 : 2,
          );
        }
      }
    }

    return ValidationResult.valid();
  }
}

class ChainProxyConfig {
  final bool enable;
  final String defaultDialerProxy;
  final bool autoInjectGroups;
  final Map<String, List<String>> injectionGroupsByProfile;
  final bool createDedicatedGroup;
  final String dedicatedGroupName;
  final bool preventWebRtcLeak;
  final bool preventDnsLeak;
  final List<LandingProxy> landingProxies;
  final ChainHopMode hopMode;
  final String hop1Node;

  /// 前置跳板链，第一项即入口。默认空 = 只用 [hop1Node] 一跳，
  /// 与旧配置完全等价；出口始终由落地节点决定，不受跳数影响。
  final List<String> frontHops;
  final String hop2Node;
  final String hop3Node;

  const ChainProxyConfig({
    this.enable = false,
    this.defaultDialerProxy = '',
    this.autoInjectGroups = true,
    this.injectionGroupsByProfile = const {},
    this.createDedicatedGroup = true,
    this.dedicatedGroupName = '🔗 链式代理',
    this.preventWebRtcLeak = true,
    this.preventDnsLeak = true,
    this.landingProxies = const [],
    this.hopMode = ChainHopMode.twoHop,
    this.hop1Node = '',
    this.frontHops = const [],
    this.hop2Node = '',
    this.hop3Node = '',
  });

  /// The front-hop chain, first entry = entry node.
  ///
  /// Falls back to the legacy single hop so an existing config keeps
  /// behaving exactly as before.
  List<String> get effectiveFrontHops {
    final explicit = frontHops
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (explicit.isNotEmpty) return explicit;
    final single = effectiveHop1;
    return single.isEmpty ? const [] : [single];
  }

  /// Effective entry proxy name (Hop 1)
  String get effectiveHop1 =>
      hop1Node.isNotEmpty ? hop1Node : defaultDialerProxy;

  /// Effective exit proxy name depending on mode
  String get effectiveExitNode {
    if (hopMode == ChainHopMode.threeHop) {
      return hop3Node;
    }
    // RC.10-A.4.5 — in two-hop mode `hop2Node` is the exit, but it is only
    // usable when it is actually one of the configured landing proxies: that
    // list is what the chain injects into the core, so a name outside it can
    // never resolve and every probe would keep failing against a proxy that
    // does not exist (a legacy `hop3Node` leaves exactly such a name behind
    // after the three-hop → two-hop migration).
    //
    // RC.10-B.1 — the entry must also be *enabled*: only enabled landings are
    // injected (`activeLandings` below), so a disabled name would fail the very
    // same way. A disabled explicit exit therefore falls back to the first
    // enabled landing proxy instead of being used as-is.
    //
    // The reference is only treated as stale when the config actually declares
    // landing proxies — with an empty landing list there is nothing to validate
    // against, so the configured exit is kept exactly as before.
    //
    // An unresolvable reference falls back to the active landing proxy. When
    // there is none, the result is the same empty string this getter already
    // returned — "no usable exit" stays honest, nothing is fabricated, and a
    // node's own delay is never treated as proof the whole chain works. The
    // stored `hop2Node` value itself is never rewritten.
    final String explicit = hop2Node.trim();
    if (explicit.isNotEmpty &&
        (landingProxies.isEmpty ||
            landingProxies.any((p) => p.name == explicit && p.enable))) {
      return explicit;
    }
    return landingProxies.where((p) => p.enable).firstOrNull?.name ?? '';
  }

  ChainProxyConfig copyWith({
    bool? enable,
    String? defaultDialerProxy,
    bool? autoInjectGroups,
    Map<String, List<String>>? injectionGroupsByProfile,
    bool? createDedicatedGroup,
    String? dedicatedGroupName,
    bool? preventWebRtcLeak,
    bool? preventDnsLeak,
    List<LandingProxy>? landingProxies,
    ChainHopMode? hopMode,
    String? hop1Node,
    List<String>? frontHops,
    String? hop2Node,
    String? hop3Node,
  }) {
    return ChainProxyConfig(
      enable: enable ?? this.enable,
      defaultDialerProxy: defaultDialerProxy ?? this.defaultDialerProxy,
      autoInjectGroups: autoInjectGroups ?? this.autoInjectGroups,
      injectionGroupsByProfile:
          injectionGroupsByProfile ?? this.injectionGroupsByProfile,
      createDedicatedGroup: createDedicatedGroup ?? this.createDedicatedGroup,
      dedicatedGroupName: dedicatedGroupName ?? this.dedicatedGroupName,
      preventWebRtcLeak: preventWebRtcLeak ?? this.preventWebRtcLeak,
      preventDnsLeak: preventDnsLeak ?? this.preventDnsLeak,
      landingProxies: landingProxies ?? this.landingProxies,
      hopMode: hopMode ?? this.hopMode,
      hop1Node: hop1Node ?? this.hop1Node,
      frontHops: frontHops ?? this.frontHops,
      hop2Node: hop2Node ?? this.hop2Node,
      hop3Node: hop3Node ?? this.hop3Node,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enable': enable,
      'defaultDialerProxy': defaultDialerProxy,
      'autoInjectGroups': autoInjectGroups,
      if (injectionGroupsByProfile.isNotEmpty)
        'injectionGroupsByProfile': injectionGroupsByProfile,
      'createDedicatedGroup': createDedicatedGroup,
      'dedicatedGroupName': dedicatedGroupName,
      'preventWebRtcLeak': preventWebRtcLeak,
      'preventDnsLeak': preventDnsLeak,
      'landingProxies': landingProxies.map((e) => e.toJson()).toList(),
      'hopMode': hopMode.name,
      'hop1Node': hop1Node,
      'frontHops': frontHops,
      'hop2Node': hop2Node,
      'hop3Node': hop3Node,
    };
  }

  factory ChainProxyConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ChainProxyConfig();
    final list = json['landingProxies'];
    final legacyDialer = json['defaultDialerProxy']?.toString() ?? '';
    final h1 = json['hop1Node']?.toString() ?? legacyDialer;
    return ChainProxyConfig(
      enable: json['enable'] == true,
      defaultDialerProxy: legacyDialer,
      autoInjectGroups: json['autoInjectGroups'] != false,
      injectionGroupsByProfile: parseInjectionGroups(
        json['injectionGroupsByProfile'],
      ),
      createDedicatedGroup: json['createDedicatedGroup'] != false,
      dedicatedGroupName:
          json['dedicatedGroupName']?.toString().isNotEmpty == true
          ? json['dedicatedGroupName'].toString()
          : '🔗 链式代理',
      preventWebRtcLeak: json['preventWebRtcLeak'] != false,
      preventDnsLeak: json['preventDnsLeak'] != false,
      landingProxies: list is List
          ? list
                .whereType<Map>()
                .map((e) => LandingProxy.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      hopMode: ChainHopMode.fromString(json['hopMode']?.toString()),
      hop1Node: h1,
      frontHops: (json['frontHops'] is List)
          ? (json['frontHops'] as List)
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
      hop2Node: json['hop2Node']?.toString() ?? '',
      hop3Node: json['hop3Node']?.toString() ?? '',
    );
  }

  static String transitShadowName(String nodeName) => '🔗中转·$nodeName';

  /// Shadow name for an added front hop. Numbered so the same node can
  /// appear twice in one chain without the two copies colliding.
  static String frontHopShadowName(int index, String nodeName) =>
      '🔗第${index + 1}跳·$nodeName';
  static String exitShadowName(String nodeName) => '🔗出口·$nodeName';

  static String exitProbeName(String nodeName) =>
      exitShadowName(_chainExitLabel(nodeName));

  /// 出口变体用的短标签。
  ///
  /// 订阅节点名常带 `|` 和空格（如 `🇺🇸美国05 |公益|1倍`）。出口变体沿用完整
  /// 名字时，测延迟拿不到结果；去掉竖线、压掉多余空格后就能正常测。
  static String _chainExitLabel(String nodeName) {
    final cleaned = nodeName
        .replaceAll('|', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? nodeName : cleaned;
  }

  static bool isShadowNodeName(String name) =>
      name.startsWith('🔗中转·') || name.startsWith('🔗出口·');

  /// B4 — the **single** shared rule for "may this object be treated as an
  /// ordinary proxy node (selectable in the picker, testable by the delay
  /// test)?".
  ///
  /// Every node list / delay-test entry point MUST use this predicate instead
  /// of maintaining its own condition list (see
  /// `B4_SUBSCRIPTION_PSEUDO_NODE_AUDIT.md` §7 — four duplicated rule-sets).
  ///
  /// Returns `false` for:
  ///   · built-in policies — `DIRECT`, `REJECT`, `REJECT-DROP`, `PASS`,
  ///     `COMPATIBLE` (matched case-insensitively, on **name** and on **type**);
  ///   · proxy groups and their nested members — `Selector`, `URLTest`,
  ///     `Fallback`, `LoadBalance`;
  ///   · the rule-provider pseudo type `REMATCH`;
  ///   · chain shadow nodes ([isShadowNodeName]).
  ///
  /// Returns `true` for every ordinary proxy — **including** subscription
  /// "information" nodes (剩余流量 / 套餐到期 / 节点超时请手动更新订阅 …).
  /// Those MUST stay selectable and testable: P1.1-D2 classifies them from
  /// *real behavioural samples*, so a name blacklist here would both contradict
  /// the P1.1-C proof and starve the classifier.
  ///
  /// Unknown / unrecognised types are **kept** (conservative): this predicate
  /// only ever removes objects the project has explicitly identified as
  /// non-proxy, never objects it merely does not understand.
  static bool isSelectableProxy({required String name, required String type}) {
    final normalizedName = name.trim().toUpperCase();
    final normalizedType = type.trim().toUpperCase();
    if (_nonSelectableNamesAndTypes.contains(normalizedName)) return false;
    if (_nonSelectableNamesAndTypes.contains(normalizedType)) return false;
    return !isShadowNodeName(name);
  }

  /// Names **and** types that are never an ordinary proxy. Group types come
  /// from `GroupTypeExtension.valueList`; the policy names are the same set the
  /// config generator already protects (`lib/state.dart` `protectedNames`).
  static const Set<String> _nonSelectableNamesAndTypes = {
    // built-in policies
    'DIRECT',
    'REJECT',
    'REJECT-DROP',
    'PASS',
    'COMPATIBLE',
    // proxy-group types (a member with one of these is itself a group)
    'SELECTOR',
    'URLTEST',
    'FALLBACK',
    'LOADBALANCE',
    // rule-provider pseudo type
    'REMATCH',
  };

  static const Set<String> _webRtcRules = {
    'DOMAIN-KEYWORD,stun,REJECT',
    'DOMAIN-KEYWORD,turn,REJECT',
    'DOMAIN-SUFFIX,stun.cloudflare.com,REJECT',
    'DOMAIN-SUFFIX,stun.l.google.com,REJECT',
    'DOMAIN-SUFFIX,stun1.l.google.com,REJECT',
    'DOMAIN-SUFFIX,stun2.l.google.com,REJECT',
    'DOMAIN-SUFFIX,stun3.l.google.com,REJECT',
    'DOMAIN-SUFFIX,stun4.l.google.com,REJECT',
    'DOMAIN-SUFFIX,stun.services.mozilla.com,REJECT',
    'DOMAIN-SUFFIX,stun.qq.com,REJECT',
    'DOMAIN-SUFFIX,stun.miwifi.com,REJECT',
    'DOMAIN-SUFFIX,stun.chat.bilibili.com,REJECT',
    'DOMAIN-SUFFIX,stun.hitv.com,REJECT',
    'DST-PORT,3478,REJECT',
    'DST-PORT,3479,REJECT',
    'DST-PORT,5349,REJECT',
    'DST-PORT,5350,REJECT',
    'DST-PORT,19302,REJECT',
    'DST-PORT,19303,REJECT',
    'DST-PORT,19304,REJECT',
    'DST-PORT,19305,REJECT',
    'DST-PORT,19306,REJECT',
    'DST-PORT,19307,REJECT',
    'DST-PORT,19308,REJECT',
    'DST-PORT,19309,REJECT',
  };

  /// Length of the WebRTC protection prefix written by [applyToClashConfig].
  int get webRtcProtectionRuleCount =>
      enable && preventWebRtcLeak ? _webRtcRules.length : 0;

  /// [extraProxyConfigs] 是**只用于查找**的节点配置，来自聚合 provider。
  ///
  /// provider 的节点不在 `rawConfig['proxies']` 里，但用户能在代理页看到它们，
  /// 自然也想拿它们当跳板。把这些配置合并进查找表就能选中；它们不会被写回
  /// `proxies`，否则同一个节点会同时以静态和 provider 两种身份出现。
  void applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    String? profileId,
    Map<String, String> injectionLabels = const {},
    Map<String, Map<String, dynamic>> extraProxyConfigs = const {},
    Map<String, String> selectedMap = const {},
    ChainPolicyAliases? policyAliases,
  }) => runtimeConfigPatch.apply(
    rawConfig,
    owner: 'chain',
    inject: enable
        ? (config) => _applyToClashConfig(
            config,
            injectionGroups: resolveInjectionGroups(
              injectionGroupsByProfile[profileId],
              injectionLabels,
            ),
            extraProxyConfigs: extraProxyConfigs,
            selectedMap: selectedMap,
            policyAliases: policyAliases,
          )
        : null,
  );

  void _applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    required Set<String>? injectionGroups,
    Map<String, Map<String, dynamic>> extraProxyConfigs = const {},
    Map<String, String> selectedMap = const {},
    ChainPolicyAliases? policyAliases,
  }) {
    final rawProxies = rawConfig['proxies'];

    // 2. WebRTC Leak Prevention: high-priority STUN/TURN blocking rules.
    //    Gated by `enable` above — before that fix these rules were injected
    //    unconditionally and silently blocked video calls for users who had
    //    never turned the chain proxy on.
    if (preventWebRtcLeak) {
      final rawRules = rawConfig['rules'];
      final List<dynamic> rulesList = (rawRules is List)
          ? List<dynamic>.from(rawRules)
          : <dynamic>[];

      // Move existing copies ahead of rules that may allow the same traffic.
      rulesList.removeWhere(
        (rule) => rule is String && _webRtcRules.contains(rule.trim()),
      );
      rulesList.insertAll(0, _webRtcRules);
      rawConfig['rules'] = rulesList;
    }

    // 3. DNS Leak Prevention: keep resolution inside the tunnel.
    //
    // A leak here is silent - the page still loads, but the local network sees
    // every domain. Two things cause it: DNS switched off (the system resolver
    // is then used directly) and a nameserver pointing at the router or a
    // private address, which can only be answered outside the tunnel.
    if (preventDnsLeak) {
      final rawDns = rawConfig['dns'];
      final dns = (rawDns is Map)
          ? Map<String, dynamic>.from(rawDns)
          : <String, dynamic>{};

      dns['enable'] = dns['enable'] ?? true;
      dns['enhanced-mode'] = dns['enhanced-mode'] ?? 'fake-ip';
      dns['ipv6'] = dns['ipv6'] ?? false;

      const safeResolvers = <String>[
        'https://1.1.1.1/dns-query',
        'https://dns.google/dns-query',
      ];

      final nameservers = dns['nameserver'];
      if (nameservers is! List || nameservers.isEmpty) {
        dns['nameserver'] = List<String>.from(safeResolvers);
      }
      dns['fallback'] = dns['fallback'] ?? List<String>.from(safeResolvers);

      rawConfig['dns'] = dns;
    }

    final activeLandings = landingProxies.where((p) => p.enable).toList();

    final bool hasThreeHopNodes =
        hopMode == ChainHopMode.threeHop &&
        hop2Node.trim().isNotEmpty &&
        hop3Node.trim().isNotEmpty;
    final bool hasTwoHopNodes =
        hopMode == ChainHopMode.twoHop && hop2Node.trim().isNotEmpty;
    final bool hasLandingProxies = activeLandings.isNotEmpty;

    if (!hasThreeHopNodes && !hasTwoHopNodes && !hasLandingProxies) {
      return;
    }

    List<dynamic> proxiesList = (rawProxies is List)
        ? List<dynamic>.from(rawProxies)
        : <dynamic>[];
    rawConfig['proxies'] = proxiesList;

    final rawGroups = rawConfig['proxy-groups'];
    List<dynamic> groupList = (rawGroups is List)
        ? List<dynamic>.from(rawGroups)
        : <dynamic>[];
    rawConfig['proxy-groups'] = groupList;
    final originalProviderNames =
        ((rawConfig['proxy-providers'] as Map?) ?? const {}).keys.toList();
    final List<String> airportProxyNames = [];
    final Map<String, Map<String, dynamic>> proxyConfigMap = {};
    for (final item in proxiesList) {
      if (item is Map && item['name'] != null) {
        final name = item['name'].toString();
        airportProxyNames.add(name);
        proxyConfigMap[name] = Map<String, dynamic>.from(item);
      }
    }
    // 聚合 provider 的节点只进查找表，不进 proxiesList。
    for (final entry in extraProxyConfigs.entries) {
      if (proxyConfigMap.containsKey(entry.key)) continue;
      airportProxyNames.add(entry.key);
      proxyConfigMap[entry.key] = Map<String, dynamic>.from(entry.value);
    }
    for (final landing in activeLandings) {
      proxyConfigMap[landing.name] = landing.toMihomoProxyMap('DIRECT');
    }

    bool hasSource(String name) =>
        proxyConfigMap.containsKey(name) ||
        groupList.any((g) => g is Map && g['name'] == name);
    if (hasTwoHopNodes && !hasSource(hop2Node.trim())) {
      throw FormatException(
        appLocalizations.domainNodeMissing(hop2Node.trim()),
      );
    }
    if (hasThreeHopNodes &&
        (!hasSource(hop2Node.trim()) || !hasSource(hop3Node.trim()))) {
      throw FormatException(appLocalizations.domainChainNodeMissing);
    }

    const String dedicatedHopGroupName = '✈️ 链式跳板';
    final String hop1 = effectiveHop1.trim();
    // A wildcard on an unselected group would otherwise pick up new exits
    // inside Mihomo even when we did not add any explicit members to it.
    freezeProxyGroupIncludes(rawConfig, [
      ...effectiveFrontHops,
      if (injectionGroups != null)
        for (final group in groupList.whereType<Map>())
          if (group['name'] case final String name) name,
    ], rejectEmpty: injectionGroups != null);

    final bool isHopSpecificProxy =
        hop1.isNotEmpty &&
        hop1.toUpperCase() != 'DIRECT' &&
        airportProxyNames.contains(hop1);
    final bool isHopDirect = hop1.toUpperCase() == 'DIRECT';

    // item 2 — the entry hop may name a **policy group** (restored capability).
    // `airportProxyNames` only holds concrete proxies, so a group name used to
    // fall through to the dedicated hop group and be silently replaced. Accept
    // any name that resolves to a proxy group already present in this config.
    final bool isHopGroup =
        hop1.isNotEmpty &&
        hop1.toUpperCase() != 'DIRECT' &&
        hop1 != 'GLOBAL' &&
        hop1 != dedicatedGroupName &&
        groupList.any((g) => g is Map && g['name']?.toString() == hop1) &&
        !proxyDependencyClosure(
          [hop1],
          groupList,
          proxiesList,
          (rawConfig['proxy-providers'] as Map?) ?? const {},
        ).any(
          (name) =>
              name == 'GLOBAL' ||
              name == dedicatedGroupName ||
              activeLandings.any((landing) => landing.name == name) ||
              isShadowNodeName(name),
        );

    if (hop1.isNotEmpty && !(isHopSpecificProxy || isHopDirect || isHopGroup)) {
      throw FormatException(appLocalizations.domainNodeMissing(hop1));
    }

    final String fallbackHop = (isHopSpecificProxy || isHopDirect || isHopGroup)
        ? hop1
        : dedicatedHopGroupName;

    // 前置跳板链：第一项就是 fallbackHop（入口），后续每跳 clone 成 shadow
    // 并串到上一跳。出口节点始终连 `chainTerminal`，所以增加或删除中间跳
    // 不会改变最终出口 —— 落地住宅节点保持原样。
    var chainTerminal = fallbackHop;
    final frontChain = effectiveFrontHops;
    if (frontChain.toSet().length != frontChain.length) {
      throw FormatException(appLocalizations.domainDuplicateNode);
    }
    final generatedProxyNames = <String>{
      if (hasTwoHopNodes) exitShadowName(_chainExitLabel(hop2Node.trim())),
      if (hasThreeHopNodes) ...{
        transitShadowName(hop2Node.trim()),
        exitShadowName(_chainExitLabel(hop2Node.trim())),
        exitShadowName(_chainExitLabel(hop3Node.trim())),
      },
      for (var i = 1; i < frontChain.length; i++) ...{
        frontHopShadowName(i, frontChain[i]),
        exitShadowName(_chainExitLabel(frontChain[i])),
      },
    };
    generatedProxyNames.addAll(activeLandings.map((landing) => landing.name));
    final sourceProxyNames = proxiesList
        .whereType<Map>()
        .map((proxy) => proxy['name']?.toString())
        .whereType<String>()
        .toSet();
    final collision = generatedProxyNames.intersection(sourceProxyNames);
    if (collision.isNotEmpty) {
      throw FormatException(
        appLocalizations.domainNameCollision(collision.first),
      );
    }
    final generatedGroupNames = <String>{
      if (createDedicatedGroup) dedicatedGroupName,
      if (fallbackHop == dedicatedHopGroupName) dedicatedHopGroupName,
    };
    final groupNameSet = groupList
        .whereType<Map>()
        .map((group) => group['name']?.toString())
        .whereType<String>()
        .toSet();
    final groupCollision = generatedGroupNames.intersection(groupNameSet);
    if (groupCollision.isNotEmpty) {
      throw FormatException(
        appLocalizations.domainNameCollision(groupCollision.first),
      );
    }
    final groupProxyCollision = generatedGroupNames.intersection(
      sourceProxyNames,
    );
    if (groupProxyCollision.isNotEmpty) {
      throw FormatException(
        appLocalizations.domainNameCollision(groupProxyCollision.first),
      );
    }
    final sourceHopDependencies = proxyDependencyClosure(
      frontChain,
      groupList,
      proxiesList,
      (rawConfig['proxy-providers'] as Map?) ?? const {},
    );

    // `fallbackHop` may be the dedicated hop group rather than a node. The
    // group is created further down, but the shadows below already point at it,
    // and mihomo refuses to load a dialer-proxy that names something missing.
    // A placeholder is enough here: ensureDedicatedHopGroup() replaces it with
    // the real member list later.
    if (chainTerminal == dedicatedHopGroupName &&
        !groupList.any((g) => g is Map && g['name'] == dedicatedHopGroupName)) {
      groupList.insert(0, <String, dynamic>{
        'name': dedicatedHopGroupName,
        'type': 'select',
        'proxies': ['DIRECT'],
      });
    }
    for (var i = 1; i < frontChain.length; i++) {
      final hopName = frontChain[i];
      final base = proxyConfigMap[hopName];
      if (base == null) {
        chainTerminal = chainProxyWithDialer(
          rawConfig,
          name: hopName,
          dialer: chainTerminal,
          outputName: frontHopShadowName(i, hopName),
          extraProxies: extraProxyConfigs,
          selectedMap: selectedMap,
          policyAliases: policyAliases,
        );
        proxiesList = rawConfig['proxies'] as List;
        groupList = rawConfig['proxy-groups'] as List;
        groupList.add({
          'name': exitShadowName(_chainExitLabel(hopName)),
          'type': 'select',
          'proxies': [chainTerminal],
        });
        continue;
      }
      final shadowName = frontHopShadowName(i, hopName);
      final clone = Map<String, dynamic>.from(base);
      clone['name'] = shadowName;
      if (chainTerminal != 'DIRECT') {
        clone['dialer-proxy'] = chainTerminal;
      } else {
        clone.remove('dialer-proxy');
      }
      proxiesList.add(clone);
      chainTerminal = shadowName;

      // 每一跳都可以单独当出口：链式出口不只有"最后一跳"，任意一跳都能收口。
      // 这样三跳以上也成立，不是只有固定的第二跳才有出口变体。
      final hopExitName = exitShadowName(_chainExitLabel(hopName));
      final hopExitExists =
          proxyConfigMap.containsKey(hopExitName) ||
          proxiesList.any((p) => p is Map && p['name'] == hopExitName);
      if (!hopExitExists) {
        final hopExit = Map<String, dynamic>.from(base);
        hopExit['name'] = hopExitName;
        hopExit['dialer-proxy'] = clone['dialer-proxy'];
        if (hopExit['dialer-proxy'] == null) hopExit.remove('dialer-proxy');
        proxiesList.add(hopExit);
      }
    }

    void ensureDedicatedHopGroup() {
      final existingHopIndex = groupList.indexWhere(
        (g) => g is Map && g['name'] == dedicatedHopGroupName,
      );

      bool isInformationalName(String name) {
        final lower = name.toLowerCase();
        return lower.contains('剩余') ||
            lower.contains('流量') ||
            lower.contains('到期') ||
            lower.contains('重置') ||
            lower.contains('官网') ||
            lower.contains('网站') ||
            lower.contains('通知') ||
            lower.contains('更新') ||
            lower.contains('维护') ||
            lower.contains('群') ||
            lower.contains('频道') ||
            lower.contains('发布') ||
            lower.contains('提示') ||
            lower.contains('traffic') ||
            lower.contains('expire') ||
            lower.contains('reset') ||
            lower.contains('website') ||
            lower.contains('notice') ||
            lower.contains('info') ||
            lower.contains('subscribe');
      }

      final cleanAirportProxyNames = airportProxyNames
          .where((name) => !isInformationalName(name))
          .toList();

      final hopProxies = cleanAirportProxyNames.isNotEmpty
          ? List<dynamic>.from(cleanAirportProxyNames)
          : (airportProxyNames.isNotEmpty
                ? List<dynamic>.from(airportProxyNames)
                : <dynamic>[]);
      if (hopProxies.isEmpty && originalProviderNames.isEmpty) {
        throw FormatException(appLocalizations.domainNoEntryDirectFallback);
      }

      final hopGroupMap = <String, dynamic>{
        'name': dedicatedHopGroupName,
        'type': 'select',
        'proxies': hopProxies,
        if (originalProviderNames.isNotEmpty) 'use': originalProviderNames,
        'empty-fallback': 'REJECT',
      };

      if (existingHopIndex != -1) {
        groupList[existingHopIndex] = hopGroupMap;
      } else {
        groupList.add(hopGroupMap);
      }
    }

    final injectedProxyNames = <String>[];

    if (hopMode == ChainHopMode.threeHop && hasThreeHopNodes) {
      final validation = ChainTopologyValidator.validate(
        mode: ChainHopMode.threeHop,
        generatedEntryGroup:
            hop1.isEmpty && fallbackHop == dedicatedHopGroupName,
        hop1: fallbackHop,
        hop2: hop2Node.trim(),
        hop3: hop3Node.trim(),
        availableProxyNames: [
          ...proxyConfigMap.keys,
          ...groupList.whereType<Map>().map(
            (group) => group['name'].toString(),
          ),
        ],
        dedicatedGroupName: dedicatedGroupName,
      );

      if (!validation.isValid) {
        throw FormatException(validation.message);
      }

      if (fallbackHop == dedicatedHopGroupName) {
        ensureDedicatedHopGroup();
      }

      final h2Name = hop2Node.trim();
      final h3Name = hop3Node.trim();
      final h2Config = proxyConfigMap[h2Name];
      final h3Config = proxyConfigMap[h3Name];

      if (h2Config != null ||
          groupList.any((g) => g is Map && g['name'] == h2Name)) {
        final shadowTransitName = h2Config != null
            ? transitShadowName(h2Name)
            : chainProxyWithDialer(
                rawConfig,
                name: h2Name,
                dialer: chainTerminal,
                outputName: transitShadowName(h2Name),
                extraProxies: extraProxyConfigs,
                selectedMap: selectedMap,
                policyAliases: policyAliases,
              );
        proxiesList = rawConfig['proxies'] as List;
        groupList = rawConfig['proxy-groups'] as List;
        final transitMap = h2Config == null
            ? null
            : Map<String, dynamic>.from(h2Config);
        if (transitMap != null) {
          transitMap['name'] = shadowTransitName;
          if (chainTerminal != 'DIRECT') {
            transitMap['dialer-proxy'] = chainTerminal;
          } else {
            transitMap.remove('dialer-proxy');
          }
          proxiesList.add(transitMap);
        }

        // 中转自己也能当出口：只经入口拨号，不再往下接落地。
        // 这样"中转"和"住宅 IP"就是同一层概念——都是链式出口，只是跳数不同。
        final transitAsExitName = exitShadowName(_chainExitLabel(h2Name));
        if (!proxyConfigMap.containsKey(transitAsExitName) &&
            !proxiesList.any(
              (p) => p is Map && p['name'] == transitAsExitName,
            )) {
          if (transitMap != null) {
            final transitExit = Map<String, dynamic>.from(transitMap)
              ..['name'] = transitAsExitName;
            proxiesList.add(transitExit);
            injectedProxyNames.add(transitAsExitName);
          } else {
            final transitExit = chainProxyWithDialer(
              rawConfig,
              name: h2Name,
              dialer: chainTerminal,
              outputName: transitAsExitName,
              extraProxies: extraProxyConfigs,
              selectedMap: selectedMap,
              policyAliases: policyAliases,
            );
            proxiesList = rawConfig['proxies'] as List;
            groupList = rawConfig['proxy-groups'] as List;
            injectedProxyNames.add(transitExit);
          }
        }

        // Shadow Exit Node (Hop 3)
        final shadowExitName = exitProbeName(h3Name);
        if (h3Config != null) {
          final shadowExit = Map<String, dynamic>.from(h3Config)
            ..['name'] = shadowExitName
            ..['dialer-proxy'] = shadowTransitName;
          proxiesList.add(shadowExit);
          injectedProxyNames.add(shadowExitName);
        } else {
          final shadowExit = chainProxyWithDialer(
            rawConfig,
            name: h3Name,
            dialer: shadowTransitName,
            outputName: shadowExitName,
            extraProxies: extraProxyConfigs,
            selectedMap: selectedMap,
            policyAliases: policyAliases,
          );
          proxiesList = rawConfig['proxies'] as List;
          groupList = rawConfig['proxy-groups'] as List;
          injectedProxyNames.add(shadowExit);
        }
      }
    } else if (hopMode == ChainHopMode.twoHop && hasTwoHopNodes) {
      final validation = ChainTopologyValidator.validate(
        mode: ChainHopMode.twoHop,
        generatedEntryGroup:
            hop1.isEmpty && fallbackHop == dedicatedHopGroupName,
        hop1: fallbackHop,
        hop2: hop2Node.trim(),
        availableProxyNames: [
          ...proxyConfigMap.keys,
          ...groupList.whereType<Map>().map(
            (group) => group['name'].toString(),
          ),
        ],
        dedicatedGroupName: dedicatedGroupName,
      );

      if (!validation.isValid) {
        throw FormatException(validation.message);
      }

      if (fallbackHop == dedicatedHopGroupName) {
        ensureDedicatedHopGroup();
      }

      final h2Name = hop2Node.trim();
      final landingMatch = activeLandings
          .where((p) => p.name == h2Name)
          .firstOrNull;
      if (landingMatch != null) {
        final proxyMap = landingMatch.toMihomoProxyMap(chainTerminal);
        proxiesList.add(proxyMap);
        injectedProxyNames.add(landingMatch.name);
      } else {
        final h2Config = proxyConfigMap[h2Name];
        if (h2Config != null) {
          final shadowExitName = exitProbeName(h2Name);
          final shadowExit = Map<String, dynamic>.from(h2Config);
          shadowExit['name'] = shadowExitName;
          if (chainTerminal != 'DIRECT') {
            shadowExit['dialer-proxy'] = chainTerminal;
          } else {
            shadowExit.remove('dialer-proxy');
          }
          proxiesList.add(shadowExit);
          injectedProxyNames.add(shadowExitName);
        } else {
          final shadowExit = chainProxyWithDialer(
            rawConfig,
            name: h2Name,
            dialer: chainTerminal,
            outputName: exitShadowName(_chainExitLabel(h2Name)),
            extraProxies: extraProxyConfigs,
            selectedMap: selectedMap,
            policyAliases: policyAliases,
          );
          proxiesList = rawConfig['proxies'] as List;
          groupList = rawConfig['proxy-groups'] as List;
          injectedProxyNames.add(shadowExit);
        }
      }
    }

    // Also support any active landing proxies not already injected
    for (final landing in activeLandings) {
      if (injectedProxyNames.contains(landing.name)) continue;
      String effectiveHop =
          (landing.dialerProxy != null &&
              landing.dialerProxy!.trim().isNotEmpty)
          ? landing.dialerProxy!.trim()
          : chainTerminal;
      if (effectiveHop != 'DIRECT' &&
          effectiveHop != dedicatedHopGroupName &&
          !airportProxyNames.contains(effectiveHop) &&
          !groupList.any((g) => g is Map && g['name'] == effectiveHop)) {
        throw FormatException(
          appLocalizations.domainLandingEntryMissing(
            effectiveHop,
            landing.name,
          ),
        );
      }

      if (effectiveHop == dedicatedHopGroupName) {
        ensureDedicatedHopGroup();
      }

      final proxyMap = landing.toMihomoProxyMap(effectiveHop);
      proxiesList.add(proxyMap);
      injectedProxyNames.add(landing.name);
    }

    // Dedicated Group & Global / Selector Integration
    if (injectedProxyNames.isNotEmpty) {
      final effectiveDedicatedGroupName = dedicatedGroupName.isNotEmpty
          ? dedicatedGroupName
          : '🔗 链式代理';

      // 把运行时生成、但还没登记进 injectedProxyNames 的链式节点补上。
      //
      // 出口变体是在 frontChain 循环里直接塞进 proxiesList 的，那时
      // injectedProxyNames 还没声明，加不进去。结果它们成了"有代理、没组"
      // 的孤儿：代理页按组渲染，这些节点既不显示也测不了延迟。
      for (final proxy in [...proxiesList, ...groupList]) {
        if (proxy is! Map) continue;
        final name = proxy['name']?.toString() ?? '';
        if (name.isEmpty) continue;
        // 只把**出口**放进组里。中转是链路中间跳，直接选它等于跳过落地，
        // 语义上和「出口」混在一起会让人分不清；中转作为出口的情形已经由
        // `🔗出口·X` 覆盖了。
        if (name.startsWith('🔗出口·')) {
          if (!injectedProxyNames.contains(name)) {
            injectedProxyNames.add(name);
          }
        }
      }

      if (createDedicatedGroup) {
        final existingIndex = groupList.indexWhere(
          (g) => g is Map && g['name'] == effectiveDedicatedGroupName,
        );
        final dedicatedGroupMap = <String, dynamic>{
          'name': effectiveDedicatedGroupName,
          'type': 'select',
          'proxies': [...injectedProxyNames, 'DIRECT'],
        };

        if (existingIndex != -1) {
          groupList[existingIndex] = dedicatedGroupMap;
        } else {
          if (groupList.isNotEmpty &&
              groupList.first is Map &&
              groupList.first['name'] == 'GLOBAL') {
            groupList.insert(1, dedicatedGroupMap);
          } else {
            groupList.insert(0, dedicatedGroupMap);
          }
        }
      }

      // 1. Ensure GLOBAL group has access to dedicated group and injected proxies
      final globalGroup = groupList.firstWhere(
        (g) => g is Map && g['name'] == 'GLOBAL',
        orElse: () => null,
      );
      if (globalGroup is Map && globalGroup['proxies'] is List) {
        final gProxies = List<dynamic>.from(globalGroup['proxies'] as List);
        if (createDedicatedGroup &&
            !gProxies.contains(effectiveDedicatedGroupName)) {
          gProxies.add(effectiveDedicatedGroupName);
        }
        for (final name in injectedProxyNames) {
          if (!gProxies.contains(name)) {
            gProxies.add(name);
          }
        }
        globalGroup['proxies'] = gProxies;
      }

      // 2. Auto-inject into user selector groups without circular loops
      if (autoInjectGroups) {
        final dialerGroups = proxyDependencyClosure(
          injectedProxyNames,
          groupList,
          proxiesList,
          (rawConfig['proxy-providers'] as Map?) ?? const {},
        );
        const excludedGroupKeywords = [
          '直连',
          '拦截',
          'direct',
          'reject',
          'pass',
          'cloudflare',
          'cdn',
          'rule',
          '漏网之鱼',
        ];

        late final defaultNames = {
          for (final item in [...groupList, ...proxiesList].whereType<Map>())
            item['name'].toString(),
          ...proxyConfigMap.keys,
          ...((rawConfig['proxy-providers'] as Map?) ?? const {}).keys
              .whereType<String>(),
        };
        final originalCount = groupList.length;
        for (var i = 0; i < originalCount; i++) {
          final g = groupList[i];
          if (g is! Map || g[fixedProviderNodeKey] == true) continue;
          final groupName = g['name']?.toString() ?? '';
          if (groupName == effectiveDedicatedGroupName ||
              groupName == dedicatedHopGroupName ||
              dialerGroups.contains(groupName) ||
              sourceHopDependencies.contains(groupName) ||
              groupName == 'GLOBAL') {
            continue;
          }

          if (injectionGroups != null) {
            if (!groupNameSet.contains(groupName) ||
                !injectionGroups.contains(groupName) ||
                !isInjectionSelector(g)) {
              continue;
            }
          } else if (excludedGroupKeywords.any(
            groupName.toLowerCase().contains,
          )) {
            continue;
          }

          final gType = g['type']?.toString().toLowerCase();
          if (gType == 'select') {
            final groupProxies = g['proxies'] is List
                ? List<dynamic>.from(g['proxies'] as List)
                : <dynamic>[];

            if (injectionGroups != null &&
                groupProxies.isEmpty &&
                g['use'] is List &&
                (g['use'] as List).isNotEmpty) {
              groupProxies.add(
                preserveProviderDefault(g, groupList, defaultNames),
              );
            }

            if (createDedicatedGroup &&
                !groupProxies.contains(effectiveDedicatedGroupName)) {
              groupProxies.add(effectiveDedicatedGroupName);
            }

            for (final name in injectedProxyNames) {
              if (!groupProxies.contains(name)) {
                groupProxies.add(name);
              }
            }
            g['proxies'] = groupProxies;
          }
        }
      }

      rawConfig['proxy-groups'] = groupList;
    }

    separateProviderGroupNames(
      groupList,
      (rawConfig['proxy-providers'] as Map?) ?? const {},
      proxiesList.whereType<Map>().map((p) => p['name'].toString()),
    );

    // DNS resolution & fake-ip-filter for landing proxies
    final dns = rawConfig['dns'];
    if (dns is Map) {
      final psn = dns['proxy-server-nameserver'];
      final List<dynamic> psnList = (psn is List)
          ? List<dynamic>.from(psn)
          : (psn is String ? [psn] : <dynamic>[]);
      if (activeLandings.isNotEmpty && psnList.isEmpty) {
        psnList.addAll([
          'https://1.1.1.1/dns-query',
          'https://dns.google/dns-query',
        ]);
      }
      if (psnList.isNotEmpty) dns['proxy-server-nameserver'] = psnList;

      final defNs = dns['default-nameserver'];
      final List<dynamic> defNsList = (defNs is List)
          ? List<dynamic>.from(defNs)
          : (defNs is String ? [defNs] : <dynamic>[]);
      if (activeLandings.isNotEmpty && defNsList.isEmpty) {
        defNsList.addAll(['1.1.1.1', '8.8.8.8']);
      }
      if (defNsList.isNotEmpty) dns['default-nameserver'] = defNsList;

      final fif = dns['fake-ip-filter'];
      final List<dynamic> fifList = (fif is List)
          ? List<dynamic>.from(fif)
          : (fif is String ? [fif] : <dynamic>[]);
      for (final landing in activeLandings) {
        final server = landing.server.trim();
        if (server.isNotEmpty &&
            !server.contains(':') &&
            InternetAddress.tryParse(server) == null) {
          if (!fifList.contains(server)) fifList.add(server);
          if (!fifList.contains('+.$server')) fifList.add('+.$server');
        }
      }
      dns['fake-ip-filter'] = fifList;
    }
  }
}

class LandingProxyParser {
  static final RegExp _ipPortUserPassReg = RegExp(
    r'^([a-zA-Z0-9.\-_]+):(\d{1,5}):([^:\s]+):([^\s]+)$',
  );

  static final RegExp _userPassIpPortReg = RegExp(
    r'^([^:\s]+):([^@\s]+)@([a-zA-Z0-9.\-_]+):(\d{1,5})$',
  );

  static final RegExp _ipPortReg = RegExp(r'^([a-zA-Z0-9.\-_]+):(\d{1,5})$');

  static List<LandingProxy> parseText(String input, {String? dialerProxy}) {
    final results = <LandingProxy>[];
    if (input.trim().isEmpty) return results;

    final lines = input.split(RegExp(r'[\r\n]+'));

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith('//')) {
        continue;
      }

      final parsed = _parseSingleLine(line, dialerProxy: dialerProxy);
      if (parsed != null) {
        results.add(parsed);
      }
    }

    return results;
  }

  static LandingProxy? _parseSingleLine(String line, {String? dialerProxy}) {
    // 1. URI Schemes: socks5://, http://, etc.
    if (line.contains('://')) {
      final uri = Uri.tryParse(line);
      if (uri != null && uri.host.isNotEmpty && uri.hasPort) {
        final scheme = uri.scheme.toLowerCase();
        final protocol = ChainProxyProtocol.fromString(scheme);
        var username = '';
        var password = '';
        if (uri.userInfo.isNotEmpty) {
          final parts = uri.userInfo.split(':');
          username = Uri.decodeComponent(parts[0]);
          if (parts.length > 1) {
            password = Uri.decodeComponent(parts.sublist(1).join(':'));
          }
        }
        var name = uri.fragment.isNotEmpty
            ? Uri.decodeComponent(uri.fragment)
            : '住宅IP-${uri.host}:${uri.port}';

        return LandingProxy.create(
          name: name,
          protocol: protocol,
          server: uri.host,
          port: uri.port,
          username: username,
          password: password,
          dialerProxy: dialerProxy,
        );
      }
    }

    // 2. Shadowsocks standard ss://BASE64
    if (line.startsWith('ss://')) {
      try {
        final rest = line.substring(5);
        final tagIndex = rest.indexOf('#');
        var base64Part = tagIndex != -1 ? rest.substring(0, tagIndex) : rest;
        var tag = tagIndex != -1
            ? Uri.decodeComponent(rest.substring(tagIndex + 1))
            : '';

        final decoded = utf8.decode(base64Decode(base64.normalize(base64Part)));
        final match = _userPassIpPortReg.firstMatch(decoded);
        if (match != null) {
          final cipher = match.group(1)!;
          final pass = match.group(2)!;
          final host = match.group(3)!;
          final port = int.tryParse(match.group(4)!) ?? 8388;
          return LandingProxy.create(
            name: tag.isNotEmpty ? tag : '住宅IP-$host:$port',
            protocol: ChainProxyProtocol.ss,
            server: host,
            port: port,
            cipher: cipher,
            password: pass,
            dialerProxy: dialerProxy,
          );
        }
      } catch (_) {}
    }

    // 3. IP:PORT:USER:PASS (Top format from residential proxy providers)
    final match1 = _ipPortUserPassReg.firstMatch(line);
    if (match1 != null) {
      final server = match1.group(1)!;
      final port = int.tryParse(match1.group(2)!) ?? 1080;
      final user = match1.group(3)!;
      final pass = match1.group(4)!;
      return LandingProxy.create(
        name: '住宅IP-$server:$port',
        protocol: ChainProxyProtocol.socks5,
        server: server,
        port: port,
        username: user,
        password: pass,
        dialerProxy: dialerProxy,
      );
    }

    // 4. USER:PASS@IP:PORT
    final match2 = _userPassIpPortReg.firstMatch(line);
    if (match2 != null) {
      final user = match2.group(1)!;
      final pass = match2.group(2)!;
      final server = match2.group(3)!;
      final port = int.tryParse(match2.group(4)!) ?? 1080;
      return LandingProxy.create(
        name: '住宅IP-$server:$port',
        protocol: ChainProxyProtocol.socks5,
        server: server,
        port: port,
        username: user,
        password: pass,
        dialerProxy: dialerProxy,
      );
    }

    // 5. IP:PORT (IP whitelist authentication)
    final match3 = _ipPortReg.firstMatch(line);
    if (match3 != null) {
      final server = match3.group(1)!;
      final port = int.tryParse(match3.group(2)!) ?? 1080;
      return LandingProxy.create(
        name: '住宅IP-$server:$port',
        protocol: ChainProxyProtocol.socks5,
        server: server,
        port: port,
        dialerProxy: dialerProxy,
      );
    }

    return null;
  }
}

enum TargetService {
  cloudflare('Cloudflare', 'https://cp.cloudflare.com/generate_204'),
  google('Google', 'https://www.google.com/generate_204'),
  openai('OpenAI / ChatGPT', 'https://chatgpt.com'),
  tiktok('TikTok', 'https://www.tiktok.com'),
  amazon('Amazon', 'https://www.amazon.com'),
  youtube('YouTube', 'https://www.youtube.com/generate_204');

  final String label;
  final String testUrl;
  String get desc => switch (this) {
    cloudflare => appLocalizations.domainTargetCloudflare,
    google => appLocalizations.domainTargetGoogle,
    openai => appLocalizations.domainTargetOpenai,
    tiktok => appLocalizations.domainTargetTiktok,
    amazon => appLocalizations.domainTargetAmazon,
    youtube => appLocalizations.domainTargetYoutube,
  };

  const TargetService(this.label, this.testUrl);
}

class TargetHealthResult {
  final TargetService service;
  final int? delay;
  final bool isSuccess;
  final String? _error;
  final String? Function()? errorBuilder;
  String? get error => errorBuilder?.call() ?? _error;

  const TargetHealthResult({
    required this.service,
    this.delay,
    required this.isSuccess,
    String? error,
    this.errorBuilder,
  }) : _error = error;

  Map<String, dynamic> toJson() => {
    'service': service.name,
    'delay': delay,
    'isSuccess': isSuccess,
    if (error != null) 'error': error,
  };

  factory TargetHealthResult.fromJson(Map<String, dynamic> json) {
    return TargetHealthResult(
      service: TargetService.values.firstWhere(
        (e) => e.name == json['service'],
        orElse: () => TargetService.cloudflare,
      ),
      delay: json['delay'] as int?,
      isSuccess: json['isSuccess'] == true,
      error: json['error']?.toString(),
    );
  }
}

enum HealthStatus {
  healthy,
  warning,
  error,
  testing,
  untested;

  String get label => switch (this) {
    healthy => appLocalizations.healthHealthy,
    warning => appLocalizations.healthWarning,
    error => appLocalizations.healthError,
    testing => appLocalizations.testingHealth,
    untested => appLocalizations.healthUntested,
  };
  String get desc => switch (this) {
    healthy => appLocalizations.domainHealthHealthy,
    warning => appLocalizations.domainHealthLimited,
    error => appLocalizations.domainHealthUnavailable,
    testing => appLocalizations.domainHealthChecking,
    untested => appLocalizations.domainHealthUntested,
  };
}

class ProxyHealthReport {
  final String proxyId;
  final String proxyName;
  final HealthStatus status;
  final List<TargetHealthResult> targets;
  final String _diagnosticTips;
  final String Function()? diagnosticTipsBuilder;
  String get diagnosticTips => diagnosticTipsBuilder?.call() ?? _diagnosticTips;
  final DateTime testedAt;
  final int? minDelay;
  final int? avgDelay;

  const ProxyHealthReport({
    required this.proxyId,
    required this.proxyName,
    required this.status,
    this.targets = const [],
    String diagnosticTips = '',
    this.diagnosticTipsBuilder,
    required this.testedAt,
    this.minDelay,
    this.avgDelay,
  }) : _diagnosticTips = diagnosticTips;

  bool get isHealthy => status == HealthStatus.healthy;
  bool get hasError => status == HealthStatus.error;
  bool get isTesting => status == HealthStatus.testing;

  bool isTargetAvailable(TargetService service) {
    return targets.any((t) => t.service == service && t.isSuccess);
  }

  int? getTargetDelay(TargetService service) {
    for (final t in targets) {
      if (t.service == service) return t.delay;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'proxyId': proxyId,
    'proxyName': proxyName,
    'status': status.name,
    'targets': targets.map((t) => t.toJson()).toList(),
    'diagnosticTips': diagnosticTips,
    'testedAt': testedAt.toIso8601String(),
    'minDelay': minDelay,
    'avgDelay': avgDelay,
  };

  factory ProxyHealthReport.fromJson(Map<String, dynamic> json) {
    final targetList = json['targets'];
    return ProxyHealthReport(
      proxyId: json['proxyId']?.toString() ?? '',
      proxyName: json['proxyName']?.toString() ?? '',
      status: HealthStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => HealthStatus.untested,
      ),
      targets: targetList is List
          ? targetList
                .whereType<Map>()
                .map(
                  (e) =>
                      TargetHealthResult.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      diagnosticTips: json['diagnosticTips']?.toString() ?? '',
      testedAt:
          DateTime.tryParse(json['testedAt']?.toString() ?? '') ??
          DateTime.now(),
      minDelay: json['minDelay'] as int?,
      avgDelay: json['avgDelay'] as int?,
    );
  }
}
