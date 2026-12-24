import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/traffic_app_icons.dart';

/// Stable identity for a live connection when it matches the Core traffic key.
///
/// Android's traffic identity is intentionally omitted from serialized
/// Metadata, so the Flutter client cannot safely join live connections to its
/// app ledger there.
String? trafficApplicationKey(Metadata metadata, String os) {
  return trafficProcessIdentityKey(metadata, os);
}

enum TrafficApplicationObservation { observed, noConnections, unavailable }

/// A snapshot-local application index over existing controller connections.
/// It does not poll, persist paths, or infer that an app is running.
class TrafficApplicationIndex {
  TrafficApplicationIndex(
    Iterable<TrackerInfo> connections, {
    required this.os,
    required this.available,
  }) {
    for (final connection in connections) {
      final key = trafficApplicationKey(connection.metadata, os);
      if (key == null) continue;
      _byKey.putIfAbsent(key, () => []).add(connection);
    }
  }

  final String os;
  final bool available;
  final Map<String, List<TrackerInfo>> _byKey = {};

  Set<String> get keys => Set.unmodifiable(_byKey.keys);

  TrafficApplicationSnapshot? forKey(String key) {
    final connections = _byKey[key];
    if (!available) {
      return TrafficApplicationSnapshot.unavailable(key);
    }
    if (connections == null || connections.isEmpty) {
      return TrafficApplicationSnapshot.noConnections(key);
    }
    return TrafficApplicationSnapshot.observed(key, connections);
  }

  /// Revalidate close targets against the newest live snapshot.
  ///
  /// Both connection id and start time are required because controller IDs
  /// can be reused after a connection ends.
  List<TrackerInfo> revalidateCloseTargets(
    String key,
    Iterable<TrackerInfo> candidates,
  ) {
    if (!available) return const [];
    final live = _byKey[key];
    if (live == null || live.isEmpty) return const [];
    final byId = {for (final connection in live) connection.id: connection};
    return [
      for (final candidate in candidates)
        if (_sameConnection(candidate, byId[candidate.id], key)) candidate,
    ];
  }

  bool _sameConnection(TrackerInfo candidate, TrackerInfo? live, String key) =>
      live != null &&
      candidate.hasKnownStart &&
      live.hasKnownStart &&
      candidate.start.isAtSameMomentAs(live.start) &&
      trafficApplicationKey(candidate.metadata, os) == key &&
      trafficApplicationKey(live.metadata, os) == key;
}

class TrafficApplicationSnapshot {
  const TrafficApplicationSnapshot._({
    required this.key,
    required this.observation,
    this.connections = const [],
    this.uploadBytesPerSecond,
    this.downloadBytesPerSecond,
    this.chains = const {},
    this.rules = const {},
    this.protocols = const {},
  });

  factory TrafficApplicationSnapshot.unavailable(String key) =>
      TrafficApplicationSnapshot._(
        key: key,
        observation: TrafficApplicationObservation.unavailable,
      );

  factory TrafficApplicationSnapshot.noConnections(String key) =>
      TrafficApplicationSnapshot._(
        key: key,
        observation: TrafficApplicationObservation.noConnections,
      );

  factory TrafficApplicationSnapshot.observed(
    String key,
    List<TrackerInfo> source,
  ) {
    final connections = List<TrackerInfo>.unmodifiable(source);
    final upload = _sumKnown(connections.map((c) => c.uploadSpeed));
    final download = _sumKnown(connections.map((c) => c.downloadSpeed));
    return TrafficApplicationSnapshot._(
      key: key,
      observation: TrafficApplicationObservation.observed,
      connections: connections,
      uploadBytesPerSecond: upload,
      downloadBytesPerSecond: download,
      chains: _counts(connections.map((c) => c.chains.join(' → '))),
      rules: _counts(
        connections.map(
          (c) => c.rule.isEmpty ? 'Unknown' : '${c.rule}:${c.rulePayload}',
        ),
      ),
      protocols: _counts(
        connections.map((c) => c.metadata.network.toUpperCase()),
      ),
    );
  }

  final String key;
  final TrafficApplicationObservation observation;
  final List<TrackerInfo> connections;
  final int? uploadBytesPerSecond;
  final int? downloadBytesPerSecond;
  final Map<String, int> chains;
  final Map<String, int> rules;
  final Map<String, int> protocols;

  /// Distinguishes a fully observed zero rate from missing rate samples.
  bool get hasCompleteRates =>
      observation == TrafficApplicationObservation.observed &&
      connections.every(
        (connection) =>
            connection.uploadSpeed != null && connection.downloadSpeed != null,
      );
}

int? _sumKnown(Iterable<int?> values) {
  var sum = 0;
  var found = false;
  for (final value in values) {
    if (value == null) continue;
    found = true;
    sum += value;
  }
  return found ? sum : null;
}

Map<String, int> _counts(Iterable<String> values) {
  final counts = <String, int>{};
  for (final value in values) {
    if (value.isEmpty) continue;
    counts.update(value, (count) => count + 1, ifAbsent: () => 1);
  }
  return Map.unmodifiable(counts);
}
