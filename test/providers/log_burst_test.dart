import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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

  testWidgets('install links never reach the console, history, or export', (
    tester,
  ) async {
    const marker = 'synthetic-link-credential';
    const source = 'https://user:fake@fixture.invalid/$marker?token=$marker';
    final nested = Uri.https('outer.invalid', '/sub', {
      'url': source,
    }).toString();
    Uri install(String url) => Uri(
      scheme: 'fluxora',
      host: 'install-config',
      queryParameters: {'url': url},
    );
    final console = <String>[];
    final printBefore = debugPrint;
    final initBefore = globalState.isInit;
    try {
      debugPrint = (message, {wrapWidth}) => console.add(message ?? '');
      globalState.isInit = false;
      await handleInstallLink(install(source), (_) {});
      expect(console.join(), isNot(contains(marker)));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              return const SizedBox();
            },
          ),
        ),
      );
      var confirmed = false;
      final imported = <String>[];
      Future<void> confirm(String url) async {
        if (confirmed) imported.add(url);
      }

      await handleInstallLink(install(source), confirm);
      expect(imported, isEmpty);
      confirmed = true;
      await handleInstallLink(install(nested), confirm);
      await handleInstallLink(install('://$marker'), confirm);
      await handleInstallLink(
        install(source),
        (_) => throw FormatException(source),
      );
      expect(imported, [nested]);
      commonPrint.log('network failure: $source');
      await tester.pump();
      final messages = container
          .read(logsProvider)
          .list
          .map((l) => l.payload)
          .join();
      expect(messages, contains('invalid destination'));
      expect(messages, contains('FormatException'));
      expect(messages, contains('network failure'));
      for (final output in [
        console.join(),
        messages,
        utf8.decode(encodeLogExport(container.read(logsProvider).list)),
      ]) {
        expect(output, isNot(contains(marker)));
        expect(output, isNot(contains('fixture.invalid')));
        expect(output, isNot(contains('outer.invalid')));
      }
      globalState.appController.dispose();
    } finally {
      debugPrint = printBefore;
      globalState.isInit = initBefore;
    }
  });

  test(
    'both live and buffered payloads are sanitized before display or export',
    () async {
      const marker = 'synthetic-credential';
      const link = 'https://example.invalid/$marker?token=$marker';
      final history = [
        Log.app('history $link'),
        Log.app(Uri.encodeComponent(Uri.encodeComponent(link))),
        Log.app('Authorization: Bearer $marker'),
        Log.app('password=$marker'),
      ];
      globalState.appState.logs.add(history.first);
      final logs = container.read(logsProvider.notifier);
      expect(
        container.read(logsProvider).list.single.payload,
        isNot(contains(marker)),
      );
      logs.setLogs(history);
      logs.addLog(Log.app('TLS failed $link'));
      await Future<void>.delayed(Duration.zero);
      final rows = container.read(logsProvider).list;
      expect(rows.any((log) => log.message.contains('TLS failed')), isTrue);
      for (final log in rows) {
        expect(log.payload, isNot(contains(marker)));
      }
      expect(utf8.decode(encodeLogExport(history)), isNot(contains(marker)));
    },
  );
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
  test(
    'clearing logs invalidates queued and in-flight history snapshots',
    () async {
      final logs = container.read(logsProvider.notifier);
      logs.setLogs([Log.app('queued history')]);
      logs.clearLogs();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(logsProvider).list, isEmpty);

      final requestGeneration = logs.clearGeneration;
      logs.clearLogs();
      logs.addLog(Log.app('after clear'));
      logs.setLogs([
        Log.app('late history'),
      ], clearGeneration: requestGeneration);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(logsProvider).list.map((log) => log.message), [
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
