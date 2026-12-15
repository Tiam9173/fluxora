import 'package:flutter/foundation.dart';

class MeshDevice {
  const MeshDevice({
    required this.id,
    required this.name,
    this.ips = const [],
    this.online = false,
    this.exitNode = false,
  });
  final String id, name;
  final List<String> ips;
  final bool online, exitNode;
  bool sameAs(MeshDevice other) =>
      id == other.id &&
      name == other.name &&
      online == other.online &&
      exitNode == other.exitNode &&
      listEquals(ips, other.ips);
  factory MeshDevice.fromJson(Map<String, dynamic> json) => MeshDevice(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    ips: List<String>.from(json['ips'] as List? ?? []),
    online: json['online'] == true,
    exitNode: json['exitNode'] == true,
  );
}

class MeshStatus {
  const MeshStatus({
    this.id = '',
    this.revision = '',
    this.protocol = '',
    this.protocols = const [],
    this.generation = 0,
    this.runtimeReady = false,
    this.routes = const [],
    this.state = 'disconnected',
    this.network = '',
    this.name = '',
    this.loginUrl = '',
    this.exitNode = '',
    this.error = '',
    this.supported = false,
    this.ips = const [],
    this.devices = const [],
  });
  final String id, revision, state, network, name, loginUrl, exitNode, error;
  final bool supported, runtimeReady;
  final String protocol;
  final int generation;
  final List<String> protocols, routes;
  final List<String> ips;
  final List<MeshDevice> devices;
  bool sameAs(MeshStatus other) =>
      id == other.id &&
      revision == other.revision &&
      protocol == other.protocol &&
      generation == other.generation &&
      runtimeReady == other.runtimeReady &&
      listEquals(routes, other.routes) &&
      listEquals(protocols, other.protocols) &&
      state == other.state &&
      network == other.network &&
      name == other.name &&
      loginUrl == other.loginUrl &&
      exitNode == other.exitNode &&
      error == other.error &&
      supported == other.supported &&
      listEquals(ips, other.ips) &&
      devices.length == other.devices.length &&
      Iterable<int>.generate(
        devices.length,
      ).every((i) => devices[i].sameAs(other.devices[i]));
  factory MeshStatus.fromJson(Map<String, dynamic> json) => MeshStatus(
    id: json['id'] as String? ?? '',
    revision: json['revision'] as String? ?? '',
    protocol: json['protocol'] as String? ?? '',
    protocols: List<String>.from(json['protocols'] as List? ?? []),
    generation: json['generation'] as int? ?? 0,
    runtimeReady: json['runtimeReady'] == true,
    routes: List<String>.from(json['routes'] as List? ?? []),
    state: json['state'] as String? ?? 'disconnected',
    network: json['network'] as String? ?? '',
    name: json['name'] as String? ?? '',
    loginUrl: json['loginUrl'] as String? ?? '',
    exitNode: json['exitNode'] as String? ?? '',
    error: json['error'] as String? ?? '',
    supported: json['supported'] == true,
    ips: List<String>.from(json['ips'] as List? ?? []),
    devices: [
      for (final d in json['devices'] as List? ?? [])
        MeshDevice.fromJson(Map<String, dynamic>.from(d as Map)),
    ],
  );
}
