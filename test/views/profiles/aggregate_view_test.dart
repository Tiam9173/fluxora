import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/l10n_page_harness.dart';
import '../../support/phase_acceptance.dart';
import '../../support/recording_app_controller.dart';
import '../../support/render_capture.dart';

Future<void> _waitForStats(WidgetTester tester) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
  }
  fail('Aggregate statistics did not finish');
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await preferences.sharedPreferencesCompleter.future;
  });
  setUp(resetPhaseAcceptance);

  test('aggregate preview request guard rejects stale identities', () {
    final aggregate = Object();
    final source = Object();
    expect(
      isAggregatePreviewRequestCurrent(
        requestGeneration: 3,
        currentGeneration: 3,
        requestAggregateId: 'aggregate',
        currentAggregateId: 'aggregate',
        requestAggregateIdentity: aggregate,
        currentAggregateIdentity: aggregate,
        requestSourceIdentity: source,
        currentSourceIdentity: source,
      ),
      isTrue,
    );
    expect(
      isAggregatePreviewRequestCurrent(
        requestGeneration: 3,
        currentGeneration: 4,
        requestAggregateId: 'aggregate',
        currentAggregateId: 'aggregate',
        requestAggregateIdentity: aggregate,
        currentAggregateIdentity: aggregate,
        requestSourceIdentity: source,
        currentSourceIdentity: source,
      ),
      isFalse,
    );
    expect(
      isAggregatePreviewRequestCurrent(
        requestGeneration: 3,
        currentGeneration: 3,
        requestAggregateId: 'aggregate',
        currentAggregateId: 'aggregate',
        requestAggregateIdentity: aggregate,
        currentAggregateIdentity: Object(),
        requestSourceIdentity: source,
        currentSourceIdentity: source,
      ),
      isFalse,
    );
  });

  for (final width in [390.0, 1280.0]) {
    testWidgets('saved subscription statistics work without a core at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: 'base',
        scriptProps: const ScriptProps(
          currentId: 'script',
          scripts: [
            Script(
              id: 'script',
              label: 'Script',
              content: 'function main(c) { return c; }',
            ),
          ],
        ),
        aggregates: const [
          AggregateProfile(
            id: 'local-pool',
            name: 'Pool',
            profileId: 'generated',
            baseProfileId: 'base',
            memberIds: ['unavailable'],
          ),
        ],
        profiles: const [
          Profile(
            id: 'base',
            label: 'Local subscription',
            autoUpdateDuration: Duration(days: 1),
          ),
          Profile(
            id: 'unavailable',
            label: 'Missing subscription',
            autoUpdateDuration: Duration(days: 1),
          ),
        ],
      );
      await tester.runAsync(() async {
        final file = await globalState.config.profiles.first.getFile();
        await file.writeAsString(
          'proxies: [{name: Example, type: direct}]\nproxy-groups: [{name: Select, type: select, proxies: [Example]}]\nrules: ["MATCH,Select"]\n',
        );
      });
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'HarmonyOS_Sans'),
          localizationsDelegates: const [AppLocalizationDelegate()],
          supportedLocales: const [Locale('en')],
          home: RepaintBoundary(
            key: boundary,
            child: const Scaffold(
              body: AggregateView(aggregateId: 'local-pool'),
            ),
          ),
        ),
      );
      await _waitForStats(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('unavailable')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.aggregateStats(1, 1, 1)),
        findsOneWidget,
      );
      expect(find.text(appLocalizations.aggregateStatsFailed), findsOneWidget);
      expect(find.text(appLocalizations.aggregatePrefix), findsOneWidget);
      expect(find.text(appLocalizations.aggregateMemberScript), findsNothing);
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
        await captureFlutterFrame(
          tester,
          find.byKey(boundary),
          'build/ui_refinement/captures/aggregate-local-stats-${width.toInt()}.png',
        );
      }
    });
  }

  for (final mobile in [true, false]) {
    final form = mobile ? 'mobile' : 'desktop';
    testWidgets('search and repair an aggregate without activating it on $form', (
      tester,
    ) async {
      const names = ['日常订阅', '研发中心 · 海外与远程办公专用订阅', '旅行订阅'];
      final profiles = [
        for (final (i, name) in names.indexed)
          Profile(
            id: 'source-$i',
            label: name,
            autoUpdateDuration: const Duration(days: 1),
          ),
      ];
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: profiles.first.id,
        profiles: profiles,
        aggregates: const [
          AggregateProfile(
            id: 'home',
            name: '日常与办公',
            baseProfileId: 'source-0',
            memberIds: ['source-0', 'source-1', 'source-1', 'missing'],
          ),
          AggregateProfile(
            id: 'trip',
            name: '出差与旅行',
            baseProfileId: 'missing',
            memberIds: ['source-2'],
          ),
        ],
      ).withAggregateProfiles();
      await tester.runAsync(() async {
        for (final profile in profiles) {
          final file = await profile.getFile();
          await file.writeAsString(
            'proxies: [{name: Example, type: direct}]\nproxy-groups: [{name: Select, type: select, proxies: [Example]}]\nrules: ["MATCH,Select"]\n',
          );
        }
      });
      await pumpL10nPage(
        tester,
        const AggregateView(aggregateId: 'home'),
        locale: const Locale('zh', 'CN'),
        width: mobile ? 360 : 1024,
        brightness: mobile ? Brightness.dark : Brightness.light,
        scale: mobile ? 1.15 : 1,
        settle: false,
      );
      await _waitForStats(tester);
      await tester.pumpAndSettle();
      final aggregates = find.byKey(const ValueKey('aggregate-picker'));
      final base = find.byKey(const ValueKey('aggregate-base-picker'));
      final search = find.byKey(const ValueKey('choice-picker-search'));
      final panel = find.byType(mobile ? BottomSheet : Dialog);
      Finder option(String name) =>
          find.descendant(of: panel, matching: find.text(name));
      await captureL10nPage(tester, 'aggregate-$form');
      await tester.tap(aggregates);
      await tester.pumpAndSettle();
      expect(option(appLocalizations.aggregateDefault), findsOneWidget);
      expect(
        option('${appLocalizations.aggregateMembers} 1 · ${names.first}'),
        findsOneWidget,
      );
      await captureL10nPage(tester, 'aggregate-list-$form');
      await tester.enterText(search, '出差');
      await tester.pumpAndSettle();
      expect(option('日常与办公'), findsNothing);
      await tester.tap(option('出差与旅行'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: base,
          matching: find.text(appLocalizations.aggregateSourceMissing),
        ),
        findsOneWidget,
      );
      await captureL10nPage(tester, 'aggregate-missing-$form');
      await tester.tap(base);
      await tester.pumpAndSettle();
      expect(option('日常与办公'), findsNothing);
      expect(option('出差与旅行'), findsNothing);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(globalState.config.aggregates.last.baseProfileId, 'missing');
      await tester.tap(base);
      await tester.pumpAndSettle();
      await captureL10nPage(tester, 'aggregate-sources-$form');
      await tester.enterText(search, '研发');
      await tester.pumpAndSettle();
      await tester.tap(option(names[1]));
      final repaired = find.descendant(of: base, matching: find.text(names[1]));
      for (
        var attempt = 0;
        attempt < 100 && repaired.evaluate().isEmpty;
        attempt++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(repaired, findsOneWidget);
      final saved = await tester.runAsync(
        () => preferences.getConfig().timeout(const Duration(seconds: 3)),
      );
      expect(saved?.aggregates.last.baseProfileId, 'source-1');
      expect(saved?.aggregates.first.baseProfileId, 'source-0');
      expect(saved?.currentProfileId, 'source-0');
      await tester.tap(aggregates);
      await tester.pumpAndSettle();
      await tester.tap(option(appLocalizations.aggregateDefault));
      await tester.pumpAndSettle();
      expect(base, findsNothing);
      expect(globalState.config.currentProfileId, 'source-0');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('source-list option saves without reapplying the aggregate', (
    tester,
  ) async {
    globalState.config = Config(
      themeProps: defaultThemeProps,
      currentProfileId: 'base',
      profiles: const [
        Profile(
          id: 'base',
          label: 'Base',
          autoUpdateDuration: Duration(days: 1),
        ),
        Profile(
          id: 'member',
          label: 'Member',
          autoUpdateDuration: Duration(days: 1),
        ),
      ],
      aggregates: const [
        AggregateProfile(
          id: 'work',
          name: 'Work',
          baseProfileId: 'base',
          memberIds: ['member'],
        ),
      ],
    ).withAggregateProfiles();

    await pumpPhasePage(
      tester,
      const Scaffold(body: AggregateView(aggregateId: 'work')),
    );
    await _waitForStats(tester);
    final option = find.text(appLocalizations.aggregateHideSources);
    await tester.scrollUntilVisible(
      option,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final switchTile = find.ancestor(
      of: option,
      matching: find.byType(SwitchListTile),
    );
    expect(switchTile, findsOneWidget);
    expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
    for (final expected in [false, true]) {
      await tester.tap(switchTile);
      // saveConfig encodes on another isolate, outside the widget clock.
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        if (tester.widget<SwitchListTile>(switchTile).value == expected) break;
      }
      expect(tester.widget<SwitchListTile>(switchTile).value, expected);
      expect(globalState.config.aggregates.single.hideSourceProfiles, expected);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('aggregate source sync updates unique remote sources', (
    tester,
  ) async {
    final base = Profile(
      id: 'base',
      label: 'Base',
      url: 'https://example.invalid/base',
      autoUpdateDuration: const Duration(days: 1),
    );
    final member = Profile(
      id: 'member',
      label: 'Member',
      url: 'https://example.invalid/member',
      autoUpdateDuration: const Duration(days: 1),
    );
    final local = Profile(
      id: 'local',
      label: 'Local',
      autoUpdateDuration: const Duration(days: 1),
    );
    final updating = Profile(
      id: 'updating',
      label: 'Already updating',
      url: 'https://example.invalid/updating',
      autoUpdateDuration: const Duration(days: 1),
      isUpdating: true,
    );
    globalState.config = Config(
      themeProps: defaultThemeProps,
      currentProfileId: 'base',
      profiles: [base, member, local, updating],
      aggregates: const [
        AggregateProfile(
          id: 'work',
          name: 'Work',
          baseProfileId: 'base',
          memberIds: ['member', 'member', 'local', 'updating', 'missing'],
        ),
      ],
    );
    await tester.runAsync(() async {
      for (final profile in [base, member, local, updating]) {
        final file = await profile.getFile();
        await file.writeAsString(
          'proxies: [{name: Example, type: direct}]\n'
          'proxy-groups: []\nrules: []\n',
        );
      }
    });
    await pumpPhasePage(tester, const AggregateView(aggregateId: 'work'));
    await _waitForStats(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AggregateView)),
    );
    final controller = globalState.appController as RecordingAppController;
    final updated = <String>[];
    controller.onProfileUpdate = (profile) async {
      updated.add(profile.id);
      expect(
        container
            .read(profilesProvider)
            .singleWhere((item) => item.id == profile.id)
            .isUpdating,
        isTrue,
      );
      if (profile.id == 'member') {
        final file = await profile.getFile();
        await file.writeAsString(
          'proxies: [{name: A, type: direct}, {name: B, type: direct}]\n'
          'proxy-groups: []\nrules: []\n',
        );
      }
    };

    final syncButton = find.byKey(const ValueKey('aggregate-source-sync'));
    await tester.ensureVisible(syncButton);
    await tester.tap(syncButton);
    for (var attempt = 0; attempt < 100; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      final button = tester.widget<IconButton>(syncButton);
      if (button.onPressed != null &&
          button.icon is Icon &&
          (button.icon as Icon).icon == Icons.refresh) {
        break;
      }
    }
    await tester.pumpAndSettle();

    expect(updated, ['base', 'member']);
    expect(
      container
          .read(profilesProvider)
          .singleWhere((item) => item.id == 'base')
          .isUpdating,
      isFalse,
    );
    expect(
      container
          .read(profilesProvider)
          .singleWhere((item) => item.id == 'member')
          .isUpdating,
      isFalse,
    );
    expect(find.text(appLocalizations.aggregateStats(2, 0, 0)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders aggregate modes and custom switches', (tester) async {
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: const [],
      aggregateMode: AggregateMode.custom,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizationDelegate()],
        supportedLocales: const [Locale('en')],
        home: const Scaffold(body: AggregateView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Merge mode'), findsOneWidget);
    expect(find.text('Node pool'), findsOneWidget);
    expect(find.text('Full merge'), findsNothing);
    expect(find.text('Script timing'), findsNothing);
    expect(
      find.text(appLocalizations.aggregateMergeMemberScripts),
      findsNothing,
    );
    expect(find.text(appLocalizations.aggregateMemberScript), findsNothing);
    expect(find.text('Custom merge'), findsOneWidget);
    expect(
      find.text('Single aggregate group (including current subscription)'),
      findsOneWidget,
    );
  });
}
