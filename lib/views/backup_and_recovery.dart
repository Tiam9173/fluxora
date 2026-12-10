import 'dart:typed_data';
import 'dart:io';

import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/config_issue_localizations.dart';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/dav_client.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/fluxora/fluxora_status.dart';
import 'package:fluxora/widgets/chip.dart';
import 'package:fluxora/widgets/input.dart';
import 'package:fluxora/widgets/list.dart';
import 'package:fluxora/widgets/text.dart';
import 'package:fluxora/widgets/section_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

class BackupAndRecovery extends ConsumerStatefulWidget {
  const BackupAndRecovery({super.key});
  @override
  ConsumerState<BackupAndRecovery> createState() => _BackupAndRecoveryState();
}

class _BackupAndRecoveryState extends ConsumerState<BackupAndRecovery> {
  bool _busy = false;
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        globalState.showNotifier(
          context.l10n.uiTheOperationDidNotFinishCheckTheFile,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showAddWebDAV(DAV? dav) async {
    await globalState.showCommonDialog<String>(
      child: WebDAVFormDialog(dav: dav?.copyWith()),
    );
  }

  Future<({List<int> bytes, bool encrypt, String password})?>
  _prepareExport() async {
    final choice = await globalState
        .showCommonDialog<({bool encrypt, String password})>(
          child: const BackupEncryptDialog(),
        );
    if (choice == null || !mounted) return null;
    final bytes = await globalState.appController.safeRun<List<int>>(
      () => globalState.appController.backupData(),
      needLoading: true,
      title: appLocalizations.backup,
    );
    if (bytes == null || !mounted) return null;
    final inspection = await globalState.appController
        .safeRun<BackupInspection>(
          () => globalState.appController.inspectBackupData(bytes),
          needLoading: true,
        );
    if (inspection == null || !mounted) return null;
    final accepted = await globalState.showCommonDialog<bool>(
      child: BackupInspectionDialog(inspection: inspection, export: true),
    );
    if (accepted != true || !mounted) return null;
    return (bytes: bytes, encrypt: choice.encrypt, password: choice.password);
  }

  Future<void> _backupOnWebDAV(DAVClient client) async {
    final payload = await _prepareExport();
    if (payload == null) return;
    final res = await globalState.appController.safeRun<bool>(
      () => client.backup(
        Uint8List.fromList(payload.bytes),
        password: payload.encrypt ? payload.password : null,
      ),
      needLoading: true,
      title: appLocalizations.backup,
    );
    if (res == true && mounted) _showBackupSuccess();
  }

  void _showBackupSuccess() {
    globalState.showMessage(
      title: appLocalizations.backup,
      message: TextSpan(text: appLocalizations.backupSuccess),
      cancelable: false,
    );
  }

  Future<List<int>?> _decodeBackup(List<int> data) async {
    if (data.length > backupMaxBytes + 64) {
      throw const BackupValidationException('Backup exceeds 128 MiB.');
    }
    final encrypted =
        data.length >= kBackupCryptoMagic.length &&
        String.fromCharCodes(data.take(kBackupCryptoMagic.length)) ==
            kBackupCryptoMagic;
    if (!encrypted) return data;
    final password = await globalState.showCommonDialog<String>(
      child: const BackupPasswordDialog(),
    );
    if (password == null || password.isEmpty || !mounted) return null;
    return globalState.appController.safeRun<List<int>>(
      () async {
        try {
          return await BackupCrypto.decrypt(Uint8List.fromList(data), password);
        } on Object {
          throw appLocalizations.wrongBackupPassword;
        }
      },
      needLoading: true,
      title: appLocalizations.recovery,
    );
  }

  Future<void> _openBackup(List<int> bytes, {required bool viewOnly}) async {
    final data = await _decodeBackup(bytes);
    if (data == null || !mounted) return;
    if (viewOnly) {
      final inspection = await globalState.appController
          .safeRun<BackupInspection>(
            () => globalState.appController.inspectBackupData(data),
            needLoading: true,
          );
      if (inspection == null || !mounted) return;
      final preview = await globalState.showCommonDialog<bool>(
        child: BackupInspectionDialog(inspection: inspection),
      );
      if (preview != true || !mounted) return;
    }
    final option = await globalState.showCommonDialog<RecoveryOption>(
      child: const RecoveryOptionsDialog(),
    );
    if (option == null || !mounted) return;
    final preview = await globalState.appController
        .safeRun<BackupRestorePreview>(
          () => globalState.appController.previewRecoveryData(data, option),
          needLoading: true,
          title: appLocalizations.recovery,
        );
    if (preview == null || !mounted) return;
    final confirmed = await globalState.showCommonDialog<bool>(
      child: BackupRestorePreviewDialog(preview: preview),
    );
    if (confirmed != true || !mounted) return;
    final result = await globalState.appController.safeRun<List<String>>(
      () => globalState.appController.confirmRecovery(preview),
      needLoading: true,
      title: appLocalizations.recovery,
      silence: false,
    );
    if (result == null || !mounted) return;
    globalState.showMessage(
      title: appLocalizations.recovery,
      message: TextSpan(text: appLocalizations.recoverySuccess),
      cancelable: false,
    );
  }

  Future<void> _handleRecoveryOnWebDAV(
    BuildContext context,
    DAVClient client, {
    bool viewOnly = false,
  }) async {
    final entries = await globalState.appController.safeRun<List<BackupEntry>>(
      () => client.getBackupEntries(),
      needLoading: true,
      title: appLocalizations.recovery,
    );
    if (!mounted) return;
    if (entries == null) return;
    if (entries.isEmpty) {
      globalState.showNotifier(appLocalizations.noBackupFileFound);
      return;
    }
    final selected = await globalState.showCommonDialog<BackupEntry>(
      child: BackupVersionsDialog(entries: entries),
    );
    if (selected == null || !mounted) return;
    final bytes = await globalState.appController.safeRun<List<int>>(
      () => client.recovery(selected.name),
      needLoading: true,
    );
    if (bytes != null && mounted) await _openBackup(bytes, viewOnly: viewOnly);
  }

  Future<void> _backupOnLocal(BuildContext context) async {
    final payload = await _prepareExport();
    if (payload == null) return;
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final plain = Uint8List.fromList(payload.bytes);
        final bytes = payload.encrypt
            ? await BackupCrypto.encrypt(plain, payload.password)
            : plain;
        final name =
            '${utils.getBackupFileName()}${payload.encrypt ? '.enc' : ''}';
        return await picker.saveFile(name, bytes) != null;
      },
      needLoading: true,
      title: appLocalizations.backup,
    );
    if (res == true && mounted) _showBackupSuccess();
  }

  Future<void> _handleRecoveryOnLocal(
    BuildContext context, {
    bool viewOnly = false,
  }) async {
    final selected = await picker.pickerFile(withData: false);
    if (selected == null || !mounted) return;
    final bytes = await globalState.appController.safeRun<List<int>>(() async {
      if (selected.path case final path?) {
        final file = File(path);
        if (await file.length() > backupMaxBytes + 64) {
          throw const BackupValidationException('Backup exceeds 128 MiB.');
        }
        return file.readAsBytes();
      }
      return selected.bytes ?? <int>[];
    }, needLoading: true);
    if (bytes != null && mounted) await _openBackup(bytes, viewOnly: viewOnly);
  }

  void _handleChange(String? value, WidgetRef ref) {
    if (value == null) {
      return;
    }
    ref
        .read(appDAVSettingProvider.notifier)
        .updateState((state) => state?.copyWith(fileName: value));
  }

  Future<void> _handleUpdateRecoveryStrategy(WidgetRef ref) async {
    final recoveryStrategy = ref.read(
      appSettingProvider.select((state) => state.recoveryStrategy),
    );
    final res = await globalState.showCommonDialog(
      child: OptionsDialog<RecoveryStrategy>(
        title: appLocalizations.recoveryStrategy,
        options: RecoveryStrategy.values,
        textBuilder: (mode) => Intl.message('recoveryStrategy_${mode.name}'),
        value: recoveryStrategy,
      ),
    );
    if (res == null) {
      return;
    }
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(recoveryStrategy: res));
  }

  @override
  Widget build(BuildContext context) {
    final dav = ref.watch(appDAVSettingProvider);
    final client = dav != null ? DAVClient(dav) : null;
    final compact =
        MediaQuery.sizeOf(context).width < 420 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final accountAction = FilledButton.tonal(
      onPressed: () => _showAddWebDAV(dav),
      child: Text(dav == null ? appLocalizations.bind : appLocalizations.edit),
    );
    return generateListView([
      if (_busy && (ModalRoute.of(context)?.isCurrent ?? true))
        Semantics(
          liveRegion: true,
          label: context.l10n.uiProcessingBackupOperation,
          child: const LinearProgressIndicator(),
        ),
      ...generateSection(
        title: appLocalizations.remote,
        items: [
          if (dav == null)
            ListItem(
              leading: compact ? null : const SectionIcon(Icons.cloud_rounded),
              title: Text(appLocalizations.noInfo),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FluxoraSpacing.sm,
                children: [
                  Text(appLocalizations.pleaseBindWebDAV),
                  if (compact) accountAction,
                ],
              ),
              trailing: compact ? null : accountAction,
            )
          else ...[
            ListItem(
              leading: compact ? null : const SectionIcon(Icons.cloud_rounded),
              title: TooltipText(
                text: Text(
                  dav.user,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FluxoraSpacing.sm,
                  children: [
                    FutureBuilder<bool>(
                      future: client!.pingCompleter.future,
                      builder: (_, snapshot) {
                        final waiting =
                            snapshot.connectionState != ConnectionState.done;
                        final connected = snapshot.data == true;
                        final color = waiting
                            ? context.colorScheme.onSurfaceVariant
                            : connected
                            ? FluxoraColorSet.of(
                                Theme.of(context).brightness,
                              ).success
                            : context.colorScheme.error;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: FluxoraSpacing.xs,
                          children: [
                            Icon(
                              waiting
                                  ? Icons.more_horiz
                                  : connected
                                  ? Icons.check_circle_outline
                                  : Icons.error_outline,
                              size: 18,
                              color: color,
                            ),
                            Expanded(
                              child: Text(
                                waiting
                                    ? context.l10n.uiCheckingConnection
                                    : connected
                                    ? context.l10n.connectionConnected
                                    : context.l10n.healthError,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    if (compact) accountAction,
                  ],
                ),
              ),
              trailing: compact ? null : accountAction,
            ),
            ListItem.input(
              leading: const SectionIcon(Icons.description_rounded),
              title: Text(appLocalizations.file),
              subtitle: Text(dav.fileName),
              delegate: InputDelegate(
                title: appLocalizations.file,
                value: dav.fileName,
                resetValue: defaultDavFileName,
                onChanged: (value) {
                  _handleChange(value, ref);
                },
              ),
            ),
            ListItem(
              leading: const SectionIcon(Icons.cloud_upload_rounded),
              onTap: () {
                _run(() => _backupOnWebDAV(client));
              },
              title: Text(appLocalizations.backup),
              subtitle: Text(appLocalizations.remoteBackupDesc),
            ),
            ListItem(
              leading: const SectionIcon(Icons.inventory_2_rounded),
              onTap: () => _run(
                () => _handleRecoveryOnWebDAV(context, client, viewOnly: true),
              ),
              title: Text(context.l10n.uiViewBackups),
            ),
            ListItem(
              leading: const SectionIcon(Icons.restore_rounded),
              onTap: () {
                _run(() => _handleRecoveryOnWebDAV(context, client));
              },
              title: Text(context.l10n.uiPreviewRestore),
              subtitle: Text(appLocalizations.remoteRecoveryDesc),
            ),
          ],
        ],
      ),
      ...generateSection(
        title: appLocalizations.local,
        items: [
          ListItem(
            leading: const SectionIcon(Icons.save_alt_rounded),
            onTap: () {
              _run(() => _backupOnLocal(context));
            },
            title: Text(appLocalizations.backup),
            subtitle: Text(appLocalizations.localBackupDesc),
          ),
          ListItem(
            leading: const SectionIcon(Icons.inventory_2_rounded),
            onTap: () =>
                _run(() => _handleRecoveryOnLocal(context, viewOnly: true)),
            title: Text(context.l10n.uiViewBackup),
          ),
          ListItem(
            leading: const SectionIcon(Icons.restore_rounded),
            onTap: () {
              _run(() => _handleRecoveryOnLocal(context));
            },
            title: Text(context.l10n.uiPreviewRestore),
            subtitle: Text(appLocalizations.localRecoveryDesc),
          ),
        ],
      ),
      ...generateSection(
        title: appLocalizations.options,
        items: [
          Consumer(
            builder: (_, ref, _) {
              final recoveryStrategy = ref.watch(
                appSettingProvider.select((state) => state.recoveryStrategy),
              );
              return ListItem(
                onTap: () {
                  _handleUpdateRecoveryStrategy(ref);
                },
                title: Text(appLocalizations.recoveryStrategy),
                trailing: FilledButton(
                  onPressed: () {
                    _handleUpdateRecoveryStrategy(ref);
                  },
                  child: Text(
                    Intl.message('recoveryStrategy_${recoveryStrategy.name}'),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ]);
  }
}

class BackupInspectionDialog extends StatelessWidget {
  const BackupInspectionDialog({
    super.key,
    required this.inspection,
    this.export = false,
  });
  final BackupInspection inspection;
  final bool export;

  @override
  Widget build(BuildContext context) => CommonDialog(
    title: context.l10n.uiBackupContents,
    maxWidth: 640,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(appLocalizations.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(
          export
              ? inspection.complete
                    ? context.l10n.uiExportBackup
                    : context.l10n.uiExportIncompleteBackup
              : context.l10n.uiPreviewRestore,
        ),
      ),
    ],
    child: _BackupSummary(inspection: inspection),
  );
}

class _BackupSummary extends StatefulWidget {
  const _BackupSummary({required this.inspection});
  final BackupInspection inspection;

  @override
  State<_BackupSummary> createState() => _BackupSummaryState();
}

class _BackupSummaryState extends State<_BackupSummary> {
  BackupInspection get inspection => widget.inspection;
  var _profileLimit = 20;

  String _problem(BackupProblem problem) => switch (problem.code) {
    'missing-profile' => context.l10n.extraBackupMissingProfile,
    'missing-background' => context.l10n.extraBackupMissingBackground,
    'missing-decryption-key' => context.l10n.extraBackupMissingDecryptionKey,
    'invalid-profile' => context.l10n.extraBackupInvalidProfile,
    'missing-script' => context.l10n.extraBackupMissingScript,
    'missing-current-script' => context.l10n.extraBackupMissingCurrentScript,
    'missing-current-profile' => context.l10n.extraBackupMissingCurrentProfile,
    'missing-aggregate-source' =>
      context.l10n.extraBackupMissingAggregateSource,
    'missing-current-aggregate' =>
      context.l10n.extraBackupMissingCurrentAggregate,
    'missing-chain-profile' => context.l10n.extraBackupMissingChainProfile,
    'missing-local-provider' => context.l10n.extraBackupMissingLocalProvider,
    'invalid-settings-schema' => context.l10n.extraBackupInvalidSettingsSchema,
    'missing-override-profile' =>
      context.l10n.extraBackupMissingOverrideProfile,
    _ => problem.message,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      StatusCapsule(
        status: inspection.integrityVerified
            ? FluxoraStatusKind.connected
            : FluxoraStatusKind.unknown,
        maxLines: 2,
        label: inspection.integrityVerified
            ? context.l10n.uiFileIntegrityVerified
            : context.l10n.uiLegacyFormatNoIntegrityManifest,
      ),
      if (inspection.schemaVersion != null)
        Text(
          '${context.l10n.uiSchema} ${inspection.schemaVersion} · '
          '${redactConfigText(inspection.appVersion ?? 'Fluxora')}',
        ),
      if (inspection.createdAt != null)
        Text(
          DateFormat.yMd().add_Hms().format(inspection.createdAt!.toLocal()),
        ),
      const SizedBox(height: 12),
      Text(
        context.l10n.uiProfilesScripts(
          inspection.profileCount,
          inspection.scriptCount,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: FluxoraSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FluxoraSpacing.sm,
          children: [
            Icon(
              inspection.complete
                  ? Icons.inventory_2_outlined
                  : Icons.error_outline,
              size: 20,
              color: inspection.complete
                  ? context.colorScheme.primary
                  : context.colorScheme.error,
            ),
            Expanded(
              child: Text(
                inspection.complete
                    ? context.l10n.uiCompleteWithinTheIncludedScope
                    : context.l10n.uiIncompleteBackupOrInvalidConfiguration,
                style: context.textTheme.titleSmall?.copyWith(
                  color: inspection.complete
                      ? context.colorScheme.onSurface
                      : context.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(context.l10n.uiIncludedAndExcludedData),
        childrenPadding: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
        children: [
          Text(
            context
                .l10n
                .uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches,
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          Text(
            context
                .l10n
                .uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared,
          ),
        ],
      ),
      if (inspection.archive.findFile('.fluxora_marker') == null)
        Text(context.l10n.uiLegacyBackupsFromOtherClientsImportProfilesOnly),
      const SizedBox(height: 8),
      Text(context.l10n.uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere),
      for (final problem in inspection.problems.take(20))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _problem(problem),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (inspection.problems.length > 20)
        Text(context.l10n.uiMoreIssues(inspection.problems.length - 20)),
      for (final entry in inspection.preflights.entries.take(_profileLimit))
        if (entry.value.issues.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(redactConfigText(entry.key)),
            subtitle: Text(
              context.l10n.uiPreflightFindings(entry.value.issues.length),
            ),
            children: [
              for (final issue in entry.value.issues.take(20))
                ListTile(
                  dense: true,
                  title: Text(
                    '${configIssueSeverityLabel(issue.severity, context.l10n)} · ${issue.path}',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: switch (issue.severity) {
                        ConfigIssueSeverity.error => context.colorScheme.error,
                        ConfigIssueSeverity.warning => FluxoraColorSet.of(
                          Theme.of(context).brightness,
                        ).warning,
                        ConfigIssueSeverity.unknown => FluxoraColorSet.of(
                          Theme.of(context).brightness,
                        ).info,
                        ConfigIssueSeverity.info =>
                          context.colorScheme.onSurfaceVariant,
                      },
                    ),
                  ),
                  subtitle: Text(
                    '${localizedConfigIssue(issue, context.l10n).message}\n'
                    '${localizedConfigIssue(issue, context.l10n).suggestion}',
                  ),
                ),
              if (entry.value.issues.length > 20)
                Text(context.l10n.uiShowingTheFirstFindings),
            ],
          ),
      if (_profileLimit < inspection.preflights.length)
        TextButton(
          onPressed: () => setState(() => _profileLimit += 20),
          child: Text(
            context.l10n.uiMoreProfiles(
              inspection.preflights.length - _profileLimit,
            ),
          ),
        ),
    ],
  );
}

class BackupRestorePreviewDialog extends StatelessWidget {
  const BackupRestorePreviewDialog({super.key, required this.preview});
  final BackupRestorePreview preview;

  @override
  Widget build(BuildContext context) => CommonDialog(
    title: context.l10n.uiRestorePreview,
    maxWidth: 720,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(appLocalizations.cancel),
      ),
      FilledButton(
        onPressed: preview.canRestore
            ? () => Navigator.pop(context, true)
            : null,
        child: Text(context.l10n.uiConfirmRestore),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FluxoraCard(
          padding: const EdgeInsets.all(FluxoraSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FluxoraSpacing.sm,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FluxoraSpacing.sm,
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    color: context.colorScheme.primary,
                    size: 20,
                  ),
                  Expanded(
                    child: Text(
                      context.l10n.uiPreviewOnlyNothingApplied,
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              Text(
                '${preview.option == RecoveryOption.onlyProfiles ? appLocalizations.recoveryProfiles : appLocalizations.recoveryAll} · '
                '${Intl.message('recoveryStrategy_${preview.strategy.name}')}',
              ),
              Text(
                context.l10n.uiConfirmingWritesLocalConfiguration,
                style: context.textTheme.bodySmall,
              ),
              if (!preview.canRestore)
                Text(
                  context.l10n.uiMissingOrInvalidContentsBlockRestore,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _BackupSummary(inspection: preview.inspection),
        const Divider(height: 32),
        _BackupDiff(
          title: context.l10n.uiSettingsAndReferences,
          diff: preview.settingsDiff,
        ),
        _BackupProfileDiffs(items: preview.profileDiffs),
      ],
    ),
  );
}

class _BackupProfileDiffs extends StatefulWidget {
  const _BackupProfileDiffs({required this.items});
  final List<BackupProfileDiff> items;
  @override
  State<_BackupProfileDiffs> createState() => _BackupProfileDiffsState();
}

class _BackupProfileDiffsState extends State<_BackupProfileDiffs> {
  var _limit = 20;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final item in widget.items.take(_limit))
        _BackupDiff(title: item.label, diff: item.diff),
      if (_limit < widget.items.length)
        TextButton(
          onPressed: () => setState(() => _limit += 20),
          child: Text(
            context.l10n.uiMoreDifferences(widget.items.length - _limit),
          ),
        ),
    ],
  );
}

class _BackupDiff extends StatefulWidget {
  const _BackupDiff({required this.title, required this.diff});
  final String title;
  final ConfigDiffResult diff;
  @override
  State<_BackupDiff> createState() => _BackupDiffState();
}

class _BackupDiffState extends State<_BackupDiff> {
  int _visible = 20;
  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text(widget.title),
    subtitle: Text(
      widget.diff.hasChanges
          ? context.l10n.uiChanges(widget.diff.totalChanges)
          : context.l10n.aggregateNoDiff,
    ),
    children: [
      for (final entry in widget.diff.entries.take(_visible))
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(
            '${configDiffKindLabel(entry.kind, context.l10n)} · ${entry.path}',
          ),
          subtitle: SelectableText(
            entry.secretChanged
                ? context.l10n.uiSecretChangedValuesAreHidden
                : '${entry.before ?? '—'}\n→ ${entry.after ?? '—'}',
            textDirection: entry.secretChanged ? null : TextDirection.ltr,
          ),
        ),
      if (_visible < widget.diff.entries.length)
        TextButton(
          onPressed: () => setState(() => _visible += 20),
          child: Text(context.l10n.uiShowMore),
        ),
      if (widget.diff.truncated)
        Text(
          context.l10n.uiDisplayIsLimitedTotalChanges(widget.diff.totalChanges),
        ),
    ],
  );
}

/// item 6 (Bettbox 1.19.3) — pick which backup to restore.
///
/// Versioned backups show the UTC instant decoded from their name (not the
/// server's mtime, which is the server's clock and can be wrong). Legacy backups
/// are labelled so they are never confused with a version.
class BackupVersionsDialog extends StatefulWidget {
  final List<BackupEntry> entries;

  const BackupVersionsDialog({super.key, required this.entries});

  @override
  State<BackupVersionsDialog> createState() => _BackupVersionsDialogState();
}

class _BackupVersionsDialogState extends State<BackupVersionsDialog> {
  late BackupEntry _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.entries.first;
  }

  String _formatUtc(DateTime utc) =>
      '${DateFormat.yMd().add_Hms().format(utc.toUtc())} UTC';

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.selectBackupVersion,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...widget.entries
                  .map<Widget>((entry) {
                    final timestamp = entry.timestamp;
                    final subtitle = entry.isVersioned && timestamp != null
                        ? _formatUtc(timestamp)
                        : appLocalizations.legacyBackup;

                    return ListItem<BackupEntry>.radio(
                      title: Row(
                        children: [
                          // P1 ② — an encrypted backup needs its password at
                          // restore time; mark it before the user picks it.
                          if (entry.isEncrypted) ...[
                            Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(subtitle),
                      delegate: RadioDelegate<BackupEntry>(
                        value: entry,
                        groupValue: _selected,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selected = val;
                            });
                          }
                        },
                      ),
                    );
                  })
                  .separated(const Divider(height: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class RecoveryOptionsDialog extends StatefulWidget {
  const RecoveryOptionsDialog({super.key});

  @override
  State<RecoveryOptionsDialog> createState() => _RecoveryOptionsDialogState();
}

class _RecoveryOptionsDialogState extends State<RecoveryOptionsDialog> {
  void _handleOnTab(RecoveryOption? value) {
    if (value == null) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.recovery,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Wrap(
        children: [
          ListItem(
            onTap: () {
              _handleOnTab(RecoveryOption.onlyProfiles);
            },
            title: Text(appLocalizations.recoveryProfiles),
          ),
          ListItem(
            onTap: () {
              _handleOnTab(RecoveryOption.all);
            },
            title: Text(appLocalizations.recoveryAll),
          ),
        ],
      ),
    );
  }
}

class WebDAVFormDialog extends ConsumerStatefulWidget {
  final DAV? dav;

  const WebDAVFormDialog({super.key, this.dav});

  @override
  ConsumerState<WebDAVFormDialog> createState() => _WebDAVFormDialogState();
}

class _WebDAVFormDialogState extends ConsumerState<WebDAVFormDialog> {
  late TextEditingController uriController;
  late TextEditingController userController;
  late TextEditingController passwordController;
  final _obscureController = ValueNotifier<bool>(true);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    uriController = TextEditingController(text: widget.dav?.uri);
    userController = TextEditingController(text: widget.dav?.user);
    passwordController = TextEditingController(text: widget.dav?.password);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(appDAVSettingProvider.notifier).value = DAV(
      uri: uriController.text,
      user: userController.text,
      password: passwordController.text,
    );
    Navigator.pop(context);
  }

  void _delete() {
    ref.read(appDAVSettingProvider.notifier).value = null;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _obscureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.webDAVConfiguration,
      actions: [
        if (widget.dav != null)
          TextButton(onPressed: _delete, child: Text(appLocalizations.delete)),
        TextButton(onPressed: _submit, child: Text(appLocalizations.save)),
      ],
      child: Form(
        key: _formKey,
        child: Wrap(
          runSpacing: 16,
          children: [
            TextFormField(
              controller: uriController,
              textDirection: TextDirection.ltr,
              maxLines: 5,
              minLines: 1,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.link),
                border: const OutlineInputBorder(),
                labelText: appLocalizations.address,
                helperText: appLocalizations.addressHelp,
              ),
              validator: (String? value) {
                if (value == null || value.isEmpty || !value.isUrl) {
                  return appLocalizations.addressTip;
                }
                return null;
              },
            ),
            TextFormField(
              controller: userController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.account_circle),
                border: const OutlineInputBorder(),
                labelText: appLocalizations.account,
              ),
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return appLocalizations.emptyTip(appLocalizations.account);
                }
                return null;
              },
            ),
            ValueListenableBuilder(
              valueListenable: _obscureController,
              builder: (_, obscure, _) {
                return TextFormField(
                  controller: passwordController,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.password),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        _obscureController.value = !obscure;
                      },
                    ),
                    labelText: appLocalizations.password,
                  ),
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return appLocalizations.emptyTip(
                        appLocalizations.password,
                      );
                    }
                    return null;
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// P1 ② — opt into encrypting the remote backup.
///
/// Returns `(encrypt: false, password: '')` when the switch stays off, so a
/// cancelled dialog (null) stays distinguishable from "no encryption".
class BackupEncryptDialog extends StatefulWidget {
  const BackupEncryptDialog({super.key});

  @override
  State<BackupEncryptDialog> createState() => _BackupEncryptDialogState();
}

class _BackupEncryptDialogState extends State<BackupEncryptDialog> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _obscure = ValueNotifier<bool>(true);
  final _formKey = GlobalKey<FormState>();
  bool _encrypt = true;
  bool _plainAccepted = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _obscure.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_encrypt) {
      Navigator.of(context).pop((encrypt: false, password: ''));
      return;
    }
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(
      context,
    ).pop((encrypt: true, password: _passwordController.text));
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.backup,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(
          onPressed: _encrypt || _plainAccepted ? _submit : null,
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Form(
        key: _formKey,
        child: Wrap(
          runSpacing: 16,
          children: [
            ListItem.switchItem(
              leading: const Icon(Icons.lock_outline),
              title: Text(appLocalizations.encryptBackup),
              subtitle: Text(appLocalizations.encryptBackupDesc),
              delegate: SwitchDelegate(
                value: _encrypt,
                onChanged: (value) => setState(() => _encrypt = value),
              ),
            ),
            Text(
              context
                  .l10n
                  .uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep,
            ),
            if (!_encrypt)
              CheckboxListTile(
                value: _plainAccepted,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) =>
                    setState(() => _plainAccepted = value == true),
                title: Text(context.l10n.uiIConfirmExportingSecretsInPlaintext),
              ),
            if (_encrypt) ...[
              ValueListenableBuilder(
                valueListenable: _obscure,
                builder: (_, obscure, _) => TextFormField(
                  controller: _passwordController,
                  obscureText: obscure,
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.password),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => _obscure.value = !obscure,
                    ),
                    labelText: appLocalizations.backupPassword,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return appLocalizations.emptyTip(
                        appLocalizations.password,
                      );
                    }
                    return null;
                  },
                ),
              ),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.password),
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.confirmPassword,
                ),
                validator: (value) {
                  if (value != _passwordController.text) {
                    return appLocalizations.passwordMismatch;
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// P1 ② — password prompt when restoring an encrypted backup. The password is
/// deliberately not persisted; it lives for this one operation.
class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog({super.key});

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _passwordController = TextEditingController();
  final _obscure = ValueNotifier<bool>(true);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _passwordController.dispose();
    _obscure.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop(_passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.recovery,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(appLocalizations.confirm)),
      ],
      child: Form(
        key: _formKey,
        child: ValueListenableBuilder(
          valueListenable: _obscure,
          builder: (_, obscure, _) => TextFormField(
            controller: _passwordController,
            obscureText: obscure,
            autofocus: true,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => _obscure.value = !obscure,
              ),
              labelText: appLocalizations.backupPassword,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return appLocalizations.emptyTip(appLocalizations.password);
              }
              return null;
            },
          ),
        ),
      ),
    );
  }
}
