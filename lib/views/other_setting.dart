import 'package:fluxora/common/common.dart';
import 'package:fluxora/views/quick_control.dart';
import 'package:fluxora/common/network_matcher.dart';
import 'package:fluxora/common/windows_network_fix.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/plugins/service.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SmartAutoStopSection extends ConsumerWidget {
  const SmartAutoStopSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final smartAutoStop = ref.watch(
      vpnSettingProvider.select((state) => state.smartAutoStop),
    );
    final smartAutoStopNetworks = ref.watch(
      vpnSettingProvider.select((state) => state.smartAutoStopNetworks),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          title: Text(context.l10n.smartAutoStop),
          subtitle: Text(context.l10n.smartAutoStopDesc),
          delegate: SwitchDelegate(
            value: smartAutoStop,
            onChanged: (bool value) async {
              ref
                  .read(vpnSettingProvider.notifier)
                  .updateState((state) => state.copyWith(smartAutoStop: value));
            },
          ),
        ),
        if (smartAutoStop) ...[
          Divider(
            height: 1,
            thickness: 1,
            color: context.colorScheme.outlineVariant.withValues(
              alpha: context.colorScheme.brightness == Brightness.light
                  ? 0.6
                  : 0.45,
            ),
            indent: 16,
            endIndent: 16,
          ),
          ListItem.input(
            title: Text(context.l10n.networkMatch),
            subtitle: Text(
              smartAutoStopNetworks.isEmpty
                  ? context.l10n.networkMatchHint
                  : smartAutoStopNetworks,
            ),
            delegate: InputDelegate(
              title: context.l10n.networkMatch,
              value: smartAutoStopNetworks,
              onChanged: (String? value) {
                if (value != null) {
                  ref
                      .read(vpnSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(smartAutoStopNetworks: value),
                      );
                }
              },
              validator: (String? value) {
                if (value == null || value.isEmpty) return null;
                return NetworkMatcher.getValidationError(
                  value,
                  invalidFormatMsg: context.l10n.invalidIpFormat,
                  tooManyRulesMsg: context.l10n.tooManyRules,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class DozeSuspendItem extends ConsumerWidget {
  const DozeSuspendItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dozeSuspend = ref.watch(
      vpnSettingProvider.select((state) => state.dozeSuspend),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.dozeSuspend),
      subtitle: Text(context.l10n.dozeSuspendDesc),
      delegate: SwitchDelegate(
        value: dozeSuspend,
        onChanged: (bool value) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(dozeSuspend: value));
        },
      ),
    );
  }
}

class StoreFixItem extends ConsumerWidget {
  const StoreFixItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeFix = ref.watch(
      vpnSettingProvider.select((state) => state.storeFix),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.storeFix),
      subtitle: Text(context.l10n.storeFixDesc),
      delegate: SwitchDelegate(
        value: storeFix,
        onChanged: (bool value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(storeFix: value));

          final currentHosts = Map<String, String>.from(
            ref.read(patchClashConfigProvider).hosts,
          );

          if (value) {
            currentHosts['services.googleapis.cn'] = 'services.googleapis.com';
          } else {
            currentHosts.remove('services.googleapis.cn');
          }

          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith(hosts: currentHosts));
        },
      ),
    );
  }
}

class QuickResponseItem extends ConsumerWidget {
  const QuickResponseItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quickResponse = ref.watch(
      vpnSettingProvider.select((state) => state.quickResponse),
    );

    return ListItem.switchItem(
      title: Text(context.l10n.quickResponse),
      subtitle: Text(context.l10n.quickResponseDesc),
      delegate: SwitchDelegate(
        value: quickResponse,
        onChanged: (bool value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(quickResponse: value));

          if (system.isAndroid) {
            await service?.setQuickResponse(value);
          }
        },
      ),
    );
  }
}

class NetworkFixItem extends ConsumerStatefulWidget {
  const NetworkFixItem({
    super.key,
    this.readStatus = WindowsNetworkFix.read,
    this.run,
  });

  final NetworkFixStatus Function() readStatus;
  final Future<int?> Function(bool)? run;

  @override
  ConsumerState<NetworkFixItem> createState() => _NetworkFixItemState();
}

class _NetworkFixItemState extends ConsumerState<NetworkFixItem>
    with WidgetsBindingObserver {
  late NetworkFixStatus _status = widget.readStatus();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _refresh() => setState(() => _status = widget.readStatus());

  Future<void> _change(bool enable) async {
    if (_busy) return;
    final before = _status;
    setState(() => _busy = true);
    try {
      final l10n = context.l10n;
      final confirmed = await globalState.showMessage(
        title: l10n.networkFix,
        confirmText: enable ? l10n.confirm : l10n.restore,
        message: TextSpan(
          text: enable
              ? [
                  l10n.networkFixConfirm,
                  '',
                  for (final entry in WindowsNetworkFix.targets.entries)
                    '${entry.key} = ${entry.value == '' ? '""' : entry.value}',
                ].join('\n')
              : '${l10n.uiConfirmRestore}\n${l10n.writeToSystemDesc}',
        ),
      );
      if (!mounted || confirmed != true) return;
      if (widget.readStatus() != before) {
        context.showSnackBar(l10n.networkFixUnverified);
        return;
      }
      final exit = await (widget.run ?? windows?.runNetworkFix)?.call(enable);
      if (!mounted) return;
      final live = widget.readStatus();
      switch (WindowsNetworkFix.result(enable, exit, live)) {
        case NetworkFixResult.verified:
        case NetworkFixResult.externalChange:
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(networkFix: enable));
          if (exit == 4) context.showSnackBar(l10n.networkFixExternal);
        case NetworkFixResult.denied:
          context.showSnackBar(l10n.networkFixDenied);
        case NetworkFixResult.noSnapshot:
          context.showSnackBar(l10n.networkFixNoSnapshot);
        case NetworkFixResult.failed:
          context.showSnackBar(l10n.networkFixUnverified);
      }
    } catch (_) {
      if (mounted) context.showSnackBar(context.l10n.networkFixUnverified);
    } finally {
      if (mounted) {
        _busy = false;
        _refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final requested = ref.watch(vpnSettingProvider.select((s) => s.networkFix));
    final l10n = context.l10n;
    final title = Text(l10n.networkFix);
    final restoring = _status == NetworkFixStatus.recovery;
    final message = switch (_status) {
      NetworkFixStatus.recovery => l10n.networkFixRecovery,
      NetworkFixStatus.noSnapshot => l10n.networkFixNoSnapshot,
      NetworkFixStatus.off when requested => l10n.networkFixNoSnapshot,
      NetworkFixStatus.unknown => l10n.networkFixUnverified,
      NetworkFixStatus.applied when !requested => l10n.systemProxyActualStatus,
      _ => l10n.networkFixDesc,
    };
    // Legacy preferences can outlive a machine or an older install. Forgetting
    // that preference must neither request elevation nor claim a restore.
    if (requested &&
        (_status == NetworkFixStatus.off ||
            _status == NetworkFixStatus.noSnapshot)) {
      return ListItem(
        title: title,
        subtitle: Text(message),
        trailing: TextButton(
          onPressed: _busy
              ? null
              : () {
                  if (widget.readStatus() != _status) {
                    _refresh();
                    return;
                  }
                  ref
                      .read(vpnSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(networkFix: false),
                      );
                },
          child: Text(l10n.networkFixClearFlag),
        ),
      );
    }
    if (restoring ||
        _status == NetworkFixStatus.unknown ||
        _status == NetworkFixStatus.noSnapshot) {
      return ListItem(
        title: title,
        subtitle: Text(message),
        trailing: TextButton(
          onPressed: _busy
              ? null
              : restoring
              ? () => _change(false)
              : _refresh,
          child: Text(restoring ? l10n.restore : l10n.refresh),
        ),
      );
    }
    return ListItem.switchItem(
      title: title,
      subtitle: Text(message),
      delegate: SwitchDelegate(
        value: _status == NetworkFixStatus.applied,
        onChanged: _busy ? null : _change,
      ),
    );
  }
}

class HighPriorityItem extends ConsumerWidget {
  const HighPriorityItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enableHighPriority = ref.watch(
      appSettingProvider.select((state) => state.enableHighPriority),
    );

    return ListItem.switchItem(
      title: Text(context.l10n.highPriority),
      subtitle: Text(context.l10n.highPriorityDesc),
      delegate: SwitchDelegate(
        value: enableHighPriority,
        onChanged: (bool value) async {
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(enableHighPriority: value),
              );

          if (system.isWindows) {
            try {
              await globalState.appController.setProcessPriority(value);
            } catch (e) {
              commonPrint.log('Set process priority error: $e');
              if (context.mounted) {
                context.showSnackBar(context.l10n.uiPriorityFailed(e));
              }
            }
          }
        },
      ),
    );
  }
}

class BatteryOptimizationItem extends ConsumerStatefulWidget {
  const BatteryOptimizationItem({super.key});

  @override
  ConsumerState<BatteryOptimizationItem> createState() =>
      _BatteryOptimizationItemState();
}

class _BatteryOptimizationItemState
    extends ConsumerState<BatteryOptimizationItem>
    with WidgetsBindingObserver {
  bool? _isIgnoring;
  bool _isWaitingForSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatus(maxRetries: _isWaitingForSettings ? 3 : 1);
    }
  }

  Future<void> _checkStatus({int maxRetries = 1}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        final isIgnoring = await app.isIgnoringBatteryOptimizations();
        if (mounted) {
          setState(() {
            _isIgnoring = isIgnoring;
            if (isIgnoring) {
              _isWaitingForSettings = false;
            }
          });
        }
        if (isIgnoring || attempt >= maxRetries - 1) {
          break;
        }
        await Future.delayed(const Duration(milliseconds: 666));
      } catch (e) {
        commonPrint.log('Battery optimization check error: $e');
        break;
      }
    }
    if (mounted && _isWaitingForSettings) {
      setState(() => _isWaitingForSettings = false);
    }
  }

  Future<void> _handleSwitchChanged(BuildContext context, bool value) async {
    final isIgnoring = _isIgnoring;
    if (isIgnoring == null) return;

    if (isIgnoring) {
      if (context.mounted) {
        context.showSnackBar(appLocalizations.alreadyInWhitelist);
      }
      setState(() {});
    } else {
      try {
        setState(() => _isWaitingForSettings = true);
        await app.requestIgnoreBatteryOptimizations();
      } catch (e) {
        commonPrint.log('Battery optimization error: $e');
        setState(() => _isWaitingForSettings = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIgnoring = _isIgnoring;

    return ListItem.switchItem(
      title: Text(context.l10n.batteryOptimization),
      subtitle: Text(context.l10n.batteryOptimizationDesc),
      delegate: SwitchDelegate(
        value: isIgnoring ?? false,
        onChanged: (value) => _handleSwitchChanged(context, value),
      ),
    );
  }
}

/// item 6 (Bettbox 1.19.3) — reject traffic inside the tunnel that is aimed at
/// one of our own listener ports, so a misroute cannot loop back into the proxy.
class LoopbackProtectionSection extends ConsumerWidget {
  const LoopbackProtectionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loopbackProtection = ref.watch(
      vpnSettingProvider.select((state) => state.loopbackProtection),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.loopbackProtection),
      subtitle: Text(context.l10n.loopbackProtectionDesc),
      delegate: SwitchDelegate(
        value: loopbackProtection,
        onChanged: (bool value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(loopbackProtection: value),
              );
        },
      ),
    );
  }
}

class DisableQuicSection extends ConsumerWidget {
  const DisableQuicSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disableQuic = ref.watch(
      vpnSettingProvider.select((state) => state.disableQuic),
    );
    final excludeChina = ref.watch(
      vpnSettingProvider.select((state) => state.excludeChina),
    );
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    // Resolve "follow system" / unset before the language check.
    final isRussian =
        (utils.getLocaleForString(locale) ?? utils.getSystemLocale())
            .languageCode ==
        'ru';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          title: Text(context.l10n.disableQuic),
          subtitle: Text(context.l10n.disableQuicDesc),
          delegate: SwitchDelegate(
            value: disableQuic,
            onChanged: (bool value) async {
              ref
                  .read(vpnSettingProvider.notifier)
                  .updateState((state) => state.copyWith(disableQuic: value));
              globalState.appController.setupClashConfigDebounce();
            },
          ),
        ),
        if (disableQuic && !isRussian) ...[
          Divider(
            height: 1,
            thickness: 1,
            color: context.colorScheme.outlineVariant.withValues(
              alpha: context.colorScheme.brightness == Brightness.light
                  ? 0.6
                  : 0.45,
            ),
            indent: 16,
            endIndent: 16,
          ),
          ListItem.switchItem(
            title: Text(context.l10n.excludeChina),
            subtitle: Text(context.l10n.excludeChinaDesc),
            delegate: SwitchDelegate(
              value: excludeChina,
              onChanged: (bool value) async {
                ref
                    .read(vpnSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(excludeChina: value),
                    );
                globalState.appController.setupClashConfigDebounce();
              },
            ),
          ),
        ],
      ],
    );
  }
}

class HighPriorityNotificationItem extends ConsumerWidget {
  const HighPriorityNotificationItem({super.key});

  Future<bool> _showConfirmDialog(BuildContext context) async {
    final result = await globalState.showCommonDialog<bool>(
      child: CommonDialog(
        title: appLocalizations.notificationHighPriority,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(true);
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Text(appLocalizations.notificationHighPriorityTip),
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highPriority = ref.watch(
      vpnSettingProvider.select((state) => state.highPriorityNotification),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.notificationHighPriority),
      subtitle: Text(context.l10n.notificationHighPriorityDesc),
      delegate: SwitchDelegate(
        value: highPriority,
        onChanged: (bool value) async {
          if (value) {
            final confirm = await _showConfirmDialog(context);
            if (!confirm) return;
          }
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(highPriorityNotification: value),
              );
          if (system.isAndroid) {
            await service?.setHighPriorityNotification(value);
          }
        },
      ),
    );
  }
}

class NotificationContentSection extends ConsumerWidget {
  const NotificationContentSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(vpnSettingProvider);
    final notifier = ref.read(vpnSettingProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          title: Text(context.l10n.uiShowSubscriptionInNotification),
          delegate: SwitchDelegate(
            value: settings.notificationShowProfile,
            onChanged: (value) => notifier.updateState(
              (s) => s.copyWith(notificationShowProfile: value),
            ),
          ),
        ),
        ListItem.switchItem(
          title: Text(context.l10n.uiShowSelectedNodeInNotification),
          delegate: SwitchDelegate(
            value: settings.notificationShowNode,
            onChanged: (value) => notifier.updateState(
              (s) => s.copyWith(notificationShowNode: value),
            ),
          ),
        ),
        ListItem.switchItem(
          title: Text(context.l10n.networkSpeedNotification),
          delegate: SwitchDelegate(
            value: settings.networkSpeedNotification,
            onChanged: (value) => notifier.updateState(
              (s) => s.copyWith(networkSpeedNotification: value),
            ),
          ),
        ),
      ],
    );
  }
}

class TraySection extends ConsumerWidget {
  const TraySection({super.key});

  Future<void> _showTrayClickBehaviorDialog(
    BuildContext context,
    WidgetRef ref, {
    required TrayClickBehavior leftBehavior,
    required TrayClickBehavior rightBehavior,
  }) async {
    final result = await globalState
        .showCommonDialog<
          ({TrayClickBehavior leftBehavior, TrayClickBehavior rightBehavior})
        >(
          child: _TrayClickBehaviorDialog(
            leftBehavior: leftBehavior,
            rightBehavior: rightBehavior,
          ),
        );
    if (result == null) return;
    ref
        .read(vpnSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            trayLeftClickBehavior: result.leftBehavior,
            trayRightClickBehavior: result.rightBehavior,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (trayEnhancement, leftBehavior, rightBehavior) = ref.watch(
      vpnSettingProvider.select(
        (state) => (
          state.trayEnhancement,
          state.trayLeftClickBehavior,
          state.trayRightClickBehavior,
        ),
      ),
    );
    final enableTraySpeed = ref.watch(
      vpnSettingProvider.select((state) => state.enableTraySpeed),
    );

    final showClickBehaviorSetting = system.isMacOS;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem(
          title: Text(context.l10n.quickControlSettings),
          leading: const Icon(Icons.tune_rounded),
          onTap: showQuickControlSettings,
        ),
        ListItem.switchItem(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.trayEnhancement),
              if (showClickBehaviorSetting) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: context.l10n.trayClickBehavior,
                  child: InkResponse(
                    radius: 16,
                    onTap: () => _showTrayClickBehaviorDialog(
                      context,
                      ref,
                      leftBehavior: leftBehavior,
                      rightBehavior: rightBehavior,
                    ),
                    child: Icon(
                      Icons.settings_outlined,
                      size: 18,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(context.l10n.trayEnhancementDesc),
          delegate: SwitchDelegate(
            value: trayEnhancement,
            onChanged: (bool value) async {
              ref
                  .read(vpnSettingProvider.notifier)
                  .updateState(
                    (state) => state.copyWith(trayEnhancement: value),
                  );
              await globalState.appController.updateTray();
            },
          ),
        ),
        if (system.isMacOS) ...[
          Divider(
            height: 1,
            thickness: 1,
            color: context.colorScheme.outlineVariant.withValues(
              alpha: context.colorScheme.brightness == Brightness.light
                  ? 0.6
                  : 0.45,
            ),
            indent: 16,
            endIndent: 16,
          ),
          ListItem.switchItem(
            title: Text(context.l10n.enableTraySpeed),
            subtitle: Text(context.l10n.enableTraySpeedDesc),
            delegate: SwitchDelegate(
              value: enableTraySpeed,
              onChanged: (bool value) async {
                ref
                    .read(vpnSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(enableTraySpeed: value),
                    );
                await globalState.appController.updateTray();
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _TrayClickBehaviorDialog extends StatefulWidget {
  final TrayClickBehavior leftBehavior;
  final TrayClickBehavior rightBehavior;

  const _TrayClickBehaviorDialog({
    required this.leftBehavior,
    required this.rightBehavior,
  });

  @override
  State<_TrayClickBehaviorDialog> createState() =>
      _TrayClickBehaviorDialogState();
}

class _TrayClickBehaviorDialogState extends State<_TrayClickBehaviorDialog> {
  late TrayClickBehavior _leftBehavior;
  late TrayClickBehavior _rightBehavior;

  @override
  void initState() {
    super.initState();
    _leftBehavior = widget.leftBehavior;
    _rightBehavior = widget.rightBehavior;
  }

  List<ButtonSegment<TrayClickBehavior>> get _segments => [
    ButtonSegment(
      value: TrayClickBehavior.showPanel,
      icon: const Icon(Icons.dashboard_outlined),
      label: Text(appLocalizations.showPanel),
    ),
    ButtonSegment(
      value: TrayClickBehavior.showMenu,
      icon: const Icon(Icons.menu),
      label: Text(appLocalizations.showMenu),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: context.l10n.trayClickBehavior,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(
              context,
            ).pop((leftBehavior: _leftBehavior, rightBehavior: _rightBehavior));
          },
          child: Text(context.l10n.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.leftClickBehavior,
            style: context.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<TrayClickBehavior>(
            segments: _segments,
            selected: {_leftBehavior},
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            onSelectionChanged: (selection) {
              setState(() => _leftBehavior = selection.first);
            },
          ),
          const SizedBox(height: 20),
          Text(
            context.l10n.rightClickBehavior,
            style: context.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<TrayClickBehavior>(
            segments: _segments,
            selected: {_rightBehavior},
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            onSelectionChanged: (selection) {
              setState(() => _rightBehavior = selection.first);
            },
          ),
        ],
      ),
    );
  }
}

class OtherSettingView extends ConsumerWidget {
  const OtherSettingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<Widget> items = [
      const SmartAutoStopSection(),
      if (system.isAndroid) const DozeSuspendItem(),
      if (system.isAndroid) const QuickResponseItem(),
      const StoreFixItem(),
      const LoopbackProtectionSection(),
      const DisableQuicSection(),
      if (system.isAndroid) const HighPriorityNotificationItem(),
      if (system.isAndroid) const NotificationContentSection(),
      if (!system.isAndroid) const TraySection(),
      if (system.isWindows) const HighPriorityItem(),
      if (system.isWindows) const NetworkFixItem(),
      if (system.isAndroid) const BatteryOptimizationItem(),
    ];

    if (items.isEmpty) {
      return Center(child: Text(context.l10n.uiNoSettings));
    }

    return generateListView(generateSection(items: items));
  }
}
