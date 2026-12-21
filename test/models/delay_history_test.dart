import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';

void main() {
  final now = DateTime.utc(2026, 1, 1);
  DelayHistoryKey key({
    String profile = 'p',
    String? source,
    String name = 'node',
    int generation = 1,
    String? provider,
    DateTime? revision,
    String url = 'test',
  }) => (
    profileId: profile,
    sourceId: source,
    name: name,
    generation: generation,
    provider: provider,
    revision: revision,
    url: url,
    group: null,
  );
  Delay result(int? n, {bool? timedOut}) =>
      Delay(name: 'node', url: 'test', value: n, timedOut: timedOut);

  test('history isolates target identity and requires a confirmed timeout', () {
    final store = DelayHistory();
    for (final v in [
      result(40),
      result(-1),
      result(11),
      result(-1, timedOut: true),
      result(null),
      result(0),
      result(65535),
    ]) {
      store.record(key(), v, now: now);
    }
    store.record(null, result(15), now: now);
    store.record(key(), result(30).copyWith(name: 'other'), now: now);
    store.record(key(), result(30).copyWith(url: 'other'), now: now);
    final summary = store.read(key(), now: now);
    expect(summary.samples, hasLength(5));
    expect(summary.successes, 2);
    expect(summary.timeouts, 1);
    expect(summary.inconclusive, 2);
    expect(summary.median, 25.5);
    for (final other in [
      key(profile: 'p2'),
      key(source: 'source'),
      key(name: 'new'),
      key(provider: 'network'),
      key(revision: now),
      key(generation: 2),
      key(url: 'other'),
    ]) {
      expect(store.read(other, now: now).samples, isEmpty);
    }
    expect(
      store.read(key(), now: now.add(DelayHistory.window)).samples,
      hasLength(5),
    );
    expect(
      store.read(key(), now: now.add(const Duration(minutes: 31))).samples,
      isEmpty,
    );
  });

  test(
    'history bounds both cardinality and samples and never invents a value',
    () {
      final store = DelayHistory(capacity: 2);
      store.record(key(), result(-1, timedOut: true), now: now);
      expect(store.read(key(), now: now).median, isNull);
      for (var i = 1; i <= 24; i++) {
        store.record(key(), result(i), now: now);
      }
      final latest = store.read(key(), now: now);
      expect(latest.samples, hasLength(12));
      expect(latest.samples.first.ms, 13);
      expect(latest.median, 18.5);
      store.record(key(profile: 'b'), result(9), now: now);
      store.record(key(profile: 'c'), result(15), now: now);
      expect(store.read(key(), now: now).samples, isEmpty);
      store.clear(key(profile: 'b'));
      expect(store.read(key(profile: 'b'), now: now).samples, isEmpty);
      expect(store.read(key(profile: 'c'), now: now).median, 15);
      store.reset();
      expect(store.read(key(profile: 'c'), now: now).samples, isEmpty);
    },
  );

  test(
    'provider collisions, incomplete metadata and in-flight updates are excluded',
    () {
      final provider = ExternalProvider(
        name: 'remote',
        type: 'Proxy',
        count: 1,
        vehicleType: 'HTTP',
        updateAt: now,
        proxies: const [
          {'name': 'node'},
        ],
      );
      DelayHistoryKey? lookup(List<ExternalProvider> sources) =>
          DelaySources(sources).key(
            profileId: 'p',
            generation: 1,
            name: 'node',
            url: 'test',
            group: null,
          );
      expect(lookup([provider]), key(provider: 'remote', revision: now));
      expect(lookup([provider, provider.copyWith(name: 'other')]), isNull);
      expect(lookup([provider.copyWith(isUpdating: true)]), isNull);
      expect(lookup([provider.copyWith(proxies: null)]), isNull);
      expect(lookup([provider.copyWith(proxies: const [])]), isNull);
      expect(lookup([provider.copyWith(type: 'Rule')]), key());
    },
  );
}
