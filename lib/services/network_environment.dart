import 'dart:async';
import 'dart:collection';

import 'package:fluxora/models/network_environment.dart';

/// Passive, enum-only session recorder. It owns no platform subscription,
/// timer, network client or file, and cannot perform a network repair.
class NetworkEnvironmentHistory {
  NetworkEnvironmentHistory({
    this.capacity = 200,
    DateTime Function()? now,
    Duration Function()? elapsed,
  }) : assert(capacity > 0),
       _now = now ?? DateTime.now,
       _elapsedOverride = elapsed;

  final int capacity;
  final DateTime Function() _now;
  final Duration Function()? _elapsedOverride;
  final _watch = Stopwatch()..start();
  final _changes = StreamController<void>.broadcast();
  final _events = ListQueue<NetworkEnvironmentEvent>();
  final _observations = <EnvironmentField, EnvironmentObservation>{};
  List<NetworkAccess> _access = const [NetworkAccess.unknown];
  int _epoch = 0;
  int _revision = 0;
  int _session = 0;
  int _generation = 0;
  int _sequence = 0;
  bool _accessInitialized = false;
  Duration? _lastInvalidationElapsed;
  bool _recording = true;
  bool _initialized = false;
  bool _closed = false;

  Stream<void> get changes => _changes.stream;
  Duration get elapsed => _elapsedOverride?.call() ?? _watch.elapsed;
  bool get recording => _recording;
  List<NetworkEnvironmentEvent> get events => List.unmodifiable(_events);
  EnvironmentTicket get ticket => (
    epoch: _epoch,
    revision: _revision,
    session: _session,
    generation: _generation,
  );
  NetworkEnvironmentSnapshot get current => NetworkEnvironmentSnapshot(
    at: _now(),
    elapsed: elapsed,
    ticket: ticket,
    access: _access,
    observations: _observations,
  );

  bool accepts(EnvironmentTicket origin) => !_closed && origin == ticket;

  NetworkContext contextFor(EnvironmentTicket origin) {
    if (!accepts(origin)) return NetworkContext.uncertain;
    // A VPN or multiple reported interfaces cannot prove the route used by a
    // measurement. Keep the sample unattributed instead of guessing.
    if (_access.length != 1 || _access.single == NetworkAccess.vpn) {
      return NetworkContext.uncertain;
    }
    return switch (_access.single) {
      NetworkAccess.wifi => NetworkContext.wifi,
      NetworkAccess.mobile => NetworkContext.mobile,
      NetworkAccess.ethernet => NetworkContext.ethernet,
      _ => NetworkContext.unknown,
    };
  }

  void _notify() {
    if (!_closed && _changes.hasListener) _changes.add(null);
  }

  void _append(
    NetworkEnvironmentSnapshot? before,
    EnvironmentEventKind kind,
    EnvironmentSource source, {
    EnvironmentField? field,
    String? code,
  }) {
    if (_closed) return;
    if (_recording) {
      final event = NetworkEnvironmentEvent(
        sequence: ++_sequence,
        kind: before == null ? EnvironmentEventKind.initial : kind,
        source: source,
        confidence: _confidenceFor(source),
        before: before,
        after: current,
        changedField: field,
        code: code,
      );
      if (_events.length == capacity) _events.removeFirst();
      _events.add(event);
    }
    _notify();
  }

  EnvironmentConfidence _confidenceFor(EnvironmentSource source) =>
      switch (source) {
        EnvironmentSource.connectivity || EnvironmentSource.androidCallback =>
          EnvironmentConfidence.systemReported,
        EnvironmentSource.client ||
        EnvironmentSource.core ||
        EnvironmentSource.detection => EnvironmentConfidence.directlyObserved,
      };

  void _appendAccess(
    NetworkEnvironmentSnapshot? before,
    EnvironmentSource source,
  ) {
    final last = _events.isEmpty ? null : _events.last;
    final age = last == null ? null : elapsed - last.after.elapsed;
    final pairedSources =
        last != null &&
        ((last.source == EnvironmentSource.connectivity &&
                source == EnvironmentSource.androidCallback) ||
            (last.source == EnvironmentSource.androidCallback &&
                source == EnvironmentSource.connectivity));
    if (_recording &&
        before != null &&
        last != null &&
        last.before != null &&
        last.kind == EnvironmentEventKind.access &&
        pairedSources &&
        age != null &&
        age >= Duration.zero &&
        age < const Duration(seconds: 1)) {
      // Connectivity plus Android's network callback can describe the same
      // switch. Keep the first before-state and the latest complete after-state
      // in one entry; same-source transitions remain separate.
      _events.removeLast();
      _events.add(
        NetworkEnvironmentEvent(
          sequence: last.sequence,
          kind: EnvironmentEventKind.access,
          source: EnvironmentSource.connectivity,
          confidence: last.confidence,
          before: last.before,
          after: current,
          code: last.code,
        ),
      );
      _notify();
      return;
    }
    _append(before, EnvironmentEventKind.access, source);
  }

  /// Every reported transport callback invalidates in-flight attribution,
  /// including wifi -> wifi. Identical states produce no duplicate event.
  void observeAccess(Iterable<NetworkAccess> access) {
    if (_closed) return;
    final values = access.toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (values.isEmpty) values.add(NetworkAccess.unknown);
    final hadAccess = _accessInitialized;
    final before = hadAccess ? current : null;
    final changed =
        values.length != _access.length ||
        !values.asMap().entries.every(
          (entry) => _access[entry.key] == entry.value,
        );
    _access = List.unmodifiable(values);
    _revision++;
    _initialized = true;
    _accessInitialized = true;
    if (changed || !hadAccess) {
      _appendAccess(before, EnvironmentSource.connectivity);
    } else {
      // Same type can be a different physical network; do not retain freshness.
      _notify();
    }
  }

  /// Android's existing callback can report same-transport network changes.
  /// Every callback retires in-flight network evidence; repeated callback
  /// notifications within one second share a single timeline hint.
  void invalidateNetwork() {
    if (_closed) return;
    final before = _initialized ? current : null;
    _revision++;
    final now = elapsed;
    final previous = _lastInvalidationElapsed;
    _lastInvalidationElapsed = now;
    if (previous != null &&
        now >= previous &&
        now - previous < const Duration(seconds: 1)) {
      _notify();
      return;
    }
    _appendAccess(before, EnvironmentSource.androidCallback);
  }

  void bindRuntime({required int session, required int generation}) {
    if (_closed || (_session == session && _generation == generation)) return;
    final before = _initialized ? current : null;
    final nextSession = session != _session;
    _session = session;
    _generation = generation;
    _epoch++;
    _initialized = true;
    _append(
      before,
      nextSession
          ? EnvironmentEventKind.session
          : EnvironmentEventKind.configuration,
      EnvironmentSource.client,
    );
  }

  void observe(
    EnvironmentField field,
    EnvironmentValue value, {
    EnvironmentSource source = EnvironmentSource.client,
    EnvironmentTicket? origin,
    int? latency,
    String? measurementIdentity,
  }) {
    if (_closed || (origin != null && !accepts(origin))) return;
    final before = _initialized ? current : null;
    final previous = _observations[field];
    final fresh = current.isCurrent(field, elapsedNow: elapsed);
    _observations[field] = EnvironmentObservation(
      value: value,
      at: _now(),
      elapsed: elapsed,
      ticket: ticket,
      source: source,
      latency: latency,
      measurementIdentity: measurementIdentity,
    );
    _initialized = true;
    if (previous?.value == value &&
        fresh &&
        field != EnvironmentField.nodeTest) {
      // Refresh evidence time without recording duplicate state transitions.
      _notify();
      return;
    }
    final kind = switch (field) {
      EnvironmentField.privateDns ||
      EnvironmentField.dnsRefresh => EnvironmentEventKind.dns,
      EnvironmentField.vpn ||
      EnvironmentField.tun => EnvironmentEventKind.tunnel,
      EnvironmentField.service => EnvironmentEventKind.service,
      EnvironmentField.lifecycle => EnvironmentEventKind.lifecycle,
      EnvironmentField.nodeTest => EnvironmentEventKind.nodeTest,
      EnvironmentField.proxyMode => EnvironmentEventKind.configuration,
      _ => EnvironmentEventKind.connection,
    };
    _append(
      before,
      kind,
      source,
      field: field,
      code:
          field == EnvironmentField.dnsRefresh &&
              value == EnvironmentValue.failure
          ? 'PRIVATE_DNS_REFRESH_FAILED'
          : null,
    );
  }

  void setRecording(bool enabled) {
    if (_recording == enabled || _closed) return;
    _recording = enabled;
    _lastInvalidationElapsed = null;
    _epoch++; // Retire operations started before a privacy-setting change.
    _notify();
  }

  void clear() {
    if (_closed) return;
    _events.clear();
    _lastInvalidationElapsed = null;
    _epoch++; // A late async reply cannot repopulate the cleared timeline.
    _notify();
  }

  /// Export only fixed categories; even the internal measurement digest is
  /// excluded. No temporary file or raw platform payload is needed.
  String report(String platform) {
    final safePlatform =
        const {
          'android',
          'windows',
          'linux',
          'macos',
          'ios',
          'fuchsia',
        }.contains(platform)
        ? platform
        : 'unknown';
    return [
      'Fluxora · $safePlatform',
      'Session only · ${_events.length}/$capacity',
      'Access type is not proof of Internet access or VPN capture.',
      'Time correlation does not establish cause. No additional probes.',
      for (final event in _events) ...[
        '${event.after.at.toUtc().toIso8601String()} #${event.sequence} '
            '${event.kind.name} ${event.source.name} '
            'session=${event.after.ticket.session} '
            'generation=${event.after.ticket.generation}',
        'access=${event.after.access.map((value) => value.name).join("+")}',
        if (event.changedField case final field?)
          '${field.name}=${_reportedValue(event.before, field, event.after.elapsed)}'
              ' -> ${_reportedValue(event.after, field, event.after.elapsed)}',
        if (event.code != null) event.code!,
      ],
    ].join('\n');
  }

  String _reportedValue(
    NetworkEnvironmentSnapshot? snapshot,
    EnvironmentField field,
    Duration elapsedNow,
  ) {
    if (snapshot == null ||
        snapshot.ticket.epoch != _epoch ||
        !snapshot.isCurrent(field, elapsedNow: elapsedNow)) {
      return EnvironmentValue.unknown.name;
    }
    return snapshot.valueOf(field).name;
  }

  Future<void> dispose() async {
    _closed = true;
    _epoch++;
    _watch.stop();
    await _changes.close();
  }
}

final networkEnvironment = NetworkEnvironmentHistory();
