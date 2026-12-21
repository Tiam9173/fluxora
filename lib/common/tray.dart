import 'dart:async';
import 'dart:io';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/common.dart';
import 'package:fluxora/views/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:restart_app/restart_app.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'common.dart';

class Tray {
  Timer? _debounceTimer;
  TrayState? _pendingState;
  bool _isUpdating = false;
  bool _pendingFocus = false;
  bool _pendingSilent = false;

  static const _debounceDelay = Duration(milliseconds: 300);

  Timer? _loadingTimer;
  int _loadingFrame = 0;
  final List<String> _loadingFrames = ['.', '..', '...'];

  Tray() {
    delayTestCoordinator.addListener(_handleDelayTestStateChanged);
  }

  void _handleDelayTestStateChanged() {
    if (system.isAndroid) return;
    unawaited(globalState.appController.updateTray(false, true));
  }

  bool _traySpeedEnabled = false;
  bool _trayTrafficActive = false;
  bool _isSpeedTitleVisible = false;
  Traffic _lastTraffic = Traffic();
  int? _lastDisplayedUpload;
  int? _lastDisplayedDownload;
  bool? _lastDisplayedActive;

  void dispose() {
    delayTestCoordinator.removeListener(_handleDelayTestStateChanged);
    _debounceTimer?.cancel();
    _loadingTimer?.cancel();
  }

  Future _updateSystemTray({
    required Brightness? brightness,
    required bool isStart,
    bool force = false,
  }) async {
    if (system.isAndroid) {
      return;
    }
    if (force) {
      await trayManager.destroy();
      _isSpeedTitleVisible = false;
      _lastDisplayedUpload = null;
      _lastDisplayedDownload = null;
      _lastDisplayedActive = null;
    }
    await trayManager.setIcon(
      utils.getTrayIconPath(
        brightness:
            brightness ??
            WidgetsBinding.instance.platformDispatcher.platformBrightness,
        isStart: isStart,
        invertTrayIcon:
            (system.isWindows || (system.isMacOS && !isStart)) &&
            globalState.config.themeProps.invertTrayIcon,
      ),
      isTemplate: system.isMacOS && isStart,
    );
    if (system.isMacOS) {
      await trayManager.setActive(isStart);
    }
    if (!Platform.isLinux) {
      await trayManager.setToolTip(appName);
    }
  }

  Future<void> update({
    required TrayState trayState,
    bool focus = false,
    bool silent = false,
    bool force = false,
  }) async {
    if (system.isAndroid) {
      return;
    }

    _debounceTimer?.cancel();

    if (_isUpdating) {
      _pendingState = trayState;
      _pendingFocus = focus;
      _pendingSilent = silent;
      return;
    }

    if (force || focus) {
      await _doUpdate(trayState: trayState, focus: focus, silent: silent);
    } else if (silent) {
      _debounceTimer = Timer(const Duration(milliseconds: 50), () async {
        await _doUpdate(trayState: trayState, focus: focus, silent: silent);
      });
    } else {
      _debounceTimer = Timer(_debounceDelay, () async {
        await _doUpdate(trayState: trayState, focus: focus);
      });
    }
  }

  Future<void> _doUpdate({
    required TrayState trayState,
    bool focus = false,
    bool silent = false,
  }) async {
    if (_isUpdating) return;
    _isUpdating = true;

    try {
      _traySpeedEnabled =
          trayState.enableTraySpeed &&
          globalState.config.appSetting.quickControl.showSpeed;
      _trayTrafficActive =
          trayState.isStart && (trayState.systemProxy || trayState.tunEnable);
      if (!silent && !Platform.isLinux) {
        await _updateSystemTray(
          brightness: trayState.brightness,
          isStart: _trayTrafficActive,
          force: focus,
        );
      }
      if (system.isMacOS) {
        await _syncSpeedTitle(isStart: trayState.isStart);
      }
      final context = globalState.appController.context;
      if (!context.mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      final prefs = container.read(appSettingProvider).quickControl;
      final busy = container.read(quickControlBusyProvider);
      final target = container.read(connectionTargetProvider);
      final actions = container.read(quickActionsProvider);
      final status = quickControlStatusLabel(
        container.read(quickControlStatusProvider),
      );
      final isStarted = container.read(runTimeProvider) != null;
      Future<void> run(Future<bool> action) async {
        if (!await action) {
          final error = container.read(quickActionActivityProvider).error;
          if (error != null) globalState.showNotifier(error);
        }
      }

      final menuItems = <MenuItem>[
        MenuItem(
          key: 'quick-status',
          label: '$appName · $status',
          disabled: true,
        ),
        MenuItem(
          key: 'show-app',
          label: appLocalizations.quickControlApplication,
          onClick: (_) async {
            await window?.show();
          },
        ),
        MenuItem(
          key: 'quick-control',
          label: appLocalizations.quickControlTitle,
          onClick: (_) async {
            await showQuickControl(fromTray: true);
          },
        ),
        MenuItem(
          key: 'quick-power',
          label: target == true
              ? appLocalizations.quickControlCancelStart
              : isStarted
              ? appLocalizations.stop
              : appLocalizations.start,
          disabled:
              (busy && target != true) ||
              (!isStarted &&
                  target == null &&
                  container.read(currentProfileProvider) == null),
          onClick: (_) async {
            final stop =
                container.read(connectionTargetProvider) == true ||
                container.read(runTimeProvider) != null;
            if (stop &&
                prefs.confirmStop &&
                container.read(connectionTargetProvider) != true) {
              await window?.show();
              final context = globalState.navigatorKey.currentContext;
              if (context == null ||
                  !context.mounted ||
                  !await confirmQuickControlStop(context)) {
                return;
              }
            }
            await run(actions.connection(!stop));
          },
        ),
        MenuItem.separator(),
      ];
      if (prefs.showMode) {
        menuItems.add(
          MenuItem.submenu(
            label: appLocalizations.mode,
            submenu: Menu(
              items: [
                for (final mode in Mode.values)
                  MenuItem.checkbox(
                    key: 'quick-mode:${mode.name}',
                    label: Intl.message(mode.name),
                    checked: mode == trayState.mode,
                    disabled: busy,
                    onClick: (_) async {
                      await run(actions.mode(mode));
                    },
                  ),
              ],
            ),
          ),
        );
      }
      final group = activeProxyGroup(
        mode: trayState.mode,
        groups: trayState.groups,
        preferredName: globalState.appController.getCurrentGroupName(),
      );
      if (prefs.showNode && group != null) {
        final current = group.getCurrentSelectedName(
          trayState.selectedMap[group.name] ?? '',
        );
        final nodes = quickControlNodes(group, current);
        menuItems.add(
          MenuItem.submenu(
            key: 'quick-nodes',
            label:
                '${appLocalizations.quickSwitch} · ${quickMenuLabel(group.name)}',
            submenu: Menu(
              items: [
                for (final proxy in nodes)
                  MenuItem.checkbox(
                    key: 'proxy-item:${proxy.name}',
                    label: quickMenuLabel(proxy.name),
                    sublabel: _formatProxySublabel(
                      globalState.appController.getTrayProxyDelay(
                        proxyName: proxy.name,
                        testUrl: group.testUrl,
                      ),
                    ),
                    checked: current == proxy.name,
                    disabled: busy || !isStarted,
                    onClick: (_) async {
                      await run(actions.node(group.name, proxy.name));
                    },
                  ),
                if (trayState.trayEnhancement)
                  MenuItem(
                    key: 'persistent-delay-test',
                    label: appLocalizations.startTest,
                    disabled:
                        busy || !isStarted || delayTestCoordinator.isTesting,
                    onClick: (_) => _testGroupDelay(group),
                  ),
                MenuItem.separator(),
                MenuItem(
                  key: 'more-nodes',
                  label: appLocalizations.quickControlMoreNodes,
                  onClick: (_) async {
                    await showQuickControlNodes(fromTray: true);
                  },
                ),
              ],
            ),
          ),
        );
      } else if (prefs.showNode) {
        menuItems.add(
          MenuItem(
            label: trayState.mode == Mode.direct
                ? Intl.message(Mode.direct.name)
                : appLocalizations.connectionNoSelection,
            disabled: true,
          ),
        );
      }
      if (prefs.showSystemProxy) {
        final observed = container.read(quickSystemProxyReadbackProvider);
        final unknown =
            observed == null ||
            observed.actualState == SystemProxyActualState.unknown;
        final enabled = !isStarted || unknown
            ? container.read(networkSettingProvider).systemProxy
            : observed.actualState == SystemProxyActualState.enabled;
        menuItems.add(
          MenuItem.checkbox(
            key: 'quick-system-proxy',
            label: appLocalizations.systemProxy,
            sublabel: !system.canSetSystemProxy
                ? appLocalizations.quickControlProxyUnavailable
                : !isStarted
                ? appLocalizations.controlNextStart
                : unknown
                ? appLocalizations.quickControlUnknown
                : null,
            checked:
                system.canSetSystemProxy && (!isStarted || !unknown) && enabled,
            disabled: !system.canSetSystemProxy || busy,
            onClick: (_) async {
              await run(actions.systemProxy(!enabled));
            },
          ),
        );
      }
      if (prefs.showTun) {
        final observed = container.read(quickTunReadbackProvider);
        final unknown =
            observed == null || observed.actualState == TunActualState.unknown;
        final enabled = !isStarted
            ? container.read(patchClashConfigProvider).tun.enable
            : unknown
            ? container.read(realTunEnableProvider)
            : observed.actualState == TunActualState.enabled;
        menuItems.add(
          MenuItem.checkbox(
            key: 'quick-tun',
            label: appLocalizations.tun,
            sublabel: !isStarted
                ? appLocalizations.controlNextStart
                : unknown
                ? appLocalizations.quickControlUnknown
                : null,
            checked: (!isStarted || !unknown) && enabled,
            disabled: busy,
            onClick: (_) async {
              await run(actions.tun(!enabled));
            },
          ),
        );
      }
      menuItems.add(MenuItem.separator());
      if (prefs.showDiagnostics) {
        menuItems.add(
          MenuItem(
            key: 'quick-diagnostics',
            label: appLocalizations.quickControlDiagnostics,
            onClick: (_) async {
              await showQuickControlDiagnostics(fromTray: true);
            },
          ),
        );
      }
      menuItems.add(
        MenuItem(
          key: 'quick-settings',
          label: appLocalizations.quickControlSettings,
          onClick: (_) async {
            await showQuickControlSettings(fromTray: true);
          },
        ),
      );
      menuItems.add(MenuItem.separator());
      final restartMenuItem = MenuItem(
        label: appLocalizations.restartApp,
        disabled: busy,
        onClick: (_) async {
          await Restart.restartApp();
        },
      );
      menuItems.add(restartMenuItem);

      final List<MenuItem> moreMenuItems = [
        MenuItem.checkbox(
          label: appLocalizations.autoLaunch,
          onClick: (_) async {
            globalState.appController.updateAutoLaunch();
          },
          checked: trayState.autoLaunch,
        ),
        _buildCopyEnvSubmenu(trayState.port),
        MenuItem(
          label: appLocalizations.restartCoreTitle,
          disabled: busy,
          onClick: (_) async {
            final appController = globalState.appController;
            try {
              await appController.restartCore();
            } catch (e) {
              // P9-S06 — `restartCore()` already logged and notified the user
              // (`_reportCoreRestartFailure`), then rethrew. Swallowing it here
              // keeps the rethrow from becoming an unhandled async error in a
              // tray callback; no second notification is sent.
              commonPrint.log('Tray restart failed: $e');
            } finally {
              await appController.syncDesktopRuntimeState(
                preferCurrentState: true,
              );
              await appController.updateTray();
            }
          },
        ),
      ];

      if (!system.isAndroid) {
        moreMenuItems.add(
          MenuItem.checkbox(
            label: appLocalizations.wakelock,
            onClick: (_) async {
              await _toggleWakelock(trayState.wakelockEnabled);
            },
            checked: trayState.wakelockEnabled,
          ),
        );
      }

      menuItems.add(
        MenuItem.submenu(
          label: appLocalizations.tools,
          submenu: Menu(items: moreMenuItems),
        ),
      );

      menuItems.add(MenuItem.separator());
      final exitMenuItem = MenuItem(
        label: appLocalizations.exit,
        onClick: (_) async {
          await globalState.appController.handleExit();
        },
      );
      menuItems.add(exitMenuItem);
      final menu = Menu(items: menuItems);
      await trayManager.setContextMenu(
        menu,
        keepMenuOpen: silent || trayManager.isMenuOpen,
        brightness: trayState.brightness,
      );
      if (!Platform.isLinux) {
        await trayManager.setToolTip('$appName · $status');
      }
      if (Platform.isLinux) {
        await _updateSystemTray(
          brightness: trayState.brightness,
          isStart: trayState.isStart,
          force: focus,
        );
      }
    } finally {
      _isUpdating = false;

      if (_pendingState != null) {
        final pending = _pendingState;
        final pendingFocus = _pendingFocus;
        final pendingSilent = _pendingSilent;
        _pendingState = null;
        _pendingFocus = false;
        _pendingSilent = false;
        await _doUpdate(
          trayState: pending!,
          focus: pendingFocus,
          silent: pendingSilent,
        );
      }
    }
  }

  Future<void> updateSpeed(Traffic traffic) async {
    _lastTraffic = traffic;
    if (!system.isMacOS || !_traySpeedEnabled) {
      return;
    }
    await _setSpeedTitle(traffic);
  }

  Future<void> _syncSpeedTitle({required bool isStart}) async {
    if (!_traySpeedEnabled) {
      if (!_isSpeedTitleVisible) {
        return;
      }
      await trayManager.clearSpeedTitle();
      _isSpeedTitleVisible = false;
      _lastDisplayedUpload = null;
      _lastDisplayedDownload = null;
      _lastDisplayedActive = null;
      return;
    }

    if (!isStart) {
      _lastTraffic = Traffic();
    }
    await _setSpeedTitle(_lastTraffic);
  }

  Future<void> _setSpeedTitle(Traffic traffic) async {
    final upload = traffic.up.value;
    final download = traffic.down.value;
    if (_isSpeedTitleVisible &&
        _lastDisplayedUpload == upload &&
        _lastDisplayedDownload == download &&
        _lastDisplayedActive == _trayTrafficActive) {
      return;
    }
    await trayManager.setSpeedTitle(
      upload: upload,
      download: download,
      active: _trayTrafficActive,
    );
    _isSpeedTitleVisible = true;
    _lastDisplayedUpload = upload;
    _lastDisplayedDownload = download;
    _lastDisplayedActive = _trayTrafficActive;
  }

  MenuItem _buildCopyEnvSubmenu(int port) {
    final items = <MenuItem>[];

    final shells = <({String label, Future<void> Function() action})>[
      (label: 'PowerShell', action: () => _copyEnvPowerShell(port)),
      (label: 'CMD', action: () => _copyEnvCmd(port)),
      (label: 'Bash', action: () => _copyEnvBash(port)),
      (label: 'Fish', action: () => _copyEnvFish(port)),
    ];

    for (final shell in shells) {
      items.add(
        MenuItem(
          label: shell.label,
          onClick: (_) async {
            await shell.action();
          },
        ),
      );
    }

    return MenuItem.submenu(
      label: appLocalizations.copyEnvVar,
      submenu: Menu(items: items),
    );
  }

  Future<void> _copyEnvPowerShell(int port) async {
    final url = 'http://127.0.0.1:$port';
    final cmd =
        '\$env:http_proxy="$url"\n'
        '\$env:https_proxy="$url"\n'
        '\$env:all_proxy="$url"';
    await Clipboard.setData(ClipboardData(text: cmd));
  }

  Future<void> _copyEnvCmd(int port) async {
    final url = 'http://127.0.0.1:$port';
    final cmd =
        'set http_proxy=$url\n'
        'set https_proxy=$url\n'
        'set all_proxy=$url';
    await Clipboard.setData(ClipboardData(text: cmd));
  }

  Future<void> _copyEnvBash(int port) async {
    final url = 'http://127.0.0.1:$port';
    final cmd =
        'export http_proxy=$url\n'
        'export https_proxy=$url\n'
        'export all_proxy=$url';
    await Clipboard.setData(ClipboardData(text: cmd));
  }

  Future<void> _copyEnvFish(int port) async {
    final url = 'http://127.0.0.1:$port';
    final cmd =
        'set -gx http_proxy $url\n'
        'set -gx https_proxy $url\n'
        'set -gx all_proxy $url';
    await Clipboard.setData(ClipboardData(text: cmd));
  }

  Future<void> _toggleWakelock(bool currentEnabled) async {
    try {
      if (currentEnabled) {
        try {
          await WakelockPlus.disable();
        } catch (e) {
          commonPrint.log('WakeLock disable OS error: $e');
        }
        globalState.appController.stopWakelockAutoRecovery();
      } else {
        try {
          await WakelockPlus.enable();
        } catch (e) {
          commonPrint.log('WakeLock enable OS error: $e');
        }
        globalState.appController.startWakelockAutoRecovery();
      }
      globalState.updateWakelockState(!currentEnabled);
      await globalState.appController.updateTray();
    } catch (e) {
      commonPrint.log('WakeLock toggle error: $e');
    }
  }

  String _formatProxySublabel(int? delay) {
    if (delay == null) {
      return '';
    } else if (delay == 0) {
      return system.isMacOS ? _loadingFrames[_loadingFrame] : '...';
    } else if (delay < 0) {
      return '×';
    } else {
      return '${delay}ms';
    }
  }

  void _startLoadingAnimation() {
    if (!system.isMacOS) {
      return;
    }
    _loadingTimer?.cancel();
    _loadingFrame = 0;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!delayTestCoordinator.isTesting) return;
      _scheduleLoadingUpdate();
    });
  }

  void _scheduleLoadingUpdate() {
    if (!delayTestCoordinator.isTesting || !system.isMacOS) return;
    _loadingTimer = Timer(const Duration(milliseconds: 300), () async {
      if (trayManager.isMenuOpen) {
        _loadingFrame = (_loadingFrame + 1) % _loadingFrames.length;
        await globalState.appController.updateTray(false, true);
      }
      _scheduleLoadingUpdate();
    });
  }

  void _stopLoadingAnimation() {
    _loadingTimer?.cancel();
    _loadingTimer = null;
    _loadingFrame = 0;
  }

  Future<void> _testGroupDelay(Group group) async {
    if (delayTestCoordinator.isTesting) return;

    final appController = globalState.appController;
    // B4: delegates to the single shared rule (was an inline duplicate that
    // omitted `DIRECT` and every group type).
    final testableProxies = group.all
        .where(
          (p) => ChainProxyConfig.isSelectableProxy(name: p.name, type: p.type),
        )
        .toList();

    try {
      if (system.isMacOS) {
        _startLoadingAnimation();
      }
      await delayTest(
        testableProxies,
        testUrl: group.testUrl,
        groupName: group.name,
        onDelayUpdated: system.isMacOS
            ? () => appController.updateTray(false, true)
            : null,
      );
    } catch (e) {
      commonPrint.log('Delay test error: $e');
    } finally {
      if (system.isMacOS) {
        _stopLoadingAnimation();
      }
      await appController.updateTray(false, true);
    }
  }
}

final tray = Tray();
