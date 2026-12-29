import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/chain_probe_service.dart';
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

  testWidgets('recorded rule status is available in all app locales', (
    tester,
  ) async {
    for (final locale in AppLocalizations.delegate.supportedLocales) {
      late String report;
      late String recorded;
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
              recorded = context.l10n.uiRecorded;
              report = diagnosticSummary(
                context,
                connection: TrackerInfo.fromJson({
                  'id': 'localized-rule',
                  'chains': ['DIRECT'],
                  'rule': 'MATCH',
                }),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(recorded, isNotEmpty);
      expect(report, contains(recorded));
    }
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

  testWidgets('summary omits unknown start and describes rule neutrally', (
    tester,
  ) async {
    late String report;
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
            report = diagnosticSummary(
              context,
              connection: TrackerInfo.fromJson({
                'id': 'unknown-start',
                'chains': ['DIRECT'],
                'rule': '  MATCH  ',
              }),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(report, isNot(contains('1970-01-01')));
    expect(report, contains('Matched rule · Recorded'));
    expect(report, isNot(contains('Matched rule · Success')));
  });

  testWidgets('blank rule is reported as not provided', (tester) async {
    late String report;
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
            report = diagnosticSummary(
              context,
              connection: TrackerInfo.fromJson({
                'id': 'blank-rule',
                'chains': [''],
                'rule': ' \t ',
              }),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(report, contains('Matched rule · Not provided'));
    expect(report, isNot(contains('Matched rule · Success')));
  });

  testWidgets('chain observation time remains available without a start time', (
    tester,
  ) async {
    late String report;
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
            report = diagnosticSummary(
              context,
              connection: TrackerInfo.fromJson({
                'id': 'probe-time',
                'chains': ['DIRECT'],
              }),
              chain: ChainProbeReport(
                mode: ChainHopMode.twoHop,
                isOverallHealthy: true,
                healthStatus: ChainHealthStatus.healthy,
                hops: const [],
                timestamp: DateTime.utc(2026, 12, 28, 12, 34, 56),
              ),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(report, contains('2026-12-28T12:34:56.000Z'));
    expect(report, isNot(contains('1970-01-01')));
  });
}
