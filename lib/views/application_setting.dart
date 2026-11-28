import 'package:fluxora/common/common.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CloseConnectionsItem extends ConsumerWidget {
  const CloseConnectionsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final closeConnections = ref.watch(
      appSettingProvider.select((state) => state.closeConnections),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoCloseConnections),
      subtitle: Text(appLocalizations.autoCloseConnectionsDesc),
      delegate: SwitchDelegate(
        value: closeConnections,
        onChanged: (value) async {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(closeConnections: value));
        },
      ),
    );
  }
}

class UsageItem extends ConsumerWidget {
  const UsageItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final onlyStatisticsProxy = ref.watch(
      appSettingProvider.select((state) => state.onlyStatisticsProxy),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.onlyStatisticsProxy),
      subtitle: Text(appLocalizations.onlyStatisticsProxyDesc),
      delegate: SwitchDelegate(
        value: onlyStatisticsProxy,
        onChanged: (bool value) async {
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(onlyStatisticsProxy: value),
              );
        },
      ),
    );
  }
}

class AutoLaunchItem extends ConsumerWidget {
  const AutoLaunchItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoLaunch = ref.watch(
      appSettingProvider.select((state) => state.autoLaunch),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoLaunch),
      subtitle: Text(appLocalizations.autoLaunchDesc),
      delegate: SwitchDelegate(
        value: autoLaunch,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(autoLaunch: value));
        },
      ),
    );
  }
}

/// 启动成功后自动对当前节点（或链式链路）做一次延迟测试。默认关。
class AutoDelayTestItem extends ConsumerWidget {
  const AutoDelayTestItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoDelayTest = ref.watch(
      appSettingProvider.select((state) => state.smartDelayLaunch),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoDelayTest),
      subtitle: Text(appLocalizations.autoDelayTestDesc),
      delegate: SwitchDelegate(
        value: autoDelayTest,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(smartDelayLaunch: value));
        },
      ),
    );
  }
}

class SilentLaunchItem extends ConsumerWidget {
  const SilentLaunchItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final silentLaunch = ref.watch(
      appSettingProvider.select((state) => state.silentLaunch),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.silentLaunch),
      subtitle: Text(appLocalizations.silentLaunchDesc),
      delegate: SwitchDelegate(
        value: silentLaunch,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(silentLaunch: value));
        },
      ),
    );
  }
}

class AutoRunItem extends ConsumerWidget {
  const AutoRunItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoRun = ref.watch(
      appSettingProvider.select((state) => state.autoRun),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoRun),
      subtitle: Text(appLocalizations.autoRunDesc),
      delegate: SwitchDelegate(
        value: autoRun,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(autoRun: value));
        },
      ),
    );
  }
}

class HiddenItem extends ConsumerStatefulWidget {
  const HiddenItem({super.key});

  @override
  ConsumerState<HiddenItem> createState() => _HiddenItemState();
}

class _HiddenItemState extends ConsumerState<HiddenItem> {
  bool _isApplying = false;

  Future<void> _updateVisibility(bool value, bool previousValue) async {
    if (_isApplying) return;
    setState(() => _isApplying = true);
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(hidden: value));
    try {
      final applied = await app.updateExcludeFromRecents(value);
      if (!mounted) return;
      if (applied == true) return;
      ref
          .read(appSettingProvider.notifier)
          .updateState((state) => state.copyWith(hidden: previousValue));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(appLocalizations.syncFailed)));
    } catch (_) {
      if (!mounted) return;
      ref
          .read(appSettingProvider.notifier)
          .updateState((state) => state.copyWith(hidden: previousValue));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(appLocalizations.syncFailed)));
    } finally {
      if (mounted) setState(() => _isApplying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hidden = ref.watch(
      appSettingProvider.select((state) => state.hidden),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.exclude),
      subtitle: Text(appLocalizations.excludeDesc),
      delegate: SwitchDelegate(
        value: hidden,
        onChanged: _isApplying
            ? null
            : (value) => _updateVisibility(value, hidden),
      ),
    );
  }
}

class ShowStartSwitchItem extends ConsumerWidget {
  const ShowStartSwitchItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showStartSwitch = ref.watch(
      appSettingProvider.select((state) => state.showStartSwitch),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.showStartSwitch),
      subtitle: Text(appLocalizations.showStartSwitchDesc),
      delegate: SwitchDelegate(
        value: showStartSwitch,
        onChanged: (value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(showStartSwitch: value));
        },
      ),
    );
  }
}

class AlwaysShowTitleBarItem extends ConsumerWidget {
  const AlwaysShowTitleBarItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alwaysShowTitleBar = ref.watch(
      vpnSettingProvider.select((state) => state.alwaysShowTitleBar),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.alwaysShowTitleBar),
      subtitle: Text(appLocalizations.alwaysShowTitleBarDesc),
      delegate: SwitchDelegate(
        value: alwaysShowTitleBar,
        onChanged: (bool value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(alwaysShowTitleBar: value),
              );
        },
      ),
    );
  }
}

class NavBarHapticFeedbackItem extends ConsumerWidget {
  const NavBarHapticFeedbackItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enableNavBarHapticFeedback = ref.watch(
      appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.navBarHapticFeedback),
      subtitle: Text(appLocalizations.navBarHapticFeedbackDesc),
      delegate: SwitchDelegate(
        value: enableNavBarHapticFeedback,
        onChanged: (value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(enableNavBarHapticFeedback: value),
              );
        },
      ),
    );
  }
}

class AutoCheckUpdateItem extends ConsumerWidget {
  const AutoCheckUpdateItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoCheckUpdate = ref.watch(
      appSettingProvider.select((state) => state.autoCheckUpdate),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.autoCheckUpdate),
      subtitle: Text(appLocalizations.autoCheckUpdateDesc),
      delegate: SwitchDelegate(
        value: autoCheckUpdate,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(autoCheckUpdate: value));
        },
      ),
    );
  }
}

class ApplicationSettingView extends StatelessWidget {
  const ApplicationSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    List<Widget> items = [
      AutoLaunchItem(),
      SilentLaunchItem(),
      AutoRunItem(),
      const AutoDelayTestItem(),
      if (system.isAndroid) ...[HiddenItem()],
      if (system.isDesktop) ...[
        if (system.isWindows || system.isLinux) const AlwaysShowTitleBarItem(),
      ],
      const ShowStartSwitchItem(),
      if (system.isAndroid) ...[NavBarHapticFeedbackItem()],
      CloseConnectionsItem(),
      UsageItem(),
      AutoCheckUpdateItem(),
    ];
    return generateListView(generateSection(items: items));
  }
}
