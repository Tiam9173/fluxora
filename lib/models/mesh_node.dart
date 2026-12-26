import 'package:fluxora/common/utils.dart';
import 'dart:io';

enum MeshProtocol { tailscale, easytier, zerotier }

class MeshCredentialException implements Exception {
  const MeshCredentialException();
}

class MeshBinding {
  const MeshBinding({
    required this.profileId,
    required this.groups,
    this.front = '',
    this.provider = '',
  });
  final String profileId;
  final List<String> groups;
  final String front;
  final String provider;
  factory MeshBinding.fromJson(Map<String, dynamic> json) => MeshBinding(
    profileId: json['profileId'] as String,
    groups: List<String>.unmodifiable(json['groups'] as List),
    front: json['front'] as String? ?? '',
    provider: json['provider'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'profileId': profileId,
    'groups': groups,
    'front': front,
    'provider': provider,
  };
}

class MeshNode {
  MeshNode({
    required this.id,
    required this.displayName,
    this.type = MeshProtocol.tailscale,
    this.credentialRef = '',
    this.enabled = false,
    Map<String, dynamic> protocolConfig = const {},
    List<MeshBinding> bindings = const [],
  }) : protocolConfig = Map.unmodifiable({
         for (final e in protocolConfig.entries)
           e.key: e.value is List
               ? List.unmodifiable(e.value as List)
               : e.value,
       }),
       bindings = List.unmodifiable(
         bindings.map(
           (b) => MeshBinding(
             profileId: b.profileId,
             groups: List.unmodifiable(b.groups),
             front: b.front,
             provider: b.provider,
           ),
         ),
       ) {
    if (!validId.hasMatch(id) ||
        displayName.trim().isEmpty ||
        displayName.length > 128) {
      throw const FormatException('Invalid mesh identity');
    }
    if (credentialRef.isNotEmpty && !validId.hasMatch(credentialRef)) {
      throw const FormatException('Invalid local credential reference');
    }
    final allowed = switch (type) {
      MeshProtocol.easytier => const {
        'network-name',
        'peers',
        'hostname',
        'network-secret',
        'ipv4',
      },
      MeshProtocol.zerotier => const {'network'},
      MeshProtocol.tailscale => const {
        'hostname',
        'auth-key',
        'control-url',
        'exit-node',
        'advertise-tags',
        'accept-routes',
        'mesh-subnets',
      },
    };
    if (protocolConfig.keys.any((key) => !allowed.contains(key))) {
      throw const FormatException('Unsupported mesh option');
    }
    for (final key in allowed.where(
      (key) =>
          key != 'accept-routes' &&
          key != 'mesh-subnets' &&
          key != 'advertise-tags' &&
          key != 'peers',
    )) {
      if (protocolConfig[key] != null && protocolConfig[key] is! String) {
        throw const FormatException('Invalid mesh option');
      }
    }
    if (type == MeshProtocol.zerotier &&
        (enabled || protocolConfig.isNotEmpty)) {
      final network = protocolConfig['network'] as String? ?? '';
      if (!RegExp(r'^[a-fA-F0-9]{16}$').hasMatch(network) ||
          network.startsWith('0000000000') ||
          network.toLowerCase().startsWith('ff')) {
        throw const FormatException('Invalid ZeroTier network ID');
      }
    }
    if (type == MeshProtocol.easytier &&
        (enabled || protocolConfig.isNotEmpty)) {
      final peers = protocolConfig['peers'];
      final name = protocolConfig['network-name'] as String? ?? '';
      final ip = protocolConfig['ipv4'] as String? ?? '';
      if (name.trim().isEmpty ||
          name.length > 128 ||
          name.contains(RegExp(r'[\x00-\x1f]')) ||
          peers is! List ||
          peers.length != 1 ||
          peers.single is! String ||
          !_validPeer(peers.single as String) ||
          (ip.isNotEmpty && !_validAddress(ip))) {
        throw const FormatException('Invalid EasyTier network or peer');
      }
    }
    if (protocolConfig['accept-routes'] != null &&
        protocolConfig['accept-routes'] is! bool) {
      throw const FormatException('Invalid mesh route option');
    }
    final routes = protocolConfig['mesh-subnets'];
    if (routes != null &&
        (routes is! List ||
            routes.any((r) => r is! String || !_validCidr(r)))) {
      throw const FormatException('Invalid mesh subnet');
    }
    if (protocolConfig['accept-routes'] == true &&
        (routes == null || (routes as List).isEmpty)) {
      throw const FormatException('Select explicit mesh subnets');
    }
    final advertiseTags = protocolConfig['advertise-tags'];
    if (advertiseTags != null &&
        (advertiseTags is! List ||
            advertiseTags.length > 128 ||
            advertiseTags.any(
              (tag) =>
                  tag is! String ||
                  tag.length > 128 ||
                  !_validAdvertiseTag(tag),
            ))) {
      throw const FormatException('Invalid Tailscale advertise tag');
    }
    final url = protocolConfig['control-url'] as String? ?? '';
    if (url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          uri.hasFragment ||
          uri.hasQuery) {
        throw const FormatException('Control URL must use HTTPS');
      }
    }
    final exit = protocolConfig['exit-node'] as String? ?? '';
    if (exit.isNotEmpty && !_tailnetIp(exit)) {
      throw const FormatException('Select a fixed Tailnet exit IP');
    }
    final auth = protocolConfig['auth-key'] as String? ?? '';
    if (auth.startsWith('file:') ||
        auth.contains('\n') ||
        auth.contains('\r')) {
      throw const FormatException('Invalid mesh authentication key');
    }
    if (bindings.map((b) => b.profileId).toSet().length != bindings.length ||
        bindings.any(
          (b) =>
              b.profileId.isEmpty ||
              b.groups.isEmpty ||
              b.groups.any((g) => g.isEmpty),
        )) {
      throw const FormatException('Invalid mesh binding');
    }
  }
  static final validId = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );
  static bool _validAdvertiseTag(String value) {
    final match = RegExp(r'^tag:[A-Za-z][A-Za-z0-9-]*$').matchAsPrefix(value);
    return match != null && match.end == value.length;
  }

  static bool _validAddress(String value) {
    final parts = value.split('/');
    final ip = InternetAddress.tryParse(parts.first);
    final prefix = parts.length == 1 ? 32 : int.tryParse(parts.last);
    return parts.length <= 2 &&
        ip != null &&
        ip.type == InternetAddressType.IPv4 &&
        !ip.isLoopback &&
        !ip.isMulticast &&
        !ip.isLinkLocal &&
        ip.rawAddress.first > 0 &&
        ip.rawAddress.first < 224 &&
        prefix != null &&
        prefix > 0 &&
        prefix <= 32;
  }

  static bool _validPeer(String value) {
    final match = RegExp(r'^tcp://([0-9.]+):([0-9]{1,5})$').firstMatch(value);
    if (match == null) return false;
    final port = int.parse(match[2]!);
    final ip = InternetAddress.tryParse(match[1]!);
    return port > 0 &&
        port <= 65535 &&
        ip != null &&
        ip.address == match[1] &&
        (ip.isLoopback || _validAddress(ip.address));
  }

  static bool _tailnetIp(String value) {
    final ip = InternetAddress.tryParse(value);
    if (ip == null) return false;
    final b = ip.rawAddress;
    return b.length == 4
        ? b[0] == 100 && b[1] >= 64 && b[1] <= 127
        : b[0] == 0xfd &&
              b[1] == 0x7a &&
              b[2] == 0x11 &&
              b[3] == 0x5c &&
              b[4] == 0xa1 &&
              b[5] == 0xe0;
  }

  static bool _validCidr(String value) {
    final parts = value.split('/');
    if (parts.length != 2) return false;
    final ip = InternetAddress.tryParse(parts[0]),
        bits = int.tryParse(parts[1]);
    if (ip == null ||
        bits == null ||
        bits < 1 ||
        bits > ip.rawAddress.length * 8 ||
        ip.isLoopback ||
        ip.isLinkLocal ||
        ip.isMulticast) {
      return false;
    }
    for (var i = bits; i < ip.rawAddress.length * 8; i++) {
      if ((ip.rawAddress[i ~/ 8] & (1 << (7 - i % 8))) != 0) return false;
    }
    return true;
  }

  final String id;
  final String displayName;
  final bool enabled;
  final MeshProtocol type;
  final String credentialRef;
  bool get hasCredential => credentialRef.isNotEmpty;
  String get credentialField =>
      type == MeshProtocol.easytier ? 'network-secret' : 'auth-key';
  Map<String, dynamic> get publicConfig =>
      {...protocolConfig}..remove(credentialField);
  final Map<String, dynamic> protocolConfig;
  final List<MeshBinding> bindings;
  String get outboundName => 'mesh:$id';

  factory MeshNode.create(
    String name, {
    MeshProtocol type = MeshProtocol.tailscale,
  }) => MeshNode(id: utils.uuidV4, displayName: name, type: type);
  factory MeshNode.fromJson(Map<String, dynamic> json) {
    final type = MeshProtocol.values
        .where((t) => t.name == json['type'])
        .firstOrNull;
    if (type == null) {
      throw const FormatException('Unsupported mesh protocol');
    }
    return MeshNode(
      id: json['id'] as String,
      type: type,
      credentialRef: json['credentialRef'] as String? ?? '',
      displayName: json['displayName'] as String,
      enabled: json['enabled'] as bool? ?? false,
      protocolConfig: Map<String, dynamic>.from(
        json['protocolConfig'] as Map? ?? {},
      ),
      bindings: [
        for (final b in json['bindings'] as List? ?? [])
          MeshBinding.fromJson(Map<String, dynamic>.from(b as Map)),
      ],
    );
  }
  MeshNode copyWith({
    String? displayName,
    String? credentialRef,
    bool? enabled,
    Map<String, dynamic>? protocolConfig,
    List<MeshBinding>? bindings,
  }) => MeshNode(
    id: id,
    type: type,
    credentialRef: credentialRef ?? this.credentialRef,
    displayName: displayName ?? this.displayName,
    enabled: enabled ?? this.enabled,
    protocolConfig: protocolConfig ?? this.protocolConfig,
    bindings: bindings ?? this.bindings,
  );
  MeshNode newIdentity({String? name}) => MeshNode(
    id: utils.uuidV4,
    displayName: name ?? displayName,
    type: type,
    protocolConfig: publicConfig,
    bindings: bindings,
  );
  Map<String, dynamic> toJson({bool backup = false}) => {
    'id': id,
    'type': type.name,
    'displayName': displayName,
    'enabled': backup ? false : enabled,
    'protocolConfig': publicConfig,
    if (!backup && hasCredential) 'credentialRef': credentialRef,
    'bindings': bindings.map((b) => b.toJson()).toList(),
  };
}
