import 'package:fluxora/common/app_localizations.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/services/runtime_config_patch.dart';
import 'package:fluxora/common/curve25519.dart';

import 'chain_proxy.dart';

enum WarpMode {
  googleAndAi,
  all,
  custom;

  String get label => switch (this) {
    googleAndAi => appLocalizations.warpModeSmart,
    all => appLocalizations.warpModeAll,
    custom => appLocalizations.warpModeCustom,
  };
  String get description => switch (this) {
    googleAndAi => appLocalizations.warpModeSmartDesc,
    all => appLocalizations.warpModeAllDesc,
    custom => appLocalizations.warpModeCustomDesc,
  };

  static WarpMode fromString(String? val) {
    if (val == null) return WarpMode.googleAndAi;
    final lower = val.toLowerCase().trim();
    return switch (lower) {
      'all' || 'global' => WarpMode.all,
      'custom' => WarpMode.custom,
      _ => WarpMode.googleAndAi,
    };
  }
}

enum WarpRoutingMode {
  direct,
  warpOverProxy,
  proxyOverWarp;

  String get label => switch (this) {
    direct => appLocalizations.uiDirectWARP,
    warpOverProxy => appLocalizations.warpRouteWarpOverProxy,
    proxyOverWarp => appLocalizations.warpRouteProxyOverWarp,
  };
  String get description => switch (this) {
    direct => appLocalizations.domainWarpDirectHint,
    warpOverProxy => appLocalizations.warpStr72,
    proxyOverWarp => appLocalizations.warpStr71,
  };

  static WarpRoutingMode fromString(String? val) {
    if (val == null) return WarpRoutingMode.warpOverProxy;
    final lower = val.toLowerCase().trim();
    if (lower == 'direct') return WarpRoutingMode.direct;
    if (lower.contains('proxy_over_warp') ||
        lower.contains('proxyoverwarp') ||
        lower.contains('warp_as_entry') ||
        lower == 'proxyoverwarp') {
      return WarpRoutingMode.proxyOverWarp;
    }
    return WarpRoutingMode.warpOverProxy;
  }
}

class WarpConfig {
  /// WARP 跳板策略组的名字。
  ///
  /// 这是**标识符**，不是文案：配置生成、组过滤都按它做字符串比较，所以不能
  /// 走 l10n —— 一旦按语言变化，英文界面下就认不出自己的组了。
  static const String warpHopGroupName = '✈️ WARP跳板';

  static const String defaultPeerPublicKey =
      'bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo=';
  static const String defaultEndpoint = '162.159.192.1';
  static const int defaultPort = 2408;
  static const String defaultV4 = '172.16.0.2/32';
  static const String defaultV6 = '2606:4700:110:88a1::1/128';
  static const String defaultProxyName = '🛡️ Cloudflare WARP';
  static const String defaultDedicatedGroupName = '🛡️ WARP 出口';

  final bool enable;
  final String proxyName;
  final bool createDedicatedGroup;
  final String dedicatedGroupName;
  final Map<String, List<String>> injectionGroupsByProfile;
  final String privateKey;
  final String publicKey;
  final String peerPublicKey;
  final String server;
  final int port;
  final String cleanIp;
  final String ip;
  final String ipv6;
  final List<int> reserved;
  final int mtu;
  final bool udp;
  final bool remoteDnsResolve;
  final bool handshakeCompatibility;
  final String defaultDialerProxy;
  final WarpRoutingMode routingMode;
  final WarpMode mode;
  final String licenseKey;
  final String accountId;
  final String accountToken;
  final String accountType; // free, plus, teams
  final String noiseCount;
  final String noiseMode;
  final String noiseSize;
  final String noiseDelay;
  final List<String> customRules;

  const WarpConfig({
    this.enable = false,
    this.proxyName = defaultProxyName,
    this.createDedicatedGroup = true,
    this.dedicatedGroupName = defaultDedicatedGroupName,
    this.injectionGroupsByProfile = const {},
    this.privateKey = '',
    this.publicKey = '',
    this.peerPublicKey = defaultPeerPublicKey,
    this.server = defaultEndpoint,
    this.port = defaultPort,
    this.cleanIp = 'auto',
    this.ip = defaultV4,
    this.ipv6 = defaultV6,
    this.reserved = const [0, 0, 0],
    this.mtu = 1280,
    this.udp = true,
    this.remoteDnsResolve = true,
    this.handshakeCompatibility = true,
    this.defaultDialerProxy = '',
    this.routingMode = WarpRoutingMode.warpOverProxy,
    this.mode = WarpMode.googleAndAi,
    this.licenseKey = '',
    this.accountId = '',
    this.accountToken = '',
    this.accountType = 'free',
    this.noiseCount = '1-3',
    this.noiseMode = 'm4',
    this.noiseSize = '10-30',
    this.noiseDelay = '10-30',
    this.customRules = const [],
  });

  String get _exitName => dedicatedGroupName.trim().isEmpty
      ? defaultDedicatedGroupName
      : dedicatedGroupName.trim();

  String? get exitGroupName =>
      createDedicatedGroup && routingMode != WarpRoutingMode.proxyOverWarp
      ? _exitName
      : null;

  String get ruleTarget => exitGroupName ?? proxyName;

  bool get hasRegisteredIdentity =>
      privateKey.isNotEmpty &&
      publicKey.isNotEmpty &&
      accountId.isNotEmpty &&
      accountToken.isNotEmpty;

  /// Cloudflare returns device data at the top level; some API gateways wrap it.
  /// Validate the complete identity before replacing the currently usable one.
  WarpConfig withRegistration(Map<String, dynamic> response) {
    final result = response['result'] is Map
        ? response['result'] as Map
        : response;
    final id = result['id'];
    final token = result['token'];
    if (response['success'] == false ||
        id is! String ||
        id.isEmpty ||
        token is! String ||
        token.isEmpty ||
        result['config'] is! Map) {
      throw const FormatException('Incomplete WARP registration');
    }
    final config = result['config'] as Map;
    final peers = config['peers'];
    if (peers is! List || peers.isEmpty || peers.first is! Map) {
      throw const FormatException('Missing WARP peer');
    }
    final peer = peers.first as Map;
    final key = peer['public_key'];
    final clientId = config['client_id'];
    List<int> decodeKey(Object? value, int size) {
      try {
        final bytes = base64Decode(value is String ? value : '');
        if (bytes.length == size) return bytes;
      } catch (_) {}
      throw const FormatException('Invalid WARP identity');
    }

    final peerKey = base64Encode(decodeKey(key, 32));
    final clientBytes = decodeKey(clientId, 3);
    final addresses = (config['interface'] as Map?)?['addresses'] as Map?;
    String address(Object? value, InternetAddressType type) {
      if (value == null || value == '') return '';
      final text = value.toString().split('/').first;
      final parsed = InternetAddress.tryParse(text);
      if (parsed == null ||
          parsed.type != type ||
          parsed.isLoopback ||
          parsed.isLinkLocal ||
          parsed.address == '0.0.0.0' ||
          parsed.address == '::') {
        throw const FormatException('Invalid WARP interface address');
      }
      return '${parsed.address}/${type == InternetAddressType.IPv4 ? 32 : 128}';
    }

    final v4 = address(addresses?['v4'], InternetAddressType.IPv4);
    final v6 = address(addresses?['v6'], InternetAddressType.IPv6);
    if (v4.isEmpty && v6.isEmpty) {
      throw const FormatException('Missing WARP interface address');
    }
    final endpoint = peer['endpoint'] as Map? ?? const {};
    (String, int) hostPort(Object? value) {
      if (value is! String || value.trim().isEmpty) return ('', 0);
      final uri = Uri.tryParse('udp://${value.trim()}');
      if (uri == null ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          uri.path.isNotEmpty) {
        return ('', 0);
      }
      return (uri.host, uri.hasPort ? uri.port : 0);
    }

    final endpointV4 = hostPort(endpoint['v4']);
    final endpointHost = hostPort(endpoint['host']);
    final apiServer =
        InternetAddress.tryParse(endpointV4.$1)?.type ==
            InternetAddressType.IPv4
        ? endpointV4.$1
        : endpointHost.$1;
    bool validPort(int value) => value > 0 && value <= 65535;
    final ports = [
      endpointV4.$2,
      endpointHost.$2,
      ...?((endpoint['ports'] as List?)?.whereType<int>()),
    ];
    final apiPort = ports.where(validPort).firstOrNull ?? defaultPort;
    final useApiEndpoint =
        server.isEmpty || server == defaultEndpoint || server == 'auto';
    return copyWith(
      accountId: id,
      accountToken: token,
      accountType:
          (result['account'] as Map?)?['account_type']?.toString() ?? 'free',
      peerPublicKey: peerKey,
      reserved: clientBytes,
      ip: v4,
      ipv6: v6,
      server: useApiEndpoint
          ? (apiServer.isEmpty ? 'engage.cloudflareclient.com' : apiServer)
          : server,
      port: useApiEndpoint && (port <= 0 || port == defaultPort)
          ? apiPort
          : port,
    );
  }

  /// The effective endpoint server hostname / IP address
  String get effectiveServer {
    final c = cleanIp.trim();
    if (c.isNotEmpty && c.toLowerCase() != 'auto') {
      return c;
    }
    if (server.trim().isNotEmpty && server.trim().toLowerCase() != 'auto') {
      return server.trim();
    }
    return defaultEndpoint;
  }

  /// The effective WireGuard port
  int get effectivePort {
    if (port > 0) return port;
    return defaultPort;
  }

  /// Factory to generate a new initial WARP config with fresh Curve25519 keys
  factory WarpConfig.generateNew({
    bool enable = false,
    String defaultDialerProxy = '',
    WarpRoutingMode routingMode = WarpRoutingMode.warpOverProxy,
    WarpMode mode = WarpMode.googleAndAi,
  }) {
    final keyPair = Curve25519.generateKeyPair();
    return WarpConfig(
      enable: enable,
      privateKey: keyPair.privateKey,
      publicKey: keyPair.publicKey,
      defaultDialerProxy: defaultDialerProxy,
      routingMode: routingMode,
      mode: mode,
    );
  }

  WarpConfig copyWith({
    bool? enable,
    String? proxyName,
    bool? createDedicatedGroup,
    String? dedicatedGroupName,
    Map<String, List<String>>? injectionGroupsByProfile,
    String? privateKey,
    String? publicKey,
    String? peerPublicKey,
    String? server,
    int? port,
    String? cleanIp,
    String? ip,
    String? ipv6,
    List<int>? reserved,
    int? mtu,
    bool? udp,
    bool? remoteDnsResolve,
    bool? handshakeCompatibility,
    String? defaultDialerProxy,
    WarpRoutingMode? routingMode,
    WarpMode? mode,
    String? licenseKey,
    String? accountId,
    String? accountToken,
    String? accountType,
    String? noiseCount,
    String? noiseMode,
    String? noiseSize,
    String? noiseDelay,
    List<String>? customRules,
  }) {
    return WarpConfig(
      enable: enable ?? this.enable,
      proxyName: proxyName ?? this.proxyName,
      createDedicatedGroup: createDedicatedGroup ?? this.createDedicatedGroup,
      dedicatedGroupName: dedicatedGroupName ?? this.dedicatedGroupName,
      injectionGroupsByProfile:
          injectionGroupsByProfile ?? this.injectionGroupsByProfile,
      privateKey: privateKey ?? this.privateKey,
      publicKey: publicKey ?? this.publicKey,
      peerPublicKey: peerPublicKey ?? this.peerPublicKey,
      server: server ?? this.server,
      port: port ?? this.port,
      cleanIp: cleanIp ?? this.cleanIp,
      ip: ip ?? this.ip,
      ipv6: ipv6 ?? this.ipv6,
      reserved: reserved ?? this.reserved,
      mtu: mtu ?? this.mtu,
      udp: udp ?? this.udp,
      remoteDnsResolve: remoteDnsResolve ?? this.remoteDnsResolve,
      handshakeCompatibility:
          handshakeCompatibility ?? this.handshakeCompatibility,
      defaultDialerProxy: defaultDialerProxy ?? this.defaultDialerProxy,
      routingMode: routingMode ?? this.routingMode,
      mode: mode ?? this.mode,
      licenseKey: licenseKey ?? this.licenseKey,
      accountId: accountId ?? this.accountId,
      accountToken: accountToken ?? this.accountToken,
      accountType: accountType ?? this.accountType,
      noiseCount: noiseCount ?? this.noiseCount,
      noiseMode: noiseMode ?? this.noiseMode,
      noiseSize: noiseSize ?? this.noiseSize,
      noiseDelay: noiseDelay ?? this.noiseDelay,
      customRules: customRules ?? this.customRules,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enable': enable,
      'proxyName': proxyName,
      'createDedicatedGroup': createDedicatedGroup,
      'dedicatedGroupName': dedicatedGroupName,
      if (injectionGroupsByProfile.isNotEmpty)
        'injectionGroupsByProfile': injectionGroupsByProfile,
      'privateKey': privateKey,
      'publicKey': publicKey,
      'peerPublicKey': peerPublicKey,
      'server': server,
      'port': port,
      'cleanIp': cleanIp,
      'ip': ip,
      'ipv6': ipv6,
      'reserved': reserved,
      'mtu': mtu,
      'udp': udp,
      'remoteDnsResolve': remoteDnsResolve,
      'handshakeCompatibility': handshakeCompatibility,
      'defaultDialerProxy': defaultDialerProxy,
      'routingMode': routingMode.name,
      'mode': mode.name,
      'licenseKey': licenseKey,
      'accountId': accountId,
      'accountToken': accountToken,
      'accountType': accountType,
      'noiseCount': noiseCount,
      'noiseMode': noiseMode,
      'noiseSize': noiseSize,
      'noiseDelay': noiseDelay,
      'customRules': customRules,
    };
  }

  factory WarpConfig.fromJson(Map<String, dynamic> json) {
    List<int> parseReserved(dynamic val) {
      if (val is List) {
        return val.map((e) => int.tryParse(e.toString()) ?? 0).toList();
      }
      return const [0, 0, 0];
    }

    return WarpConfig(
      enable: json['enable'] == true,
      proxyName: json['proxyName']?.toString() ?? defaultProxyName,
      createDedicatedGroup: json['createDedicatedGroup'] != false,
      dedicatedGroupName:
          json['dedicatedGroupName']?.toString() ?? defaultDedicatedGroupName,
      injectionGroupsByProfile: parseInjectionGroups(
        json['injectionGroupsByProfile'],
      ),
      privateKey: json['privateKey']?.toString() ?? '',
      publicKey: json['publicKey']?.toString() ?? '',
      peerPublicKey: json['peerPublicKey']?.toString() ?? defaultPeerPublicKey,
      server: json['server']?.toString() ?? defaultEndpoint,
      port: (json['port'] is int)
          ? json['port'] as int
          : int.tryParse(json['port']?.toString() ?? '') ?? defaultPort,
      cleanIp: json['cleanIp']?.toString() ?? 'auto',
      ip: json['ip']?.toString() ?? defaultV4,
      ipv6: json['ipv6']?.toString() ?? defaultV6,
      reserved: parseReserved(json['reserved']),
      mtu: (json['mtu'] is int)
          ? json['mtu'] as int
          : int.tryParse(json['mtu']?.toString() ?? '') ?? 1280,
      udp: json['udp'] != false,
      remoteDnsResolve: json['remoteDnsResolve'] != false,
      handshakeCompatibility: json['handshakeCompatibility'] != false,
      defaultDialerProxy: json['defaultDialerProxy']?.toString() ?? '',
      routingMode: WarpRoutingMode.fromString(json['routingMode']?.toString()),
      mode: WarpMode.fromString(json['mode']?.toString()),
      licenseKey: json['licenseKey']?.toString() ?? '',
      accountId: json['accountId']?.toString() ?? '',
      accountToken: json['accountToken']?.toString() ?? '',
      accountType: json['accountType']?.toString() ?? 'free',
      noiseCount: json['noiseCount']?.toString() ?? '1-3',
      noiseMode: json['noiseMode']?.toString() ?? 'm4',
      noiseSize: json['noiseSize']?.toString() ?? '10-30',
      noiseDelay: json['noiseDelay']?.toString() ?? '10-30',
      customRules: (json['customRules'] is List)
          ? (json['customRules'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }

  /// Builds the Mihomo (Clash.Meta) WireGuard proxy map with dialer-proxy
  Map<String, dynamic> toMihomoProxyMap([String effectiveDialer = '']) {
    final map = <String, dynamic>{
      'name': proxyName,
      'type': 'wireguard',
      'server': effectiveServer,
      'port': effectivePort,
      if (ip.trim().isNotEmpty) 'ip': ip.trim(),
      if (ipv6.trim().isNotEmpty) 'ipv6': ipv6.trim(),
      'private-key': privateKey.trim(),
      'public-key': peerPublicKey.trim().isNotEmpty
          ? peerPublicKey.trim()
          : defaultPeerPublicKey,
      'reserved': reserved.length == 3 ? reserved : [0, 0, 0],
      'mtu': mtu > 0 ? mtu : 1280,
      'persistent-keepalive': 25,
      if (handshakeCompatibility) 'warp-compat': true,
      'udp': udp,
      'remote-dns-resolve': remoteDnsResolve,
      'dns': ['1.1.1.1', '1.0.0.1'],
    };

    if (effectiveDialer.isNotEmpty &&
        effectiveDialer.toUpperCase() != 'DIRECT') {
      map['dialer-proxy'] = effectiveDialer;
    }

    return map;
  }

  // Match Core X ParseRulePayload without rewriting payloads, SUB-RULE
  // references, or trailing parameters. Keep the editable rules unchanged.
  String _runtimeRule(String rule) {
    if (createDedicatedGroup || !rule.contains(_exitName)) return rule;
    final parts = rule.split(',');
    final index = switch (parts.first.trim().toUpperCase()) {
      'SUB-RULE' => -1,
      'MATCH' => 1,
      'NOT' ||
      'OR' ||
      'AND' ||
      'DOMAIN-REGEX' ||
      'PROCESS-NAME-REGEX' ||
      'PROCESS-PATH-REGEX' => parts.length - 1,
      _ => 2,
    };
    if (index < 1 ||
        index >= parts.length ||
        parts[index].trim() != _exitName) {
      return rule;
    }
    parts[index] = proxyName;
    return parts.join(',');
  }

  void _routeRegistration(
    Map<String, dynamic> config,
    String hop,
    int protectedCount,
  ) {
    final rules = List<dynamic>.from((config['rules'] as List?) ?? const []);
    final rule = 'DOMAIN,api.cloudflareclient.com,$hop';
    if (!rules.contains(rule)) {
      rules.insert(protectedCount.clamp(0, rules.length), rule);
    }
    config['rules'] = rules;
  }

  void _addToSelectors(
    List<dynamic> groups,
    Set<String> excluded,
    Set<String> names,
    Map providers,
    Set<String>? injectionGroups,
  ) {
    names.addAll(groups.whereType<Map>().map((g) => g['name'].toString()));
    names.addAll(providers.keys.whereType<String>());
    final prepend =
        mode == WarpMode.all && routingMode != WarpRoutingMode.proxyOverWarp;
    for (final group in groups.whereType<Map>().toList()) {
      if (group['type'] != 'select' ||
          group[fixedProviderNodeKey] == true ||
          excluded.contains(group['name']) ||
          group['x-fluxora-chain-default'] == true ||
          group['x-fluxora-warp-default'] == proxyName) {
        continue;
      }
      if (injectionGroups != null &&
          group['name'] != 'GLOBAL' &&
          (!isInjectionSelector(group) ||
              !injectionGroups.contains(group['name']))) {
        continue;
      }
      final members = List<dynamic>.from(
        (group['proxies'] as List?) ?? const [],
      );
      if (!prepend &&
          members.isEmpty &&
          (group['use'] is List || group['include-all-providers'] == true)) {
        members.add(
          preserveProviderDefault(group, groups, names, warpProxy: proxyName),
        );
      }
      if (!members.contains(proxyName)) {
        members.insert(prepend ? 0 : members.length, proxyName);
      }
      group['proxies'] = members;
    }
    separateProviderGroupNames(groups, providers, names);
  }

  /// Injects WARP WireGuard proxy, dedicated group, and anti-redirect rules into Clash rawConfig
  ///
  /// [protectedRuleCount] preserves the higher-priority rules already at the front.
  void applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    String? profileId,
    Map<String, String> injectionLabels = const {},
    int protectedRuleCount = 0,
  }) => runtimeConfigPatch.apply(
    rawConfig,
    owner: 'warp',
    inject: enable && privateKey.trim().isNotEmpty
        ? (config) => _applyToClashConfig(
            config,
            injectionGroups: resolveInjectionGroups(
              injectionGroupsByProfile[profileId],
              injectionLabels,
            )?.intersection(runtimeConfigPatch.sourceGroupNames(rawConfig)),
            protectedRuleCount: protectedRuleCount,
          )
        : null,
  );

  void _applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    required Set<String>? injectionGroups,
    int protectedRuleCount = 0,
  }) {
    if (!enable || privateKey.trim().isEmpty) {
      // Off means off. A config that still carries the WG outbound - or worse,
      // a dialer-proxy pointing at the hop group - makes mihomo refuse the
      // outbound with "proxyName[...] not found" while the UI claims WARP is
      // disabled. Remove every artefact instead of leaving them behind.
      return;
    }

    // 1. Ensure proxies list
    final rawProxies = rawConfig['proxies'];
    final List<dynamic> proxiesList = (rawProxies is List)
        ? List<dynamic>.from(rawProxies)
        : <dynamic>[];
    rawConfig['proxies'] = proxiesList;

    // Collect existing airport proxy names for dialer-proxy selection
    final List<String> airportProxyNames = [];
    final Set<String> existingNames = {
      'DIRECT',
      'REJECT',
      'REJECT-DROP',
      'GLOBAL',
      'PASS',
    };

    for (final item in proxiesList) {
      if (item is Map && item['name'] != null) {
        final name = item['name'].toString();
        if (name != proxyName) {
          airportProxyNames.add(name);
          existingNames.add(name);
        }
      }
    }

    // 2. Ensure proxy-groups
    final rawGroups = rawConfig['proxy-groups'];
    final List<dynamic> groupList = (rawGroups is List)
        ? List<dynamic>.from(rawGroups)
        : <dynamic>[];
    rawConfig['proxy-groups'] = groupList;

    final exitGroup = exitGroupName;
    final generatedNames = {proxyName, ?exitGroup};
    if (proxyName == exitGroup ||
        proxiesList.any(
          (p) => p is Map && generatedNames.contains(p['name']),
        ) ||
        groupList.any(
          (g) =>
              g is Map &&
              (generatedNames.contains(g['name']) ||
                  g['name'] == warpHopGroupName),
        )) {
      throw FormatException(appLocalizations.domainWarpNameConflict);
    }

    // Preserve original membership and ordering before adding a manual exit.
    final frozenGroups = [
      for (final group in groupList.whereType<Map>())
        if (group['name'] is String) group['name'] as String,
    ];

    // Check routingMode:
    // Case A: proxyOverWarp ("通过 WARP 路由代理")
    // Client -> WARP (direct) -> Airport Proxy -> Destination
    if (routingMode == WarpRoutingMode.proxyOverWarp) {
      // Keep provider refreshes and existing explicit chains. The expression
      // runs after source overrides, matching the inline-node rule below.
      for (final provider
          in ((rawConfig['proxy-providers'] as Map?) ?? const {}).values
              .whereType<Map>()) {
        final overrides = Map<String, dynamic>.from(
          (provider['override'] as Map?) ?? const {},
        );
        overrides['override-expr'] = [
          ...?overrides['override-expr'] as List?,
          '(select(.["dialer-proxy"] == null or .["dialer-proxy"] == "") | .["dialer-proxy"]) = ${jsonEncode(proxyName)}',
        ];
        provider['override'] = overrides;
      }
      // Set dialer-proxy = proxyName for all airport proxies
      for (final item in proxiesList) {
        if (item is Map && item['name'] != null) {
          final name = item['name'].toString();
          if (name != proxyName &&
              !ChainProxyConfig.isShadowNodeName(name) &&
              item['type'] != null &&
              (item['dialer-proxy'] == null || item['dialer-proxy'] == '')) {
            item['dialer-proxy'] = proxyName;
          }
        }
      }
      // Snapshot after assigning the entry, before adding the selectable exit.
      freezeProxyGroupIncludes(
        rawConfig,
        frozenGroups,
        rejectEmpty: injectionGroups != null,
      );
      proxiesList.removeWhere((p) => p is Map && p['name'] == proxyName);
      proxiesList.add(toMihomoProxyMap(''));
      _addToSelectors(
        groupList,
        {warpHopGroupName},
        existingNames,
        (rawConfig['proxy-providers'] as Map?) ?? const {},
        injectionGroups,
      );
      _routeRegistration(rawConfig, 'DIRECT', protectedRuleCount);
      return;
    }

    // Case B: warpOverProxy ("通过代理路由 WARP", default)
    // Client -> Airport Proxy (hop) -> WARP (WireGuard) -> Destination
    const String dedicatedWarpHopGroup = WarpConfig.warpHopGroupName;
    final configuredHop = routingMode == WarpRoutingMode.direct
        ? 'DIRECT'
        : defaultDialerProxy.trim();
    freezeProxyGroupIncludes(rawConfig, [
      configuredHop,
      ...frozenGroups,
    ], rejectEmpty: injectionGroups != null);
    final hopDependencies = proxyDependencyClosure(
      [configuredHop],
      groupList,
      proxiesList,
      (rawConfig['proxy-providers'] as Map?) ?? const {},
    );
    final canDialHop =
        !hopDependencies.contains(proxyName) &&
        !hopDependencies.contains(exitGroup) &&
        !hopDependencies.contains('GLOBAL');

    final bool isHopSpecificProxy =
        configuredHop.isNotEmpty &&
        configuredHop.toUpperCase() != 'DIRECT' &&
        airportProxyNames.contains(configuredHop);

    final bool isHopDirect = configuredHop.toUpperCase() == 'DIRECT';
    // Static nodes are already present in hopProxies.
    final providerNames = [
      for (final entry
          in ((rawConfig['proxy-providers'] as Map?) ?? const {}).entries)
        if (!isStaticSnapshot(entry.value)) entry.key,
    ];
    final isHopGroup =
        canDialHop &&
        groupList.any(
          (group) => group is Map && group['name'] == configuredHop,
        );

    if (routingMode == WarpRoutingMode.warpOverProxy &&
        configuredHop.isNotEmpty &&
        configuredHop.toUpperCase() != 'DIRECT' &&
        !isHopSpecificProxy &&
        !isHopGroup) {
      throw FormatException(
        appLocalizations.domainWarpEntryInvalid(configuredHop),
      );
    }
    if (routingMode == WarpRoutingMode.warpOverProxy &&
        configuredHop.isEmpty &&
        airportProxyNames.isEmpty &&
        providerNames.isEmpty) {
      throw FormatException(appLocalizations.domainWarpEntryEmpty);
    }

    final String effectiveHop =
        ((isHopSpecificProxy && canDialHop) || isHopDirect || isHopGroup)
        ? configuredHop
        : dedicatedWarpHopGroup;

    // Filter out dummy/info nodes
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
          lower.contains('traffic') ||
          lower.contains('expire') ||
          lower.contains('reset') ||
          lower.contains('notice');
    }

    final validHopNodes = airportProxyNames
        .where((n) => !isInformationalName(n) && n != proxyName)
        .toList();

    // Create ✈️ WARP跳板 group if needed
    if (effectiveHop == dedicatedWarpHopGroup) {
      if (existingNames.contains(dedicatedWarpHopGroup) ||
          generatedNames.contains(dedicatedWarpHopGroup)) {
        throw FormatException(appLocalizations.domainWarpNameConflict);
      }

      final List<String> hopProxies = validHopNodes.isNotEmpty
          ? List<String>.from(validHopNodes)
          : (airportProxyNames.isNotEmpty
                ? List<String>.from(airportProxyNames)
                : <String>[]);
      if (hopProxies.isEmpty && providerNames.isEmpty) {
        throw FormatException(appLocalizations.domainNoEntryDirectFallback);
      }

      final dedicatedHopMap = <String, dynamic>{
        'name': dedicatedWarpHopGroup,
        'type': 'select',
        'proxies': hopProxies,
        if (providerNames.isNotEmpty) 'use': providerNames,
        'empty-fallback': 'REJECT',
      };

      groupList.insert(0, dedicatedHopMap);
    }

    // Include dependencies of the generated hop pool, including chained nodes.
    freezeProxyGroupIncludes(rawConfig, [effectiveHop]);
    final excludedSelectors = proxyDependencyClosure(
      [effectiveHop],
      groupList,
      proxiesList,
      (rawConfig['proxy-providers'] as Map?) ?? const {},
    )..addAll({?exitGroup, dedicatedWarpHopGroup});

    // 3. Inject WireGuard proxy
    proxiesList.removeWhere((p) => p is Map && p['name'] == proxyName);
    proxiesList.add(toMihomoProxyMap(effectiveHop));

    if (exitGroup != null) {
      groupList.insert(0, <String, dynamic>{
        'name': exitGroup,
        'type': 'select',
        'proxies': [
          proxyName,
          'DIRECT',
          if (effectiveHop != 'DIRECT') effectiveHop,
        ],
      });
    }

    // Manual selection is available independently of the WARP routing rules.
    _addToSelectors(
      groupList,
      excludedSelectors,
      existingNames,
      (rawConfig['proxy-providers'] as Map?) ?? const {},
      injectionGroups,
    );

    // 5. Handle routing rules based on mode
    final rawRules = rawConfig['rules'];
    final List<dynamic> rulesList = (rawRules is List)
        ? List<dynamic>.from(rawRules)
        : <dynamic>[];
    rawConfig['rules'] = rulesList;

    if (mode == WarpMode.googleAndAi) {
      final warpOutboundGroupName = ruleTarget;
      // High-priority Anti-Google Redirection & AI unlock rules
      final List<String> priorityRules = [
        // Google Anti-Redirect & Anti-Captcha
        'DOMAIN-SUFFIX,google.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,google.com.hk,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,googleusercontent.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,gstatic.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,recaptcha.net,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,recaptcha.com,$warpOutboundGroupName',
        'DOMAIN-KEYWORD,google,$warpOutboundGroupName',
        // OpenAI / ChatGPT Unlock
        'DOMAIN-SUFFIX,openai.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,chatgpt.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,oaistatic.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,oaiusercontent.com,$warpOutboundGroupName',
        // Anthropic / Claude
        'DOMAIN-SUFFIX,anthropic.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,claude.ai,$warpOutboundGroupName',
        // Gemini / Bard
        'DOMAIN-SUFFIX,bard.google.com,$warpOutboundGroupName',
        'DOMAIN-SUFFIX,gemini.google.com,$warpOutboundGroupName',
        // Cloudflare challenge & trace
        'DOMAIN-SUFFIX,cloudflare.com,$warpOutboundGroupName',
        // Account repair must not depend on the WARP identity being repaired.
        'DOMAIN,api.cloudflareclient.com,$effectiveHop',
        'DOMAIN-SUFFIX,workers.dev,$warpOutboundGroupName',
      ];

      final existingRuleSet = rulesList.map((e) => e.toString().trim()).toSet();
      final rulesToInsert = priorityRules
          .where((r) => !existingRuleSet.contains(r))
          .toList();
      rulesList.insertAll(protectedRuleCount, rulesToInsert);
    } else if (mode == WarpMode.custom && customRules.isNotEmpty) {
      final existingRuleSet = rulesList.map((e) => e.toString().trim()).toSet();
      final rulesToInsert = customRules
          .map(_runtimeRule)
          .where(
            (r) => r.trim().isNotEmpty && !existingRuleSet.contains(r.trim()),
          )
          .toList();
      rulesList.insertAll(protectedRuleCount, rulesToInsert);
    }
    if (mode != WarpMode.googleAndAi) {
      _routeRegistration(rawConfig, effectiveHop, protectedRuleCount);
    }
  }
}

class WarpStatusReport {
  final bool isSuccess;
  final bool isWarpActive; // warp=on or warp=plus
  final String ip;
  final String colo;
  final String loc;
  final String warpType; // off, on, plus
  final int? latencyMs;
  final bool isGoogleAntiRedirect;
  final String rawGoogleStatus;
  final String Function()? googleStatusBuilder;
  String get googleStatus =>
      googleStatusBuilder?.call() ??
      switch (rawGoogleStatus) {
        '未测试' => appLocalizations.domainNotTested,
        '连接正常' => appLocalizations.domainGoogleConnected,
        'Google 返回重定向' => appLocalizations.domainGoogleRedirect,
        'Google 返回区域重定向' => appLocalizations.domainGoogleRegionalRedirect,
        _ =>
          rawGoogleStatus.startsWith('Google connectivity check')
              ? appLocalizations.domainGoogleCheckFailed(rawGoogleStatus)
              : rawGoogleStatus,
      };
  final DateTime testedAt;
  final String? rawTrace;

  const WarpStatusReport({
    required this.isSuccess,
    required this.isWarpActive,
    required this.ip,
    required this.colo,
    required this.loc,
    required this.warpType,
    this.latencyMs,
    required this.isGoogleAntiRedirect,
    required String googleStatus,
    this.googleStatusBuilder,
    required this.testedAt,
    this.rawTrace,
  }) : rawGoogleStatus = googleStatus;

  /// Localized city label for Cloudflare 3-letter IATA airport codes.
  String get coloCityName {
    final c = colo.toUpperCase().trim();
    return switch (c) {
      'HKG' => appLocalizations.domainColoHkg,
      'TPE' => appLocalizations.domainColoTpe,
      'NRT' => appLocalizations.domainColoNrt,
      'HND' => appLocalizations.domainColoHnd,
      'KIX' => appLocalizations.domainColoKix,
      'ICN' => appLocalizations.domainColoIcn,
      'SIN' => appLocalizations.domainColoSin,
      'BKK' => appLocalizations.domainColoBkk,
      'KUL' => appLocalizations.domainColoKul,
      'SJC' => appLocalizations.domainColoSjc,
      'LAX' => appLocalizations.domainColoLax,
      'SFO' => appLocalizations.domainColoSfo,
      'SEA' => appLocalizations.domainColoSea,
      'ORD' => appLocalizations.domainColoOrd,
      'DFW' => appLocalizations.domainColoDfw,
      'JFK' || 'EWR' => appLocalizations.domainColoJfk,
      'IAD' => appLocalizations.domainColoIad,
      'FRA' => appLocalizations.domainColoFra,
      'LHR' => appLocalizations.domainColoLhr,
      'AMS' => appLocalizations.domainColoAms,
      'CDG' => appLocalizations.domainColoCdg,
      'SYD' => appLocalizations.domainColoSyd,
      'MEL' => appLocalizations.domainColoMel,
      _ =>
        c.isNotEmpty
            ? appLocalizations.warpEdgeNode(c)
            : appLocalizations.warpUnknownColo,
    };
  }

  factory WarpStatusReport.fromTrace({
    required String traceText,
    required int? latencyMs,
    required bool googleOk,
    required String googleDetail,
    String Function()? googleDetailBuilder,
  }) {
    final lines = LineSplitter.split(traceText);
    final map = <String, String>{};
    for (final line in lines) {
      final idx = line.indexOf('=');
      if (idx > 0) {
        final k = line.substring(0, idx).trim();
        final v = line.substring(idx + 1).trim();
        map[k] = v;
      }
    }

    final warpVal = map['warp']?.toLowerCase() ?? 'off';
    final isWarp = warpVal == 'on' || warpVal == 'plus';
    final ipVal = map['ip'] ?? '';
    final coloVal = map['colo'] ?? '';
    final locVal = map['loc'] ?? '';

    return WarpStatusReport(
      isSuccess: ipVal.isNotEmpty,
      isWarpActive: isWarp,
      ip: ipVal,
      colo: coloVal,
      loc: locVal,
      warpType: warpVal,
      latencyMs: latencyMs,
      isGoogleAntiRedirect: googleOk,
      googleStatus: googleDetail,
      googleStatusBuilder: googleDetailBuilder,
      testedAt: DateTime.now(),
      rawTrace: traceText,
    );
  }

  factory WarpStatusReport.failure(
    String message, {
    String Function()? messageBuilder,
  }) {
    return WarpStatusReport(
      isSuccess: false,
      isWarpActive: false,
      ip: '',
      colo: '',
      loc: '',
      warpType: 'off',
      isGoogleAntiRedirect: false,
      googleStatus: message,
      googleStatusBuilder: messageBuilder,
      testedAt: DateTime.now(),
    );
  }
}
