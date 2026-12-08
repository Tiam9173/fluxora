import 'dart:convert';
import 'dart:async';
import 'package:fluxora/views/quick_control.dart';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/views/proxies/common.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 卡片只显示一次。
///
/// 冷启动时两条路径都会到达这里：native 主动 push 一次，Dart 初始化时又
/// consume 一次 pending action。两边都弹，用户就会看到两张卡片。
DateTime? _lastSwitchCardShownAt;

bool _shouldShowSwitchCard() {
  final now = DateTime.now();
  final last = _lastSwitchCardShownAt;
  if (last != null && now.difference(last) < const Duration(seconds: 2)) {
    commonPrint.log('notificationSwitch: duplicate request ignored');
    return false;
  }
  _lastSwitchCardShownAt = now;
  return true;
}

abstract mixin class VpnListener {
  void onDnsChanged(String dns) {}

  void onScreenStateChanged(bool isOn) {}

  void onNetworkChanged() {}
}

class Vpn {
  static final Vpn _instance = Vpn._internal();
  final MethodChannel methodChannel = const MethodChannel('vpn');
  int _cardModeRevision = 0;

  Future<void> setTileLongPressQuickControl(bool enabled) async {
    if (!system.isAndroid) return;
    final saved = await methodChannel.invokeMethod<bool>(
      'setTileLongPressQuickControl',
      enabled,
    );
    if (saved != true) {
      throw StateError('Unable to save tile long-press preference');
    }
  }

  Future<bool> _syncCardMode() async {
    final revision = ++_cardModeRevision;
    final active = await methodChannel.invokeMethod<bool>('isCardOnlyLaunch');
    if (revision == _cardModeRevision && active != null) {
      globalState.cardOnlyMode.value = active;
    }
    return globalState.cardOnlyMode.value;
  }

  /// Notification buttons are drawn by Android, so their labels have to be
  /// handed over: string resources follow the system language, not the in-app
  /// one.
  Future<void> _syncNotificationLabels() async {
    for (var attempt = 0; attempt < 20; attempt++) {
      try {
        final labels = {
          'stop': appLocalizations.stop,
          'switch': appLocalizations.switchProxy,
          'reset': appLocalizations.reset,
        };
        await methodChannel.invokeMethod('setNotificationLabels', {
          'labels': labels,
        });
        return;
      } catch (_) {
        // Localizations are not ready during the first frames.
        await Future.delayed(const Duration(milliseconds: 250));
      }
    }
    commonPrint.log(
      'setNotificationLabels: gave up, localizations never ready',
    );
  }

  Future<void> consumePendingNotificationAction() async {
    if (globalState.isService) return;
    // Cold start and resume both read the current host. The main navigator
    // remains mounted offstage while the transparent control surface is active.
    try {
      if (await _syncCardMode()) return;
    } catch (e) {
      commonPrint.log('isCardOnlyLaunch failed: $e');
    }
    for (var attempt = 0; attempt < 20; attempt++) {
      if (globalState.navigatorKey.currentContext != null &&
          globalState.hasAppController) {
        // A visible navigator does not mean the service attachment/config is
        // settled. Application drains the same native queue after init.
        if (!ProviderScope.containerOf(
          globalState.navigatorKey.currentContext!,
          listen: false,
        ).read(initProvider)) {
          return;
        }
        String? action;
        try {
          action = await methodChannel.invokeMethod<String>(
            'consumePendingNotificationAction',
          );
        } catch (e) {
          commonPrint.log('consumePendingNotificationAction failed: $e');
        }
        // Re-read after the await: the navigator may have been replaced.
        final context = globalState.navigatorKey.currentContext;
        if (action == 'quickControl' && context != null && context.mounted) {
          // Route presentation must not keep the native queue busy until the
          // user dismisses it. showQuickControl coalesces repeated requests.
          unawaited(showQuickControl());
        }
        if (action == 'profiles' && context != null) {
          globalState.appController.toPage(PageLabel.profiles);
        }
        if (action == 'switch' && context != null && _shouldShowSwitchCard()) {
          // ignore: use_build_context_synchronously
          showNotificationSwitchCard(context);
        }
        if (action == 'reset' || action == 'speedTest') {
          await _handleControllerAction(action!);
        }
        return;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  Vpn._internal() {
    // A notification button can cold-start the app, so the request may already
    // be waiting before this handler exists. Push the labels and consume it
    // once the channel is live.
    if (!globalState.isService) {
      _syncNotificationLabels();
      consumePendingNotificationAction().catchError((Object error) {
        commonPrint.log('Initial notification action failed: $error');
      });
    }
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'gc':
          clashCore.requestGc(forceFreeOSMemory: true);
          break;
        case 'closeConnections':
          clashCore.closeConnections();
          break;
        case 'status':
          return clashLibHandler?.getRunTime() != null;
        case 'dnsChanged':
          for (final listener in _listeners) {
            listener.onDnsChanged(call.arguments as String);
          }
          break;
        case 'screenStateChanged':
          final isOn = call.arguments as bool;
          globalState.isScreenOn = isOn;
          for (final listener in _listeners) {
            listener.onScreenStateChanged(isOn);
          }
          break;
        case 'networkChanged':
          for (final listener in _listeners) {
            listener.onNetworkChanged();
          }
          break;
        // Notification action buttons.
        case 'notificationActionPending':
          await consumePendingNotificationAction();
          break;
        case 'cardModeOff':
          _cardModeRevision++;
          globalState.cardOnlyMode.value = false;
          break;
        case 'quickControlModeChanged':
          _cardModeRevision++;
          globalState.cardOnlyMode.value = call.arguments == true;
          break;
        case 'notificationStop':
          // The app's own stop path, not a bare service kill: it also tears
          // down the core and tells the state machine the tunnel is gone.
          commonPrint.log('notificationStop: stopping via app controller');
          await globalState.handleStop();
          break;
        case 'notificationSwitch':
          if (await _syncCardMode()) break;
          // The activity is launched before this arrives, but on a cold start
          // the navigator is not mounted yet. Retry briefly rather than drop
          // the request — a button that silently does nothing is the worst
          // possible outcome here.
          for (var attempt = 0; attempt < 10; attempt++) {
            if (globalState.navigatorKey.currentContext != null) break;
            await Future.delayed(const Duration(milliseconds: 150));
          }
          final context = globalState.navigatorKey.currentContext;
          if (context == null) {
            commonPrint.log(
              'notificationSwitch: no navigator context, card not shown',
            );
          } else if (_shouldShowSwitchCard()) {
            commonPrint.log('notificationSwitch: opening switch card');
            // The context was re-read after the retry loop, so it is current.
            // ignore: use_build_context_synchronously
            showNotificationSwitchCard(context);
          }
          break;
        case 'notificationProfiles':
          if (globalState.navigatorKey.currentContext != null) {
            globalState.appController.toPage(PageLabel.profiles);
          }
          break;
        case 'notificationReset':
          await _handleControllerAction('reset');
          break;
        case 'notificationSpeedTest':
          await _handleControllerAction('speedTest');
          break;
        default:
      }
    });
  }

  Future<void> _handleControllerAction(String action) async {
    if (globalState.isService || !globalState.hasAppController) return;
    final controller = globalState.appController;
    if (!controller.context.mounted) return;
    if (action == 'reset') {
      await controller.restartCore();
      return;
    }
    final groupName = controller.getCurrentGroupName();
    final group = globalState.appState.groups
        .where((element) => element.name == groupName)
        .firstOrNull;
    if (group == null) return;
    await delayTest(group.all, testUrl: group.testUrl, groupName: groupName);
  }

  factory Vpn() => _instance;

  final ObserverList<VpnListener> _listeners = ObserverList<VpnListener>();

  Future<bool?> start(AndroidVpnOptions options) async {
    return await methodChannel.invokeMethod<bool>('start', {
      'data': jsonEncode(options),
    });
  }

  Future<bool?> stop() => methodChannel.invokeMethod<bool>('stop');

  Future<List<String>> getLocalIpAddresses() async {
    return await methodChannel.invokeListMethod<String>(
          'getLocalIpAddresses',
        ) ??
        const [];
  }

  Future<List<String>> getLocalGateways() async {
    return await methodChannel.invokeListMethod<String>('getLocalGateways') ??
        const [];
  }

  Future<String> getCurrentDns() async {
    return await methodChannel.invokeMethod<String>('getCurrentDns') ?? '';
  }

  Future<void> setSmartStopped(bool value) async {
    await methodChannel.invokeMethod<bool>('setSmartStopped', {'value': value});
  }

  Future<bool> isSmartStopped() async {
    return await methodChannel.invokeMethod<bool>('isSmartStopped') ?? false;
  }

  Future<bool?> smartStop() => methodChannel.invokeMethod<bool>('smartStop');

  Future<bool?> smartResume(AndroidVpnOptions options) async {
    return await methodChannel.invokeMethod<bool>('smartResume', {
      'data': jsonEncode(options),
    });
  }

  Future<bool> getStatus() async {
    return await methodChannel.invokeMethod<bool>('status') ?? false;
  }

  Future<void> updateNotificationSpeed(String speedInfo) => methodChannel
      .invokeMethod<void>('updateNotificationSpeed', {'speedInfo': speedInfo});

  Future<void> setNotificationDetails({
    required String profileName,
    String nodeName = '',
    required bool showProfile,
    required bool showNode,
    required bool showSpeed,
    bool initial = false,
  }) async {
    try {
      await methodChannel.invokeMethod<void>('setNotificationDetails', {
        'profileName': profileName,
        'nodeName': nodeName,
        'showProfile': showProfile,
        'showNode': showNode,
        'showSpeed': showSpeed,
        'initial': initial,
      });
    } catch (e) {
      commonPrint.log('setNotificationDetails failed: $e');
    }
  }

  Future<bool> getNotificationSpeedEnabled() async =>
      await methodChannel.invokeMethod<bool>('getNotificationSpeedEnabled') ??
      false;

  void addListener(VpnListener listener) => _listeners.add(listener);

  void removeListener(VpnListener listener) => _listeners.remove(listener);
}

Vpn? get vpn => globalState.isService ? Vpn() : null;
