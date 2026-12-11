import 'dart:async';

import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/common/system.dart';
import 'package:fluxora/l10n/intl/messages_all.dart' show initializeMessages;
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class App {
  static App? _instance;
  late MethodChannel methodChannel;
  Future<void> Function(bool activityFinishing)? onExit;
  Future<bool?>? _recentTaskUpdate;
  bool? _recentTaskValue;

  App._internal() {
    methodChannel = const MethodChannel('app');
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'exit':
          await onExit?.call(call.arguments == true);
        case 'getText':
          try {
            return Intl.message(call.arguments as String);
          } catch (_) {
            return '';
          }
        default:
          throw MissingPluginException();
      }
    });
  }

  factory App() {
    _instance ??= App._internal();
    return _instance!;
  }

  Future<bool> setNotificationIconStyle(String style) async =>
      await methodChannel.invokeMethod<bool>('setNotificationIconStyle', {
        'style': style,
      }) ??
      false;

  Future<void> setAppLocale(String? locale) async {
    if (!system.isAndroid) return;
    await methodChannel.invokeMethod<bool>('setAppLocale', {
      'locale': locale ?? 'system',
    });
  }

  Future<bool?> moveTaskToBack() async {
    return await methodChannel.invokeMethod<bool>('moveTaskToBack');
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final packagesRaw =
        await methodChannel.invokeListMethod<Map<dynamic, dynamic>>(
          'getPackages',
          {'forceRefresh': forceRefresh},
        ) ??
        const [];
    return packagesRaw
        .map((e) => Package.fromJson(Map<String, Object?>.from(e)))
        .toList();
  }

  Future<bool> hasPackageListPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasPackageListPermission',
    );
    return result ?? true;
  }

  Future<bool> hasCameraPermission() async {
    final result = await methodChannel.invokeMethod<bool>(
      'hasCameraPermission',
    );
    return result ?? true;
  }

  Future<void> requestPackageListPermission() async {
    await methodChannel.invokeMethod<void>('requestPackageListPermission');
  }

  Future<void> openAppSettings() async {
    await methodChannel.invokeMethod<void>('openAppSettings');
  }

  Future<String?> installApk(String path) async =>
      await methodChannel.invokeMethod<String>('installApk', {'path': path});

  Future<bool> openFcmDiagnostics() async {
    if (!system.isAndroid) return false;
    return await methodChannel.invokeMethod<bool>('openFcmDiagnostics') ??
        false;
  }

  Future<List<String>> getChinaPackageNames() async {
    final packageNamesRaw =
        await methodChannel.invokeListMethod<String>('getChinaPackageNames') ??
        const [];
    return packageNamesRaw.map((e) => e.toString()).toList();
  }

  Future<Uint8List?> getPackageIcon(
    String packageName, {
    bool forceRefresh = false,
    bool defaultIfMissing = true,
  }) async {
    return await methodChannel.invokeMethod<Uint8List>('getPackageIcon', {
      'packageName': packageName,
      'forceRefresh': forceRefresh,
      'defaultIfMissing': defaultIfMissing,
    });
  }

  Future<bool?> tip(String? message) async {
    if (message == null || message.isEmpty) return false;
    return await methodChannel.invokeMethod<bool>('tip', {'message': message});
  }

  /// A running service isolate can outlive a language change in the UI.
  /// Resolve the shared native selection at display time, without changing
  /// this isolate's default locale or the stored user setting.
  Future<bool?> tipLocalized(String Function(AppLocalizations) message) async {
    if (!system.isAndroid) return tip(message(appLocalizations));
    final tag = await methodChannel.invokeMethod<String>('getAppLocale');
    final canonical = Intl.canonicalizedLocale(tag ?? 'en');
    final locale = canonical == 'zh_TW' ? 'zh_TC' : canonical;
    await initializeMessages(locale);
    return tip(Intl.withLocale(locale, () => message(appLocalizations)));
  }

  Future<bool?> initShortcuts() async {
    return await methodChannel.invokeMethod<bool>('initShortcuts', {
      'toggle': appLocalizations.switchProxy,
      'start': appLocalizations.start,
      'stop': appLocalizations.stop,
    });
  }

  Future<bool?> updateExcludeFromRecents(bool value) async {
    final inFlight = _recentTaskUpdate;
    if (inFlight != null && _recentTaskValue == value) return inFlight;

    late final Future<bool?> request;
    request = methodChannel
        .invokeMethod<bool>('updateExcludeFromRecents', {'value': value})
        .then(
          (result) {
            if (identical(_recentTaskUpdate, request)) {
              _recentTaskUpdate = null;
              _recentTaskValue = null;
            }
            return result;
          },
          onError: (Object error, StackTrace stackTrace) {
            if (identical(_recentTaskUpdate, request)) {
              _recentTaskUpdate = null;
              _recentTaskValue = null;
            }
            Error.throwWithStackTrace(error, stackTrace);
          },
        );
    _recentTaskUpdate = request;
    _recentTaskValue = value;
    return request;
  }

  Future<int> getSelfLastUpdateTime() async {
    final result = await methodChannel.invokeMethod<int>(
      'getSelfLastUpdateTime',
    );
    return result ?? 0;
  }

  Future<bool> isIgnoringBatteryOptimizations() async {
    final result = await methodChannel.invokeMethod<bool>(
      'isIgnoringBatteryOptimizations',
    );
    return result ?? false;
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    await methodChannel.invokeMethod<void>('requestIgnoreBatteryOptimizations');
  }

  Future<bool> setLauncherIcon(
    bool useDarkIcon, {
    String style = 'official',
  }) async {
    final result = await methodChannel.invokeMethod<bool>('setLauncherIcon', {
      'useDarkIcon': useDarkIcon,
      'style': style,
    });
    return result ?? false;
  }

  Future<bool> syncCustomShortcut(Uint8List? bytes, {bool pin = false}) async {
    return await methodChannel.invokeMethod<bool>('syncCustomShortcut', {
          'bytes': bytes,
          'pin': pin,
        }) ??
        false;
  }

  Future<Map<String, dynamic>> getLauncherIcon() async {
    return await methodChannel.invokeMapMethod<String, dynamic>(
          'getLauncherIcon',
        ) ??
        <String, dynamic>{};
  }

  /// 把当前界面主题的明暗同步给原生层，用于通知栏大图标。
  ///
  /// 和 [setLauncherIcon] 分开：桌面启动图标有独立的手动开关，而通知栏里的
  /// 图标应该跟着用户此刻看到的界面走，两者不该互相牵连。
  Future<bool> setNotificationDarkIcon(bool isDark) async {
    final result = await methodChannel.invokeMethod<bool>(
      'setNotificationDarkIcon',
      {'isDark': isDark},
    );
    return result ?? false;
  }

  Future<bool> isAndroidTV() async {
    final result = await methodChannel.invokeMethod<bool>('isAndroidTV');
    return result ?? false;
  }
}

final app = App();
