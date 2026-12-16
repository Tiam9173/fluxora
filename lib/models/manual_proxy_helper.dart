import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/models/aether_wg_node.dart';
import 'package:fluxora/models/carrier_node.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:yaml/yaml.dart';

/// A subscription source stays distinct from an equally named inline node.
class ProfileNode {
  const ProfileNode(this.config, {this.provider});

  final Map<String, dynamic> config;
  final String? provider;
  String get name => config['name']?.toString() ?? '';
  (String?, String) get key => (provider, name);
  bool get isEditable => provider == null;
}

enum ManualProtocol {
  vmess,
  vless,
  ss,
  ssr,
  trojan,
  trojanGo,
  hysteria,
  hysteria2,
  anytls,
  tuic,
  wireguard,
  amneziaWg,
  snell,
  mieru,
  ssh,
  shadowTls,
  juicity,
  naive,
  socks5,
  http,
  psiphon,
  tor,
  aetherWg,
  direct,
  custom,
}

extension ManualProtocolExt on ManualProtocol {
  bool get isCarrier =>
      this == ManualProtocol.psiphon || this == ManualProtocol.tor;
  bool get isAetherWg => this == ManualProtocol.aetherWg;

  bool get isManagedLocal => isCarrier || isAetherWg;

  /// 内核（mihomo）不实现的协议。
  ///
  /// 这些是 sing-box 才有的类型，写进配置内核会拒绝加载 —— 保留枚举值是为了
  /// 兼容历史上已经存下来的节点，但选择器里不再提供。
  bool get kernelSupported => switch (this) {
    ManualProtocol.trojanGo ||
    ManualProtocol.amneziaWg ||
    ManualProtocol.juicity ||
    ManualProtocol.naive => false,
    _ => true,
  };

  String get displayName => switch (this) {
    ManualProtocol.vmess => 'VMess',
    ManualProtocol.vless => 'VLESS',
    ManualProtocol.ss => 'Shadowsocks',
    ManualProtocol.ssr => 'ShadowsocksR',
    ManualProtocol.trojan => 'Trojan',
    ManualProtocol.trojanGo => 'Trojan Go',
    ManualProtocol.hysteria => 'Hysteria',
    ManualProtocol.hysteria2 => 'Hysteria 2',
    ManualProtocol.anytls => 'AnyTLS',
    ManualProtocol.tuic => 'TUIC',
    ManualProtocol.wireguard => 'WireGuard',
    ManualProtocol.amneziaWg => 'AmneziaWG 2/3',
    ManualProtocol.snell => 'Snell',
    ManualProtocol.mieru => 'Mieru',
    ManualProtocol.ssh => 'SSH',
    ManualProtocol.shadowTls => 'ShadowTLS',
    ManualProtocol.juicity => 'Juicity',
    ManualProtocol.naive => 'Naïve (NaiveProxy)',
    ManualProtocol.socks5 => 'SOCKS5',
    ManualProtocol.http => 'HTTP(S)',
    ManualProtocol.psiphon => 'Psiphon',
    ManualProtocol.tor => 'Tor',
    ManualProtocol.aetherWg => 'Aether / WireGuard',
    ManualProtocol.direct => appLocalizations.direct,
    ManualProtocol.custom => appLocalizations.custom,
  };

  String get typeKey => switch (this) {
    ManualProtocol.vmess => 'vmess',
    ManualProtocol.vless => 'vless',
    ManualProtocol.ss => 'ss',
    ManualProtocol.ssr => 'ssr',
    ManualProtocol.trojan => 'trojan',
    ManualProtocol.trojanGo => 'trojan',
    ManualProtocol.hysteria => 'hysteria',
    ManualProtocol.hysteria2 => 'hysteria2',
    ManualProtocol.tuic => 'tuic',
    ManualProtocol.wireguard => 'wireguard',
    ManualProtocol.amneziaWg => 'wireguard',
    ManualProtocol.snell => 'snell',
    ManualProtocol.mieru => 'mieru',
    ManualProtocol.ssh => 'ssh',
    ManualProtocol.shadowTls => 'shadow-tls',
    ManualProtocol.juicity => 'juicity',
    ManualProtocol.naive => 'http',
    ManualProtocol.socks5 => 'socks5',
    ManualProtocol.http => 'http',
    ManualProtocol.psiphon => 'psiphon',
    ManualProtocol.tor => 'tor',
    ManualProtocol.aetherWg => AetherWgNode.type,
    ManualProtocol.direct => 'direct',
    ManualProtocol.anytls => 'anytls',
    ManualProtocol.custom => 'custom',
  };

  Color get badgeColor => switch (this) {
    ManualProtocol.vmess => Colors.deepPurple,
    ManualProtocol.vless => Colors.blue,
    ManualProtocol.ss => Colors.teal,
    ManualProtocol.ssr => Colors.cyan,
    ManualProtocol.trojan => Colors.orange,
    ManualProtocol.trojanGo => Colors.deepOrange,
    ManualProtocol.hysteria => Colors.pink,
    ManualProtocol.hysteria2 => Colors.red,
    ManualProtocol.tuic => Colors.amber.shade800,
    ManualProtocol.wireguard => Colors.green,
    ManualProtocol.amneziaWg => Colors.lightGreen.shade800,
    ManualProtocol.snell => Colors.indigo,
    ManualProtocol.mieru => Colors.teal,
    ManualProtocol.ssh => Colors.brown,
    ManualProtocol.shadowTls => Colors.purple,
    ManualProtocol.juicity => Colors.lime.shade900,
    ManualProtocol.naive => Colors.blueGrey,
    ManualProtocol.socks5 => Colors.blueGrey.shade600,
    ManualProtocol.http => Colors.grey.shade700,
    ManualProtocol.psiphon => Colors.red.shade700,
    ManualProtocol.tor => Colors.deepPurple.shade400,
    ManualProtocol.aetherWg => Colors.green.shade700,
    ManualProtocol.direct => Colors.green.shade700,
    ManualProtocol.anytls => Colors.teal.shade400,
    ManualProtocol.custom => Colors.grey.shade600,
  };
}

class ManualProxyHelper {
  /// Base64 decoding with padding and URL-safe normalization
  static String safeBase64Decode(String input) {
    String normalized = input.trim().replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return utf8.decode(base64Decode(normalized));
  }

  /// Safe Base64 encoding
  static String safeBase64Encode(String input) {
    return base64Encode(utf8.encode(input));
  }

  /// Parse a single proxy share link or snippet into a Clash.Meta proxy dictionary.
  static Map<String, dynamic>? parseShareLink(String link) {
    final raw = link.trim();
    if (raw.isEmpty) return null;

    // 内核（mihomo）没有这些协议，导入进来只会生成一个加载失败的配置。
    // 与其让它静默失败，不如在这里就拒掉。
    const unsupported = [
      'trojan-go://',
      'awg://',
      'amnezia://',
      'amneziawg://',
      'juicity://',
      'naive+https://',
      'naive://',
    ];
    if (unsupported.any(raw.startsWith)) return null;

    try {
      if (raw.startsWith('vmess://')) {
        return _parseVMess(raw);
      } else if (raw.startsWith('vless://')) {
        return _parseVLESS(raw);
      } else if (raw.startsWith('ss://')) {
        return _parseSS(raw);
      } else if (raw.startsWith('ssr://')) {
        return _parseSSR(raw);
      } else if (raw.startsWith('trojan://')) {
        return _parseTrojan(raw);
      } else if (raw.startsWith('hysteria2://') || raw.startsWith('hy2://')) {
        return _parseHysteria2(raw);
      } else if (raw.startsWith('hysteria://')) {
        return _parseHysteria(raw);
      } else if (raw.startsWith('tuic://')) {
        return _parseTUIC(raw);
      } else if (raw.startsWith('wireguard://')) {
        return _parseWireGuard(raw);
      } else if (raw.startsWith('snell://')) {
        return _parseSnell(raw);
      } else if (raw.startsWith('mierus://')) {
        return _parseMieru(raw);
      } else if (raw.startsWith('ssh://')) {
        return _parseSSH(raw);
      } else if (raw.startsWith('shadow-tls://') ||
          raw.startsWith('shadowtls://')) {
        return _parseShadowTLS(raw);
      } else if (raw.startsWith('anytls://')) {
        return _parseAnyTls(raw);
      } else if (raw.startsWith('socks5://') ||
          raw.startsWith('socks://') ||
          raw.startsWith('socks4://')) {
        return _parseSocks5(raw);
      } else if (raw.startsWith('http://') || raw.startsWith('https://')) {
        return _parseHttp(raw);
      } else if (raw.startsWith('direct://')) {
        return _parseDirect(raw);
      } else if (CarrierNode.isLink(raw)) {
        return CarrierNode.fromLink(raw);
      } else if (raw.startsWith('{') || raw.contains('type:')) {
        return _parseRawYamlOrJson(raw);
      }
    } catch (e) {
      commonPrint.log(
        'ManualProxyHelper: Failed to parse link (${e.runtimeType})',
      );
    }
    return null;
  }

  /// Parse multiple links or YAML/JSON snippets (newline or whitespace delimited)
  static List<Map<String, dynamic>> parseMultipleLinks(
    String text, {
    VoidCallback? onInvalidCarrier,
    VoidCallback? onInvalidAether,
  }) {
    final results = <Map<String, dynamic>>[];
    final trimmed = text.trim();
    if (trimmed.isEmpty) return results;

    // Parse structured input as a whole before splitting share-link lines.
    if (trimmed.startsWith('{') ||
        trimmed.contains('proxies:') ||
        trimmed.contains('type:')) {
      try {
        dynamic yaml;
        if (trimmed.startsWith('{')) {
          try {
            yaml = jsonDecode(trimmed);
          } on FormatException {
            // Flow-style YAML also starts with a brace.
            yaml = loadYaml(trimmed);
          }
        } else {
          yaml = loadYaml(trimmed);
        }
        if (yaml is Map && yaml['proxies'] is List) {
          for (final p in yaml['proxies']) {
            if (p is Map && AetherWgNode.isType(p['type'])) {
              final imported = AetherWgNode.fromImport(p);
              if (imported == null) {
                onInvalidAether?.call();
                return [];
              }
              results.add(imported);
              continue;
            }
            if (p is Map &&
                CarrierNode.isType(p['type']) &&
                !CarrierNode.valid(p)) {
              onInvalidCarrier?.call();
              return [];
            }
            if (p is Map && p['name'] != null && p['type'] != null) {
              results.add(deepConvertYamlMap(p));
            }
          }
          if (results.isNotEmpty) return results;
        }
        if (yaml is Map && yaml['name'] != null && yaml['type'] != null) {
          if (AetherWgNode.isType(yaml['type'])) {
            final imported = AetherWgNode.fromImport(yaml);
            if (imported == null) {
              onInvalidAether?.call();
              return [];
            }
            return [imported];
          }
          if (CarrierNode.isType(yaml['type']) && !CarrierNode.valid(yaml)) {
            onInvalidCarrier?.call();
            return [];
          }
          return [deepConvertYamlMap(yaml)];
        }
      } catch (_) {}
    }

    final lines = trimmed.split(RegExp(r'[\r\n]+'));
    for (final line in lines) {
      final lineTrimmed = line.trim();
      if (lineTrimmed.isEmpty) continue;
      final parsed = parseShareLink(lineTrimmed);
      if (parsed == null && CarrierNode.isLink(lineTrimmed)) {
        onInvalidCarrier?.call();
        return [];
      }
      if (parsed != null && parsed['name'] != null) {
        results.add(parsed);
      }
    }
    return results;
  }

  static bool _allowsInsecure(Map query) =>
      ['insecure', 'allowInsecure', 'skip-cert-verify'].any(
        (key) =>
            query[key] == true ||
            query[key]?.toString() == '1' ||
            query[key]?.toString().toLowerCase() == 'true',
      );

  // --- Parser Implementations ---

  static Map<String, dynamic>? _parseVMess(String uri) {
    final b64Part = uri.substring('vmess://'.length).trim();
    final jsonStr = safeBase64Decode(b64Part);
    final json = jsonDecode(jsonStr);
    if (json is! Map) return null;

    final name = (json['ps']?.toString().trim().isNotEmpty == true)
        ? json['ps'].toString().trim()
        : 'VMess_${json['add']}_${json['port']}';
    final server = json['add']?.toString().trim() ?? '';
    final port = int.tryParse(json['port']?.toString() ?? '443') ?? 443;
    final uuid = json['id']?.toString().trim() ?? '';
    final alterId = int.tryParse(json['aid']?.toString() ?? '0') ?? 0;
    final cipher = json['scy']?.toString().trim();
    final net = json['net']?.toString().trim().toLowerCase() ?? 'tcp';
    final tlsStr = json['tls']?.toString().trim().toLowerCase();
    final isTls = tlsStr == 'tls' || tlsStr == '1' || tlsStr == 'true';
    final sni = json['sni']?.toString().trim();
    final host = json['host']?.toString().trim();
    final path = json['path']?.toString().trim();

    final map = <String, dynamic>{
      'name': name,
      'type': 'vmess',
      'server': server,
      'port': port,
      'uuid': uuid,
      'alterId': alterId,
      'cipher': (cipher != null && cipher.isNotEmpty) ? cipher : 'auto',
      'udp': true,
    };

    if (isTls) {
      map['tls'] = true;
      map['skip-cert-verify'] = _allowsInsecure(json);
      if (sni != null && sni.isNotEmpty) {
        map['servername'] = sni;
      } else if (host != null && host.isNotEmpty) {
        map['servername'] = host;
      }
    }

    if (net == 'ws') {
      map['network'] = 'ws';
      final wsOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) wsOpts['path'] = path;
      if (host != null && host.isNotEmpty) {
        wsOpts['headers'] = {'Host': host};
      }
      map['ws-opts'] = wsOpts;
    } else if (net == 'grpc') {
      map['network'] = 'grpc';
      final grpcOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        grpcOpts['grpc-service-name'] = path;
      }
      map['grpc-opts'] = grpcOpts;
    } else if (net == 'h2') {
      map['network'] = 'h2';
      final h2Opts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) h2Opts['path'] = path;
      if (host != null && host.isNotEmpty) h2Opts['host'] = [host];
      map['h2-opts'] = h2Opts;
    } else if (net == 'httpupgrade') {
      map['network'] = 'httpupgrade';
      final huOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) huOpts['path'] = path;
      if (host != null && host.isNotEmpty) {
        huOpts['headers'] = {'Host': host};
      }
      map['httpupgrade-opts'] = huOpts;
    }

    return map;
  }

  static Map<String, dynamic>? _parseVLESS(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final uuid = parsedUri.userInfo;
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'VLESS_${server}_$port';
    final query = parsedUri.queryParameters;

    final net = query['type']?.toLowerCase() ?? 'tcp';
    final security = query['security']?.toLowerCase() ?? 'none';
    final flow = query['flow'];
    final encryption = query['encryption'];
    final sni = query['sni'];
    final host = query['host'];
    final path = query['path'];
    final pbk = query['pbk'];
    final sid = query['sid'];
    final fp = query['fp'];

    final map = <String, dynamic>{
      'name': name,
      'type': 'vless',
      'server': server,
      'port': port,
      'uuid': uuid,
      'udp': true,
    };

    if (flow != null && flow.isNotEmpty) {
      map['flow'] = flow;
    }
    if (encryption != null && encryption.isNotEmpty && encryption != 'none') {
      map['encryption'] = encryption;
    }

    final isXHttp = net == 'xhttp' || net == 'splithttp';
    if (security == 'tls') {
      map['tls'] = true;
      if (_allowsInsecure(query)) map['skip-cert-verify'] = true;
      if (sni != null && sni.isNotEmpty) {
        map['servername'] = sni;
      }
    } else if (security == 'reality') {
      map['tls'] = true;
      if (_allowsInsecure(query)) map['skip-cert-verify'] = true;
      if (sni != null && sni.isNotEmpty) {
        map['servername'] = sni;
      }
      final realityOpts = <String, dynamic>{};
      if (pbk != null && pbk.isNotEmpty) realityOpts['public-key'] = pbk;
      if (sid != null && sid.isNotEmpty) realityOpts['short-id'] = sid;
      map['reality-opts'] = realityOpts;
      if (fp != null && fp.isNotEmpty) {
        map['client-fingerprint'] = fp;
      }
    }

    if (isXHttp) {
      final mode = query['mode'];
      final alpn = query['alpn'];
      final extra = query['extra'];
      Object? padding = query['xPaddingBytes'] ?? query['x-padding-bytes'];
      if (padding == null && extra != null && extra.isNotEmpty) {
        final options = jsonDecode(extra);
        if (options is Map) padding = options['xPaddingBytes'];
      }
      map['network'] = 'xhttp';
      map['xhttp-opts'] = {
        if (path != null && path.isNotEmpty) 'path': path,
        if (host != null && host.isNotEmpty) 'host': host,
        if (mode != null && mode.isNotEmpty) 'mode': mode,
        if (padding is String && padding.isNotEmpty) 'x-padding-bytes': padding,
      };
      if (alpn != null && alpn.isNotEmpty) map['alpn'] = alpn.split(',');
      if (fp != null && fp.isNotEmpty) map['client-fingerprint'] = fp;
    } else if (net == 'ws') {
      map['network'] = 'ws';
      final wsOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        wsOpts['path'] = Uri.decodeComponent(path);
      }
      if (host != null && host.isNotEmpty) {
        wsOpts['headers'] = {'Host': host};
      }
      map['ws-opts'] = wsOpts;
    } else if (net == 'grpc') {
      map['network'] = 'grpc';
      final grpcOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        grpcOpts['grpc-service-name'] = Uri.decodeComponent(path);
      }
      map['grpc-opts'] = grpcOpts;
    } else if (net == 'httpupgrade') {
      map['network'] = 'httpupgrade';
      final huOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        huOpts['path'] = Uri.decodeComponent(path);
      }
      if (host != null && host.isNotEmpty) {
        huOpts['headers'] = {'Host': host};
      }
      map['httpupgrade-opts'] = huOpts;
    }

    return map;
  }

  static Map<String, dynamic>? _parseSS(String rawUri) {
    var uriStr = rawUri.replaceFirst('ss://', '');
    String name = '';
    final fragmentIndex = uriStr.indexOf('#');
    if (fragmentIndex >= 0) {
      name = Uri.decodeComponent(uriStr.substring(fragmentIndex + 1));
      uriStr = uriStr.substring(0, fragmentIndex);
    }

    final authority = uriStr.split('?').first;
    final atIndex = authority.lastIndexOf('@');
    String credentials;
    String hostPart;
    bool encodedCredentials = false;
    if (atIndex >= 0) {
      final userPart = authority.substring(0, atIndex);
      encodedCredentials = userPart.contains(':');
      credentials = encodedCredentials ? userPart : safeBase64Decode(userPart);
      hostPart = authority.substring(atIndex + 1);
    } else {
      final decoded = safeBase64Decode(authority);
      final decodedAt = decoded.lastIndexOf('@');
      if (decodedAt < 0) return null;
      credentials = decoded.substring(0, decodedAt);
      hostPart = decoded.substring(decodedAt + 1);
    }
    final separator = credentials.indexOf(':');
    if (separator < 0) return null;
    final rawMethod = credentials.substring(0, separator);
    final rawPassword = credentials.substring(separator + 1);
    final method = encodedCredentials
        ? Uri.decodeComponent(rawMethod)
        : rawMethod;
    final password = encodedCredentials
        ? Uri.decodeComponent(rawPassword)
        : rawPassword;
    final hostUri = Uri.parse('ss://$hostPart');
    final server = hostUri.host;
    final port = hostUri.hasPort ? hostUri.port : 8388;
    if (server.isEmpty) return null;
    if (name.isEmpty) name = 'SS_${server}_$port';

    return <String, dynamic>{
      'name': name,
      'type': 'ss',
      'server': server,
      'port': port,
      'cipher': method.isNotEmpty ? method : 'aes-256-gcm',
      'password': password,
      'udp': true,
    };
  }

  static Map<String, dynamic>? _parseSSR(String rawUri) {
    final b64 = rawUri.substring('ssr://'.length).trim();
    final decoded = safeBase64Decode(b64);
    final slashParts = decoded.split('/?');
    final mainParts = slashParts[0].split(':');
    if (mainParts.length < 6) return null;

    // The host may be an IPv6 literal; only the last five fields are fixed.
    final offset = mainParts.length - 5;
    final server = mainParts.take(offset).join(':');
    final port = int.tryParse(mainParts[offset]) ?? 8388;
    final protocol = mainParts[offset + 1];
    final method = mainParts[offset + 2];
    final obfs = mainParts[offset + 3];
    final password = safeBase64Decode(mainParts[offset + 4]);

    String name = 'SSR_${server}_$port';
    String obfsParam = '';
    String protoParam = '';

    if (slashParts.length > 1) {
      final params = Uri.splitQueryString(slashParts[1]);
      if (params['remarks'] != null) {
        try {
          name = safeBase64Decode(params['remarks']!);
        } catch (_) {}
      }
      if (params['obfsparam'] != null) {
        try {
          obfsParam = safeBase64Decode(params['obfsparam']!);
        } catch (_) {}
      }
      if (params['protoparam'] != null) {
        try {
          protoParam = safeBase64Decode(params['protoparam']!);
        } catch (_) {}
      }
    }

    return <String, dynamic>{
      'name': name,
      'type': 'ssr',
      'server': server,
      'port': port,
      'cipher': method,
      'password': password,
      'protocol': protocol,
      'obfs': obfs,
      if (obfsParam.isNotEmpty) 'obfs-param': obfsParam,
      if (protoParam.isNotEmpty) 'protocol-param': protoParam,
      'udp': true,
    };
  }

  static Map<String, dynamic>? _parseTrojan(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final password = Uri.decodeComponent(parsedUri.userInfo);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'Trojan_${server}_$port';
    final query = parsedUri.queryParameters;

    final sni = query['sni'] ?? query['peer'];
    final net = query['type']?.toLowerCase() ?? 'tcp';
    final path = query['path'];
    final host = query['host'];

    final map = <String, dynamic>{
      'name': name,
      'type': 'trojan',
      'server': server,
      'port': port,
      'password': password,
      'udp': true,
      'skip-cert-verify': _allowsInsecure(query),
    };

    if (sni != null && sni.isNotEmpty) {
      map['sni'] = sni;
    }

    if (net == 'ws') {
      map['network'] = 'ws';
      final wsOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        wsOpts['path'] = Uri.decodeComponent(path);
      }
      if (host != null && host.isNotEmpty) {
        wsOpts['headers'] = {'Host': host};
      }
      map['ws-opts'] = wsOpts;
    } else if (net == 'grpc') {
      map['network'] = 'grpc';
      final grpcOpts = <String, dynamic>{};
      if (path != null && path.isNotEmpty) {
        grpcOpts['grpc-service-name'] = path;
      }
      map['grpc-opts'] = grpcOpts;
    }

    return map;
  }

  static Map<String, dynamic>? _parseHysteria(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'Hysteria_${server}_$port';
    final query = parsedUri.queryParameters;

    final auth = parsedUri.userInfo.isNotEmpty
        ? Uri.decodeComponent(parsedUri.userInfo)
        : (query['auth'] ?? query['auth_str'] ?? '');
    final up = query['up'] ?? '30 Mbps';
    final down = query['down'] ?? '100 Mbps';
    final sni = query['sni'] ?? query['peer'];
    final obfs = query['obfs'];
    final alpn = query['alpn'];
    final protocol = query['protocol'] ?? 'udp';

    return <String, dynamic>{
      'name': name,
      'type': 'hysteria',
      'server': server,
      'port': port,
      'auth_str': auth,
      'up': up.contains('bps') ? up : '$up Mbps',
      'down': down.contains('bps') ? down : '$down Mbps',
      if (sni != null && sni.isNotEmpty) 'sni': sni,
      if (obfs != null && obfs.isNotEmpty) 'obfs': obfs,
      if (alpn != null && alpn.isNotEmpty) 'alpn': alpn.split(','),
      'protocol': protocol,
      'skip-cert-verify': _allowsInsecure(query),
    };
  }

  static Map<String, dynamic>? _parseHysteria2(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final password = Uri.decodeComponent(parsedUri.userInfo);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'Hysteria2_${server}_$port';
    final query = parsedUri.queryParameters;

    final sni = query['sni'];
    final obfs = query['obfs'];
    final obfsPassword = query['obfs-password'];

    final map = <String, dynamic>{
      'name': name,
      'type': 'hysteria2',
      'server': server,
      'port': port,
      'password': password,
      'skip-cert-verify': _allowsInsecure(query),
    };

    if (sni != null && sni.isNotEmpty) {
      map['sni'] = sni;
    }
    if (obfs != null && obfs.isNotEmpty) {
      map['obfs'] = obfs;
      if (obfsPassword != null && obfsPassword.isNotEmpty) {
        map['obfs-password'] = obfsPassword;
      }
    }

    return map;
  }

  static Map<String, dynamic>? _parseTUIC(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final userInfo = parsedUri.userInfo;
    String uuid = '';
    String password = '';
    if (userInfo.contains(':')) {
      final colon = userInfo.indexOf(':');
      uuid = Uri.decodeComponent(userInfo.substring(0, colon));
      password = Uri.decodeComponent(userInfo.substring(colon + 1));
    } else {
      uuid = userInfo;
    }
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 8443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'TUIC_${server}_$port';
    final query = parsedUri.queryParameters;

    final sni = query['sni'];
    final alpn = query['alpn'];
    final cc = query['congestion_control'] ?? 'bbr';
    final udpRelay = query['udp_relay_mode'] ?? 'native';

    final map = <String, dynamic>{
      'name': name,
      'type': 'tuic',
      'server': server,
      'port': port,
      'uuid': uuid,
      'password': password,
      'congestion-controller': cc,
      'udp-relay-mode': udpRelay,
      'reduce-rtt': true,
      'skip-cert-verify': _allowsInsecure(query),
    };

    if (sni != null && sni.isNotEmpty) map['sni'] = sni;
    if (alpn != null && alpn.isNotEmpty) {
      map['alpn'] = alpn.split(',');
    }

    return map;
  }

  static Map<String, dynamic>? _parseWireGuard(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final privateKey = Uri.decodeComponent(parsedUri.userInfo);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 51820;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'WireGuard_${server}_$port';
    final query = parsedUri.queryParameters;

    final publicKey = query['public_key'] ?? query['public-key'] ?? '';
    final ip = query['ip'] ?? '10.0.0.2';
    final presharedKey = query['preshared_key'] ?? query['preshared-key'];
    final reservedStr = query['reserved'];

    final map = <String, dynamic>{
      'name': name,
      'type': 'wireguard',
      'server': server,
      'port': port,
      'ip': ip,
      'public-key': publicKey,
      'private-key': privateKey,
      'udp': true,
      'remote-dns-resolve': true,
    };

    if (presharedKey != null && presharedKey.isNotEmpty) {
      map['preshared-key'] = presharedKey;
    }
    if (reservedStr != null && reservedStr.isNotEmpty) {
      final parts = reservedStr
          .split(',')
          .map((e) => int.tryParse(e.trim()) ?? 0)
          .toList();
      map['reserved'] = parts;
    }

    return map;
  }

  static Map<String, dynamic>? _parseSnell(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'Snell_${server}_$port';
    final query = parsedUri.queryParameters;

    final psk = parsedUri.userInfo.isNotEmpty
        ? Uri.decodeComponent(parsedUri.userInfo)
        : (query['psk'] ?? '');
    final version = int.tryParse(query['version'] ?? '4');
    final mode = query['mode'];
    final obfsMode = query['obfs'] ?? (version == 6 ? null : mode);
    final obfsHost = query['host'];
    if (server.isEmpty ||
        psk.isEmpty ||
        port < 1 ||
        port > 65535 ||
        version == null ||
        version < 1 ||
        version > 6 ||
        (version < 3 && query['udp'] == 'true')) {
      return null;
    }
    if (version == 6) {
      final length = utf8.encode(psk).length;
      if (length < 12 ||
          length > 255 ||
          obfsMode == 'http' ||
          obfsMode == 'tls' ||
          (mode != null &&
              !const {
                '',
                'default',
                'unshaped',
                'unsafe-raw',
              }.contains(mode))) {
        return null;
      }
    }

    final map = <String, dynamic>{
      'name': name,
      'type': 'snell',
      'server': server,
      'port': port,
      'psk': psk,
      'version': version,
      if (version == 6 && mode != null && mode.isNotEmpty) 'mode': mode,
      if (query['udp'] == 'true' || query['udp'] == 'false')
        'udp': query['udp'] == 'true',
      if (query['reuse'] == 'true' || query['reuse'] == 'false')
        'reuse': query['reuse'] == 'true',
    };

    if (obfsMode != null && !const {'', 'off', 'none'}.contains(obfsMode)) {
      map['obfs-opts'] = {
        'mode': obfsMode,
        if (obfsHost != null && obfsHost.isNotEmpty) 'host': obfsHost,
      };
    }
    return map;
  }

  static Map<String, dynamic>? _parseMieru(String raw) {
    final uri = Uri.parse(raw);
    final credentials = uri.userInfo.indexOf(':');
    final ports = uri.queryParametersAll['port'];
    final protocols = uri.queryParametersAll['protocol'];
    if (uri.host.isEmpty ||
        credentials <= 0 ||
        ports?.length != 1 ||
        protocols?.length != 1) {
      return null;
    }
    final query = uri.queryParameters;
    final transport = protocols!.single.toUpperCase();
    final port = ports!.single;
    final name = query['profile'];
    final password = Uri.decodeComponent(
      uri.userInfo.substring(credentials + 1),
    );
    if (name == null ||
        name.isEmpty ||
        password.isEmpty ||
        !validMieruPort(port) ||
        (transport != 'TCP' && transport != 'UDP')) {
      return null;
    }
    return {
      'name': name,
      'type': 'mieru',
      'server': uri.host,
      if (port.contains('-')) 'port-range': port else 'port': int.parse(port),
      'transport': transport,
      'username': Uri.decodeComponent(uri.userInfo.substring(0, credentials)),
      'password': password,
      'udp': query['udp'] != 'false',
      for (final key in ['multiplexing', 'handshake-mode', 'traffic-pattern'])
        if (query[key] case final String value) key: value,
    };
  }

  static bool validMieruPort(String value) {
    final ports = value.split('-').map(int.tryParse).toList();
    return ports.length <= 2 &&
        ports.every((port) => port != null && port >= 1 && port <= 65535) &&
        ports.first! <= ports.last!;
  }

  static Map<String, dynamic>? _parseSSH(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 22;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'SSH_${server}_$port';
    final userInfo = parsedUri.userInfo;

    String user = 'root';
    String password = '';
    final separator = userInfo.indexOf(':');
    if (separator >= 0) {
      user = Uri.decodeComponent(userInfo.substring(0, separator));
      password = Uri.decodeComponent(userInfo.substring(separator + 1));
    } else if (userInfo.isNotEmpty) {
      user = Uri.decodeComponent(userInfo);
    }

    return <String, dynamic>{
      'name': name,
      'type': 'ssh',
      'server': server,
      'port': port,
      'username': user,
      if (password.isNotEmpty) 'password': password,
    };
  }

  static Map<String, dynamic>? _parseShadowTLS(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 443;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'ShadowTLS_${server}_$port';
    final query = parsedUri.queryParameters;

    final password = parsedUri.userInfo.isNotEmpty
        ? Uri.decodeComponent(parsedUri.userInfo)
        : (query['password'] ?? '');
    final sni = query['sni'] ?? query['host'] ?? '';
    final version = int.tryParse(query['version'] ?? '3') ?? 3;

    return <String, dynamic>{
      'name': name,
      'type': 'shadow-tls',
      'server': server,
      'port': port,
      'password': password,
      'sni': sni,
      'version': version,
    };
  }

  static Map<String, dynamic>? _parseAnyTls(String rawUri) {
    final uri = Uri.tryParse(rawUri);
    if (uri == null || uri.host.isEmpty) return null;
    final query = uri.queryParameters;
    final result = <String, dynamic>{
      'name': uri.fragment.isEmpty
          ? 'AnyTLS'
          : Uri.decodeComponent(uri.fragment),
      'type': 'anytls',
      'server': uri.host,
      'port': uri.hasPort ? uri.port : 443,
      'password': Uri.decodeComponent(uri.userInfo),
      'udp': true,
    };
    final sni = query['sni'] ?? query['peer'];
    if (sni != null && sni.isNotEmpty) result['sni'] = sni;
    if (_allowsInsecure(query)) {
      result['skip-cert-verify'] = true;
    }
    return result;
  }

  static Map<String, dynamic>? _parseSocks5(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final server = parsedUri.host;
    final port = parsedUri.hasPort ? parsedUri.port : 1080;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'SOCKS5_${server}_$port';
    final userInfo = parsedUri.userInfo;

    final map = <String, dynamic>{
      'name': name,
      'type': 'socks5',
      'server': server,
      'port': port,
    };

    if (userInfo.isNotEmpty) {
      if (userInfo.contains(':')) {
        final colon = userInfo.indexOf(':');
        map['username'] = Uri.decodeComponent(userInfo.substring(0, colon));
        map['password'] = Uri.decodeComponent(userInfo.substring(colon + 1));
      } else {
        map['username'] = Uri.decodeComponent(userInfo);
      }
    }

    return map;
  }

  static Map<String, dynamic>? _parseHttp(String rawUri) {
    final parsedUri = Uri.parse(rawUri);
    final isHttps = rawUri.startsWith('https://');
    final server = parsedUri.host;
    final port = parsedUri.port == 0 ? (isHttps ? 443 : 80) : parsedUri.port;
    final name = parsedUri.fragment.isNotEmpty
        ? Uri.decodeComponent(parsedUri.fragment)
        : 'HTTP_${server}_$port';
    final userInfo = parsedUri.userInfo;

    final map = <String, dynamic>{
      'name': name,
      'type': 'http',
      'server': server,
      'port': port,
      if (isHttps) 'tls': true,
    };

    if (userInfo.isNotEmpty) {
      if (userInfo.contains(':')) {
        final colon = userInfo.indexOf(':');
        map['username'] = Uri.decodeComponent(userInfo.substring(0, colon));
        map['password'] = Uri.decodeComponent(userInfo.substring(colon + 1));
      } else {
        map['username'] = Uri.decodeComponent(userInfo);
      }
    }

    return map;
  }

  static Map<String, dynamic>? _parseDirect(String rawUri) {
    final parsed = Uri.parse(rawUri);
    final name = parsed.fragment.isNotEmpty
        ? Uri.decodeComponent(parsed.fragment)
        : 'DIRECT_NODE';
    return <String, dynamic>{'name': name, 'type': 'direct'};
  }

  static Map<String, dynamic>? _parseRawYamlOrJson(String raw) {
    try {
      final loaded = loadYaml(raw);
      if (loaded is Map) {
        final map = deepConvertYamlMap(loaded);
        if (map.containsKey('type') && map.containsKey('name')) {
          if (AetherWgNode.isType(map['type'])) {
            return AetherWgNode.fromImport(map);
          }
          if (CarrierNode.isType(map['type']) && !CarrierNode.valid(map)) {
            return null;
          }
          return map;
        }
      }
    } catch (_) {}
    return null;
  }

  // --- Profile YAML Helpers ---

  /// Reads source nodes without applying scripts or changing the running Core.
  static Future<List<Map<String, dynamic>>> getProfileProxies(
    Profile profile,
  ) async =>
      (await getProfileNodes(profile)).map((node) => node.config).toList();

  static Future<List<ProfileNode>> getProfileNodes(Profile profile) async {
    final file = await profile.getFile();
    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];
    final config = profile.ageSecretKey?.isNotEmpty == true
        ? await clashCore.getConfig(
            profile.id,
            ageSecretKey: profile.ageSecretKey,
          )
        : await compute(_parseProfileNodeConfig, content);
    final nodes = [
      for (final node
          in (config['proxies'] as List? ?? const []).whereType<Map>())
        ProfileNode(Map<String, dynamic>.from(node)),
    ];
    final providers = (config['proxy-providers'] as Map? ?? const {}).entries
        .toList();
    for (var start = 0; start < providers.length; start += 4) {
      final batch = await Future.wait(
        providers.skip(start).take(4).map((entry) async {
          if (entry.value is! Map) {
            throw FormatException(appLocalizations.uiProviderInvalid);
          }
          final loaded = await ClashCore.readProfileProviderNodes(
            entry.value,
            profile.id,
            preferCache: true,
          );
          return [
            for (final node in loaded)
              ProfileNode(node, provider: entry.key.toString()),
          ];
        }),
        eagerError: true,
      );
      nodes.addAll(batch.expand((nodes) => nodes));
    }
    return nodes;
  }

  /// Appends or updates proxies in a Profile's YAML file.
  static Future<Profile> addOrUpdateProxiesToProfile(
    Profile profile,
    List<Map<String, dynamic>> newProxies,
  ) async {
    final file = await profile.getFile();
    String content = await file.exists() ? await file.readAsString() : '';

    Map<String, dynamic> configMap = {};
    if (content.trim().isNotEmpty) {
      try {
        final loaded = loadYaml(content);
        if (loaded is Map) {
          configMap = deepConvertYamlMap(loaded);
        } else {
          throw const FormatException(
            'Existing profile must be a configuration map',
          );
        }
      } catch (_) {
        throw const FormatException(
          'Existing profile is not valid YAML; no nodes were saved',
        );
      }
    }

    // Ensure proxies list
    final List<dynamic> currentProxies = configMap['proxies'] is List
        ? List<dynamic>.from(configMap['proxies'] as List)
        : <dynamic>[];

    final newNames = <String>[];
    final carriers = <String>{};
    final managedNames = <String>{};
    final incomingAetherIds = <String>{};
    for (final newP in newProxies) {
      final pName = newP['name']?.toString() ?? '';
      if (AetherWgNode.isType(newP['type'])) {
        if (!AetherWgNode.valid(newP)) {
          throw FormatException(appLocalizations.aetherWgInvalid);
        }
        final id = newP[AetherWgNode.idField] as String;
        if (!incomingAetherIds.add(id)) {
          throw FormatException(appLocalizations.aetherWgDuplicateIdentity);
        }
        for (final current in currentProxies.whereType<Map>()) {
          if (current[AetherWgNode.idField] == id && current['name'] != pName) {
            throw FormatException(appLocalizations.aetherWgDuplicateIdentity);
          }
        }
        if (pName.isNotEmpty) managedNames.add(pName);
      }
      if (CarrierNode.isType(newP['type'])) {
        if (!CarrierNode.valid(newP)) {
          throw FormatException(appLocalizations.carrierInvalid);
        }
        carriers.add(pName);
        managedNames.add(pName);
      }
      if (pName.isEmpty) continue;
      newNames.add(pName);
      // A name clash must not redirect existing policies through a carrier.
      currentProxies.removeWhere((item) {
        if (item is! Map || item['name'] != pName) return false;
        if (managedNames.contains(pName) ||
            AetherWgNode.isType(item['type']) ||
            CarrierNode.isType(item['type'])) {
          throw StateError(appLocalizations.uiConfigDuplicateNameMessage);
        }
        return true;
      });
      currentProxies.add(newP);
    }
    configMap['proxies'] = currentProxies;

    // Ensure proxy-groups list has standard groups containing these proxies
    if (configMap['proxy-groups'] is! List ||
        (configMap['proxy-groups'] as List).isEmpty) {
      final hasManagedNodes = managedNames.isNotEmpty;
      configMap['proxy-groups'] = [
        {
          'name': 'PROXY',
          'type': 'select',
          'proxies': [...newNames, if (!hasManagedNodes) 'DIRECT'],
          if (hasManagedNodes) 'empty-fallback': 'REJECT',
        },
      ];
    } else {
      final groups = configMap['proxy-groups'] as List;
      for (final g in groups) {
        if (g is Map &&
            (g['type'] == 'select' ||
                g['type'] == 'url-test' ||
                g['type'] == 'fallback')) {
          if (g['type'] != 'select' &&
              newNames.isNotEmpty &&
              managedNames.containsAll(newNames)) {
            continue;
          }
          final pList = g['proxies'] is List
              ? List<dynamic>.from(g['proxies'] as List)
              : <dynamic>[];
          for (final n in newNames) {
            // An automatic health check would start a local runtime on import.
            if (managedNames.contains(n) && g['type'] != 'select') continue;
            if (!pList.contains(n)) {
              if (managedNames.contains(n)) {
                pList.add(n);
              } else {
                pList.insert(0, n);
              }
            }
          }
          g['proxies'] = pList;
        }
      }
    }

    // Ensure basic rules
    if (configMap['rules'] is! List && configMap['rule'] is! List) {
      configMap['rules'] = ['MATCH,PROXY'];
    }
    ensureDefaultProxyTarget(configMap);
    if (configMap['proxy-providers'] case final Map providers) {
      separateProviderGroupNames(
        configMap['proxy-groups'] as List,
        providers,
        currentProxies.whereType<Map>().map((node) => node['name'].toString()),
      );
    }

    final newYaml = await encodeYamlTask(configMap);
    final updatedProfile = await profile.saveFileWithString(newYaml);
    // Rejected edits must not be replayed by a later subscription refresh.
    await _rememberManual(profile, newProxies);
    return updatedProfile;
  }

  /// Deletes a proxy from a Profile's YAML file by name.
  // ── 手动节点的独立存储 ──────────────────────────────────────────────
  //
  // 手动添加的节点以前直接写进订阅文件，而更新订阅是用下载内容**整体覆盖**
  // 那个文件，于是手动节点会静默消失。这里把它们另存一份，更新后再合并回去。

  static Future<String> _manualStorePath(Profile profile) async {
    final home = await appPath.homeDirPath;
    return '$home/manual_proxies_${profile.id}.json';
  }

  static Future<List<Map<String, dynamic>>> _readManualStore(
    Profile profile,
  ) async {
    try {
      final path = await _manualStorePath(profile);
      final file = File(path);
      if (!await file.exists()) return <Map<String, dynamic>>[];
      final raw = jsonDecode(await file.readAsString());
      if (raw is! List) return <Map<String, dynamic>>[];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static Future<void> _writeManualStore(
    Profile profile,
    List<Map<String, dynamic>> proxies,
  ) async {
    try {
      final path = await _manualStorePath(profile);
      await File(path).writeAsString(jsonEncode(proxies));
    } catch (_) {
      // 存不下来不该影响主流程：节点这次已经写进配置了。
    }
  }

  static Future<void> _rememberManual(
    Profile profile,
    List<Map<String, dynamic>> proxies,
  ) async {
    final store = await _readManualStore(profile);
    for (final proxy in proxies) {
      final name = proxy['name']?.toString() ?? '';
      if (name.isEmpty) continue;
      store.removeWhere((e) => e['name']?.toString() == name);
      store.add(proxy);
    }
    await _writeManualStore(profile, store);
  }

  static Future<void> _forgetManual(Profile profile, Set<String> names) async {
    final store = await _readManualStore(profile);
    final before = store.length;
    store.removeWhere((e) => names.contains(e['name']?.toString()));
    if (store.length != before) await _writeManualStore(profile, store);
  }

  /// Returns true when a profile may still depend on an Aether identity.
  ///
  /// A malformed, encrypted, or provider-backed profile is treated as
  /// indeterminate so deleting a node from another profile cannot retire an
  /// identity that might still be referenced.
  static Future<bool> mayReferenceAetherIdentity(
    Profile profile,
    String id,
  ) async {
    if (profile.ageSecretKey?.isNotEmpty == true) return true;
    try {
      final profileFile = File(await appPath.getProfilePath(profile.id));
      if (await profileFile.exists() &&
          _yamlMayReferenceAetherIdentity(
            await profileFile.readAsString(),
            id,
          )) {
        return true;
      }

      final manualStore = File(await _manualStorePath(profile));
      if (!await manualStore.exists()) return false;
      final raw = jsonDecode(await manualStore.readAsString());
      if (raw is! List) return true;
      for (final value in raw) {
        if (value is! Map) return true;
        if (AetherWgNode.isType(value['type']) &&
            value[AetherWgNode.idField] == id) {
          return true;
        }
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  static bool _yamlMayReferenceAetherIdentity(String raw, String id) {
    try {
      final loaded = loadYaml(raw);
      if (loaded is! Map) return true;
      final config = deepConvertYamlMap(loaded);
      final proxies = config['proxies'];
      if (proxies is List &&
          proxies.any(
            (proxy) =>
                proxy is Map &&
                AetherWgNode.isType(proxy['type']) &&
                proxy[AetherWgNode.idField] == id,
          )) {
        return true;
      }
      final providers = config['proxy-providers'];
      return providers is Map && providers.isNotEmpty;
    } catch (_) {
      return true;
    }
  }

  /// 订阅更新后把手动节点补回去。没有手动节点时是空操作。
  static Future<Profile> restoreManualProxies(Profile profile) async {
    final store = await _readManualStore(profile);
    if (store.isEmpty) return profile;
    return addOrUpdateProxiesToProfile(profile, store);
  }

  static Future<Profile> deleteProxyFromProfile(
    Profile profile,
    String proxyName,
  ) async {
    final result = await deleteProxiesFromProfile(profile, {proxyName});
    return result.profile;
  }

  /// 从 profile 文件里删掉这些节点，并**报告真正删掉了几个**。
  ///
  /// 返回值不能省：下面每一条早退路径（文件不存在、YAML 解析失败、`proxies`
  /// 不是列表）都会把原 profile 原样返回。以前调用方不看这个，删完之后照样弹
  /// 「已删除 N 个」——用户看到的就是"点了没反应，但提示说删了"。
  static Future<({Profile profile, int removed})> deleteProxiesFromProfile(
    Profile profile,
    Set<String> proxyNames,
  ) async {
    if (proxyNames.isEmpty) return (profile: profile, removed: 0);
    final file = await profile.getFile();
    String content = await file.exists() ? await file.readAsString() : '';
    if (content.trim().isEmpty) return (profile: profile, removed: 0);

    Map<String, dynamic> configMap = {};
    try {
      final loaded = loadYaml(content);
      if (loaded is Map) {
        configMap = deepConvertYamlMap(loaded);
      }
    } catch (_) {
      return (profile: profile, removed: 0);
    }

    final carriers = <String>{};
    final removed = removeProxiesFromConfig(
      configMap,
      proxyNames,
      removedCarriers: carriers,
    );

    // 一个都没删掉就别重写文件：写回去是同样的内容，只会让"没反应"更像没反应，
    // 还白白触发一次文件监听。
    if (removed == 0) {
      await _forgetManual(profile, proxyNames);
      return (profile: profile, removed: 0);
    }

    final newYaml = await encodeYamlTask(configMap);
    final updated = await profile.saveFileWithString(newYaml);
    if (carriers.isNotEmpty) {
      final overrides = NodeOverrideStore.instance;
      await overrides.ensureLoaded();
      for (final name in carriers) {
        if (overrides.hasOverride(profile.id, name)) {
          await overrides.clear(profile.id, name);
        }
      }
    }
    await _forgetManual(profile, proxyNames);
    return (profile: updated, removed: removed);
  }

  /// 从一份 config map 里删掉这些节点，返回**真正删掉的数量**。
  ///
  /// 抽成纯函数是为了能脱离文件系统验证：`Profile.getFile()` 依赖 app 的数据
  /// 目录，测试里拿不到，所以这段逻辑以前只能靠人肉点。`proxy-groups` 里对这些
  /// 节点的引用必须一起摘掉，否则 mihomo 会拒绝整份配置（`'xxx' not found`）。
  @visibleForTesting
  static int removeProxiesFromConfig(
    Map<String, dynamic> configMap,
    Set<String> proxyNames, {
    Set<String>? removedCarriers,
  }) {
    if (proxyNames.isEmpty) return 0;
    var removed = 0;
    final deletedCarriers = <String>{};
    if (configMap['proxies'] is List) {
      final list = List<dynamic>.from(configMap['proxies'] as List);
      final before = list.length;
      list.removeWhere((item) {
        if (item is! Map || !proxyNames.contains(item['name']?.toString())) {
          return false;
        }
        if (CarrierNode.isType(item['type']) ||
            AetherWgNode.isType(item['type'])) {
          deletedCarriers.add(item['name'].toString());
        }
        return true;
      });
      removed = before - list.length;
      configMap['proxies'] = list;
    }
    if (removed == 0) return 0;
    removedCarriers?.addAll(deletedCarriers);

    if (configMap['proxy-groups'] is List) {
      for (final g in configMap['proxy-groups']) {
        if (g is Map && g['proxies'] is List) {
          final pList = List<dynamic>.from(g['proxies'] as List);
          final hadCarrier = pList.any(deletedCarriers.contains);
          pList.removeWhere((name) => proxyNames.contains(name?.toString()));
          if (hadCarrier &&
              pList.isEmpty &&
              g['include-all'] != true &&
              g['include-all-proxies'] != true &&
              g['include-all-providers'] != true &&
              !(g['use'] is List && (g['use'] as List).isNotEmpty)) {
            pList.add('REJECT');
          }
          g['proxies'] = pList;
        }
      }
    }
    return removed;
  }

  /// Deep conversion of YamlMap/YamlList to standard Map/List
  static Map<String, dynamic> deepConvertYamlMap(Map yamlMap) {
    final map = <String, dynamic>{};
    for (final key in yamlMap.keys) {
      final value = yamlMap[key];
      map[key.toString()] = _convertYamlValue(value);
    }
    return map;
  }

  static dynamic _convertYamlValue(dynamic value) {
    if (value is Map) {
      return deepConvertYamlMap(value);
    } else if (value is List) {
      return value.map(_convertYamlValue).toList();
    }
    return value;
  }
}

Map<String, dynamic> _parseProfileNodeConfig(String content) {
  try {
    final yaml = loadYaml(content);
    if (yaml is Map) return ManualProxyHelper.deepConvertYamlMap(yaml);
  } catch (_) {
    // YAML parser exceptions include source lines, which may contain credentials.
  }
  throw const FormatException('Existing profile must be a configuration map');
}
