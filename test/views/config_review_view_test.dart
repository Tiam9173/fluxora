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
  TestWidgetsFlutterBinding.ensureInitialized();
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

  testWidgets('syntax failures show location and suppress unparseable diff', (
    tester,
  ) async {
    await pumpPhasePage(tester, ConfigReviewContent(data: data(invalid: true)));
    await tester.pumpAndSettle();
    expect(find.textContaining('ERROR'), findsWidgets);
    await tester.tap(find.text('差异'));
    await tester.pumpAndSettle();
    expect(find.text('配置无法解析，不能计算可靠差异。'), findsOneWidget);
    await capturePhasePage(tester, 'config-invalid');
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
