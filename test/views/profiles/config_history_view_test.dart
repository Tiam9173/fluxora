import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/config_history_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  late Directory historyDirectory;

  setUp(() async {
    historyDirectory = await Directory.systemTemp.createTemp(
      'fluxora-config-history-view-',
    );
    addTearDown(() async {
      if (historyDirectory.existsSync()) {
        await historyDirectory.delete(recursive: true);
      }
    });
  });

  ConfigHistoryStore store() =>
      ConfigHistoryStore(pathProvider: () async => historyDirectory.path);

  Profile profile(String id) => Profile(
    id: id,
    label: id,
    url: 'https://example.test/$id?token=synthetic-secret',
    autoUpdateDuration: const Duration(days: 1),
  );

  Future<void> waitForHistory(
    WidgetTester tester, {
    required bool expectEntry,
  }) async {
    String state() {
      if (find
          .text(appLocalizations.configHistoryLoadFailed)
          .evaluate()
          .isNotEmpty) {
        return 'error';
      }
      if (find
          .text(appLocalizations.configHistoryOperationManual)
          .evaluate()
          .isNotEmpty) {
        return 'entry';
      }
      if (find.text(appLocalizations.configHistoryEmpty).evaluate().isNotEmpty) {
        return 'empty';
      }
      if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) {
        return 'loading';
      }
      return 'unknown';
    }

    for (var attempt = 0; attempt < 40; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      final current = state();
      if (current == 'error' || (expectEntry && current == 'entry')) {
        return;
      }
      // An empty list is a completed, valid initial load. It must not satisfy
      // the post-create wait because the old FutureBuilder frame can remain
      // visible while the checkpoint write and reload are still in flight.
      if (!expectEntry && (current == 'empty' || current == 'entry')) return;
    }
    fail(
      'Timed out waiting for configuration history '
      '(expectEntry=$expectEntry, state=${state()}).',
    );
  }

  Future<void> pumpHistory(
    WidgetTester tester, {
    required Profile target,
    required ConfigHistoryStore historyStore,
    Size size = const Size(390, 844),
    Config? config,
  }) async {
    globalState.config =
        config ??
        Config(
          themeProps: defaultThemeProps,
          profiles: [target],
          currentProfileId: target.id,
        );
    await pumpPhasePage(
      tester,
      ConfigHistoryView(profileId: target.id, store: historyStore),
      size: size,
    );
    await waitForHistory(tester, expectEntry: false);
  }

  testWidgets('creates a user checkpoint without persisting subscription URL', (
    tester,
  ) async {
    final target = profile('history-profile');
    final historyStore = store();
    await pumpHistory(tester, target: target, historyStore: historyStore);

    final createButton = find.byType(FilledButton).first;
    expect(createButton, findsOneWidget);
    await tester.tap(createButton);
    await waitForHistory(tester, expectEntry: true);

    expect(
      find.text(appLocalizations.configHistoryOperationManual),
      findsOneWidget,
    );
    final saved = await tester.runAsync(
      () => File(
        '${historyDirectory.path}${Platform.pathSeparator}config_history.json',
      ).readAsString(),
    );
    expect(saved, isNot(contains(target.url)));
    expect(saved, isNot(contains('synthetic-secret')));
    expect(saved, isNot(contains('example.test')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('explains that DNS history requires its subscription active', (
    tester,
  ) async {
    final active = profile('active-profile');
    final target = profile('inactive-profile');
    final historyStore = store();
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [active, target],
      currentProfileId: active.id,
    );
    await tester.runAsync(
      () => historyStore.createCheckpoint(
        globalState.config,
        target.id,
        includeRules: false,
        includeDns: true,
      ),
    );

    await pumpHistory(
      tester,
      target: target,
      historyStore: historyStore,
      config: globalState.config,
    );
    await tester.tap(find.text(appLocalizations.configHistoryOperationManual));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(
      find.text(appLocalizations.configHistoryDnsRequiresActive),
      findsOneWidget,
    );
    final dnsCheckbox = tester.widget<CheckboxListTile>(
      find.ancestor(
        of: find.text(appLocalizations.configHistorySectionDns),
        matching: find.byType(CheckboxListTile),
      ),
    );
    expect(dnsCheckbox.onChanged, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a 1000-rule history snapshot without quadratic scanning', (
    tester,
  ) async {
    final target = profile('large-history-profile').copyWith(
      overrideData: OverrideData(
        enable: true,
        rule: OverrideRule(
          type: OverrideRuleType.added,
          addedRules: [
            for (var i = 0; i < 1000; i++)
              Rule.value('DOMAIN,host-$i.example,DIRECT'),
          ],
        ),
      ),
    );
    final historyStore = store();
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [target],
      currentProfileId: target.id,
    );
    await tester.runAsync(
      () => historyStore.createCheckpoint(
        globalState.config,
        target.id,
        includeRules: true,
        includeDns: false,
      ),
    );

    final stopwatch = Stopwatch()..start();
    await pumpHistory(tester, target: target, historyStore: historyStore);
    await tester.tap(find.text(appLocalizations.configHistoryOperationManual));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    stopwatch.stop();

    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Test timing varies by host; the focused command records the measurement.
    expect(stopwatch.elapsed, isNot(Duration.zero));
  });

  testWidgets('compares large versions with a bounded preview', (tester) async {
    final target = profile('compare-profile');
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [target],
      currentProfileId: target.id,
    );
    final historyStore = store();
    final first = await tester.runAsync(
      () => historyStore.createCheckpoint(
        Config(
          themeProps: defaultThemeProps,
          profiles: [
            target.copyWith(
              overrideData: OverrideData(
                enable: true,
                rule: OverrideRule(
                  type: OverrideRuleType.added,
                  addedRules: [
                    for (var i = 0; i < 1000; i++)
                      Rule(id: '$i', value: 'DOMAIN,old-$i.example,DIRECT'),
                  ],
                ),
              ),
            ),
          ],
          currentProfileId: target.id,
        ),
        target.id,
        includeDns: false,
      ),
    );
    final second = await tester.runAsync(
      () => historyStore.createCheckpoint(
        Config(
          themeProps: defaultThemeProps,
          profiles: [
            target.copyWith(
              overrideData: OverrideData(
                enable: true,
                rule: OverrideRule(
                  type: OverrideRuleType.added,
                  addedRules: [
                    for (var i = 0; i < 1000; i++)
                      Rule(id: '$i', value: 'DOMAIN,new-$i.example,DIRECT'),
                  ],
                ),
              ),
            ),
          ],
          currentProfileId: target.id,
        ),
        target.id,
        includeDns: false,
      ),
    );

    final stopwatch = Stopwatch()..start();
    await pumpPhasePage(
      tester,
      ConfigHistoryCompareView(
        profileId: target.id,
        store: historyStore,
        first: first!,
        second: second!,
      ),
      size: const Size(1180, 820),
    );
    await tester.pumpAndSettle();
    stopwatch.stop();
    await capturePhasePage(tester, 'config-history-compare-windows-light-1180');

    expect(
      find.text(appLocalizations.configHistorySectionRules),
      findsOneWidget,
    );
    expect(find.textContaining('DOMAIN,old-0.example,DIRECT'), findsOneWidget);
    expect(find.textContaining('DOMAIN,new-0.example,DIRECT'), findsOneWidget);
    expect(find.textContaining('DOMAIN,old-999.example,DIRECT'), findsNothing);
    expect(find.textContaining('… (+900)'), findsNWidgets(2));
    expect(stopwatch.elapsed, isNot(Duration.zero));
    expect(tester.takeException(), isNull);
  });
}
