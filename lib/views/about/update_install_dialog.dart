import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:flutter/material.dart';

@visibleForTesting
String safeUpdateFailureSummary(String stage, Object error) {
  var detail = 'error=${error.runtimeType}';
  if (error is DioException) {
    detail = 'dio=${error.type.name}';
    final statusCode = error.response?.statusCode;
    if (statusCode != null) detail += ', http=$statusCode';
  } else if (error is FileSystemException && error.osError != null) {
    detail += ', os=${error.osError!.errorCode}';
  } else if (error is ProcessException) {
    detail += ', process=${error.errorCode}';
  }
  return 'Update installer failed at $stage ($detail)';
}

class UpdateInstallDialog extends StatefulWidget {
  const UpdateInstallDialog({
    super.key,
    required this.tag,
    required this.notes,
    required this.assetSuffix,
  });

  final String tag;
  final List<String> notes;
  final String assetSuffix;

  @override
  State<UpdateInstallDialog> createState() => _UpdateInstallDialogState();
}

class _UpdateInstallDialogState extends State<UpdateInstallDialog> {
  CancelToken? _cancelToken;
  int _received = 0;
  int _total = 0;
  bool _downloadFailed = false;
  bool _installPermissionRequired = false;
  bool _working = false;
  File? _verifiedInstaller;

  Future<void> _downloadAndInstall() async {
    setState(() {
      _working = true;
      _downloadFailed = false;
      _installPermissionRequired = false;
      _received = 0;
      _total = 0;
    });
    final token = CancelToken();
    _cancelToken = token;
    const transferStage = 'package transfer and verification';
    var stage = 'cached package check';
    try {
      var installer = _verifiedInstaller;
      if (installer == null || !await installer.exists()) {
        stage = 'release metadata';
        final asset = await request.getReleaseAsset(
          widget.tag,
          widget.assetSuffix,
          cancelToken: token,
        );
        _total = asset['size'] as int;
        stage = transferStage;
        installer = await request.downloadVerifiedReleaseAsset(
          asset,
          cancelToken: token,
          onProgress: (received, total) {
            if (!mounted || token.isCancelled) return;
            setState(() {
              _received = received;
              _total = total;
            });
          },
        );
        _verifiedInstaller = installer;
        _received = _total;
      }
      if (token.isCancelled || !mounted) return;

      stage = 'platform installer handoff';
      if (system.isAndroid) {
        final result = await app.installApk(installer.path);
        if (result == 'permission-required') {
          setState(() {
            _working = false;
            _installPermissionRequired = true;
          });
          return;
        }
        if (result != 'started') {
          throw StateError('Android package installer did not start');
        }
      } else if (system.isWindows) {
        if (windows?.runas(installer.path, '', showWindow: true) != true) {
          throw StateError('Windows installer could not be started');
        }
      } else if (system.isMacOS || system.isLinux) {
        if (system.isLinux && installer.path.endsWith('.AppImage')) {
          final result = await Process.run('chmod', ['u+x', installer.path]);
          if (result.exitCode != 0) {
            throw StateError('Linux AppImage could not be made executable');
          }
        }
        await Process.start(system.isMacOS ? 'open' : 'xdg-open', [
          installer.path,
        ], mode: ProcessStartMode.detached);
      } else {
        throw UnsupportedError('In-app installation is not supported here');
      }

      _verifiedInstaller = null;
      globalState.navigatorKey.currentState?.pop();
      globalState.showNotifier(appLocalizations.preparingInstall);
    } catch (error) {
      if (!token.isCancelled) {
        final received = stage == transferStage
            ? ', bytes=$_received/$_total'
            : '';
        commonPrint.log('${safeUpdateFailureSummary(stage, error)}$received');
      }
      if (!token.isCancelled && mounted) {
        setState(() {
          _working = false;
          _downloadFailed =
              !(error is DioException && error.type == DioExceptionType.cancel);
        });
      }
    } finally {
      if (identical(_cancelToken, token)) _cancelToken = null;
    }
  }

  void _cancelOrClose() {
    final token = _cancelToken;
    if (token != null) {
      token.cancel('Update download cancelled');
      _cancelToken = null;
    }
    globalState.navigatorKey.currentState?.pop();
  }

  @override
  Widget build(BuildContext context) {
    final double? progress = _total > 0
        ? (_received / _total).clamp(0.0, 1.0).toDouble()
        : null;
    return CommonDialog(
      title: context.l10n.discoverNewVersion,
      maxWidth: 480,
      actions: [
        TextButton(onPressed: _cancelOrClose, child: Text(context.l10n.cancel)),
        FilledButton.icon(
          onPressed: _working ? null : _downloadAndInstall,
          icon: const Icon(Icons.download_rounded),
          label: Text(context.l10n.downloadAndInstall),
        ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(FluxoraRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    widget.tag,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            if (widget.notes.isNotEmpty) const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final note in widget.notes)
                    if (note.startsWith('## '))
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 4),
                        child: Text(
                          note.substring(3),
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else if (note.startsWith('• '))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2, right: 8),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: context.colorScheme.primary,
                              ),
                            ),
                            Expanded(child: Text(note.substring(2))),
                          ],
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(note),
                      ),
                ],
              ),
            ),
            if (_working) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 6),
              Text(
                progress == null
                    ? context.l10n.preparingInstall
                    : '${(progress * 100).round()}%  ·  '
                          '${_formatBytes(_received)} / ${_formatBytes(_total)}',
                textAlign: TextAlign.center,
              ),
            ],
            if (_downloadFailed || _installPermissionRequired) ...[
              const SizedBox(height: 8),
              Text(
                _installPermissionRequired
                    ? context.l10n.installPermissionRequired
                    : context.l10n.updateDownloadFailed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
