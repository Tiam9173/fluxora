import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';

TrackerInfo _event(String id) => TrackerInfo(
  id: id,
  start: DateTime.utc(2026),
  metadata: const Metadata(),
  chains: const [],
  rule: 'MATCH',
  rulePayload: '',
);

void main() {
  late ProviderContainer container;
  setUp(() {
    globalState.appState = AppState(
      viewSize: Size.zero,
      brightness: Brightness.dark,
      version: 1,
      requests: FixedList(maxLength),
      logs: FixedList(maxLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    container = ProviderContainer();
  });
  tearDown(() => container.dispose());

  test(
    'connection burst publishes once and retains ordered bounded history',
    () async {
      var updates = 0;
      container.listen(requestsProvider, (_, _) => updates++);
      final requests = container.read(requestsProvider.notifier);
      final old = container.read(requestsProvider);
      for (var i = 0; i < maxLength * 8; i++) {
        requests.addRequest(_event('$i'));
      }
      await Future<void>.delayed(Duration.zero);
      final result = container.read(requestsProvider).list;
      expect(updates, 1);
      expect(result.map((e) => e.id), [
        for (var i = maxLength * 7; i < maxLength * 8; i++) '$i',
      ]);
      expect(old.length, 0, reason: 'Published snapshots must not mutate');
    },
  );

  test(
    'clear discards queued history and preserves subsequent events',
    () async {
      final requests = container.read(requestsProvider.notifier);
      requests.addRequest(_event('old'));
      requests.clearRequests();
      requests.addRequest(_event('new'));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(requestsProvider).list.map((e) => e.id), ['new']);
    },
  );

  test('disposed history ignores its pending batch', () async {
    final detached = ProviderContainer();
    detached.read(requestsProvider.notifier).addRequest(_event('late'));
    detached.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(globalState.appState.requests.length, 0);
  });

  test('profile replacement discards the previous pending history', () async {
    final requests = container.read(requestsProvider.notifier);
    requests.addRequest(_event('previous-profile'));
    requests.value = FixedList(maxLength, list: [_event('restored')]);
    requests.addRequest(_event('current-profile'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(requestsProvider).list.map((e) => e.id), [
      'restored',
      'current-profile',
    ]);
  });

  test('a later turn produces another update and keeps earlier rows', () async {
    final requests = container.read(requestsProvider.notifier);
    requests.addRequest(_event('first'));
    await Future<void>.delayed(Duration.zero);
    final first = container.read(requestsProvider);
    requests.addRequest(_event('second'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(requestsProvider).list.map((e) => e.id), [
      'first',
      'second',
    ]);
    expect(first.length, 1);
  });
}
