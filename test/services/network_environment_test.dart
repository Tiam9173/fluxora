import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'initial access is not a transition and equal states are deduplicated',
    () {
      final history = NetworkEnvironmentHistory();
      addTearDown(history.dispose);

      history.observeAccess([NetworkAccess.wifi]);
      expect(history.events, hasLength(1));
      expect(history.events.single.kind, EnvironmentEventKind.initial);
      expect(history.events.single.before, isNull);

      history.observeAccess([NetworkAccess.wifi]);
      expect(history.events, hasLength(1));

      history.observeAccess([NetworkAccess.none]);
      expect(history.events, hasLength(2));
      expect(history.events.last.kind, EnvironmentEventKind.access);
      expect(history.events.last.recovery, isFalse);

      history.observeAccess([NetworkAccess.wifi]);
      expect(history.events.last.recovery, isTrue);
    },
  );

  test('first access is initial even after lifecycle was observed', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    history.observe(EnvironmentField.lifecycle, EnvironmentValue.foreground);
    expect(history.events.single.kind, EnvironmentEventKind.initial);

    history.observeAccess([NetworkAccess.wifi]);

    expect(history.events, hasLength(2));
    expect(history.events.last.kind, EnvironmentEventKind.initial);
    expect(history.events.last.before, isNull);
    expect(history.events.last.after.access, [NetworkAccess.wifi]);
  });

  test(
    'connectivity and Android callbacks coalesce one cross-source switch',
    () {
      for (final firstSource in ['connectivity', 'android']) {
        var elapsed = Duration.zero;
        final history = NetworkEnvironmentHistory(elapsed: () => elapsed);
        addTearDown(history.dispose);
        history.observeAccess([NetworkAccess.wifi]);
        elapsed = const Duration(seconds: 2);

        if (firstSource == 'connectivity') {
          history.observeAccess([NetworkAccess.mobile]);
          elapsed += const Duration(milliseconds: 500);
          history.invalidateNetwork();
        } else {
          history.invalidateNetwork();
          elapsed += const Duration(milliseconds: 500);
          history.observeAccess([NetworkAccess.mobile]);
        }

        expect(history.events, hasLength(2));
        final transition = history.events.last;
        expect(transition.source, EnvironmentSource.connectivity);
        expect(transition.before?.access, [NetworkAccess.wifi]);
        expect(transition.after.access, [NetworkAccess.mobile]);
        expect(transition.recovery, isFalse);
      }
    },
  );

  test('coalescing preserves disconnect, recovery, and DNS failure events', () {
    var elapsed = Duration.zero;
    final history = NetworkEnvironmentHistory(elapsed: () => elapsed);
    addTearDown(history.dispose);
    history.observeAccess([NetworkAccess.wifi]);
    elapsed = const Duration(seconds: 2);
    history.observeAccess([NetworkAccess.none]);
    elapsed += const Duration(milliseconds: 500);
    history.invalidateNetwork();

    final disconnected = history.events.last;
    expect(disconnected.before?.access, [NetworkAccess.wifi]);
    expect(disconnected.after.access, [NetworkAccess.none]);
    expect(disconnected.recovery, isFalse);

    elapsed += const Duration(seconds: 2);
    history.observeAccess([NetworkAccess.wifi]);
    elapsed += const Duration(milliseconds: 500);
    history.invalidateNetwork();
    expect(history.events.last.recovery, isTrue);

    history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.failure);
    expect(history.events.last.kind, EnvironmentEventKind.dns);
    expect(history.events.last.code, 'PRIVATE_DNS_REFRESH_FAILED');
  });

  test(
    'Android invalidations always retire tickets and coalesce timeline hints',
    () {
      var elapsed = Duration.zero;
      final history = NetworkEnvironmentHistory(elapsed: () => elapsed);
      addTearDown(history.dispose);
      history.observeAccess([NetworkAccess.wifi]);
      final first = history.ticket;

      history.invalidateNetwork();
      final second = history.ticket;
      history.invalidateNetwork();
      final third = history.ticket;

      expect(history.accepts(first), isFalse);
      expect(history.accepts(second), isFalse);
      expect(history.accepts(third), isTrue);
      expect(
        history.events.where(
          (event) => event.source == EnvironmentSource.androidCallback,
        ),
        hasLength(1),
      );

      elapsed = const Duration(seconds: 1);
      history.invalidateNetwork();
      expect(
        history.events.where(
          (event) => event.source == EnvironmentSource.androidCallback,
        ),
        hasLength(2),
      );
    },
  );

  test(
    'clear and recording changes fence observations and late event baselines',
    () {
      final history = NetworkEnvironmentHistory();
      addTearDown(history.dispose);
      history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.failure);
      final oldTicket = history.ticket;

      history.clear();
      expect(history.events, isEmpty);
      expect(history.accepts(oldTicket), isFalse);
      history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.success);

      final event = history.events.single;
      expect(event.recovery, isFalse);
      expect(
        event.comparable(
          EnvironmentField.dnsRefresh,
          elapsedNow: event.after.elapsed,
        ),
        isFalse,
      );
      expect(
        history.report('android'),
        contains('dnsRefresh=unknown -> success'),
      );
      expect(history.report('android'), isNot(contains('failure -> success')));

      history.setRecording(false);
      final countWhileDisabled = history.events.length;
      history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.failure);
      expect(history.events, hasLength(countWhileDisabled));
      history.setRecording(true);
      history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.success);
      expect(history.events, hasLength(countWhileDisabled + 1));
    },
  );

  test('expired observations cannot claim recovery or support comparison', () {
    var elapsed = Duration.zero;
    final history = NetworkEnvironmentHistory(elapsed: () => elapsed);
    addTearDown(history.dispose);

    history.observe(EnvironmentField.connection, EnvironmentValue.failure);
    elapsed = const Duration(minutes: 6);
    history.observe(EnvironmentField.connection, EnvironmentValue.success);

    final event = history.events.last;
    expect(event.recovery, isFalse);
    expect(
      event.comparable(EnvironmentField.connection, elapsedNow: elapsed),
      isFalse,
    );
  });

  test(
    'unverified proxy mode can replace stale runtime evidence with unknown',
    () {
      final history = NetworkEnvironmentHistory();
      addTearDown(history.dispose);
      history.observe(
        EnvironmentField.proxyMode,
        EnvironmentValue.global,
        source: EnvironmentSource.core,
      );
      history.observe(
        EnvironmentField.proxyMode,
        EnvironmentValue.unknown,
        source: EnvironmentSource.client,
      );

      expect(
        history.current.valueOf(EnvironmentField.proxyMode),
        EnvironmentValue.unknown,
      );
      expect(history.events.last.kind, EnvironmentEventKind.configuration);
    },
  );

  test(
    'comparison rejects evidence spanning runtime or privacy generations',
    () {
      for (final boundary in ['epoch', 'session', 'generation']) {
        final history = NetworkEnvironmentHistory();
        addTearDown(history.dispose);

        history.observe(EnvironmentField.connection, EnvironmentValue.failure);
        final before = history.current;

        switch (boundary) {
          case 'epoch':
            history.setRecording(false);
            history.setRecording(true);
            break;
          case 'session':
            history.bindRuntime(session: 1, generation: 0);
            break;
          case 'generation':
            history.bindRuntime(session: 0, generation: 1);
            break;
        }

        history.observe(EnvironmentField.connection, EnvironmentValue.success);
        final after = history.current;
        final event = NetworkEnvironmentEvent(
          sequence: 1,
          kind: EnvironmentEventKind.connection,
          source: EnvironmentSource.detection,
          before: before,
          after: after,
          changedField: EnvironmentField.connection,
        );

        expect(
          event.comparable(
            EnvironmentField.connection,
            elapsedNow: after.elapsed,
          ),
          isFalse,
          reason: '$boundary must fence before/after evidence comparison',
        );
        expect(event.recovery, isFalse);
      }
    },
  );

  test('comparison allows fresh evidence across a network revision', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);
    history.observeAccess([NetworkAccess.wifi]);
    history.observe(EnvironmentField.connection, EnvironmentValue.success);
    final before = history.current;

    history.observeAccess([NetworkAccess.mobile]);
    history.observe(
      EnvironmentField.connection,
      EnvironmentValue.failure,
      origin: history.ticket,
    );
    final after = history.current;
    final event = NetworkEnvironmentEvent(
      sequence: 1,
      kind: EnvironmentEventKind.connection,
      source: EnvironmentSource.detection,
      before: before,
      after: after,
      changedField: EnvironmentField.connection,
    );

    expect(before.ticket.revision, isNot(after.ticket.revision));
    expect(
      event.comparable(EnvironmentField.connection, elapsedNow: after.elapsed),
      isTrue,
    );
  });

  test('large access bursts remain bounded and preserve final transitions', () {
    final history = NetworkEnvironmentHistory(capacity: 200);
    addTearDown(history.dispose);

    for (var i = 0; i < 10000; i++) {
      history.observeAccess([
        i.isEven ? NetworkAccess.wifi : NetworkAccess.mobile,
      ]);
    }

    expect(history.events, hasLength(200));
    expect(history.events.last.after.access, [NetworkAccess.mobile]);
    expect(history.events.first.sequence, 9801);
  });

  test('correlation reports temporal context without causal claims', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);
    history.observeAccess([NetworkAccess.wifi]);
    history.observeAccess([NetworkAccess.mobile]);
    history.observe(EnvironmentField.connection, EnvironmentValue.failure);

    final event = history.events.last;
    final analysis = EnvironmentCorrelation.analyze(event, history.events);

    expect(analysis.concurrent, contains('access'));
    expect(analysis.possible, contains('NETWORK_CHANGE_CORRELATED'));
    expect(analysis.missing, contains('NO_CAUSAL_PROOF'));
    expect(analysis.missing, contains('NO_EXTRA_PROBES'));
  });

  test('safe report contains categories and fixed error codes only', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);
    history.observeAccess([NetworkAccess.wifi]);
    history.observe(EnvironmentField.dnsRefresh, EnvironmentValue.failure);

    final report = history.report('not-a-platform');
    expect(report, contains('Fluxora · unknown'));
    expect(report, contains('PRIVATE_DNS_REFRESH_FAILED'));
    expect(report, isNot(contains('SSID')));
    expect(report, isNot(contains('BSSID')));
    expect(report, isNot(contains('dns.google')));
  });

  test('runtime session boundaries are not service state changes', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    history.observe(EnvironmentField.service, EnvironmentValue.running);
    history.bindRuntime(session: 1, generation: 0);

    expect(history.events.last.kind, EnvironmentEventKind.session);
    expect(
      history.current.valueOf(EnvironmentField.service),
      EnvironmentValue.running,
    );
  });

  test('event confidence distinguishes system callbacks from observations', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    history.observeAccess(const [NetworkAccess.wifi]);
    history.observe(
      EnvironmentField.connection,
      EnvironmentValue.success,
      source: EnvironmentSource.detection,
    );

    expect(
      history.events.first.confidence,
      EnvironmentConfidence.systemReported,
    );
    expect(
      history.events.last.confidence,
      EnvironmentConfidence.directlyObserved,
    );
  });
}
