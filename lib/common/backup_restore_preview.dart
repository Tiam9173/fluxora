import 'dart:convert';

import 'package:archive/archive.dart';

import 'backup_archive.dart';
import 'config_diff.dart';
import '../enum/enum.dart';
import '../models/config.dart';

class BackupProfileDiff {
  const BackupProfileDiff(this.label, this.diff);
  final String label;
  final ConfigDiffResult diff;
}

class BackupRestorePreview {
  BackupRestorePreview({
    required List<int> bytes,
    required this.inspection,
    required this.option,
    required this.strategy,
    required this.currentFingerprint,
    required this.settingsDiff,
    required this.profileDiffs,
    this.sourceConfig,
    this.manualConflicts = 0,
  }) : bytes = List.unmodifiable(bytes);

  final List<int> bytes;
  final BackupInspection inspection;
  final RecoveryOption option;
  final RecoveryStrategy strategy;
  final String currentFingerprint;
  final ConfigDiffResult settingsDiff;
  final List<BackupProfileDiff> profileDiffs;
  final int manualConflicts;

  /// Already migrated identities. Reuse them on confirmation so legacy
  /// aggregate IDs cannot be regenerated differently after the preview.
  final Config? sourceConfig;
  bool get canRestore =>
      (manualConflicts == 0 || strategy == RecoveryStrategy.override) &&
      inspection.canRestore(
        onlyProfiles: option == RecoveryOption.onlyProfiles,
      );

  // Partial recovery is an explicit, separate preview. Never let an incomplete
  // replacement remove existing profiles or reuse generated aggregate output.
  Set<String> get recoverableProfileIds {
    final config = sourceConfig;
    if (config == null ||
        inspection.canRestore(onlyProfiles: true) ||
        strategy != RecoveryStrategy.compatible ||
        !inspection.integrityVerified ||
        inspection.archive.findFile('.fluxora_marker') == null ||
        inspection.problems.any(
          (problem) =>
              problem.profilesOnly &&
              problem.code != 'invalid-profile' &&
              problem.code != 'missing-profile',
        )) {
      return const {};
    }
    final generated = {
      for (final aggregate in config.aggregates) aggregate.profileId,
    };
    return {
      for (final p in config.profiles)
        if (!generated.contains(p.id) &&
            (inspection.preflights['profiles/${p.id}.yaml'] ??
                        inspection.preflights['profiles/${p.id}.yml'])
                    ?.hasErrors ==
                false)
          p.id,
    };
  }

  /// Keep only the selected bodies and their caches in memory. The normal
  /// preview and confirmation paths validate these bytes again without scripts.
  List<int> recoverableProfileBytes() {
    final ids = recoverableProfileIds;
    if (ids.isEmpty) {
      throw const BackupValidationException(
        'Backup is incomplete or contains invalid references. Nothing was restored.',
      );
    }
    final subset = Archive()
      ..addFile(inspection.archive.findFile('.fluxora_marker')!)
      ..addFile(
        ArchiveFile.bytes(
          'config.json',
          utf8.encode(
            jsonEncode({
              if (inspection.config['manualSourceSlots'] case final Map slots)
                'manualSourceSlots': {
                  for (final id in ids)
                    if (slots.containsKey(id)) id: slots[id],
                },
              'profiles': [
                for (final profile in sourceConfig!.profiles)
                  if (ids.contains(profile.id)) profile.toJson(),
              ],
            }),
          ),
        ),
      );
    final bodies = {
      for (final id in ids) ...['profiles/$id.yaml', 'profiles/$id.yml'],
    };
    for (final file in inspection.archive.files) {
      final parts = file.name.split('/');
      if (parts.first != 'profiles') continue;
      if (bodies.contains(file.name) ||
          (parts.length > 3 &&
              parts[1] == 'providers' &&
              ids.contains(parts[2]))) {
        subset.addFile(file);
      }
    }
    sealBackupArchive(
      subset,
      appVersion: inspection.appVersion ?? 'Fluxora',
      createdAt: inspection.createdAt,
    );
    return ZipEncoder().encodeBytes(subset);
  }
}
