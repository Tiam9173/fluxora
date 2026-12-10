import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/services/runtime_config_patch.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

class ProfileChainConfig {
  static const warpEntry = 'fluxora:warp:entry';
  static const warpExit = 'fluxora:warp:exit';
  final String profileId;
  final bool enable;
  final String? preProxy; // 前置代理节点名称 (Pre-Proxy)
  final String? landingProxy; // 落地代理节点名称 (Landing Proxy)

  const ProfileChainConfig({
    required this.profileId,
    this.enable = true,
    this.preProxy,
    this.landingProxy,
  });

  bool get hasPreProxy => preProxy != null && preProxy!.trim().isNotEmpty;
  bool get hasLandingProxy =>
      landingProxy != null && landingProxy!.trim().isNotEmpty;
  bool get hasActiveChains => enable && (hasPreProxy || hasLandingProxy);

  ProfileChainConfig copyWith({
    String? profileId,
    bool? enable,
    String? preProxy,
    String? landingProxy,
    bool clearPreProxy = false,
    bool clearLandingProxy = false,
  }) {
    return ProfileChainConfig(
      profileId: profileId ?? this.profileId,
      enable: enable ?? this.enable,
      preProxy: clearPreProxy ? null : (preProxy ?? this.preProxy),
      landingProxy: clearLandingProxy
          ? null
          : (landingProxy ?? this.landingProxy),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profileId': profileId,
      'enable': enable,
      if (preProxy != null) 'preProxy': preProxy,
      if (landingProxy != null) 'landingProxy': landingProxy,
    };
  }

  factory ProfileChainConfig.fromJson(Map<String, dynamic> json) {
    return ProfileChainConfig(
      profileId: json['profileId']?.toString() ?? '',
      enable: json['enable'] != false,
      preProxy: json['preProxy']?.toString(),
      landingProxy: json['landingProxy']?.toString(),
    );
  }
}

class ProfileChainManager extends ChangeNotifier {
  static ProfileChainManager? _instance;
  Map<String, ProfileChainConfig> _chains = {};
  bool _initialized = false;
  Future<void>? _initialization;
  Future<void> _configQueue = Future<void>.value();
  String Function()? _configError;
  String? get configError => _configError?.call();

  ProfileChainManager._internal();

  factory ProfileChainManager() {
    _instance ??= ProfileChainManager._internal();
    return _instance!;
  }

  bool get isInitialized => _initialized;

  ProfileChainConfig getChain(String profileId) {
    return _chains[profileId] ?? ProfileChainConfig(profileId: profileId);
  }

  Map<String, dynamic> backupConfig() =>
      _chains.map((id, chain) => MapEntry(id, chain.toJson()));

  Future<void> restoreBackupConfig(
    Map<String, ProfileChainConfig> chains, {
    required bool merge,
  }) => _serializeConfig(() async {
    final next = merge ? {..._chains, ...chains} : chains;
    await _saveConfig(next);
    _chains = next;
    notifyListeners();
  });

  Future<void> _serializeConfig(Future<void> Function() operation) {
    final result = _configQueue.then((_) => operation());
    _configQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// P2.8-B: test-only seam so persistence tests never touch the real
  /// application data directory. Production never sets it.
  ///
  /// It overrides only the **path** — production always persists through the
  /// shared [AtomicConfigStorage]; there is no test-only save implementation.
  @visibleForTesting
  static String? configFilePathOverride;

  @visibleForTesting
  static bool? coreRunningOverride;

  @visibleForTesting
  static Future<void> Function()? coreConfigReloadOverride;

  Future<String> _getConfigFilePath() async {
    final override = configFilePathOverride;
    if (override != null && override.isNotEmpty) return override;
    final homeDir = await appPath.homeDirPath;
    return p.join(homeDir, 'profile_chains.json');
  }

  /// P2.8-B: persists [chains] through the shared [AtomicConfigStorage]
  /// (tmp → validate → `.bak` → atomic rename), then **rethrows** on failure.
  ///
  /// Before P2.8-B this was a bare `File.writeAsString` inside a
  /// `catch → log` block, so a failed write still returned normally and the
  /// caller believed the change had landed. The failure is now logged **and**
  /// propagated, and the user is told the change did not take effect.
  Future<void> _saveConfig(Map<String, ProfileChainConfig> chains) async {
    try {
      final filePath = await _getConfigFilePath();
      await AtomicConfigStorage(
        filePath,
      ).save(chains.map((k, v) => MapEntry(k, v.toJson())));
    } catch (e) {
      commonPrint.log('ProfileChainManager: Failed to save config: $e');
      // Best-effort user notice — it must NEVER mask the real failure.
      // `globalState.showNotifier` goes through `GlobalKey.currentContext`,
      // which itself throws when no widget binding is initialized (unit tests,
      // headless startup), so it is contained here rather than left to replace
      // the save error with a binding error.
      try {
        globalState.showNotifier(
          appLocalizations.domainConfigSaveFailed(appLocalizations.proxyChains),
        );
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> init() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    try {
      final filePath = await _getConfigFilePath();
      // P2.8-B: read through the shared `AtomicConfigStorage`, so a crash
      // during a previous save recovers from `.bak` / an orphan `.tmp` instead
      // of silently starting from an empty map.
      final jsonMap = await AtomicConfigStorage(filePath).load();
      if (jsonMap != null) {
        _chains = jsonMap.map(
          (k, v) => MapEntry(
            k,
            ProfileChainConfig.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
      }
    } catch (e) {
      commonPrint.log(
        'ProfileChainManager: Failed to load profile_chains.json: $e',
      );
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> updateChain(
    String profileId,
    ProfileChainConfig Function(ProfileChainConfig current) updater, {
    bool reloadCore = true,
    bool save = true,
  }) {
    // In-memory configuration generation is synchronous; persisted edits read
    // the latest state inside the queue so overlapping saves cannot lose a hop.
    if (!save && !reloadCore) {
      return _updateChain(profileId, updater, reloadCore: false, save: false);
    }
    return _serializeConfig(
      () =>
          _updateChain(profileId, updater, reloadCore: reloadCore, save: save),
    );
  }

  Future<void> _reloadRuntimeConfig() async {
    if (coreConfigReloadOverride case final reload?) {
      await reload();
    } else {
      await globalState.appController.setupClashConfig(strict: true);
    }
  }

  Future<void> _updateChain(
    String profileId,
    ProfileChainConfig Function(ProfileChainConfig current) updater, {
    required bool reloadCore,
    required bool save,
  }) async {
    _configError = null;
    final previous = _chains;
    final current = getChain(profileId);
    final updated = updater(current);
    final next = {..._chains, profileId: updated};
    if (save) {
      try {
        await _saveConfig(next);
      } catch (_) {
        _configError = () => appLocalizations.domainConfigSaveFailed(
          appLocalizations.proxyChains,
        );
        rethrow;
      }
    }
    // Config generation reads the candidate. Publish success after reload.
    _chains = next;
    final applyRuntime =
        reloadCore &&
        globalState.config.currentProfileId == profileId &&
        !chainProxyManager.config.enable &&
        (current.hasActiveChains || updated.hasActiveChains) &&
        (coreRunningOverride ?? clashCore.hasLiveProcess);
    try {
      if (applyRuntime) await _reloadRuntimeConfig();
    } catch (error, stack) {
      _chains = previous;
      try {
        if (save) await _saveConfig(previous);
        await _reloadRuntimeConfig();
        _configError = () =>
            appLocalizations.domainConfigRestored(appLocalizations.proxyChains);
      } catch (_) {
        _configError = () => appLocalizations.domainConfigRestoreIncomplete(
          appLocalizations.proxyChains,
        );
        notifyListeners();
        throw StateError(configError!);
      }
      notifyListeners();
      Error.throwWithStackTrace(error, stack);
    }
    notifyListeners();
  }

  /// Read-only draft validation for the editor, using the runtime injector.
  /// The patch copies nested maps; neither the source nor saved state changes.
  Map<String, dynamic> previewChain(
    Map<String, dynamic> source,
    ProfileChainConfig chain, {
    WarpConfig? warp,
    Map<String, String> selectedMap = const {},
  }) {
    final preview = Map<String, dynamic>.of(source);
    RuntimeConfigPatch().apply(
      preview,
      owner: 'profile-chain-preview',
      inject: chain.hasActiveChains
          ? (candidate) => _applyToClashConfig(
              candidate,
              chain,
              warp: warp,
              selectedMap: selectedMap,
            )
          : null,
    );
    return preview;
  }

  /// Injects pre-proxy and landing-proxy chain topology into the Clash configuration map at runtime.
  /// Called in `state.dart` within `patchRawConfig`.
  void applyToClashConfig(
    Map<String, dynamic> rawConfig,
    String profileId, {
    WarpConfig? warp,
    Map<String, String> selectedMap = const {},
    ChainPolicyAliases? policyAliases,
  }) {
    final chain = getChain(profileId);
    runtimeConfigPatch.apply(
      rawConfig,
      owner: 'profile-chain',
      inject: chain.hasActiveChains
          ? (candidate) => _applyToClashConfig(
              candidate,
              chain,
              warp: warp,
              selectedMap: selectedMap,
              policyAliases: policyAliases,
            )
          : null,
    );
  }

  void _applyToClashConfig(
    Map<String, dynamic> rawConfig,
    ProfileChainConfig chain, {
    WarpConfig? warp,
    Map<String, String> selectedMap = const {},
    ChainPolicyAliases? policyAliases,
  }) {
    if (!chain.hasActiveChains) return;

    final rawProxies = rawConfig['proxies'];
    if (rawProxies is! List || rawProxies.isEmpty) {
      throw FormatException(appLocalizations.domainProfileNoNodes);
    }

    final List<dynamic> proxiesList = List<dynamic>.from(rawProxies);
    rawConfig['proxies'] = proxiesList;
    var preProxy = chain.preProxy?.trim();
    var landingProxy = chain.landingProxy?.trim();
    final available = <String>{
      for (final proxy in proxiesList.whereType<Map>())
        if (proxy['name'] is String) proxy['name'] as String,
      for (final group
          in ((rawConfig['proxy-groups'] as List?) ?? const [])
              .whereType<Map>())
        if (group['name'] is String) group['name'] as String,
      ProfileChainConfig.warpEntry,
      ProfileChainConfig.warpExit,
    };
    for (final (label, node) in [
      (appLocalizations.profileChainPreRole, preProxy),
      (appLocalizations.profileChainLandingRole, landingProxy),
    ]) {
      if (node != null && node.isNotEmpty && !available.contains(node)) {
        throw FormatException(
          appLocalizations.domainProfileNodeMissing(node, label),
        );
      }
    }
    for (final slot in [
      ProfileChainConfig.warpEntry,
      ProfileChainConfig.warpExit,
    ]) {
      if (preProxy != slot && landingProxy != slot) continue;
      if (warp == null || warp.privateKey.trim().isEmpty) {
        throw FormatException(appLocalizations.profileChainWarpMissing);
      }
      final name = slot == ProfileChainConfig.warpEntry
          ? '🛡️ WARP 入口'
          : '🛡️ WARP 落地';
      if (proxiesList.any((p) => p is Map && p['name'] == name)) {
        throw FormatException(appLocalizations.domainNameCollision(name));
      }
      proxiesList.add(warp.toMihomoProxyMap('')..['name'] = name);
      if (preProxy == slot) preProxy = name;
      if (landingProxy == slot) landingProxy = name;
    }

    // 1. Apply Pre-Proxy (前置代理)
    // All original proxies in this subscription dial through preProxy
    if (chain.hasPreProxy && preProxy != null && preProxy.isNotEmpty) {
      final preProxyExists =
          proxiesList.any(
            (p) => p is Map && p['name']?.toString() == preProxy,
          ) ||
          ((rawConfig['proxy-groups'] as List?) ?? const []).any(
            (g) => g is Map && g['name'] == preProxy,
          );
      if (preProxyExists) {
        final upstream = proxyDependencyClosure(
          [preProxy],
          (rawConfig['proxy-groups'] as List?) ?? const [],
          proxiesList,
          (rawConfig['proxy-providers'] as Map?) ?? const {},
        );
        final preIsGroup = ((rawConfig['proxy-groups'] as List?) ?? const [])
            .any((g) => g is Map && g['name'] == preProxy);
        if (preIsGroup &&
            !proxiesList.whereType<Map>().any(
              (p) => !upstream.contains(p['name']),
            )) {
          throw FormatException(appLocalizations.domainEntryGroupCoversAll);
        }
        for (final item in proxiesList) {
          if (item is Map) {
            final pName = item['name']?.toString() ?? '';
            if (pName.isNotEmpty && !upstream.contains(pName)) {
              item['dialer-proxy'] = preProxy;
            }
          }
        }
      } else {
        throw FormatException(
          appLocalizations.domainEntryUnavailable(preProxy),
        );
      }
    }

    // 2. Apply Landing Proxy (落地代理)
    // Connect original proxies to landing proxy: Local -> Node -> LandingProxy -> Target
    if (chain.hasLandingProxy &&
        landingProxy != null &&
        landingProxy.isNotEmpty) {
      Map<String, dynamic>? landingTemplate;
      for (final item in proxiesList) {
        if (item is Map && item['name'] == landingProxy) {
          landingTemplate = Map<String, dynamic>.from(item);
          break;
        }
      }

      if (landingTemplate == null &&
          ((rawConfig['proxy-groups'] as List?) ?? const []).any(
            (g) => g is Map && g['name'] == landingProxy,
          )) {
        final originals = proxiesList
            .whereType<Map>()
            .map((p) => p['name'])
            .whereType<String>()
            .toList();
        final sourceGroups = List<dynamic>.from(
          (rawConfig['proxy-groups'] as List?) ?? const [],
        );
        final dependencies = proxyDependencyClosure(
          [landingProxy],
          sourceGroups,
          proxiesList,
          (rawConfig['proxy-providers'] as Map?) ?? const {},
        );
        final outputs = <String>[];
        final candidates = originals
            .where((name) => !dependencies.contains(name))
            .toList();
        var landingCount = originals.where(dependencies.contains).length;
        final providers = (rawConfig['proxy-providers'] as Map?) ?? const {};
        for (final group in sourceGroups.whereType<Map>().where(
          (g) => dependencies.contains(g['name']),
        )) {
          for (final name in (group['use'] as List?) ?? const []) {
            final provider = providers[name];
            if (provider is! Map || provider['payload'] is! List) {
              throw FormatException(
                appLocalizations.domainDynamicExitUnsupported,
              );
            }
            landingCount += (provider['payload'] as List).length;
          }
        }
        if (candidates.isEmpty) {
          throw FormatException(appLocalizations.domainExitGroupOverlaps);
        }
        if (candidates.length * landingCount > 10000) {
          throw FormatException(appLocalizations.domainTooManyChains);
        }
        for (final node in candidates) {
          outputs.add(
            chainProxyWithDialer(
              rawConfig,
              name: landingProxy,
              dialer: node,
              outputName: '$node ➜ $landingProxy',
              selectedMap: selectedMap,
              policyAliases: policyAliases,
            ),
          );
        }
        for (final group in sourceGroups.whereType<Map>()) {
          if (!dependencies.contains(group['name']) &&
              group['proxies'] is List) {
            group['proxies'] = [...outputs, ...group['proxies'] as List];
          }
        }
      }
      // If landing proxy exists as a node in the list
      if (landingTemplate != null) {
        final originalNodes = List<Map<String, dynamic>>.from(
          proxiesList
              .where((p) => p is Map && p['name'] != landingProxy)
              .map((p) => Map<String, dynamic>.from(p as Map)),
        );

        final List<String> chainedNodeNames = [];
        for (final node in originalNodes) {
          final nodeName = node['name']?.toString() ?? '';
          if (nodeName.isEmpty) continue;

          final chainedName = '$nodeName ➜ $landingProxy';
          if (available.contains(chainedName)) {
            throw FormatException(
              appLocalizations.domainNameCollision(chainedName),
            );
          }
          chainedNodeNames.add(chainedName);

          final chainedProxy = Map<String, dynamic>.from(landingTemplate);
          chainedProxy['name'] = chainedName;
          chainedProxy['dialer-proxy'] = nodeName;

          proxiesList.add(chainedProxy);
        }

        // Update proxy-groups to include or replace with chained nodes
        if (rawConfig['proxy-groups'] is List) {
          final groups = rawConfig['proxy-groups'] as List;
          final upstream = proxyDependencyClosure(
            chainedNodeNames,
            groups,
            proxiesList,
            (rawConfig['proxy-providers'] as Map?) ?? const {},
          );
          for (final group in groups) {
            if (group is Map &&
                group['proxies'] is List &&
                !upstream.contains(group['name'])) {
              final pList = List<dynamic>.from(group['proxies'] as List);
              for (final chainedName in chainedNodeNames) {
                if (!pList.contains(chainedName)) {
                  pList.insert(0, chainedName);
                }
              }
              group['proxies'] = pList;
            }
          }
        }
      }
    }
  }
}

final profileChainManager = ProfileChainManager();
