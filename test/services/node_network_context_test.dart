import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('fluxora-node-network-');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('attributes a sample only when one physical access type is known', () {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    for (final (access, expected) in [
      ([NetworkAccess.wifi], NetworkContext.wifi),
      ([NetworkAccess.mobile], NetworkContext.mobile),
      ([NetworkAccess.ethernet], NetworkContext.ethernet),
      ([NetworkAccess.vpn], NetworkContext.uncertain),
      ([NetworkAccess.wifi, NetworkAccess.vpn], NetworkContext.uncertain),
      ([NetworkAccess.wifi, NetworkAccess.ethernet], NetworkContext.uncertain),
      ([NetworkAccess.none], NetworkContext.unknown),
      ([NetworkAccess.unknown], NetworkContext.unknown),
    ]) {
      history.observeAccess(access);
      expect(history.contextFor(history.ticket), expected, reason: '$access');
    }
  });

  test('old and invalid network fields load as unknown', () async {
    final key = _key();
    final path = '${temp.path}${Platform.pathSeparator}quality.json';
    final now = DateTime.now().toUtc();
    await File(path).writeAsString(
      jsonEncode({
        'version': NodeQualityHistory.schemaVersion,
        'samples': {
          _digest(key): [
            {'at': now.toIso8601String(), 'ms': 40, 'timedOut': false},
            {
              'at': now.toIso8601String(),
              'ms': 45,
              'timedOut': false,
              'network': null,
            },
            {
              'at': now.toIso8601String(),
              'ms': 50,
              'timedOut': false,
              'network': 'unrecognized-value',
            },
          ],
        },
      }),
    );

    final store = NodeQualityHistory(filePathOverride: path);
    addTearDown(store.dispose);
    final summary = await store.read(key, now: now);

    expect(summary.samples, hasLength(3));
    expect(
      summary.samples.map((sample) => sample.network),
      everyElement(NetworkContext.unknown),
    );
  });

  test(
    'a network change during a test makes its network attribution uncertain',
    () async {
      final key = _key();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final environment = NetworkEnvironmentHistory();
      addTearDown(environment.dispose);
      environment.observeAccess([NetworkAccess.wifi]);
      final testStarted = environment.ticket;

      environment.observeAccess([NetworkAccess.mobile]);
      final store = NodeQualityHistory(
        filePathOverride: path,
        environmentHistory: environment,
      );
      addTearDown(store.dispose);
      await store.record(
        key,
        _result(key, 45),
        network: NetworkContext.wifi,
        environment: testStarted,
      );

      final summary = await store.read(key);
      expect(summary.samples.single.network, NetworkContext.uncertain);
      expect(
        environment.events.where(
          (event) => event.kind == EnvironmentEventKind.nodeTest,
        ),
        isEmpty,
        reason: 'A late result is history, not evidence for the new network.',
      );
    },
  );

  test(
    'same-type callback, runtime generation, and clear retire old tickets',
    () async {
      final key = _key();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final environment = NetworkEnvironmentHistory();
      addTearDown(environment.dispose);
      environment.observeAccess([NetworkAccess.wifi]);
      var ticket = environment.ticket;
      environment.observeAccess([NetworkAccess.wifi]);
      expect(environment.contextFor(ticket), NetworkContext.uncertain);

      ticket = environment.ticket;
      environment.bindRuntime(session: 1, generation: 1);
      expect(environment.contextFor(ticket), NetworkContext.uncertain);

      ticket = environment.ticket;
      environment.clear();
      expect(environment.events, isEmpty);

      final store = NodeQualityHistory(
        filePathOverride: path,
        environmentHistory: environment,
      );
      addTearDown(store.dispose);
      await store.record(
        key,
        _result(key, 50),
        network: NetworkContext.wifi,
        environment: ticket,
      );

      final summary = await store.read(key);
      expect(summary.samples.single.network, NetworkContext.uncertain);
      expect(environment.events, isEmpty);
    },
  );

  test('a valid measurement records its actual network once', () async {
    final key = _key();
    final environment = NetworkEnvironmentHistory();
    addTearDown(environment.dispose);
    environment.observeAccess([NetworkAccess.ethernet]);
    final ticket = environment.ticket;
    final store = NodeQualityHistory(
      filePathOverride: '${temp.path}${Platform.pathSeparator}quality.json',
      environmentHistory: environment,
    );
    addTearDown(store.dispose);

    await store.record(key, _result(key, 38), environment: ticket);

    expect(
      (await store.read(key)).samples.single.network,
      NetworkContext.ethernet,
    );
    expect(
      environment.events.where(
        (event) => event.kind == EnvironmentEventKind.nodeTest,
      ),
      hasLength(1),
    );
  });
}

DelayHistoryKey _key() => (
  profileId: 'profile',
  generation: 1,
  sourceId: null,
  group: 'Proxy',
  provider: null,
  revision: null,
  name: 'example node',
  url: 'https://example.invalid/test',
);

Delay _result(DelayHistoryKey key, int value) =>
    Delay(name: key.name, url: key.url, value: value);

String _digest(DelayHistoryKey key) => sha256
    .convert(
      utf8.encode(
        jsonEncode([
          key.profileId,
          key.sourceId,
          key.group,
          key.provider,
          key.name,
          key.url,
        ]),
      ),
    )
    .toString();
