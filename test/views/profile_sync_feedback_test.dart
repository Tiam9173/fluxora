import 'dart:async';

import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_sync_feedback.dart';
import 'package:fluxora/views/profiles/subscription_changes_view.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/manager/message_manager.dart';
import 'package:fluxora/widgets/sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/phase_acceptance.dart';
import '../support/l10n_page_harness.dart';

ProfileSyncReport _report({
  required int total,
  required int updated,
  required int failed,
  int? completed,
  String label = '',
  SubscriptionChangeSummary? changes,
}) {
  final items = <ProfileSyncItem>[];
  for (var index = 0; index < (completed ?? total); index++) {
    final status = index < updated
        ? ProfileSyncStatus.updated
        : index < updated + failed
        ? ProfileSyncStatus.failed
        : ProfileSyncStatus.busy;
    items.add(
      ProfileSyncItem(
        id: 'synthetic-$index',
        label: label,
        requestKey: 'opaque-$index',
        status: status,
        changes: changes,
        issue: status == ProfileSyncStatus.failed
            ? ProfileSyncIssue.timeout
            : null,
      ),
    );
  }
  return ProfileSyncReport(items, total: total);
}

SubscriptionChangeSummary _changes({
  SubscriptionChangeStatus status = SubscriptionChangeStatus.compared,
  int added = 1,
}) => SubscriptionChangeSummary(
  status: status,
  beforeCount: 4,
  afterCount: 4 + added,
  added: added,
  removed: 0,
  modified: 0,
  renamed: 0,
  unchanged: 4,
  changes: [
    SubscriptionNodeChange(
      kind: SubscriptionChangeKind.added,
      label: 'Synthetic safe node',
    ),
  ],
);

Widget _fixture(
  ProfileSyncReport report, {
  ProfileSyncReport? progressReport,
  Future<ProfileSyncReport> Function(ProfileSyncReport)? onRetry,
  ProfileSyncReport Function(ProfileSyncReport)? normalizeReport,
}) => Column(
  children: [
    if (progressReport != null) ProfileSyncProgressCard(report: progressReport),
    Expanded(
      child: ProfileSyncResultPanel(
        type: SheetType.page,
        report: report,
        normalizeReport: normalizeReport,
        onRetry:
            onRetry ??
            (_) async => _report(
              total: report.total,
              updated: report.updated + report.failed,
              failed: 0,
            ),
      ),
    ),
  ],
);

Widget _sheetLauncher(
  ProfileSyncReport report, {
  Future<ProfileSyncReport> Function(ProfileSyncReport)? onRetry,
  ProfileSyncReport Function(ProfileSyncReport)? normalizeReport,
}) => Builder(
  builder: (context) => Center(
    child: FilledButton(
      key: const ValueKey('open-sync-fixture'),
      onPressed: () => showSheet<void>(
        context: context,
        props: const SheetProps(maxWidth: 560, isScrollControlled: true),
        builder: (_, type) => ProfileSyncResultPanel(
          type: type,
          report: report,
          normalizeReport: normalizeReport,
          onRetry: onRetry ?? (_) async => report,
        ),
      ),
      child: const Text('Open synthetic sync result'),
    ),
  ),
);

void _expectTitleFits(WidgetTester tester) {
  final panel = find.byType(ProfileSyncResultPanel);
  final scaffold = tester.widget<AdaptiveSheetScaffold>(
    find.descendant(of: panel, matching: find.byType(AdaptiveSheetScaffold)),
  );
  final appBar = find.descendant(of: panel, matching: find.byType(AppBar));
  final title = find.descendant(
    of: appBar,
    matching: find.text(scaffold.title),
  );
  final titleText = find.descendant(of: title, matching: find.byType(RichText));
  final paragraph = tester.renderObject<RenderParagraph>(titleText);
  expect(
    paragraph.textScaler.scale(20),
    MediaQuery.textScalerOf(tester.element(panel)).scale(20),
  );
  expect(paragraph.didExceedMaxLines, isFalse);
  final titleRect = tester.getRect(titleText);
  final appBarRect = tester.getRect(appBar);
  expect(appBarRect.contains(titleRect.topLeft), isTrue);
  expect(appBarRect.contains(titleRect.bottomRight), isTrue);
  final bodyRect = tester.getRect(find.byWidget(scaffold.body));
  expect(bodyRect.top, greaterThanOrEqualTo(appBarRect.bottom - .01));
}

void main() {
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);

  testWidgets('desktop partial progress and failure details render cleanly', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _fixture(
        _report(total: 12, updated: 4, failed: 1),
        progressReport: _report(total: 12, updated: 4, failed: 1, completed: 5),
      ),
      width: 1280,
      scale: 1,
    );
    expect(find.textContaining('5 / 12'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      5 / 12,
    );
    expect(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'desktop-partial-progress-light');
  });

  testWidgets('mobile RTL large text failure layout can retry only failed', (
    tester,
  ) async {
    final report = _report(total: 8, updated: 0, failed: 8);
    await pumpL10nPage(
      tester,
      _fixture(report),
      locale: const Locale('fa'),
      width: 320,
      scale: 1.8,
      brightness: Brightness.dark,
    );
    expect(find.textContaining('synthetic-private-name'), findsNothing);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'mobile-all-failed-rtl-dark');
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
    );
    await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'mobile-retry-complete-rtl-dark');
  });

  testWidgets('desktop all successful result has no retry action', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _fixture(_report(total: 1, updated: 1, failed: 0)),
      width: 1280,
      brightness: Brightness.dark,
    );
    expect(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'desktop-all-success-dark');
  });

  testWidgets('successful change result exposes an actionable insight', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _fixture(_report(total: 1, updated: 1, failed: 0, changes: _changes())),
      width: 1280,
    );
    expect(find.textContaining('Subscription nodes changed'), findsOneWidget);
    final successful = find.byKey(
      const ValueKey('profile-sync-result-synthetic-0'),
    );
    expect(tester.widget<ListTile>(successful).onTap, isNotNull);
    await tester.tap(successful);
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionChangesPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'desktop-success-with-changes');
  });

  for (final (name, changes, title, action) in [
    (
      'compared zero',
      const SubscriptionChangeSummary(
        status: SubscriptionChangeStatus.compared,
        beforeCount: 4,
        afterCount: 4,
        added: 0,
        removed: 0,
        modified: 0,
        renamed: 0,
        unchanged: 4,
      ),
      'Sync completed; no node changes',
      false,
    ),
    (
      'partial zero',
      const SubscriptionChangeSummary(
        status: SubscriptionChangeStatus.partial,
        beforeCount: 4,
        afterCount: 4,
        added: 0,
        removed: 0,
        modified: 0,
        renamed: 0,
        unchanged: 4,
      ),
      'Updated 1 subscriptions',
      true,
    ),
    (
      'unavailable',
      const SubscriptionChangeSummary(
        status: SubscriptionChangeStatus.unavailable,
      ),
      'Updated 1 subscriptions',
      true,
    ),
    ('no summary', null, 'Updated 1 subscriptions', false),
    (
      'uncompared nodes only',
      const SubscriptionChangeSummary(
        status: SubscriptionChangeStatus.partial,
        uncompared: 2,
      ),
      'Updated 1 subscriptions',
      true,
    ),
  ]) {
    testWidgets('actual notifier handles $name without claiming zero changes', (
      tester,
    ) async {
      await pumpL10nPage(
        tester,
        MessageManager(
          child: Navigator(
            key: globalState.navigatorKey,
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const Scaffold()),
          ),
        ),
        width: 1280,
        scale: 1,
      );
      var actions = 0;
      showProfileSyncResult(
        _report(total: 1, updated: 1, failed: 0, changes: changes),
        onDetails: () => actions++,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(title), findsOneWidget);
      expect(find.text('View changes'), action ? findsOneWidget : findsNothing);
      if (action) {
        await tester.tap(find.text('View changes'));
        await tester.pumpAndSettle();
        expect(actions, 1);
      }
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('long failed list remains scrollable at large font', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _fixture(_report(total: 200, updated: 12, failed: 188)),
      locale: const Locale('zh', 'CN'),
      width: 360,
      scale: 1.7,
      brightness: Brightness.light,
    );
    expect(
      find.byKey(const ValueKey('profile-sync-result-list')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('profile-sync-result-synthetic-199')),
      findsNothing,
    );
    final listRect = tester.getRect(
      find.byKey(const ValueKey('profile-sync-result-list')),
    );
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.dragFrom(
      Offset(listRect.center.dx, listRect.center.dy),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'mobile-many-failures-light');
  });

  testWidgets('desktop actual side sheet constrains long names to 560 pixels', (
    tester,
  ) async {
    const name =
        'Synthetic workspace subscription · long regional testing label with extra detail';
    await pumpL10nPage(
      tester,
      _sheetLauncher(_report(total: 6, updated: 3, failed: 3, label: name)),
      width: 1280,
      scale: 1.5,
      brightness: Brightness.light,
    );
    await tester.tap(find.byKey(const ValueKey('open-sync-fixture')));
    await tester.pumpAndSettle();
    final panel = tester.widget<ProfileSyncResultPanel>(
      find.byType(ProfileSyncResultPanel),
    );
    expect(panel.type, SheetType.sideSheet);
    expect(find.textContaining(name), findsWidgets);
    expect(
      tester.getSize(find.byType(ProfileSyncResultPanel)).width,
      lessThanOrEqualTo(560),
    );
    expect(tester.takeException(), isNull);
    _expectTitleFits(tester);
    await captureL10nPage(tester, 'desktop-side-sheet-long-names-light');
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSyncResultPanel), findsNothing);
  });

  testWidgets('actual mobile bottom sheet supports RTL large text and back', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _sheetLauncher(_report(total: 8, updated: 1, failed: 7)),
      locale: const Locale('fa'),
      width: 320,
      scale: 1.8,
      brightness: Brightness.dark,
    );
    await tester.tap(find.byKey(const ValueKey('open-sync-fixture')));
    await tester.pumpAndSettle();
    final panel = tester.widget<ProfileSyncResultPanel>(
      find.byType(ProfileSyncResultPanel),
    );
    expect(panel.type, SheetType.bottomSheet);
    _expectTitleFits(tester);
    final list = find.byKey(const ValueKey('profile-sync-result-list'));
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.drag(list, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'mobile-bottom-sheet-rtl-dark');
    Navigator.of(tester.element(find.byType(ProfileSyncResultPanel))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSyncResultPanel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'retry is single flight and unfinished retry never shows 100 percent',
    (tester) async {
      final pending = Completer<ProfileSyncReport>();
      var calls = 0;
      final original = _report(total: 4, updated: 2, failed: 2);
      await pumpL10nPage(
        tester,
        _fixture(
          original,
          onRetry: (report) {
            calls++;
            expect(report.retryIds, ['synthetic-2', 'synthetic-3']);
            return pending.future;
          },
        ),
        locale: const Locale('zh', 'CN'),
        width: 390,
        scale: 1.3,
        brightness: Brightness.light,
      );
      final retry = find.byKey(const ValueKey('profile-sync-retry-failed'));
      await tester.tap(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(calls, 1);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      _expectTitleFits(tester);
      await captureL10nPage(tester, 'mobile-retrying-light');
      pending.complete(_report(total: 4, updated: 4, failed: 0));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile-sync-retry-failed')),
        findsNothing,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      _expectTitleFits(tester);
      await captureL10nPage(tester, 'mobile-retry-success-light');
    },
  );

  testWidgets(
    'closing result during retry allows shared future to finish safely',
    (tester) async {
      final pending = Completer<ProfileSyncReport>();
      await pumpL10nPage(
        tester,
        _sheetLauncher(
          _report(total: 2, updated: 1, failed: 1),
          onRetry: (_) => pending.future,
        ),
        width: 1280,
      );
      await tester.tap(find.byKey(const ValueKey('open-sync-fixture')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
      await tester.pump();
      await tester.tap(find.byType(CloseButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      pending.complete(_report(total: 2, updated: 2, failed: 0));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileSyncResultPanel), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unexpected retry error is private and can be retried again', (
    tester,
  ) async {
    var calls = 0;
    await pumpL10nPage(
      tester,
      _fixture(
        _report(total: 1, updated: 0, failed: 1),
        onRetry: (_) async {
          calls++;
          throw StateError(
            'https://synthetic.invalid/?token=SYNTHETIC_SECRET_MARKER',
          );
        },
      ),
      width: 390,
    );
    await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
    await tester.pumpAndSettle();
    expect(find.textContaining('SYNTHETIC_SECRET_MARKER'), findsNothing);
    expect(find.textContaining('synthetic.invalid'), findsNothing);
    expect(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('profile-sync-retry-failed')));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stale normalized results have no invalid retry button', (
    tester,
  ) async {
    final old = _report(total: 2, updated: 0, failed: 2);
    var calls = 0;
    await pumpL10nPage(
      tester,
      _fixture(
        old,
        normalizeReport: (report) => ProfileSyncReport([
          report.items[0].copyWith(status: ProfileSyncStatus.removed),
          report.items[1].copyWith(status: ProfileSyncStatus.changed),
        ]),
        onRetry: (_) async {
          calls++;
          return old;
        },
      ),
      width: 390,
    );
    expect(
      find.byKey(const ValueKey('profile-sync-retry-failed')),
      findsNothing,
    );
    expect(calls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'progress overlay is delayed and reports real completion counts',
    (tester) async {
      await pumpL10nPage(
        tester,
        const SizedBox(),
        width: 1280,
        navigatorKey: globalState.navigatorKey,
      );
      final overlay = ProfileSyncProgressOverlay(
        globalState.navigatorKey.currentState!.overlay,
      );
      overlay.update(_report(total: 10, updated: 1, failed: 1, completed: 2));
      await tester.pump(const Duration(milliseconds: 349));
      expect(find.byType(ProfileSyncProgressCard), findsNothing);
      await tester.pump(const Duration(milliseconds: 2));
      expect(find.byType(ProfileSyncProgressCard), findsOneWidget);
      expect(find.textContaining('2 / 10'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .2,
      );
      overlay.close();
      await tester.pump();
      expect(find.byType(ProfileSyncProgressCard), findsNothing);
      final quick = ProfileSyncProgressOverlay(
        globalState.navigatorKey.currentState!.overlay,
      );
      quick.close();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ProfileSyncProgressCard), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty and local-only result fixtures expose no remote retry', (
    tester,
  ) async {
    for (final report in [
      ProfileSyncReport(const <ProfileSyncItem>[]),
      ProfileSyncReport(const [
        ProfileSyncItem(
          id: 'local',
          label: '',
          requestKey: '',
          status: ProfileSyncStatus.local,
        ),
      ]),
    ]) {
      await pumpL10nPage(tester, _fixture(report), width: 390);
      expect(
        find.byKey(const ValueKey('profile-sync-retry-failed')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
