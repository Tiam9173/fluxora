import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/node_cleanup.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';
import 'package:yaml/yaml.dart';

/// A subscription source stays distinct from an equally named inline node.
class ProfileNode {
  const ProfileNode(this.config, {this.provider, this.storedOnly = false});

  final Map<String, dynamic> config;
  final String? provider;
  final bool storedOnly;
  bool get retired => ManualProxyHelper._isRetired(config);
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
  direct,
  custom,
}

extension ManualProtocolExt on ManualProtocol {
  /// 内核（mihomo）不实现的协议。
  ///
  /// 这些是 sing-box 才有的类型，写进配置内核会拒绝加载 —— 保留枚举值是为了
  /// 兼容历史上已经存下来的节点，但选择器里不再提供。
  bool get kernelSupported => switch (this) {
    ManualProtocol.trojanGo ||
    ManualProtocol.amneziaWg ||
    ManualProtocol.juicity ||
    ManualProtocol.shadowTls => false,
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
    ManualProtocol.naive => 'naive',
    ManualProtocol.socks5 => 'socks5',
    ManualProtocol.http => 'http',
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
    ManualProtocol.direct => Colors.green.shade700,
    ManualProtocol.anytls => Colors.teal.shade400,
    ManualProtocol.custom => Colors.grey.shade600,
  };
}

class ManualProxyHelper {
  // Confirmation dialogs, subscription refresh and manual edits share the
  // profile file and its persistent manual-node list.
  static final _editLock = Lock();
  // Retain decoding for existing profiles and share-link round trips. Only
  // reject standalone adapters at the creation boundary, never plugin options.
  static bool unsupportedStandalone(Map proxy) => const {
    'shadow-tls',
    'shadowtls',
    'juicity',
  }.contains(proxy['type']?.toString().trim().toLowerCase());

  static final _unsupportedLinks = RegExp(
    r'^\s*(?:shadow-?tls|juicity)://',
    caseSensitive: false,
    multiLine: true,
  );

  static bool containsUnsupportedLinks(String text) =>
      _unsupportedLinks.hasMatch(text);

  static const _removedProxyTypes = {'tor', 'psiphon', 'aether-wg'};
  static bool _isRetired(Map proxy) =>
      _removedProxyTypes.contains(proxy['type']?.toString().toLowerCase()) ||
      unsupportedStandalone(proxy);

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

    // These schemes do not have a supported, lossless importer. In
    // particular, do not reinterpret Naive URLs as ordinary HTTP proxies.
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
  static Future<List<Map<String, dynamic>>> parseMultipleLinksAsync(
    String text,
  ) async {
    // This threshold is UTF-16 code units, not UTF-8 bytes.
    if (!usesImportIsolate(text)) return parseMultipleLinks(text);
    return compute(parseMultipleLinks, text, debugLabel: 'node-import.parse');
  }

  static const importIsolateCodeUnits = 64 * 1024;

  static bool usesImportIsolate(String text) =>
      text.length >= importIsolateCodeUnits;

  /// Keep the full input scan and unsupported-node check with the parser.
  static Future<({List<Map<String, dynamic>> proxies, bool unsupported})>
  prepareImport(String text) async {
    if (!usesImportIsolate(text)) return _prepareImport(text);
    return compute(_prepareImport, text, debugLabel: 'node-import.prepare');
  }

  static ({List<Map<String, dynamic>> proxies, bool unsupported})
  _prepareImport(String text) {
    final proxies = parseMultipleLinks(text);
    return (
      proxies: proxies,
      unsupported:
          containsUnsupportedLinks(text) || proxies.any(unsupportedStandalone),
    );
  }

  static List<Map<String, dynamic>> parseMultipleLinks(String text) {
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
            if (p is Map && p['name'] != null && p['type'] != null) {
              results.add(deepConvertYamlMap(p));
            }
          }
          if (results.isNotEmpty) return results;
        }
        if (yaml is Map && yaml['name'] != null && yaml['type'] != null) {
          return [deepConvertYamlMap(yaml)];
        }
      } catch (_) {}
    }

    final lines = trimmed.split(RegExp(r'[\r\n]+'));
    for (final line in lines) {
      final lineTrimmed = line.trim();
      if (lineTrimmed.isEmpty) continue;
      final parsed = parseShareLink(lineTrimmed);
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
    // SIP002 query options include plugin configuration. This parser does not
    // implement those options, so refusing them is safer than importing a
    // different proxy while silently dropping its transport plugin.
    if (uriStr.contains('?')) return null;

    final authority = uriStr;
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
        // queryParameters has already decoded URI escapes.
        wsOpts['path'] = path;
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

    _addUserInfo(map, userInfo);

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

    _addUserInfo(map, userInfo);

    return map;
  }

  static void _addUserInfo(Map<String, dynamic> map, String userInfo) {
    if (userInfo.isEmpty) return;
    final colon = userInfo.indexOf(':');
    map['username'] = Uri.decodeComponent(
      colon < 0 ? userInfo : userInfo.substring(0, colon),
    );
    if (colon >= 0) {
      map['password'] = Uri.decodeComponent(userInfo.substring(colon + 1));
    }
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

  static Future<List<ProfileNode>> getProfileNodes(
    Profile profile, {
    void Function(Set<String> names)? onReferences,
  }) async {
    final file = await profile.getFile();
    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];
    final Map config;
    if (profile.ageSecretKey?.isNotEmpty == true) {
      config = await clashCore.getConfig(
        profile.id,
        ageSecretKey: profile.ageSecretKey,
      );
      if (onReferences != null) {
        onReferences(await compute(nodeReferences, config));
      }
    } else {
      // Parse rule targets off the UI isolate along with the original YAML.
      final parsed = await compute(_parseProfileNodeConfig, (
        content,
        onReferences != null,
      ));
      config = parsed.$1;
      onReferences?.call(parsed.$2);
    }
    final nodes = [
      for (final node
          in (config['proxies'] as List? ?? const []).whereType<Map>())
        ProfileNode(Map<String, dynamic>.from(node)),
    ];
    // A refresh replaces the subscription YAML. Retired manual nodes remain
    // available for deletion, but never re-enter the running configuration.
    final retired = {
      for (final node in nodes)
        if (node.retired)
          (node.name, node.config['type'].toString().toLowerCase()),
    };
    for (final entry in await _readManualStore(profile)) {
      if (!_isRetired(entry)) continue;
      final name = entry['name']?.toString() ?? '';
      final type = entry['type'].toString().toLowerCase();
      if (name.isNotEmpty && retired.add((name, type))) {
        nodes.add(
          ProfileNode(
            unsupportedStandalone(entry)
                ? {...entry, 'type': type}
                : {'name': name, 'type': type},
            storedOnly: true,
          ),
        );
      }
    }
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
    List<Map<String, dynamic>> newProxies, {
    Future<bool> Function()? stillCurrent,
  }) => _editLock.synchronized(
    () => _mergeProxies(
      profile,
      newProxies,
      remember: true,
      stillCurrent: stillCurrent,
    ),
  );

  static Future<Profile> _mergeProxies(
    Profile profile,
    List<Map<String, dynamic>> newProxies, {
    required bool remember,
    Future<bool> Function()? stillCurrent,
  }) async {
    Future<void> checkCurrent() async {
      if (stillCurrent != null && !await stillCurrent()) {
        throw StateError('Node import is no longer current');
      }
    }

    await checkCurrent();
    if (remember && newProxies.any(unsupportedStandalone)) {
      throw const FormatException('Unsupported standalone proxy type');
    }
    final file = File(await appPath.getProfilePath(profile.id));
    final content = await file.exists() ? await file.readAsString() : '';
    final (configMap, aliases) = await compute(_prepareProfileNodeMerge, (
      content,
      newProxies,
      remember,
    ), debugLabel: 'node-import.merge');
    final newYaml = await encodeYamlTask(configMap);
    await checkCurrent();
    final updatedProfile = await profile.saveFileWithString(
      newYaml,
      beforeWrite: () async {
        if ((await file.exists() ? await file.readAsString() : '') != content) {
          throw StateError(
            appLocalizations.domainConfigSaveFailed(appLocalizations.proxies),
          );
        }
        await checkCurrent();
      },
      beforeReplace: checkCurrent,
    );
    // Rejected edits must not be replayed by a later subscription refresh.
    if (remember) {
      await _rememberManual(profile, newProxies, stillCurrent: stillCurrent);
    }
    await checkCurrent();
    if (aliases.isNotEmpty) {
      await ProfileExtension.withPublicationLock(profile.id, () async {
        await checkCurrent();
        final stored = await _readManualStore(profile);
        for (final node in stored) {
          if (_isRetired(node)) continue;
          if (aliases[node['name']] case final name?) node['name'] = name;
        }
        await writeTextAtomically(
          File(await _manualStorePath(profile)),
          jsonEncode(stored),
          ownerOnly: true,
          beforeReplace: checkCurrent,
        );
      });
    }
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
      return await compute(_decodeManualStore, await file.readAsString());
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  /// Short-lived comparison input, never a provider-node expansion or history.
  static Future<String> readManualStoreForComparison(Profile profile) async {
    final file = File(await _manualStorePath(profile));
    if (!await file.exists()) return '[]';
    const limit = 2 * 1024 * 1024;
    final bytes = await file
        .openRead(0, limit + 1)
        .fold<List<int>>(<int>[], (buffer, chunk) => buffer..addAll(chunk));
    if (bytes.length > limit) {
      throw const FormatException('Manual comparison input exceeds limit');
    }
    return utf8.decode(bytes);
  }

  static Future<void> _writeManualStore(
    Profile profile,
    List<Map<String, dynamic>> proxies,
  ) async {
    try {
      final path = await _manualStorePath(profile);
      await writeTextAtomically(
        File(path),
        await compute(jsonEncode, proxies),
        ownerOnly: true,
      );
    } catch (_) {
      // 存不下来不该影响主流程：节点这次已经写进配置了。
    }
  }

  static Future<void> _rememberManual(
    Profile profile,
    List<Map<String, dynamic>> proxies, {
    Future<bool> Function()? stillCurrent,
  }) async {
    if (stillCurrent != null && !await stillCurrent()) {
      throw StateError('Node import is no longer current');
    }
    final store = await _readManualStore(profile);
    final merged = await compute(_mergeManualNodes, (store, proxies));
    if (stillCurrent != null && !await stillCurrent()) {
      throw StateError('Node import is no longer current');
    }
    await _writeManualStore(profile, merged);
  }

  /// 订阅更新后把手动节点补回去。没有手动节点时是空操作。
  static Future<Profile> restoreManualProxies(
    Profile profile, {
    Future<bool> Function()? stillCurrent,
    void Function(int count)? onRestored,
  }) => _editLock.synchronized(() async {
    final store = await _readManualStore(profile)
      ..removeWhere(_isRetired);
    if (store.isEmpty) {
      onRestored?.call(0);
      return profile;
    }
    final updated = await _mergeProxies(
      profile,
      store,
      remember: false,
      stillCurrent: stillCurrent,
    );
    onRestored?.call(
      store
          .map((node) => node['name'])
          .whereType<String>()
          .where((name) => name.isNotEmpty)
          .toSet()
          .length,
    );
    return updated;
  });

  static Future<int> deleteStoredLegacyNode(
    Profile profile,
    ProfileNode node,
  ) => _editLock.synchronized(() async {
    if (!node.storedOnly || !node.retired || !node.isEditable) return 0;
    final store = await _readManualStore(profile);
    final before = store.length;
    store.removeWhere(
      (entry) =>
          entry['name'] == node.name &&
          entry['type']?.toString().toLowerCase() == node.config['type'],
    );
    if (store.length == before) return 0;
    // This is the only copy. A failed write must not claim success or
    // truncate unrelated, still-supported entries in the same store.
    await writeTextAtomically(
      File(await _manualStorePath(profile)),
      jsonEncode(store),
      ownerOnly: true,
    );
    return before - store.length;
  });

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
    Set<String> proxyNames, {
    String? expectedType,
    Future<bool> Function()? stillCurrent,
  }) => _editLock.synchronized(() async {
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

    final original = configMap['proxies'];
    if (original is! List) return (profile: profile, removed: 0);
    // A refresh can replace a stale row while confirmation is open. A same
    // name with another type is valid, though, and must survive a targeted
    // deletion of the retired node.
    if (expectedType != null &&
        !original.whereType<Map>().any(
          (proxy) =>
              proxyNames.contains(proxy['name']) &&
              proxy['type']?.toString().toLowerCase() ==
                  expectedType.toLowerCase(),
        )) {
      return (profile: profile, removed: 0);
    }
    final storeFile = File(await _manualStorePath(profile));
    final storeBefore = await storeFile.exists()
        ? await storeFile.readAsString()
        : null;
    final removedLegacyNodes = <String>{};
    final removed = removeProxiesFromConfig(
      configMap,
      proxyNames,
      expectedType: expectedType,
      removedLegacyNodes: removedLegacyNodes,
    );

    // 一个都没删掉就别重写文件：写回去是同样的内容，只会让"没反应"更像没反应，
    // 还白白触发一次文件监听。
    if (removed == 0 ||
        (stillCurrent != null && removed != proxyNames.length)) {
      return (profile: profile, removed: 0);
    }

    String? storeAfter;
    if (storeBefore != null) {
      final deleted = {
        for (final proxy in original.whereType<Map>())
          if (proxyNames.contains(proxy['name']) &&
              (expectedType == null ||
                  proxy['type']?.toString().toLowerCase() ==
                      expectedType.toLowerCase()))
            proxy['name']: proxy,
      };
      try {
        final store = jsonDecode(storeBefore);
        if (store is! List) throw const FormatException();
        final before = store.length;
        final seen = <String>{};
        store.removeWhere((entry) {
          if (entry is! Map || entry['name'] is! String) return false;
          final name = entry['name'] as String;
          final source = deleted[name];
          if (source == null) return false;
          if (_isRetired(source) || _isRetired(entry)) {
            return source['type'].toString().toLowerCase() ==
                entry['type'].toString().toLowerCase();
          }
          if (stillCurrent != null &&
              (!seen.add(name) || !nodeConfigEquality.equals(entry, source))) {
            throw StateError(appLocalizations.nodeDeleteNoChange);
          }
          return true;
        });
        if (store.length != before) storeAfter = jsonEncode(store);
      } on FormatException {
        // Keep legacy single-item repair available without touching a damaged store.
        if (stillCurrent != null) return (profile: profile, removed: 0);
      }
    }

    final newYaml = await encodeYamlTask(configMap);
    final remaining = configMap['proxies'] as List;
    final partialRepair =
        removedLegacyNodes.length == removed &&
        remaining.whereType<Map>().any(_isRetired);
    if (partialRepair) {
      // Core rejects retired protocols. Validate the rest of the profile,
      // preserving all references; the stand-ins are never saved or applied.
      final candidate = await encodeYamlTask({
        ...configMap,
        'proxies': [
          for (final proxy in remaining)
            if (proxy is Map && _isRetired(proxy))
              {'name': proxy['name'], 'type': 'reject'}
            else
              proxy,
        ],
      });
      final error = await clashCore.validateConfig(
        candidate,
        ageSecretKey: profile.ageSecretKey,
      );
      if (error.isNotEmpty) throw error;
    }
    final Profile updated;
    var stagedManual = false;
    try {
      updated = await profile.saveFileWithString(
        newYaml,
        validate: !partialRepair,
        beforeWrite: () async {
          // Core validation can outlive a refresh or a changed chain binding.
          if (stillCurrent != null) {
            if (!await stillCurrent()) {
              throw StateError(appLocalizations.nodeDeleteNoChange);
            }
            final currentStore = await storeFile.exists()
                ? await storeFile.readAsString()
                : null;
            if (currentStore != storeBefore) {
              throw StateError(appLocalizations.nodeDeleteNoChange);
            }
          }
          if (await file.readAsString() != content) {
            throw StateError(appLocalizations.nodeDeleteNoChange);
          }
          if (storeAfter != null) {
            await writeTextAtomically(storeFile, storeAfter, ownerOnly: true);
            stagedManual = true;
          }
        },
      );
    } catch (_) {
      if (stagedManual) {
        await writeTextAtomically(storeFile, storeBefore!, ownerOnly: true);
      }
      rethrow;
    }
    if (removedLegacyNodes.isNotEmpty) {
      final overrides = NodeOverrideStore.instance;
      await overrides.ensureLoaded();
      for (final name in removedLegacyNodes) {
        final nameStillExists = remaining.whereType<Map>().any(
          (proxy) => proxy['name']?.toString() == name,
        );
        if (!nameStillExists && overrides.hasOverride(profile.id, name)) {
          await overrides.clear(profile.id, name);
        }
      }
    }
    return (profile: updated, removed: removed);
  });

  /// 从一份 config map 里删掉这些节点，返回**真正删掉的数量**。
  ///
  /// 抽成纯函数是为了能脱离文件系统验证：`Profile.getFile()` 依赖 app 的数据
  /// 目录，测试里拿不到，所以这段逻辑以前只能靠人肉点。`proxy-groups` 里对这些
  /// 节点的引用必须一起摘掉，否则 mihomo 会拒绝整份配置（`'xxx' not found`）。
  @visibleForTesting
  static int removeProxiesFromConfig(
    Map<String, dynamic> configMap,
    Set<String> proxyNames, {
    String? expectedType,
    Set<String>? removedLegacyNodes,
  }) {
    if (proxyNames.isEmpty) return 0;
    var removed = 0;
    final deletedLegacyNodes = <String>{};
    if (configMap['proxies'] is List) {
      final list = List<dynamic>.from(configMap['proxies'] as List);
      final before = list.length;
      list.removeWhere((item) {
        if (item is! Map || !proxyNames.contains(item['name']?.toString())) {
          return false;
        }
        if (expectedType != null &&
            item['type']?.toString().toLowerCase() !=
                expectedType.toLowerCase()) {
          return false;
        }
        if (_isRetired(item)) {
          deletedLegacyNodes.add(item['name'].toString());
        }
        return true;
      });
      removed = before - list.length;
      configMap['proxies'] = list;
    }
    if (removed == 0) return 0;
    removedLegacyNodes?.addAll(deletedLegacyNodes);

    final remainingNames = {
      for (final item in configMap['proxies'] as List)
        if (item is Map) item['name']?.toString(),
    };
    final removedReferences = proxyNames.difference(remainingNames);
    if (configMap['proxy-groups'] is List) {
      for (final g in configMap['proxy-groups']) {
        if (g is Map && g['proxies'] is List) {
          final pList = List<dynamic>.from(g['proxies'] as List);
          final hadLegacyNode = pList.any(
            (name) =>
                deletedLegacyNodes.contains(name?.toString()) &&
                removedReferences.contains(name?.toString()),
          );
          pList.removeWhere(
            (name) => removedReferences.contains(name?.toString()),
          );
          if (hadLegacyNode &&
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

(Map, Set<String>) _parseProfileNodeConfig((String, bool) input) {
  final (content, collectReferences) = input;
  try {
    final yaml = loadYaml(content);
    if (yaml is Map) {
      final config = ManualProxyHelper.deepConvertYamlMap(yaml);
      return (
        config,
        collectReferences ? nodeReferences(config) : const <String>{},
      );
    }
  } catch (_) {
    // YAML parser exceptions include source lines, which may contain credentials.
  }
  throw const FormatException('Existing profile must be a configuration map');
}

(Map<String, dynamic>, Map<String, String>) _prepareProfileNodeMerge(
  (String, List<Map<String, dynamic>>, bool) input,
) {
  final (content, newProxies, remember) = input;
  Map<String, dynamic> configMap = {};
  if (content.trim().isNotEmpty) {
    try {
      final loaded = loadYaml(content);
      if (loaded is Map) {
        configMap = ManualProxyHelper.deepConvertYamlMap(loaded);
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

  // A renewal is not an explicit edit. Keep both identities when a
  // subscription starts publishing an unrelated proxy under a local name.
  final byName = {
    for (final node in currentProxies.whereType<Map>()) node['name']: node,
  };
  final groupNames = {
    if (configMap['proxy-groups'] case final List groups when groups.isNotEmpty)
      for (final group in groups.whereType<Map>()) group['name']
    else
      'PROXY',
  };
  final reserved = {
    ...byName.keys,
    ...groupNames,
    for (final node in newProxies) node['name'],
  };
  final aliases = <String, String>{};
  final newNames = <String>[];
  final replacements = <String, Map<String, dynamic>>{};
  for (final newP in newProxies) {
    var name = newP['name']?.toString() ?? '';
    if (name.isEmpty) continue;
    if (!remember &&
        (groupNames.contains(name) ||
            (byName.containsKey(name) &&
                !nodeConfigEquality.equals(byName[name], newP)))) {
      final original = name;
      var suffix = 2;
      do {
        name = '$original (${suffix++})';
      } while (!reserved.add(name));
      aliases[original] = name;
    }
    newNames.add(name);
    // Remove/reinsert retains the last occurrence order of repeated names.
    replacements.remove(name);
    replacements[name] = name == newP['name'] ? newP : {...newP, 'name': name};
  }
  currentProxies.removeWhere(
    (item) => item is Map && replacements.containsKey(item['name']),
  );
  currentProxies.addAll(replacements.values);
  configMap['proxies'] = currentProxies;

  // Ensure proxy-groups list has standard groups containing these proxies
  if (configMap['proxy-groups'] is! List ||
      (configMap['proxy-groups'] as List).isEmpty) {
    configMap['proxy-groups'] = [
      {
        'name': 'PROXY',
        'type': 'select',
        'proxies': [...newNames, 'DIRECT'],
      },
    ];
  } else {
    final groups = configMap['proxy-groups'] as List;
    for (final g in groups) {
      if (g is Map &&
          (g['type'] == 'select' ||
              g['type'] == 'url-test' ||
              g['type'] == 'fallback')) {
        final pList = g['proxies'] is List
            ? List<dynamic>.from(g['proxies'] as List)
            : <dynamic>[];
        final members = pList.toSet();
        final prepend = [
          for (final name in newNames)
            if (members.add(name)) name,
        ];
        g['proxies'] = [...prepend.reversed, ...pList];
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

  return (configMap, aliases);
}

List<Map<String, dynamic>> _decodeManualStore(String content) {
  try {
    final raw = jsonDecode(content);
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  } catch (_) {
    return [];
  }
}

List<Map<String, dynamic>> _mergeManualNodes(
  (List<Map<String, dynamic>>, List<Map<String, dynamic>>) input,
) {
  final (stored, proxies) = input;
  final names = <String>{};
  final additions = <Map<String, dynamic>>[];
  for (final proxy in proxies.reversed) {
    final name = proxy['name']?.toString() ?? '';
    if (name.isEmpty) continue;
    final last = names.add(name);
    if (last || ManualProxyHelper._isRetired(proxy)) additions.add(proxy);
  }
  return [
    for (final proxy in stored)
      if (ManualProxyHelper._isRetired(proxy) ||
          !names.contains(proxy['name']?.toString()))
        proxy,
    ...additions.reversed,
  ];
}
