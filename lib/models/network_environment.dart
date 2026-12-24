/// Only safe categories enter the session timeline; identifiers and exception
/// text deliberately have no field in this model.
enum NetworkAccess {
  wifi,
  mobile,
  ethernet,
  vpn,
  bluetooth,
  none,
  other,
  unknown,
}

enum NetworkContext { wifi, mobile, ethernet, uncertain, unknown }

enum EnvironmentField {
  ipv6,
  ipv4,
  privateDns,
  dnsRefresh,
  service,
  tun,
  vpn,
  proxyMode,
  connection,
  lifecycle,
  nodeTest,
}

enum EnvironmentValue {
  unknown,
  enabled,
  disabled,
  strict,
  success,
  failure,
  pending,
  running,
  stopped,
  foreground,
  background,
  inactive,
  hidden,
  detached,
  rule,
  global,
  direct,
  timedOut,
  inconclusive,
}

enum EnvironmentSource {
  connectivity,
  androidCallback,
  client,
  core,
  detection,
}

enum EnvironmentConfidence { directlyObserved, systemReported, unknown }

enum EnvironmentEventKind {
  initial,
  access,
  dns,
  tunnel,
  service,
  connection,
  lifecycle,
  configuration,
  session,
  nodeTest,
}

typedef EnvironmentTicket = ({
  int epoch,
  int revision,
  int session,
  int generation,
});

class EnvironmentObservation {
  const EnvironmentObservation({
    required this.value,
    required this.at,
    required this.elapsed,
    required this.ticket,
    required this.source,
    this.latency,
    this.measurementIdentity,
  });
  final EnvironmentValue value;
  final DateTime at;
  final Duration elapsed;
  final EnvironmentTicket ticket;
  final EnvironmentSource source;
  final int? latency;

  /// Existing history identity digest, kept in memory and omitted from export.
  final String? measurementIdentity;
}

class NetworkEnvironmentSnapshot {
  NetworkEnvironmentSnapshot({
    required this.at,
    required this.elapsed,
    required this.ticket,
    required Iterable<NetworkAccess> access,
    required Map<EnvironmentField, EnvironmentObservation> observations,
  }) : access = List.unmodifiable(access),
       observations = Map.unmodifiable(observations);

  final DateTime at;
  final Duration elapsed;
  final EnvironmentTicket ticket;
  final List<NetworkAccess> access;
  final Map<EnvironmentField, EnvironmentObservation> observations;

  static const networkFields = {
    EnvironmentField.ipv6,
    EnvironmentField.ipv4,
    EnvironmentField.connection,
    EnvironmentField.dnsRefresh,
    EnvironmentField.nodeTest,
    EnvironmentField.privateDns,
  };

  bool isCurrent(
    EnvironmentField field, {
    required Duration elapsedNow,
    Duration maxAge = const Duration(minutes: 5),
  }) {
    final observation = observations[field];
    if (observation == null) return false;
    final origin = observation.ticket;
    if (origin.epoch != ticket.epoch ||
        origin.session != ticket.session ||
        origin.generation != ticket.generation ||
        (networkFields.contains(field) && origin.revision != ticket.revision)) {
      return false;
    }
    final age = elapsedNow - observation.elapsed;
    return age >= Duration.zero &&
        (!networkFields.contains(field) || age <= maxAge);
  }

  EnvironmentValue valueOf(EnvironmentField field) =>
      observations[field]?.value ?? EnvironmentValue.unknown;
}

class NetworkEnvironmentEvent {
  const NetworkEnvironmentEvent({
    required this.sequence,
    required this.kind,
    required this.source,
    required this.before,
    required this.after,
    this.confidence = EnvironmentConfidence.unknown,
    this.changedField,
    this.code,
  });
  final int sequence;
  final EnvironmentEventKind kind;
  final EnvironmentSource source;
  final EnvironmentConfidence confidence;
  final NetworkEnvironmentSnapshot? before;
  final NetworkEnvironmentSnapshot after;
  final EnvironmentField? changedField;

  /// Chosen by the recorder, never supplied by a platform exception.
  final String? code;

  bool get recovery =>
      (changedField != null &&
          before?.valueOf(changedField!) == EnvironmentValue.failure &&
          after.valueOf(changedField!) == EnvironmentValue.success &&
          comparable(changedField!, elapsedNow: after.elapsed)) ||
      (before?.access.contains(NetworkAccess.none) == true &&
          !after.access.contains(NetworkAccess.none) &&
          after.access.any(
            (access) => const {
              NetworkAccess.wifi,
              NetworkAccess.mobile,
              NetworkAccess.ethernet,
              NetworkAccess.vpn,
              NetworkAccess.bluetooth,
            }.contains(access),
          ));

  bool comparable(
    EnvironmentField field, {
    required Duration elapsedNow,
    Duration maxAge = const Duration(minutes: 5),
  }) {
    final previous = before;
    if (previous == null ||
        !previous.isCurrent(field, elapsedNow: elapsedNow, maxAge: maxAge) ||
        !after.isCurrent(field, elapsedNow: elapsedNow, maxAge: maxAge)) {
      return false;
    }
    if (previous.ticket.epoch != after.ticket.epoch ||
        previous.ticket.session != after.ticket.session ||
        previous.ticket.generation != after.ticket.generation) {
      return false;
    }
    if (field == EnvironmentField.nodeTest) {
      final a = previous.observations[field]!;
      final b = after.observations[field]!;
      return a.measurementIdentity != null &&
          a.measurementIdentity == b.measurementIdentity;
    }
    return true;
  }
}

class EnvironmentCorrelation {
  const EnvironmentCorrelation({
    required this.facts,
    required this.concurrent,
    required this.possible,
    required this.missing,
    required this.checks,
  });
  final List<String> facts;
  final List<String> concurrent;
  final List<String> possible;
  final List<String> missing;
  final List<String> checks;

  /// Time correlation is evidence for further checks, never a diagnosis.
  static EnvironmentCorrelation analyze(
    NetworkEnvironmentEvent event,
    Iterable<NetworkEnvironmentEvent> history,
  ) {
    final facts = <String>[event.kind.name];
    if (event.code != null) facts.add(event.code!);
    final concurrent = <String>{};
    for (final other in history) {
      if (other.sequence == event.sequence ||
          other.after.ticket.epoch != event.after.ticket.epoch ||
          other.after.ticket.session != event.after.ticket.session ||
          other.after.ticket.generation != event.after.ticket.generation) {
        continue;
      }
      final distance = (other.after.elapsed - event.after.elapsed)
          .inMilliseconds
          .abs();
      if (distance <= const Duration(minutes: 2).inMilliseconds) {
        concurrent.add(other.kind.name);
      }
    }
    final failed =
        event.changedField != null &&
        {
          EnvironmentValue.failure,
          EnvironmentValue.timedOut,
        }.contains(event.after.valueOf(event.changedField!));
    return EnvironmentCorrelation(
      facts: facts,
      concurrent: concurrent.toList(),
      possible: failed && concurrent.contains('access')
          ? const ['NETWORK_CHANGE_CORRELATED']
          : const [],
      missing: const ['NO_CAUSAL_PROOF', 'NO_EXTRA_PROBES'],
      checks: [
        if (failed) 'EXISTING_CONNECTION_CHECK',
        if (event.kind == EnvironmentEventKind.dns) 'DNS_SETTINGS',
        if (event.kind == EnvironmentEventKind.nodeTest) 'NODE_DETAILS',
      ],
    );
  }
}
