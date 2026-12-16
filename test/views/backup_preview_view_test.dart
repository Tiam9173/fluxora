import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/views/backup_and_recovery.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  BackupRestorePreview subscriptions({bool broken = false}) {
    final profiles = [
      for (var i = 0; i < 23; i++)
        Profile.normal(label: '订阅 ${i + 1}').copyWith(id: 'p$i'),
    ];
    final config = Config(profiles: profiles, themeProps: const ThemeProps());
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
      ..addFile(
        ArchiveFile.bytes('config.json', utf8.encode(jsonEncode(config))),
      );
    for (var i = 0; i < profiles.length; i++) {
      final body = i == 0
          ? [
              'proxies:',
              for (var j = 0; j < 150; j++)
                '  - {name: n$j, type: direct, skip-cert-verify: true}',
            ].join('\n')
          : broken && i < 4
          ? 'rules: ['
          : 'rules: ["MATCH,DIRECT"]';
      archive.addFile(
        ArchiveFile.bytes('profiles/p$i.yaml', utf8.encode(body)),
      );
    }
    sealBackupArchive(archive, appVersion: '1.1.4-rc.1');
    final bytes = ZipEncoder().encodeBytes(archive);
    return BackupRestorePreview(
      bytes: bytes,
      inspection: inspectBackup(bytes),
      sourceConfig: config,
      option: RecoveryOption.onlyProfiles,
      strategy: RecoveryStrategy.compatible,
      currentFingerprint: '',
      profileDiffs: [
        for (final p in profiles)
          BackupProfileDiff(p.label!, diffConfigs({}, {'name': p.label})),
      ],
      settingsDiff: diffConfigs({}, {}),
    );
  }

  for (final broken in [true, false]) {
    testWidgets('23 profiles with repeated findings, broken: $broken', (
      tester,
    ) async {
      final data = subscriptions(broken: broken);
      final theme = broken ? Brightness.light : Brightness.dark;
      expect(data.canRestore, !broken);
      await pumpPhasePage(
        tester,
        BackupRestorePreviewDialog(preview: data, onPreviewValid: () {}),
        brightness: theme,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('×150'), findsOneWidget);
      expect(find.textContaining('profiles/'), findsNothing);
      expect(find.text('订阅 1'), findsNothing);
      expect(find.text('订阅配置未通过预检。'), findsNothing);
      if (broken) {
        expect(find.text('3 个配置'), findsOneWidget);
        expect(find.textContaining('预览可用订阅 · 20'), findsOneWidget);
        expect(find.text('确认恢复'), findsNothing);
      } else {
        expect(
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, '确认恢复'))
              .onPressed,
          isNotNull,
        );
      }
      await capturePhasePage(tester, 'backup-23-${theme.name}');
      final changes = find.textContaining('差异 · ');
      await tester.ensureVisible(changes);
      await tester.pumpAndSettle();
      await tester.tap(changes);
      await tester.pumpAndSettle();
      expect(find.text('订阅 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (broken) {
        await pumpPhasePage(
          tester,
          BackupInspectionDialog(inspection: data.inspection, export: true),
          brightness: Brightness.dark,
        );
        await tester.pumpAndSettle();
        await capturePhasePage(tester, 'backup-export-23-dark');
        await tester.tap(find.text('3 个配置'));
        await tester.pumpAndSettle();
        for (var i = 2; i <= 4; i++) {
          expect(find.textContaining('订阅 $i · '), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
  BackupRestorePreview preview({bool broken = false}) {
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
      ..addFile(
        ArchiveFile.bytes(
          'config.json',
          utf8.encode(
            jsonEncode({
              'profiles': [],
              if (broken)
                'scriptProps': {
                  'scripts': [
                    {'id': 'missing', 'label': 'Script'},
                  ],
                },
            }),
          ),
        ),
      );
    sealBackupArchive(archive, appVersion: 'Preview');
    final bytes = ZipEncoder().encode(archive);
    return BackupRestorePreview(
      bytes: bytes,
      inspection: inspectBackup(bytes),
      option: RecoveryOption.all,
      strategy: RecoveryStrategy.compatible,
      currentFingerprint: '',
      profileDiffs: [],
      settingsDiff: diffConfigs(
        {'password': 'old-fixture'},
        {
          'password': 'new-fixture',
          'dns': {'enable': true},
        },
      ),
    );
  }

  for (final size in [const Size(320, 720), const Size(1100, 800)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'restore preview and cancellation ${size.width} $brightness',
        (tester) async {
          bool? accepted;
          await pumpPhasePage(
            tester,
            Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () async {
                    accepted = await showDialog<bool>(
                      context: context,
                      builder: (_) =>
                          BackupRestorePreviewDialog(preview: preview()),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
            size: size,
            brightness: brightness,
            scale: size.width < 400 ? 1.3 : 1,
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(find.text('仅预览，尚未应用'), findsOneWidget);
          expect(find.textContaining('old-fixture'), findsNothing);
          expect(find.textContaining('new-fixture'), findsNothing);
          await capturePhasePage(
            tester,
            'backup-preview-${size.width.toInt()}-${brightness.name}',
          );
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('取消'));
          await tester.pumpAndSettle();
          expect(accepted, isNull);
          expect(find.text('Open'), findsOneWidget);
        },
      );
    }
  }

  testWidgets('missing dependency disables confirmation', (tester) async {
    await pumpPhasePage(
      tester,
      BackupRestorePreviewDialog(preview: preview(broken: true)),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '确认恢复'))
          .onPressed,
      isNull,
    );
    await capturePhasePage(tester, 'backup-missing-dependency');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'export defaults to encryption and plaintext requires explicit consent',
    (tester) async {
      await pumpPhasePage(tester, const BackupEncryptDialog());
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(
        find.text(
          '备份包含订阅认证、密码和脚本正文。请妥善保管；密码遗失后无法解密。',
        ),
        findsNothing,
      );
      final toggle = find.byType(Switch);
      expect(tester.widget<Switch>(toggle).value, isTrue);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(TextButton, '确定');
      expect(tester.widget<TextButton>(confirm).onPressed, isNull);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(confirm).onPressed, isNotNull);
      await capturePhasePage(tester, 'backup-sensitive-export');
      expect(tester.takeException(), isNull);
    },
  );
}
