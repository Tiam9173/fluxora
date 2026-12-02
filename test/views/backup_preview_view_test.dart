import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/views/backup_and_recovery.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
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
