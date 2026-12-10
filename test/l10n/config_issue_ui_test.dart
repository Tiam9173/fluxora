import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_issue_localizations.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/backup_and_recovery.dart';
import 'package:fluxora/views/profiles/config_review.dart';

import '../support/phase_acceptance.dart';
import '../support/l10n_acceptance_fonts.dart';

const _locales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TC'),
  Locale('ja'),
  Locale('ko'),
  Locale('ru'),
  Locale('fa'),
];

const _invalidConfig = '''
proxies:
  - {name: repeated, type: trojan, server: example.test, port: -1, skip-cert-verify: true, dialer-proxy: missing}
  - {name: repeated, type: direct}
proxy-groups:
  - {name: Main, type: select, proxies: [Main]}
dns: {enable: true, nameserver: []}
allow-lan: true
rules: ['DOMAIN-SUFFIX,example.test,absent']
''';

Future<void> _pump(
  WidgetTester tester,
  Widget page,
  Locale locale, {
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: materialLocale(locale),
        supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
        localizationsDelegates: const [
          FluxoraLocalizationDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: fluxoraMaterialTheme(
          ThemeData(
            brightness: brightness,
            fontFamily: l10nAcceptanceFontFamily(locale),
            fontFamilyFallback: l10nAcceptanceFontFallback,
          ),
          FluxoraSurfaceStyle.hybrid,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.6),
            disableAnimations: true,
          ),
          child: RepaintBoundary(
            key: const ValueKey('phase-capture'),
            child: child!,
          ),
        ),
        home: Builder(
          builder: (context) {
            globalState.theme = CommonTheme.of(context, 1.6);
            globalState.measure = Measure.of(context, 1.6);
            return Scaffold(body: page);
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);

  test(
    'real preflight findings translate while retaining diagnostic paths',
    () async {
      final report = preflightConfig(_invalidConfig, scriptPending: true);
      expect(report.hasErrors, isTrue);
      final original = report.issues.map((issue) => issue.message).toList();
      await AppLocalizations.load(const Locale('en'));
      final english = report.issues
          .map((issue) => localizedConfigIssue(issue, AppLocalizations.current))
          .toList();
      for (final locale in _locales) {
        final l10n = await AppLocalizations.load(locale);
        for (var i = 0; i < report.issues.length; i++) {
          final issue = report.issues[i];
          final translated = localizedConfigIssue(issue, l10n);
          expect(translated.message, isNotEmpty);
          expect(translated.suggestion, isNotEmpty);
          if (locale.languageCode != 'en') {
            expect(
              translated.message,
              isNot(english[i].message),
              reason: '$locale ${issue.code}',
            );
            expect(
              translated.suggestion,
              isNot(english[i].suggestion),
              reason: '$locale ${issue.code}',
            );
          }
          if (issue.code == 'duplicate_name') {
            expect(translated.message, contains('proxies[0]'));
          }
        }
      }
      expect(report.issues.map((issue) => issue.message).toList(), original);
    },
  );

  test('unknown issue codes retain original details', () async {
    final l10n = await AppLocalizations.load(const Locale('fa'));
    const issue = ConfigPreflightIssue(
      severity: ConfigIssueSeverity.unknown,
      code: 'future_code',
      path: 'fixture.path',
      message: 'Future diagnostic detail',
      suggestion: 'Future recovery advice',
    );
    expect(localizedConfigIssue(issue, l10n), (
      message: issue.message,
      suggestion: issue.suggestion,
    ));
  });

  for (final locale in _locales) {
    testWidgets(
      'review and backup share translated findings at 320dp $locale',
      (tester) async {
        final report = preflightConfig('proxies: [');
        final issue = report.issues.single;
        final brightness = _locales.indexOf(locale).isEven
            ? Brightness.light
            : Brightness.dark;
        await _pump(
          tester,
          ConfigReviewContent(
            data: ConfigReviewData(
              current: report,
              candidate: report,
              diff: null,
              isDraft: true,
            ),
          ),
          locale,
          brightness: brightness,
        );
        final l10n = AppLocalizations.current;
        expect(
          Directionality.of(tester.element(find.byType(ConfigReviewContent))),
          locale.languageCode == 'fa' ? TextDirection.rtl : TextDirection.ltr,
        );
        final translated = localizedConfigIssue(issue, l10n);
        final summary = find.text(translated.message);
        await tester.scrollUntilVisible(
          summary,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(summary);
        await tester.pumpAndSettle();
        expect(find.text(translated.suggestion), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureL10nPhasePage(
          tester,
          locale,
          'l10n-review-${locale.toString()}-320-${brightness.name}',
        );

        final inspection = BackupInspection(
          archive: Archive(),
          config: const {},
          integrityVerified: true,
          problems: const [
            BackupProblem('missing-profile', 'RAW_BACKUP_MESSAGE'),
          ],
          preflights: {'fixture.yaml': report},
        );
        await _pump(
          tester,
          BackupInspectionDialog(inspection: inspection),
          locale,
          brightness: brightness,
        );
        expect(find.text('RAW_BACKUP_MESSAGE'), findsNothing);
        final profile = find.text('fixture.yaml');
        await tester.scrollUntilVisible(
          profile,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(profile);
        await tester.pumpAndSettle();
        final details = find.text(
          '${translated.message}\n${translated.suggestion}',
        );
        await tester.ensureVisible(details);
        await tester.pumpAndSettle();
        expect(details, findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureL10nPhasePage(
          tester,
          locale,
          'l10n-backup-${locale.toString()}-320-${brightness.name}',
        );
      },
    );
  }
}
