import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/about/update_install_dialog.dart';
import 'package:fluxora/views/backup_and_recovery.dart';
import 'package:fluxora/views/config/dns.dart';
import 'package:fluxora/views/config/experimental.dart';
import 'package:fluxora/views/config/network.dart';
import 'package:fluxora/views/config/ntp.dart';
import 'package:fluxora/views/config/sniffer.dart';
import 'package:fluxora/views/logs.dart';
import 'package:fluxora/views/profiles/add_profile.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/l10n_page_harness.dart';
import '../support/phase_acceptance.dart';

const _profile = Profile(
  id: 'l10n-profile-fixture',
  label: 'Fixture subscription',
  url: 'https://example.invalid/subscription',
  autoUpdateDuration: Duration(days: 1),
);

const _serviceChannel = MethodChannel('service');
final _messenger =
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(() {
    SystemProxyReadbackService.platformOverride = 'l10n-test';
    SystemProxyReadbackService.processRunOverride = null;
    SystemProxyReadbackService.instance.lastReadback.value = null;
    SystemProxyReadbackService.instance.isChecking.value = false;
    TunReadbackService.platformOverride = 'l10n-test';
    TunReadbackService.listInterfaceNamesOverride = null;
    TunReadbackService.instance.lastReadback.value = null;
    TunReadbackService.instance.isChecking.value = false;
    _messenger.setMockMethodCallHandler(_serviceChannel, (_) async => null);
    resetPhaseAcceptance();
    globalState.config = globalState.config.copyWith(
      profiles: [_profile],
      currentProfileId: _profile.id,
    );
    ProfileNodesView.proxiesOverrideForTest = const [
      {
        'name': 'Fixture node · Tokyo',
        'type': 'vless',
        'server': '203.0.113.20',
        'port': 443,
        'uuid': '00000000-0000-0000-0000-000000000000',
      },
    ];
    ProfileNodesView.delaysOverrideForTest = const {};
  });
  tearDown(() {
    SystemProxyReadbackService.platformOverride = null;
    SystemProxyReadbackService.processRunOverride = null;
    SystemProxyReadbackService.instance.lastReadback.value = null;
    SystemProxyReadbackService.instance.isChecking.value = false;
    TunReadbackService.platformOverride = null;
    TunReadbackService.listInterfaceNamesOverride = null;
    TunReadbackService.instance.lastReadback.value = null;
    TunReadbackService.instance.isChecking.value = false;
    _messenger.setMockMethodCallHandler(_serviceChannel, null);
    ProfileNodesView.proxiesOverrideForTest = null;
    ProfileNodesView.delaysOverrideForTest = null;
  });

  final pages = <String, Widget Function(BuildContext)>{
    'add-profile': (context) => AddProfileView(context: context),
    'profile-nodes': (_) => const ProfileNodesView(profile: _profile),
    'network-settings': (_) => const NetworkListView(),
    'dns-settings': (_) => const DnsListView(),
    'experimental-settings': (_) => const ExperimentalListView(),
    'ntp-settings': (_) => const NtpListView(),
    'sniffer-settings': (_) => const SnifferListView(),
    'logs': (_) => LogsView(historyLoader: () async => const <Log>[]),
    'backup-recovery': (_) => const BackupAndRecovery(),
    'update-install': (_) => const UpdateInstallDialog(
      tag: 'v0.0.0-fixture',
      notes: ['## Fixture release', '• Fixture release note'],
      assetSuffix: 'fixture',
    ),
  };

  for (final locale in acceptanceLocales) {
    testWidgets(
      'critical pages render ${locale.toLanguageTag()} at mobile size',
      (tester) async {
        for (final entry in pages.entries) {
          await pumpL10nPage(
            tester,
            Builder(builder: entry.value),
            locale: locale,
            width: 390,
            scale: 1.3,
          );
          final capture = find.byKey(const ValueKey('l10n-primary-capture'));
          final l10n = AppLocalizations.of(tester.element(capture));
          final marker = switch (entry.key) {
            'add-profile' => find.text(l10n.qrcode),
            'profile-nodes' => find.text('Fixture node · Tokyo'),
            'network-settings' => find.text(l10n.dnsHijack),
            'dns-settings' => find.text(l10n.overrideDns),
            'experimental-settings' => find.text(l10n.overrideExperimental),
            'ntp-settings' => find.text(l10n.overrideNtp),
            'sniffer-settings' => find.text(l10n.overrideSniffer),
            'logs' => find.text(l10n.logs),
            'backup-recovery' => find.text(l10n.remote),
            'update-install' => find.text(l10n.discoverNewVersion),
            _ => find.text(''),
          };
          expect(marker, findsWidgets, reason: '${entry.key} / $locale');
          if (entry.key == 'network-settings') {
            expect(find.text(l10n.options), findsOneWidget);
            if (locale.languageCode != 'en') {
              expect(find.text('Options'), findsNothing);
            }
          }
          if (entry.key.endsWith('-settings') &&
              entry.key != 'network-settings') {
            expect(find.text(l10n.options), findsOneWidget);
          }
          if (entry.key == 'dns-settings') {
            await tester.scrollUntilVisible(
              find.text(l10n.fallbackFilter),
              240,
              scrollable: find.byType(Scrollable).first,
            );
            expect(find.text(l10n.fallbackFilter), findsOneWidget);
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} / $locale',
          );
          await captureL10nPage(
            tester,
            '${entry.key}-mobile-${locale.toLanguageTag()}',
          );
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final locale in const [Locale('en'), Locale('fa'), Locale('ru')]) {
    testWidgets(
      'critical pages render ${locale.toLanguageTag()} at desktop size',
      (tester) async {
        for (final entry in pages.entries) {
          await pumpL10nPage(
            tester,
            Builder(builder: entry.value),
            locale: locale,
            width: 1100,
            scale: 1.2,
            brightness: Brightness.dark,
          );
          final capture = find.byKey(const ValueKey('l10n-primary-capture'));
          final l10n = AppLocalizations.of(tester.element(capture));
          final marker = switch (entry.key) {
            'add-profile' => find.text(l10n.qrcode),
            'profile-nodes' => find.text('Fixture node · Tokyo'),
            'network-settings' => find.text(l10n.dnsHijack),
            'dns-settings' => find.text(l10n.overrideDns),
            'experimental-settings' => find.text(l10n.overrideExperimental),
            'ntp-settings' => find.text(l10n.overrideNtp),
            'sniffer-settings' => find.text(l10n.overrideSniffer),
            'logs' => find.text(l10n.logs),
            'backup-recovery' => find.text(l10n.remote),
            'update-install' => find.text(l10n.discoverNewVersion),
            _ => find.text(''),
          };
          expect(marker, findsWidgets, reason: '${entry.key} / $locale');
          if (entry.key.endsWith('-settings')) {
            expect(find.text(l10n.options), findsOneWidget);
          }
          if (entry.key == 'dns-settings') {
            await tester.scrollUntilVisible(
              find.text(l10n.fallbackFilter),
              240,
              scrollable: find.byType(Scrollable).first,
            );
            expect(find.text(l10n.fallbackFilter), findsOneWidget);
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} / $locale',
          );
          await captureL10nPage(
            tester,
            '${entry.key}-desktop-dark-${locale.toLanguageTag()}',
          );
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('manual node editor renders localized fields on a narrow phone', (
    tester,
  ) async {
    for (final locale in acceptanceLocales) {
      await pumpL10nPage(
        tester,
        const ProfileNodesView(profile: _profile),
        locale: locale,
        width: 320,
        scale: 1.6,
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(ProfileNodesView)),
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final editorLocale = AppLocalizations.of(
        tester.element(find.byKey(const ValueKey('l10n-primary-capture'))),
      );
      expect(find.text(editorLocale.nodeProtocol), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
      final serverField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == editorLocale.serverAddressLabel,
      );
      final portField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == editorLocale.portLabel,
      );
      expect(
        tester.getTopLeft(serverField).dy,
        lessThan(tester.getTopLeft(portField).dy),
        reason: 'Server and port fields should stack at 320dp / $locale',
      );
      expect(tester.takeException(), isNull, reason: '$locale');
      await captureL10nPage(
        tester,
        'manual-node-mobile-${locale.toLanguageTag()}',
      );
      await tester.tap(find.text(editorLocale.cancel));
      await tester.pumpAndSettle();
      expect(find.text(l10n.nodeSearchHint), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('aggregate source errors re-localize without exposing paths', (
    tester,
  ) async {
    const base = Profile(
      id: 'aggregate-l10n-base',
      label: 'Base subscription',
      autoUpdateDuration: Duration(days: 1),
    );
    const member = Profile(
      id: 'aggregate-l10n-member',
      label: 'Member subscription',
      autoUpdateDuration: Duration(days: 1),
    );
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: const [base, member],
      currentProfileId: base.id,
      aggregates: [
        AggregateProfile(
          id: 'aggregate-l10n',
          name: 'Fixture aggregate',
          baseProfileId: base.id,
          memberIds: const ['aggregate-l10n-member'],
        ),
      ],
    ).withAggregateProfiles();
    final selected = ValueNotifier(const Locale('en'));
    addTearDown(selected.dispose);
    await pumpL10nPage(
      tester,
      const AggregateView(aggregateId: 'aggregate-l10n'),
      localeUpdates: selected,
      width: 800,
      settle: false,
    );
    for (var attempt = 0; attempt < 20; attempt++) {
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final page = find.byType(AggregateView);
    final initialState = tester.state(page);
    for (final locale in acceptanceLocales) {
      selected.value = locale;
      await tester.pump();
      expect(tester.state(page), same(initialState));
      final l10n = AppLocalizations.of(tester.element(page));
      final localizedErrors = [
        l10n.aggregateSourceMissing,
        l10n.uiAggregateSourceUnreadable,
        l10n.profileParseErrorDesc,
      ];
      expect(
        localizedErrors.any(
          (message) => find.text(message).evaluate().isNotEmpty,
        ),
        isTrue,
        reason: 'No localized source error for $locale',
      );
      expect(find.textContaining('aggregate-l10n-member'), findsNothing);
      expect(find.textContaining('\\Users\\'), findsNothing);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
