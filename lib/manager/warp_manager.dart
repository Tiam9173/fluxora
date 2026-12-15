import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/curve25519.dart';
import 'package:fluxora/common/localized_error.dart';
import 'package:fluxora/models/chain_proxy.dart' show updateInjectionGroups;
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

class WarpManager extends ChangeNotifier {
  static WarpManager? _instance;
  WarpConfig _config = const WarpConfig();
  bool _initialized = false;
  Future<void>? _initialization;
  bool _isApplying = false;
  bool get isApplying => _isApplying;
  WarpStatusReport? _latestReport;
  bool _isTesting = false;
  bool _isRegistering = false;
  Future<WarpStatusReport>? _statusCheck;
  Future<bool>? _registration;
  Future<WarpConfig>? _probeIdentity;
  Future<void> _endpointQueue = Future.value();
  Future<void> _configQueue = Future.value();
  int _configVersion = 0;
  int _enableRequest = 0;
  String Function()? _registrationError;
  String? get registrationError => _registrationError?.call();
  String Function()? _configError;
  String? get configError => _configError?.call();

  WarpManager._internal();

  factory WarpManager() {
    _instance ??= WarpManager._internal();
    return _instance!;
  }

  WarpConfig get config => _config;
  bool get isInitialized => _initialized;
  WarpStatusReport? get latestReport => _latestReport;
  bool get isTesting => _isTesting;
  bool get isRegistering => _isRegistering;

  /// P2.8-B: test-only seam so persistence tests never touch the real
  /// application data directory. Production never sets it.
  ///
  /// It overrides only the **path** — production always persists through the
  /// shared [AtomicConfigStorage]; there is no test-only save implementation.
  @visibleForTesting
  static String? configFilePathOverride;

  @visibleForTesting
  static Future<void> Function()? coreConfigReloadOverride;

  Future<String> _getConfigFilePath() async {
    final override = configFilePathOverride;
    if (override != null && override.isNotEmpty) return override;
    final homeDir = await appPath.homeDirPath;
    return p.join(homeDir, 'warp_config.json');
  }

  Future<void> init() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    try {
      final filePath = await _getConfigFilePath();
      // P2.8-B: read through the shared `AtomicConfigStorage`, so a crash
      // during a previous save recovers from `.bak` / an orphan `.tmp`.
      final jsonMap = await AtomicConfigStorage(filePath).load();
      if (jsonMap != null) {
        _config = WarpConfig.fromJson(jsonMap);
      } else {
        // First-time setup: automatically pre-generate keys. If the very first
        // write fails the keys stay in memory (the app still works) and the
        // failure is logged — there is no previous persisted state to protect.
        _config = WarpConfig.generateNew();
        try {
          await _saveConfig(_config.toJson());
        } catch (e) {
          commonPrint.log(
            'WarpManager: initial warp_config.json write failed: $e',
          );
        }
      }
    } catch (e) {
      commonPrint.log('WarpManager: Failed to load warp_config.json: $e');
      if (_config.privateKey.isEmpty) {
        _config = WarpConfig.generateNew();
      }
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  /// P2.8-B: persists [config] through the shared [AtomicConfigStorage]
  /// (tmp → validate → `.bak` → atomic rename), then **rethrows** on failure.
  ///
  /// Before P2.8-B this was a bare `File.writeAsString` inside a
  /// `catch → log` block, so a failed write still returned normally and the
  /// caller believed the change had landed. The failure is now logged **and**
  /// propagated, and the user is told the change did not take effect.
  Future<void> _saveConfig(Map<String, dynamic> config) async {
    try {
      final filePath = await _getConfigFilePath();
      await AtomicConfigStorage(filePath).save(config);
    } catch (e) {
      commonPrint.log('WarpManager: Failed to save config: $e');
      _configError = () => appLocalizations.domainConfigSaveFailed('WARP');
      // Best-effort user notice — it must NEVER mask the real failure.
      // `globalState.showNotifier` goes through `GlobalKey.currentContext`,
      // which itself throws when no widget binding is initialized (unit tests,
      // headless startup), so it is contained here rather than left to replace
      // the save error with a binding error.
      try {
        globalState.showNotifier(
          appLocalizations.domainConfigSaveFailed('WARP'),
        );
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> updateConfig(
    WarpConfig Function(WarpConfig current) updater, {
    bool reloadCore = true,
  }) {
    final result = _configQueue.then((_) async {
      _isApplying = true;
      notifyListeners();
      try {
        await _applyConfig(updater, reloadCore: reloadCore);
      } finally {
        _isApplying = false;
        notifyListeners();
      }
    });
    _configQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _reloadRuntimeConfig() async {
    if (coreConfigReloadOverride case final reload?) {
      await reload();
    } else {
      await globalState.appController.setupClashConfig(strict: true);
    }
  }

  Future<void> _applyConfig(
    WarpConfig Function(WarpConfig current) updater, {
    required bool reloadCore,
  }) async {
    final previous = _config;
    final updated = updater(previous);
    _configError = null;
    await _saveConfig(updated.toJson());
    // Runtime generation reads the candidate, but UI success waits for apply.
    _config = updated;
    _configVersion++;
    _latestReport = null;
    _configError = null;
    final profileChain = profileChainManager.getChain(
      globalState.config.currentProfileId ?? '',
    );
    final profileUsesWarp =
        !chainProxyManager.config.enable &&
        profileChain.hasActiveChains &&
        [profileChain.preProxy, profileChain.landingProxy].any(
          (node) =>
              node == ProfileChainConfig.warpEntry ||
              node == ProfileChainConfig.warpExit,
        );
    final applyRuntime =
        reloadCore &&
        (previous.enable || updated.enable || profileUsesWarp) &&
        clashCore.hasLiveProcess;
    try {
      if (applyRuntime) await _reloadRuntimeConfig();
    } catch (error, stack) {
      _config = previous;
      _configVersion++;
      _latestReport = null;
      try {
        await _saveConfig(previous.toJson());
        if (applyRuntime) await _reloadRuntimeConfig();
        _configError = () => appLocalizations.domainConfigRestored('WARP');
      } catch (_) {
        _configError = () =>
            appLocalizations.domainConfigRestoreIncomplete('WARP');
        notifyListeners();
        throw StateError(configError!);
      }
      notifyListeners();
      Error.throwWithStackTrace(error, stack);
    }
    notifyListeners();
  }

  Future<bool> setEnable(bool enable) async {
    final request = ++_enableRequest;
    if (enable && !_config.hasRegisteredIdentity) {
      if (!await registerCloudflareAccount()) return false;
      if (request != _enableRequest) return false;
    }
    await updateConfig((c) => c.copyWith(enable: enable));
    return true;
  }

  Future<void> setMode(WarpMode mode) async {
    await updateConfig((c) => c.copyWith(mode: mode));
  }

  Future<void> setCreateDedicatedGroup(bool value) =>
      updateConfig((c) => c.copyWith(createDedicatedGroup: value));

  Future<void> setInjectionGroups(String profileId, List<String>? groups) {
    final selected = groups?.toSet().toList(growable: false);
    return updateConfig(
      (c) => c.copyWith(
        injectionGroupsByProfile: updateInjectionGroups(
          c.injectionGroupsByProfile,
          profileId,
          selected,
        ),
      ),
    );
  }

  /// Replaces the custom routing rules used by [WarpMode.custom].
  ///
  /// The stored rules must be complete Clash rules
  /// (`DOMAIN-SUFFIX,example.com,🛡️ WARP 出口`). Blank lines are dropped here
  /// rather than at emit time: a stored blank line would otherwise count as a
  /// rule the user thinks exists.
  Future<void> setCustomRules(List<String> rules) async {
    final cleaned = rules
        .map((rule) => rule.trim())
        .where((rule) => rule.isNotEmpty)
        .toList();
    await updateConfig((c) => c.copyWith(customRules: cleaned));
  }

  Future<void> setDefaultDialer(String dialer) async {
    await updateConfig((c) => c.copyWith(defaultDialerProxy: dialer));
  }

  Future<void> setEndpoint(String server, int port) async {
    await updateConfig((c) => c.copyWith(server: server.trim(), port: port));
  }

  Future<void> setMtu(int mtu) async {
    await updateConfig((c) => c.copyWith(mtu: mtu));
  }

  Future<void> setLicenseKey(String licenseKey) async {
    await updateConfig((c) => c.copyWith(licenseKey: licenseKey.trim()));
  }

  Future<void> setRoutingMode(WarpRoutingMode routingMode) async {
    await updateConfig((c) => c.copyWith(routingMode: routingMode));
  }

  Future<void> setCleanIp(String cleanIp) async {
    await updateConfig((c) => c.copyWith(cleanIp: cleanIp.trim()));
  }

  Future<void> setPort(int port) async {
    await updateConfig((c) => c.copyWith(port: port));
  }

  Future<void> setNoise({
    String? count,
    String? mode,
    String? size,
    String? delay,
  }) async {
    await updateConfig(
      (c) => c.copyWith(
        noiseCount: count,
        noiseMode: mode,
        noiseSize: size,
        noiseDelay: delay,
      ),
    );
  }

  Future<void> resetConfig() async {
    // Reset routing without invalidating a registered key and its addresses.
    await updateConfig(
      (c) => WarpConfig(
        enable: c.enable,
        privateKey: c.privateKey,
        publicKey: c.publicKey,
        peerPublicKey: c.peerPublicKey,
        ip: c.ip,
        ipv6: c.ipv6,
        reserved: c.reserved,
        accountId: c.accountId,
        accountToken: c.accountToken,
        accountType: c.accountType,
        licenseKey: c.licenseKey,
        server: c.server,
        port: c.port,
      ),
    );
  }

  Future<bool> generateNewKeys() => registerCloudflareAccount(renewKeys: true);

  HttpClient _createHttpClient([int proxyPort = 0]) {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 12);

    if (proxyPort > 0) {
      client.findProxy = (uri) => 'PROXY 127.0.0.1:$proxyPort';
    }

    return client;
  }

  Future<int> _getEffectiveProxyPort() async {
    try {
      final isCoreRunning = clashCore.hasLiveProcess;
      if (isCoreRunning) {
        // The effective port, not the configured one: at cold start the
        // configured port may be taken and the core moves to a fallback, and
        // connecting to the configured port then fails with "connection
        // refused" even though the tunnel is fine.
        return globalState.appController.effectiveMixedPort;
      }
    } catch (_) {}
    return 0;
  }

  /// Deduplicate registrations; keep the previous identity until a full reply is validated.
  Future<bool> registerCloudflareAccount({
    String? license,
    bool renewKeys = false,
  }) => _registration ??= Future.microtask(
    () => _register(license, renewKeys),
  ).whenComplete(() => _registration = null);

  Future<Map<String, dynamic>> _accountRequest(
    HttpClient client,
    String method,
    Uri uri,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    return (() async {
      final request = method == 'POST'
          ? await client.postUrl(uri)
          : await client.putUrl(uri);
      request.followRedirects = false;
      request.headers.set('Content-Type', 'application/json; charset=UTF-8');
      request.headers.set('User-Agent', 'WARP for Android');
      request.headers.set('CF-Client-Version', 'a-6.35-4471');
      if (token != null) request.headers.set('Authorization', 'Bearer $token');
      request.write(jsonEncode(body));
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _WarpRegistrationHttpException(response.statusCode);
      }
      final bytes = <int>[];
      await for (final chunk in response) {
        if (bytes.length + chunk.length > 1024 * 1024) {
          throw const FormatException('WARP response too large');
        }
        bytes.addAll(chunk);
      }
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid WARP response');
      }
      return decoded;
    })().timeout(const Duration(seconds: 12));
  }

  Future<(WarpConfig, int)> _requestRegistration(WarpConfig identity) async {
    final proxyPort = await _getEffectiveProxyPort();
    final routes = [0, if (proxyPort > 0) proxyPort];
    Map<String, dynamic>? response;
    Object? failure;
    var usedPort = 0;
    for (final port in routes) {
      final client = _createHttpClient(port);
      try {
        response = await _accountRequest(
          client,
          'POST',
          Uri.parse('https://api.cloudflareclient.com/v0a4471/reg'),
          {
            'key': identity.publicKey,
            'install_id': '',
            'fcm_token': '',
            'tos': DateTime.now().toUtc().toIso8601String(),
            'model': 'PC',
            'serial_number': utils.id.toString(),
            'os_version': '',
            'key_type': 'curve25519',
            'tunnel_type': 'wireguard',
            'locale': 'en_US',
          },
        );
        usedPort = port;
        break;
      } catch (error) {
        failure = error;
      } finally {
        client.close(force: true);
      }
    }
    if (response == null) {
      throw failure ?? const HttpException('WARP registration unavailable');
    }
    return (identity.withRegistration(response), usedPort);
  }

  Future<bool> _register(String? license, bool renewKeys) async {
    _isRegistering = true;
    _registrationError = null;
    notifyListeners();
    try {
      final previous = _config;
      var identity = previous;
      if (renewKeys ||
          identity.privateKey.isEmpty ||
          identity.publicKey.isEmpty) {
        final pair = Curve25519.generateKeyPair();
        identity = identity.copyWith(
          privateKey: pair.privateKey,
          publicKey: pair.publicKey,
        );
      }
      final registration = await _requestRegistration(identity);
      identity = registration.$1;
      final usedPort = registration.$2;
      final lic = (license ?? _config.licenseKey).trim();
      if (lic.isNotEmpty) {
        final client = _createHttpClient(usedPort);
        try {
          final account = await _accountRequest(
            client,
            'PUT',
            Uri(
              scheme: 'https',
              host: 'api.cloudflareclient.com',
              pathSegments: ['v0a4471', 'reg', identity.accountId, 'account'],
            ),
            {'license': lic},
            token: identity.accountToken,
          );
          final details = account['result'] is Map
              ? account['result'] as Map
              : account;
          final type = details['account_type'];
          if (type is! String || type == 'free') {
            throw const FormatException('WARP license was not activated');
          }
          identity = identity.copyWith(accountType: type, licenseKey: lic);
        } finally {
          client.close(force: true);
        }
      }
      final registered = identity;
      await updateConfig(
        (c) => c.copyWith(
          privateKey: registered.privateKey,
          publicKey: registered.publicKey,
          accountId: registered.accountId,
          accountToken: registered.accountToken,
          accountType: registered.accountType,
          peerPublicKey: registered.peerPublicKey,
          reserved: registered.reserved,
          ip: registered.ip,
          ipv6: registered.ipv6,
          server: c.server == previous.server ? registered.server : c.server,
          port: c.port == previous.port ? registered.port : c.port,
          licenseKey: lic,
        ),
      );
      return true;
    } catch (error) {
      // Response bodies may contain account tokens; never put them in logs or UI.
      _registrationError = () => error is TimeoutException
          ? appLocalizations.domainWarpRegistrationTimeout
          : error is _WarpRegistrationHttpException
          ? appLocalizations.domainWarpRegistrationHttp(error.statusCode)
          : error is HttpException
          ? localizedOwnedError(error, appLocalizations) ?? error.message
          : error is FormatException
          ? appLocalizations.domainWarpRegistrationInvalid
          : appLocalizations.domainWarpApplyFailed;
      commonPrint.log('WarpManager: $registrationError');
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  /// Concurrent diagnostic triggers share one operation and one result.
  Future<WarpStatusReport> checkWarpStatus() =>
      _statusCheck ??= Future.microtask(
        _checkWarpStatus,
      ).whenComplete(() => _statusCheck = null);

  Future<WarpStatusReport> probeEndpoint(String server, int port) {
    // One WireGuard identity must not roam between simultaneous probe sockets.
    final result = _endpointQueue.then((_) => _probeEndpoint(server, port));
    _endpointQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<WarpConfig> _getProbeIdentity() =>
      _probeIdentity ??= _requestRegistration(WarpConfig.generateNew())
          .then((registration) => registration.$1)
          .catchError((Object error) {
            _probeIdentity = null;
            throw error;
          });

  Future<void> prepareEndpointScan() async {
    if (!clashCore.hasLiveProcess) {
      throw StateError(appLocalizations.domainWarpServiceRequired);
    }
    await _getProbeIdentity();
  }

  Future<WarpStatusReport> _probeEndpoint(String server, int port) async {
    final c = _config;
    if (!c.hasRegisteredIdentity) {
      return WarpStatusReport.failure(
        '',
        messageBuilder: () => appLocalizations.domainWarpNeedConfig,
      );
    }
    final hop =
        c.routingMode != WarpRoutingMode.warpOverProxy ||
            c.defaultDialerProxy == 'DIRECT'
        ? ''
        : c.defaultDialerProxy.isEmpty
        ? WarpConfig.warpHopGroupName
        : c.defaultDialerProxy;
    try {
      // A separate, memory-only identity keeps endpoint discovery from replacing
      // the live tunnel's peer session at Cloudflare.
      final identity = await _getProbeIdentity();
      final proxy = identity
          .copyWith(
            cleanIp: server,
            port: port,
            mtu: c.mtu,
            handshakeCompatibility: c.handshakeCompatibility,
          )
          .toMihomoProxyMap(hop);
      final data = await clashCore.probeWarp(proxy: proxy, probeOnly: true);
      return WarpStatusReport.fromTrace(
        traceText: data['trace'] as String,
        latencyMs: (data['latencyMs'] as num).toInt(),
        googleOk: false,
        googleDetail: '未测试',
      );
    } catch (_) {
      return WarpStatusReport.failure(
        '',
        messageBuilder: () => appLocalizations.domainWarpTunnelFailed,
      );
    }
  }

  Future<WarpStatusReport> _checkWarpStatus() async {
    final version = _configVersion;
    final config = _config;
    _isTesting = true;
    notifyListeners();
    final serviceReady = config.enable && clashCore.hasLiveProcess;
    try {
      if (!serviceReady) {
        throw StateError(appLocalizations.domainWarpStartFirst);
      }
      // Probe the named WARP outbound, regardless of the current group selection.
      final data = await clashCore.probeWarp(name: config.proxyName);
      final report = WarpStatusReport.fromTrace(
        traceText: data['trace'] as String,
        latencyMs: (data['latencyMs'] as num).toInt(),
        googleOk: data['googleOk'] == true,
        googleDetail: data['googleStatus'] as String? ?? '未测试',
      );
      if (version == _configVersion) _latestReport = report;
      return report;
    } catch (error) {
      final report = WarpStatusReport.failure(
        '',
        messageBuilder: () => !serviceReady
            ? appLocalizations.domainWarpStartFirst
            : appLocalizations.domainWarpCheckFailed(error.toString()),
      );
      if (version == _configVersion) _latestReport = report;
      return report;
    } finally {
      _isTesting = false;
      notifyListeners();
    }
  }

  /// Injects WARP configuration into runtime Clash config.
  /// Called in `state.dart` within `patchRawConfig`.
  void applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    String? profileId,
    Map<String, String> injectionLabels = const {},
    int protectedRuleCount = 0,
  }) {
    _config.applyToClashConfig(
      rawConfig,
      profileId: profileId,
      injectionLabels: injectionLabels,
      protectedRuleCount: protectedRuleCount,
    );
  }
}

class _WarpRegistrationHttpException extends HttpException {
  _WarpRegistrationHttpException(this.statusCode)
    : super('Cloudflare registration HTTP $statusCode');

  final int statusCode;
}

final warpManager = WarpManager();
