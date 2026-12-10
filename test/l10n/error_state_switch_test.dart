import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'package:fluxora/views/proxies/icon_library.dart';
import 'package:fluxora/views/app_icons.dart';
import 'package:fluxora/views/profiles/edit_profile.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/fluxora/fluxora_latency_badge.dart';
import 'package:fluxora/views/traffic_insights/traffic_reminder_editor.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/l10n_page_harness.dart';
import '../support/phase_acceptance.dart';

class _UnreadableIcons extends IconCollectionStore {
  int writes = 0;
  @override
  Future<List<IconCollection>> load() async =>
      throw const FormatException('fixture invalid JSON');
  @override
  Future<void> save(List<IconCollection> collections) async {
    writes++;
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);

  testWidgets('default latency timeout follows all seven locales', (
    tester,
  ) async {
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    await pumpL10nPage(
      tester,
      const FluxoraLatencyBadge(delay: -1),
      localeUpdates: selected,
    );
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FluxoraLatencyBadge)),
      );
      expect(find.text(l10n.timeoutLabel), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('AGE validation follows language without resetting the dialog', (
    tester,
  ) async {
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    await pumpL10nPage(
      tester,
      Builder(
        builder: (context) => EditProfileView(
          context: context,
          profile: const Profile(
            id: 'l10n-age-fixture',
            label: 'Fixture',
            url: 'https://example.invalid/sub',
            autoUpdateDuration: Duration.zero,
          ),
        ),
      ),
      localeUpdates: selected,
      navigatorKey: globalState.navigatorKey,
      width: 800,
    );
    tester
        .state<EditProfileViewState>(find.byType(EditProfileView))
        .showAgeKeyGenerator();
    await tester.pumpAndSettle();
    final toggle = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(Switch),
    );
    await tester.tap(toggle);
    await tester.tap(find.text(AppLocalizations.current.generateSecret));
    await tester.pumpAndSettle();
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizations.current.agePrivateKeyRequired),
        findsOneWidget,
      );
      expect(tester.widget<Switch>(toggle).value, isTrue);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('launcher error follows locale without retrying native action', (
    tester,
  ) async {
    const channel = MethodChannel('app');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var queries = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getLauncherIcon') {
        queries++;
        return {'style': 'invalid fixture', 'useDarkIcon': false};
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    await pumpL10nPage(tester, const AppIconsView(), localeUpdates: selected);
    final page = find.byType(AppIconsView);
    final state = tester.state(page);
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pumpAndSettle();
      expect(tester.state(page), same(state));
      final l10n = AppLocalizations.of(tester.element(page));
      expect(
        find.textContaining(l10n.uiErrorLauncherIconResponse),
        findsOneWidget,
      );
      expect(queries, 1);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('locale switch cannot unlock writes after icon storage failure', (
    tester,
  ) async {
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    final store = _UnreadableIcons();
    await pumpL10nPage(
      tester,
      IconLibraryView(store: store),
      localeUpdates: selected,
      width: 800,
    );
    final page = find.byType(IconLibraryView);
    final before = tester.state(page);
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pumpAndSettle();
      expect(tester.state(page), same(before));
      final l10n = AppLocalizations.of(tester.element(page));
      expect(
        find.textContaining(l10n.uiIconSetsCouldNotBeRead),
        findsOneWidget,
      );
      expect(find.textContaining('fixture invalid JSON'), findsOneWidget);
      final importButton = find.widgetWithText(
        OutlinedButton,
        l10n.uiImportFile,
      );
      expect(importButton, findsOneWidget);
      expect(tester.widget<OutlinedButton>(importButton).onPressed, isNull);
      expect(store.writes, 0);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('invalid reminder keeps its fields and translates errors live', (
    tester,
  ) async {
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    await pumpL10nPage(
      tester,
      TrafficReminderEditor(
        initial: const TrafficReminderSettings(),
        store: TrafficReminderStore(),
      ),
      localeUpdates: selected,
    );
    final page = find.byType(TrafficReminderEditor);
    await tester.enterText(find.byKey(const ValueKey('reminder-day')), '99');
    final save = find.text(AppLocalizations.of(tester.element(page)).save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final state = tester.state(page);
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pumpAndSettle();
      expect(tester.state(page), same(state));
      final l10n = AppLocalizations.of(tester.element(page));
      expect(
        find.text(l10n.uiEnterAPositiveQuotaAStartDayFrom),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('reminder-day')))
            .controller!
            .text,
        '99',
      );
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
