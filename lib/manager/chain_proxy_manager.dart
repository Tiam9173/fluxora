import 'package:fluxora/services/residential_ip_check_service.dart';
import 'package:fluxora/models/protocol_capability.dart';
import 'package:fluxora/models/chain_fallback_pool.dart';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:fluxora/models/chain_retry.dart';
import 'package:fluxora/models/chain_support_package.dart';
import 'package:fluxora/models/chain_telemetry.dart';
import 'package:fluxora/services/services.dart';
import 'package:fluxora/services/chain_support_package_service.dart';
import 'package:fluxora/services/chain_diagnostic_export_service.dart';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/foundation.dart';

import 'package:fluxora/services/chain_reliability_stats_persistence.dart';
import 'package:fluxora/services/network_fingerprint_provider.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/services/persistence_schema.dart';
import 'package:fluxora/models/chain_reliability_stats.dart';
import 'package:fluxora/models/latency_freshness.dart';
import 'package:fluxora/models/latency_state.dart';
import 'package:fluxora/services/chain_capability_probe_service.dart';
import 'package:fluxora/services/chain_capability_service.dart';

import 'dart:async';
import 'package:path/path.dart' as p;

// 这个类在 lib 内部被 providers / services 正常构造，不是仅供测试的
// 类型；类级 @visibleForTesting 是历史遗留，成员级的保留。
class ChainProxyManager extends ChangeNotifier {
  static Duration autoHealthCheckInterval = const Duration(minutes: 1);
  static const capabilityProbeTimeout = Duration(seconds: 10);
  static bool? coreRunningOverride;

  @visibleForTesting
  static Future<ChainProbeReport> Function(ChainProxyConfig)?
  chainProbeOverride;

  /// Test-only seam overriding the runtime config reload performed by
  /// [_reloadRuntimeConfig] for config transaction tests. Production never sets
  /// it; tests drive reload success or failure without a live Mihomo core.
  @visibleForTesting
  static Future<void> Function()? coreConfigReloadOverride;

  static ChainProxyManager? _instance;
  ChainProxyConfig _config = const ChainProxyConfig();
  Future<void> _configQueue = Future.value();
  String Function()? _configError;
  String? get configError => _configError?.call();
  bool _initialized = false;
  Future<void>? _initialization;
  bool _isApplying = false;
  bool get isApplying => _isApplying;
  final Map<String, int?> _delays = {};
  final Map<String, ProxyHealthReport> _healthReports = {};
  bool _isBatchHealthChecking = false;
  int _batchCheckCompleted = 0;
  int _batchCheckTotal = 0;
  int _stateVersion = 0;
  int _healthRevision = 0;
  int get healthRevision => _healthRevision;
  Future<void>? _delayBatch;
  final _delayRequests = <(ChainProxyConfig, String, String), Future<void>>{};

  ChainProxyManager._internal();

  factory ChainProxyManager() {
    _instance ??= ChainProxyManager._internal();
    return _instance!;
  }

  /// Test-only: drops the process-wide instance so a case can exercise [init]
  /// from a clean slate.
  ///
  /// `ChainProxyManager` is a singleton and `init()` is one-shot per instance
  /// (`if (_initialized) return;`), so without this a test file could only ever
  /// initialise once — which is why the whole `init()` path had no coverage.
  /// Never called from production code.
  @visibleForTesting
  static void resetInstanceForTest() {
    final instance = _instance;
    _instance = null;
    if (instance != null && !instance._disposed) {
      instance.dispose();
    }
  }

  /// Test-only in-memory configuration seam for controller branch tests.
  @visibleForTesting
  static void setConfigForTest(ChainProxyConfig config) {
    final instance = _instance;
    if (instance != null && !instance._disposed && !instance._isApplying) {
      instance._config = config;
    }
  }

  @visibleForTesting
  static void restoreLastProbeReportForTest(ChainProbeReport? report) {
    final instance = _instance;
    if (instance != null && !instance._disposed && !instance._isProbingChain) {
      instance._lastProbeReport = report;
    }
  }

  int get stateVersion => _stateVersion;
  ChainProxyConfig get config => _config;
  bool get isInitialized => _initialized;
  Map<String, int?> get delays => Map.unmodifiable(_delays);
  Map<String, ProxyHealthReport> get healthReports =>
      Map.unmodifiable(_healthReports);
  bool get isBatchHealthChecking => _isBatchHealthChecking;
  int get batchCheckCompleted => _batchCheckCompleted;
  int get batchCheckTotal => _batchCheckTotal;

  @override
  void notifyListeners() {
    // P0 hardening: `dispose()` can race any in-flight async work that calls
    // back into this notifier — a probe that resumes after teardown would
    // otherwise notify a disposed ChangeNotifier (which throws) from a
    // fire-and-forget callback, i.e. an unhandled async error. Notifying after
    // dispose is meaningless anyway, so drop it.
    if (_disposed) return;
    _stateVersion++;
    super.notifyListeners();
  }

  int? getDelayForProxy(String proxyId) => _delays[proxyId];
  ProxyHealthReport? getHealthReport(String proxyId) => _healthReports[proxyId];

  bool isLandingProxy(String name) {
    return _config.landingProxies.any((p) => p.name == name);
  }

  String? getPrimaryLandingProxyName() {
    final active = _config.landingProxies.where((p) => p.enable).toList();
    if (active.isNotEmpty) return active.first.name;
    if (_config.landingProxies.isNotEmpty) {
      return _config.landingProxies.first.name;
    }
    return null;
  }

  void setDelayForProxy(String proxyId, int? delay) {
    if (_delays[proxyId] == delay && _delays.containsKey(proxyId)) return;
    _delays[proxyId] = delay;
    notifyListeners();
  }

  Future<String> _getConfigFilePath() async {
    final override = configFilePathOverride;
    if (override != null) return override;
    final homeDir = await appPath.homeDirPath;
    return p.join(homeDir, 'chain_proxies.json');
  }

  /// Absolute path of the persisted fallback pool configuration.
  Future<String> _getFallbackPoolFilePath() async {
    final override = fallbackPoolFilePathOverride;
    if (override != null) return override;
    final homeDir = await appPath.homeDirPath;
    return p.join(homeDir, 'chain_fallback_pool.json');
  }

  /// Absolute path of the persisted reliability-stats file, or `null` when it
  /// must not be touched (unit tests without an explicit override).
  Future<String?> _getReliabilityStatsFilePath() async {
    final override = reliabilityStatsFilePathOverride;
    if (override != null) return override;
    if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
    final homeDir = await appPath.homeDirPath;
    return p.join(homeDir, 'chain_reliability_stats.json');
  }

  /// Applies restored reliability statistics onto the pool's **existing**
  /// candidates only (role → nodeName must match). Nodes present in the stats
  /// file but absent from the pool are ignored, so a stale entry can never
  /// resurrect a removed candidate.
  ChainFallbackPool _applyRestoredReliabilityStats(
    ChainFallbackPool pool,
    Map<FallbackCandidateRole, Map<String, Map<String, ChainReliabilityStats>>>
    byRole,
  ) {
    List<ChainFallbackCandidate> apply(
      List<ChainFallbackCandidate> candidates,
      FallbackCandidateRole role,
    ) {
      final byNode = byRole[role];
      if (byNode == null || byNode.isEmpty) return candidates;
      return <ChainFallbackCandidate>[
        for (final c in candidates)
          byNode.containsKey(c.nodeName)
              ? c.copyWith(statsByContext: byNode[c.nodeName]!)
              : c,
      ];
    }

    return pool.copyWith(
      entryCandidates: apply(pool.entryCandidates, FallbackCandidateRole.entry),
      relayCandidates: apply(pool.relayCandidates, FallbackCandidateRole.relay),
      exitCandidates: apply(pool.exitCandidates, FallbackCandidateRole.exit),
    );
  }

  /// Persists the fallback pool **configuration only**
  /// (`nodeName` / `role` / `enabled` / `priority`).
  ///
  /// Runtime telemetry (`health` / `latencyMs` / `lastChecked` /
  /// `statsByContext` / `cooldownUntil`) is RAM-only and is never written to
  /// disk. Write failures propagate: a failed persist must never be mistaken
  /// for a successful one.
  /// Phase 06.7-B — serialises fallback-pool persistence.
  ///
  /// Two concurrent `updateFallbackPool` calls used to interleave as
  /// "read memory → serialise → rename": the later reader could rename first and
  /// the earlier one last, leaving the file one state behind memory. The unique
  /// `.tmp` suffix in `AtomicConfigStorage` prevents name collisions, not
  /// ordering, so the ordering has to live here.
  Future<void> _saveChain = Future<void>.value();

  /// Test-only seam that **wraps** the real save instead of replacing it.
  ///
  /// It exists so a test can hold a save open (to observe how many run at once)
  /// or make one fail, without touching the filesystem or the queue's own
  /// contract. Production leaves it `null` and the real write runs unchanged.
  @visibleForTesting
  static Future<void> Function(Future<void> Function() save)? saveInterceptor;

  /// Runs one save, strictly after every save queued before it.
  ///
  /// The caller gets **its own** result: a failure surfaces at its `await` and
  /// is never converted into a success. The chain itself is repaired separately
  /// (`onError`) so one failed write cannot wedge every later one.
  Future<void> _persistFallbackPool() {
    final result = _saveChain.then((_) => _saveFallbackPool());
    _saveChain = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _saveFallbackPool() async {
    final filePath = await _getFallbackPoolFilePath();
    // P2.4-A: crash-safe atomic write (tmp → validate → .bak → rename), and the
    // failure is allowed to propagate — a failed persist must never be mistaken
    // for a successful one (P2.5-E).
    Future<void> save() async {
      await AtomicConfigStorage(filePath).save(<String, dynamic>{
        ..._fallbackPool.toJson(),
        PersistenceSchema.versionKey: PersistenceSchema.currentVersion,
      });
    }

    final interceptor = saveInterceptor;
    if (interceptor == null) {
      await save();
    } else {
      await interceptor(save);
    }
  }

  void _telemetryListener() => notifyListeners();

  @override
  void dispose() {
    // P2.3-B (P-1): stop any in-flight runtime capability probe from writing
    // back into now-invalid state. This only adds a guard — the existing
    // teardown order/semantics are unchanged.
    _disposed = true;
    // Invalidate the in-flight probe before cancelling, so work that ignores
    // the CancelToken cannot publish stale report or reliability state. The
    // token is deliberately NOT nulled: the write-back guard
    // (`_probeCancelToken?.isCancelled == true`) relies on it staying cancelled.
    _probeGeneration++;
    _probeCancelToken?.cancel();
    _reliabilityPersistTimer?.cancel();
    _reliabilityPersistTimer = null;
    // RC.11-C1: a pending freshness transition must not fire after teardown.
    _freshnessTickTimer?.cancel();
    _freshnessTickTimer = null;
    chainTelemetryService.removeListener(_telemetryListener);
    // RC.11-A (F-AR4): drop the transport hook together with the rest of the
    // teardown, so a disposed manager is never notified.
    networkFingerprintProvider.onChanged = null;
    super.dispose();
  }

  Future<void> init() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    // Phase 5.x integration: register listeners unconditionally once per instance.
    chainTelemetryService.addListener(_telemetryListener);
    // RC.11-A (F-AR4): a transport change must invalidate the ranking cache.
    // `NetworkFingerprintProvider` has no notifier of its own and the ranking
    // provider reads the fingerprint imperatively, so without this a
    // wifi ↔ cellular switch left the node picker on the previous network's
    // ranking until some unrelated notification arrived. `notifyListeners()`
    // bumps `stateVersion`, which is part of the ranking `stateFingerprint`.
    networkFingerprintProvider.onChanged = (_) {
      cancelCurrentProbe(publishState: false);
      _lastProbeReport = null;
      notifyListeners();
      // RC.11-C1: a transport change re-scopes every observation, so a pending
      // freshness transition (computed against the OLD fingerprint) is now
      // stale and must be recomputed.
      _scheduleFreshnessTick();
    };

    try {
      final filePath = await _getConfigFilePath();
      // P2.5-A: read through the shared atomic storage so a missing / corrupt
      // primary recovers from `.bak` / orphan `.tmp`. P2.5-C: the schema
      // predicate rejects an unsupported primary without clobbering it.
      final jsonMap = await AtomicConfigStorage(
        filePath,
      ).load(accept: PersistenceSchema.accepts);
      if (jsonMap != null) {
        _config = ChainProxyConfig.fromJson(jsonMap);
      }
    } catch (e) {
      commonPrint.log(
        'ChainProxyManager: Failed to load chain_proxies.json: $e',
      );
    } finally {
      notifyListeners();
    }

    // The current UI stores relays in frontHops. Preserve every legacy hop
    // when migrating; switching only the mode would silently drop the relay.
    if (_config.hopMode == ChainHopMode.threeHop) {
      final fronts = _config.effectiveFrontHops;
      final relay = _config.hop2Node.trim();
      final exit = _config.hop3Node.trim();
      if (fronts.isEmpty || relay.isEmpty || exit.isEmpty) {
        _configError = () => appLocalizations.domainLegacyChainIncomplete;
      } else {
        try {
          await updateConfig(
            (c) => _withFrontHops(c, [...c.effectiveFrontHops, relay]).copyWith(
              hopMode: ChainHopMode.twoHop,
              hop2Node: exit,
              hop3Node: '',
            ),
          );
        } catch (error) {
          _configError ??= () =>
              appLocalizations.domainLegacyChainMigrationFailed;
          commonPrint.log(
            'ChainProxyManager: legacy hop migration failed: $error',
          );
        }
      }
    }

    // RC.10-A.4.5 — surface, but do NOT destroy, a stale two-hop exit
    // reference.
    //
    // After the migration above (or from any older config) `hop2Node` can name
    // a landing proxy that no longer exists — the legacy `hop3Node` value is
    // exactly such a case. Deleting it here would be unsafe: `init()` cannot
    // enumerate the runtime proxy set (that needs a live core), so a name
    // missing from the *landing* list cannot be proven dead — it might be a
    // subscription node the user picked deliberately.
    //
    // The read path handles it instead: `ChainProxyConfig.effectiveExitNode`
    // falls back to the active landing proxy whenever `hop2Node` does not
    // resolve. Nothing has to be rewritten, the user's stored value survives,
    // and `hop1Node` / `defaultDialerProxy` / `enable` plus the DIRECT and
    // empty-string semantics are untouched.
    if (_config.hopMode == ChainHopMode.twoHop) {
      final String exit = _config.hop2Node.trim();
      if (exit.isNotEmpty &&
          !_config.landingProxies.any((p) => p.name == exit)) {
        commonPrint.log(
          'ChainProxyManager: hop2Node "$exit" is not in the landing list; '
          'effectiveExitNode falls back to the active landing proxy',
        );
      }
    }

    // Restore the persisted fallback pool configuration so a curated pool
    // survives a restart. Runtime telemetry is never restored from disk.
    try {
      final poolPath = await _getFallbackPoolFilePath();
      final poolJson = await AtomicConfigStorage(
        poolPath,
      ).load(accept: PersistenceSchema.accepts);
      if (poolJson != null) {
        _fallbackPool = ChainFallbackPool.fromJson(poolJson);
      }
    } catch (e) {
      commonPrint.log(
        'ChainProxyManager: Failed to load chain_fallback_pool.json: $e',
      );
    }

    // Restore the durable reliability statistics (P2.1 / P2.5-A) and apply them
    // **only** to candidates that already exist in the pool: a stats entry for a
    // node that is no longer a candidate must never materialise a ghost node.
    try {
      final statsPath = await _getReliabilityStatsFilePath();
      if (statsPath != null) {
        final byRole = await const ChainReliabilityStatsPersistence().load(
          statsPath,
        );
        if (byRole.isNotEmpty) {
          _fallbackPool = _applyRestoredReliabilityStats(_fallbackPool, byRole);
          notifyListeners();
        }
      }
    } catch (e) {
      commonPrint.log(
        'ChainProxyManager: Failed to load chain_reliability_stats.json: $e',
      );
    }

    // Build the initial per-node capability view from the active profile so
    // adaptive ranking has real capability state from startup. Fire-and-forget:
    // this reads the profile through the core, and must therefore never block
    // or fail `init()`. The runtime probes are started by
    // `refreshCapabilityProfiles` itself.
    unawaited(refreshCapabilityProfiles());

    // RC.11-C1: the restored pool may already hold gated latency observations,
    // so arm the first freshness transition from startup.
    _scheduleFreshnessTick();
    _initialized = true;
    notifyListeners();
  }

  Future<void> _saveConfig(ChainProxyConfig config) async {
    final filePath = await _getConfigFilePath();
    // P2.4-A: crash-safe atomic write (tmp → validate → .bak → rename).
    // P2.5-E: the failure propagates — a config that never landed must not be
    // reported as a successful save (no false success).
    await AtomicConfigStorage(filePath).save(<String, dynamic>{
      ...config.toJson(),
      PersistenceSchema.versionKey: PersistenceSchema.currentVersion,
    });
  }

  /// Applies the current [_config] to the running core.
  ///
  /// A reload failure must reach the caller instead of being swallowed —
  /// otherwise a candidate that never actually applied would be treated as
  /// applied (and could then be committed): a "false success". When no app has
  /// booted (`globalState.appController` throws — unit tests and very early
  /// startup) there is no runtime to reload, so this is a no-op rather than a
  /// failure; once the app IS booted, any failure is logged **and rethrown**.
  Future<void> _reloadRuntimeConfig() async {
    try {
      final override = coreConfigReloadOverride;
      if (override != null) {
        await override();
        return;
      }

      dynamic appController;
      try {
        appController = globalState.appController;
      } catch (_) {
        return; // app not booted -> nothing to reload (not a failure)
      }

      await appController.setupClashConfig(strict: true);
      // The core config was just (re)loaded — rebuild the capability view.
      // `refreshCapabilityProfiles` is itself best-effort (it catches and logs
      // internally), so it never turns into a reload failure.
      unawaited(refreshCapabilityProfiles());
    } catch (e, stackTrace) {
      commonPrint.log(
        'ChainProxyManager: core config reload failed: $e\n$stackTrace',
      );
      rethrow;
    }
  }

  Future<void> updateConfig(
    ChainProxyConfig Function(ChainProxyConfig current) updater, {
    bool reloadCore = true,
  }) => _serializeConfig(() async {
    await _applyConfig(updater, reloadCore: reloadCore);
  });

  Future<T> _serializeConfig<T>(Future<T> Function() operation) {
    final result = _configQueue.then((_) async {
      _isApplying = true;
      notifyListeners();
      try {
        return await operation();
      } finally {
        _isApplying = false;
        notifyListeners();
      }
    });
    _configQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<bool> _applyConfig(
    ChainProxyConfig Function(ChainProxyConfig) updater, {
    bool reloadCore = true,
    bool selectChain = false,
  }) async {
    final previous = _config;
    final updated = updater(previous);
    _configError = null;
    try {
      await _saveConfig(updated);
    } catch (_) {
      _configError = () =>
          appLocalizations.domainConfigSaveFailed(appLocalizations.chainProxy);
      rethrow;
    }
    _config =
        updated; // Runtime generation reads this candidate; publish only after apply.
    // The candidate config is not committed until the runtime reload succeeds.
    // Cancelling the previous probe must not publish that candidate early.
    cancelCurrentProbe(publishState: false);
    _lastProbeReport = null;
    _configError = null;
    final applyRuntime =
        reloadCore &&
        (previous.enable || updated.enable) &&
        (coreRunningOverride ?? clashCore.hasLiveProcess);
    try {
      if (applyRuntime) {
        await _reloadRuntimeConfig();
        if (selectChain && !await _autoSelectChainGroup()) {
          await _restoreConfig(previous, reloadCore: true);
          _configError = () => appLocalizations.domainChainNotSelected;
          notifyListeners();
          return false;
        }
      }
    } catch (error, stack) {
      try {
        await _restoreConfig(previous, reloadCore: applyRuntime);
        _configError = () =>
            appLocalizations.domainConfigRestored(appLocalizations.chainProxy);
      } catch (_) {
        _configError = () => appLocalizations.domainConfigRestoreIncomplete(
          appLocalizations.chainProxy,
        );
        notifyListeners();
        throw StateError(configError!);
      }
      notifyListeners();
      Error.throwWithStackTrace(error, stack);
    }
    if (!identical(previous, updated)) {
      // Changing the route invalidates measurements of the previous path.
      _delays.clear();
      _healthReports.clear();
      _healthRevision++;
    }
    notifyListeners();
    return true;
  }

  Future<void> _restoreConfig(
    ChainProxyConfig previous, {
    required bool reloadCore,
  }) async {
    _config = previous;
    await _saveConfig(previous);
    if (reloadCore) await _reloadRuntimeConfig();
  }

  Future<void> restoreBackupConfig(ChainProxyConfig config) async {
    await updateConfig((_) => config, reloadCore: false);
  }

  /// Enables or disables the chain proxy.
  ///
  /// Returns `false` when the chain was enabled and applied to the core but the
  /// live selector could not be moved onto it — the config says "enabled" while
  /// traffic is not actually routing through the chain. The caller must not
  /// report that as success.
  ///
  /// A reload failure still throws (from [updateConfig]); the caller decides
  /// whether to roll back.
  Future<bool> setEnable(bool enable) => _serializeConfig(
    () => _applyConfig((c) => c.copyWith(enable: enable), selectChain: enable),
  );

  /// Drives the live selector onto the chain's target proxy.
  ///
  /// Returns `true` when the chain ends up selected (including "there was
  /// nothing to select"), `false` when a selection was attempted and did not
  /// land. It used to return `void` and log failures only, so `setEnable(true)`
  /// reported success while the chain was not actually routing — the caller had
  /// no way to tell "enabled" from "enabled and selected".
  Future<bool> _autoSelectChainGroup() async {
    try {
      final appController = globalState.appController;
      final mode = appController.ref.read(patchClashConfigProvider).mode;

      final dedicatedGroupName = _config.dedicatedGroupName.isNotEmpty
          ? _config.dedicatedGroupName
          : '🔗 链式代理';
      final activeLanding = getPrimaryLandingProxyName();
      final targetProxy = _config.createDedicatedGroup
          ? dedicatedGroupName
          : (activeLanding ?? '');

      if (targetProxy.isEmpty) return false;

      final batchMap = <String, String>{};

      if (mode == Mode.global) {
        batchMap['GLOBAL'] = targetProxy;
      } else if (mode == Mode.rule) {
        final groups = appController.ref.read(groupsProvider);
        final selectedMap = appController.ref.read(selectedMapProvider);
        final profileId = appController.ref.read(currentProfileIdProvider);
        final explicitGroups = resolveInjectionGroups(
          _config.injectionGroupsByProfile[profileId],
          profileId == globalState.lastGeneratedConfigProfileId
              ? globalState.injectionLabels
              : const {},
        );

        bool isValidSelector(String? name) {
          if (name == null || name.isEmpty) return false;
          if (explicitGroups != null && !explicitGroups.contains(name)) {
            return false;
          }
          for (final g in groups) {
            if (g.name == name && g.type == GroupType.Selector) {
              return g.all.any((p) => p.name == targetProxy);
            }
          }
          return false;
        }

        // Priority 1: active outbound selector
        String? activeOutbound;
        for (final g in groups) {
          if (g.name != 'GLOBAL' &&
              g.name != dedicatedGroupName &&
              g.name != '✈️ 链式跳板' &&
              g.type == GroupType.Selector) {
            activeOutbound = g.name;
            break;
          }
        }

        // Priority 2: GLOBAL 下游 selector
        String? globalDownstream = selectedMap['GLOBAL'];

        // Priority 3: getCurrentGroupName()
        String? currentView = appController.getCurrentGroupName();

        String? targetSelector;
        if (isValidSelector(activeOutbound)) {
          targetSelector = activeOutbound;
        } else if (isValidSelector(globalDownstream)) {
          targetSelector = globalDownstream;
        } else if (isValidSelector(currentView)) {
          targetSelector = currentView;
        } else if (explicitGroups != null) {
          // An explicitly selected group need not be the visible or main one.
          targetSelector = explicitGroups.where(isValidSelector).firstOrNull;
        }

        if (targetSelector != null) {
          batchMap[targetSelector] = targetProxy;
        }
      }

      // Nothing to drive (no selector in this mode / no matching selector).
      if (batchMap.isEmpty) return false;

      await appController.changeProxiesBatch(batchMap);

      // Verify against the core's own state, not `selectedMapProvider`.
      //
      // `changeProxiesBatch` writes the selection map optimistically *before*
      // it talks to the core, and only logs a failed `changeProxy`. The
      // follow-up `updateGroups()` re-syncs that map from the core, but only
      // for groups whose `now` actually moved — so a rejected change leaves
      // the optimistic value standing. Verifying against the selection map
      // would therefore pass even when nothing was applied, which is exactly
      // the false success this function exists to rule out.
      //
      // `groupsProvider` is refreshed from the core by `updateGroups()` at the
      // end of `changeProxiesBatch`, so by the time we get here it is honest.
      bool verifySelection() {
        final groups = appController.ref.read(groupsProvider);
        for (final entry in batchMap.entries) {
          final matches = groups.where((g) => g.name == entry.key);
          // `now ?? ''` is `Group.realNow` — that extension lives in
          // `models/common.dart`, which this file does not import.
          if (matches.isEmpty || (matches.first.now ?? '') != entry.value) {
            return false;
          }
        }
        return true;
      }

      if (verifySelection()) return true;

      await Future.delayed(const Duration(milliseconds: 500));
      await appController.changeProxiesBatch(batchMap);

      if (verifySelection()) return true;

      commonPrint.log('Chain proxy auto-select retry failed.');
      return false;
    } catch (e, stack) {
      commonPrint.log('Failed to auto select chain group: $e\n$stack');
      return false;
    }
  }

  Future<void> setDefaultDialer(String dialer) async {
    await updateConfig((c) => c.copyWith(defaultDialerProxy: dialer));
  }

  Future<void> setPreventDnsLeak(bool prevent) async {
    await updateConfig((c) => c.copyWith(preventDnsLeak: prevent));
  }

  Future<void> setAutoInjectGroups(bool autoInject) async {
    await updateConfig((c) => c.copyWith(autoInjectGroups: autoInject));
  }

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

  Future<void> setCreateDedicatedGroup(bool createGroup) async {
    await updateConfig((c) => c.copyWith(createDedicatedGroup: createGroup));
  }

  Future<void> setPreventWebRtcLeak(bool prevent) async {
    await updateConfig((c) => c.copyWith(preventWebRtcLeak: prevent));
  }

  /// Adds landing proxies, skipping names that already exist.
  ///
  /// Returns how many were actually added. Names must be unique: they are
  /// written into the generated config as proxy names, and mihomo rejects a
  /// whole config that contains a duplicate — one repeated import would take
  /// down every node, not just the duplicated one.
  Future<int> addLandingProxies(List<LandingProxy> proxies) async {
    if (proxies.isEmpty) return 0;
    var added = 0;
    await updateConfig((c) {
      final names = c.landingProxies.map((p) => p.name.trim()).toSet();
      final accepted = <LandingProxy>[];
      for (final proxy in proxies) {
        final name = proxy.name.trim();
        if (name.isEmpty) continue;
        // No commonPrint here: it routes through AppController.addLog,
        // which touches a Riverpod ref and throws when the widget is
        // already disposed (it broke a test that way). The return value
        // and the UI snackbar carry the same information.
        if (!names.add(name)) continue;
        accepted.add(proxy);
      }
      added = accepted.length;
      if (accepted.isEmpty) return c;
      return c.copyWith(
        landingProxies: List<LandingProxy>.from(c.landingProxies)
          ..addAll(accepted),
      );
    });
    return added;
  }

  /// Updates one landing proxy in place. Returns false when nothing changed —
  /// an unknown id, or a rename onto a name another entry already uses.
  Future<bool> updateLandingProxy(LandingProxy proxy) async {
    var updated = false;
    await updateConfig((c) {
      final index = c.landingProxies.indexWhere((p) => p.id == proxy.id);
      if (index == -1) return c;
      final name = proxy.name.trim();
      final duplicate = c.landingProxies.any(
        (p) => p.id != proxy.id && p.name.trim() == name,
      );
      if (duplicate) return c;
      final list = List<LandingProxy>.from(c.landingProxies);
      list[index] = proxy;
      updated = true;
      return c.copyWith(landingProxies: list);
    });
    return updated;
  }

  Future<void> toggleLandingProxy(String id, bool enable) async {
    await updateConfig((c) {
      final index = c.landingProxies.indexWhere((p) => p.id == id);
      if (index == -1) return c;
      final updated = List<LandingProxy>.from(c.landingProxies);
      updated[index] = updated[index].copyWith(enable: enable);
      return c.copyWith(landingProxies: updated);
    });
  }

  Future<void> deleteLandingProxy(String id) async {
    _delays.remove(id);
    await updateConfig((c) {
      final updated = c.landingProxies.where((p) => p.id != id).toList();
      return c.copyWith(landingProxies: updated);
    });
  }

  Future<void> testProxyDelay(LandingProxy proxy, String testUrl) {
    final key = (_config, proxy.id, testUrl);
    return _delayRequests[key] ??= _testProxyDelay(proxy, testUrl, _config)
        .whenComplete(() {
          _delayRequests.remove(key);
        });
  }

  Future<void> _testProxyDelay(
    LandingProxy proxy,
    String testUrl,
    ChainProxyConfig config,
  ) async {
    setDelayForProxy(proxy.id, 0); // 0 means testing in Fluxora
    try {
      final res = await clashCore
          .getDelay(testUrl, proxy.name)
          .timeout(const Duration(seconds: 15));
      if (identical(config, _config)) setDelayForProxy(proxy.id, res.value);
    } catch (_) {
      if (identical(config, _config)) setDelayForProxy(proxy.id, -1);
    }
  }

  Future<void> testAllDelays(String testUrl) {
    return _delayBatch ??= _testAllDelays(
      testUrl,
    ).whenComplete(() => _delayBatch = null);
  }

  Future<void> _testAllDelays(String testUrl) async {
    final config = _config;
    final targets = _config.landingProxies.where((p) => p.enable).toList();
    for (final proxy in targets) {
      _delays[proxy.id] = 0;
    }
    notifyListeners();
    var next = 0;
    Future<void> worker() async {
      while (next < targets.length &&
          !_disposed &&
          identical(config, _config)) {
        final proxy = targets[next++];
        await testProxyDelay(proxy, testUrl);
      }
    }

    final limit = globalState.config.proxiesStyle.concurrencyLimit.clamp(1, 8);
    await Future.wait(
      List.generate(min(limit, targets.length), (_) => worker()),
    );
  }

  final _healthChecks =
      <(ChainProxyConfig, String), Future<ProxyHealthReport>>{};

  Future<ProxyHealthReport> checkProxyHealth(LandingProxy proxy) {
    final key = (_config, proxy.id);
    return _healthChecks[key] ??= _checkProxyHealth(proxy, _config)
        .whenComplete(() {
          _healthChecks.remove(key);
        });
  }

  Future<ProxyHealthReport> _checkProxyHealth(
    LandingProxy proxy,
    ChainProxyConfig config,
  ) async {
    _healthReports[proxy.id] = ProxyHealthReport(
      proxyId: proxy.id,
      proxyName: proxy.name,
      status: HealthStatus.testing,
      testedAt: DateTime.now(),
    );
    _healthRevision++;
    notifyListeners();

    try {
      final isCoreRunning = coreRunningOverride ?? clashCore.hasLiveProcess;
      if (isCoreRunning) {
        final targetFutures = TargetService.values.map((target) async {
          try {
            final delayRes = await clashCore
                .getDelay(target.testUrl, proxy.name)
                .timeout(const Duration(seconds: 15));
            final val = delayRes.value;
            if (val != null && val > 0) {
              return TargetHealthResult(
                service: target,
                delay: val,
                isSuccess: true,
              );
            } else {
              return TargetHealthResult(
                service: target,
                isSuccess: false,
                errorBuilder: () => appLocalizations.domainRequestNoResponse,
              );
            }
          } catch (e) {
            return TargetHealthResult(
              service: target,
              isSuccess: false,
              errorBuilder: () =>
                  appLocalizations.domainConnectionFailed(e.toString()),
            );
          }
        });

        final results = await Future.wait(targetFutures);
        final successful = results.where((r) => r.isSuccess).toList();
        final successCount = successful.length;
        final delays = successful
            .where((r) => r.delay != null)
            .map((r) => r.delay!)
            .toList();
        final minDelay = delays.isNotEmpty ? delays.reduce(min) : null;
        final avgDelay = delays.isNotEmpty
            ? (delays.reduce((a, b) => a + b) / delays.length).round()
            : null;

        HealthStatus status;
        String Function() diagnosticTips;

        if (successCount >= 5) {
          status = HealthStatus.healthy;
          diagnosticTips = () => appLocalizations.domainTargetsReachable;
          if (identical(config, _config)) setDelayForProxy(proxy.id, minDelay);
        } else if (successCount > 0) {
          status = HealthStatus.warning;
          final failedNames = results
              .where((r) => !r.isSuccess)
              .map((r) => r.service.label)
              .join(', ');
          diagnosticTips = () =>
              appLocalizations.domainTargetsLimited(failedNames);
          if (identical(config, _config)) setDelayForProxy(proxy.id, minDelay);
        } else {
          status = HealthStatus.error;
          diagnosticTips = () => appLocalizations.domainTargetsUnreachable;
          if (identical(config, _config)) setDelayForProxy(proxy.id, -1);
        }

        final report = ProxyHealthReport(
          proxyId: proxy.id,
          proxyName: proxy.name,
          status: status,
          targets: results,
          diagnosticTipsBuilder: diagnosticTips,
          testedAt: DateTime.now(),
          minDelay: minDelay,
          avgDelay: avgDelay,
        );
        if (identical(config, _config)) {
          _healthReports[proxy.id] = report;
          _healthRevision++;
          notifyListeners();
        }
        return report;
      } else {
        final direct = await const ResidentialIpCheckService().check(proxy);
        final status = direct.verdict == ResidentialIpVerdict.unsupported
            ? HealthStatus.untested
            : direct.isUsable || direct.tunnelEstablished
            ? HealthStatus.warning
            : HealthStatus.error;
        String diagnosticTips() =>
            appLocalizations.domainDirectProbeCaveat(direct.message);
        if (identical(config, _config)) {
          setDelayForProxy(proxy.id, direct.isUsable ? direct.latencyMs : -1);
        }

        final report = ProxyHealthReport(
          proxyId: proxy.id,
          proxyName: proxy.name,
          status: status,
          diagnosticTipsBuilder: diagnosticTips,
          testedAt: DateTime.now(),
          minDelay: direct.isUsable ? direct.latencyMs : null,
          avgDelay: direct.isUsable ? direct.latencyMs : null,
        );
        if (identical(config, _config)) {
          _healthReports[proxy.id] = report;
          _healthRevision++;
          notifyListeners();
        }
        return report;
      }
    } catch (e) {
      final report = ProxyHealthReport(
        proxyId: proxy.id,
        proxyName: proxy.name,
        status: HealthStatus.error,
        diagnosticTipsBuilder: () =>
            appLocalizations.domainProbeException(e.toString()),
        testedAt: DateTime.now(),
      );
      if (identical(config, _config)) {
        _healthReports[proxy.id] = report;
        _healthRevision++;
        setDelayForProxy(proxy.id, -1);
        notifyListeners();
      }
      return report;
    }
  }

  Future<void> checkAllProxiesHealth() async {
    final config = _config;
    final targets = _config.landingProxies.where((p) => p.enable).toList();
    if (targets.isEmpty) return;

    if (_isBatchHealthChecking) return;
    _isBatchHealthChecking = true;
    _batchCheckTotal = targets.length;
    _batchCheckCompleted = 0;
    notifyListeners();

    try {
      for (int i = 0; i < targets.length; i += 3) {
        if (_disposed || !identical(config, _config)) break;
        final chunk = targets.sublist(i, min(i + 3, targets.length));
        await Future.wait(chunk.map((p) => checkProxyHealth(p)));
        _batchCheckCompleted = min(i + chunk.length, targets.length);
        notifyListeners();
      }
    } finally {
      _isBatchHealthChecking = false;
      notifyListeners();
    }
  }

  Future<int> clearInvalidProxies() async {
    final invalidIds = _healthReports.entries
        .where((e) => e.value.status == HealthStatus.error)
        .map((e) => e.key)
        .toSet();

    if (invalidIds.isEmpty) return 0;

    for (final id in invalidIds) {
      _delays.remove(id);
      _healthReports.remove(id);
    }

    await updateConfig((c) {
      final remaining = c.landingProxies
          .where((p) => !invalidIds.contains(p.id))
          .toList();
      return c.copyWith(landingProxies: remaining);
    });

    return invalidIds.length;
  }

  /// Injects chain proxies and groups into the Clash config map at runtime.
  /// This is called in `patchRawConfig` before writing config.yaml.
  void applyToClashConfig(
    Map<String, dynamic> rawConfig, {
    String? profileId,
    Map<String, String> injectionLabels = const {},
    Map<String, Map<String, dynamic>> extraProxyConfigs = const {},
    Map<String, String> selectedMap = const {},
    ChainPolicyAliases? policyAliases,
  }) {
    _config.applyToClashConfig(
      rawConfig,
      profileId: profileId,
      injectionLabels: injectionLabels,
      extraProxyConfigs: extraProxyConfigs,
      selectedMap: selectedMap,
      policyAliases: policyAliases,
    );
  }

  // ─── Phase 5.x Runtime State ─────────────────────────────────────────────

  ChainProbeReport? _lastProbeReport;
  bool _isProbingChain = false;
  CancelToken? _probeCancelToken;

  /// RC.10-C.1 — id of the probe session that currently owns the shared probe
  /// state ([_isProbingChain] / [_probeCancelToken] / [_lastProbeReport]).
  ///
  /// [probeCurrentChain] takes the next id synchronously, so a superseded probe
  /// can never publish a stale report, reset the busy flag under its successor,
  /// or publish stale state on behalf of the newer probe.
  int _probeGeneration = 0;

  /// In-memory fallback pool.
  ChainFallbackPool _fallbackPool = const ChainFallbackPool();

  Timer? _reliabilityPersistTimer;

  /// RC.11-C1 (F-AR5) — the single-shot timer that advances `stateVersion` when
  /// the **next real latency-freshness transition** becomes due.
  ///
  /// Time itself is not a Riverpod dependency: `adaptiveRankingProvider` watches
  /// only `groupsProvider` / `selectedMapProvider` / `capabilityRevision` /
  /// `stateVersion` / the network fingerprint, and `rankingStateFingerprint`
  /// carries no time component. So when an observation crosses
  /// `LatencyFreshness.trustedMaxAge` / `degradedMaxAge` with no other change,
  /// nothing would re-rank. This timer closes that gap by doing exactly one
  /// thing at the boundary: `notifyListeners()`. That bumps `stateVersion`,
  /// which is already a fingerprint input, so the existing cache-miss path
  /// (NOT a bypass) recomputes the ranking.
  ///
  /// It never probes the network and never writes candidate business data.
  Timer? _freshnessTickTimer;

  /// The delay until the next transition, or `null` when no observation is
  /// currently in a gated (`trusted` / `degraded`) state.
  ///
  /// Exposed for tests so the schedule can be asserted without waiting on a
  /// real timer. Production callers use [_scheduleFreshnessTick].
  @visibleForTesting
  Duration? nextFreshnessTransitionDelay() =>
      _computeNextFreshnessTransition(_now());

  /// Cancels any armed freshness tick. Exposed for tests so a case can drop the
  /// timer it caused to be re-armed, without disposing the shared singleton.
  @visibleForTesting
  void cancelFreshnessTick() {
    _freshnessTickTimer?.cancel();
    _freshnessTickTimer = null;
  }

  /// Test seam: overrides the clock used by the freshness tick. `null` in
  /// production, where [now] falls back to `DateTime.now()` — the same optional
  /// injection pattern `ChainFallbackPolicy.clock` already uses
  /// (`chain_fallback_service.dart:49/67`).
  @visibleForTesting
  static DateTime Function()? freshnessClockOverride;

  /// The clock this tick schedules against. Production default is the wall
  /// clock; tests inject a controllable one.
  ///
  /// Private on purpose: it is only ever called from within this class, so
  /// marking it `@visibleForTesting` would wrongly flag production use.
  DateTime _now() => freshnessClockOverride != null
      ? freshnessClockOverride!()
      : DateTime.now();

  /// The delay from [from] until the earliest applicable freshness transition
  /// among the current candidates, or `null` if none is due.
  ///
  /// Only the **gated** states are considered (`evaluate` returning `trusted`
  /// or `degraded`), because `unknown` is terminal — it can never transition
  /// again. Thresholds are read from [LatencyFreshness] rather than duplicated;
  /// the `<=` boundary and the fingerprint / scope checks are exactly those of
  /// [LatencyFreshness.evaluate], so this schedule can never disagree with the
  /// gate that produced the value the UI shows.
  ///
  /// A 1-second guard is added so a timer that fires slightly early (or a
  /// still-equal age due to clock granularity) cannot reschedule itself into a
  /// busy loop.
  Duration? _computeNextFreshnessTransition(DateTime from) {
    final String currentFingerprint = networkFingerprintProvider
        .getCurrentFingerprint();
    Duration? earliest;

    void consider(LatencyState? state) {
      if (state == null) return;
      if (state.scope != LatencyScope.node) return;
      if (state.fingerprint != currentFingerprint) return;

      final LatencyFreshness freshness = LatencyFreshness.evaluate(
        state: state,
        now: from,
        currentFingerprint: currentFingerprint,
        expectedScope: LatencyScope.node,
      );

      // `unknown` is terminal: nothing to schedule. `trusted` → the age at
      // which it becomes `degraded`; `degraded` → the age at which it becomes
      // `unknown`.
      final Duration? boundary;
      switch (freshness) {
        case LatencyFreshness.trusted:
          boundary = LatencyFreshness.trustedMaxAge;
        case LatencyFreshness.degraded:
          boundary = LatencyFreshness.degradedMaxAge;
        case LatencyFreshness.unknown:
          return;
      }

      final Duration age = from.difference(state.testedAt);
      // A negative age is `trusted` by contract but has no well-defined
      // transition instant off the stored timestamp; skip it rather than
      // schedule an arbitrary delay.
      if (age.isNegative) return;

      final Duration delay = (boundary - age) + const Duration(seconds: 1);
      if (earliest == null || delay < earliest!) earliest = delay;
    }

    for (final c in _fallbackPool.entryCandidates) {
      consider(c.nodeLatency);
    }
    for (final c in _fallbackPool.relayCandidates) {
      consider(c.nodeLatency);
    }
    for (final c in _fallbackPool.exitCandidates) {
      consider(c.nodeLatency);
    }
    return earliest;
  }

  /// (Re)arms [_freshnessTickTimer] from the current pool.
  ///
  /// Always cancels first, so a repeated call never leaves two live timers;
  /// when no transition is pending the timer is simply left cancelled (no空转
  /// polling).
  void _scheduleFreshnessTick() {
    _freshnessTickTimer?.cancel();
    _freshnessTickTimer = null;

    final Duration? delay = _computeNextFreshnessTransition(_now());
    if (delay == null) return;

    _freshnessTickTimer = Timer(delay, () {
      // A timer that outlives `dispose()` must do no work. `notifyListeners()`
      // has its own `_disposed` guard, but skipping here avoids even the
      // reschedule.
      if (_disposed) return;
      // The only effect: advance `stateVersion` through the normal path.
      notifyListeners();
      // Re-arm for the following boundary — a single-shot timer would
      // otherwise stop permanently after one transition.
      _scheduleFreshnessTick();
    });
  }

  /// Authoritative "un-persisted reliability samples exist" marker.
  ///
  /// It is set the moment a persist becomes pending — *before* the
  /// `_initialized` guard in [_scheduleReliabilityPersist] — and cleared by
  /// [flushReliabilityStats]. The debounce `Timer` alone cannot express this
  /// state: it is only armed once the manager is initialized.
  bool _reliabilityPersistDirty = false;
  bool _disposed = false;
  static List<dynamic>? capabilityProbeSourceOverride;
  final Map<String, ProtocolCapabilityProfile> _capabilityProfiles = {};
  int _capabilityRevision = 0;
  final Set<String> _capabilityProbesInFlight = {};

  /// P1.2-K3 (S1): bumped by [refreshCapabilityProfiles] every time the
  /// capability view is rebuilt. A probe captures it on start and discards its
  /// result if the view has been rebuilt since — otherwise a stale probe (born
  /// from the previous config, carrying the previous `udp` declaration) would
  /// overwrite the new baseline by node name and feed a wrong declaration into
  /// node selection and hop validation.
  int _capabilityViewGeneration = 0;

  ChainSupportPackage? lastGeneratedPackage;

  /// Absolute path of the real ZIP written by [createSupportPackage]. `null`
  /// until a package has actually been produced.
  String? lastGeneratedPackagePath;

  // ─── Phase 5.x Getters ────────────────────────────────────────────────────

  ChainProbeReport? get lastProbeReport => _lastProbeReport;
  bool get isProbingChain => _isProbingChain;

  ChainFallbackPool get fallbackPool => _fallbackPool;

  /// Delegates to the real ChainTelemetryService singleton.
  ChainTelemetrySnapshot get telemetrySnapshot =>
      chainTelemetryService.getSnapshot();

  IChainTelemetryService get telemetryService => chainTelemetryService;

  // ─── Phase 5.x Topology ───────────────────────────────────────────────────

  ValidationResult validateCurrentTopology({
    List<String>? availableProxyNames,
  }) {
    return ChainTopologyValidator.validate(
      mode: _config.hopMode,
      hop1: _config.effectiveHop1,
      hop2: _config.hop2Node,
      hop3: _config.hopMode == ChainHopMode.threeHop ? _config.hop3Node : null,
      availableProxyNames: availableProxyNames,
      dedicatedGroupName: _config.dedicatedGroupName,
    );
  }

  // ─── Phase 5.x Hop Configuration ─────────────────────────────────────────

  /// Switches the hop count, **migrating the exit node** between the two modes.
  ///
  /// Two-hop keeps the exit in `hop2Node`; three-hop keeps the relay in
  /// `hop2Node` and the exit in `hop3Node`. A bare `hopMode` write would
  /// silently reinterpret the previous exit as the relay and leave the chain
  /// with no exit at all — and the UI used to clear both fields, destroying the
  /// user's exit configuration outright.
  ///
  /// Only the exit is migrated: two-hop has no relay, so there is no field to
  /// carry one across a round trip.
  Future<void> setHopMode(ChainHopMode mode) async {
    if (mode == _config.hopMode) return;

    await updateConfig((c) {
      if (mode == ChainHopMode.twoHop) {
        // Three-hop keeps the exit in `hop3Node`; restore it into `hop2Node`.
        // Nothing to restore → leave `hop2Node` untouched rather than wiping it.
        final String exit = c.hop3Node.trim();
        return c.copyWith(
          hopMode: ChainHopMode.twoHop,
          hop2Node: exit.isNotEmpty ? exit : c.hop2Node,
          hop3Node: '',
        );
      }

      // Entering three hops: move the two-hop exit into `hop3Node` and clear the
      // relay slot for the user to pick. An empty `hop2Node` means there is
      // nothing to migrate, so both fields are left exactly as they are.
      final String previousExit = c.hop2Node.trim();
      return c.copyWith(
        hopMode: ChainHopMode.threeHop,
        hop2Node: previousExit.isEmpty ? c.hop2Node : '',
        hop3Node: previousExit.isEmpty ? c.hop3Node : previousExit,
      );
    });
  }

  Future<void> setHop1Node(String name) async {
    await updateConfig(
      (c) => c.copyWith(hop1Node: name, defaultDialerProxy: name),
    );
  }

  /// Replaces the front-hop chain wholesale.
  ///
  /// The chain is stored as a list so adding or removing a hop cannot leave the
  /// old single-hop fields disagreeing with it; `hop1Node` is kept in sync
  /// because the probe and the topology labels still read it.
  ChainProxyConfig _withFrontHops(ChainProxyConfig config, List<String> hops) {
    final cleaned = hops
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (cleaned.toSet().length != cleaned.length) {
      throw FormatException(appLocalizations.domainDuplicateNode);
    }
    return config.copyWith(
      frontHops: cleaned,
      hop1Node: cleaned.isNotEmpty ? cleaned.first : '',
      defaultDialerProxy: cleaned.isNotEmpty ? cleaned.first : '',
    );
  }

  Future<void> setFrontHops(List<String> hops) =>
      updateConfig((c) => _withFrontHops(c, hops));

  Future<void> addFrontHop(String name) => updateConfig((c) {
    if (name.trim().isEmpty) {
      throw FormatException(appLocalizations.domainChooseRelay);
    }
    return _withFrontHops(c, [...c.effectiveFrontHops, name]);
  });

  Future<void> removeFrontHopAt(int index) => updateConfig((c) {
    final hops = List<String>.from(c.effectiveFrontHops);
    RangeError.checkValidIndex(index, hops);
    hops.removeAt(index);
    return _withFrontHops(c, hops);
  });

  Future<void> setFrontHopAt(int index, String name) => updateConfig((c) {
    final hops = List<String>.from(c.effectiveFrontHops);
    // Following the main selector represents the whole single entry. It must
    // not silently remove a relay or change a multi-hop path.
    if (name.trim().isEmpty && (index != 0 || hops.length > 1)) {
      throw FormatException(appLocalizations.domainExplicitHops);
    }
    if (hops.isEmpty && index == 0) {
      hops.add(name);
    } else {
      RangeError.checkValidIndex(index, hops);
      hops[index] = name;
    }
    return _withFrontHops(c, hops);
  });

  Future<void> setHop2Node(String name) async {
    await updateConfig((c) => c.copyWith(hop2Node: name));
  }

  Future<void> setHop3Node(String name) async {
    await updateConfig((c) => c.copyWith(hop3Node: name));
  }

  Future<void> setHops({
    required ChainHopMode mode,
    required String hop1,
    required String hop2,
    String? hop3,
  }) async {
    await updateConfig(
      (c) => c.copyWith(
        hopMode: mode,
        hop1Node: hop1,
        defaultDialerProxy: hop1,
        hop2Node: hop2,
        hop3Node: hop3 ?? '',
      ),
    );
  }

  // ─── Phase 5.x Fallback Pool ──────────────────────────────────────────────

  /// Stores the fallback pool **in memory only** — it does not persist.
  ///
  /// F-E3: this is the runtime/test path, not a production write. Production
  /// writes the pool through [updateFallbackPool], which also saves to disk and
  /// schedules the reliability write; calling this one from production would
  /// silently drop the change on the next restart. It is public purely so tests
  /// can seed the pool directly, hence [visibleForTesting].
  @visibleForTesting
  Future<void> setFallbackPool(ChainFallbackPool pool) async {
    _fallbackPool = pool;
    notifyListeners();
    // RC.11-C1: candidate set changed ⇒ the pending freshness transition may
    // differ (a new observation shortens it, a removed one drops it).
    _scheduleFreshnessTick();
  }

  // ─── Phase 5.x Probe Lifecycle ─────────────────────────────────────────────
  void cancelCurrentProbe({bool publishState = true}) {
    _probeCancelToken?.cancel();
    _probeCancelToken = null;
    // RC.10-C.2: invalidate the cancelled session's generation right away.
    // Without this the publish guard below (`generation == _probeGeneration`)
    // still passes, so a probe that ignores the CancelToken and completes
    // normally would publish its report; and because `_probeCancelToken` was
    // just nulled, the cancel check in `_writeBackProbeResultsToCandidates`
    // (`_probeCancelToken?.isCancelled == true`) no longer fires either, so that
    // report could also record reliability samples. Bumping the generation
    // makes the publish guard fail first, regardless of what the probe does.
    _probeGeneration++;
    _isProbingChain = false;
    if (publishState) notifyListeners();
  }

  /// 把单跳结果并入当前报告并推给 UI。
  ///
  /// 探测是串行的，逐跳上报能把「等待第一行结果」的时间从整轮十几秒压到
  /// 单跳的 2–5 秒。只在 `_lastProbeReport` 存在时合并——它由 `onProgress`
  /// 在探测开始时写入，那时每一跳都还是 pending 状态。
  void _publishHopProgress(HopProbeState hop) {
    final current = _lastProbeReport;
    if (current == null || current.isCancelled) return;
    final hops = List<HopProbeState>.from(current.hops);
    final index = hops.indexWhere((h) => h.hopIndex == hop.hopIndex);
    if (index == -1) {
      hops.add(hop);
    } else {
      hops[index] = hop;
    }
    _lastProbeReport = current.copyWith(hops: hops);
    notifyListeners();
  }

  Future<ChainProbeReport> probeCurrentChain({
    String? testUrl,
    Duration? timeout,
    CancelToken? cancelToken,
    ChainRetryPolicy? retryPolicy,
  }) async {
    // RC.10-C.1 — a new probe supersedes the previous one. The old token is
    // cancelled *before* the field is replaced: silently overwriting it would
    // orphan the token, and `cancelCurrentProbe()` could never reach it again.
    _probeCancelToken?.cancel();
    final int generation = ++_probeGeneration;
    final CancelToken token = cancelToken ?? CancelToken();
    _probeCancelToken = token;
    _isProbingChain = true;
    notifyListeners();

    // item 3-A — the chain probe must honour the user-configured test URL
    // (`appSetting.testUrl`, the same one the delay tests use) instead of
    // silently falling back to the hard-coded gstatic default. Callers that
    // pass an explicit URL still win. `globalState.config` always resolves to a
    // default config (state.dart:46), so this is safe before the app boots.
    final String configuredTestUrl = globalState.config.appSetting.testUrl
        .trim();
    final String? effectiveTestUrl = (testUrl == null || testUrl.isEmpty)
        ? (configuredTestUrl.isEmpty ? null : configuredTestUrl)
        : testUrl;
    try {
      final override = chainProbeOverride;
      final report = override != null
          ? await override(_config)
          : await chainProbeService.probeChain(
              config: _config,
              testUrl: effectiveTestUrl,
              cancelToken: token,
              // 三跳是串行探测、单跳超时 4–5 秒。不把逐跳结果实时推给 UI，
              // 用户就得盯着转圈十几秒才看到第一行。服务层本来就在每跳测完
              // 后回调，这里接上即可，探测语义不变。
              onProgress: (interim) {
                if (generation != _probeGeneration) return;
                _lastProbeReport = interim;
                notifyListeners();
              },
              onHopUpdate: (hop) {
                if (generation != _probeGeneration) return;
                _publishHopProgress(hop);
              },
            );
      // RC.10-C.1 — only the owning probe may publish. A superseded probe's
      // report is stale evidence: it must not overwrite the newer report or
      // write into reliability history for the current chain.
      if (generation == _probeGeneration) {
        _lastProbeReport = report;
        _writeBackProbeResultsToCandidates(report);
      }
      return report;
    } finally {
      // RC.10-C.1 — only the owning probe may clear the busy flag; otherwise a
      // slow predecessor finishing first would report "not probing" while its
      // successor is still running.
      if (generation == _probeGeneration) {
        _isProbingChain = false;
        notifyListeners();
      }
    }
  }

  // ─── Phase 5.x Flap Dampening ────────────────────────────────────────────

  // ─── Phase 5.x Telemetry ──────────────────────────────────────────────────

  void clearTelemetry() {
    chainTelemetryService.clear();
  }

  // ─── Phase 5.x Diagnostics & Support ─────────────────────────────────────

  /// Exports a chain diagnostic report. Full implementation in Phase 5.9-E.1.2+.
  /// P2.5-D: delegates to the REAL [ChainDiagnosticExportService] — the report
  /// is built from this manager's REAL telemetry ([telemetrySnapshot]) and REAL
  /// chain config, and a real Markdown file is written to disk.
  Future<File?> exportChainDiagnosticReport() {
    return chainDiagnosticExportService.exportReport(this);
  }

  // ─── Phase 5.x Support Package ────────────────────────────────────────────

  /// Generates a support package (a real ZIP) through the existing real
  /// service.
  ///
  /// On success the produced package and its real file path are published on
  /// [lastGeneratedPackage] / [lastGeneratedPackagePath]. On failure nothing is
  /// fabricated and the error propagates to the caller (the UI surfaces it).
  Future<void> createSupportPackage() async {
    final package = await chainSupportPackageService.createPackage(this);
    final file = await chainSupportPackageService.exportPackage(package);
    lastGeneratedPackage = package;
    lastGeneratedPackagePath = file.path;
    notifyListeners();
  }

  int get capabilityRevision => _capabilityRevision;

  /// Per-node capability view (nodeName -> profile), built from the REAL profile
  /// config. Empty until [refreshCapabilityProfiles] succeeds.
  Map<String, ProtocolCapabilityProfile> get capabilityProfiles =>
      Map.unmodifiable(_capabilityProfiles);

  /// Test seam: redirects `chain_proxies.json` away from the real
  /// application data directory. `null` in production.
  @visibleForTesting
  static String? configFilePathOverride;

  /// Test seam: redirects `chain_fallback_pool.json` away from the real
  /// application data directory. `null` in production.
  @visibleForTesting
  static String? fallbackPoolFilePathOverride;
  @visibleForTesting
  static String? reliabilityStatsFilePathOverride;

  /// Runs the real chain probe for the node that currently occupies [role].
  ///
  /// The runtime only supports probing the **configured chain**, so that is the
  /// probe this entry performs — the node card offers the button only for the
  /// node that currently occupies [role], and the chain probe is what produces
  /// that node's hop result. Results flow through the existing write-back
  /// ([_writeBackProbeResultsToCandidates]), which attributes each hop to the
  /// matching pool candidate by name; nothing is fabricated and no other node is
  /// credited.
  ///
  /// A probe already in flight is never restarted, so a repeated trigger cannot
  /// record the same probe twice.
  Future<void> testSingleProxy({
    required String nodeName,
    required FallbackCandidateRole role,
  }) async {
    final current = switch (role) {
      FallbackCandidateRole.entry => _config.effectiveHop1,
      FallbackCandidateRole.relay => _config.hop2Node,
      FallbackCandidateRole.exit => _config.effectiveExitNode,
    };
    // The caller's node no longer occupies this hop: there is nothing to probe,
    // and probing the chain would attribute another node's result to it.
    if (current.trim() != nodeName.trim()) return;
    if (_isProbingChain) return;
    await probeCurrentChain();
  }

  List<String>? _availableProxyNames() {
    // `null` means "do not filter by available names". When the app is not
    // booted (unit tests), there is no AppController to read groups from.
    if (!globalState.hasAppController) return null;
    try {
      final groups = globalState.appController.ref.read(groupsProvider);
      return groups.expand((g) => g.all.map((p) => p.name)).toList();
    } catch (_) {
      // The group view is not readable (e.g. a torn-down ProviderScope).
      // `null` degrades to "do not filter" rather than aborting the caller; a
      // torn-down group view must not prevent hop validation from returning.
      return null;
    }
  }

  /// Read-only view of the node names currently available for chain hops.
  ///
  /// Exposes the names read by [_availableProxyNames]: every proxy in the live
  /// group view, which is also what the node picker offers. B3's hop UI needs
  /// it to run [ChainTopologyValidator.validate] against the real node set
  /// before a hop is written.
  ///
  /// `null` means the set could not be read (app not booted, or the group view
  /// is not readable). Callers must treat that as "availability unknown" — not
  /// as "every node is available" — and refuse to report success.
  List<String>? get availableProxyNames => _availableProxyNames();

  void _scheduleReliabilityPersist() {
    _reliabilityPersistDirty = true;
    if (!_initialized) return;
    _reliabilityPersistTimer?.cancel();
    _reliabilityPersistTimer = Timer(const Duration(seconds: 2), () {
      _reliabilityPersistTimer = null;
      unawaited(flushReliabilityStats());
    });
  }

  Future<bool> flushReliabilityStats() async {
    _reliabilityPersistTimer?.cancel();
    _reliabilityPersistTimer = null;
    _reliabilityPersistDirty = false;
    try {
      final overridePath = reliabilityStatsFilePathOverride;
      String filePath;
      if (overridePath != null) {
        filePath = overridePath;
      } else {
        final resolved = await _getReliabilityStatsFilePath();
        if (resolved == null) return true;
        filePath = resolved;
      }

      final mapToSave =
          <
            FallbackCandidateRole,
            Map<String, Map<String, ChainReliabilityStats>>
          >{};
      mapToSave[FallbackCandidateRole.entry] = {
        for (var c in _fallbackPool.entryCandidates)
          c.nodeName: c.statsByContext,
      };
      mapToSave[FallbackCandidateRole.relay] = {
        for (var c in _fallbackPool.relayCandidates)
          c.nodeName: c.statsByContext,
      };
      mapToSave[FallbackCandidateRole.exit] = {
        for (var c in _fallbackPool.exitCandidates)
          c.nodeName: c.statsByContext,
      };

      const service = ChainReliabilityStatsPersistence();
      return await service.save(filePath, mapToSave);
    } catch (e) {
      commonPrint.log(
        'ChainProxyManager: Failed to flush reliability stats: $e',
      );
      return false;
    }
  }

  Future<void> refreshCapabilityProfiles() async {
    if (_disposed) return;
    // P1.2-K3 (S1): a new capability view version begins here. Probes started
    // against the previous view must not write back into this one.
    final generation = ++_capabilityViewGeneration;
    try {
      final targets = <dynamic>[];

      if (capabilityProbeSourceOverride != null) {
        targets.addAll(capabilityProbeSourceOverride!);
      } else {
        final currentProfileId = globalState.config.currentProfileId;
        if (currentProfileId == null || currentProfileId.isEmpty) return;

        final configMap = await globalState.getProfileConfig(currentProfileId);
        final proxies = configMap['proxies'];
        if (proxies is! List) return;
        targets.addAll(proxies);
      }

      if (_disposed || generation != _capabilityViewGeneration) return;
      final currentNames = <String>{};
      for (final proxy in targets) {
        if (proxy is! Map) continue;
        final nodeName = proxy['name']?.toString() ?? '';
        if (nodeName.isEmpty) continue;
        currentNames.add(nodeName);

        final capability = ChainCapabilityService.getCapability(proxy);
        _capabilityProfiles[nodeName] = capability;
      }

      // The capability view mirrors the current config. Removing disappeared
      // nodes keeps picker metadata current and prevents unbounded retention.
      _capabilityProfiles.removeWhere(
        (name, _) => !currentNames.contains(name),
      );

      _capabilityRevision++;
      notifyListeners();

      unawaited(_startRuntimeCapabilityProbes(targets));
    } catch (e) {
      // Best-effort by contract: a core/read failure here must never break the
      // caller (`_reloadRuntimeConfig`), nor surface as an unhandled async error
      // from the fire-and-forget call in `init()`. The previous capability view
      // is deliberately left untouched.
      commonPrint.log(
        'ChainProxyManager: refreshCapabilityProfiles failed: $e',
      );
    }
  }

  Future<void> _startRuntimeCapabilityProbes(List<dynamic> targets) async {
    // P1.2-G3 (K1): bound the fan-out. The previous `for` + `unawaited` fired
    // one probe per node at once, so the in-flight count grew linearly with the
    // subscription size (hundreds of simultaneous native `getDelay` calls on
    // startup). Reuse the governor the UI delay test already honours
    // (`ProxiesStyle.concurrencyLimit`) and the existing `Iterable.batch`
    // helper — no new concurrency primitive is introduced.
    //
    // Per-node single-flight is unchanged: a node already in flight is filtered
    // out *before* the batches are formed.
    //
    // P1.2-K3 (S1): every probe in this batch belongs to the capability view
    // that is current *now*; a later `refreshCapabilityProfiles` invalidates it.
    final generation = _capabilityViewGeneration;
    final pending = <Map<dynamic, dynamic>>[];
    for (final proxy in targets) {
      if (proxy is! Map) continue;
      final nodeName = proxy['name']?.toString() ?? '';
      if (nodeName.isEmpty) continue;
      if (_capabilityProbesInFlight.contains(nodeName)) continue;
      _capabilityProbesInFlight.add(nodeName);
      pending.add(proxy);
    }

    final configuredLimit = globalState.config.proxiesStyle.concurrencyLimit;
    final limit = configuredLimit.clamp(1, maxConcurrentDelayTests);

    // Still fire-and-forget for the caller (`unawaited` at the call site):
    // awaiting batch-by-batch does not delay `refreshCapabilityProfiles`.
    for (final batch in pending.batch(limit)) {
      // P1.2-K3 (S2): a disposed manager must not start further batches. This
      // cannot cancel the probes already in flight (a native `getDelay` call is
      // not cancellable) — it only stops *new* ones from being issued.
      if (_disposed) break;
      var capabilityChanged = false;
      await Future.wait(
        batch.map((proxy) async {
          final nodeName = proxy['name']?.toString() ?? '';
          try {
            final profile = await ChainCapabilityProbeService.probeAndVerify(
              proxy,
              timeout: capabilityProbeTimeout,
            );
            if (_disposed) return;
            // P1.2-K3 (S1): the capability view was rebuilt while this probe was
            // in flight. The result describes the *previous* config (including its
            // declared `udp`), so writing it back by node name would overwrite the
            // new baseline — discard it instead.
            if (generation != _capabilityViewGeneration) return;
            // Only a probe that actually changed the capability view may bump
            // the revision. An inconclusive probe (e.g. a failed/timeout probe
            // that returns the unchanged `unknown` baseline) must not churn the
            // ranking with a phantom state change.
            final current = _capabilityProfiles[nodeName];
            final changed =
                current == null ||
                current.tcp.evidence != profile.tcp.evidence ||
                current.tls.evidence != profile.tls.evidence ||
                current.udp.evidence != profile.udp.evidence;
            if (!changed) return;
            _capabilityProfiles[nodeName] = profile;
            _capabilityRevision++;
            capabilityChanged = true;
          } catch (_) {
          } finally {
            _capabilityProbesInFlight.remove(nodeName);
          }
        }),
      );
      if (capabilityChanged &&
          !_disposed &&
          generation == _capabilityViewGeneration) {
        notifyListeners();
      }
    }
  }

  Future<void> updateFallbackPool(
    ChainFallbackPool Function(ChainFallbackPool) updater,
  ) async {
    _fallbackPool = updater(_fallbackPool);
    notifyListeners();
    await _persistFallbackPool();
    _scheduleReliabilityPersist();
    // RC.11-C1: a pool update may change when saved latency evidence expires.
    _scheduleFreshnessTick();
  }

  /// Records one observation of [nodeName] from outside the chain probe.
  ///
  /// A delay test that succeeded is evidence the node answers, which is the same
  /// thing the chain probe records when a hop reports healthy - not a guess. It
  /// is only applied to nodes already in the saved diagnostics metadata.
  /// Measuring a node does not add it or change the active route.
  ///
  /// Returns true when a candidate was found and updated.
  Future<bool> recordNodeObservation(
    String nodeName, {
    required bool success,
  }) async {
    final name = nodeName.trim();
    if (name.isEmpty) return false;

    var updated = false;
    await updateFallbackPool((pool) {
      List<ChainFallbackCandidate> apply(List<ChainFallbackCandidate> list) {
        return [
          for (final c in list)
            if (c.nodeName == name)
              (() {
                updated = true;
                final context = networkFingerprintProvider
                    .getCurrentFingerprint();
                final stats =
                    (c.statsByContext[context] ??
                            ChainReliabilityStats.initial(
                              networkFingerprint: context,
                            ))
                        .recordEvent(
                          isSuccess: success,
                          now: DateTime.now(),
                          lambda: ChainReliabilityStats.decayLambda,
                        );
                final map = Map<String, ChainReliabilityStats>.from(
                  c.statsByContext,
                );
                map[context] = stats;
                return c.copyWith(statsByContext: map);
              })()
            else
              c,
        ];
      }

      return pool.copyWith(
        entryCandidates: apply(pool.entryCandidates),
        relayCandidates: apply(pool.relayCandidates),
        exitCandidates: apply(pool.exitCandidates),
      );
    });
    return updated;
  }

  /// 把一次链路探测的结果**按节点名**归属到 fallback pool 的候选上。
  ///
  /// **P1.3-C1 — 写入边界（重要，勿误解为「候选状态的统一回写」）**：
  ///  * 本函数累积 `statsByContext`（reliability 样本，按当前 network
  ///    fingerprint 分桶），并在探测到有效延迟时发布 `nodeLatency`；
  ///  * `candidate.health` / `candidate.latencyMs` /
  ///    `candidate.lastChecked` are legacy fields and are not updated by the
  ///    current production probe path;
  ///  * **覆盖范围**：`report.hops` 只包含**当前生效链路**的跳（最多 3 跳），
  ///    因此一次回写最多命中 ≤3 个候选；pool 内其余候选**不会**因健康检查而更新。
  ///
  /// 完整的 latency / health 统一状态（**谁拥有**该值、覆盖哪些候选、粒度是
  /// 单跳还是链总、以及 timestamp / fingerprint 生命周期）在当前生产路径中
  /// **未覆盖**，需要在 **P1.3-C Score Model Evolution** 中统一设计，
  /// 而不是在本函数内补写字段。
  void _writeBackProbeResultsToCandidates(
    ChainProbeReport report, {
    FallbackCandidateRole? role,
  }) {
    if (_probeCancelToken?.isCancelled == true) return;
    // A cancelled probe carries no evidence about the chain, so it must not
    // move the reliability counters. The cancel may be carried by the report
    // itself (the probe observed the token) rather than by our token.
    if (report.isCancelled ||
        report.healthStatus == ChainHealthStatus.cancelled) {
      return;
    }

    final now = DateTime.now();

    List<ChainFallbackCandidate> processCandidates(
      List<ChainFallbackCandidate> candidates,
      FallbackCandidateRole currentRole,
    ) {
      if (role != null && currentRole != role) return candidates;

      return candidates.map((c) {
        HopProbeState? matchedHop;
        for (final h in report.hops) {
          if (h.nodeName == c.nodeName) {
            matchedHop = h;
            break;
          }
        }
        if (matchedHop == null) return c;

        // P2.2: reliability samples are keyed by the CURRENT network
        // fingerprint, so a transport change routes later samples into a new
        // context instead of merging every network into one bucket.
        final context = networkFingerprintProvider.getCurrentFingerprint();

        // Record this observation consistently, independent of which current
        // probe path observed the node.
        final bool? isSuccess = switch (matchedHop.healthStatus) {
          ChainHealthStatus.healthy || ChainHealthStatus.degraded => true,
          ChainHealthStatus.failed || ChainHealthStatus.unavailable => false,
          // unknown / checking / cancelled carry no evidence — recording either
          // outcome would fabricate a sample.
          _ => null,
        };
        if (isSuccess == null) return c;

        final newStats =
            (c.statsByContext[context] ??
                    ChainReliabilityStats.initial(networkFingerprint: context))
                .recordEvent(
                  isSuccess: isSuccess,
                  now: now,
                  lambda: ChainReliabilityStats.decayLambda,
                );
        final newMap = Map<String, ChainReliabilityStats>.from(
          c.statsByContext,
        );
        newMap[context] = newStats;

        // Publish the probe's measured hop latency so the picker and card show
        // an observation for this node. Its own
        // hop latency is exactly the number those views want, so publish it
        // here, tagged with the network context it was measured on.
        final int? hopLatency = matchedHop.latencyMs;
        final LatencyState? nodeLatency =
            (hopLatency == null || hopLatency <= 0)
            ? null
            : LatencyState(
                latencyMs: hopLatency,
                scope: LatencyScope.node,
                source: LatencySource.probe,
                testedAt: matchedHop.testedAt ?? now,
                fingerprint: context,
              );

        return c.copyWith(
          statsByContext: newMap,
          nodeLatency: nodeLatency ?? c.nodeLatency,
        );
      }).toList();
    }

    _fallbackPool = _fallbackPool.copyWith(
      entryCandidates: processCandidates(
        _fallbackPool.entryCandidates,
        FallbackCandidateRole.entry,
      ),
      relayCandidates: processCandidates(
        _fallbackPool.relayCandidates,
        FallbackCandidateRole.relay,
      ),
      exitCandidates: processCandidates(
        _fallbackPool.exitCandidates,
        FallbackCandidateRole.exit,
      ),
    );

    notifyListeners();
    _scheduleReliabilityPersist();
    // P10 — this is the third pool-write path (`setFallbackPool` and
    // `updateFallbackPool` already do this). A probe hands candidates a fresh
    // `nodeLatency`, which changes when their observation stops being trusted;
    // without re-arming, a pool that had no gated observation at `init()`
    // never arms a tick at all, and `stateVersion` never advances when the
    // sample ages out — the ranking keeps using a stale trust level.
    _scheduleFreshnessTick();
  }

  /// Whether a reliability sample is awaiting persistence.
  ///
  /// Reflects the real internal state (see [_reliabilityPersistDirty]); it is
  /// never a constant.
  bool get hasPendingReliabilityPersist => _reliabilityPersistDirty;

  /// Adds a candidate to the fallback pool by node name + role.
  ///
  /// Idempotent: adding the same [nodeName] under the same [role] twice leaves
  /// a single entry. A blank / whitespace-only node name is ignored.
  Future<void> addFallbackCandidate({
    required String nodeName,
    required FallbackCandidateRole role,
  }) async {
    final name = nodeName.trim();
    if (name.isEmpty) return;
    await updateFallbackPool((pool) {
      final candidates = _candidatesForRole(pool, role);
      if (candidates.any((c) => c.nodeName == name)) return pool;
      candidates.add(ChainFallbackCandidate(nodeName: name, role: role));
      return _withReplacedRoleCandidates(pool, role, candidates);
    });
  }

  List<ChainFallbackCandidate> _candidatesForRole(
    ChainFallbackPool pool,
    FallbackCandidateRole role,
  ) {
    if (role == FallbackCandidateRole.entry) {
      return List.from(pool.entryCandidates);
    }
    if (role == FallbackCandidateRole.relay) {
      return List.from(pool.relayCandidates);
    }
    if (role == FallbackCandidateRole.exit) {
      return List.from(pool.exitCandidates);
    }
    return [];
  }

  ChainFallbackPool _withReplacedRoleCandidates(
    ChainFallbackPool pool,
    FallbackCandidateRole role,
    List<ChainFallbackCandidate> candidates,
  ) {
    if (role == FallbackCandidateRole.entry) {
      return pool.copyWith(entryCandidates: candidates);
    }
    if (role == FallbackCandidateRole.relay) {
      return pool.copyWith(relayCandidates: candidates);
    }
    if (role == FallbackCandidateRole.exit) {
      return pool.copyWith(exitCandidates: candidates);
    }
    return pool;
  }

  /// Removes a candidate. Only the matching role bucket is touched — the same
  /// node name may legitimately exist under another role.
  Future<void> removeFallbackCandidate({
    required String nodeName,
    required FallbackCandidateRole role,
  }) async {
    await updateFallbackPool((pool) {
      final candidates = _candidatesForRole(pool, role);
      candidates.removeWhere((c) => c.nodeName == nodeName);
      return _withReplacedRoleCandidates(pool, role, candidates);
    });
  }

  /// Toggles `enabled` on the matching candidate.
  Future<void> setFallbackCandidateEnabled({
    required String nodeName,
    required FallbackCandidateRole role,
    required bool enabled,
  }) async {
    await updateFallbackPool((pool) {
      final candidates = _candidatesForRole(pool, role);
      final index = candidates.indexWhere((c) => c.nodeName == nodeName);
      if (index != -1) {
        candidates[index] = candidates[index].copyWith(enabled: enabled);
        return _withReplacedRoleCandidates(pool, role, candidates);
      }
      return pool;
    });
  }

  /// Moves a candidate between role buckets and re-tags its `role` field.
  Future<void> setFallbackCandidateRole({
    required String nodeName,
    required FallbackCandidateRole fromRole,
    required FallbackCandidateRole toRole,
  }) async {
    if (fromRole == toRole) return;
    await updateFallbackPool((pool) {
      final fromCandidates = _candidatesForRole(pool, fromRole);
      final index = fromCandidates.indexWhere((c) => c.nodeName == nodeName);
      if (index != -1) {
        final candidate = fromCandidates.removeAt(index);
        final toCandidates = _candidatesForRole(pool, toRole);
        if (!toCandidates.any((c) => c.nodeName == nodeName)) {
          toCandidates.add(candidate.copyWith(role: toRole));
        }
        return _withReplacedRoleCandidates(
          _withReplacedRoleCandidates(pool, fromRole, fromCandidates),
          toRole,
          toCandidates,
        );
      }
      return pool;
    });
  }

  @visibleForTesting
  void applyRestoredReliabilityStatsForTest(
    Map<FallbackCandidateRole, Map<String, Map<String, ChainReliabilityStats>>>
    loaded,
  ) {
    _fallbackPool = _fallbackPool.copyWith(
      entryCandidates: _injectStats(
        _fallbackPool.entryCandidates,
        loaded[FallbackCandidateRole.entry],
      ),
      relayCandidates: _injectStats(
        _fallbackPool.relayCandidates,
        loaded[FallbackCandidateRole.relay],
      ),
      exitCandidates: _injectStats(
        _fallbackPool.exitCandidates,
        loaded[FallbackCandidateRole.exit],
      ),
    );
  }

  List<ChainFallbackCandidate> _injectStats(
    List<ChainFallbackCandidate> candidates,
    Map<String, Map<String, ChainReliabilityStats>>? stats,
  ) {
    if (stats == null) return candidates;
    return candidates.map((c) {
      final nodeStats = stats[c.nodeName];
      if (nodeStats != null) {
        return c.copyWith(statsByContext: nodeStats);
      }
      return c;
    }).toList();
  }
}

final chainProxyManager = ChainProxyManager();
