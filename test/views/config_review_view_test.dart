import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/config_review.dart';

import '../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  const source =
      'proxies: [{name: first, type: direct}]\nproxy-groups: [{name: Select, type: select, proxies: [first]}]\nrules: ["MATCH,Select"]\n';
  ConfigReviewData data({bool invalid = false}) {
    final current = preflightConfig(source);
    final candidate = preflightConfig(
      invalid ? 'proxies: [' : source.replaceAll('first', 'second'),
    );
    return ConfigReviewData(
      current: current,
      candidate: candidate,
      diff: candidate.config == null
          ? null
          : diffConfigs(current.config!, candidate.config!),
      isDraft: true,
    );
  }

  for (final size in [const Size(320, 720), const Size(1100, 800)]) {
    for (final brightness in Brightness.values) {
      testWidgets('review and diff layout ${size.width} $brightness', (
        tester,
      ) async {
        await pumpPhasePage(
          tester,
          ConfigReviewContent(data: data()),
          size: size,
          brightness: brightness,
          scale: size.width < 400 ? 1.3 : 1,
        );
        await tester.pumpAndSettle();
        expect(find.text('仅预览，尚未应用'), findsOneWidget);
        await capturePhasePage(
          tester,
          'config-${size.width.toInt()}-${brightness.name}',
        );
        await tester.tap(find.text('差异'));
        await tester.pumpAndSettle();
        expect(find.textContaining('添加 · proxies[second]'), findsOneWidget);
        await capturePhasePage(
          tester,
          'config-diff-${size.width.toInt()}-${brightness.name}',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('diff filter lists changed categories and restores all entries', (
    tester,
  ) async {
    await pumpPhasePage(tester, ConfigReviewContent(data: data()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.uiChanges2));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.uiChanges(3)), findsOneWidget);
    await tester.tap(find.byTooltip(appLocalizations.uiCategory));
    await tester.pumpAndSettle();
    expect(find.textContaining('DNS'), findsNothing);
    await tester.tap(
      find.widgetWithText(
        CheckedPopupMenuItem<ConfigDiffCategory?>,
        '${appLocalizations.aggregateMembers} · 1',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('proxies[second]'), findsNothing);
    expect(find.textContaining('proxy-groups[Select].proxies'), findsOneWidget);
    await tester.tap(find.byTooltip(appLocalizations.uiCategory));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(
        CheckedPopupMenuItem<ConfigDiffCategory?>,
        appLocalizations.filterAll,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('proxies[second]'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('syntax failures show location and suppress unparseable diff', (
    tester,
  ) async {
    await pumpPhasePage(tester, ConfigReviewContent(data: data(invalid: true)));
    await tester.pumpAndSettle();
    expect(find.textContaining('错误'), findsWidgets);
    await tester.tap(find.text('差异'));
    await tester.pumpAndSettle();
    expect(find.text('配置无法解析，不能计算可靠差异。'), findsOneWidget);
    await capturePhasePage(tester, 'config-invalid');
    expect(tester.takeException(), isNull);
  });

  testWidgets('review groups matching findings and keeps every location', (
    tester,
  ) async {
    final report = preflightConfig(
      jsonEncode({
        'proxies': [
          for (var i = 0; i < 150; i++)
            {'name': 'fixture$i', 'type': 'direct', 'skip-cert-verify': true},
          {
            'name': 'broken',
            'type': 'socks5',
            'server': 'test.invalid',
            'port': 70000,
          },
        ],
      }),
    );
    await pumpPhasePage(
      tester,
      ConfigReviewContent(
        data: ConfigReviewData(
          current: data().current,
          candidate: report,
          diff: null,
          isDraft: true,
        ),
      ),
      brightness: Brightness.dark,
      platform: TargetPlatform.android,
    );
    await tester.pumpAndSettle();
    final warning = find.text(
      appLocalizations.uiConfigTlsVerificationDisabledMessage,
    );
    final error = find.text(appLocalizations.uiConfigPortRangeMessage);
    expect(warning, findsOneWidget);
    expect(
      tester.getTopLeft(error).dy,
      lessThan(tester.getTopLeft(warning).dy),
    );
    expect(find.text('${appLocalizations.uiWarning} 150'), findsOneWidget);
    expect(find.textContaining('proxies[0]'), findsNothing);
    await capturePhasePage(tester, 'config-150-warnings-mobile');
    await tester.tap(warning);
    await tester.pumpAndSettle();
    expect(find.textContaining('proxies[0].skip-cert-verify'), findsOneWidget);
    expect(find.textContaining('proxies[149].skip-cert-verify'), findsNothing);
    await capturePhasePage(tester, 'config-150-warnings-expanded');
    final more = find.textContaining('显示更多');
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('proxies[149].skip-cert-verify'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a truncated report keeps errors beyond the display limit visible',
    (tester) async {
      final report = preflightConfig(
        'proxies: [{name: sample, type: direct, skip-cert-verify: true}, '
        '{name: broken, type: socks5, server: test.invalid, port: 70000}]',
        maxIssues: 1,
      );
      expect(report.issues.single.severity, ConfigIssueSeverity.error);
      expect(report.issues.single.code, 'port_range');
      await pumpPhasePage(
        tester,
        ConfigReviewContent(
          data: ConfigReviewData(
            current: report,
            candidate: report,
            diff: null,
            isDraft: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          appLocalizations.uiConfigReviewSummary(
            1,
            appLocalizations.uiErrorsFound,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          appLocalizations.uiTheDisplayLimitWasReachedChecksStillCovered,
        ),
        findsOneWidget,
      );
      expect(find.text(appLocalizations.uiNoConfirmedErrors), findsNothing);
    },
  );

  testWidgets('scope details are available without a spurious finding', (
    tester,
  ) async {
    await pumpPhasePage(tester, ConfigReviewContent(data: data()));
    await tester.pumpAndSettle();
    final scope = find.text(appLocalizations.uiConfigRuntimeNotVerifiedMessage);
    expect(scope, findsNothing);
    expect(find.textContaining('共 1 项'), findsNothing);
    expect(find.text(appLocalizations.uiNoConfirmedErrors), findsOneWidget);
    await tester.tap(find.text(appLocalizations.uiPreviewOnlyNotApplied));
    await tester.pumpAndSettle();
    expect(scope, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('read failure can retry without exposing raw error data', (
    tester,
  ) async {
    var attempts = 0;
    await pumpPhasePage(
      tester,
      ConfigReviewPage(
        load: () async {
          if (attempts++ == 0) throw const FileSystemException('private-token');
          return data();
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('private-token'), findsNothing);
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(find.text('仅预览，尚未应用'), findsOneWidget);
  });

  testWidgets(
    'review loader preserves bytes, files and settings without executing scripts',
    (tester) async {
      await tester.runAsync(() async {
        final originalDir = appPath.dataDir;
        final temp = await Directory.systemTemp.createTemp(
          'fluxora_readonly_review_',
        );
        appPath.dataDir = Completer<Directory>()..complete(temp);
        try {
          const profile = Profile(
            id: 'saved',
            autoUpdateDuration: Duration(days: 1),
          );
          final file = File(await appPath.getProfilePath(profile.id));
          await file.parent.create(recursive: true);
          await file.writeAsString(source);
          globalState.config = globalState.config.copyWith(
            profiles: [profile],
            scriptProps: const ScriptProps(
              currentId: 'untrusted',
              scripts: [
                Script(
                  id: 'untrusted',
                  label: 'Untrusted',
                  content: 'throw "MUST NOT EXECUTE";',
                ),
              ],
            ),
          );
          final before = await file.readAsBytes();
          final settings = jsonEncode(globalState.config);
          final review = await loadProfileConfigReview(profile);
          expect(
            review.candidate.issues.any((i) => i.code == 'script_not_executed'),
            isTrue,
          );
          expect(await file.readAsBytes(), before);
          expect(jsonEncode(globalState.config), settings);
          expect(
            await temp
                .list(recursive: true)
                .where((entry) => entry is File)
                .length,
            1,
          );
          final missing = profile.copyWith(id: 'missing');
          await expectLater(
            loadProfileConfigReview(missing),
            throwsFormatException,
          );
          expect(
            await File(await appPath.getProfilePath(missing.id)).exists(),
            isFalse,
          );
        } finally {
          appPath.dataDir = originalDir;
          await temp.delete(recursive: true);
        }
      });
    },
  );
}
