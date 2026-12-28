import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/views/profiles/subscription_changes_view.dart';
import 'package:fluxora/widgets/sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/l10n_page_harness.dart';
import '../support/phase_acceptance.dart';

SubscriptionChangeSummary _summary() => SubscriptionChangeSummary(
  status: SubscriptionChangeStatus.compared,
  beforeCount: 2,
  afterCount: 3,
  added: 1,
  removed: 0,
  modified: 1,
  renamed: 0,
  unchanged: 1,
  groupChanges: 1,
  affectedReferences: 1,
  selectedChanged: 1,
  manualPreserved: 1,
  updatedAt: DateTime(2026, 12, 28, 13, 45),
  detailsTruncated: true,
  changes: [
    SubscriptionNodeChange(
      kind: SubscriptionChangeKind.added,
      label: 'Synthetic node',
    ),
    SubscriptionNodeChange(
      kind: SubscriptionChangeKind.modified,
      label: 'Private node',
      categories: {SubscriptionChangeCategory.authentication},
    ),
  ],
);

SubscriptionChangeSummary _largeSummary() => SubscriptionChangeSummary(
  status: SubscriptionChangeStatus.compared,
  beforeCount: 10000,
  afterCount: 10100,
  added: 200,
  removed: 100,
  modified: 300,
  renamed: 0,
  unchanged: 9600,
  detailsTruncated: true,
  changes: [
    for (var index = 0; index < 200; index++)
      SubscriptionNodeChange(
        kind: SubscriptionChangeKind.added,
        label: 'Synthetic added ${index + 1}',
      ),
    for (var index = 0; index < 100; index++)
      SubscriptionNodeChange(
        kind: SubscriptionChangeKind.removed,
        label: 'Synthetic removed ${index + 1}',
      ),
  ],
);

Widget _panel(SubscriptionChangeSummary summary) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: SubscriptionChangesPanel(
      type: SheetType.page,
      summary: summary,
      label: 'Synthetic subscription',
    ),
  ),
);

void _expectCardValue(WidgetTester tester, String key, String value) {
  final card = find.byKey(ValueKey('subscription-changes-$key'));
  expect(find.descendant(of: card, matching: find.text(value)), findsOneWidget);
  final number = tester.widget<Text>(
    find.descendant(of: card, matching: find.text(value)),
  );
  expect(number.textDirection, TextDirection.ltr);
}

void main() {
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);

  testWidgets('desktop summary filters and keeps category values private', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      SubscriptionChangesPanel(
        type: SheetType.page,
        summary: _summary(),
        label: 'Synthetic subscription',
      ),
      width: 1280,
      scale: 1,
    );
    expect(find.text('Synthetic subscription'), findsOneWidget);
    expect(find.textContaining('1:45 PM'), findsOneWidget);
    expect(find.text('Authentication configuration changed'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('subscription-changes-truncated')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('subscription-changes-search')),
      'Private',
    );
    await tester.pumpAndSettle();
    expect(find.text('Private node'), findsOneWidget);
    expect(find.text('Synthetic node'), findsNothing);
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'desktop-change-summary-light');
  });

  testWidgets('mobile RTL large text stays within viewport', (tester) async {
    await pumpL10nPage(
      tester,
      SubscriptionChangesPanel(
        type: SheetType.page,
        summary: _summary(),
        label: 'Synthetic subscription with a long safe display name',
      ),
      locale: const Locale('fa'),
      width: 320,
      scale: 1.8,
      brightness: Brightness.dark,
    );
    expect(
      find.byKey(const ValueKey('subscription-changes-scroll')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(
      find.byKey(const ValueKey('subscription-changes-scroll')),
    );
    expect(rect.width, lessThanOrEqualTo(320));
    await captureL10nPage(tester, 'mobile-change-summary-rtl-large-dark');
  });

  testWidgets(
    'production mobile bottom sheet keeps before and after counts distinct',
    (tester) async {
      await pumpL10nPage(
        tester,
        Builder(
          builder: (context) => Center(
            child: FilledButton(
              key: const ValueKey('open-subscription-changes'),
              onPressed: () => showSubscriptionChanges(
                context,
                summary: _summary(),
                label: 'Synthetic subscription',
              ),
              child: const Text('Open changes'),
            ),
          ),
        ),
        locale: const Locale('fa'),
        width: 320,
        scale: 1.8,
        brightness: Brightness.dark,
      );

      await tester.tap(find.byKey(const ValueKey('open-subscription-changes')));
      await tester.pumpAndSettle();

      final panel = find.byType(SubscriptionChangesPanel);
      expect(panel, findsOneWidget);
      expect(
        tester.widget<SubscriptionChangesPanel>(panel).type,
        SheetType.bottomSheet,
      );
      final l10n = tester.element(panel).l10n;
      _expectCardValue(tester, 'before', '2');
      _expectCardValue(tester, 'after', '3');
      expect(find.text(l10n.changesBeforeCount), findsOneWidget);
      expect(find.text(l10n.changesAfterCount), findsOneWidget);
      expect(find.textContaining('→'), findsNothing);
      final before = tester.getRect(
        find.byKey(const ValueKey('subscription-changes-before')),
      );
      final after = tester.getRect(
        find.byKey(const ValueKey('subscription-changes-after')),
      );
      expect(after.top, greaterThan(before.bottom));
      expect(before.left, greaterThanOrEqualTo(0));
      expect(after.right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
      await captureL10nPage(tester, 'mobile-bottom-sheet-rtl-large-dark');
    },
  );

  testWidgets('partial node comparison labels unknown selection impact', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _panel(
        const SubscriptionChangeSummary(
          status: SubscriptionChangeStatus.partial,
          manualExcluded: 1,
          added: null,
          removed: null,
          modified: null,
          renamed: null,
          unchanged: null,
          selectedRemoved: null,
          selectedChanged: null,
        ),
      ),
      width: 390,
      locale: const Locale('zh', 'CN'),
      scale: 1.8,
    );
    expect(find.text('无法确认对已保存选择的影响。'), findsOneWidget);
    expect(find.text('部分节点与已保存的手动节点相同，因此无法确认节点总数及变化。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('policy group ordering is called out in the change summary', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _panel(
        const SubscriptionChangeSummary(
          status: SubscriptionChangeStatus.compared,
          beforeCount: 2,
          afterCount: 2,
          added: 0,
          removed: 0,
          modified: 0,
          renamed: 0,
          unchanged: 2,
          groupOrderChanged: true,
          orderOnly: true,
        ),
      ),
      width: 720,
    );
    expect(
      find.text('Only node or policy group order changed'),
      findsOneWidget,
    );
    expect(find.text('Policy group order changed'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'desktop-policy-group-order-change');
  });

  testWidgets('subscription header never displays network or secret labels', (
    tester,
  ) async {
    for (final label in [
      '192.0.2.17',
      '2001:db8::17',
      'x.io',
      'Synthetic node.example',
      'https://private.invalid/?token=SYNTHETIC_SECRET',
      '12345678-1234-1234-1234-123456789abc',
      'SYNTHETIC_LONG_SECRET_TOKEN_123456789',
    ]) {
      await pumpL10nPage(
        tester,
        SubscriptionChangesPanel(
          type: SheetType.page,
          summary: const SubscriptionChangeSummary(
            status: SubscriptionChangeStatus.unavailable,
          ),
          label: label,
        ),
        width: 1280,
      );
      expect(find.text(label), findsNothing, reason: label);
      expect(find.text('Private subscription'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('English metric words stay intact at desktop sheet width', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      _panel(_largeSummary()),
      width: 1280,
      scale: 1.3,
    );
    final label = find.descendant(
      of: find.byKey(const ValueKey('subscription-changes-modified')),
      matching: find.text('Configuration changed'),
    );
    final richText = find.descendant(
      of: label,
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(richText);
    final wordBoxes = paragraph.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 13),
    );
    expect(wordBoxes, isNotEmpty);
    expect(
      wordBoxes.map((box) => box.top).toSet().length,
      1,
      reason: 'Configuration must not break inside the word',
    );
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'final-desktop-intact-statistics-labels');
  });

  const widths = [320.0, 360.0, 390.0, 600.0, 720.0, 1024.0, 1280.0];
  for (var widthIndex = 0; widthIndex < widths.length; widthIndex++) {
    final width = widths[widthIndex];
    testWidgets(
      'labeled five-digit counts fit $width at 1.8 scale in all locales',
      (tester) async {
        for (
          var localeIndex = 0;
          localeIndex < acceptanceLocales.length;
          localeIndex++
        ) {
          final locale = acceptanceLocales[localeIndex];
          for (final brightness in Brightness.values) {
            await pumpL10nPage(
              tester,
              _panel(_largeSummary()),
              width: width,
              locale: locale,
              brightness: brightness,
              scale: 1.8,
            );
            final panel = find.byType(SubscriptionChangesPanel);
            final l10n = tester.element(panel).l10n;
            _expectCardValue(tester, 'before', '10000');
            _expectCardValue(tester, 'after', '10100');
            expect(find.text(l10n.changesBeforeCount), findsOneWidget);
            expect(find.text(l10n.changesAfterCount), findsOneWidget);
            expect(find.textContaining('→'), findsNothing);
            for (final name in [
              'before',
              'after',
              'added',
              'removed',
              'modified',
              'renamed',
            ]) {
              final card = find.byKey(ValueKey('subscription-changes-$name'));
              final rect = tester.getRect(card);
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(width));
              expect(rect.width, greaterThan(0));
            }
            expect(tester.takeException(), isNull);
            // Capture every requested width, each locale, and both themes.
            if (localeIndex == widthIndex) {
              await captureL10nPage(
                tester,
                'final-width-${width.toInt()}-${locale.toLanguageTag()}-${brightness.name}-large',
              );
            }
          }
        }
      },
    );
  }

  testWidgets('truncated filters never imply missing changes do not exist', (
    tester,
  ) async {
    final summary = _largeSummary();
    expect(summary.added! + summary.modified! + summary.unchanged!, 10100);
    expect(summary.removed! + summary.modified! + summary.unchanged!, 10000);
    await pumpL10nPage(tester, _panel(summary), width: 1280, scale: 1);
    final scope = find.byKey(
      const ValueKey('subscription-changes-filter-scope'),
    );
    expect(
      find.text(
        'Search and filters cover only the 300 retained details. Summary totals also include changes outside this list.',
      ),
      findsOneWidget,
    );
    final modified = find.byKey(
      const ValueKey('subscription-changes-filter-modified'),
    );
    await tester.ensureVisible(modified);
    await tester.tap(modified);
    await tester.pumpAndSettle();
    final empty = find.byKey(const ValueKey('subscription-changes-no-matches'));
    await tester.ensureVisible(empty);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No matches among retained details. Other changes may be outside the detail limit.',
      ),
      findsOneWidget,
    );
    expect(find.text('No node changes'), findsNothing);
    _expectCardValue(tester, 'modified', '300');
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'final-truncated-category-outside-details');

    final all = find.byKey(const ValueKey('subscription-changes-filter-all'));
    await tester.ensureVisible(all);
    await tester.tap(all);
    final search = find.byKey(const ValueKey('subscription-changes-search'));
    await tester.ensureVisible(search);
    await tester.enterText(search, 'Synthetic modified outside retained list');
    await tester.pumpAndSettle();
    await tester.ensureVisible(empty);
    await tester.pumpAndSettle();
    expect(scope, findsOneWidget);
    expect(empty, findsOneWidget);
    expect(find.text('No node changes'), findsNothing);
    expect(tester.takeException(), isNull);
    await captureL10nPage(tester, 'final-truncated-search-outside-details');
  });
}
