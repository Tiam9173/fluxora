import 'dart:typed_data';
import 'dart:io';

import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';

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
import 'package:intl/intl.dart';

String _backupText(String zh, String en) =>
    Intl.getCurrentLocale().startsWith('zh') ? zh : en;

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
          _backupText(
            '操作未完成，请检查文件或存储权限后重试。',
            'The operation did not finish. Check the file and storage permissions, then retry.',
          ),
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
          label: _backupText('正在处理备份操作', 'Processing backup operation'),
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
                                    ? _backupText(
                                        '正在检查连接…',
                                        'Checking connection…',
                                      )
                                    : connected
                                    ? _backupText('连接可用', 'Connected')
                                    : _backupText('连接不可用', 'Unavailable'),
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
              title: Text(_backupText('查看备份', 'View backups')),
            ),
            ListItem(
              leading: const SectionIcon(Icons.restore_rounded),
              onTap: () {
                _run(() => _handleRecoveryOnWebDAV(context, client));
              },
              title: Text(_backupText('预览恢复', 'Preview restore')),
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
            title: Text(_backupText('查看备份', 'View backup')),
          ),
          ListItem(
            leading: const SectionIcon(Icons.restore_rounded),
            onTap: () {
              _run(() => _handleRecoveryOnLocal(context));
            },
            title: Text(_backupText('预览恢复', 'Preview restore')),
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
    title: _backupText('备份内容', 'Backup contents'),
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
                    ? _backupText('导出备份', 'Export backup')
                    : _backupText('导出不完整备份', 'Export incomplete backup')
              : _backupText('预览恢复', 'Preview restore'),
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
    'missing-profile' => _backupText('缺少订阅正文。', problem.message),
    'missing-background' => _backupText('缺少自定义页面背景图片。', problem.message),
    'missing-decryption-key' => _backupText('加密订阅缺少解密密钥。', problem.message),
    'invalid-profile' => _backupText('订阅配置未通过预检。', problem.message),
    'missing-script' => _backupText('缺少脚本正文，无法完整恢复。', problem.message),
    'missing-current-script' => _backupText('选中的脚本不存在。', problem.message),
    'missing-current-profile' => _backupText('选中的订阅不存在。', problem.message),
    'missing-aggregate-source' => _backupText('聚合配置引用的订阅缺失。', problem.message),
    'missing-current-aggregate' => _backupText('选中的聚合配置不存在。', problem.message),
    'missing-chain-profile' => _backupText('链路配置引用的订阅缺失。', problem.message),
    'missing-local-provider' => _backupText(
      '本地文件 Provider 未包含在备份所需路径中。',
      problem.message,
    ),
    'invalid-settings-schema' => _backupText('设置内容与支持的格式不符。', problem.message),
    'missing-override-profile' => _backupText(
      '本地节点覆写引用的订阅缺失。',
      problem.message,
    ),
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
            ? _backupText('文件完整性校验通过', 'File integrity verified')
            : _backupText(
                '旧格式：没有完整性清单',
                'Legacy format: no integrity manifest',
              ),
      ),
      if (inspection.schemaVersion != null)
        Text(
          '${_backupText('格式版本', 'Schema')} ${inspection.schemaVersion} · '
          '${redactConfigText(inspection.appVersion ?? 'Fluxora')}',
        ),
      if (inspection.createdAt != null)
        Text(
          DateFormat.yMd().add_Hms().format(inspection.createdAt!.toLocal()),
        ),
      const SizedBox(height: 12),
      Text(
        _backupText(
          '${inspection.profileCount} 个订阅 · ${inspection.scriptCount} 个脚本',
          '${inspection.profileCount} profiles · ${inspection.scriptCount} scripts',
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
                    ? _backupText(
                        '所含范围内可完整恢复',
                        'Complete within the included scope',
                      )
                    : _backupText(
                        '备份不完整或含无效配置',
                        'Incomplete backup or invalid configuration',
                      ),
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
        title: Text(_backupText('包含范围与排除项', 'Included and excluded data')),
        childrenPadding: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
        children: [
          Text(
            _backupText(
              '包含设置、订阅正文、已下载的订阅节点缓存、脚本、链路设置、节点覆写和图标集。',
              'Includes settings, profile bodies, downloaded proxy-provider caches, scripts, chain settings, node overrides and icon collections.',
            ),
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          Text(
            _backupText(
              '不含 WARP 账户、Helper 凭据、运行记录、共享规则缓存、地理数据文件和系统网络状态。外部 provider 仍可能需要联网。',
              'Excludes WARP accounts, helper credentials, runtime history, shared rule caches, geodata and system network state. External providers may still need network access.',
            ),
          ),
        ],
      ),
      if (inspection.archive.findFile('.fluxora_marker') == null)
        Text(
          _backupText(
            '其他客户端旧备份仅导入订阅。',
            'Legacy backups from other clients import profiles only.',
          ),
        ),
      const SizedBox(height: 8),
      Text(
        _backupText(
          '校验通过不等于运行成功。脚本未执行；请只恢复可信来源。',
          'Validation does not guarantee runtime success. Scripts were not executed; restore only trusted backups.',
        ),
      ),
      for (final problem in inspection.problems.take(20))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _problem(problem),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (inspection.problems.length > 20)
        Text(
          _backupText(
            '另有 ${inspection.problems.length - 20} 项问题。',
            '${inspection.problems.length - 20} more issues.',
          ),
        ),
      for (final entry in inspection.preflights.entries.take(_profileLimit))
        if (entry.value.issues.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(redactConfigText(entry.key)),
            subtitle: Text(
              _backupText(
                '${entry.value.issues.length} 项预检提示',
                '${entry.value.issues.length} preflight findings',
              ),
            ),
            children: [
              for (final issue in entry.value.issues.take(20))
                ListTile(
                  dense: true,
                  title: Text(
                    '${issue.severity.name.toUpperCase()} · ${issue.path}',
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
                  subtitle: Text('${issue.message}\n${issue.suggestion}'),
                ),
              if (entry.value.issues.length > 20)
                Text(
                  _backupText('此处显示前 20 项。', 'Showing the first 20 findings.'),
                ),
            ],
          ),
      if (_profileLimit < inspection.preflights.length)
        TextButton(
          onPressed: () => setState(() => _profileLimit += 20),
          child: Text(
            _backupText(
              '显示更多订阅（${inspection.preflights.length - _profileLimit}）',
              'More profiles (${inspection.preflights.length - _profileLimit})',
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
    title: _backupText('恢复预览', 'Restore preview'),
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
        child: Text(_backupText('确认恢复', 'Confirm restore')),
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
                      _backupText('仅预览，尚未应用', 'Preview only — nothing applied'),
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
                _backupText(
                  '确认后将写入本地配置。',
                  'Confirming writes local configuration.',
                ),
                style: context.textTheme.bodySmall,
              ),
              if (!preview.canRestore)
                Text(
                  _backupText(
                    '内容缺失或无效，无法恢复。',
                    'Missing or invalid contents block restore.',
                  ),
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
          title: _backupText('设置与引用', 'Settings and references'),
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
            _backupText(
              '显示更多差异（${widget.items.length - _limit}）',
              'More differences (${widget.items.length - _limit})',
            ),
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
          ? _backupText(
              '${widget.diff.totalChanges} 项变化',
              '${widget.diff.totalChanges} changes',
            )
          : _backupText('没有变化', 'No changes'),
    ),
    children: [
      for (final entry in widget.diff.entries.take(_visible))
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text('${entry.kind.name} · ${entry.path}'),
          subtitle: SelectableText(
            entry.secretChanged
                ? _backupText(
                    '敏感内容已变更，值已隐藏。',
                    'Secret changed; values are hidden.',
                  )
                : '${entry.before ?? '—'}\n→ ${entry.after ?? '—'}',
          ),
        ),
      if (_visible < widget.diff.entries.length)
        TextButton(
          onPressed: () => setState(() => _visible += 20),
          child: Text(_backupText('显示更多', 'Show more')),
        ),
      if (widget.diff.truncated)
        Text(
          _backupText(
            '显示范围有限，共 ${widget.diff.totalChanges} 项变化。',
            'Display is limited; ${widget.diff.totalChanges} total changes.',
          ),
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

  /// `2026-10-16 23:05:00 UTC`
  String _formatUtc(DateTime utc) {
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${utc.year}-${p2(utc.month)}-${p2(utc.day)} '
        '${p2(utc.hour)}:${p2(utc.minute)}:${p2(utc.second)} UTC';
  }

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
              _backupText(
                '备份包含订阅认证、密码和脚本正文。请妥善保管；密码遗失后无法解密。',
                'Backups contain subscription credentials, passwords and scripts. Keep them private; a lost password cannot be recovered.',
              ),
            ),
            if (!_encrypt)
              CheckboxListTile(
                value: _plainAccepted,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) =>
                    setState(() => _plainAccepted = value == true),
                title: Text(
                  _backupText(
                    '我确认导出含秘密的明文备份',
                    'I confirm exporting secrets in plaintext',
                  ),
                ),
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
