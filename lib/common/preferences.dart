import 'dart:async';
import 'dart:convert';

import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';

import 'constant.dart';
import 'system.dart';

import 'print.dart';

class Preferences {
  static const restartCoreKeepsServiceKey = 'restart_core_keeps_service';
  static Preferences? _instance;
  final _saveConfigLock = Lock();
  String? _lastSavedConfig;
  Completer<SharedPreferences?> sharedPreferencesCompleter = Completer();

  Future<bool> get isInit async =>
      await sharedPreferencesCompleter.future != null;

  Preferences._internal() {
    SharedPreferences.getInstance()
        .then((value) => sharedPreferencesCompleter.complete(value))
        .onError((_, _) => sharedPreferencesCompleter.complete(null));
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<ClashConfig?> getClashConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    final clashConfigString = preferences?.getString(clashConfigKey);
    if (clashConfigString == null) return null;
    try {
      final clashConfigMap = json.decode(clashConfigString);
      return _normalizeLegacyDefaults(ClashConfig.fromJson(clashConfigMap));
    } catch (e) {
      commonPrint.log(
        'Failed to parse clash config from preferences: ${e.runtimeType}',
      );
      return null;
    }
  }

  /// 老版本的默认值把 `*` 放进了 fake-ip 黑名单。
  ///
  /// 配合 `fake-ip-filter-mode: blacklist`，那条通配符会把**所有**域名排除在
  /// fake-ip 之外，fake-ip 等于没开：每个域名都要先做一次真实 DNS 才建连。
  /// 访问境外站点时，这一步既慢又容易被污染。
  ///
  /// 读取时摘掉它，其余例外（局域网、国内站点、NTP）保持原样——那几条是
  /// fake-ip 真正会出问题的地方，必须留着。
  /// 修正老版本的默认值。
  ///
  /// 两处都是"配了就等于没配"的坑：
  ///
  /// 1. `fake-ip-filter` 首项曾是 `*`。配合 `blacklist` 模式，它把**所有**域名
  ///    排除在 fake-ip 之外，fake-ip 等于没开——每个域名都要先做一次真实 DNS
  ///    才建连，访问境外站点时既慢又容易被污染。
  /// 2. `nameserver` 曾是 `1.1.1.1`（明文 UDP）。国内访问它常被绕远或污染，
  ///    一次解析可能 200ms 以上。换成国内解析，通常 20–50ms。
  ///
  /// 只改"正好等于旧默认值"的配置，用户自己改过的一律不动。
  ClashConfig _normalizeLegacyDefaults(ClashConfig config) {
    var result = config;
    final dns = result.dns;
    if (dns.configurationVersion >= 1) return result;

    if (dns.fakeIpFilterMode == FilterMode.blacklist &&
        dns.fakeIpFilter.contains('*')) {
      result = result.copyWith(
        dns: result.dns.copyWith(
          fakeIpFilter: result.dns.fakeIpFilter.where((e) => e != '*').toList(),
        ),
      );
    }

    final isLegacyNameserver =
        result.dns.nameserver.length == 1 &&
        result.dns.nameserver.first == '1.1.1.1';
    if (isLegacyNameserver) {
      result = result.copyWith(
        dns: result.dns.copyWith(
          nameserver: const ['223.5.5.5', '119.29.29.29'],
        ),
      );
    }

    final currentDns = result.dns;
    if (listEquals(currentDns.nameserver, const [
      '223.5.5.5',
      '119.29.29.29',
    ])) {
      result = result.copyWith(
        dns: result.dns.copyWith(
          nameserver: const [
            'https://dns.alidns.com/dns-query',
            'https://doh.pub/dns-query',
          ],
        ),
      );
    }

    final policy = Map<String, dynamic>.from(result.dns.nameserverPolicy);
    var policyChanged = false;
    if (policy['geosite:cn'] == '119.29.29.29') {
      policy['geosite:cn'] =
          'https://dns.alidns.com/dns-query,https://doh.pub/dns-query';
      policyChanged = true;
    }
    if (policy['*'] == 'system') {
      policy.remove('*');
      policyChanged = true;
    }
    if (policyChanged) {
      result = result.copyWith(
        dns: result.dns.copyWith(nameserverPolicy: policy),
      );
    }

    return result;
  }

  // Reads may persist compatibility migrations. Serialize them with user
  // writes so a migration of an older snapshot cannot undo a new selection.
  Future<Config?> getConfig() => _saveConfigLock.synchronized(_getConfig);

  Future<Config?> _getConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    final configString = preferences?.getString(configKey);
    if (configString == null) return null;
    try {
      final configMap = configString.length >= 128 * 1024
          ? await compute(jsonDecode, configString)
          : jsonDecode(configString);
      var config = Config.compatibleFromJson(configMap);

      final withAggregates = config.withAggregateProfiles();
      var configChanged = withAggregates != config;
      config = withAggregates;
      final normalizedPatch = _normalizeLegacyDefaults(config.patchClashConfig);
      if (normalizedPatch != config.patchClashConfig) {
        config = config.copyWith(patchClashConfig: normalizedPatch);
        configChanged = true;
      }

      if (preferences?.getBool('autoLaunch') != config.appSetting.autoLaunch) {
        await preferences?.setBool('autoLaunch', config.appSetting.autoLaunch);
      }

      // 静默启动一次性迁移：这个开关在 Android 上从未生效过（旧实现只管
      // 桌面窗口显隐），所以存量值没有任何用户意图可言。磁贴启动改成走
      // 透明中转 Activity 后它才真正起作用，按用户要求默认打开——只做
      // 一次，之后用户自己关掉就保持关闭。
      if (system.isAndroid &&
          preferences?.getBool('silentLaunchAndroidMigrated') != true) {
        await preferences?.setBool('silentLaunchAndroidMigrated', true);
        if (!config.appSetting.silentLaunch) {
          config = config.copyWith(
            appSetting: config.appSetting.copyWith(silentLaunch: true),
          );
          configChanged = true;
        }
      }

      if (configChanged) await _saveConfig(config);
      return config;
    } catch (e) {
      commonPrint.log(
        'Failed to parse config from preferences: ${e.runtimeType}',
      );
      return null;
    }
  }

  Future<bool> saveConfig(Config config) =>
      _saveConfigLock.synchronized(() => _saveConfig(config));

  Future<bool> _saveConfig(Config config) async {
    final preferences = await sharedPreferencesCompleter.future;
    if (preferences == null) return false;
    final encoded = await compute(jsonEncode, config);
    if (_lastSavedConfig == encoded &&
        preferences.getString(configKey) == encoded &&
        preferences.getBool('autoLaunch') == config.appSetting.autoLaunch) {
      return true;
    }
    final previousConfig = preferences.getString(configKey);
    if (previousConfig != null && previousConfig != encoded) {
      try {
        final decoded = previousConfig.length >= 128 * 1024
            ? await compute(jsonDecode, previousConfig)
            : jsonDecode(previousConfig);
        if (decoded is Map) {
          await ConfigHistoryStore.instance.recordBeforeChange(
            Config.compatibleFromJson(Map<String, Object?>.from(decoded)),
            config,
          );
        }
      } catch (error) {
        // History is a recovery aid; damaged or unavailable storage must not
        // prevent ordinary settings from being saved.
        commonPrint.log(
          'Unable to create configuration recovery point: ${error.runtimeType}',
        );
      }
    }
    // The plugin updates its memory cache even when persistence fails.
    _lastSavedConfig = null;
    final flagSaved = await preferences.setBool(
      'autoLaunch',
      config.appSetting.autoLaunch,
    );
    final configSaved = await preferences.setString(configKey, encoded);
    if (flagSaved && configSaved) _lastSavedConfig = encoded;
    return flagSaved && configSaved;
  }

  static const trustedPortalHostsKey = 'trustedPortalHosts';

  Future<bool> isPortalHostTrusted(String host) async {
    final normalized = host.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    final preferences = await sharedPreferencesCompleter.future;
    return preferences
            ?.getStringList(trustedPortalHostsKey)
            ?.contains(normalized) ??
        false;
  }

  Future<void> trustPortalHost(String host) async {
    final normalized = host.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final preferences = await sharedPreferencesCompleter.future;
    if (preferences == null) return;
    final hosts = List<String>.from(
      preferences.getStringList(trustedPortalHostsKey) ?? const [],
    );
    if (!hosts.contains(normalized)) {
      hosts.add(normalized);
      if (hosts.length > 50) {
        hosts.removeRange(0, hosts.length - 50);
      }
      await preferences.setStringList(trustedPortalHostsKey, hosts);
    }
  }

  @visibleForTesting
  static const pendingAutoDelayTestAtKey = 'pendingAutoDelayTestAt';

  /// Arms the auto-delay test for a headless service start. The UI isolate
  /// consumes it when it next becomes visible, where the result is observable.
  Future<void> markPendingAutoDelayTest() async {
    final preferences = await sharedPreferencesCompleter.future;
    await preferences?.setInt(
      pendingAutoDelayTestAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<bool> hasPendingAutoDelayTest() async {
    final preferences = await sharedPreferencesCompleter.future;
    return preferences?.getInt(pendingAutoDelayTestAtKey) != null;
  }

  /// Consumes the pending marker exactly once. A stale marker is discarded so
  /// opening the app long after a tile start does not trigger a surprise test.
  Future<bool> consumePendingAutoDelayTest({
    Duration maxAge = const Duration(minutes: 10),
    DateTime? now,
  }) async {
    final preferences = await sharedPreferencesCompleter.future;
    final at = preferences?.getInt(pendingAutoDelayTestAtKey);
    await preferences?.remove(pendingAutoDelayTestAtKey);
    if (at == null) return false;

    final age = (now ?? DateTime.now()).difference(
      DateTime.fromMillisecondsSinceEpoch(at),
    );
    return !age.isNegative && age <= maxAge;
  }

  Future<void> clearClashConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    preferences?.remove(clashConfigKey);
  }

  Future<void> clearPreferences() => _saveConfigLock.synchronized(() async {
    _lastSavedConfig = null;
    final sharedPreferencesIns = await sharedPreferencesCompleter.future;
    await sharedPreferencesIns?.clear();
  });
}

final preferences = Preferences();
