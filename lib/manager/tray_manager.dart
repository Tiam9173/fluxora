import 'package:fluxora/providers/app.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'dart:async';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:fluxora/views/quick_control.dart';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/providers/state.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart';

class TrayManager extends ConsumerStatefulWidget {
  final Widget child;

  const TrayManager({super.key, required this.child});

  @override
  ConsumerState<TrayManager> createState() => _TrayContainerState();
}

class _TrayContainerState extends ConsumerState<TrayManager> with TrayListener {
  bool _showingMenu = false;

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    ref.listenManual(trayStateProvider, (prev, next) {
      if (prev != next) {
        globalState.appController.updateTray();
      }
    });
    ref.listenManual(
      quickControlStatusProvider,
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      quickActionActivityProvider,
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      appSettingProvider.select((s) => s.quickControl),
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      systemProxyAppliedProvider,
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      realTunEnableProvider,
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      quickTunReadbackProvider,
      (_, _) => globalState.appController.updateTray(),
    );
    ref.listenManual(
      quickSystemProxyReadbackProvider,
      (_, _) => globalState.appController.updateTray(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  Future<void> _showTrayMenu() async {
    if (_showingMenu) return;
    _showingMenu = true;
    try {
      // The native menu activates its owner. Finish hiding/restoring the shared
      // popup HWND first so menu focus cannot race its blur-driven dismissal.
      await dismissQuickControl();
      if (!mounted) return;
      // ignore: deprecated_member_use
      await trayManager.popUpContextMenu(bringAppToFront: false);
    } finally {
      _showingMenu = false;
    }
  }

  Future<void> _handleTrayIconClick({required bool isRightClick}) async {
    final selected = ref.read(appSettingProvider).quickControl.primaryClick;
    if (!isRightClick && !system.isLinux && selected != null) {
      switch (selected) {
        case QuickControlClick.controlCenter:
          await showQuickControl(fromTray: true);
        case QuickControlClick.application:
          await window?.show();
        case QuickControlClick.menu:
          await _showTrayMenu();
      }
      return;
    }
    if (system.isWindows) {
      if (isRightClick) {
        await _showTrayMenu();
      } else {
        await window?.show();
      }
      return;
    }
    if (system.isLinux) {
      if (!isRightClick) {
        await window?.show();
      }
      return;
    }
    final vpnProps = ref.read(vpnSettingProvider);
    final behavior = isRightClick
        ? vpnProps.trayRightClickBehavior
        : vpnProps.trayLeftClickBehavior;
    if (behavior == TrayClickBehavior.showMenu) {
      await _showTrayMenu();
      return;
    }
    await window?.show();
  }

  Future<void> _click({required bool isRightClick}) async {
    try {
      await _handleTrayIconClick(isRightClick: isRightClick);
    } catch (error) {
      commonPrint.log(
        'Tray entry failed: ${redactDiagnosticText(error.toString())}',
      );
      await window?.show();
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    unawaited(_click(isRightClick: true));
  }

  @override
  void onTrayIconMouseDown() {
    unawaited(_click(isRightClick: false));
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.submenu != null) return;
    if (globalState.backgroundMode.value) {
      globalState.appController.updateTray(false, false, true);
    }
  }

  @override
  dispose() {
    trayManager.removeListener(this);
    super.dispose();
  }
}
