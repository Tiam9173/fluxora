import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/mesh_status.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

const _connectionSnapshotIsolateThresholdCharacters = 512 * 1024;

List<TrackerInfo> _decodeConnectionsSnapshot(String content) {
  final connectionsData = json.decode(content) as Map;
  if (!connectionsData.containsKey('connections')) {
    throw const FormatException('Missing connections snapshot');
  }
  final connectionsRaw = connectionsData['connections'] as List? ?? [];
  return connectionsRaw
      .map((item) => TrackerInfo.fromJson(item as Map<String, Object?>))
      .toList(growable: false);
}

int _countConnectionsSnapshot(String content) {
  final snapshot = json.decode(content) as Map;
  return (snapshot['connections'] as List?)?.length ?? 0;
}

/// item 6 — map one Go-side `logEntry` to a Fluxora [Log].
///
/// The Go bridge stamps every history entry with `time` (ms since epoch),
/// because mihomo's own `log.Event` carries no timestamp. `Log.fromJson` cannot
/// be used here: its `dateTime` converter ignores the input and returns
/// "now" (`_logDateTime` in models/common.dart), which would make the whole
/// history look like it just happened. Top-level so `Isolate.run` can capture
/// it.
Log _logFromHistoryEntry(Map<String, Object?> entry) {
  final timeMs = entry['time'] ?? entry['Time'];
  final dateTime = timeMs is int
      ? DateTime.fromMillisecondsSinceEpoch(timeMs).showFull
      : DateTime.now().showFull;
  return Log(
    logLevel: _logLevelFromName(entry['LogLevel']),
    payload: entry['Payload']?.toString() ?? '',
    dateTime: dateTime,
  );
}

LogLevel _logLevelFromName(Object? raw) => switch (raw) {
  'debug' || 'DEBUG' => LogLevel.debug,
  'info' || 'INFO' => LogLevel.info,
  'warning' || 'WARNING' => LogLevel.warning,
  'error' || 'ERROR' => LogLevel.error,
  'silent' || 'SILENT' => LogLevel.silent,
  _ => LogLevel.error,
};

/// item 6 ⑤ — fire-and-forget wrapper for core calls whose result nobody
/// awaits (ported from upstream v1.19.4 "Improve core stability").
///
/// The core answers FFI calls with a rejected future when it is stopped, torn
/// down, or not up yet — which is exactly when the UI fires these ("clear
/// logs" right after stopping the VPN, a connection closing during a core
/// restart). An un-awaited rejection surfaces as an uncaught async error, so
/// the failure is logged and swallowed here instead: the caller asked for a
/// best-effort action, not a result.
void clashCoreForget(FutureOr<Object?> request, String name) {
  Future.value(request).then<void>(
    (_) {},
    onError: (Object e) => commonPrint.log('$name ignored: $e'),
  );
}

class ClashCore {
  static ClashCore? _instance;
  late ClashHandlerInterface clashInterface;
  // Only one local Mesh can be active. Invalidate pending keychain reads
  // before stop reaches the transport, even when the Core restarts quickly.
  int _meshActivation = 0;

  ClashCore._internal() {
    if (system.isAndroid) {
      clashInterface = clashLib!;
    } else {
      clashInterface = clashService!;
    }
  }

  factory ClashCore() {
    _instance ??= ClashCore._internal();
    return _instance!;
  }

  Future<bool> preload() {
    return clashInterface.preload();
  }

  static Future<void> initGeo() async {
    final homePath = await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    if (!await homeDir.exists()) {
      await homeDir.create(recursive: true);
    }
    const geoFileNameList = [mmdbFileName, geoSiteFileName, asnFileName];
    try {
      for (final geoFileName in geoFileNameList) {
        final geoFile = File(join(homePath, geoFileName));
        if (await geoFile.exists()) continue;
        final data = await rootBundle.load('assets/data/$geoFileName');
        await geoFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      }
    } catch (e) {
      exit(0);
    }
  }

  Future<bool> init() async {
    await initGeo();
    if (globalState.config.appSetting.openLogs) {
      clashCore.startLog();
    } else {
      clashCore.stopLog();
    }
    final homeDirPath = await appPath.homeDirPath;
    return await clashInterface.init(
      InitParams(homeDir: homeDirPath, version: globalState.appState.version),
    );
  }

  Future<bool> setState(CoreState state) async {
    return await clashInterface.setState(state);
  }

  Future<void> shutdown() async {
    _meshActivation++;
    if (!await clashInterface.shutdown()) {
      throw StateError('Core did not acknowledge shutdown');
    }
  }

  FutureOr<bool> get isInit => clashInterface.isInit;

  bool get hasLiveProcess => clashInterface.hasLiveProcess;

  FutureOr<String> validateConfig(String data, {String? ageSecretKey}) {
    return clashInterface.validateConfig(data, ageSecretKey: ageSecretKey);
  }

  FutureOr<String> decryptAgeConfig(String data, String ageSecretKey) {
    return clashInterface.decryptAgeConfig(data, ageSecretKey);
  }

  Future<String> updateConfig(
    UpdateParams updateParams, {
    String? externalController,
  }) async {
    return await clashInterface.updateConfig(
      updateParams,
      externalController: externalController,
    );
  }

  Future<String> setupConfig(SetupParams setupParams) async {
    return await clashInterface.setupConfig(setupParams);
  }

  Future<void> refreshProfileTransport() async {
    if (clashInterface case final ClashLib bridge) {
      await bridge.refreshIpc().timeout(const Duration(seconds: 8));
    }
  }

  Future<List<Group>> getProxiesGroups({
    List<ExternalProvider>? preloadedProviders,
  }) async {
    final proxies = await clashInterface.getProxies();
    if (proxies.isEmpty) return [];

    final providers = preloadedProviders ?? await getExternalProviders();

    return Isolate.run<List<Group>>(() {
      final allProxies = Map<String, dynamic>.from(proxies);
      for (final provider in providers) {
        if (provider.proxies != null) {
          for (final proxy in provider.proxies!) {
            if (proxy is Map) {
              final proxyMap = Map<String, dynamic>.from(proxy);
              final name = proxyMap['name'];
              if (name != null) {
                allProxies[name] = proxyMap;
                final suffix = '[${provider.name}]';
                if (!name.endsWith(suffix)) {
                  allProxies['$name$suffix'] = proxyMap;
                }
              }
            }
          }
        }
      }

      final globalProxy = allProxies[UsedProxy.GLOBAL.name];
      if (globalProxy == null) return [];

      final allList = globalProxy['all'] as List?;
      if (allList == null) return [];

      final groupNames = orderedProxyGroupNames(allProxies);
      final groupsRaw = groupNames
          .map((groupName) {
            final proxyData = allProxies[groupName] as Map?;
            if (proxyData == null) return null;
            final group = Map<String, dynamic>.from(
              proxyData.cast<String, dynamic>(),
            );
            group['all'] = ((group['all'] ?? []) as List)
                .map((name) {
                  final p = allProxies[name];
                  return p is Map ? Map<String, dynamic>.from(p) : null;
                })
                .whereType<Map<String, dynamic>>()
                .toList();
            return group;
          })
          .whereType<Map<String, dynamic>>()
          .toList();
      return groupsRaw.map((e) => Group.fromJson(e)).toList();
    });
  }

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    final error = await clashInterface.changeProxy(changeProxyParams);
    if (error.isNotEmpty) throw StateError(error);
    return error;
  }

  Future<({String? now, String? fixed})?> readProxySelection(
    String group,
  ) async {
    final proxy = (await clashInterface.getProxies())[group];
    if (proxy is! Map) return null;
    return (now: proxy['now'] as String?, fixed: proxy['fixed'] as String?);
  }

  Future<Mode> getMode() async {
    final modeStr = await clashInterface.getMode();
    return Mode.values.firstWhere(
      (m) => m.name == modeStr.toLowerCase(),
      orElse: () => Mode.rule,
    );
  }

  Future<List<TrackerInfo>> getConnections({bool throwOnError = false}) async {
    final res = await clashInterface.getConnections();
    if (res.isEmpty) {
      if (throwOnError) throw const FormatException('Empty connections reply');
      return [];
    }
    try {
      if (res.length >= _connectionSnapshotIsolateThresholdCharacters) {
        return await Isolate.run(() => _decodeConnectionsSnapshot(res));
      }
      return _decodeConnectionsSnapshot(res);
    } catch (e) {
      // A malformed reply can contain private destinations; do not log it.
      commonPrint.log('Failed to parse connections');
      if (throwOnError) rethrow;
      return [];
    }
  }

  Future<int> getConnectionCount() async {
    final response = await clashInterface.getConnectionCount();
    if (response is int) return response;
    if (response is num) return response.toInt();
    if (response is! String) {
      throw const FormatException('Invalid connection count reply');
    }
    if (response.isEmpty) return 0;
    if (response.length >= _connectionSnapshotIsolateThresholdCharacters) {
      return Isolate.run(() => _countConnectionsSnapshot(response));
    }
    return _countConnectionsSnapshot(response);
  }

  void closeConnection(String id) {
    clashCoreForget(clashInterface.closeConnection(id), 'closeConnection');
  }

  Future<void> closeConnections() async {
    await clashInterface.closeConnections();
  }

  void resetConnections() {
    clashCoreForget(clashInterface.resetConnections(), 'resetConnections');
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString = await clashInterface
        .getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<ExternalProvider>>(() {
        final externalProviders =
            (json.decode(externalProvidersRawString) as List<dynamic>)
                .map((item) => ExternalProvider.fromJson(item))
                .toList();
        return externalProviders;
      });
    } catch (e) {
      commonPrint.log('Failed to parse external providers: $e');
      return [];
    }
  }

  Future<ExternalProvider?> getExternalProvider(
    String externalProviderName,
  ) async {
    final externalProvidersRawString = await clashInterface.getExternalProvider(
      externalProviderName,
    );
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    try {
      return ExternalProvider.fromJson(json.decode(externalProvidersRawString));
    } catch (e) {
      commonPrint.log('Failed to parse external provider: $e');
      return null;
    }
  }

  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return clashInterface.updateGeoData(params);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return clashInterface.sideLoadExternalProvider(
      providerName: providerName,
      data: data,
    );
  }

  Future<String> updateExternalProvider({required String providerName}) async {
    return clashInterface.updateExternalProvider(providerName);
  }

  Future<String> parseExternalProviderContent(String providerName) {
    return clashInterface.parseExternalProviderContent(providerName);
  }

  /// Reuse the active configuration's profile-specific HTTP cache.
  static Future<List<Map<String, dynamic>>> readProfileProviderNodes(
    Map definition,
    String? profileId, {
    bool preferCache = false,
  }) async {
    final provider = Map<String, dynamic>.from(definition);
    if (profileId != null &&
        provider['type'] == 'http' &&
        provider['url'] is String) {
      provider['path'] = await appPath.getProvidersFilePath(
        profileId,
        'proxies',
        provider['url'],
      );
    }
    return readProviderNodes(provider, preferCache: preferCache);
  }

  // The headless service owns its FFI handler and has no UI bridge to construct.
  static Future<List<Map<String, dynamic>>> readProviderNodes(
    Map definition, {
    bool preferCache = false,
  }) async {
    final data = jsonEncode(
      preferCache
          ? {'definition': definition, 'prefer-cache': true}
          : definition,
    );
    final Result result;
    if (clashLibHandler case final handler?) {
      final raw = await handler.invokeAction(
        jsonEncode(
          Action(
            id: 'provider-nodes-${utils.id}',
            method: ActionMethod.readProviderNodes,
            data: data,
          ),
        ),
        timeout: const Duration(seconds: 22),
      );
      result = ActionResult.fromJson(jsonDecode(raw)).toResult;
    } else {
      result = await clashCore.clashInterface.invoke<Result>(
        method: ActionMethod.readProviderNodes,
        data: data,
        timeout: const Duration(seconds: 22),
        onTimeout: () => throw TimeoutException('Provider node read timed out'),
      );
    }
    if (!result.isSuccess) throw StateError(result.message);
    return (result.data as List)
        .whereType<Map>()
        .map((node) => Map<String, dynamic>.from(node))
        .toList();
  }

  Future<bool> startListener() => clashInterface.startListener();

  Future<Map<String, dynamic>> probeWarp({
    String? name,
    Map<String, dynamic>? proxy,
    bool probeOnly = false,
  }) async {
    final data = await clashInterface.invoke<String>(
      method: ActionMethod.probeWarp,
      data: jsonEncode({'name': name, 'proxy': proxy, 'probeOnly': probeOnly}),
      timeout: Duration(seconds: probeOnly ? 8 : 18),
      onTimeout: () => throw TimeoutException('WARP probe timed out'),
    );
    if (data.isEmpty) throw StateError('WARP probe unavailable');
    final result = jsonDecode(data) as Map<String, dynamic>;
    if (result['error'] case final String error when error.isNotEmpty) {
      throw StateError(error);
    }
    return result;
  }

  Future<void> stopListener() async {
    _meshActivation++;
    if (!await clashInterface.stopListener()) {
      throw StateError('Core did not acknowledge listener shutdown');
    }
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final data = await clashInterface.asyncTestDelay(url, proxyName);
    if (data.isEmpty) {
      throw Exception('Empty delay response');
    }
    try {
      return Delay.fromJson(json.decode(data));
    } catch (e) {
      commonPrint.log('Failed to parse delay: $e');
      rethrow;
    }
  }

  Future<List<Delay>> getDelays(
    List<({String name, String url, String? groupName})> targets, {
    required int concurrency,
    String? batchId,
  }) async {
    if (targets.isEmpty) return const [];

    final effectiveConcurrency = concurrency
        .clamp(1, maxConcurrentDelayTests)
        .toInt();
    final configuredTimeout = globalState.config.healthCheckTimeout;
    final probeTimeout = Duration(
      milliseconds: configuredTimeout > delayTestTimeout.inMilliseconds
          ? configuredTimeout
          : delayTestTimeout.inMilliseconds,
    );
    final rounds = (targets.length / effectiveConcurrency).ceil();
    final response = await clashInterface.asyncTestDelays(
      json.encode({
        'batchId': ?batchId,
        'targets': [
          for (final target in targets)
            {
              'name': target.name,
              'url': target.url,
              'group-name': target.groupName ?? '',
            },
        ],
        'timeout': probeTimeout.inMilliseconds,
        'concurrency': effectiveConcurrency,
      }),
      (probeTimeout + const Duration(seconds: 2)) * rounds +
          const Duration(seconds: 10),
    );
    if (response.isEmpty) return const [];
    final decoded = json.decode(response);
    if (decoded is! List || decoded.length != targets.length) return const [];
    final results = <Delay>[];
    for (var index = 0; index < decoded.length; index++) {
      final result = Delay.fromJson(decoded[index] as Map<String, dynamic>);
      final target = targets[index];
      if (result.name != target.name ||
          (target.url.isNotEmpty && result.url != target.url) ||
          result.value == null ||
          result.value == 0) {
        return const [];
      }
      results.add(result);
    }
    return results;
  }

  bool get canProbeHop => switch (clashInterface) {
    ClashLib bridge => bridge.sendPort != null,
    ClashService bridge => bridge.hasLiveProcess && bridge.hasReadyTransport,
    _ => hasLiveProcess,
  };

  Future<int?> getHopDelay(
    String url,
    String name,
    String provider, {
    required bool Function() isCurrent,
  }) async {
    if (!canProbeHop) return null;
    final bridge = clashInterface;
    final raw = await bridge.asyncTestHopDelay(
      url,
      name,
      provider,
      isCurrent: () =>
          identical(bridge, clashInterface) && canProbeHop && isCurrent(),
    );
    if (raw.isEmpty) return null;
    final delay = Delay.fromJson(jsonDecode(raw));
    if (delay.name != name || delay.url != url) return null;
    final value = delay.value;
    if (value == 65535 || delay.timedOut == true) return -1;
    return value != null && value > 0 ? value : null;
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
  }) async {
    final profilePath = await appPath.getProfilePath(id);
    final res = await clashInterface.getConfig(
      profilePath,
      ageSecretKey: ageSecretKey,
    );
    if (res.isSuccess) {
      final data = res.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return <String, dynamic>{};
    } else {
      throw res.message;
    }
  }

  Future<Traffic> getTraffic() async {
    final trafficString = await clashInterface.getTraffic();
    if (trafficString.isEmpty) {
      return Traffic();
    }
    try {
      return Traffic.fromMap(json.decode(trafficString));
    } catch (e) {
      commonPrint.log('Failed to parse traffic: $e');
      return Traffic();
    }
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await clashInterface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(ip: ip, countryCode: countryCode);
  }

  /// Consecutive empty reads, used to log the failure once instead of every
  /// second. A traffic counter that never moves is otherwise indistinguishable
  /// from a UI bug: the panel just shows 0.00 forever.
  static int _emptyTrafficReads = 0;
  static bool _loggedNonZeroTraffic = false;

  Future<Traffic> getTotalTraffic() async {
    final totalTrafficString = await clashInterface.getTotalTraffic();
    if (totalTrafficString.isEmpty) {
      _emptyTrafficReads++;
      if (_emptyTrafficReads == 1 || _emptyTrafficReads % 60 == 0) {
        commonPrint.log(
          'getTotalTraffic: core returned an empty string '
          '($_emptyTrafficReads consecutive reads) — the counter is not '
          'reaching the UI',
        );
      }
      return Traffic();
    }
    _emptyTrafficReads = 0;
    try {
      final decoded = json.decode(totalTrafficString);
      final traffic = Traffic.fromMap(decoded);
      try {
        trafficSessionCounter.value = decoded['historySession'] is Map
            ? TrafficBytes.fromJson(
                Map<String, dynamic>.from(decoded['historySession']),
              )
            : null;
      } on FormatException {
        trafficSessionCounter.value = null;
      }
      if (!_loggedNonZeroTraffic &&
          (traffic.up.value > 0 || traffic.down.value > 0)) {
        _loggedNonZeroTraffic = true;
        commonPrint.log(
          'getTotalTraffic: first non-zero reading $totalTrafficString',
        );
      }
      return traffic;
    } catch (e) {
      commonPrint.log('Failed to parse total traffic: $e');
      return Traffic();
    }
  }

  Future<int> getMemory() async {
    final value = await clashInterface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  Future<CoreStatus?> getCoreStatus() async {
    final value = await clashInterface.getCoreStatus();
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return CoreStatus.fromJson(Map<String, dynamic>.from(decoded));
  }

  void resetTraffic() {
    clashInterface.resetTraffic();
  }

  void startLog() {
    clashInterface.startLog();
  }

  void stopLog() {
    clashInterface.stopLog();
  }

  /// item 6 — the buffered log history, so a page opened after the fact can
  /// catch up on what the core already said.
  ///
  /// Decoded inside `Isolate.run` because a long history turns into a large
  /// JSON blob and this runs on the UI isolate's caller. Any failure degrades to
  /// an empty list rather than throwing — the log page must keep working.
  Future<List<Log>> getLogs() async {
    final res = await clashInterface.getLogs();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<Log>>(() {
        final logsRaw = json.decode(res) as List? ?? [];
        return logsRaw
            .map((e) => _logFromHistoryEntry(e as Map<String, Object?>))
            .toList();
      });
    } catch (e) {
      commonPrint.log('Failed to parse logs: $e');
      return [];
    }
  }

  void clearLogs() {
    clashCoreForget(clashInterface.clearLogs(), 'clearLogs');
  }

  /// Read the running service's last frame without starting a core on open.
  Future<SpeedTestProgress> speedTestStatus() async {
    if (!clashInterface.hasLiveProcess) return const SpeedTestProgress();
    final raw = await speedTestStatusRaw();
    return SpeedTestProgress.fromJson(jsonDecode(raw));
  }

  Future<MeshStatus> meshControl(
    String op, {
    String id = '',
    String revision = '',
  }) async {
    if (op == 'cancel' || op == 'logout') _meshActivation++;
    if (!hasLiveProcess) {
      return MeshStatus(
        id: id,
        error: op == 'status' || op == 'capabilities' ? '' : 'serviceStopped',
      );
    }
    final logoutRef = op == 'logout'
        ? meshManager.nodes.where((n) => n.id == id).firstOrNull?.credentialRef
        : null;
    Map<String, String> activation = const {};
    if (op == 'start' || op == 'login') {
      final attempt = ++_meshActivation;
      try {
        activation = await meshManager.activation(id);
      } on MeshCredentialException {
        return MeshStatus(id: id, error: 'credential', state: 'failed');
      }
      if (attempt != _meshActivation) {
        return MeshStatus(id: id, error: 'cancelled');
      }
      if (!hasLiveProcess) return MeshStatus(id: id, error: 'serviceStopped');
    }
    final raw = await clashInterface.invoke<String>(
      method: ActionMethod.meshControl,
      data: jsonEncode({
        'op': op,
        'id': id,
        'revision': revision,
        ...activation,
      }),
      timeout: Duration(seconds: op == 'status' ? 4 : 36),
      onTimeout: () => throw TimeoutException('mesh timeout'),
    );
    final status = MeshStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    if (logoutRef != null &&
        status.error.isEmpty &&
        status.id == id &&
        status.revision == revision) {
      try {
        await meshManager.retireAuthKey(id, logoutRef);
      } catch (_) {
        return MeshStatus(id: id, error: 'credential', state: 'failed');
      }
    }
    return status;
  }

  Future<String> speedTestStatusRaw() {
    return clashInterface.invoke<String>(
      method: ActionMethod.speedTestStatus,
      data: '',
      timeout: const Duration(seconds: 3),
      onTimeout: () => throw TimeoutException('Speed test status timed out'),
    );
  }

  Future<void> speedTest({String outbound = ''}) async {
    if (!clashInterface.hasLiveProcess) {
      throw StateError('Start the service before running a speed test');
    }
    final result = await clashInterface.invoke<String>(
      method: ActionMethod.speedTest,
      data: jsonEncode({'outbound': outbound}),
      timeout: const Duration(seconds: 5),
      onTimeout: () => throw TimeoutException('Speed test did not start'),
    );
    if (result != 'started' && result != 'busy') {
      throw StateError(result.isEmpty ? 'Speed test unavailable' : result);
    }
  }

  Future<void> requestGc({bool forceFreeOSMemory = false}) async {
    await clashInterface.forceGc(forceFreeOSMemory: forceFreeOSMemory);
  }

  Future<void> flushFakeIP() async {
    await clashInterface.flushFakeIP();
  }

  Future<void> flushDnsCache() async {
    await clashInterface.flushDnsCache();
  }

  Future<Map<String, String>> generateAgeKeyPair() {
    return clashInterface.generateAgeKeyPair();
  }

  Future<Result<String>> convertAgeSecretKeyToPublicKey(String secretKey) {
    return clashInterface.convertAgeSecretKeyToPublicKey(secretKey);
  }

  Future<void> destroy() async {
    _meshActivation++;
    await clashInterface.destroy();
  }
}

final clashCore = ClashCore();
