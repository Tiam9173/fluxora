import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/common/tokens/fluxora_material.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/message_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_sync.dart';
import 'package:fluxora/views/profiles/profile_sync_feedback.dart';
import 'package:fluxora/views/profiles/subscription_changes_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';

const _source = Profile(
  id: 'synthetic-source',
  label: 'Synthetic subscription',
  url: 'https://example.invalid/subscription',
  autoUpdateDuration: Duration.zero,
);

const _successfulSource = Profile(
  id: 'synthetic-success',
  label: 'Synthetic successful subscription',
  url: 'https://example.invalid/success',
  autoUpdateDuration: Duration.zero,
);

const _failedSource = Profile(
  id: 'synthetic-failure',
  label: 'Synthetic failed subscription',
  url: 'https://example.invalid/failure',
  autoUpdateDuration: Duration.zero,
);

class _InsightsRecordingController extends RecordingAppController {
  _InsightsRecordingController(super.context, super.ref);

  Future<SubscriptionChangeSummary?> Function(Profile profile)? onInsights;

  @override
  Future<SubscriptionChangeSummary?> updateProfileWithInsights(
    Profile profile, {
    bool validate = true,
  }) async {
    final callback = onInsights;
    if (callback != null) return callback(profile);
    return super.updateProfileWithInsights(profile, validate: validate);
  }
}

SubscriptionChangeSummary _changeSummary(String label, int added) =>
    SubscriptionChangeSummary(
      status: SubscriptionChangeStatus.compared,
      beforeCount: 0,
      afterCount: added,
      added: added,
      removed: 0,
      modified: 0,
      renamed: 0,
      unchanged: 0,
      changes: [
        SubscriptionNodeChange(
          kind: SubscriptionChangeKind.added,
          label: label,
        ),
      ],
    );

Future<void> _closeChangeDetails(WidgetTester tester) async {
  final context = tester.element(find.byType(SubscriptionChangesPanel));
  Navigator.of(context).pop();
  await tester.pumpAndSettle();
}

ProfileSyncReport _failure() => ProfileSyncReport([
  ProfileSyncItem(
    id: _source.id,
    label: profileSyncSafeLabel(_source.label),
    requestKey: profileSyncRequestKey(_source),
    status: ProfileSyncStatus.failed,
    issue: ProfileSyncIssue.network,
  ),
]);

Future<void> _pumpSyncApp(
  WidgetTester tester,
  List<Profile> profiles, {
  RecordingAppController Function(BuildContext, WidgetRef)? controllerFactory,
}) async {
  final previousAppState = globalState.appState;
  final previousController = globalState.hasAppController
      ? globalState.appController
      : null;
  final previousInit = globalState.isInit;
  addTearDown(() {
    globalState.appState = previousAppState;
    if (previousController != null) {
      globalState.appController = previousController;
    }
    globalState.isInit = previousInit;
  });
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  globalState.appState = globalState.appState.copyWith(
    viewSize: const Size(390, 844),
    brightness: Brightness.light,
  );
  globalState.config = globalState.config.copyWith(profiles: profiles);
  var controllerBound = false;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        builder: (context, child) => MessageManager(child: child!),
        theme: fluxoraMaterialTheme(
          ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            fontFamily: 'HarmonyOS_Sans',
          ),
          FluxoraSurfaceStyle.hybrid,
        ),
        home: Consumer(
          builder: (context, ref, _) {
            if (!controllerBound) {
              controllerBound = true;
              globalState.appController =
                  controllerFactory?.call(context, ref) ??
                  RecordingAppController(context, ref);
            }
            return Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => FilledButton(
                    key: const ValueKey('start-synthetic-profile-sync'),
                    onPressed: () => syncProfileSources(context, profiles),
                    child: const Text('Start synthetic sync'),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

Future<void> _openSyncResult(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('start-synthetic-profile-sync')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  expect(find.text(AppLocalizations.current.details), findsOneWidget);
  await tester.tap(find.text(AppLocalizations.current.details));
  await tester.pumpAndSettle();
  expect(
    find.byKey(const ValueKey('profile-sync-result-list')),
    findsOneWidget,
  );
  // The transient completion notification owns a three-second timer.
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializePhaseAcceptance();
    resetPhaseAcceptance();
  });

  test(
    'provider sessions isolate work and expire on container disposal',
    () async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      globalState.config = previous.copyWith(profiles: [_source]);
      final first = ProviderContainer();
      final second = ProviderContainer();
      final a = first.read(profileSyncSessionProvider);
      final b = second.read(profileSyncSessionProvider);
      final tokens = a.capture([_source]);
      expect(identical(a.queue, b.queue), isFalse);
      expect(
        a.isCurrent(_source.id, profileSyncRequestKey(_source), tokens),
        isTrue,
      );
      first.dispose();
      expect(a.disposed, isTrue);
      expect(
        a.isCurrent(_source.id, profileSyncRequestKey(_source), tokens),
        isFalse,
      );
      expect(
        a.normalize(_failure(), tokens).items.single.status,
        ProfileSyncStatus.changed,
      );
      expect(b.disposed, isFalse);
      second.dispose();
    },
  );

  for (final edited in [false, true]) {
    testWidgets(
      'container disposal releases ${edited ? 'edited' : 'unchanged'} source busy without clearing a new task',
      (tester) async {
        final previous = globalState.config;
        addTearDown(() => globalState.config = previous);
        await _pumpSyncApp(tester, [_source]);
        final oldController =
            globalState.appController as RecordingAppController;
        final oldEntered = Completer<void>();
        final oldGate = Completer<void>();
        oldController.onProfileUpdate = (_) async {
          oldEntered.complete();
          await oldGate.future;
        };
        final oldContext = tester.element(
          find.byKey(const ValueKey('start-synthetic-profile-sync')),
        );
        final oldSession = ProviderScope.containerOf(
          oldContext,
        ).read(profileSyncSessionProvider);
        final oldTask = syncProfileSources(oldContext, [_source]);
        Future<void>? newTask;
        final newGate = Completer<void>();
        try {
          await oldEntered.future;
          expect(globalState.config.profiles.single.isUpdating, isTrue);
          if (edited) {
            ProviderScope.containerOf(oldContext)
                .read(profilesProvider.notifier)
                .updateProfile(
                  _source.id,
                  (profile) => profile.copyWith(label: 'Synthetic renamed'),
                );
          }
          await tester.pumpWidget(const SizedBox());
          expect(oldSession.disposed, isTrue);
          expect(globalState.config.profiles.single.isUpdating, isFalse);

          await _pumpSyncApp(tester, globalState.config.profiles);
          final newController =
              globalState.appController as RecordingAppController;
          final newEntered = Completer<void>();
          newController.onProfileUpdate = (_) async {
            newEntered.complete();
            await newGate.future;
          };
          final newContext = tester.element(
            find.byKey(const ValueKey('start-synthetic-profile-sync')),
          );
          final newContainer = ProviderScope.containerOf(newContext);
          newTask = syncProfileSources(newContext, [_source]);
          await newEntered.future;
          oldGate.complete();
          await oldTask;
          expect(newContainer.read(profilesProvider).single.isUpdating, isTrue);
          expect(globalState.config.profiles.single.isUpdating, isTrue);

          newGate.complete();
          await newTask;
          expect(
            newContainer.read(profilesProvider).single.isUpdating,
            isFalse,
          );
          expect(globalState.config.profiles.single.isUpdating, isFalse);
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 4));
          expect(tester.takeException(), isNull);
        } finally {
          if (!oldGate.isCompleted) oldGate.complete();
          if (!newGate.isCompleted) newGate.complete();
          await Future.wait([oldTask, ?newTask]);
          await tester.pump(const Duration(seconds: 4));
        }
      },
    );
  }

  testWidgets('disposing a container preserves a recreated source busy flag', (
    tester,
  ) async {
    final previous = globalState.config;
    addTearDown(() => globalState.config = previous);
    await _pumpSyncApp(tester, [_source]);
    final controller = globalState.appController as RecordingAppController;
    final gate = Completer<void>();
    final entered = Completer<void>();
    controller.onProfileUpdate = (_) async {
      entered.complete();
      await gate.future;
    };
    final context = tester.element(
      find.byKey(const ValueKey('start-synthetic-profile-sync')),
    );
    final container = ProviderScope.containerOf(context);
    final task = syncProfileSources(context, [_source]);
    try {
      await entered.future;
      final notifier = container.read(profilesProvider.notifier);
      notifier.deleteProfileById(_source.id);
      final replacement = _source.copyWith(
        label: 'Synthetic new entity',
        isUpdating: true,
      );
      notifier.setProfile(replacement);
      await tester.pumpWidget(const SizedBox());
      expect(globalState.config.profiles.single.isUpdating, isTrue);
      expect(globalState.config.profiles.single.label, replacement.label);
      gate.complete();
      await task;
      expect(globalState.config.profiles.single.isUpdating, isTrue);
      expect(globalState.config.profiles.single.label, replacement.label);
      expect(tester.takeException(), isNull);
    } finally {
      if (!gate.isCompleted) gate.complete();
      await task;
      await tester.pump(const Duration(seconds: 4));
    }
  });

  testWidgets(
    'deduplicated sequential notification remains bound to its original batch',
    (tester) async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      final first = _failedSource.copyWith(id: 'first-failure');
      final second = _failedSource.copyWith(
        id: 'second-failure',
        label: 'Synthetic latest subscription',
        url: 'https://example.invalid/latest',
      );
      await _pumpSyncApp(tester, [first, second]);
      final controller = globalState.appController as RecordingAppController;
      final calls = <String>[];
      controller.onProfileUpdate = (profile) async {
        calls.add(profile.id);
        if (calls.length <= 2) throw StateError('synthetic update failure');
      };
      final context = tester.element(
        find.byKey(const ValueKey('start-synthetic-profile-sync')),
      );

      await syncProfileSources(context, [first]);
      await tester.pump(const Duration(seconds: 1));
      await syncProfileSources(context, [second]);
      await tester.pump();
      expect(find.text(AppLocalizations.current.details), findsOneWidget);
      await tester.tap(find.text(AppLocalizations.current.details));
      await tester.pumpAndSettle();

      final panel = tester.widget<ProfileSyncResultPanel>(
        find.byType(ProfileSyncResultPanel),
      );
      expect(panel.report.items.single.id, first.id);
      await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
      await tester.pumpAndSettle();
      expect(calls, [first.id, second.id, first.id]);
      expect(
        find.text(AppLocalizations.current.syncSummary(1, 1, 0, 0)),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'successful change notification opens the summary from its own batch',
    (tester) async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      final first = _successfulSource.copyWith(id: 'change-first');
      final second = _successfulSource.copyWith(
        id: 'change-second',
        label: 'Synthetic second subscription',
      );
      await _pumpSyncApp(
        tester,
        [first, second],
        controllerFactory: (context, ref) =>
            _InsightsRecordingController(context, ref)
              ..onInsights = (profile) async => _changeSummary(
                profile.id == first.id
                    ? 'First batch node'
                    : 'Second batch node',
                1,
              ),
      );
      final context = tester.element(
        find.byKey(const ValueKey('start-synthetic-profile-sync')),
      );

      await syncProfileSources(context, [first]);
      await tester.pump(const Duration(seconds: 1));
      await syncProfileSources(context, [second]);
      await tester.pump();
      expect(find.text(AppLocalizations.current.changesView), findsOneWidget);
      await tester.tap(find.text(AppLocalizations.current.changesView));
      await tester.pumpAndSettle();

      final panel = tester.widget<ProfileSyncResultPanel>(
        find.byType(ProfileSyncResultPanel),
      );
      expect(panel.report.items.single.id, first.id);
      await tester.tap(find.byKey(ValueKey('profile-sync-result-${first.id}')));
      await tester.pumpAndSettle();
      final changes = tester.widget<SubscriptionChangesPanel>(
        find.byType(SubscriptionChangesPanel),
      );
      expect(changes.summary.changes.single.label, 'First batch node');
      expect(changes.summary.added, 1);
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'real sync result retries only failed sources and updates its summary',
    (tester) async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      await _pumpSyncApp(
        tester,
        [_successfulSource, _failedSource],
        controllerFactory: (context, ref) =>
            _InsightsRecordingController(context, ref),
      );
      final controller =
          globalState.appController as _InsightsRecordingController;
      final calls = <String>[];
      var failOnce = true;
      controller.onInsights = (profile) async {
        calls.add(profile.id);
        if (profile.id == _failedSource.id && failOnce) {
          failOnce = false;
          throw StateError('synthetic update failure');
        }
        return _changeSummary(
          profile.id == _successfulSource.id
              ? 'Retained successful change'
              : 'Retried failure change',
          profile.id == _successfulSource.id ? 2 : 3,
        );
      };

      await _openSyncResult(tester);
      expect(calls.where((id) => id == _successfulSource.id), hasLength(1));
      expect(calls.where((id) => id == _failedSource.id), hasLength(1));
      expect(
        find.text(AppLocalizations.current.syncSummary(2, 1, 1, 0)),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizations.current.syncNotApplied),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(ValueKey('profile-sync-result-${_successfulSource.id}')),
      );
      await tester.pumpAndSettle();
      var changes = tester.widget<SubscriptionChangesPanel>(
        find.byType(SubscriptionChangesPanel),
      );
      expect(
        changes.summary.changes.single.label,
        'Retained successful change',
      );
      expect(changes.summary.added, 2);
      await _closeChangeDetails(tester);

      await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
      await tester.pumpAndSettle();

      expect(calls.where((id) => id == _successfulSource.id), hasLength(1));
      expect(calls.where((id) => id == _failedSource.id), hasLength(2));
      expect(
        find.text(AppLocalizations.current.syncSummary(2, 2, 0, 0)),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('profile-sync-retry-failed')),
        findsNothing,
      );
      expect(
        find.text(AppLocalizations.current.syncNotApplied),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(ValueKey('profile-sync-result-${_successfulSource.id}')),
      );
      await tester.pumpAndSettle();
      changes = tester.widget<SubscriptionChangesPanel>(
        find.byType(SubscriptionChangesPanel),
      );
      expect(
        changes.summary.changes.single.label,
        'Retained successful change',
      );
      expect(changes.summary.added, 2);
      await _closeChangeDetails(tester);
      await tester.tap(
        find.byKey(ValueKey('profile-sync-result-${_failedSource.id}')),
      );
      await tester.pumpAndSettle();
      changes = tester.widget<SubscriptionChangesPanel>(
        find.byType(SubscriptionChangesPanel),
      );
      expect(changes.summary.changes.single.label, 'Retried failure change');
      expect(changes.summary.added, 3);
      expect(tester.takeException(), isNull);
    },
  );

  for (final change in ['deleted', 'URL changed']) {
    testWidgets('real retry refuses a source that was $change after preview', (
      tester,
    ) async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      await _pumpSyncApp(tester, [_failedSource]);
      final controller = globalState.appController as RecordingAppController;
      final calls = <String>[];
      controller.onProfileUpdate = (profile) async {
        calls.add(profile.id);
        throw StateError('synthetic update failure');
      };
      await _openSyncResult(tester);
      expect(calls, [_failedSource.id]);

      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('profile-sync-result-list'))),
      );
      if (change == 'deleted') {
        container
            .read(profilesProvider.notifier)
            .deleteProfileById(_failedSource.id);
      } else {
        container
            .read(profilesProvider.notifier)
            .updateProfile(
              _failedSource.id,
              (profile) =>
                  profile.copyWith(url: 'https://example.invalid/changed'),
            );
      }
      await tester.pump();

      // Normalize the stale receipt when the user acts; never send the old
      // source snapshot through the controller after its identity changes.
      final retryButton = find.byKey(
        const ValueKey('profile-sync-retry-failed'),
      );
      if (retryButton.evaluate().isNotEmpty) {
        await tester.tap(retryButton);
        await tester.pumpAndSettle();
      }
      expect(calls, [_failedSource.id]);
      expect(
        find.byKey(const ValueKey('profile-sync-retry-failed')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'later pending requests replace earlier receipts in merged progress',
    (tester) async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      final first = _successfulSource;
      final second = _failedSource;
      await _pumpSyncApp(tester, [first, second]);
      final controller = globalState.appController as RecordingAppController;
      final secondGate = Completer<void>();
      final repeatedFirstGate = Completer<void>();
      final calls = <String>[];
      controller.onProfileUpdate = (profile) async {
        calls.add(profile.id);
        if (profile.id == second.id) {
          await secondGate.future;
        } else if (calls.where((id) => id == first.id).length > 1) {
          await repeatedFirstGate.future;
        }
      };
      final context = tester.element(
        find.byKey(const ValueKey('start-synthetic-profile-sync')),
      );
      final full = syncProfileSources(context, [first, second]);
      Future<void>? repeated;
      try {
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump();
        final initial = tester.widget<ProfileSyncProgressCard>(
          find.byType(ProfileSyncProgressCard),
        );
        expect(initial.report.completed, 1);
        expect(initial.report.total, 2);

        repeated = syncProfileSources(context, [first]);
        await tester.pump();
        expect(calls.where((id) => id == first.id), hasLength(2));
        secondGate.complete();
        await full;
        await tester.pump();

        final pending = tester.widget<ProfileSyncProgressCard>(
          find.byType(ProfileSyncProgressCard),
        );
        expect(pending.report.total, 2);
        expect(pending.report.completed, 1);
        expect(pending.report.items.single.id, second.id);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator),
              )
              .value,
          .5,
        );

        repeatedFirstGate.complete();
        await repeated;
        await tester.pump();
        expect(find.byType(ProfileSyncProgressCard), findsNothing);
        expect(
          find.text(AppLocalizations.current.syncAllSucceeded(2)),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      } finally {
        if (!secondGate.isCompleted) secondGate.complete();
        if (!repeatedFirstGate.isCompleted) repeatedFirstGate.complete();
        await Future.wait([full, ?repeated]);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 3));
      }
    },
  );

  test('merged retry tokens belong only to each batch requested sources', () {
    final oldFirst = _successfulSource;
    final second = _failedSource;
    final session = ProfileSyncSession()..observe([oldFirst, second]);
    addTearDown(session.dispose);
    final oldResultTokens = session.capture([oldFirst, second]);
    final currentFirst = oldFirst.copyWith(
      url: 'https://example.invalid/updated-source',
    );
    session.observe([currentFirst, second]);
    final currentTokens = session.capture([currentFirst]);
    final manual = session.begin([currentFirst], currentTokens);
    final retry = session.begin([second], oldResultTokens, announce: false);
    ProfileSyncReport failure(Profile profile) => ProfileSyncReport([
      ProfileSyncItem(
        id: profile.id,
        label: profileSyncSafeLabel(profile.label),
        requestKey: profileSyncRequestKey(profile),
        status: ProfileSyncStatus.failed,
        issue: ProfileSyncIssue.network,
      ),
    ]);

    expect(session.finish(manual, failure(currentFirst)), isNull);
    final completion = session.finish(retry, failure(second))!;

    expect(completion.report.items.map((item) => item.id), [
      currentFirst.id,
      second.id,
    ]);
    expect(
      identical(
        completion.tokens[currentFirst.id],
        currentTokens[currentFirst.id],
      ),
      isTrue,
    );
    expect(session.normalize(completion.report, completion.tokens).failed, 2);
  });

  test(
    'full sync is single-flight only while the first call is active',
    () async {
      final session = ProfileSyncSession();
      final gate = Completer<void>();
      var calls = 0;

      final first = session.runFullSync(() {
        calls++;
        return gate.future;
      });
      final second = session.runFullSync(() async {
        calls++;
      });
      expect(identical(first, second), isTrue);
      expect(calls, 1);

      gate.complete();
      await Future.wait([first, second]);
      await session.runFullSync(() async {
        calls++;
      });

      expect(calls, 2);
      session.dispose();
    },
  );

  test('failed full sync releases its single-flight slot', () async {
    final session = ProfileSyncSession();
    var calls = 0;
    await expectLater(
      session.runFullSync(() async {
        calls++;
        throw StateError('synthetic failure');
      }),
      throwsStateError,
    );
    await session.runFullSync(() async {
      calls++;
    });

    expect(calls, 2);
    session.dispose();
  });

  test('provider retains work after a page listener closes', () async {
    final previous = globalState.config;
    addTearDown(() => globalState.config = previous);
    globalState.config = previous.copyWith(profiles: [_source]);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final page = container.listen(profilesProvider, (_, _) {});
    final session = container.read(profileSyncSessionProvider);
    page.close();
    await container.pump();
    expect(session.disposed, isFalse);
    final tokens = session.capture([_source]);
    expect(
      session.isCurrent(_source.id, profileSyncRequestKey(_source), tokens),
      isTrue,
    );
  });

  test(
    'disposing the provider during active work detaches feedback safely',
    () async {
      final previous = globalState.config;
      addTearDown(() => globalState.config = previous);
      globalState.config = previous.copyWith(profiles: [_source]);
      final container = ProviderContainer();
      final session = container.read(profileSyncSessionProvider);
      final tokens = session.capture([_source]);
      final batch = session.begin([_source], tokens);
      final entered = Completer<void>();
      final gate = Completer<void>();
      Profile? current(String id) => session.disposed
          ? null
          : container.read(profilesProvider).getProfile(id);

      final pending = syncProfileBatch(
        profiles: [_source],
        queue: session.queue,
        readCurrent: current,
        isCurrent: (id, key) => session.isCurrent(id, key, tokens),
        update: (_) async {
          entered.complete();
          await gate.future;
        },
        setUpdating: (_, _) {
          if (session.disposed) return;
        },
        onProgress: (report) => session.progress(batch, report),
      );
      await entered.future;
      container.dispose();
      gate.complete();
      final report = await pending;

      expect(report.items.single.status, ProfileSyncStatus.updated);
      expect(session.finish(batch, report), isNull);
    },
  );

  test(
    'failed result cannot retry a deleted and identically recreated source',
    () {
      final session = ProfileSyncSession()..observe([_source]);
      addTearDown(session.dispose);
      final tokens = session.capture([_source]);
      expect(session.normalize(_failure(), tokens).failed, 1);
      session.observe([]);
      expect(
        session.normalize(_failure(), tokens).items.single.status,
        ProfileSyncStatus.removed,
      );
      session.observe([_source]);
      final report = session.normalize(_failure(), tokens);
      expect(report.items.single.status, ProfileSyncStatus.changed);
      expect(report.retryIds, isEmpty);
    },
  );

  test('editing and reverting credentials still expires the old failure', () {
    final session = ProfileSyncSession()..observe([_source]);
    addTearDown(session.dispose);
    final tokens = session.capture([_source]);
    session.observe([_source.copyWith(userAgent: 'synthetic-new-agent')]);
    session.observe([_source]);
    expect(
      session.normalize(_failure(), tokens).items.single.status,
      ProfileSyncStatus.changed,
    );
  });

  test('a completed update stays historical after its timestamp changes', () {
    final session = ProfileSyncSession()..observe([_source]);
    addTearDown(session.dispose);
    final tokens = session.capture([_source]);
    final report = ProfileSyncReport([
      ProfileSyncItem(
        id: _source.id,
        label: profileSyncSafeLabel(_source.label),
        requestKey: profileSyncRequestKey(_source),
        status: ProfileSyncStatus.updated,
      ),
    ]);

    session.observe([
      _source.copyWith(lastUpdateDate: DateTime.utc(2026, 12, 26)),
    ]);

    expect(
      session.normalize(report, tokens).items.single.status,
      ProfileSyncStatus.updated,
    );
  });

  test(
    'overlapping full and subset batches produce one merged result owner',
    () {
      final first = _source.copyWith(id: 'first');
      final second = _source.copyWith(id: 'second');
      final session = ProfileSyncSession()..observe([first, second]);
      addTearDown(session.dispose);
      final firstTokens = session.capture([first, second]);
      final subsetTokens = session.capture([second]);
      final fullBatch = session.begin([first, second], firstTokens);
      final subsetBatch = session.begin([second], subsetTokens);

      session.progress(
        fullBatch,
        ProfileSyncReport([
          ProfileSyncItem(
            id: first.id,
            label: 'first',
            requestKey: profileSyncRequestKey(first),
            status: ProfileSyncStatus.updated,
          ),
        ], total: 2),
      );
      final firstResult = ProfileSyncReport([
        ProfileSyncItem(
          id: first.id,
          label: 'first',
          requestKey: profileSyncRequestKey(first),
          status: ProfileSyncStatus.updated,
        ),
        ProfileSyncItem(
          id: second.id,
          label: 'second',
          requestKey: profileSyncRequestKey(second),
          status: ProfileSyncStatus.failed,
          issue: ProfileSyncIssue.network,
        ),
      ]);
      final subsetResult = ProfileSyncReport([
        ProfileSyncItem(
          id: second.id,
          label: 'second',
          requestKey: profileSyncRequestKey(second),
          status: ProfileSyncStatus.failed,
          issue: ProfileSyncIssue.network,
          shared: true,
        ),
      ]);

      expect(session.finish(fullBatch, firstResult), isNull);
      final completion = session.finish(subsetBatch, subsetResult);

      expect(completion, isNotNull);
      expect(completion!.report.total, 2);
      expect(completion.report.items.map((item) => item.id), [
        'first',
        'second',
      ]);
      expect(completion.report.updated, 1);
      expect(completion.report.failed, 1);
      expect(completion.report.items.last.shared, isTrue);
      expect(session.finish(subsetBatch, subsetResult), isNull);
    },
  );

  test('retry finishing last retains the joined manual batch feedback', () {
    final other = _source.copyWith(id: 'other');
    final session = ProfileSyncSession()..observe([_source, other]);
    addTearDown(session.dispose);
    final retry = session.begin(
      [_source],
      session.capture([_source]),
      announce: false,
    );
    final manual = session.begin([other], session.capture([other]));
    final otherReport = ProfileSyncReport([
      ProfileSyncItem(
        id: other.id,
        label: 'other',
        requestKey: profileSyncRequestKey(other),
        status: ProfileSyncStatus.updated,
      ),
    ]);

    expect(session.finish(manual, otherReport), isNull);
    final completion = session.finish(retry, _failure());

    expect(completion, isNotNull);
    expect(completion!.announce, isTrue);
    expect(completion.report.items.map((item) => item.id), [
      _source.id,
      other.id,
    ]);
    expect(completion.report.updated, 1);
    expect(completion.report.failed, 1);

    final retryOnly = session.begin(
      [_source],
      session.capture([_source]),
      announce: false,
    );
    expect(session.finish(retryOnly, _failure())!.announce, isFalse);
  });

  test('session observer tolerates real busy-state updates at scale', () {
    final rows = <Map<String, int>>[];
    for (final size in [1, 10, 50, 200]) {
      final profiles = [
        for (var index = 0; index < size; index++)
          _source.copyWith(
            id: 'synthetic-$size-$index',
            url: 'https://example.invalid/$size/$index',
          ),
      ];
      final session = ProfileSyncSession()..observe(profiles);
      final tokens = session.capture(profiles);
      final stopwatch = Stopwatch()..start();
      for (var update = 0; update < size * 2; update++) {
        session.observe([
          for (var index = 0; index < size; index++)
            profiles[index].copyWith(isUpdating: update.isEven),
        ]);
      }
      stopwatch.stop();
      expect(
        profiles.every(
          (profile) => session.isCurrent(
            profile.id,
            profileSyncRequestKey(profile),
            tokens,
          ),
        ),
        isTrue,
      );
      rows.add({
        'sources': size,
        'busyStateNotifications': size * 2,
        'hashesObserved': size * size * 2,
        'elapsedMicroseconds': stopwatch.elapsedMicroseconds,
      });
      session.dispose();
    }
    // ignore: avoid_print
    print('R38_SESSION_OBSERVER ${jsonEncode(rows)}');
  });

  test('queued work rejects deletion and recreation before its turn', () async {
    final profiles = [
      for (var index = 0; index < 4; index++)
        _source.copyWith(id: 'synthetic-$index'),
    ];
    var current = List<Profile>.of(profiles);
    final session = ProfileSyncSession()..observe(current);
    addTearDown(session.dispose);
    final tokens = session.capture(current);
    final gate = Completer<void>();
    final requested = <String>[];
    final future = syncProfileBatch(
      profiles: profiles,
      queue: session.queue,
      readCurrent: (id) => current.getProfile(id),
      isCurrent: (id, key) => session.isCurrent(id, key, tokens),
      update: (profile) async {
        requested.add(profile.id);
        await gate.future;
      },
      setUpdating: (_, _) {},
    );
    expect(requested, hasLength(3));
    current = profiles.take(3).toList();
    session.observe(current);
    current = List<Profile>.of(profiles);
    session.observe(current);
    gate.complete();
    final result = await future;
    expect(requested, hasLength(3));
    expect(result.items.last.status, ProfileSyncStatus.changed);
  });
}
