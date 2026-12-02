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
  }) : bytes = List.unmodifiable(bytes);

  final List<int> bytes;
  final BackupInspection inspection;
  final RecoveryOption option;
  final RecoveryStrategy strategy;
  final String currentFingerprint;
  final ConfigDiffResult settingsDiff;
  final List<BackupProfileDiff> profileDiffs;

  /// Already migrated identities. Reuse them on confirmation so legacy
  /// aggregate IDs cannot be regenerated differently after the preview.
  final Config? sourceConfig;
  bool get canRestore => inspection.canRestore(
    onlyProfiles: option == RecoveryOption.onlyProfiles,
  );
}
