import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
    'a burst publishes one update while retaining ordered recent logs',
    () async {
      var updates = 0;
      container.listen(logsProvider, (_, _) {
        updates++;
      });
      final logs = container.read(logsProvider.notifier);
      final clock = Stopwatch()..start();
      for (var i = 0; i < maxLength * 2; i++) {
        logs.addLog(Log.app('event-$i'));
      }
      await Future<void>.delayed(Duration.zero);
      clock.stop();
      final result = container.read(logsProvider).list;
      // ignore: avoid_print
      print(
        'Log burst: ${maxLength * 2} events, $updates notifications, ${clock.elapsedMicroseconds} us',
      );
      expect(result, hasLength(maxLength));
      expect(result.first.message, 'event-$maxLength');
      expect(result.last.message, 'event-${maxLength * 2 - 1}');
      expect(updates, 1);
    },
  );
  test(
    'clearing logs drops queued entries and keeps subsequent ones',
    () async {
      final logs = container.read(logsProvider.notifier);
      logs.addLog(Log.app('before clear'));
      logs.clearLogs();
      logs.addLog(Log.app('after clear'));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(logsProvider).list.map((l) => l.message), [
        'after clear',
      ]);
    },
  );
  test('loading history retains live app logs in the same turn', () async {
    final logs = container.read(logsProvider.notifier);
    logs.addLog(Log.app('first'));
    logs.setLogs([Log.app('history')]);
    logs.addLog(Log.app('last'));
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(logsProvider).list.map((l) => l.message),
      containsAll(['first', 'history', 'last']),
    );
  });
  test('a disposed provider ignores a queued burst', () async {
    final detached = ProviderContainer();
    detached.read(logsProvider.notifier).addLog(Log.app('disposed'));
    detached.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(globalState.appState.logs.length, 0);
  });
}
