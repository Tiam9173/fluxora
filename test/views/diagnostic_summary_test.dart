import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/views/connection/diagnostic_summary.dart';

void main() {
  testWidgets('network evidence explanation is localized in all app locales', (
    tester,
  ) async {
    final explanations = <String>[];

    for (final locale in AppLocalizations.delegate.supportedLocales) {
      late String explanation;
      late String report;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              explanation = context.l10n.networkEvidenceNoSnapshot;
              report = diagnosticSummary(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      explanations.add(explanation);
      expect(report, contains(explanation));
      expect(report, contains('NO_CONNECTION_EVIDENCE'));
    }

    expect(explanations, hasLength(7));
    expect(explanations.toSet(), hasLength(7));
  });

  testWidgets('direct path summary is accurate and omits connection secrets', (
    tester,
  ) async {
    late String report;
    late String localizedExplanation;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            final connection = TrackerInfo(
              id: 'synthetic',
              start: DateTime.utc(2026, 12, 22),
              metadata: const Metadata(
                host: 'private.example.test',
                network: 'tcp',
              ),
              chains: const ['DIRECT'],
              rule: 'MATCH',
              rulePayload: 'private.example.test',
            );
            localizedExplanation = context.l10n.networkEvidenceDirect;
            report = diagnosticSummary(context, connection: connection);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(report, contains(localizedExplanation));
    expect(report, contains('DIRECT_PATH'));
    expect(report, contains('path_observed'));
    expect(report, isNot(contains('private.example.test')));
  });
}
