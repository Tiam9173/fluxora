import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/warp.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/manager/warp_clean_ip_scanner.dart';
import 'package:fluxora/views/proxies/chain_hop_picker.dart';
import 'package:fluxora/views/proxies/injection_groups.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:fluxora/l10n/l10n.dart';

String _modeLabel(WarpMode m, AppLocalizations l) => switch (m) {
  WarpMode.googleAndAi => l.warpModeSmart,
  WarpMode.all => l.warpModeAll,
  WarpMode.custom => l.warpModeCustom,
};

String _routingLabel(WarpRoutingMode m, AppLocalizations l) => switch (m) {
  WarpRoutingMode.direct => l.uiDirectWARP,
  WarpRoutingMode.warpOverProxy => l.warpRouteWarpOverProxy,
  WarpRoutingMode.proxyOverWarp => l.warpRouteProxyOverWarp,
};

String _modeDesc(WarpMode m, AppLocalizations l) => switch (m) {
  WarpMode.googleAndAi => l.warpModeSmartDesc,
  WarpMode.all => l.warpModeAllDesc,
  WarpMode.custom => l.warpModeCustomDesc,
};

class WarpView extends ConsumerStatefulWidget {
  final SheetType? type;
  const WarpView({super.key, this.type});

  @override
  ConsumerState<WarpView> createState() => _WarpViewState();
}

class _WarpViewState extends ConsumerState<WarpView> {
  bool _isGuideExpanded = false;

  Future<void> _applyChange(
    Future<void> Function() change,
    String Function(AppLocalizations)? message, {
    BuildContext? dialog,
  }) async {
    try {
      await change();
      if (dialog != null && dialog.mounted) Navigator.of(dialog).pop();
      if (mounted && message != null) {
        context.showSnackBar(message(context.l10n));
      }
    } catch (_) {
      if (mounted) {
        context.showSnackBar(
          warpManager.configError ?? appLocalizations.chainFailed,
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    warpManager.init();
  }

  void _showHopPickerSheet({
    required WarpConfig config,
    required String currentHop,
    required FutureOr<void> Function(String) onSelect,
  }) {
    showChainHopPicker(
      context: context,
      title: appLocalizations.warpStr98,
      selectedName: currentHop,
      allowPolicyGroups: true,
      excludeNames: {
        config.proxyName,
        ?config.exitGroupName,
        WarpConfig.warpHopGroupName,
        chainProxyManager.config.dedicatedGroupName,
        '✈️ 链式跳板',
      },
      specialOptions: [
        SwitchCardSpecialOption(
          label: appLocalizations.warpStr6,
          value: 'DIRECT',
          icon: Icons.directions,
        ),
      ],
      onSelect: onSelect,
    );
  }

  void _showRoutingModeDialog(WarpConfig config) {
    var selected = config.routingMode;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return GlassAlertDialog(
              scrollable: true,
              title: Text(
                appLocalizations.warpStr13,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: RadioGroup<WarpRoutingMode>(
                groupValue: selected,
                onChanged: (val) {
                  if (val != null) {
                    setDlgState(() => selected = val);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<WarpRoutingMode>(
                      value: WarpRoutingMode.direct,
                      title: Text(context.l10n.uiDirectWARP),
                      subtitle: Text(
                        context.l10n.uiConnectOverThisNetworkWithoutAProxyHop,
                      ),
                    ),
                    RadioListTile<WarpRoutingMode>(
                      value: WarpRoutingMode.proxyOverWarp,
                      title: Text(appLocalizations.warpStr100),
                      subtitle: Text(appLocalizations.warpStr71),
                    ),
                    RadioListTile<WarpRoutingMode>(
                      value: WarpRoutingMode.warpOverProxy,
                      title: Text(appLocalizations.warpStr101),
                      subtitle: Text(appLocalizations.warpStr72),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => _applyChange(
                    () => warpManager.setRoutingMode(
                      WarpRoutingMode.warpOverProxy,
                    ),
                    (l10n) => l10n.warpStr56,
                    dialog: ctx,
                  ),
                  child: Text(appLocalizations.warpStr103),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(appLocalizations.warpStr42),
                ),
                FilledButton(
                  onPressed: () => _applyChange(
                    () => warpManager.setRoutingMode(selected),
                    (l10n) =>
                        l10n.warpSwitchedTo(_routingLabel(selected, l10n)),
                    dialog: ctx,
                  ),
                  child: Text(appLocalizations.warpStr78),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Probes a spread of Cloudflare endpoints and lets the user pick the fastest.
  ///
  /// Kept as a dialog rather than a background job: the numbers depend on the
  /// network at this moment, so a result the user did not just watch being
  /// measured would be misleading.
  Future<void> _showCleanIpScanDialog() async {
    if (!warpManager.config.hasRegisteredIdentity &&
        !await warpManager.registerCloudflareAccount()) {
      if (mounted) {
        context.showSnackBar(
          warpManager.registrationError ?? appLocalizations.chainFailed,
        );
      }
      return;
    }
    if (!mounted) return;
    var scanning = true;
    var started = false;
    var done = 0;
    var total = 0;
    String? scanError;
    List<CleanIpResult> results = const [];
    var cancelled = false;
    Future<void> choose(BuildContext dialog, CleanIpResult selected) async {
      try {
        await warpManager.updateConfig(
          (c) => c.copyWith(cleanIp: selected.ip, port: selected.port),
        );
        if (dialog.mounted) Navigator.of(dialog).pop();
        if (mounted) {
          context.showSnackBar(
            appLocalizations.warpIpChosen('${selected.ip}:${selected.port}'),
          );
        }
      } catch (_) {
        if (mounted) {
          context.showSnackBar(
            warpManager.configError ?? appLocalizations.chainFailed,
          );
        }
      }
    }

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            if (scanning && !started) {
              started = true;
              final candidates = {
                warpManager.config.effectiveServer,
                ...WarpCleanIpScanner.defaultCandidates(),
              }.toList();
              total = candidates.length;
              warpManager
                  .prepareEndpointScan()
                  .then(
                    (_) => warpCleanIpScanner.scan(
                      candidates,
                      preferredPort: warpManager.config.effectivePort,
                      isCancelled: () => cancelled,
                      onProgress: (d, t) {
                        if (!ctx.mounted) return;
                        setDialogState(() {
                          done = d;
                          total = t;
                        });
                      },
                    ),
                  )
                  .then((value) {
                    if (!ctx.mounted) return;
                    setDialogState(() {
                      results = value;
                      scanning = false;
                    });
                  })
                  .catchError((Object _) {
                    if (!ctx.mounted) return;
                    setDialogState(() {
                      scanError =
                          context.l10n.uiUnableToStartTheProbeCheckThatThe;
                      scanning = false;
                    });
                  });
            }

            final reachable = results.where((r) => r.ok).take(8).toList();

            return GlassAlertDialog(
              title: Text(appLocalizations.warpStr33),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        context.l10n.uiScanForUpToSecondsCancelAnytimeOnly,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    if (scanning)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.uiWarpScanningEndpoints(done, total),
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: total == 0 ? null : done / total,
                          ),
                        ],
                      )
                    else if (reachable.isEmpty)
                      Text(
                        scanError ?? appLocalizations.warpStr70,
                        style: TextStyle(fontSize: 13),
                      )
                    else
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final r in reachable)
                                ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    '${r.ip}:${r.port}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  trailing: Text(
                                    context.l10n.uiMilliseconds(r.latencyMs!),
                                    style: TextStyle(
                                      fontSize: FluxoraFontSize.compact,
                                      fontWeight: FontWeight.w600,
                                      color: r.latencyMs! < 100
                                          ? Colors.green
                                          : r.latencyMs! < 200
                                          ? Colors.orange
                                          : Colors.red,
                                    ),
                                  ),
                                  onTap: () => choose(ctx, r),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    cancelled = true;
                    Navigator.of(ctx).pop();
                  },
                  child: Text(appLocalizations.warpStr38),
                ),
                if (!scanning && reachable.isNotEmpty)
                  FilledButton(
                    onPressed: () => choose(ctx, reachable.first),
                    child: Text(appLocalizations.warpStr36),
                  ),
              ],
            );
          },
        );
      },
    ).whenComplete(() => cancelled = true);
  }

  void _showCleanIpDialog(WarpConfig config) {
    final ctrl = TextEditingController(text: config.cleanIp);
    showDialog(
      context: context,
      builder: (ctx) {
        return GlassAlertDialog(
          title: Text(context.l10n.warpStr29),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(appLocalizations.warpStr94, style: TextStyle(fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                appLocalizations.warpStr34,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  labelText: appLocalizations.warpStr30,
                  hintText: appLocalizations.warpStr17,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.auto_awesome),
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              Wrap(
                spacing: FluxoraSpacing.sm,
                runSpacing: FluxoraSpacing.sm,
                children: [
                  ActionChip(
                    label: Text(appLocalizations.warpStr16),
                    onPressed: () => ctrl.text = 'auto',
                  ),
                  ActionChip(
                    label: const Text('162.159.193.1'),
                    onPressed: () => ctrl.text = '162.159.193.1',
                  ),
                  ActionChip(
                    label: const Text('188.114.96.1'),
                    onPressed: () => ctrl.text = '188.114.96.1',
                  ),
                  ActionChip(
                    label: const Text('162.159.192.1'),
                    onPressed: () => ctrl.text = '162.159.192.1',
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => _applyChange(
                () => warpManager.setCleanIp('auto'),
                (l10n) => l10n.warpStr32,
                dialog: ctx,
              ),
              child: Text(appLocalizations.warpStr103),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _showCleanIpScanDialog();
              },
              child: Text(appLocalizations.warpStr24),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(appLocalizations.warpStr42),
            ),
            FilledButton(
              onPressed: () {
                final val = ctrl.text.trim();
                _applyChange(
                  () => warpManager.setCleanIp(val.isEmpty ? 'auto' : val),
                  (l10n) => l10n.warpStr31,
                  dialog: ctx,
                );
              },
              child: Text(appLocalizations.warpStr37),
            ),
          ],
        );
      },
    );
  }

  void _showPortDialog(WarpConfig config) {
    final ctrl = TextEditingController(
      text: config.port == 0 ? '0' : config.port.toString(),
    );
    showDialog(
      context: context,
      builder: (ctx) {
        return GlassAlertDialog(
          title: Text(appLocalizations.warpStr80),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(appLocalizations.warpStr93, style: TextStyle(fontSize: 13)),
              const SizedBox(height: FluxoraSpacing.md),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: appLocalizations.warpStr81,
                  hintText: '0, 2408, 500, 1701, 4500',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.device_hub),
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              Wrap(
                spacing: FluxoraSpacing.sm,
                runSpacing: FluxoraSpacing.sm,
                children: [
                  ActionChip(
                    label: Text(appLocalizations.warpStr0),
                    onPressed: () => ctrl.text = '0',
                  ),
                  ActionChip(
                    label: const Text('2408'),
                    onPressed: () => ctrl.text = '2408',
                  ),
                  ActionChip(
                    label: const Text('500'),
                    onPressed: () => ctrl.text = '500',
                  ),
                  ActionChip(
                    label: const Text('1701'),
                    onPressed: () => ctrl.text = '1701',
                  ),
                  ActionChip(
                    label: const Text('4500'),
                    onPressed: () => ctrl.text = '4500',
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _applyChange(
                  () => warpManager.setPort(0),
                  (l10n) => l10n.warpStr83,
                  dialog: ctx,
                );
              },
              child: Text(appLocalizations.warpStr103),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(appLocalizations.warpStr42),
            ),
            FilledButton(
              onPressed: () {
                final p = int.tryParse(ctrl.text.trim()) ?? 0;
                _applyChange(
                  () => warpManager.setPort(p),
                  (l10n) => l10n.warpStr82,
                  dialog: ctx,
                );
              },
              child: Text(appLocalizations.warpStr37),
            ),
          ],
        );
      },
    );
  }

  void _showLicenseDialog(WarpConfig config) {
    final ctrl = TextEditingController(text: config.licenseKey);
    showDialog(
      context: context,
      builder: (ctx) => GlassAlertDialog(
        title: Text(appLocalizations.warpStr85),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.uiWarpLicensePrompt,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: FluxoraSpacing.md),
            TextField(
              controller: ctrl,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: context.l10n.warpStr92,
                hintText: 'xxxx-xxxx-xxxx-xxxx',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.vpn_key),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(appLocalizations.warpStr42),
          ),
          if (config.licenseKey.isNotEmpty)
            TextButton(
              onPressed: () {
                _applyChange(
                  () => warpManager.setLicenseKey(''),
                  (l10n) => l10n.warpStr53,
                  dialog: ctx,
                );
              },
              child: Text(appLocalizations.warpStr91),
            ),
          FilledButton(
            onPressed: () async {
              final lic = ctrl.text.trim();
              Navigator.of(ctx).pop();
              context.showSnackBar(appLocalizations.warpStr69);
              final success = await warpManager.registerCloudflareAccount(
                license: lic,
              );
              if (mounted) {
                if (success) {
                  context.showSnackBar(appLocalizations.warpStr105);
                } else {
                  context.showSnackBar(appLocalizations.warpStr49);
                }
              }
            },
            child: Text(appLocalizations.warpStr73),
          ),
        ],
      ),
    );
  }

  void _showKeyDetailsDialog(WarpConfig config) {
    showDialog(
      context: context,
      builder: (ctx) => GlassAlertDialog(
        title: Text(appLocalizations.warpStr15),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKeyField(appLocalizations.warpStr45, config.privateKey),
              const SizedBox(height: FluxoraSpacing.md),
              _buildKeyField(appLocalizations.warpStr44, config.publicKey),
              const SizedBox(height: FluxoraSpacing.md),
              _buildKeyField(appLocalizations.warpStr5, config.peerPublicKey),
              const SizedBox(height: FluxoraSpacing.md),
              _buildKeyField(
                appLocalizations.warpStr46,
                config.reserved.toString(),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              _buildKeyField(appLocalizations.warpStr88, config.ip),
              const SizedBox(height: FluxoraSpacing.md),
              _buildKeyField(appLocalizations.warpStr89, config.ipv6),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final ok = await warpManager.generateNewKeys();
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              if (mounted) {
                context.showSnackBar(
                  ok
                      ? appLocalizations.warpStr55
                      : warpManager.registrationError ??
                            appLocalizations.chainFailed,
                );
              }
            },
            child: Text(appLocalizations.warpStr102),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(appLocalizations.warpStr38),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: FluxoraSpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: FluxoraRadius.compactCardAll,
          ),
          child: Row(
            children: [
              Expanded(
                child: SelectableText(
                  value.isNotEmpty ? value : appLocalizations.warpStr62,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  context.showSnackBar(appLocalizations.warpCopied(label));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final manager = ref.watch(warpProvider);
    final config = manager.config;
    final report = manager.latestReport;
    final isTesting = manager.isTesting;
    final isRegistering = manager.isRegistering;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final actions = [
      IconButton(
        tooltip: appLocalizations.warpStr26,
        icon: isTesting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.speed),
        onPressed: isTesting ? null : () => warpManager.checkWarpStatus(),
      ),
      IconButton(
        tooltip: appLocalizations.warpStr104,
        icon: const Icon(Icons.restart_alt),
        onPressed: () async {
          await _applyChange(warpManager.resetConfig, (l10n) => l10n.warpStr12);
        },
      ),
      IconButton(
        tooltip: appLocalizations.warpStr35,
        icon: Icon(
          _isGuideExpanded ? Icons.info : Icons.info_outline,
          color: _isGuideExpanded ? colorScheme.primary : null,
        ),
        onPressed: () => setState(() => _isGuideExpanded = !_isGuideExpanded),
      ),
    ];

    final body = ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: FluxoraSpacing.lg,
        vertical: FluxoraSpacing.md,
      ),
      children: [
        if (manager.isApplying) const LinearProgressIndicator(),
        if (manager.configError case final error?)
          Padding(
            padding: const EdgeInsets.only(bottom: FluxoraSpacing.md),
            child: Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: colorScheme.error)),
            ),
          ),
        // 1. Usage Guide Card (Collapsible)
        if (_isGuideExpanded) _buildGuideCard(colorScheme),

        // 2. Visual Diagnostic Card (Hero Card)
        _buildDiagnosticHeroCard(report, config, isTesting, colorScheme),

        const SizedBox(height: FluxoraSpacing.lg),

        // 3. Main Settings List
        _buildSettingsCard(config, isRegistering, colorScheme),

        const SizedBox(height: FluxoraSpacing.lg),

        // 4. Contextual Routing Configuration Card
        if (config.routingMode == WarpRoutingMode.warpOverProxy) ...[
          _buildHopSelectorCard(config, colorScheme),
          const SizedBox(height: FluxoraSpacing.lg),
          _buildModeSelectorCard(config, colorScheme),
          const SizedBox(height: FluxoraSpacing.lg),
        ] else if (config.routingMode == WarpRoutingMode.proxyOverWarp) ...[
          _buildProxyOverWarpNoticeCard(colorScheme),
          const SizedBox(height: FluxoraSpacing.lg),
        ],

        // 5. Account, Keys & Advanced Card
        _buildAccountCard(config, isRegistering, colorScheme),

        const SizedBox(height: FluxoraSpacing.xxl),
      ],
    );

    if (widget.type != null) {
      return AdaptiveSheetScaffold(
        type: widget.type!,
        title: 'WARP',
        actions: actions,
        body: body,
      );
    }

    return CommonScaffold(title: 'WARP', actions: actions, body: body);
  }

  Widget _buildGuideCard(ColorScheme colorScheme) {
    return Card(
      margin: const EdgeInsets.only(bottom: FluxoraSpacing.lg),
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FluxoraSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: FluxoraSpacing.sm),
                Flexible(
                  child: Text(
                    appLocalizations.warpStr108,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: FluxoraSpacing.sm),
            Text(
              [
                context.l10n.uiWarpGuideDirect,
                context.l10n.uiWarpGuideOverProxy,
                context.l10n.uiWarpGuideProxyOver,
                context.l10n.uiWarpGuideEndpoints,
                context.l10n.uiWarpGuideCheck,
              ].join('\n'),
              style: const TextStyle(
                fontSize: FluxoraFontSize.compact,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticHeroCard(
    WarpStatusReport? report,
    WarpConfig config,
    bool isTesting,
    ColorScheme colorScheme,
  ) {
    final bool isWarp = report?.isWarpActive ?? false;
    final bool isPlus = report?.warpType == 'plus';
    final Color badgeColor = isWarp
        ? (isPlus ? Colors.amber : Colors.green)
        : (report?.isSuccess == true ? Colors.blue : Colors.grey);

    final statusText = isWarp
        ? (isPlus ? appLocalizations.warpStr14 : context.l10n.uiWarpActive)
        : (report == null
              ? appLocalizations.warpStr48
              : (report.isSuccess
                    ? appLocalizations.warpStr77
                    : appLocalizations.warpStr97));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: badgeColor.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(FluxoraRadius.card),
          gradient: LinearGradient(
            colors: [badgeColor.withValues(alpha: 0.12), colorScheme.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header
            Wrap(
              spacing: FluxoraSpacing.md,
              runSpacing: FluxoraSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: badgeColor.withValues(alpha: 0.6),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isWarp ? badgeColor : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (report?.latencyMs != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(FluxoraRadius.md),
                    ),
                    child: Text(
                      context.l10n.uiMilliseconds(report!.latencyMs!),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const Divider(height: 24),

            // Diagnostic Grid: IP, Colo, Anti-Redirect, AI
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    title: appLocalizations.warpStr40,
                    value: report?.ip.isNotEmpty == true
                        ? report!.ip
                        : (config.enable
                              ? appLocalizations.warpStr65
                              : appLocalizations.warpStr61),
                    subtitle: 'Cloudflare Anycast',
                    icon: Icons.public,
                    onCopy: report?.ip.isNotEmpty == true ? report!.ip : null,
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.md),
                Expanded(
                  child: _buildMetricTile(
                    title: appLocalizations.warpStr96,
                    value: report?.colo.isNotEmpty == true
                        ? '${report!.colo} (${report.coloCityName})'
                        : appLocalizations.warpStr58,
                    subtitle: report?.loc.isNotEmpty == true
                        ? appLocalizations.warpRegion(report!.loc)
                        : context.l10n.uiWarpAnycastNode,
                    icon: Icons.business,
                  ),
                ),
              ],
            ),

            const SizedBox(height: FluxoraSpacing.md),

            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    title: appLocalizations.warpStr7,
                    value: report?.isGoogleAntiRedirect == true
                        ? appLocalizations.warpStr109
                        : (report == null
                              ? appLocalizations.warpStr58
                              : appLocalizations.warpStr18),
                    subtitle:
                        report?.googleStatus ?? appLocalizations.warpStr90,
                    icon: Icons.search,
                    valueColor: report?.isGoogleAntiRedirect == true
                        ? Colors.green
                        : null,
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.md),
                Expanded(
                  child: _buildMetricTile(
                    title: appLocalizations.warpStr4,
                    value: isWarp
                        ? appLocalizations.warpStr111
                        : appLocalizations.warpStr95,
                    subtitle: 'OpenAI / Claude / Gemini',
                    icon: Icons.psychology,
                    valueColor: isWarp ? Colors.green : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: FluxoraSpacing.lg),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      padding: const EdgeInsets.symmetric(
                        vertical: FluxoraSpacing.md,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    icon: isTesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.flash_on, size: 18),
                    label: Text(
                      isTesting
                          ? appLocalizations.warpStr67
                          : appLocalizations.warpStr19,
                    ),
                    onPressed: isTesting
                        ? null
                        : () async {
                            final res = await warpManager.checkWarpStatus();
                            if (mounted) {
                              if (res.isWarpActive) {
                                context.showSnackBar(
                                  appLocalizations.warpDiagOk(res.colo, res.ip),
                                );
                              } else if (res.isSuccess) {
                                context.showSnackBar(
                                  appLocalizations.warpNoSignature(res.ip),
                                );
                              } else {
                                context.showSnackBar(res.googleStatus);
                              }
                            }
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    String? onCopy,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(FluxoraRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.grey),
              const SizedBox(width: FluxoraSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
              if (onCopy != null)
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: onCopy));
                    context.showSnackBar(appLocalizations.warpCopied(onCopy));
                  },
                  child: const Icon(Icons.copy, size: 13, color: Colors.blue),
                ),
            ],
          ),
          const SizedBox(height: FluxoraSpacing.xs),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: FluxoraFontSize.compact,
              color: valueColor,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: FluxoraFontSize.micro,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Main Settings Card layout
  Widget _buildSettingsCard(
    WarpConfig config,
    bool isRegistering,
    ColorScheme colorScheme,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          // 1. 启用 WARP
          SwitchListTile(
            secondary: Icon(Icons.cloud, color: colorScheme.primary),
            title: Text(
              appLocalizations.warpStr43,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              config.enable
                  ? appLocalizations.warpStr51
                  : appLocalizations.warpStr74,
              style: TextStyle(
                fontSize: 12,
                color: config.enable ? colorScheme.primary : Colors.grey,
              ),
            ),
            value: config.enable,
            onChanged:
                isRegistering ||
                    warpManager.isApplying ||
                    !warpManager.isInitialized
                ? null
                : (val) async {
                    try {
                      final ok = await warpManager.setEnable(val);
                      if (!mounted) return;
                      context.showSnackBar(
                        ok
                            ? (val
                                  ? appLocalizations.warpStr52
                                  : appLocalizations.warpStr50)
                            : warpManager.registrationError ??
                                  appLocalizations.chainFailed,
                      );
                    } catch (_) {
                      if (mounted) {
                        context.showSnackBar(
                          warpManager.configError ??
                              appLocalizations.chainFailed,
                        );
                      }
                    }
                  },
          ),
          const Divider(height: 1),

          // 2. 生成 WARP 配置
          ListTile(
            leading: Icon(Icons.build_rounded, color: colorScheme.primary),
            title: Text(appLocalizations.warpStr75),
            subtitle: isRegistering
                ? Text(
                    appLocalizations.warpStr66,
                    style: TextStyle(fontSize: 12, color: Colors.blue),
                  )
                : Text(
                    config.accountId.isNotEmpty
                        ? context.l10n.uiWarpDeviceReady(config.accountId)
                        : appLocalizations.warpStr25,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
            trailing: isRegistering
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: isRegistering
                ? null
                : () async {
                    context.showSnackBar(appLocalizations.warpStr68);
                    final ok = await warpManager.registerCloudflareAccount();
                    if (mounted) {
                      if (ok) {
                        context.showSnackBar(appLocalizations.warpStr106);
                      } else {
                        context.showSnackBar(
                          warpManager.registrationError ??
                              appLocalizations.chainFailed,
                        );
                      }
                    }
                  },
          ),
          const Divider(height: 1),

          // 3. WARP 路由模式
          ListTile(
            leading: Icon(Icons.alt_route_rounded, color: colorScheme.primary),
            title: Text(appLocalizations.warpStr13),
            subtitle: Text(
              _routingLabel(config.routingMode, appLocalizations),
              style: TextStyle(fontSize: 12, color: colorScheme.primary),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _showRoutingModeDialog(config),
          ),
          const Divider(height: 1),
          if (config.routingMode != WarpRoutingMode.proxyOverWarp) ...[
            SwitchListTile(
              key: const ValueKey('warp-dedicated-group'),
              secondary: Icon(
                Icons.layers_outlined,
                color: colorScheme.primary,
              ),
              title: Text(context.l10n.warpDedicatedGroup),
              subtitle: Text(
                context.l10n.warpDedicatedGroupHint,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              value: config.createDedicatedGroup,
              onChanged:
                  isRegistering ||
                      warpManager.isApplying ||
                      !warpManager.isInitialized
                  ? null
                  : (value) => _applyChange(
                      () => warpManager.setCreateDedicatedGroup(value),
                      null,
                    ),
            ),
            const Divider(height: 1),
          ],
          const InjectionGroupsTile.warp(),
          const Divider(height: 1),

          SwitchListTile(
            key: const ValueKey('warp-handshake-compatibility'),
            secondary: Icon(
              Icons.network_check_rounded,
              color: colorScheme.primary,
            ),
            title: Text(context.l10n.uiWarpHandshakeCompatibility),
            subtitle: Text(
              context.l10n.uiWarpHandshakeCompatibilityHint,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            value: config.handshakeCompatibility,
            onChanged: warpManager.isApplying || !warpManager.isInitialized
                ? null
                : (value) => _applyChange(
                    () => warpManager.updateConfig(
                      (c) => c.copyWith(handshakeCompatibility: value),
                    ),
                    null,
                  ),
          ),
          const Divider(height: 1),

          ListTile(
            leading: Icon(Icons.vpn_key_rounded, color: colorScheme.primary),
            title: Text(appLocalizations.warpStr92),
            subtitle: Text(
              config.licenseKey.isEmpty
                  ? appLocalizations.warpStr62
                  : (config.accountType == 'plus'
                        ? context.l10n.uiWarpPlusActive(config.licenseKey)
                        : config.licenseKey),
              style: TextStyle(
                fontSize: 12,
                color: config.licenseKey.isEmpty
                    ? Colors.grey
                    : colorScheme.primary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _showLicenseDialog(config),
          ),
          const Divider(height: 1),

          // 5. 优选 IP
          ListTile(
            leading: Icon(
              Icons.auto_awesome_rounded,
              color: colorScheme.primary,
            ),
            title: Text(appLocalizations.warpStr29),
            subtitle: Text(
              config.cleanIp.isEmpty ? context.l10n.warpStr16 : config.cleanIp,
              style: TextStyle(fontSize: 12, color: colorScheme.primary),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _showCleanIpDialog(config),
          ),
          const Divider(height: 1),

          // 6. 端口
          ListTile(
            leading: Icon(Icons.device_hub_rounded, color: colorScheme.primary),
            title: Text(appLocalizations.warpStr79),
            subtitle: Text(
              config.port == 0 ? '0' : config.port.toString(),
              style: TextStyle(fontSize: 12, color: colorScheme.primary),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _showPortDialog(config),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _buildProxyOverWarpNoticeCard(ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: Colors.blue.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(FluxoraSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: Colors.blue, size: 22),
            SizedBox(width: FluxoraSpacing.md),
            Expanded(
              child: Text(
                appLocalizations.warpStr57,
                style: TextStyle(
                  fontSize: FluxoraFontSize.compact,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelectorCard(WarpConfig config, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FluxoraSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: colorScheme.primary, size: 20),
                const SizedBox(width: FluxoraSpacing.sm),
                Flexible(
                  child: Text(
                    appLocalizations.warpModeTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: FluxoraFontSize.section,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: FluxoraSpacing.md),
            RadioGroup<WarpMode>(
              groupValue: config.mode,
              onChanged: (val) {
                if (val != null) {
                  _applyChange(
                    () => warpManager.setMode(val),
                    (l10n) => l10n.warpSwitchedTo(_modeLabel(val, l10n)),
                  );
                }
              },
              child: Column(
                children: [
                  for (final m in WarpMode.values)
                    RadioListTile<WarpMode>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _modeLabel(m, appLocalizations),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        _modeDesc(m, appLocalizations),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      value: m,
                    ),
                ],
              ),
            ),
            if (config.mode == WarpMode.custom) ...[
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.rule, color: colorScheme.primary),
                title: Text(appLocalizations.warpStr87),
                subtitle: Text(
                  config.customRules.isEmpty
                      ? appLocalizations.warpStr47
                      : context.l10n.uiWarpRulesConfigured(
                          config.customRules.length,
                        ),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => _showCustomRulesDialog(config),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Edit complete rules, keeping the original targets across group toggles.
  void _showCustomRulesDialog(WarpConfig config) {
    final ctrl = TextEditingController(text: config.customRules.join('\n'));
    final group = config.ruleTarget;
    showDialog(
      context: context,
      builder: (ctx) {
        return GlassAlertDialog(
          title: Text(appLocalizations.warpStr87),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.uiWarpRuleExample(
                    'DOMAIN-SUFFIX,openai.com,$group',
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: FluxoraSpacing.md),
                TextField(
                  controller: ctrl,
                  textDirection: TextDirection.ltr,
                  minLines: 5,
                  maxLines: 10,
                  decoration: InputDecoration(
                    hintText: 'DOMAIN-SUFFIX,example.com,$group',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(appLocalizations.warpStr42),
            ),
            FilledButton(
              onPressed: () {
                final lines = ctrl.text
                    .split('\n')
                    .map((line) => line.trim())
                    .where((line) => line.isNotEmpty)
                    .toList();
                _applyChange(
                  () => warpManager.setCustomRules(lines),
                  (l10n) => l10n.uiWarpRulesSaved(lines.length),
                  dialog: ctx,
                );
              },
              child: Text(appLocalizations.warpStr37),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHopSelectorCard(WarpConfig config, ColorScheme colorScheme) {
    final hopName = config.defaultDialerProxy.isEmpty
        ? appLocalizations.warpStr21
        : (config.defaultDialerProxy == 'DIRECT'
              ? appLocalizations.warpStr6
              : context.l10n.uiWarpSelectedEntry(config.defaultDialerProxy));

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FluxoraSpacing.lg,
          vertical: FluxoraSpacing.xs,
        ),
        leading: Icon(Icons.flight_takeoff, color: colorScheme.primary),
        title: Text(
          appLocalizations.warpStr41,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: EmojiText(
          hopName,
          style: TextStyle(fontSize: 12, color: colorScheme.primary),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () {
          _showHopPickerSheet(
            config: config,
            currentHop: config.defaultDialerProxy,
            onSelect: (selected) => warpManager.setDefaultDialer(selected),
          );
        },
      ),
    );
  }

  Widget _buildAccountCard(
    WarpConfig config,
    bool isRegistering,
    ColorScheme colorScheme,
  ) {
    final accountText = config.accountType == 'plus'
        ? appLocalizations.warpStr107
        : (config.accountId.isNotEmpty
              ? appLocalizations.warpStr110
              : appLocalizations.warpStr22);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FluxoraSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: FluxoraSpacing.md,
              runSpacing: FluxoraSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: FluxoraSpacing.sm),
                    Flexible(
                      child: Text(
                        appLocalizations.warpStr11,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: FluxoraFontSize.section,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                  ),
                  child: Text(
                    accountText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: FluxoraSpacing.sm),
            Text(
              context.l10n.uiWarpEndpointDetails(
                '${config.effectiveServer}:${config.effectivePort}',
                config.mtu,
                config.reserved,
              ),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: FluxoraSpacing.md),
            Wrap(
              spacing: FluxoraSpacing.sm,
              runSpacing: FluxoraSpacing.sm,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.vpn_key_outlined, size: 16),
                  label: Text(appLocalizations.warpStr64),
                  onPressed: () => _showKeyDetailsDialog(config),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.compress, size: 16),
                  label: Text('MTU: ${config.mtu}'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => SimpleDialog(
                        title: Text(appLocalizations.warpStr99),
                        children: [
                          SimpleDialogOption(
                            onPressed: () {
                              _applyChange(
                                () => warpManager.setMtu(1280),
                                (l10n) => l10n.warpStr8,
                                dialog: ctx,
                              );
                            },
                            child: Text(appLocalizations.warpStr1),
                          ),
                          SimpleDialogOption(
                            onPressed: () {
                              _applyChange(
                                () => warpManager.setMtu(1360),
                                (l10n) => l10n.warpStr9,
                                dialog: ctx,
                              );
                            },
                            child: Text(appLocalizations.warpStr2),
                          ),
                          SimpleDialogOption(
                            onPressed: () {
                              _applyChange(
                                () => warpManager.setMtu(1420),
                                (l10n) => l10n.warpStr10,
                                dialog: ctx,
                              );
                            },
                            child: Text(appLocalizations.warpStr3),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
