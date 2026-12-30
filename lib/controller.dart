import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart' show AndroidClashInterface;
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/helper/helper.dart';

import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/plugins/service.dart' as vpn_service;
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/common.dart';
import 'package:fluxora/views/about/update_install_dialog.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:fluxora/widgets/page_background_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:restart_app/restart_app.dart';
import 'package:synchronized/synchronized.dart';
import 'package:tray_manager/tray_manager.dart';

import 'package:wakelock_plus/wakelock_plus.dart';

import 'common/archive.dart' show restoreBackupFiles;
import 'common/atomic_file.dart';
import 'common/backup_archive.dart';
import 'common/backup_restore_preview.dart';
import 'common/backup_secret_policy.dart';
import 'common/backup_transaction.dart';
import 'common/config_diff.dart';
import 'common/common.dart';
import 'common/quick_control_window.dart';
import 'common/startup_cancellation.dart';
import 'common/subscription_changes.dart';
import 'common/startup_timing.dart';
import 'common/external_control.dart';
import 'common/flclash_database_extractor.dart';
import 'common/profile_recovery.dart';
import 'common/node_overrides.dart';
import 'manager/chain_proxy_manager.dart';
import 'manager/profile_chain_manager.dart';
import 'manager/mesh_manager.dart';
import 'services/core_health_service.dart';
import 'services/config_history.dart';
import 'services/profile_sync.dart';
import 'services/network_environment.dart';
import 'services/network_fingerprint_provider.dart';
import 'services/system_proxy_readback.dart';
import 'services/tun_readback.dart';
import 'models/network_environment.dart';
import 'models/models.dart';
import 'views/profiles/override_profile.dart';

@visibleForTesting
bool shouldStartAfterAppRecovery({
  required bool hasProfile,
  required bool isRunning,
  required bool autoRun,
  required bool needsRecovery,
}) => hasProfile && (isRunning || autoRun || needsRecovery);

@visibleForTesting
EnvironmentValue vpnEnvironmentValueFromRunState(String? state) =>
    switch (state) {
      'START' => EnvironmentValue.running,
      'PENDING' => EnvironmentValue.pending,
      'STOP' => EnvironmentValue.stopped,
      _ => EnvironmentValue.unknown,
    };

@visibleForTesting
EnvironmentValue environmentValueFromProxyMode(Mode mode) => switch (mode) {
  Mode.rule => EnvironmentValue.rule,
  Mode.global => EnvironmentValue.global,
  Mode.direct => EnvironmentValue.direct,
};

class AppController {
  static int _nextEnvironmentSession = 0;

  int? lastProfileModified;

  /// P2.6-D: the context this controller navigates / shows dialogs with.
  ///
  /// It starts as the `Application` widget context (set in `initState`, so that
  /// `globalState.appController` — and therefore `globalState.isInit` — is valid
  /// from the very first frame) and is re-targeted **once** from
  /// `ApplicationState._initApp` at the mounted navigator context, which is the
  /// only one with a `Navigator` / `Theme` above it.
  ///
  /// Deliberately non-final: the application lifecycle must own exactly **one**
  /// `AppController`, so the context is rebound rather than the controller
  /// rebuilt (see [rebindContext]).
  BuildContext context;

  final WidgetRef _ref;
  WidgetRef get ref => _ref;

  Timer? _wakelockSyncTimer;
  Future<void>? _initializationFuture;
  bool _coreStateSyncPending = false;
  Completer<void>? _exitLock;
  final Lock _coreLifecycleLock = Lock(reentrant: true);
  bool _publishingDnsOverride = false;
  bool get publishingDnsOverride => _publishingDnsOverride;
  bool _publishingProfileRollback = false;
  bool get publishingProfileRollback => _publishingProfileRollback;
  int _backgroundLoadVersion = 0;
  String? _pendingStartupProfileId;
  bool _pendingStartupDelayRetry = false;
  int? _groupsRefreshGeneration;

  int _updateGroupsRetryCount = 0;
  int? _updatingGroupsGeneration;
  Timer? _updateGroupsRetryTimer;
  int _coreGeneration = 0;
  int get delayConfigGeneration => _coreGeneration;
  RuleUndo? pendingRuleUndo;
  bool get canTestProxyDelay =>
      !_disposed &&
      _cancelStart == null &&
      !_ref.read(isRestartingCoreProvider) &&
      _ref.read(connectionTargetProvider) == null &&
      _ref.read(initProvider);
  int _groupDelayGeneration = 0;
  int get groupDelayGeneration => _groupDelayGeneration;
  ({int mixedPort, ExternalControllerStatus controller})? _appliedPortSettings;
  String? _appliedProfileId;
  bool canTestProfileDelay(String profileId) =>
      canTestProxyDelay &&
      _ref.read(currentProfileIdProvider) == profileId &&
      (_appliedProfileId == null || _appliedProfileId == profileId);
  // null marks an individual probe. A newer probe takes ownership immediately.
  final Map<DelayTestTarget, String?> _manualDelayTargets = {};
  final Map<DelayTestTarget, int> _activeDelayBatchTargets = {};
  final Map<DelayTestTarget, int> _backgroundTimeoutCounts = {};
  final _updatingProfileIds =
      <
        String,
        ({
          String requestKey,
          bool validate,
          bool Function() isCurrent,
          void Function() requestInsights,
          Future<SubscriptionChangeSummary?> result,
        })
      >{};
  Timer? _idleGcTimer;
  int _localIpRequest = 0;

  final Future<AuthorizeCode> Function({required bool currentCoreUsesHelper})
  _authorizeCore;
  final int _environmentSession = ++_nextEnvironmentSession;

  AppController(
    this.context,
    WidgetRef ref, {
    Future<AuthorizeCode> Function({required bool currentCoreUsesHelper})?
    authorizeCore,
  }) : _ref = ref,
       _authorizeCore = authorizeCore ?? system.authorizeCore {
    _syncNetworkEnvironmentRuntime();
  }

  void _syncNetworkEnvironmentRuntime() {
    networkEnvironment.bindRuntime(
      session: _environmentSession,
      generation: _coreGeneration,
    );
  }

  void _observeServiceState(bool running) {
    _syncNetworkEnvironmentRuntime();
    networkEnvironment.observe(
      EnvironmentField.service,
      running ? EnvironmentValue.running : EnvironmentValue.stopped,
      source: EnvironmentSource.client,
    );
  }

  bool _disposed = false;
  bool _deferredStartupProfilePreparation = false;
  String? _deferredStartupProfileId;
  int? _deferredStartupCoreGeneration;
  Completer<void>? _startupProfilePreparationCancellation;
  vpn_service.Service? _nativeEventSource;

  void startNativeEventListening() {
    if (_disposed) return;
    final source = vpn_service.service;
    if (identical(source, _nativeEventSource)) return;
    _nativeEventSource?.removeNativeEventCallback(_handleNativeEvent);
    _nativeEventSource = source;
    source?.addNativeEventCallback(_handleNativeEvent);
  }

  /// Releases the UI controller's observers, without stopping the native VPN.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _cancelDeferredStartupProfilePreparation();
    // Dispose the UI-side config read without stopping a native or Core VPN
    // session; a detached preparation must not publish after the controller.
    final preparation = _cancelStart;
    if (preparation != null && !preparation.isCompleted) {
      preparation.complete();
    }
    cancelDelayTests();
    _nativeEventSource?.removeNativeEventCallback(_handleNativeEvent);
    _nativeEventSource = null;
    stopCoreWatchdog();
    stopWakelockAutoRecovery();
    _idleGcTimer?.cancel();
    _cancelConnectionCheck();
    _updateGroupsRetryTimer?.cancel();
    _coreGeneration++;
    _syncNetworkEnvironmentRuntime();
    _backgroundLoadVersion++;
    _groupDelayGeneration++;
    _localIpRequest++;
    globalState.stopUpdateTasks();
  }

  /// P2.6-D: re-targets this controller at [newContext] **without** creating a
  /// new instance.
  ///
  /// Callers must use this instead of `AppController(newContext, ref)`. A second
  /// instance would orphan the first one and split the per-instance guards
  /// (`_coreLifecycleLock`, `_coreGeneration`, `_isUpdatingGroups`,
  /// `_updatingProfileIds`) across two objects, silently breaking the
  /// single-flight and stale-result guarantees they exist to provide.
  void rebindContext(BuildContext newContext) {
    context = newContext;
  }

  DateTime _lastModeChangeTime = DateTime.fromMillisecondsSinceEpoch(0);

  void scheduleIdleGc({Duration delay = const Duration(seconds: 2)}) {
    if (_disposed) return;
    _idleGcTimer?.cancel();
    _idleGcTimer = Timer(delay, () {
      _idleGcTimer = null;
      unawaited(clashCore.requestGc(forceFreeOSMemory: true));
    });
  }

  void setupClashConfigDebounce() {
    debouncer.call(FunctionTag.setupClashConfig, () async {
      await safeRun(() async {
        await setupClashConfig();
      }, needLoading: true);
    });
  }

  void updateClashConfigDebounce() {
    debouncer.call(FunctionTag.updateClashConfig, () async {
      await updateClashConfig();
    });
  }

  void updateGroupsDebounce() {
    debouncer.call(FunctionTag.updateGroups, updateGroups);
  }

  void addCheckIpNumDebounce() {
    debouncer.call(FunctionTag.addCheckIpNum, () {
      _ref.read(checkIpNumProvider.notifier).add();
    });
  }

  void addCheckIp() {
    _ref.read(checkIpNumProvider.notifier).add();
  }

  void applyProfileDebounce({bool silence = false}) {
    debouncer.call(FunctionTag.applyProfile, (silence) {
      applyProfile(silence: silence);
    }, args: [silence]);
  }

  void savePreferencesDebounce() {
    debouncer.call(FunctionTag.savePreferences, savePreferences);
  }

  void selectProxy(String groupName, String proxyName) {
    unawaited(
      changeProxy(groupName: groupName, proxyName: proxyName).catchError((
        Object error,
      ) {
        commonPrint.log('Node selection failed: $error');
        globalState.showNotifier(error.formatError);
      }),
    );
  }

  void _invalidateCoreReads() {
    cancelDelayTests();
    _manualDelayTargets.clear();
    final delays = _ref.read(delayDataSourceProvider);
    if (delays.values.any((values) => values.containsValue(0))) {
      _ref.read(delayDataSourceProvider.notifier).value = {
        for (final entry in delays.entries)
          entry.key: {
            for (final value in entry.value.entries)
              if (value.value != 0) value.key: value.value,
          },
      };
    }
    _invalidateGroupDelays();
    _backgroundTimeoutCounts.clear();
    _coreGeneration++;
    _syncNetworkEnvironmentRuntime();
    _backgroundLoadVersion++;
    _groupsRefreshGeneration = null;
    _discardObservedRoute();
    _pendingStartupDelayRetry = false;
    _pendingStartupProfileId = null;
    lastSpeedTestOutbound = null;
    _updateGroupsRetryTimer?.cancel();
    _updateGroupsRetryTimer = null;
    _updateGroupsRetryCount = 0;
  }

  Future<void> restartCore() {
    _cancelDeferredStartupProfilePreparation();
    return _coreLifecycleLock.synchronized(() async {
      _ref.read(isRestartingCoreProvider.notifier).state = true;
      try {
        await _restartCore();
      } on StartupCancelled {
        // An explicit stop owns cleanup; it must not be reported as failure.
      } catch (err) {
        _reportCoreRestartFailure(err);
        rethrow;
      } finally {
        _ref.read(isRestartingCoreProvider.notifier).state = false;
      }
    });
  }

  Future<void> _restartCore({
    bool setupConfig = true,
    bool refreshData = true,
    bool requireWindowsHelper = false,
  }) => _withCorePreparation((cancellation) async {
    final restartTimer = Stopwatch()..start();
    commonPrint.log('restart core');
    _appliedPortSettings = null;
    _appliedProfileId = null;
    _ref.read(appliedMixedPortProvider.notifier).state = null;
    _invalidateCoreReads();

    final wasRunning = _ref.read(runTimeProvider.notifier).isStart;
    // Read storage here so every restart entry honors the saved mode, including
    // a cold launch before the settings page has initialized its UI state.
    final keepVpnService =
        system.isAndroid &&
        ((await preferences.sharedPreferencesCompleter.future)?.getBool(
              Preferences.restartCoreKeepsServiceKey,
            ) ??
            false);
    if (wasRunning) {
      _stoppingForRestart = !keepVpnService;
      try {
        await globalState.handleStop(!keepVpnService);
        _ref.read(runTimeProvider.notifier).value = null;
        if (!keepVpnService) {
          // Android 的 VpnService 不会在 stopVpn() 返回时立刻消失：紧接着
          // startVpn() 会撞上还没拆完的旧会话，表现就是"重启后服务起不来"，
          // 偶尔能成是因为那一次拆得够快。等它真的停了再继续。
          for (var i = 0; i < 15; i++) {
            if (!await globalState.isVpnServiceRunning()) break;
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
      } finally {
        _stoppingForRestart = false;
      }
    }
    if (system.isAndroid) {
      await clashCore.closeConnections();
      // Bettbox 在这里多刷一次 fake-ip：不刷的话旧映射会留下来，新内核起来
      // 之后解析仍然指向已经失效的连接，表现就是"重启完还是不通"。
      await clashCore.flushFakeIP();
      await clashCore.flushDnsCache();
      if (wasRunning) {
        // 给系统一点时间真正拆掉 TUN。Bettbox 用的是固定 500ms，这里保留
        // 同样的下限，再叠加前面的状态轮询。
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
    if (system.isDesktop) {
      lastProfileModified = null;
      await clashService!.reStart(requireHelper: requireWindowsHelper);
    }
    await _initCore();
    checkStartupCancellation(cancellation);

    final configured = setupConfig
        ? await _setupCoreConfig(
            requireRequestedTun: wasRunning,
            preferCachedProviderNodes: true,
            cancellation: cancellation,
          )
        : false;
    if (wasRunning && setupConfig && !configured) {
      throw StateError(appLocalizations.checkOrAddProfile);
    }
    if (refreshData && configured && !wasRunning) {
      await updateGroups();
      await updateProviders();
      scheduleIdleGc();
    }

    if (wasRunning) {
      // Android already retries establishment inside the native start request.
      for (var attempt = 0; attempt < 3; attempt++) {
        try {
          await globalState.handleStart(
            tasks: [updateRunTime, updateTraffic],
            includeVpnService: !keepVpnService,
            vpnStartTimeout: const Duration(seconds: 15),
            cancellation: cancellation,
          );
          checkStartupCancellation(cancellation);
          break;
        } catch (e) {
          checkStartupCancellation(cancellation);
          commonPrint.log(
            'restartCore: start attempt ${attempt + 1} failed: $e',
          );
          if (system.isAndroid || attempt == 2) rethrow;
          await Future.delayed(const Duration(milliseconds: 400));
        }
      }
      if (_ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      commonPrint.log(
        'Core restart restored the VPN tunnel in ${restartTimer.elapsedMilliseconds} ms',
      );
      _scheduleCheckIpRefresh();
      if (system.isDesktop && _ref.read(realTunEnableProvider)) {
        unawaited(_observeTun());
      }
      if (refreshData && configured) {
        final version = _backgroundLoadVersion;
        // A detached refresh must not inherit the reentrant restart lock.
        Zone.root.run(() => unawaited(_refreshCoreDataAfterRestart(version)));
      } else {
        _backgroundLoad();
      }
    }
  });

  Future<void> _refreshCoreDataAfterRestart(int version) async {
    bool isCurrent() => context.mounted && version == _backgroundLoadVersion;
    try {
      await _coreLifecycleLock.synchronized(() async {
        if (isCurrent()) await _updateGroups();
      });
      if (!isCurrent()) return;
      final providers = await clashCore.getExternalProviders();
      if (!isCurrent()) return;
      _ref.read(providersProvider.notifier).value = providers;
      scheduleIdleGc();
    } catch (error) {
      commonPrint.log('Core restart background refresh failed: $error');
    }
  }

  Future<void> updateStatus(bool isStart) async {
    if (_disposed) return;
    _cancelDeferredStartupProfilePreparation();
    final generation = ++_connectionIntent;
    _ref.read(connectionOperationErrorProvider.notifier).state = null;
    if (!isStart) stopCoreWatchdog();
    final cancellation = _cancelStart;
    if (!isStart && cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
    _ref.read(connectionTargetProvider.notifier).state = isStart;
    if (!isStart &&
        system.isAndroid &&
        (cancellation != null || globalState.isStart)) {
      try {
        await vpn_service.service?.stopVpn().timeout(
          const Duration(seconds: 3),
        );
      } catch (error) {
        commonPrint.log('Immediate Android VPN stop failed: $error');
      }
    }
    await _coreLifecycleLock.synchronized(() async {
      if (_disposed || generation != _connectionIntent) return;
      try {
        await _updateStatus(isStart);
        if (isStart &&
            _watchdogActivated &&
            globalState.isStart &&
            generation == _connectionIntent) {
          startCoreWatchdog();
        }
      } catch (error) {
        if (!_disposed && context.mounted && generation == _connectionIntent) {
          _ref.read(connectionOperationErrorProvider.notifier).state =
              redactDiagnosticText(error.toString());
        }
        rethrow;
      } finally {
        if (!_disposed && context.mounted && generation == _connectionIntent) {
          _ref.read(connectionTargetProvider.notifier).state = null;
          if (isStart) _drainPendingStartupDelayRetry();
        }
      }
    });
  }

  int _connectionIntent = 0;
  Completer<void>? _cancelStart;
  bool _isStarting = false;
  bool _stoppingForRestart = false;

  // Profile/restart preparation shares the same stop signal as cold startup.
  // Only reads are interruptible; publication and native apply stay serialized.
  Future<T> _withCorePreparation<T>(
    Future<T> Function(Completer<void>) action, {
    Completer<void>? cancellation,
  }) async {
    final previous = _cancelStart;
    final preparation = previous ?? cancellation ?? Completer<void>();
    _cancelStart = preparation;
    try {
      if (_ref.read(connectionTargetProvider) == false) {
        throw const StartupCancelled();
      }
      checkStartupCancellation(preparation);
      return await action(preparation);
    } finally {
      if (identical(_cancelStart, preparation)) _cancelStart = previous;
    }
  }

  Future<void> _updateStatus(bool isStart) async {
    if (isStart) {
      if (globalState.isStart) {
        _observeServiceState(true);
        if (!_ref.read(runTimeProvider.notifier).isStart) {
          _ref.read(runTimeProvider.notifier).value = 0;
        }
        unawaited(globalState.startUpdateTasks([updateRunTime, updateTraffic]));
        _scheduleCheckIpRefresh();
        return;
      }
      _isStarting = true;
      final cancellation = Completer<void>();
      _cancelStart = cancellation;
      try {
        await _fastStart(cancellation);
      } on StartupCancelled {
        // A stop request owns cleanup and the next connection intent.
      } finally {
        _cancelStart = null;
        _isStarting = false;
      }
      if (globalState.isStart && !_ref.read(runTimeProvider.notifier).isStart) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      if (globalState.isStart) _observeServiceState(true);
    } else {
      // A refused stop remains retryable, but it is never permission to restart.
      stopCoreWatchdog();
      _invalidateCoreReads();
      _ref.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.untested;
      await globalState.handleStop();
      _observeServiceState(false);
      _ref.read(runTimeProvider.notifier).value = null;
      clashCore.resetTraffic();
      _ref.read(trafficsProvider.notifier).clear();
      _ref.read(totalTrafficProvider.notifier).value = Traffic();
      addCheckIpNumDebounce();
    }
  }

  Future<void> _fastStart(Completer<void> cancellation) async {
    if (_ref.read(currentProfileProvider) == null) {
      throw StateError(appLocalizations.checkOrAddProfile);
    }
    final startupTimer = Stopwatch()..start();
    if (!await _setupCoreConfig(
      requireRequestedTun: true,
      preferCachedProviderNodes: true,
      cancellation: cancellation,
    )) {
      throw StateError(appLocalizations.checkError);
    }
    final configReadyMs = startupTimer.elapsedMilliseconds;
    if (cancellation.isCompleted) return;
    await globalState.handleStart(
      tasks: [updateRunTime, updateTraffic],
      includeVpnService: true,
      cancellation: cancellation,
    );
    final totalStartupMs = startupTimer.elapsedMilliseconds;
    commonPrint.log(
      '[Startup] session=${StartupTiming.session} '
      'stage=vpn_proxy_start_ready config=${configReadyMs}ms '
      'activation=${totalStartupMs - configReadyMs}ms '
      'total=${totalStartupMs}ms',
    );
    if (cancellation.isCompleted) return;
    if (_ref.read(runTimeProvider) == null) {
      _ref.read(runTimeProvider.notifier).value = 0;
    }
    _pendingStartupProfileId = _ref.read(currentProfileIdProvider);
    _scheduleCheckIpRefresh(immediate: true);
    if (system.isDesktop && _ref.read(realTunEnableProvider)) {
      unawaited(_observeTun());
    }
    if (desktopLocalProxyOnly) _loadPendingStartupData();
  }

  bool get desktopLocalProxyOnly => _ref.read(desktopLocalProxyOnlyProvider);

  @visibleForTesting
  Future<bool> Function()? connectionProbeForTest;

  @visibleForTesting
  int connectionCheckAttemptsForTest = 0;

  @visibleForTesting
  bool get canCheckConnectionForTest =>
      _canCheckConnection(_connectionCheckGeneration);

  void _requestStartupDelayRetry() {
    if (_disposed || !context.mounted) return;
    if (!_ref.read(initProvider) ||
        _ref.read(connectionTargetProvider) == true ||
        _cancelStart != null) {
      _pendingStartupDelayRetry = true;
      return;
    }
    if (!canTestProxyDelay) return;
    unawaited(testCurrentProxyDelay(startup: true, onlyIfTimedOut: true));
  }

  void _drainPendingStartupDelayRetry() {
    if (!_pendingStartupDelayRetry || !canTestProxyDelay) return;
    _pendingStartupDelayRetry = false;
    unawaited(testCurrentProxyDelay(startup: true, onlyIfTimedOut: true));
  }

  @visibleForTesting
  void drainPendingStartupDelayRetryForTest() =>
      _drainPendingStartupDelayRetry();

  Timer? _ipRefreshTimer;
  DateTime? _lastRouteAttempt;
  bool _awaitingRoute = false;

  void _discardObservedRoute() {
    _lastRouteAttempt = null;
    _awaitingRoute = false;
    _cancelConnectionCheck();
    _ref.invalidate(connectionProbeChainProvider);
    _ref.invalidate(runtimeDelayProvider);
  }

  int _connectionCheckGeneration = 0;
  HttpClient? _connectionCheckClient;
  ({
    int localPort,
    String host,
    int port,
    String? profileId,
    Mode mode,
    int generation,
    String configuredUrl,
    DateTime at,
  })?
  _probeEndpoint;
  VoidCallback? _resumeConnectionCheck;

  void _cancelConnectionCheck() {
    _connectionCheckGeneration++;
    _probeEndpoint = null;
    _ipRefreshTimer?.cancel();
    _connectionCheckClient?.close(force: true);
    _connectionCheckClient = null;
    if (_resumeConnectionCheck case final resume?) {
      globalState.backgroundMode.removeListener(resume);
      _resumeConnectionCheck = null;
    }
  }

  void refreshConnectionCheck({bool immediate = false}) {
    refreshSystemProxyStatus();
    _scheduleCheckIpRefresh(immediate: immediate);
  }

  /// Observe external proxy changes without taking ownership back or probing
  /// the network. Apply/release operations remain owned by ProxyManager.
  void refreshSystemProxyStatus() {
    if (_disposed ||
        !context.mounted ||
        !system.isWindows ||
        globalState.isExiting ||
        !_ref.read(runTimeProvider.notifier).isStart ||
        !_ref.read(networkSettingProvider).systemProxy ||
        _ref.read(isRestartingCoreProvider) ||
        _ref.read(connectionTargetProvider) != null) {
      return;
    }
    _ref.read(systemProxyAppliedProvider.notifier).state = ProxyOwnership.read()
        ?.sameRouting(
          ProxySnapshot(enable: 1, server: '127.0.0.1:$effectiveMixedPort'),
        );
  }

  void _scheduleCheckIpRefresh({bool immediate = false}) {
    if (_disposed || !context.mounted || globalState.isExiting) return;
    detectionState.invalidate();
    _cancelConnectionCheck();
    final generation = _connectionCheckGeneration;
    _ref.read(connectionCheckProvider.notifier).state =
        immediate &&
            _ref.read(runTimeProvider.notifier).isStart &&
            !desktopLocalProxyOnly
        ? ConnectionCheck.checking
        : ConnectionCheck.untested;
    if (!_ref.read(runTimeProvider.notifier).isStart &&
        _ref.read(connectionTargetProvider) != true) {
      return;
    }
    void refresh() {
      if (!context.mounted ||
          globalState.isExiting ||
          generation != _connectionCheckGeneration) {
        return;
      }
      if (!_ref.read(runTimeProvider.notifier).isStart) return;
      detectionState.startCheck(immediate: true, clearPrevious: true);
      addCheckIpNumDebounce();
      unawaited(_checkConnection(generation));
    }

    if (immediate) {
      refresh();
    } else {
      _ipRefreshTimer = Timer(const Duration(seconds: 1), refresh);
    }
  }

  bool _canCheckConnection(int generation) =>
      !_disposed &&
      context.mounted &&
      !globalState.isExiting &&
      generation == _connectionCheckGeneration &&
      _ref.read(runTimeProvider.notifier).isStart &&
      _ref.read(connectionTargetProvider) != false;

  Future<void> _checkConnection(int generation, {int retries = 0}) async {
    if (!_canCheckConnection(generation)) return;
    if (globalState.backgroundMode.value) {
      // Do not leave startup data waiting on a hidden window or poll in the tray.
      _loadPendingStartupData();
      void resume() {
        if (globalState.backgroundMode.value) return;
        globalState.backgroundMode.removeListener(resume);
        _resumeConnectionCheck = null;
        unawaited(_checkConnection(generation, retries: retries));
      }

      _resumeConnectionCheck = resume;
      globalState.backgroundMode.addListener(resume);
      return;
    }
    connectionCheckAttemptsForTest++;
    _syncNetworkEnvironmentRuntime();
    final environment = networkEnvironment.ticket;
    final routeOnly = desktopLocalProxyOnly;
    if (retries == 0 && !routeOnly) {
      _ref.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.checking;
    }
    final configured = getRealTestUrl(null);
    final port = effectiveMixedPort;
    // A single service can fail while the proxy still works. Alternate only
    // the built-in target, with one request per attempt through the same port.
    final target =
        configured == defaultTestUrl && retries >= 2 && retries.isEven
        ? TargetService.google.testUrl
        : configured;
    final reachable =
        await (connectionProbeForTest?.call() ??
            _probeConnection(target, port));
    if (!_canCheckConnection(generation)) return;
    if (configured != getRealTestUrl(null) || port != effectiveMixedPort) {
      return _checkConnection(generation);
    }
    networkEnvironment.observe(
      EnvironmentField.connection,
      reachable ? EnvironmentValue.success : EnvironmentValue.failure,
      source: EnvironmentSource.detection,
      origin: environment,
    );

    // Android can deliver the successful IP lookup before the dedicated
    // connectivity probe is observed. That request is still an app-owned
    // socket and carries the same Core chain, so use it as a bounded fallback
    // for the home card instead of leaving a usable route blank.
    _recoverObservedRouteFromHistory();

    if (routeOnly) {
      // Local-proxy-only mode must not claim the whole device is connected.
      // Its own request still reveals the route for the configured probe URL,
      // without taking over system proxy or TUN settings.
      if (_ref.read(connectionProbeChainProvider).isNotEmpty) {
        final awaitingStartupData = _pendingStartupProfileId != null;
        _loadPendingStartupData();
        if (!awaitingStartupData) _requestStartupDelayRetry();
        return;
      }
    } else {
      _ref.read(connectionCheckProvider.notifier).state = reachable
          ? ConnectionCheck.reachable
          : retries == 0
          ? ConnectionCheck.checking
          : ConnectionCheck.limited;
    }
    // Prioritize the first connectivity check. A failed short retry still needs
    // the proxy list so the user can choose another node manually.
    final awaitingStartupData = _pendingStartupProfileId != null;
    if (reachable || retries > 0) _loadPendingStartupData();
    if (reachable && !awaitingStartupData && !routeOnly) {
      _requestStartupDelayRetry();
    }
    if (reachable && !routeOnly) return;

    // Long transfers can outlast startup retries. Keep the warning visible
    // until a fresh probe succeeds, backing off while the outage persists.
    final delay = switch (retries) {
      0 => const Duration(milliseconds: 600),
      1 => const Duration(seconds: 10),
      2 => const Duration(seconds: 30),
      3 => const Duration(minutes: 1),
      4 => const Duration(minutes: 2),
      _ => const Duration(minutes: 5),
    };
    _ipRefreshTimer = Timer(delay, () {
      unawaited(_checkConnection(generation, retries: retries + 1));
    });
  }

  // Only the app's own loopback probe socket identifies its rule path. The
  // Android IP lookup is accepted as a bounded fallback because it uses the
  // same app-owned proxy and Core chain. Do not infer it from other
  // applications' most recent connections.
  void observeConnectionProbe(TrackerInfo info) {
    final endpoint = _probeEndpoint;
    if (endpoint == null || _disposed || !context.mounted) {
      _observeAppOwnedRouteFallback(info);
      return;
    }
    if (DateTime.now().difference(endpoint.at) > const Duration(seconds: 10)) {
      _probeEndpoint = null;
      _observeAppOwnedRouteFallback(info);
      return;
    }
    final metadata = info.metadata;
    final destination = InternetAddress.tryParse(metadata.destinationIP);
    final expectedHost = InternetAddress.tryParse(endpoint.host);
    final hostMatches = metadata.host.isNotEmpty
        ? metadata.host.toLowerCase() == endpoint.host
        : expectedHost != null && destination?.address == expectedHost.address;
    if (metadata.sourcePort != endpoint.localPort.toString() ||
        metadata.sourceIP != '127.0.0.1' ||
        metadata.network != 'tcp' ||
        metadata.destinationPort != endpoint.port.toString() ||
        !hostMatches) {
      _observeAppOwnedRouteFallback(info);
      return;
    }
    _probeEndpoint = null;
    if (_ref.read(runTimeProvider) == null ||
        _ref.read(connectionTargetProvider) == false ||
        endpoint.generation != _coreGeneration ||
        endpoint.configuredUrl != getRealTestUrl(null) ||
        endpoint.profileId != _ref.read(currentProfileIdProvider) ||
        endpoint.mode != _ref.read(patchClashConfigProvider).mode ||
        info.chains.isEmpty) {
      return;
    }
    _publishObservedRoute(info.chains);
  }

  bool _isAppOwnedRouteEvidence(TrackerInfo info) {
    if (!system.isAndroid ||
        _disposed ||
        !context.mounted ||
        _ref.read(runTimeProvider) == null ||
        _ref.read(connectionTargetProvider) == false ||
        _ref.read(patchClashConfigProvider).mode != Mode.rule ||
        info.chains.isEmpty) {
      return false;
    }
    final metadata = info.metadata;
    if (metadata.sourceIP != '127.0.0.1' ||
        metadata.network.toLowerCase() != 'tcp' ||
        metadata.destinationPort != '443') {
      return false;
    }
    final process = metadata.process.trim().toLowerCase();
    if (process.isNotEmpty &&
        process != '$packageName.debug' &&
        !process.startsWith('$packageName:') &&
        process != packageName) {
      return false;
    }
    final host = metadata.host.toLowerCase();
    if (host.isEmpty) return false;
    final configuredHost = Uri.tryParse(
      globalState.config.appSetting.networkDetectionUrl,
    )?.host.toLowerCase();
    const fallbackHost = 'get.geojs.io';
    return host == configuredHost || host == fallbackHost;
  }

  void _publishObservedRoute(List<String> chains) {
    if (chains.isEmpty ||
        _disposed ||
        !context.mounted ||
        _ref.read(runTimeProvider) == null ||
        _ref.read(connectionTargetProvider) == false) {
      return;
    }
    _awaitingRoute = false;
    _ref.read(connectionProbeChainProvider.notifier).state = List<String>.from(
      chains,
    );
  }

  void _observeAppOwnedRouteFallback(TrackerInfo info) {
    if (_isAppOwnedRouteEvidence(info)) {
      _publishObservedRoute(info.chains);
    }
  }

  void _recoverObservedRouteFromHistory() {
    if (_ref.read(connectionProbeChainProvider).isNotEmpty) return;
    final attempt = _lastRouteAttempt;
    if (attempt == null) return;
    final oldest = attempt.subtract(const Duration(seconds: 15));
    final newest = DateTime.now().add(const Duration(seconds: 1));
    final requests = _ref.read(requestsProvider).list;
    for (final info in requests.reversed) {
      if (info.hasKnownStart &&
          !info.start.isBefore(oldest) &&
          !info.start.isAfter(newest) &&
          _isAppOwnedRouteEvidence(info)) {
        _publishObservedRoute(info.chains);
        return;
      }
    }
  }

  Future<bool> _probeConnection(String target, int port) async {
    final uri = Uri.tryParse(target);
    if (uri == null) return false;
    // Snapshot at dispatch. A connection may open after a profile change.
    final generation = _coreGeneration;
    final profileId = _ref.read(currentProfileIdProvider);
    final mode = _ref.read(patchClashConfigProvider).mode;
    final configuredUrl = getRealTestUrl(null);
    _lastRouteAttempt = DateTime.now();
    _awaitingRoute = mode == Mode.rule;
    _probeEndpoint = null;
    final client = _connectionCheckClient = HttpClient();
    try {
      return await probeProxyConnection(
        client,
        uri,
        port,
        onConnected: (localPort) {
          // The alternate reachability check may match a different rule.
          if (!identical(_connectionCheckClient, client) ||
              target != configuredUrl) {
            return;
          }
          _probeEndpoint = (
            localPort: localPort,
            host: uri.host,
            port: uri.port,
            profileId: profileId,
            mode: mode,
            generation: generation,
            configuredUrl: configuredUrl,
            at: DateTime.now(),
          );
        },
      );
    } finally {
      if (identical(_connectionCheckClient, client)) {
        _connectionCheckClient = null;
      }
    }
  }

  void _loadPendingStartupData() {
    final profileId = _pendingStartupProfileId;
    _pendingStartupProfileId = null;
    if (profileId == null ||
        !context.mounted ||
        globalState.isExiting ||
        profileId != _ref.read(currentProfileIdProvider) ||
        !_ref.read(runTimeProvider.notifier).isStart ||
        _ref.read(connectionTargetProvider) == false) {
      return;
    }
    _backgroundLoad();
  }

  void _backgroundLoad() {
    final version = ++_backgroundLoadVersion;
    final generation = _coreGeneration;
    final profileId = _ref.read(currentProfileIdProvider);
    bool isCurrent() =>
        context.mounted &&
        !globalState.isExiting &&
        version == _backgroundLoadVersion &&
        generation == _coreGeneration &&
        profileId == _ref.read(currentProfileIdProvider) &&
        _ref.read(runTimeProvider.notifier).isStart &&
        _ref.read(connectionTargetProvider) != false;

    Future<void>(() async {
      try {
        if (!isCurrent()) return;
        final providers = await clashCore.getExternalProviders();
        if (!isCurrent()) return;
        _ref.read(providersProvider.notifier).value = providers;
        List<Group> groups = [];
        for (var attempt = 0; attempt < 3; attempt++) {
          if (attempt > 0) {
            await Future.delayed(Duration(milliseconds: 200 * attempt));
          }
          if (!isCurrent()) return;
          groups = await clashCore.getProxiesGroups(
            preloadedProviders: providers,
          );
          if (groups.isNotEmpty) break;
        }
        if (!isCurrent()) return;

        if (groups.isNotEmpty) {
          _ref.read(groupsProvider.notifier).value = groups;
          _groupsRefreshGeneration = generation;
          if (_ref.read(connectionCheckProvider) == ConnectionCheck.reachable ||
              (desktopLocalProxyOnly &&
                  _ref.read(connectionProbeChainProvider).isNotEmpty)) {
            _requestStartupDelayRetry();
          }
        }
      } catch (e) {
        commonPrint.log('Background load error: $e');
      }
    });
  }

  Future<bool> _setupCoreConfig({
    Profile? profile,
    bool requireRequestedTun = false,
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
  }) async {
    var currentProfile = profile ?? _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      return false;
    }
    // item 6 — the port probe belongs here: this runs before the core takes the
    // port, so "occupied" can only mean someone else. It used to live in
    // _updateClashConfig behind `!isStart`, but the start path calls
    // handleStart() (which sets runTime) before that, so the guard was always
    // false and the fallback never happened.
    final patchConfig = _ref.read(patchClashConfigProvider);
    // Reuse ports only after this controller has successfully applied the same settings.
    if (!globalState.isStart ||
        _appliedPortSettings?.mixedPort != patchConfig.mixedPort) {
      await _resolveMixedPortFallback();
    }
    // The HTTP controller remains bound while the VPN listeners are stopped.
    // Only a fresh Core or changed settings need another collision check.
    if (_appliedPortSettings?.controller != patchConfig.externalController) {
      await _resolveExternalControllerFallback();
    }
    if (!await currentProfile.check() && currentProfile.url.isNotEmpty) {
      // Startup applies this config immediately, so publish through the
      // guarded refresh path without scheduling a second Core apply.
      await _refreshProfile(
        currentProfile,
        validate: true,
        applyCurrentConfig: false,
      );
      currentProfile =
          _ref.read(profilesProvider).getProfile(currentProfile.id) ??
          (throw ProfileSyncSourceException(ProfileSyncStatus.removed));
    }
    checkStartupCancellation(cancellation);
    final targetTun = patchConfig.tun.enable;

    final realTunEnable = await _prepareTun(targetTun);
    checkStartupCancellation(cancellation);
    if (realTunEnable == null) return false;
    if (requireRequestedTun &&
        system.isDesktop &&
        targetTun &&
        !realTunEnable) {
      throw StateError(appLocalizations.tunMismatchOn);
    }

    final realPatchConfig = patchConfig.copyWith.tun(enable: realTunEnable);
    // The setup config is built from the raw patch config, so the session
    // fallback has to be applied here or the core would still get the port that
    // was just found to be taken.
    final fallbackPort = _ref.read(mixedPortFallbackProvider);
    final effectivePatchConfig = fallbackPort == null
        ? realPatchConfig
        : realPatchConfig.copyWith(mixedPort: fallbackPort);
    final setupTimer = Stopwatch()..start();
    commonPrint.log(
      '[Config] prepare start provider_cache=$preferCachedProviderNodes',
    );
    final trace = ConfigTrace();
    final generation = _coreGeneration;
    final params = await globalState.getSetupParams(
      trace: trace,
      pathConfig: effectivePatchConfig,
      profile: currentProfile,
      preferCachedProviderNodes: preferCachedProviderNodes,
      cancellation: cancellation,
    );
    checkStartupCancellation(cancellation);
    final generateMs = setupTimer.elapsedMilliseconds;
    commonPrint.log('[Config] prepared=${generateMs}ms; applying to Core');
    setupTimer.reset();
    final message = await clashCore.setupConfig(params);
    checkStartupCancellation(cancellation);
    commonPrint.log(
      '[Config] generate=${generateMs}ms apply=${setupTimer.elapsedMilliseconds}ms',
    );
    if (message.isNotEmpty) {
      final tolerable =
          _ref.read(appSettingProvider).tolerateRuleProviderErrors &&
          isRuleProviderOnlyWarning(message);
      if (!tolerable) {
        commonPrint.log('[Core] Setup config failed: $message');
        throw message;
      }
      // Applied, but with rules missing — the user must be able to tell the
      // difference between "all rules loaded" and "some were skipped".
      commonPrint.log('[Core] Applied with ruleset warnings: $message');
      // P1 ⑥ — surface it to the UI too: a maintainer-visible log is not
      // something the user can act on.
      _ref.read(ruleProviderWarningsProvider.notifier).state = message;
    } else if (_ref.read(ruleProviderWarningsProvider).isNotEmpty) {
      // A fully clean apply retires the notice from the previous attempt.
      _ref.read(ruleProviderWarningsProvider.notifier).state = '';
    }
    if (!_disposed &&
        generation == _coreGeneration &&
        _ref.read(currentProfileIdProvider) == currentProfile.id) {
      globalState.lastAppliedConfig = trace.accepted(
        currentProfile.id,
        generation,
        warnings: message.isNotEmpty,
      );
    }
    _appliedProfileId = currentProfile.id;
    unawaited(meshManager.cleanupRetired());
    _ref.read(appliedMixedPortProvider.notifier).state =
        effectivePatchConfig.mixedPort;
    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', realTunEnable);
    }
    _appliedPortSettings = (
      mixedPort: patchConfig.mixedPort,
      controller: patchConfig.externalController,
    );
    lastProfileModified = await currentProfile.profileLastModified;
    return true;
  }

  Future<void> updateRunTime() async {
    if (globalState.backgroundMode.value) return;
    final generation = _coreGeneration;
    final startTime = globalState.startTime;
    if (startTime == null) {
      if (_ref.read(runTimeProvider) != null) {
        _ref.read(runTimeProvider.notifier).value = null;
      }
      return;
    }

    // 窗口隐藏/最小化、或不在前台时，没有人在看这个计时器。以前这里每秒
    // 都写一次 provider，等于让 UI 层白白醒一遍——`updateTraffic` 早就用
    // 同一个判定挡掉了，这里一直漏着。
    if (!await _shouldUpdateDashboardTick()) return;
    if (!context.mounted ||
        globalState.isExiting ||
        generation != _coreGeneration ||
        startTime != globalState.startTime) {
      return;
    }

    final startTimeStamp = startTime.millisecondsSinceEpoch;
    final nowTimeStamp = DateTime.now().millisecondsSinceEpoch;
    final elapsed = nowTimeStamp - startTimeStamp;

    final current = _ref.read(runTimeProvider);
    if (current == null) {
      _ref.read(runTimeProvider.notifier).value = elapsed;
      return;
    }
    _ref.read(runTimeProvider.notifier).value = elapsed;
  }

  /// 上一次判定的结果，按 500ms 分桶缓存。
  ///
  /// 同一个 tick 里 `updateRunTime` 和 `updateTraffic` 会各问一次，而桌面端
  /// 每次都要走平台通道问窗口可见性——两次问的是同一件事。按时间桶记住结果，
  /// 一次 tick 只问一次。
  int? _tickAllowedBucket;
  bool _tickAllowed = true;

  Future<bool> _shouldUpdateDashboardTick() async {
    if (!system.isDesktop) {
      final lifecycleState = WidgetsBinding.instance.lifecycleState;
      return lifecycleState == null ||
          lifecycleState == AppLifecycleState.resumed;
    }

    if (quickControlWindow.active) return true;
    final bucket = DateTime.now().millisecondsSinceEpoch ~/ 500;
    if (_tickAllowedBucket == bucket) return _tickAllowed;

    final isPinned = _ref.read(windowSettingProvider.select((s) => s.isPinned));
    var allowed = true;
    if (!isPinned) {
      if (await window?.isVisible == false) {
        allowed = false;
      } else if (await window?.isMinimized == true) {
        allowed = false;
      }
    }

    _tickAllowedBucket = bucket;
    _tickAllowed = allowed;
    return allowed;
  }

  Future<void> updateTraffic() async {
    final generation = _coreGeneration;
    final startTime = globalState.startTime;
    bool current() =>
        context.mounted &&
        !globalState.isExiting &&
        generation == _coreGeneration &&
        startTime == globalState.startTime;
    final shouldUpdateDashboard = await _shouldUpdateDashboardTick();
    if (!current()) return;
    final enableTraySpeed =
        system.isMacOS && _ref.read(vpnSettingProvider).enableTraySpeed;

    if (!shouldUpdateDashboard && !enableTraySpeed) {
      return;
    }

    // 先更新即时速度图表，累计值读取在部分平台上会比速率读取慢。
    // null 表示这一轮没读到，不是"这一轮没有流量"。
    Traffic? traffic;
    try {
      traffic = await clashCore.getTraffic();
    } catch (e) {
      commonPrint.log('[traffic] getTraffic failed: ${e.runtimeType}: $e');
    }
    if (!current()) return;

    if (traffic != null) {
      if (shouldUpdateDashboard) {
        _ref.read(trafficsProvider.notifier).addTraffic(traffic);
      }
    }

    // 累计值独立读取；它变慢或失败时，当前速度已先显示，不会让图表空等。
    try {
      final total = await clashCore.getTotalTraffic();
      if (!current()) return;
      _ref.read(totalTrafficProvider.notifier).value = total;
    } catch (e) {
      commonPrint.log('updateTraffic: getTotalTraffic failed: $e');
    }

    if (current() && traffic != null && enableTraySpeed) {
      await tray.updateSpeed(traffic);
    }
  }

  Future<void> addProfile(Profile profile) async {
    // item 3 — a newly added subscription inherits the current profile's
    // override rules and script-override switch, so the global rules the user
    // already set up apply to it without re-entering them.
    final current = _ref.read(currentProfileProvider);
    final next = current == null
        ? profile
        : profile.copyWith(
            overrideData: profile.overrideData == const OverrideData()
                ? current.overrideData
                : profile.overrideData,
            useScriptOverride: profile.useScriptOverride
                ? profile.useScriptOverride
                : current.useScriptOverride,
          );
    _ref.read(profilesProvider.notifier).setProfile(next);
    if (_ref.read(currentProfileIdProvider) != null) return;
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> deleteProfile(String id) async {
    final config = globalState.config;
    final affectedAggregates = <String>{};
    final promotedBases = <String, String?>{};
    final nextAggregates = <AggregateProfile>[];
    final removedAggregateProfiles = <String>{};
    for (final aggregate in config.aggregates) {
      final isBase = aggregate.baseProfileId == id;
      final isMember = aggregate.memberIds.contains(id);
      if (!isBase && !isMember) {
        nextAggregates.add(aggregate);
        continue;
      }
      affectedAggregates.add(aggregate.id);
      if (isBase) {
        final replacement = aggregate.memberIds.firstOrNull;
        promotedBases[aggregate.id] = replacement;
        if (replacement == null) {
          if (aggregate.profileId case final profileId?) {
            removedAggregateProfiles.add(profileId);
          }
          continue;
        }
        nextAggregates.add(
          aggregate.copyWith(
            baseProfileId: replacement,
            memberIds: aggregate.memberIds.skip(1).toList(),
          ),
        );
      } else {
        nextAggregates.add(
          aggregate.copyWith(
            memberIds: aggregate.memberIds
                .where((memberId) => memberId != id)
                .toList(),
          ),
        );
      }
    }
    final aggregate = globalState.config.aggregateForProfile(id);
    if (aggregate != null) {
      affectedAggregates.add(aggregate.id);
      nextAggregates.removeWhere((item) => item.id == aggregate.id);
      removedAggregateProfiles.add(id);
    }

    final removedIds = {id, ...removedAggregateProfiles};
    final nextProfiles = config.profiles
        .where((profile) => !removedIds.contains(profile.id))
        .toList();
    final activeAggregateId = config.currentAggregate?.id;
    final activeProfileDeleted = removedIds.contains(config.currentProfileId);
    String? fallbackProfileId;
    if (activeProfileDeleted) {
      for (final aggregateId in affectedAggregates) {
        final promoted = promotedBases[aggregateId];
        if (promoted != null && nextProfiles.getProfile(promoted) != null) {
          fallbackProfileId = promoted;
          break;
        }
      }
      fallbackProfileId ??= nextProfiles.firstOrNull?.id;
    }
    final nextCurrentProfileId = activeProfileDeleted
        ? fallbackProfileId
        : config.currentProfileId;
    final nextCurrentAggregateId =
        nextAggregates.any((item) => item.id == config.currentAggregateId)
        ? config.currentAggregateId
        : null;
    globalState.config = config.copyWith(
      profiles: nextProfiles,
      aggregates: nextAggregates,
      currentProfileId: nextCurrentProfileId,
      currentAggregateId: nextCurrentAggregateId,
    );
    _ref.read(profilesProvider.notifier).value = nextProfiles;
    for (final removedId in removedIds) {
      await clearEffect(removedId);
    }
    await preferences.saveConfig(globalState.config);
    if (activeProfileDeleted) {
      final currentProfileId = _ref.read(currentProfileIdProvider.notifier);
      if (fallbackProfileId != null) {
        currentProfileId.value = fallbackProfileId;
      } else {
        currentProfileId.value = null;
        updateStatus(false);
      }
    }
    if (activeAggregateId != null &&
        affectedAggregates.contains(activeAggregateId) &&
        nextAggregates.any((item) => item.id == activeAggregateId)) {
      applyProfileDebounce(silence: true);
    }
  }

  Future<void> updateProviders() async {
    _ref.read(providersProvider.notifier).value = await clashCore
        .getExternalProviders();
  }

  Future<void> updateLocalIp() async {
    final request = ++_localIpRequest;
    var address = globalState.appState.localIp ?? '';
    try {
      address = await utils.getLocalIpAddress() ?? '';
    } catch (e) {
      commonPrint.log('Failed to read local IP: $e');
    }
    if (request == _localIpRequest && context.mounted) {
      _ref.read(localIpProvider.notifier).value = address;
    }
  }

  Future<void> updateProfile(Profile profile, {bool validate = true}) async {
    await _refreshProfile(profile, validate: validate);
  }

  Future<SubscriptionChangeSummary?> updateProfileWithInsights(
    Profile profile, {
    bool validate = true,
  }) => _refreshProfile(profile, validate: validate, includeInsights: true);

  // Only the editor can replace a subscription URL. An old background
  // snapshot is neither a request to undo an edit nor to recreate a profile.
  Future<void> applyProfileUrlEdit(
    Profile profile, {
    required Profile expected,
  }) async {
    await _refreshProfile(profile, validate: true, expected: expected);
  }

  Future<SubscriptionChangeSummary?> _refreshProfile(
    Profile profile, {
    required bool validate,
    Profile? expected,
    bool applyCurrentConfig = true,
    bool includeInsights = false,
  }) async {
    Profile? current() =>
        _disposed ? null : _ref.read(profilesProvider).getProfile(profile.id);
    final original = current();
    final editing = expected != null;
    if (original == null) {
      throw ProfileSyncSourceException(ProfileSyncStatus.removed);
    }
    if (editing
        ? original != expected
        : profileSyncRequestKey(original) != profileSyncRequestKey(profile)) {
      throw ProfileSyncSourceException(ProfileSyncStatus.changed);
    }
    final pending = _updatingProfileIds[profile.id];
    final source = (editing ? profile : original).copyWith(isUpdating: false);
    final requestKey = profileSyncRequestKey(source);
    if (pending != null && pending.isCurrent()) {
      if (pending.requestKey != requestKey) {
        throw ProfileSyncSourceException(ProfileSyncStatus.changed);
      }
      if (validate && !pending.validate) {
        throw ProfileSyncSourceException(ProfileSyncStatus.busy);
      }
      if (includeInsights) pending.requestInsights();
      return pending.result;
    }

    var invalidated = false;
    final sourceListener = _ref.listenManual(profilesProvider, (_, next) {
      final latest = next.getProfile(profile.id);
      if (latest == null ||
          latest.url != original.url ||
          latest.ageSecretKey != original.ageSecretKey ||
          latest.skipCertVerify != original.skipCertVerify ||
          latest.userAgent != original.userAgent) {
        invalidated = true;
      }
    });
    bool sourceIsCurrent(Profile? latest) =>
        latest != null &&
        !invalidated &&
        latest.url == original.url &&
        latest.ageSecretKey == original.ageSecretKey &&
        latest.skipCertVerify == original.skipCertVerify &&
        latest.userAgent == original.userAgent &&
        latest.lastUpdateDate == original.lastUpdateDate &&
        (!editing || latest == original);
    Future<SubscriptionChangeSummary?> refresh() async {
      void checkSource() {
        final latest = current();
        if (latest == null) {
          throw ProfileSyncSourceException(ProfileSyncStatus.removed);
        }
        if (!sourceIsCurrent(latest)) {
          throw ProfileSyncSourceException(ProfileSyncStatus.changed);
        }
      }

      String? previousContent;
      String? preparedContent;
      String? manualStore;
      File? capturedFile;
      FileStat? capturedFileStat;
      var capturedFileExisted = false;
      var captured = false;
      var captureStatus = SubscriptionChangeStatus.unavailable;
      int? manualPreserved;
      var updated = await source.update(
        validate: validate,
        beforeWrite: () async {
          checkSource();
          if (!includeInsights || !captured) return;
          try {
            final exists = await capturedFile!.exists();
            if (exists != capturedFileExisted) {
              captured = false;
              captureStatus = exists
                  ? SubscriptionChangeStatus.unavailable
                  : SubscriptionChangeStatus.missingBaseline;
              previousContent = null;
              preparedContent = null;
              manualStore = null;
            } else if (exists) {
              final currentStat = await capturedFile!.stat();
              if (currentStat.size != capturedFileStat!.size ||
                  currentStat.modified != capturedFileStat!.modified) {
                captured = false;
                captureStatus = SubscriptionChangeStatus.unavailable;
                previousContent = null;
                preparedContent = null;
                manualStore = null;
              }
            }
          } catch (_) {
            captured = false;
            captureStatus = SubscriptionChangeStatus.unavailable;
            previousContent = null;
            preparedContent = null;
            manualStore = null;
          }
        },
        beforeReplace: checkSource,
        captureBeforePublish: (file, content) async {
          // A caller sharing this download can opt in before publication.
          if (!includeInsights) return;
          try {
            // Serialize only the bounded snapshot with profile deletion and
            // writes; parsing and diff analysis remain outside this lock.
            await ProfileExtension.withPublicationLock(source.id, () async {
              const limit = 8 * 1024 * 1024;
              if (await file.exists()) {
                final beforeStat = await file.stat();
                if (beforeStat.size > limit) {
                  captureStatus = SubscriptionChangeStatus.resourceLimit;
                  return;
                }
                final bytes = await file
                    .openRead(0, limit + 1)
                    .fold<List<int>>(
                      <int>[],
                      (buffer, chunk) => buffer..addAll(chunk),
                    );
                if (bytes.length > limit) {
                  captureStatus = SubscriptionChangeStatus.resourceLimit;
                  return;
                }
                final afterStat = await file.stat();
                if (beforeStat.size != afterStat.size ||
                    beforeStat.modified != afterStat.modified) {
                  return;
                }
                capturedFileExisted = true;
                capturedFileStat = afterStat;
                previousContent = utf8.decode(bytes);
              }
              capturedFile = file;
              manualStore =
                  await ManualProxyHelper.readManualStoreForComparison(source);
              preparedContent = content;
              captured = true;
            });
          } catch (_) {
            previousContent = null;
            manualStore = null;
          }
        },
      );
      checkSource();
      updated = await ManualProxyHelper.restoreManualProxies(
        updated,
        stillCurrent: () async {
          checkSource();
          return true;
        },
        onRestored: (count) => manualPreserved = count,
      );
      checkSource();
      SubscriptionChangeSummary? changes;
      if (includeInsights) {
        var selectionSnapshot = const <String, String>{};
        var selectionSnapshotCaptured = false;
        if (!captured || preparedContent == null) {
          changes = SubscriptionChangeSummary(status: captureStatus);
        } else {
          try {
            final manualStoreUncertain =
                await ManualProxyHelper.readManualStoreForComparison(source) !=
                manualStore;
            selectionSnapshot = Map<String, String>.of(
              current()?.selectedMap ?? const <String, String>{},
            );
            selectionSnapshotCaptured = true;
            changes = await analyzeSubscriptionChanges(
              SubscriptionChangeInput(
                beforeYaml: previousContent,
                afterYaml: preparedContent!,
                manualStoreJson: manualStore,
                manualStoreUncertain: manualStoreUncertain,
                manualPreserved: manualPreserved,
                savedSelections: selectionSnapshot,
                hasScriptOrOverrides:
                    source.overrideData.enable ||
                    source.scriptId != null ||
                    (source.useScriptOverride &&
                        globalState.config.scriptProps.currentScript != null),
                firstImport:
                    previousContent == null && original.lastUpdateDate == null,
                encrypted: source.ageSecretKey?.isNotEmpty == true,
              ),
            );
            if (await ManualProxyHelper.readManualStoreForComparison(source) !=
                manualStore) {
              changes = const SubscriptionChangeSummary(
                status: SubscriptionChangeStatus.unavailable,
              );
            }
          } catch (_) {
            changes = const SubscriptionChangeSummary(
              status: SubscriptionChangeStatus.unavailable,
            );
          }
        }
        // Comparison runs outside publication locks; recheck after its await.
        checkSource();
        changes = changes.copyWith(
          updatedAt: updated.lastUpdateDate,
          manualPreserved: manualPreserved,
          clearSelectionImpact:
              selectionSnapshotCaptured &&
              !mapEquals(
                selectionSnapshot,
                current()?.selectedMap ?? const <String, String>{},
              ),
        );
        previousContent = null;
        preparedContent = null;
        manualStore = null;
      }
      final latest = current();
      if (!editing && latest != null) {
        // Never overwrite a concurrent rule, selection or local label edit
        // with the profile snapshot that initiated this download.
        updated = latest
            .copyWith(
              label: latest.label != original.label
                  ? latest.label
                  : updated.label,
              subscriptionInfo: updated.subscriptionInfo,
              lastUpdateDate: updated.lastUpdateDate,
              isUpdating: false,
            )
            .withSubscriptionPortalHeader(updated.portalUrl);
      }
      _ref.read(profilesProvider.notifier).setProfile(updated);
      if (applyCurrentConfig && _profileFeedsCurrentConfig(profile.id)) {
        applyProfileDebounce(silence: true);
      }
      return changes;
    }

    final result = refresh();
    _updatingProfileIds[profile.id] = (
      requestKey: requestKey,
      validate: validate,
      isCurrent: () => sourceIsCurrent(current()),
      requestInsights: () => includeInsights = true,
      result: result,
    );
    try {
      return await result;
    } finally {
      if (identical(_updatingProfileIds[profile.id]?.result, result)) {
        _updatingProfileIds.remove(profile.id);
      }
      sourceListener.close();
    }
  }

  void setProfile(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
  }

  void setProfileAndAutoApply(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
    if (_profileFeedsCurrentConfig(profile.id)) {
      applyProfileDebounce(silence: true);
    }
  }

  bool _profileFeedsCurrentConfig(String id) {
    final aggregate = globalState.config.currentAggregate;
    return id == _ref.read(currentProfileIdProvider) ||
        id == aggregate?.baseProfileId ||
        (aggregate?.memberIds.contains(id) ?? false);
  }

  void setProfiles(List<Profile> profiles) {
    _ref.read(profilesProvider.notifier).value = profiles;
  }

  void addLog(Log log) {
    _ref.read(logsProvider.notifier).addLog(log);
  }

  void updateOrAddHotKeyAction(HotKeyAction hotKeyAction) {
    final hotKeyActions = _ref.read(hotKeyActionsProvider);
    final index = hotKeyActions.indexWhere(
      (item) => item.action == hotKeyAction.action,
    );

    final newList = List.of(hotKeyActions);
    if (index == -1) {
      newList.add(hotKeyAction);
    } else {
      newList[index] = hotKeyAction;
    }

    _ref.read(hotKeyActionsProvider.notifier).value = newList;
  }

  List<Group> getCurrentGroups() {
    return _ref.read(currentGroupsStateProvider.select((state) => state.value));
  }

  String getRealTestUrl(String? url) {
    return _ref.read(getRealTestUrlProvider(url));
  }

  /// The port the core is actually listening on.
  ///
  /// The configured mixed port can be occupied at cold start, in which case the
  /// session runs on a fallback port (see _resolveMixedPortFallback). Anything
  /// that connects to 127.0.0.1 must use this, not the raw config value, or it
  /// gets a connection refused.
  int get effectiveMixedPort => _ref.read(effectiveMixedPortProvider);

  /// 控制器地址（`host:port`）在**本次会话**里实际生效的值。
  ///
  /// 和 [effectiveMixedPort] 同一个道理：配置里写的是 9090，端口被占用时会话
  /// 换到别的端口。所有要用控制器地址的地方——写进内核配置、告诉原生通知栏
  /// 卡片——都必须读这个，否则就是"内核换了端口、别处还连着老端口"。
  /// 注意这里**不能**回退到配置值：控制器设为关闭时配置值是空串，但
  /// `forceLoopback`（默认开启）仍然会把内核控制器强制监听在回环地址上。
  /// 回退到空串等于告诉内核"别监听"，通知栏卡片就只能报
  /// `failed to connect to 127.0.0.1:9090`。
  String get effectiveExternalController =>
      _externalControllerFallback ?? ExternalControllerStatus.open.value;

  /// 会话内避让出来的控制器地址；null 表示沿用配置值。
  String? _externalControllerFallback;

  int getProxiesColumns() {
    return _ref.read(getProxiesColumnsProvider);
  }

  dynamic addSortNum() {
    return _ref.read(sortNumProvider.notifier).add();
  }

  String? getCurrentGroupName() {
    final currentGroupName = _ref.read(
      currentProfileProvider.select((state) => state?.currentGroupName),
    );
    return currentGroupName;
  }

  ProxyCardState getProxyCardState(String proxyName) {
    return _ref.read(getProxyCardStateProvider(proxyName));
  }

  String? getSelectedProxyName(String groupName) {
    return _ref.read(getSelectedProxyNameProvider(groupName));
  }

  /// Consumes a headless start's pending auto-delay request. Called when the UI
  /// becomes available, where the result is visible; a marker older than the
  /// Preferences max-age is discarded without probing.
  Future<void> consumePendingAutoDelayTest() async {
    if (!system.isAndroid || _disposed || !context.mounted) return;
    if (!_ref.read(appSettingProvider).smartDelayLaunch) {
      await preferences.consumePendingAutoDelayTest();
      return;
    }
    // UI attachment can precede profile and group readiness. Keep the native
    // one-shot marker for the initialization completion callback in that case.
    if (!_ref.read(initProvider)) return;
    if (!await preferences.hasPendingAutoDelayTest()) return;

    // A cold quick start can still be bringing the service up when the UI
    // appears. Keep the marker until the tunnel is actually running.
    if (!globalState.isStart) {
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!globalState.isStart) return;
    }
    if (_disposed || !context.mounted || !_ref.read(initProvider)) return;
    if (!await preferences.consumePendingAutoDelayTest()) return;
    await autoDelayTestAfterStart();
  }

  /// 启动成功后的自动延迟测速（`smartDelayLaunch`，默认关）。
  ///
  /// UI 内启动会直接调用这里；headless quick 启动只写待处理标记，等 UI
  /// 可见时由 [consumePendingAutoDelayTest] 触发。刚起服务就测，连接往往
  /// 还没稳定，先等 2.5 秒。
  ///
  /// 链式开着就跑一次链式探测（逐跳上报正好给用户看进度）；普通订阅只测
  /// **当前选中**的节点——启动瞬间对全量节点发请求是请求风暴。
  Future<void> autoDelayTestAfterStart() async {
    try {
      if (!_ref.read(appSettingProvider).smartDelayLaunch) return;
      final generation = _coreGeneration;
      final profileId = _ref.read(currentProfileIdProvider);
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      if (_disposed ||
          !context.mounted ||
          !_ref.read(appSettingProvider).smartDelayLaunch ||
          !globalState.isStart ||
          generation != _coreGeneration ||
          profileId != _ref.read(currentProfileIdProvider)) {
        return;
      }

      if (chainProxyManager.config.enable) {
        if (chainProxyManager.isProbingChain) return;
        await chainProxyManager.probeCurrentChain();
        return;
      }

      if (_ref.read(runtimeDelayTestingProvider)) return;
      await testCurrentProxyDelay(startup: true);
    } catch (e) {
      commonPrint.log('Auto delay test after start failed: $e');
    }
  }

  RuntimeOutbound? _dashboardProbe;

  /// A visible dashboard samples only its running outbound. Reuse a recent
  /// manual or startup result, not the proxy tab's sorting/health cache.
  Future<void> refreshDashboardDelay({bool manual = false}) async {
    if (_disposed ||
        !context.mounted ||
        !canTestProxyDelay ||
        globalState.isExiting ||
        globalState.backgroundMode.value ||
        (_ref.read(connectionCheckProvider) == ConnectionCheck.checking &&
            !desktopLocalProxyOnly) ||
        _ref.read(pendingProfileIdProvider) != null ||
        _ref.read(isSmartStoppedProvider)) {
      return;
    }
    if (_ref.read(runtimeDelayTestingProvider) ||
        _ref.read(runTimeProvider) == null) {
      return;
    }
    final path = _ref.read(runtimeOutboundProvider);
    final ruleMode = _ref.read(patchClashConfigProvider).mode == Mode.rule;
    if (manual && ruleMode && path == null) {
      if (_connectionCheckClient == null) {
        refreshConnectionCheck(immediate: true);
      }
      return;
    }
    final previous = _ref.read(runtimeDelayProvider);
    const interval = Duration(minutes: 1);
    final now = DateTime.now();
    if (!manual && previous != null) {
      final age = now.difference(previous.at);
      if (!age.isNegative && age < interval) return;
    }

    // Refresh the rule observation on the visible card's existing tick.
    // HTTP completion alone cannot identify a hop: wait for the Core event.
    final attempt = _lastRouteAttempt;
    if (ruleMode && attempt != null) {
      if (_connectionCheckClient != null || _ipRefreshTimer?.isActive == true) {
        return;
      }
      if (now.difference(attempt) >= interval ||
          now.isBefore(attempt) ||
          (manual && _awaitingRoute)) {
        await _probeConnection(getRealTestUrl(null), effectiveMixedPort);
        return;
      }
      if (_awaitingRoute) return;
    }
    if (path == null || path == _dashboardProbe) return;
    _dashboardProbe = path;
    try {
      await testCurrentProxyDelay(dashboard: true);
    } finally {
      if (identical(_dashboardProbe, path)) _dashboardProbe = null;
    }
  }

  Future<void> testCurrentProxyDelay({
    bool startup = false,
    bool onlyIfTimedOut = false,
    bool dashboard = false,
  }) async {
    if (_disposed || !context.mounted || !canTestProxyDelay) return;
    final path = _ref.read(runtimeOutboundProvider);
    if (path == null ||
        path.profileId == null ||
        !canTestProfileDelay(path.profileId!) ||
        !path.canProbe ||
        !isDelayTestableProxy(path.proxy)) {
      return;
    }
    final name = path.proxy.name;
    if (onlyIfTimedOut) {
      final previous = _ref.read(delayDataSourceProvider)[path.url]?[name];
      if ((previous ?? 0) >= 0) return;
    }
    final result = _ref.read(runtimeDelayProvider.notifier);
    final generation = _coreGeneration;
    final testing = _ref.read(runtimeDelayTestingProvider.notifier);
    bool isCurrent() =>
        !_disposed &&
        context.mounted &&
        generation == _coreGeneration &&
        canTestProfileDelay(path.profileId!) &&
        _ref.read(runtimeOutboundProvider) == path &&
        identical(result, _ref.read(runtimeDelayProvider.notifier));
    testing.state = true;
    try {
      final value = await clashCore.getHopDelay(
        path.url,
        name,
        path.provider ?? '',
        isCurrent: isCurrent,
      );
      if (!isCurrent()) return;
      // An unavailable hop or invalid response isn't a measured timeout.
      result.state = (ms: value, at: DateTime.now());
      if (!dashboard && value != null) {
        setDelay(
          Delay(name: name, url: path.url, value: value),
          startup: startup,
        );
        addSortNum();
      }
    } catch (error) {
      commonPrint.log('Dashboard delay probe failed: ${error.runtimeType}');
      if (isCurrent()) {
        result.state = (ms: null, at: DateTime.now());
      }
    } finally {
      if (identical(testing, _ref.read(runtimeDelayTestingProvider.notifier))) {
        testing.state = false;
      }
    }
  }

  void updateCurrentGroupName(String groupName) {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null || profile.currentGroupName == groupName) {
      return;
    }
    setProfile(profile.copyWith(currentGroupName: groupName));
  }

  Future<void> updateClashConfig() {
    _cancelDeferredStartupProfilePreparation();
    return _coreLifecycleLock.synchronized(() async {
      await safeRun(() async {
        await _updateClashConfig();
      }, needLoading: true);
    });
  }

  Future<bool?> _prepareTun(bool targetTun) async {
    final result = await _requestAdmin(targetTun);
    if (result.isError) return null;
    final enabled =
        result.data ?? _ref.read(realTunEnableProvider) ?? targetTun;
    if (result.needRestart) {
      await _restartCore(
        setupConfig: false,
        refreshData: false,
        requireWindowsHelper: system.isWindows,
      );
    }
    _ref.read(realTunEnableProvider.notifier).value = enabled;
    return enabled;
  }

  /// item 6 — pick a session-only fallback port when the configured mixed proxy
  /// port is already bound by something else.
  ///
  /// Only called at cold start (see [_updateClashConfig]). That gate is what
  /// keeps the port from drifting: probing while our *own* core still holds the
  /// port would read as "occupied", so we would move once and then move again on
  /// every restart. Restarts and hot config updates never call this.
  ///
  /// Never writes back to the user's config — the fallback lives in a provider
  /// for the session only. When the probe cannot prove the port is taken, or no
  /// free port exists, the configured port is left alone: an inconclusive answer
  /// is not evidence that the port is occupied.
  Future<void> _resolveMixedPortFallback() async {
    // Respect the user's switch; when off, behave exactly as before.
    final config = _ref.read(patchClashConfigProvider);
    final current = _ref.read(mixedPortFallbackProvider);
    if (!_ref.read(vpnSettingProvider).portFallback) {
      // Do not carry a previous session's fallback into this config apply.
      if (current != null) {
        _ref.read(mixedPortFallbackProvider.notifier).set(null);
      }
      return;
    }
    final configured = config.mixedPort;

    // Re-probe when the user has since changed the configured port, so a stale
    // fallback from an earlier port is not kept.
    if (current != null && current == configured) return;

    // Mihomo's default LAN binding is wildcard; when LAN access is off it is
    // local-only. Include IPv6 wildcard when the core has IPv6 enabled and test
    // both transports because mixed-port accepts TCP and UDP.
    final probeAddresses = config.allowLan
        ? [InternetAddress.anyIPv4, if (config.ipv6) InternetAddress.anyIPv6]
        : [InternetAddress.loopbackIPv4];
    // The Core has not bound its other listeners yet, so a socket probe alone
    // cannot see collisions with its own configured ports. Keep those out of
    // the session fallback search, including the loopback controller (9090 by
    // default).
    final controllerEndpoint =
        config.externalController == ExternalControllerStatus.open
        ? config.externalController.value
        : ExternalControllerStatus.open.value;
    final controllerSeparator = controllerEndpoint.lastIndexOf(':');
    final controllerPort = controllerSeparator < 0
        ? null
        : int.tryParse(controllerEndpoint.substring(controllerSeparator + 1));
    final reservedPorts = <int>{
      config.port,
      config.socksPort,
      config.redirPort,
      config.tproxyPort,
      ?controllerPort,
    }..removeWhere((port) => port <= 0);

    if (!reservedPorts.contains(configured) &&
        await isMixedPortAvailable(configured, addresses: probeAddresses)) {
      if (current != null) {
        _ref.read(mixedPortFallbackProvider.notifier).set(null);
      }
      return;
    }

    final next = await findNextAvailablePort(
      configured,
      reserved: reservedPorts,
      isAvailable: (port) =>
          isMixedPortAvailable(port, addresses: probeAddresses),
    );
    if (next == null) return;
    commonPrint.log(
      'Mixed port $configured is in use, using $next for this session',
    );
    _ref.read(mixedPortFallbackProvider.notifier).set(next);
    // Say it out loud — but only when asked to. A port that silently differs
    // from the one in settings reads as a broken LAN-share address, yet the
    // notice is noise for everyone who never uses that address. Default off;
    // the switch lives under developer options. The configured port is not
    // modified — this is session-only.
    if (_ref.read(vpnSettingProvider).portFallbackNotice) {
      globalState.showNotifier(
        appLocalizations.portFallbackNotice('$configured', '$next'),
      );
    }
  }

  /// `force_loopback_controller` 默认开启：即使控制器开关是关的，内核也会
  /// 监听回环地址供 App 自己用。
  Future<bool> _forceLoopbackController() async {
    try {
      final prefs = await Preferences().sharedPreferencesCompleter.future
          .timeout(const Duration(milliseconds: 300), onTimeout: () => null);
      return prefs?.getBool('force_loopback_controller') ?? true;
    } catch (e) {
      commonPrint.log('read force_loopback_controller failed: $e');
      return true;
    }
  }

  /// 控制器端口被别的程序占用时，给本次会话换一个。
  ///
  /// 和混合端口不同，控制器地址没法用 `copyWith` 传下去（枚举里写死），所以
  /// 这里存成会话字段，由 `patchRawConfig` 读 [effectiveExternalController]。
  Future<void> _resolveExternalControllerFallback() async {
    // 控制器端口有独立的开关，和混合端口避让互不影响。
    if (!_ref.read(vpnSettingProvider).controllerPortFallback) {
      _externalControllerFallback = null;
      return;
    }

    // 控制器关闭且没有强制回环时，内核根本不监听，避让没有意义。
    final config = _ref.read(patchClashConfigProvider);
    final status = config.externalController;
    if (status == ExternalControllerStatus.close &&
        !await _forceLoopbackController()) {
      _externalControllerFallback = null;
      return;
    }

    final configured = status == ExternalControllerStatus.open
        ? status.value
        : ExternalControllerStatus.open.value;
    if (_externalControllerFallback != null &&
        _externalControllerFallback == configured) {
      return;
    }

    final separator = configured.lastIndexOf(':');
    if (separator <= 0) return;
    final host = configured.substring(0, separator);
    final port = int.tryParse(configured.substring(separator + 1));
    if (port == null) return;

    final reservedPorts = <int>{
      config.mixedPort,
      config.port,
      config.socksPort,
      config.redirPort,
      config.tproxyPort,
    }..removeWhere((candidate) => candidate <= 0);
    if (!reservedPorts.contains(port) &&
        await isPortAvailable(port, address: InternetAddress.loopbackIPv4)) {
      _externalControllerFallback = null;
      return;
    }

    final next = await findNextAvailablePort(
      port,
      reserved: reservedPorts,
      isAvailable: (candidate) =>
          isPortAvailable(candidate, address: InternetAddress.loopbackIPv4),
    );
    if (next == null) return;

    commonPrint.log(
      'Controller port $port is in use, using $next for this session',
    );
    _externalControllerFallback = '$host:$next';
    // Same gate as the mixed-port notice above: off by default, opt-in under
    // developer options.
    if (_ref.read(vpnSettingProvider).portFallbackNotice) {
      globalState.showNotifier(
        appLocalizations.portFallbackNotice('$port', '$next'),
      );
    }
  }

  Future<void> _updateClashConfig({
    bool requireConfirmation = false,
    bool observeTun = true,
  }) async {
    final patchConfig = _ref.read(patchClashConfigProvider);
    final updateParams = _ref.read(updateParamsProvider);
    final tunResult = await _requestAdmin(updateParams.tun.enable);
    if (tunResult.isError) {
      if (requireConfirmation) {
        throw StateError(appLocalizations.tunEnableRequireAdmin);
      }
      return;
    }

    final realTunEnable = tunResult.data!;
    if (tunResult.needRestart) {
      await _restartCore(requireWindowsHelper: system.isWindows);
      return;
    }

    final previousController = _externalControllerFallback;
    try {
      if (_appliedPortSettings?.controller != patchConfig.externalController) {
        await _resolveExternalControllerFallback();
      }
      final useController =
          patchConfig.externalController == ExternalControllerStatus.open ||
          await _forceLoopbackController();
      final message = await clashCore.updateConfig(
        updateParams.copyWith.tun(enable: realTunEnable),
        externalController: useController ? effectiveExternalController : '',
      );
      if (message.isNotEmpty) throw message;
    } catch (_) {
      _externalControllerFallback = previousController;
      rethrow;
    }
    _ref.read(appliedMixedPortProvider.notifier).state = updateParams.mixedPort;
    _appliedPortSettings = (
      mixedPort: patchConfig.mixedPort,
      controller: patchConfig.externalController,
    );

    final tunChanged = _ref.read(realTunEnableProvider) != realTunEnable;
    _ref.read(realTunEnableProvider.notifier).value = realTunEnable;
    if (tunChanged) _scheduleCheckIpRefresh();

    if (system.isDesktop) {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', realTunEnable);
    }
    scheduleIdleGc();
    // P2.6-F: the OS TUN interface is created/destroyed asynchronously by the
    // core, so observe the *actual* state after a bounded settle instead of
    // immediately (which would read a transient, misleading `disabled`).
    // Fire-and-forget and strictly read-only.
    if (system.isDesktop && observeTun) {
      unawaited(_observeTun());
    }
  }

  Future<Result<bool>> _requestAdmin(bool enableTun) async {
    final realTunEnable = _ref.read(realTunEnableProvider);
    if (!enableTun || (realTunEnable && !system.isWindows)) {
      return Result.success(enableTun);
    }
    final code = await _authorizeCore(
      currentCoreUsesHelper: clashService?.usesHelper ?? false,
    );
    switch (code) {
      case AuthorizeCode.success:
        return Result.success(true, needRestart: true);
      case AuthorizeCode.none:
        return Result.success(true);
      case AuthorizeCode.error:
        final message = appLocalizations.tunEnableRequireAdmin;
        globalState.showNotifier(message);
        return Result.error(message);
    }
  }

  // Recovery already holds this reentrant lock before entering the Mesh
  // write queue. Interactive changes must acquire both in the same order.
  Future<void> withMeshTransaction(Future<void> Function() write) =>
      _coreLifecycleLock.synchronized(write);

  Future<void> setupClashConfig({bool strict = false}) {
    _cancelDeferredStartupProfilePreparation();
    return _coreLifecycleLock.synchronized(() async {
      Future<void> apply() async {
        _invalidateCoreReads();
        final generation = _coreGeneration;
        final profile = _ref.read(currentProfileProvider);
        bool isCurrent() =>
            !_disposed &&
            context.mounted &&
            generation == _coreGeneration &&
            profile?.id == _ref.read(currentProfileIdProvider);
        // Reapplying routing settings must not wait for a subscription download
        // before the existing connection can be used. Explicit profile updates
        // still refresh provider sources through _applyProfile.
        final configured = await _setupCoreConfig(
          profile: profile,
          preferCachedProviderNodes: true,
        );
        if (!isCurrent()) return;
        if (configured) {
          final providers = await clashCore.getExternalProviders();
          if (!isCurrent()) return;
          _ref.read(providersProvider.notifier).value = providers;
          await _updateGroups(preloadedProviders: providers, strict: strict);
          if (!isCurrent()) return;

          final currentGroupName = getCurrentGroupName();
          final groups = _ref.read(groupsProvider);
          if (groups.isNotEmpty &&
              currentGroupName != null &&
              !groups.any((g) => g.name == currentGroupName)) {
            updateCurrentGroupName(groups.first.name);
          }

          scheduleIdleGc();
        } else if (strict) {
          throw StateError('Core configuration was not applied');
        }
      }

      if (strict) {
        await apply();
      } else {
        await safeRun(apply, needLoading: false);
      }
    });
  }

  Future<void> _applyProfile({
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
  }) => _withCorePreparation((preparation) async {
    final profile = _ref.read(currentProfileProvider);
    if (profile == null) return;
    _invalidateCoreReads();
    final generation = _coreGeneration;
    bool isCurrent() =>
        !_disposed &&
        context.mounted &&
        generation == _coreGeneration &&
        profile.id == _ref.read(currentProfileIdProvider);
    unawaited(clashCore.requestGc());
    // One timing line per apply. Switching a subscription is reported as
    // "loads for a long time"; without numbers the only thing left is guessing
    // which of the four phases is slow, and three of them are on the UI
    // isolate. Cheap enough to keep (a handful of log lines per switch) and it
    // turns the next bug report into a measurement.
    final total = Stopwatch()..start();
    final configured = await _setupCoreConfig(
      profile: profile,
      requireRequestedTun: globalState.isStart,
      preferCachedProviderNodes: preferCachedProviderNodes,
      cancellation: preparation,
    );
    final setupMs = total.elapsedMilliseconds;
    if (!configured) {
      commonPrint.log('[applyProfile] aborted after ${setupMs}ms');
      throw StateError(appLocalizations.checkError);
    }
    if (!isCurrent()) return;
    final providers = await awaitStartupRead(
      clashCore.getExternalProviders(),
      preparation,
    );
    if (!isCurrent()) return;
    final providersMs = total.elapsedMilliseconds - setupMs;
    _ref.read(providersProvider.notifier).value = providers;
    await updateGroups(preloadedProviders: providers);
    if (!isCurrent()) return;
    final groupsMs = total.elapsedMilliseconds - setupMs - providersMs;
    _pruneRemovedDelays();
    if (_ref.read(runTimeProvider.notifier).isStart) _scheduleCheckIpRefresh();
    scheduleIdleGc();
    commonPrint.log(
      '[applyProfile] setup=${setupMs}ms providers=${providersMs}ms '
      'groups=${groupsMs}ms total=${total.elapsedMilliseconds}ms',
    );
  }, cancellation: cancellation);

  void _pruneRemovedDelays() {
    final delays = _ref.read(delayDataSourceProvider);
    if (delays.isEmpty) return;
    final names = <String>{
      for (final group in _ref.read(groupsProvider)) ...[
        group.name,
        for (final proxy in group.all) proxy.name,
      ],
    };
    _manualDelayTargets.removeWhere(
      (target, _) => !names.contains(target.name),
    );
    final retained = <String, Map<String, int?>>{};
    var removed = false;
    for (final entry in delays.entries) {
      final kept = {
        for (final node in entry.value.entries)
          if (names.contains(node.key)) node.key: node.value,
      };
      removed |= kept.length != entry.value.length;
      if (kept.isNotEmpty) retained[entry.key] = kept;
    }
    if (removed) _ref.read(delayDataSourceProvider.notifier).value = retained;
  }

  Future<void> applyProfile({
    bool silence = false,
    bool preferCachedProviderNodes = false,
  }) {
    _cancelDeferredStartupProfilePreparation();
    return _coreLifecycleLock.synchronized(() async {
      if (silence) {
        try {
          await _applyProfile(
            preferCachedProviderNodes: preferCachedProviderNodes,
          );
        } on StartupCancelled {
          // The pending stop will finish the lifecycle transaction.
        } catch (err) {
          globalState.showNotifier(err.toString());
          rethrow;
        }
      } else {
        await safeRun(() async {
          try {
            await _applyProfile(
              preferCachedProviderNodes: preferCachedProviderNodes,
            );
          } on StartupCancelled {
            // Explicit cancellation is handled by the pending stop operation.
          }
        }, needLoading: true);
      }
    });
  }

  /// YAML and form controls share one persisted DNS model. Do not publish a
  /// candidate until Core has accepted it; suppress only our synchronous echo.
  Future<bool> saveDnsOverride(Dns dns, {required Dns expected}) =>
      _saveOverride(dns, expected: expected);

  Future<bool> saveConnectionRule(ConnectionRuleEdit change) {
    final dns = _ref.read(patchClashConfigProvider).dns;
    return _saveOverride(dns, expected: dns, change: change);
  }

  /// Restores only user-managed values from a checked configuration snapshot.
  /// DNS is global, so it can only be restored while its owning profile is
  /// selected; inactive profiles may restore their local rule override alone.
  Future<bool> restoreConfigHistory(ConfigHistoryRestorePlan plan) async {
    if (!plan.restoreRules && !plan.restoreDns) {
      throw ArgumentError('A configuration section must be selected.');
    }
    if (plan.restoreRules && plan.nextOverrideData == null) {
      throw ArgumentError('The saved rule override is unavailable.');
    }
    final profile = _ref.read(profilesProvider).getProfile(plan.profile.id);
    if (profile == null ||
        profile.url != plan.profile.url ||
        plan.snapshotScope != ConfigHistoryStore.instance.scopeFor(profile) ||
        (plan.restoreRules &&
            profile.overrideData != plan.profile.overrideData)) {
      throw StateError(appLocalizations.ruleContextChanged);
    }
    final selectedProfileId = _ref.read(currentProfileIdProvider);
    if (plan.restoreDns && selectedProfileId != profile.id) {
      throw StateError(appLocalizations.ruleContextChanged);
    }
    if (plan.restoreDns &&
        (_ref.read(patchClashConfigProvider).dns != plan.expectedDns ||
            _ref.read(overrideDnsProvider) != plan.expectedOverrideDns)) {
      throw StateError(appLocalizations.dnsConfigChanged);
    }
    if (selectedProfileId != profile.id) {
      return _coreLifecycleLock.synchronized(() async {
        final current = _ref.read(profilesProvider).getProfile(profile.id);
        if (current == null ||
            current.url != plan.profile.url ||
            current.overrideData != plan.profile.overrideData ||
            _ref.read(currentProfileIdProvider) == profile.id) {
          throw StateError(appLocalizations.ruleContextChanged);
        }
        _ref
            .read(profilesProvider.notifier)
            .setProfile(current.copyWith(overrideData: plan.nextOverrideData!));
        if (!await preferences.saveConfig(globalState.config)) {
          final latest = _ref.read(profilesProvider).getProfile(profile.id);
          if (latest?.url == current.url &&
              latest?.overrideData == plan.nextOverrideData) {
            _ref.read(profilesProvider.notifier).setProfile(current);
          }
          if (!await preferences.saveConfig(globalState.config)) {
            commonPrint.log(
              'Configuration history rollback persistence failed',
            );
            throw StateError(
              appLocalizations.uiSettingsCouldNotBeSavedPleaseRetry,
            );
          }
          throw StateError(
            appLocalizations.uiSettingsCouldNotBeSavedPleaseRetry,
          );
        }
        await _recordConfigHistoryRestore(plan);
        return false;
      });
    }
    final currentDns = _ref.read(patchClashConfigProvider).dns;
    final applied = await _saveOverride(
      plan.restoreDns ? plan.nextDns : currentDns,
      expected: currentDns,
      historyRestore: plan,
    );
    await _recordConfigHistoryRestore(plan);
    return applied;
  }

  Future<void> _recordConfigHistoryRestore(
    ConfigHistoryRestorePlan plan,
  ) async {
    try {
      await ConfigHistoryStore.instance.createCheckpoint(
        globalState.config,
        plan.profile.id,
        operation: ConfigHistoryOperation.restore,
        includeRules: plan.restoreRules,
        includeDns: plan.restoreDns,
      );
    } catch (error) {
      commonPrint.log(
        'Unable to record configuration restore: ${error.runtimeType}',
      );
    }
  }

  // Both editors need the same lifecycle lock, validated file swap, Core
  // acknowledgement and compensation. A preview never enters this method.
  Future<bool> _saveOverride(
    Dns dns, {
    required Dns expected,
    ConnectionRuleEdit? change,
    ConfigHistoryRestorePlan? historyRestore,
  }) {
    _cancelDeferredStartupProfilePreparation();
    return _coreLifecycleLock.synchronized(
      () => _withCorePreparation((cancel) async {
        final patch = _ref.read(patchClashConfigProvider);
        final enabled = _ref.read(overrideDnsProvider);
        final profile = _ref.read(currentProfileProvider);
        final scripts = globalState.config.scriptProps;
        final settings = globalState.config;
        final trace = ConfigTrace();
        final originalGeneration = _coreGeneration;
        var committing = false;
        final intent = _connectionIntent;
        void checkCurrent() {
          checkStartupCancellation(cancel);
          if ((change != null || historyRestore != null) &&
              ((change != null && !globalState.isStart) ||
                  profile == null ||
                  (change != null &&
                      !change.current(
                        profile,
                        globalState.lastAppliedConfig,
                        originalGeneration,
                      )) ||
                  (historyRestore != null &&
                      (profile.id != historyRestore.profile.id ||
                          profile.url != historyRestore.profile.url ||
                          profile.overrideData !=
                              historyRestore.profile.overrideData)) ||
                  _coreGeneration !=
                      originalGeneration + (committing ? 1 : 0) ||
                  globalState.config.aggregates != settings.aggregates ||
                  globalState.config.effectiveAggregateOverride !=
                      settings.effectiveAggregateOverride ||
                  (scripts.currentScript != null &&
                      profile.useScriptOverride) ||
                  (change != null &&
                      !change.targetIsAvailable(
                        _ref.read(groupsProvider).map((group) => group.name),
                      )))) {
            throw StateError(appLocalizations.ruleContextChanged);
          }
          if (_disposed ||
              !context.mounted ||
              patch.dns != expected ||
              _ref.read(patchClashConfigProvider) != patch ||
              globalState.config.scriptProps != scripts ||
              _ref.read(overrideDnsProvider) != enabled ||
              (historyRestore?.restoreDns == true &&
                  enabled != historyRestore!.expectedOverrideDns) ||
              _ref.read(currentProfileProvider) != profile ||
              intent != _connectionIntent) {
            throw StateError(appLocalizations.dnsConfigChanged);
          }
        }

        checkCurrent();
        if (!await clashCore.isInit) {
          throw StateError(appLocalizations.checkError);
        }
        checkCurrent();
        final candidate = patch.copyWith(dns: dns);
        final nextOverrideDns = historyRestore?.restoreDns == true
            ? historyRestore!.nextOverrideDns
            : enabled;
        final running =
            (enabled ||
                change != null ||
                historyRestore?.restoreDns == true ||
                historyRestore?.restoreRules == true) &&
            profile != null &&
            globalState.isStart;
        final files = <File, String?>{};
        final oldAliases = globalState.chainPolicyAliases;
        final oldInjectionLabels = globalState.injectionLabels;
        final oldGeneratedProfile = globalState.lastGeneratedConfigProfileId;
        final oldSummary = globalState.lastAggregateConfigSummary;
        final oldDiff = globalState.lastAggregateConfigDiff;
        var attemptedApply = false;
        var published = false;
        void Function()? publishController;
        Map<String, String>? remapped;
        void publish(Dns value) {
          _publishingDnsOverride = true;
          try {
            _ref.read(patchClashConfigProvider.notifier).value = _ref
                .read(patchClashConfigProvider)
                .copyWith(dns: value);
            _ref.read(needSetupProvider);
          } finally {
            _publishingDnsOverride = false;
          }
        }

        try {
          if (running) {
            final paths = [await appPath.configFilePath];
            final aggregate = globalState.config.aggregateForProfile(
              profile.id,
            );
            if (aggregate?.profileId case final id?) {
              paths.add(await appPath.getProfilePath(id));
            }
            for (final path in paths) {
              final file = File(path);
              files[file] = await file.exists()
                  ? await file.readAsString()
                  : null;
            }
            checkCurrent();
            if (change != null &&
                !change.receipt.matches(
                  utf8.encode(files.values.first ?? ''),
                )) {
              throw StateError(appLocalizations.ruleContextChanged);
            }
            final params = await globalState.getSetupParams(
              trace: trace,
              verifyCandidate: change?.verify,
              deferControllerPreferences:
                  change == null && historyRestore == null
                  ? null
                  : (commit) => publishController = commit,
              pathConfig: candidate.copyWith(
                mixedPort: effectiveMixedPort,
                tun: candidate.tun.copyWith(
                  enable: _ref.read(realTunEnableProvider) ?? false,
                ),
              ),
              profile: change != null
                  ? profile.copyWith(overrideData: change.next)
                  : historyRestore?.restoreRules == true
                  ? profile.copyWith(
                      overrideData: historyRestore!.nextOverrideData!,
                    )
                  : profile,
              preferCachedProviderNodes: true,
              cancellation: cancel,
              overrideDns: change != null
                  ? enabled
                  : historyRestore != null
                  ? nextOverrideDns
                  : true,
              validateBeforeWrite: true,
            );
            remapped = params.selectedMap;
            checkCurrent();
            _invalidateCoreReads();
            attemptedApply = true;
            committing = true;
            final error = await clashCore.setupConfig(params);
            if (error.isNotEmpty) throw StateError(error);
            checkCurrent();
          } else {
            final profileForValidation = historyRestore?.restoreRules == true
                ? profile!.copyWith(
                    overrideData: historyRestore!.nextOverrideData!,
                  )
                : profile;
            final raw = profile == null
                ? <String, dynamic>{'dns': dns.toCoreJson()}
                : await globalState.patchRawConfig(
                    patchConfig: candidate,
                    profile: profileForValidation,
                    overrideDns: historyRestore == null
                        ? true
                        : nextOverrideDns,
                    rethrowScriptErrors: true,
                    preferCachedProviderNodes: true,
                    cancellation: cancel,
                  );
            final error = await clashCore.validateConfig(
              await encodeYamlTask(raw),
            );
            if (error.isNotEmpty) throw FormatException(error);
            checkCurrent();
            // Validation alone must not replace the active configuration diff.
            globalState.lastAggregateConfigSummary = oldSummary;
            globalState.lastAggregateConfigDiff = oldDiff;
          }
          if (change != null) {
            setProfile(
              profile!.copyWith(
                overrideData: change.next,
                selectedMap: remapped!,
              ),
            );
          } else if (historyRestore != null) {
            if (historyRestore.restoreRules) {
              setProfile(
                profile!.copyWith(
                  overrideData: historyRestore.nextOverrideData!,
                  selectedMap: remapped ?? profile.selectedMap,
                ),
              );
            }
            if (historyRestore.restoreDns) {
              publish(dns);
              _ref.read(overrideDnsProvider.notifier).value =
                  historyRestore.nextOverrideDns;
            }
          } else {
            publish(dns);
          }
          published =
              change != null ||
              historyRestore != null ||
              _ref.read(patchClashConfigProvider).dns != patch.dns;
          if (!await preferences.saveConfig(globalState.config)) {
            throw StateError(
              appLocalizations.uiSettingsCouldNotBeSavedPleaseRetry,
            );
          }
          if (running) {
            if (change != null &&
                (_ref.read(currentProfileIdProvider) != profile.id ||
                    _ref.read(currentProfileProvider)?.overrideData !=
                        change.next ||
                    _coreGeneration != originalGeneration + 1)) {
              throw StateError(appLocalizations.ruleContextChanged);
            }
            if (historyRestore?.restoreRules == true &&
                (_ref.read(currentProfileIdProvider) != profile.id ||
                    _ref.read(currentProfileProvider)?.overrideData !=
                        historyRestore!.nextOverrideData ||
                    _coreGeneration != originalGeneration + 1)) {
              throw StateError(appLocalizations.ruleContextChanged);
            }
            publishController?.call();
            final receipt = trace.accepted(profile.id, _coreGeneration);
            globalState.lastAppliedConfig = receipt;
            pendingRuleUndo = change == null || change.undo
                ? null
                : RuleUndo(
                    receipt,
                    profile.overrideData,
                    change.next,
                    change.rule,
                    change.target,
                  );
            _scheduleCheckIpRefresh();
          }
          return running;
        } catch (error, stack) {
          if (published && change != null) {
            final active = _ref
                .read(profilesProvider)
                .getProfile(change.profile.id);
            if (active != null && active.overrideData == change.next) {
              setProfile(
                active.copyWith(
                  overrideData: change.profile.overrideData,
                  selectedMap: mapEquals(active.selectedMap, remapped)
                      ? change.profile.selectedMap
                      : active.selectedMap,
                ),
              );
            }
          } else if (published && historyRestore != null) {
            final active = _ref
                .read(profilesProvider)
                .getProfile(historyRestore.profile.id);
            if (historyRestore.restoreRules &&
                active?.overrideData == historyRestore.nextOverrideData) {
              setProfile(
                active!.copyWith(
                  overrideData: historyRestore.profile.overrideData,
                  selectedMap: mapEquals(active.selectedMap, remapped)
                      ? historyRestore.profile.selectedMap
                      : active.selectedMap,
                ),
              );
            }
            if (historyRestore.restoreDns &&
                _ref.read(patchClashConfigProvider).dns == dns) {
              publish(expected);
              _ref.read(overrideDnsProvider.notifier).value = enabled;
            }
          } else if (published &&
              _ref.read(patchClashConfigProvider).dns == dns) {
            publish(expected);
          }
          try {
            for (final entry in files.entries) {
              if (entry.value != null) {
                await writeTextAtomically(
                  entry.key,
                  entry.value!,
                  ownerOnly: true,
                );
              } else if (await entry.key.exists()) {
                await entry.key.delete();
              }
            }
            globalState.chainPolicyAliases = oldAliases;
            globalState.injectionLabels = oldInjectionLabels;
            globalState.lastGeneratedConfigProfileId = oldGeneratedProfile;
            globalState.lastAggregateConfigSummary = oldSummary;
            globalState.lastAggregateConfigDiff = oldDiff;
            // A pending explicit stop owns cleanup; never restart it to roll back.
            if (attemptedApply &&
                intent == _connectionIntent &&
                globalState.isStart &&
                files.values.first != null) {
              final rollback = await clashCore.setupConfig(
                SetupParams(
                  selectedMap: profile!.selectedMap,
                  testUrl: globalState.config.appSetting.testUrl,
                  overrideTestUrl: globalState.config.overrideTestUrl,
                ),
              );
              if (rollback.isNotEmpty) throw StateError(rollback);
            }
            if (published &&
                !await preferences.saveConfig(globalState.config)) {
              throw StateError('DNS persistence rollback failed');
            }
          } catch (_) {
            throw StateError(
              change == null
                  ? appLocalizations.dnsConfigRollbackFailed
                  : appLocalizations.ruleContextChanged,
            );
          }
          Error.throwWithStackTrace(error, stack);
        }
      }),
    );
  }

  Future<void> selectProfile(String profileId) {
    if (profileId != _ref.read(currentProfileIdProvider)) {
      _cancelDeferredStartupProfilePreparation();
    }
    final pending = _ref.read(pendingProfileIdProvider.notifier);
    pending.state = profileId;
    return _coreLifecycleLock.synchronized(() {
      if (pending.state != profileId) return;
      if (_ref.read(profilesProvider).getProfile(profileId) == null ||
          _ref.read(currentProfileIdProvider) == profileId) {
        pending.state = null;
        return;
      }
      _ref.read(currentProfileIdProvider.notifier).value = profileId;
    });
  }

  Future<void> selectAggregate(String? aggregateId) async {
    final config = globalState.config;
    final aggregate = config.aggregates
        .where((item) => item.id == aggregateId)
        .firstOrNull;
    final target =
        aggregate?.profileId ?? config.currentAggregate?.baseProfileId;
    if (target == null) return;
    // Let the ordinary profile lifecycle own loading, errors and rollback.
    await selectProfile(target);
  }

  Future<void> saveAggregate(
    AggregateProfile aggregate, {
    bool applyIfActive = true,
  }) async {
    final current = globalState.config;
    final exists = current.aggregates.any((item) => item.id == aggregate.id);
    final normalized = current
        .copyWith(
          aggregates: [
            for (final item in current.aggregates)
              if (item.id == aggregate.id) aggregate else item,
            if (!exists) aggregate,
          ],
        )
        .withAggregateProfiles();
    globalState.config = normalized.copyWith(
      currentProfileId: current.currentProfileId,
      currentAggregateId: normalized
          .aggregateForProfile(current.currentProfileId)
          ?.id,
    );
    setProfiles(globalState.config.profiles);
    await preferences.saveConfig(globalState.config);
    if (applyIfActive &&
        exists &&
        globalState.config.currentAggregate?.id == aggregate.id) {
      applyProfileDebounce(silence: true);
    }
  }

  Future<void> handleChangeProfile({
    bool hardRestart = false,
    required String? previousProfileId,
  }) {
    _cancelDeferredStartupProfilePreparation();
    final profileId = _ref.read(currentProfileIdProvider);
    return _coreLifecycleLock
        .synchronized(() async {
          if (profileId != _ref.read(currentProfileIdProvider)) return;
          if (previousProfileId != profileId) {
            _manualDelayTargets.clear();
            _ref.read(delayDataSourceProvider.notifier).value = {};
          }
          if (hardRestart) {
            _ref.read(isRestartingCoreProvider.notifier).state = true;
            try {
              await _restartCore();
            } on StartupCancelled {
              return;
            } catch (err) {
              _reportCoreRestartFailure(err);
              rethrow;
            } finally {
              _ref.read(isRestartingCoreProvider.notifier).state = false;
            }
          } else {
            if (system.isAndroid) {
              // Best-effort cleanup must not hold the lifecycle lock before apply/start.
              clashCoreForget(clashCore.flushDnsCache(), 'profile DNS cleanup');
            }
            final prevProfileId = _appliedProfileId ?? previousProfileId;
            _ref.read(isRestartingCoreProvider.notifier).state = true;
            try {
              if (prevProfileId != _ref.read(currentProfileIdProvider)) {
                await clashCore.refreshProfileTransport();
              }
              await _applyProfile(preferCachedProviderNodes: true);
              // Only a successful, still-current switch may retire existing
              // connections. A failed or superseded apply must preserve them.
              if (prevProfileId != profileId &&
                  _appliedProfileId == profileId &&
                  _ref.read(currentProfileIdProvider) == profileId &&
                  globalState.isStart &&
                  _ref.read(connectionTargetProvider) != false &&
                  _ref.read(appSettingProvider).closeConnections) {
                clashCoreForget(
                  clashCore.closeConnections(),
                  'profile connections cleanup',
                );
              }
            } on StartupCancelled {
              // Keep the user's selection for the next start, without showing
              // nodes from the previous, now stopped configuration as current.
              if (_appliedProfileId != profileId) {
                _ref.read(groupsProvider.notifier).value = [];
                _ref.read(providersProvider.notifier).value = [];
              }
              return;
            } catch (err) {
              await _reportProfileSwitchFailure(
                failedProfileId: profileId,
                restoreProfileId: prevProfileId,
                error: err,
              );
            } finally {
              _ref.read(isRestartingCoreProvider.notifier).state = false;
            }
          }
          _ref.read(logsProvider.notifier).value = FixedList(maxLength);
          _ref.read(requestsProvider.notifier).value = FixedList(maxLength);
          globalState.computeHeightMapCache = {};
          addCheckIpNumDebounce();
        })
        .whenComplete(() {
          if (!context.mounted) return;
          final pending = _ref.read(pendingProfileIdProvider.notifier);
          if (pending.state == profileId) pending.state = null;
        });
  }

  /// item 6 (P0) — report a failed profile switch honestly.
  ///
  /// Rolling the selection back stays the right call: staying on a config that
  /// works beats leaving the user on one that does not. What was wrong was doing
  /// it **silently** — the user saw "nothing happened", with no way to tell
  /// which config was actually live. That is precisely the state that reads as
  /// "every subscription turned into the same thing": the list says one thing,
  /// the running config is another.
  ///
  /// Two things this now does that it did not before:
  /// * names the profile that failed and the one still in effect;
  /// * says so when the fallback *also* fails, instead of swallowing it.
  Future<void> _reportProfileSwitchFailure({
    required String? failedProfileId,
    required String? restoreProfileId,
    required Object error,
  }) async {
    final profiles = _ref.read(profilesProvider);
    final failedLabel = _profileLabel(profiles, failedProfileId);
    final restoreLabel = _profileLabel(profiles, restoreProfileId);

    // A newer explicit choice owns the next queued apply. Do not overwrite it
    // when an older request fails.
    if (_ref.read(currentProfileIdProvider) != failedProfileId) {
      commonPrint.log(
        '[Profile] Superseded switch failed: ${error.formatError}',
      );
      return;
    }
    // This transaction restores the previous config below. Publishing its
    // selection must not enqueue another switch: if both configs fail (for
    // example unavailable local storage), that would bounce between them.
    _publishingProfileRollback = true;
    try {
      _ref.read(currentProfileIdProvider.notifier).value = restoreProfileId;
      _ref.read(needSetupProvider);
    } finally {
      _publishingProfileRollback = false;
    }
    var restored = true;
    try {
      await _applyProfile(preferCachedProviderNodes: true);
    } catch (_) {
      restored = false;
    }

    final reason = error.formatError;
    commonPrint.log(
      '[Profile] Switch to "$failedLabel" failed: $reason '
      '| rolled back to "$restoreLabel": $restored',
    );
    globalState.showMessage(
      title: appLocalizations.switchProfileFailed,
      message: TextSpan(
        children: [
          if (failedLabel case final label?) TextSpan(text: '"$label"\n'),
          TextSpan(text: reason),
          TextSpan(text: '\n\n'),
          if (restored)
            TextSpan(
              text: restoreLabel == null
                  ? appLocalizations.noProfileInEffect
                  : appLocalizations.stillUsingProfile(restoreLabel),
            )
          else
            TextSpan(text: appLocalizations.profileFallbackFailed),
        ],
      ),
    );
  }

  /// The label of a profile, or null when the id is unknown or absent.
  static String? _profileLabel(List<Profile> profiles, String? id) {
    if (id == null) return null;
    for (final profile in profiles) {
      if (profile.id == id) return profile.label;
    }
    return null;
  }

  void _reportCoreRestartFailure(Object error) {
    final message = error.formatError;
    commonPrint.log('[Core] Restart failed: ${error.formatErrorLog}');
    globalState.showNotifier('${appLocalizations.restartCoreTitle}: $message');
  }

  void updateBrightness() {
    _ref.read(systemBrightnessProvider.notifier).value =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  bool _isProfileUpdateNeeded(Profile profile) {
    if (!profile.autoUpdate) return false;
    if (profile.type == ProfileType.file) return false;
    if (profile.isUpdating) return false;
    final lastUpdate = profile.lastUpdateDate;
    if (lastUpdate == null) return true;
    final expectedNextUpdate = lastUpdate.add(profile.autoUpdateDuration);
    return DateTime.now().difference(expectedNextUpdate) >
        const Duration(minutes: 1);
  }

  Future<void> autoUpdateProfiles() async {
    // P2.6-D: the loop head used to read the provider *outside* any boundary, so
    // a throwing read (e.g. the provider container is already disposed) escaped
    // the method entirely. Both call sites are fire-and-forget — the 24h timer
    // in `application.dart` and `init()` below — so it surfaced as an unhandled
    // async error with no `await` above it to catch it.
    //
    // Reading inside an explicit boundary keeps the previous outcome (the run is
    // abandoned) while making it diagnosable instead of fatal. The per-profile
    // `try` is unchanged, so one bad profile still does not stop the others.
    try {
      for (final profile in _ref.read(profilesProvider)) {
        if (!_isProfileUpdateNeeded(profile)) continue;
        try {
          await updateProfile(profile, validate: false);
        } catch (e) {
          commonPrint.log(
            '[AutoUpdate] Failed to update ${profile.label ?? profile.id}: ${e.formatErrorLog}',
          );
        }
      }
    } catch (e, stackTrace) {
      commonPrint.log('[AutoUpdate] Failed to read profiles: $e\n$stackTrace');
    }
  }

  Future<void> checkAndUpdateMissedProfiles() async {
    final profilesToUpdate = <Profile>[];
    // P2.6-D: same loop-head read boundary as `autoUpdateProfiles()`. Its caller
    // (`AppStateManager`) also invokes this fire-and-forget, so an escaping read
    // error became an unhandled async error. Returning here keeps the previous
    // behaviour — the throw aborted the run before `_syncExternalProviders()`.
    try {
      for (final profile in _ref.read(profilesProvider)) {
        if (!_isProfileUpdateNeeded(profile)) continue;
        profilesToUpdate.add(profile);
      }
    } catch (e, stackTrace) {
      commonPrint.log(
        '[MissedUpdate] Failed to read profiles: $e\n$stackTrace',
      );
      return;
    }
    if (profilesToUpdate.isNotEmpty) {
      var updated = false;
      for (final profile in profilesToUpdate) {
        try {
          await updateProfile(profile, validate: false);
          updated = true;
        } catch (e) {
          commonPrint.log(
            '[MissedUpdate] Failed to update ${profile.label ?? profile.id}: ${e.formatErrorLog}',
          );
        }
        if (profilesToUpdate.length > 1) {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
      if (updated) {
        commonPrint.log('Updating external providers');
      }
    }

    await _syncExternalProviders();
  }

  Future<void> _syncExternalProviders() async {
    final generation = _coreGeneration;
    final profileId = _ref.read(currentProfileIdProvider);
    try {
      final providers = await clashCore.getExternalProviders();
      if (_disposed ||
          !context.mounted ||
          generation != _coreGeneration ||
          profileId != _ref.read(currentProfileIdProvider)) {
        return;
      }
      if (providers.isEmpty) return;
      _ref.read(providersProvider.notifier).value = providers;
    } catch (e) {
      commonPrint.log('[Sync] Failed to sync external providers: $e');
    }
  }

  Future<void> updateGroups({List<ExternalProvider>? preloadedProviders}) {
    return _coreLifecycleLock.synchronized(
      () => _updateGroups(preloadedProviders: preloadedProviders),
    );
  }

  static const List<Duration> _kGroupRetryDelays = [
    Duration.zero,
    Duration(milliseconds: 50),
    Duration(milliseconds: 150),
    Duration(milliseconds: 400),
  ];

  Future<List<Group>> _retryGetProxiesGroups(
    List<ExternalProvider>? preloadedProviders,
  ) async {
    for (var attempt = 0; attempt < _kGroupRetryDelays.length; attempt++) {
      if (attempt > 0) {
        await Future.delayed(_kGroupRetryDelays[attempt]);
      }
      final groups = await clashCore.getProxiesGroups(
        preloadedProviders: preloadedProviders,
      );
      if (groups.isNotEmpty) return groups;
    }
    return [];
  }

  void _handleUpdateGroupsError(int generation, dynamic e) {
    if (generation != _coreGeneration) {
      return;
    }
    final currentGroups = _ref.read(groupsProvider);
    final isInitialLoad = currentGroups.isEmpty;
    final maxRetryRounds = isInitialLoad ? 6 : 4;
    final retryDelay = isInitialLoad
        ? const Duration(seconds: 2)
        : const Duration(seconds: 3);
    if (currentGroups.isNotEmpty) {
      commonPrint.log('updateGroups error: $e');
    }

    if (_updateGroupsRetryCount >= maxRetryRounds) {
      _updateGroupsRetryCount = 0;
      return;
    }
    _updateGroupsRetryCount++;
    _updateGroupsRetryTimer?.cancel();
    _updateGroupsRetryTimer = Timer(retryDelay, () {
      if (generation != _coreGeneration) return;
      Zone.root.run(() {
        unawaited(updateGroups());
      });
    });
  }

  Future<void> _updateGroups({
    List<ExternalProvider>? preloadedProviders,
    bool strict = false,
  }) async {
    if (_updatingGroupsGeneration == _coreGeneration) {
      commonPrint.log('updateGroups already in progress, skipping');
      return;
    }
    final generation = _coreGeneration;
    _updatingGroupsGeneration = generation;
    final profileId = _ref.read(currentProfileIdProvider);
    bool isCurrent() =>
        !_disposed &&
        context.mounted &&
        generation == _coreGeneration &&
        profileId == _ref.read(currentProfileIdProvider) &&
        (_appliedProfileId == null || _appliedProfileId == profileId);

    try {
      if (!isCurrent()) return;
      final currentGroups = _ref.read(groupsProvider);

      final newGroups = await _retryGetProxiesGroups(preloadedProviders);
      if (!isCurrent()) return;

      if (newGroups.isEmpty) {
        if (strict) throw StateError('Core proxy groups are unavailable');
        _handleUpdateGroupsError(
          generation,
          'getProxiesGroups returned empty after inner retries',
        );
        return;
      }

      try {
        final activeMode = await clashCore.getMode();
        if (!isCurrent()) return;
        final currentMode = _ref.read(patchClashConfigProvider).mode;
        if (activeMode != currentMode) {
          if (DateTime.now().difference(_lastModeChangeTime) >
              const Duration(seconds: 2)) {
            _ref
                .read(patchClashConfigProvider.notifier)
                .updateState((state) => state.copyWith(mode: activeMode));
            if (activeMode == Mode.global) {
              updateCurrentGroupName(GroupName.GLOBAL.name);
            }
            addCheckIpNumDebounce();
          }
        }
      } catch (e) {
        commonPrint.log('Failed to sync active mode: $e');
      }
      if (!isCurrent()) return;

      final currentProfile = _ref.read(currentProfileProvider);
      if (currentProfile != null) {
        final selectedMap = Map<String, String>.from(
          currentProfile.selectedMap,
        );
        bool hasChanged = false;

        for (final newGroup in newGroups) {
          final oldGroup = currentGroups.firstWhereOrNull(
            (g) => g.name == newGroup.name,
          );

          if (newGroup.type == GroupType.Selector) {
            if (oldGroup != null && newGroup.now != oldGroup.now) {
              if (selectedMap[newGroup.name] != newGroup.realNow) {
                selectedMap[newGroup.name] = newGroup.realNow;
                hasChanged = true;
              }
            }
          } else if (newGroup.type.isComputedSelected) {
            final nativeLock = newGroup.fixed;
            if (nativeLock != null) {
              final validLock = newGroup.all.any((p) => p.name == nativeLock)
                  ? nativeLock
                  : '';
              if ((selectedMap[newGroup.name] ?? '') != validLock) {
                if (validLock.isEmpty) {
                  selectedMap.remove(newGroup.name);
                } else {
                  selectedMap[newGroup.name] = validLock;
                }
                hasChanged = true;
              }
            }
          }
        }

        if (hasChanged) {
          _ref
              .read(profilesProvider.notifier)
              .setProfile(currentProfile.copyWith(selectedMap: selectedMap));
        }
      }

      if (currentGroups.isNotEmpty) {
        bool activeProxyChanged = false;
        for (final newGroup in newGroups) {
          final oldGroup = currentGroups.firstWhereOrNull(
            (g) => g.name == newGroup.name,
          );
          if (oldGroup != null && oldGroup.now != newGroup.now) {
            activeProxyChanged = true;
            break;
          }
        }
        if (activeProxyChanged) {
          _invalidateGroupDelays();
          addCheckIpNumDebounce();
        }
      }

      final proxiesStyle = _ref.read(proxiesStyleSettingProvider);
      if (!proxiesStyle.hasCustomizedStyle) {
        final hasGroupIcons = newGroups.any((g) => g.icon.trim().isNotEmpty);
        if (hasGroupIcons &&
            (proxiesStyle.type != ProxiesType.list ||
                proxiesStyle.iconStyle != ProxiesIconStyle.icon)) {
          _ref.read(proxiesStyleSettingProvider.notifier).updateState((state) {
            return state.copyWith(
              type: ProxiesType.list,
              iconStyle: ProxiesIconStyle.icon,
            );
          });
        }
      }

      _ref.read(groupsProvider.notifier).value = newGroups;
      _groupsRefreshGeneration = generation;
      _updateGroupsRetryCount = 0;
      _updateGroupsRetryTimer?.cancel();
      _updateGroupsRetryTimer = null;
      return;
    } catch (e) {
      if (!isCurrent()) return;
      if (strict) rethrow;
      _handleUpdateGroupsError(generation, e);
    } finally {
      if (_updatingGroupsGeneration == generation) {
        _updatingGroupsGeneration = null;
      }
    }
  }

  Future<void> updateProfiles() async {
    // P2.6-D: third and last loop-head provider read of the same shape — kept
    // consistent with `autoUpdateProfiles()` / `checkAndUpdateMissedProfiles()`
    // so that no profile-update loop reads the provider outside a boundary.
    try {
      for (final profile in _ref.read(profilesProvider)) {
        if (profile.type == ProfileType.file) {
          continue;
        }
        try {
          await updateProfile(profile);
        } catch (e) {
          commonPrint.log(
            '[UpdateProfiles] Failed to update ${profile.label ?? profile.id}: ${e.formatErrorLog}',
          );
        }
      }
    } catch (e, stackTrace) {
      commonPrint.log(
        '[UpdateProfiles] Failed to read profiles: $e\n$stackTrace',
      );
    }
  }

  Future<void> savePreferences() async {
    await preferences.saveConfig(globalState.config);
  }

  /// Resume native URLTest selection after a probe, preserving explicit locks.
  Future<void> selectFastestForGroup(String groupName) async {
    if (groupName.isEmpty) return;
    final profileId = _ref.read(currentProfileIdProvider);
    await _coreLifecycleLock.synchronized(() async {
      if (profileId != _ref.read(currentProfileIdProvider)) return;
      final group = _ref
          .read(groupsProvider)
          .firstWhereOrNull((group) => group.name == groupName);
      if (group?.type != GroupType.URLTest) return;
      if (_ref.read(selectedMapProvider)[groupName]?.isNotEmpty == true) return;

      try {
        await clashCore.changeProxy(
          ChangeProxyParams(groupName: groupName, proxyName: ''),
        );
        await updateGroups();
      } catch (error) {
        commonPrint.log('selectFastestForGroup($groupName) failed: $error');
      }
    });
  }

  Future<void> changeProxy({
    required String groupName,
    required String proxyName,
  }) {
    final profileId = _ref.read(currentProfileIdProvider);
    return _coreLifecycleLock.synchronized(() async {
      if (profileId == null ||
          profileId != _ref.read(currentProfileIdProvider)) {
        throw StateError(appLocalizations.checkOrAddProfile);
      }
      final linked = await _changeProxyWithChainPolicies(
        ChangeProxyParams(groupName: groupName, proxyName: proxyName),
      );
      if (profileId != _ref.read(currentProfileIdProvider)) {
        throw StateError(appLocalizations.checkError);
      }
      final current = await clashCore.readProxySelection(groupName);
      if (profileId != _ref.read(currentProfileIdProvider)) {
        throw StateError(appLocalizations.checkError);
      }
      if (current == null ||
          (current.fixed != null
              ? current.fixed != proxyName
              : proxyName.isNotEmpty && current.now != proxyName)) {
        updateGroupsDebounce();
        throw StateError(appLocalizations.checkError);
      }
      // A startup snapshot may still contain the selection from before this RPC.
      _backgroundLoadVersion++;
      _discardObservedRoute();
      updateCurrentSelectedMap(groupName, proxyName);
      for (final entry in linked.entries) {
        updateCurrentSelectedMap(entry.key, entry.value);
      }
      if (_ref.read(appSettingProvider).closeConnections) {
        clashCoreForget(
          clashCore.closeConnections(),
          'node connections cleanup',
        );
      }
      clashCoreForget(clashCore.flushDnsCache(), 'node DNS cleanup');
      await updateGroups();
      _scheduleCheckIpRefresh();
    });
  }

  Future<Map<String, String>> _changeProxyWithChainPolicies(
    ChangeProxyParams params,
  ) async {
    final loaded = _ref.read(groupsProvider).map((g) => g.name).toSet();
    final targets = {params.groupName: params.proxyName};
    for (final entry in globalState.chainPolicyAliases.entries) {
      if (entry.value.source == params.groupName &&
          loaded.contains(entry.key)) {
        targets[entry.key] =
            entry.value.members[params.proxyName] ?? params.proxyName;
      }
    }
    if (targets.length == 1) {
      await clashCore.changeProxy(params);
      return const {};
    }
    final previous = await clashCore.clashInterface.getProxies();
    final old = <String, String>{};
    for (final name in targets.keys) {
      final value = previous[name];
      if (value is! Map) throw StateError(appLocalizations.checkError);
      old[name] = (value['fixed'] ?? value['now'] ?? '').toString();
    }
    final attempted = <String>[];
    try {
      for (final entry in targets.entries) {
        attempted.add(entry.key);
        await clashCore.changeProxy(
          ChangeProxyParams(groupName: entry.key, proxyName: entry.value),
        );
      }
      final confirmed = await clashCore.clashInterface.getProxies();
      for (final entry in targets.entries) {
        final value = confirmed[entry.key];
        if (value is! Map ||
            (value['fixed'] != null
                ? value['fixed'] != entry.value
                : entry.value.isNotEmpty && value['now'] != entry.value)) {
          throw StateError(appLocalizations.checkError);
        }
      }
    } catch (_) {
      for (final name in attempted.reversed) {
        try {
          await clashCore.changeProxy(
            ChangeProxyParams(groupName: name, proxyName: old[name]!),
          );
        } catch (error) {
          commonPrint.log(
            'Policy selection rollback failed: ${error.runtimeType}',
          );
        }
      }
      rethrow;
    }
    return Map<String, String>.from(targets)..remove(params.groupName);
  }

  /// Applies a `group -> proxy` map to the core.
  ///
  /// Returns `true` only when every requested change was accepted **and** the
  /// follow-up read-back confirms it. A rejected change is rolled back out of
  /// the selection map, so the UI never keeps a node the core did not accept.
  ///
  /// Every caller today only `await`s this, so the result is additive; it
  /// exists so a caller that needs to know does not have to re-derive it from a
  /// provider that may be stale.
  Future<bool> changeProxiesBatch(Map<String, String> groupToProxyMap) async {
    final profileId = _ref.read(currentProfileIdProvider);
    return _coreLifecycleLock.synchronized(() async {
      if (profileId != _ref.read(currentProfileIdProvider)) return false;
      return _changeProxiesBatch(groupToProxyMap, profileId);
    });
  }

  Future<bool> _changeProxiesBatch(
    Map<String, String> groupToProxyMap,
    String? profileId,
  ) async {
    if (groupToProxyMap.isEmpty) return true;
    _backgroundLoadVersion++;

    // Snapshot what the optimistic write below is about to overwrite, so a
    // rejected change can be undone one group at a time.
    final currentProfile = _ref.read(currentProfileProvider);
    final previous = <String, String>{
      for (final group in groupToProxyMap.keys)
        group: currentProfile?.selectedMap[group] ?? '',
    };

    for (final entry in groupToProxyMap.entries) {
      updateCurrentSelectedMap(entry.key, entry.value);
    }

    var allAccepted = true;
    for (final entry in groupToProxyMap.entries) {
      try {
        final linked = await _changeProxyWithChainPolicies(
          ChangeProxyParams(groupName: entry.key, proxyName: entry.value),
        );
        for (final alias in linked.entries) {
          updateCurrentSelectedMap(alias.key, alias.value);
        }
      } catch (e) {
        if (profileId != _ref.read(currentProfileIdProvider)) return false;
        allAccepted = false;
        commonPrint.log('Failed to change proxy for group ${entry.key}: $e');
        // The core still holds the old node. Keeping the optimistic value
        // would show a selection that does not exist, and `updateGroups()`
        // cannot repair it: its reconciliation is gated on the core's `now`
        // actually changing, which is exactly what did not happen.
        updateCurrentSelectedMap(entry.key, previous[entry.key] ?? '');
      }
      if (profileId != _ref.read(currentProfileIdProvider)) return false;
    }

    _discardObservedRoute();
    if (_ref.read(appSettingProvider).closeConnections) {
      await clashCore.closeConnections();
    }
    await clashCore.flushDnsCache();
    await updateGroups();
    if (profileId != _ref.read(currentProfileIdProvider)) return false;
    _scheduleCheckIpRefresh();

    // `updateGroups()` swallows its own failures (`_handleUpdateGroupsError`
    // returns without touching the provider), so returning from it is not
    // evidence that the read-back landed. Confirm against what the core
    // actually reports — an unverifiable change is not a successful one.
    //
    // The rollback has to happen here too, not only in the `catch` above: a
    // core can accept the call (no exception) and still not move, or the
    // read-back can miss the group entirely. Leaving the optimistic value in
    // either case would report a failure while the UI still shows the new
    // node — a fake state, not a failure report.
    final groups = _ref.read(groupsProvider);
    var allConfirmed = true;
    for (final entry in groupToProxyMap.entries) {
      final matches = groups.where((g) => g.name == entry.key);
      final confirmed =
          matches.isNotEmpty && (matches.first.now ?? '') == entry.value;
      if (confirmed) continue;
      allConfirmed = false;
      // Per group: confirmed groups keep their real state, and groups outside
      // the batch are never touched.
      updateCurrentSelectedMap(entry.key, previous[entry.key] ?? '');
    }
    return allAccepted && allConfirmed;
  }

  Future<void> handleBackOrExit() async {
    if (_ref.read(backBlockProvider)) {
      return;
    }
    if (system.isDesktop) {
      await window?.hide(beforeHide: savePreferences);
      return;
    }
    await system.back();
  }

  void backBlock() {
    _ref.read(backBlockProvider.notifier).value = true;
  }

  void unBackBlock() {
    _ref.read(backBlockProvider.notifier).value = false;
  }

  Future<void> setProcessPriority(bool enable) async {
    if (!system.isWindows) return;

    try {
      await system.setProcessPriority(
        '${AppIdentity.mainExecutableName}.exe',
        enable,
      );
      await helperClient.setProcessPriority(
        '${AppIdentity.coreExecutableName}.exe',
        enable,
      );
    } catch (e) {
      commonPrint.log('Set process priority error: $e');
      rethrow;
    }
  }

  /// Shared exit / restart chain (P9B-D1 + P9B-D3).
  ///
  /// Every cleanup step is independent: a throwing step is logged and the rest
  /// still run. Before this the whole chain was one `try` block, so a throw in
  /// `savePreferences()` skipped the system-proxy release and left the OS
  /// pointing at a port that no longer exists.
  late final LifecycleTeardown _teardown = LifecycleTeardown(
    steps: _teardownSteps,
    onExit: () async {
      final lock = _exitLock;
      if (lock != null && !lock.isCompleted) lock.complete();
      system.exit();
    },
    onRestart: Restart.restartApp,
  );

  /// The order is load-bearing:
  ///  * observers stop before persistence is flushed, so no new sample lands
  ///    while the flush is in flight;
  ///  * the proxy is released before the core goes down, so a crash between the
  ///    two cannot leave the OS pointing at a dead listener;
  ///  * the helper stops last — it may be the process that owns the core.
  List<TeardownStep> _teardownSteps() => [
    TeardownStep('tray', () async {
      if (system.isDesktop) await trayManager.destroy();
    }),
    TeardownStep('wakelock', () async => stopWakelockAutoRecovery()),
    TeardownStep(
      'network-fingerprint',
      () async => networkFingerprintProvider.stop(),
    ),
    TeardownStep('background-mode', () => globalState.handleBackground()),
    TeardownStep('android-vpn-service', () async {
      if (!system.isAndroid) return;
      final stopped = await vpn_service.service?.stopVpn().timeout(
        const Duration(seconds: 3),
      );
      if (stopped != true) {
        throw StateError('Android VPN service did not confirm shutdown');
      }
    }, keepOnRestart: true),
    TeardownStep('tun-flag', () async {
      if (!system.isDesktop) return;
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_tun_running', false);
    }),
    TeardownStep('save-preferences', () => savePreferences()),
    TeardownStep('proxy-release', () async {
      if (proxy == null) return;
      // B3 — releases only what this instance set, and only while the system
      // still holds exactly that. An external program that changed the proxy
      // meanwhile wins; we drop our claim without touching it.
      final outcome = await ProxyOwnership.release(reason: 'exit');
      if (outcome != ProxyReleaseOutcome.restored &&
          outcome != ProxyReleaseOutcome.notOwned) {
        commonPrint.log('Proxy release on exit: ${outcome.name}');
      }
    }),
    TeardownStep('reliability-stats', () async {
      await chainProxyManager.flushReliabilityStats().timeout(
        const Duration(seconds: 2),
      );
    }),
    TeardownStep('core-shutdown', () async {
      // Desktop reaping can spend two seconds on graceful exit, then two on
      // forced exit. Allow both attempts and IPC cleanup before reporting a
      // timeout; runTeardown still collects the failure and runs later steps.
      try {
        await clashCore.shutdown().timeout(const Duration(seconds: 5));
      } finally {
        if (clashService != null) {
          await clashService!.destroy();
        }
      }
    }),
    TeardownStep('macos-dns', () async {
      if (macOS != null) await macOS!.updateDns(true);
    }),
    TeardownStep('helper-stop', () async {
      if (!system.isWindows) return;
      // B2 — `stopHelperService` keeps its own ownership gate; nothing here
      // widens it. 6 s: IPC <=2 s + 4x500 ms SCM poll.
      final outcome = await Windows().stopHelperService().timeout(
        const Duration(seconds: 6),
      );
      if (outcome != HelperStopOutcome.stopped) {
        commonPrint.log(
          'Helper service not confirmed stopped on exit: ${outcome.name}',
        );
      }
    }, keepOnRestart: true),
    // A control port file left behind by a dead instance costs the next launch
    // three 1 s connect timeouts before it can conclude "nothing is running".
    // `dispose()` calls `ExternalControl.stop()` without awaiting, so that
    // unlink raced process exit and usually lost. Await it here, inside the
    // chain that already waits, and keep it on restart so the successor can
    // still probe this instance.
    TeardownStep(
      'external-control',
      () => ExternalControl.stop(),
      keepOnRestart: true,
    ),
  ];

  Future<void> handleExit() async {
    if (_exitLock != null) {
      return _exitLock!.future;
    }
    _exitLock = Completer<void>();
    globalState.isExiting = true;
    await _teardown.run(restart: false);
  }

  /// P9B-D3 — restart through the same chain as exit.
  ///
  /// Returns the teardown result so a caller can tell whether the restart
  /// happened after a clean shutdown. The restart itself is never skipped when
  /// a step fails: stranding the user in a half-torn-down process is worse, and
  /// the failure list is logged rather than reported as success.
  Future<TeardownResult> restartApp() async {
    globalState.isExiting = true;
    final result = await _teardown.run(restart: true);
    if (!result.clean) {
      commonPrint.log('Restarting with cleanup failures: $result');
    }
    return result;
  }

  Future handleClear() async {
    await preferences.clearPreferences();
    commonPrint.log('clear preferences');
    globalState.config = Config(
      themeProps: defaultThemeProps,
      networkProps: defaultNetworkProps.copyWith(systemProxy: system.isDesktop),
    );
  }

  Future<void> autoCheckUpdate() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final lastCheckTime = prefs?.getInt('last_check_update_time') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    final isAutoCheck = _ref.read(appSettingProvider).autoCheckUpdate;

    final forceCheck =
        (now - lastCheckTime) > const Duration(days: 28).inMilliseconds;

    if (!isAutoCheck && !forceCheck) return;

    // Both channels. With auto-check on the user wants to hear about a new
    // stable build *and* a new preview one, so ask both and report the higher
    // version — the preview feed is a superset, so a tie can only happen when
    // both point at the same tag.
    final results = await Future.wait([
      request.checkForUpdate(),
      request.checkForUpdate(includePrerelease: true),
    ]);
    Map<String, dynamic>? best;
    for (final res in results) {
      if (res == null) continue;
      if (best == null ||
          utils.compareVersions(
                (res['tag_name'] as String).replaceAll('v', ''),
                (best['tag_name'] as String).replaceAll('v', ''),
              ) >
              0) {
        best = res;
      }
    }
    if (best != null) {
      // handleError: true is also the flag that lets the dialog appear in
      // pre-release builds — without it every RC silently swallowed the notice.
      await checkUpdateResultHandle(data: best, handleError: true);
    }

    await prefs?.setInt('last_check_update_time', now);
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool handleError = false,
  }) async {
    if (globalState.isPre && !handleError) {
      return;
    }
    if (data != null) {
      final tagName = data['tag_name'];
      final body = data['body'];
      final submits = utils.parseReleaseBody(body);
      const String assetSuffix = String.fromEnvironment('APP_ASSET_SUFFIX');
      final linuxArchitecture = switch (Abi.current()) {
        Abi.linuxX64 => 'amd64',
        Abi.linuxArm64 => 'arm64',
        _ => null,
      };
      final linuxOsRelease = system.isLinux
          ? await File('/etc/os-release').readAsString().catchError((_) => '')
          : '';
      if (!context.mounted) return;
      final installSuffix = system.isAndroid
          ? (Abi.current() == Abi.androidArm64
                ? 'android-arm64-v8a.apk'
                : 'android-universal.apk')
          : system.isWindows
          ? (assetSuffix.isNotEmpty ? assetSuffix : 'windows-amd64-setup.exe')
          : system.isMacOS
          ? (assetSuffix.isNotEmpty
                ? assetSuffix
                : Abi.current() == Abi.macosArm64
                ? 'macos-arm64.dmg'
                : 'macos-amd64.dmg')
          : system.isLinux && linuxArchitecture != null
          ? resolveLinuxUpdateAssetSuffix(linuxOsRelease, linuxArchitecture)
          : null;
      if (installSuffix == null || appPath.isPortable) {
        final textTheme = context.textTheme;
        final confirmed = await globalState.showMessage(
          title: appLocalizations.discoverNewVersion,
          message: TextSpan(
            text: '$tagName\n',
            style: textTheme.headlineSmall,
            children: [
              for (final submit in submits)
                TextSpan(
                  text:
                      '\n${submit.startsWith('## ') ? submit.substring(3) : submit}',
                  style: submit.startsWith('## ')
                      ? textTheme.titleSmall
                      : textTheme.bodyMedium,
                ),
            ],
          ),
          confirmText: appLocalizations.goDownload,
        );
        if (confirmed != true) return;
        globalState.openUrl('https://github.com/$repository/releases/latest');
        return;
      }
      await globalState.showCommonDialog<void>(
        child: UpdateInstallDialog(
          tag: tagName.toString(),
          notes: submits,
          assetSuffix: installSuffix,
        ),
      );
    } else if (handleError) {
      globalState.showMessage(
        title: appLocalizations.checkUpdate,
        message: TextSpan(text: appLocalizations.checkUpdateError),
        cancelable: false,
      );
    }
  }

  Future<void> _handlePreference() async {
    if (await preferences.isInit) {
      return;
    }
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      final isExists = await file.exists();
      if (isExists) {
        await file.delete();
      }
    }
    await handleExit();
  }

  Future<void> _initCore() async {
    final timer = Stopwatch()..start();
    StartupTiming.mark('core_probe_start', log: commonPrint.log);
    final isInit = await clashCore.isInit;
    StartupTiming.mark(
      'core_probe_complete',
      log: commonPrint.log,
      duration: timer.elapsed,
    );
    if (!isInit) {
      _appliedPortSettings = null;
      _appliedProfileId = null;
      _ref.read(appliedMixedPortProvider.notifier).state = null;
      _coreStateSyncPending = true;
      timer.reset();
      StartupTiming.mark('core_bootstrap_start', log: commonPrint.log);
      if (!await clashCore.init()) {
        throw StateError('Core did not acknowledge initialization');
      }
      StartupTiming.mark(
        'core_bootstrap_complete',
        log: commonPrint.log,
        duration: timer.elapsed,
      );
    }
    if (_coreStateSyncPending) {
      timer.reset();
      StartupTiming.mark('core_state_sync_start', log: commonPrint.log);
      if (!await clashCore.setState(globalState.getCoreState())) {
        throw StateError('Core did not acknowledge state synchronization');
      }
      _coreStateSyncPending = false;
      StartupTiming.mark(
        'core_state_sync_complete',
        log: commonPrint.log,
        duration: timer.elapsed,
      );
    }
  }

  // Capture the target actually dispatched, even if the selected tab changes.
  String? lastSpeedTestOutbound;

  Future<void> speedTest() async {
    final target = switch (_ref.read(patchClashConfigProvider).mode) {
      Mode.direct => UsedProxy.DIRECT.name,
      Mode.global => UsedProxy.GLOBAL.name,
      Mode.rule =>
        activeProxyGroup(
              mode: Mode.rule,
              groups: _ref.read(groupsProvider),
              preferredName: getCurrentGroupName(),
            )?.name ??
            '',
    };
    final generation = _coreGeneration;
    lastSpeedTestOutbound = null;
    await clashCore.speedTest(outbound: target);
    if (generation == _coreGeneration) lastSpeedTestOutbound = target;
  }

  /// 内核看门狗：内核意外退出后自动拉起。
  ///
  /// 之前只有托盘菜单里的手动「重启内核」。内核崩掉时界面还是"已连接"，
  /// 用户只能靠上不了网发现，而且得自己找到那个菜单项。
  ///
  /// 只在内核**该在跑**的时候介入：用户手动停止、正在重启、或者 App 本来
  /// 就没启动时一律不碰。
  Timer? _coreWatchdogTimer;
  bool _watchdogActivated = false;
  int _coreDeadTicks = 0;
  int _coreRestartAttempts = 0;
  bool _coreRestartInFlight = false;

  /// 连续多少个 tick 判定死亡才动手。内核启动/重启的瞬间 `hasLiveProcess`
  /// 会短暂为 false，一次就重启会变成自己打断自己。
  static const _coreDeadTicksThreshold = 2;
  static const _coreWatchdogInterval = Duration(seconds: 5);
  static const _coreRestartBackoff = [
    Duration(seconds: 1),
    Duration(seconds: 5),
    Duration(seconds: 15),
  ];

  /// 看门狗的判定，抽成纯函数：给定"连续死了几拍"和"已经重启过几次"，
  /// 返回现在该不该动手。测试不需要起 Timer，也不用 mock 内核。
  @visibleForTesting
  static bool coreWatchdogWantsRestart({
    required int deadTicks,
    required int attempts,
  }) {
    if (deadTicks < _coreDeadTicksThreshold) return false;
    return attempts < _coreRestartBackoff.length;
  }

  void startCoreWatchdog() {
    if (_disposed) return;
    _watchdogActivated = true;
    _coreWatchdogTimer?.cancel();
    _coreWatchdogTimer = Timer.periodic(
      _coreWatchdogInterval,
      (_) => _checkCoreAlive(),
    );
  }

  void stopCoreWatchdog() {
    _coreWatchdogTimer?.cancel();
    _coreWatchdogTimer = null;
    _coreDeadTicks = 0;
  }

  Future<void> _checkCoreAlive() async {
    if (_coreRestartInFlight) return;

    final timer = _coreWatchdogTimer;
    final generation = _coreGeneration;
    bool stillExpected() =>
        context.mounted &&
        timer != null &&
        identical(timer, _coreWatchdogTimer) &&
        generation == _coreGeneration &&
        globalState.isStart &&
        !globalState.isExiting &&
        !_isStarting &&
        !_ref.read(isRestartingCoreProvider) &&
        _ref.read(connectionTargetProvider) == null;

    if (!stillExpected()) {
      _coreDeadTicks = 0;
      if (!globalState.isStart) _coreRestartAttempts = 0;
      return;
    }
    final health = await _watchdogCoreHealth();
    if (health == CoreHealthState.running) {
      _coreDeadTicks = 0;
      _coreRestartAttempts = 0;
      return;
    }
    if (health == CoreHealthState.starting ||
        health == CoreHealthState.unknown) {
      _coreDeadTicks = 0;
      return;
    }
    if (!stillExpected()) {
      _coreDeadTicks = 0;
      return;
    }

    _coreDeadTicks++;
    if (_coreDeadTicks < _coreDeadTicksThreshold) return;
    _coreDeadTicks = 0;

    if (!coreWatchdogWantsRestart(
      deadTicks: _coreDeadTicksThreshold,
      attempts: _coreRestartAttempts,
    )) {
      commonPrint.log(
        'core watchdog: giving up after $_coreRestartAttempts attempts',
      );
      globalState.showNotifier(appLocalizations.coreAutoRestartFailed);
      stopCoreWatchdog();
      return;
    }

    final delay = _coreRestartBackoff[_coreRestartAttempts];
    commonPrint.log(
      'core watchdog: core health check failed, retrying '
      '${_coreRestartAttempts + 1} '
      'after ${delay.inSeconds}s',
    );

    _coreRestartInFlight = true;
    try {
      await Future.delayed(delay);
      if (!stillExpected()) return;
      await _coreLifecycleLock.synchronized(() async {
        if (!stillExpected()) return;
        final health = await _watchdogCoreHealth();
        if (health == CoreHealthState.running) {
          _coreRestartAttempts = 0;
          return;
        }
        if (health == CoreHealthState.starting ||
            health == CoreHealthState.unknown) {
          _coreDeadTicks = 0;
          return;
        }
        if (!stillExpected()) return;
        _coreRestartAttempts++;
        if (_coreRestartAttempts == 1) {
          globalState.showNotifier(appLocalizations.coreAutoRestart);
        }
        await restartCore();
      });
    } catch (err) {
      commonPrint.log('core watchdog: restart failed: $err');
    } finally {
      _coreRestartInFlight = false;
    }
  }

  Future<CoreHealthState> _watchdogCoreHealth() async {
    if (!system.isDesktop) {
      return clashCore.hasLiveProcess
          ? CoreHealthState.running
          : CoreHealthState.stopped;
    }
    return (await CoreHealthService.instance.check()).state;
  }

  void startWakelockAutoRecovery() {
    if (_disposed) return;
    _wakelockSyncTimer?.cancel();
    _wakelockSyncTimer = Timer.periodic(const Duration(seconds: 168), (
      _,
    ) async {
      try {
        final userEnabled = _ref.read(wakelockStateProvider);

        if (!userEnabled) {
          stopWakelockAutoRecovery();
          return;
        }

        await syncWakelockIfNeeded();
      } catch (_) {}
    });
  }

  void stopWakelockAutoRecovery() {
    _wakelockSyncTimer?.cancel();
    _wakelockSyncTimer = null;
  }

  Future<void> syncWakelockIfNeeded() async {
    final userEnabled = _ref.read(wakelockStateProvider);
    if (!userEnabled) {
      stopWakelockAutoRecovery();
      return;
    }
    final actualState = await WakelockPlus.enabled;
    if (actualState) {
      return;
    }
    await WakelockPlus.enable();
  }

  Future<void> _initHighRefreshRateDefault() async {
    try {
      final androidVersion = await system.version;
      final currentSetting = _ref.read(appSettingProvider);

      final bool shouldEnableHighRefreshRate =
          androidVersion >= 31; // Android 12+

      if (currentSetting.enableHighRefreshRate != shouldEnableHighRefreshRate) {
        _ref
            .read(appSettingProvider.notifier)
            .updateState(
              (state) => state.copyWith(
                enableHighRefreshRate: shouldEnableHighRefreshRate,
              ),
            );
      }
    } catch (e) {
      commonPrint.log('Failed to initialize high refresh rate default: $e');
    }
  }

  Future<void> _handleNativeEvent(String method, dynamic arguments) async {
    if (_disposed || !context.mounted) return;
    if (method == 'networkChanged') {
      _syncNetworkEnvironmentRuntime();
      networkEnvironment.invalidateNetwork();
      detectionState.startCheck(clearPrevious: true);
      await refreshAndroidPrivateDnsOnNetworkChanged();
    } else if (method == 'vpnStartFailed') {
      networkEnvironment.observe(
        EnvironmentField.vpn,
        EnvironmentValue.failure,
        source: EnvironmentSource.androidCallback,
      );
      if (!_isStarting && !_ref.read(isRestartingCoreProvider)) {
        globalState.showNotifier(appLocalizations.networkErrorRetryLater);
      }
    } else if (method == 'runStateChanged') {
      final state = arguments as String?;
      networkEnvironment.observe(
        EnvironmentField.vpn,
        vpnEnvironmentValueFromRunState(state),
        source: EnvironmentSource.androidCallback,
      );
      if (state == 'STOP' && !_stoppingForRestart) {
        // Native revoke/notification stop can arrive while scripts are still
        // preparing, before waitForVpnStart installs its event listener.
        final cancellation = _cancelStart;
        if (cancellation != null && !cancellation.isCompleted) {
          cancellation.complete();
        }
      }
      if (state == 'STOP' &&
          !_stoppingForRestart &&
          !_isStarting &&
          _ref.read(connectionTargetProvider) == null &&
          _ref.read(runTimeProvider) != null) {
        final intent = _connectionIntent;
        unawaited(
          _coreLifecycleLock
              .synchronized(() async {
                if (_disposed || intent != _connectionIntent) return;
                final running = await globalState.isVpnServiceRunning().timeout(
                  const Duration(seconds: 3),
                );
                if (!_disposed &&
                    context.mounted &&
                    intent == _connectionIntent &&
                    !running) {
                  await _updateStatus(false);
                }
              })
              .catchError((Object error) {
                commonPrint.log('VPN stop synchronization failed: $error');
              }),
        );
      }
    }
  }

  Future<void> init({bool retry = false}) {
    if (_disposed || !context.mounted || _ref.read(initProvider)) {
      return Future<void>.value();
    }
    return _initializationFuture ??= _initialize(retry: retry).whenComplete(() {
      _initializationFuture = null;
    });
  }

  Future<void> _initialize({required bool retry}) async {
    _ref.read(connectionOperationErrorProvider.notifier).state = null;
    try {
      await _initializeApplication(retry: retry);
    } catch (error) {
      StartupTiming.mark(
        'controller_initialization_failed',
        log: commonPrint.log,
      );
      if (!_disposed && context.mounted) {
        stopCoreWatchdog();
        _ref.read(connectionOperationErrorProvider.notifier).state =
            redactDiagnosticText(error.formatError);
      }
      rethrow;
    }
  }

  Future<void> _initializeApplication({required bool retry}) async {
    if (_disposed || !context.mounted) return;
    final initializationTimer = Stopwatch()..start();
    StartupTiming.mark('controller_initialization_start', log: commonPrint.log);
    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
      }
    };

    startNativeEventListening();

    if (system.isAndroid) {
      await _initHighRefreshRateDefault();
    }
    if (_disposed || !context.mounted) return;

    try {
      final wakelockEnabled = await WakelockPlus.enabled;
      if (_disposed || !context.mounted) return;
      _ref.read(wakelockStateProvider.notifier).state = wakelockEnabled;

      if (wakelockEnabled) {
        startWakelockAutoRecovery();
      }
    } catch (e) {
      commonPrint.log('Failed to check wake lock status: $e');
    }

    await updateTray(true);
    if (_disposed || !context.mounted) return;

    final coreTimer = Stopwatch()..start();
    await _coreLifecycleLock.synchronized(() async {
      if (_disposed || !context.mounted) return;
      try {
        await _initCore();
      } catch (_) {
        if (!retry || !system.isDesktop) rethrow;
        // Retry a failed desktop transport once. Keep a responsive Core, and
        // never restart Android's native VPN merely to attach its Flutter UI.
        _invalidateCoreReads();
        await clashCore.clashInterface.reStart();
        await _initCore();
      }
    });
    if (_disposed || !context.mounted) return;
    StartupTiming.mark(
      'core_ready',
      log: commonPrint.log,
      duration: coreTimer.elapsed,
    );
    startCoreWatchdog();
    final connectionTimer = Stopwatch()..start();
    var connectionStateRecovered = false;
    try {
      await initializeConnectionState(deferProfilePreparation: true);
    } catch (e) {
      connectionStateRecovered = true;
      commonPrint.log('Connection initialization failed: $e');
      if (_disposed || !context.mounted) return;
      // A failed UI attachment must never reload a live or pending Android
      // session. The native service retains ownership of that connection.
      if (isProviderSnapshotReadFailure(e)) {
        commonPrint.log(
          '[Startup] skipping duplicate profile preparation after provider read failure',
        );
        _ref.read(connectionOperationErrorProvider.notifier).state =
            redactDiagnosticText(e.formatError);
      } else if (!system.isAndroid) {
        try {
          await applyProfile(silence: true, preferCachedProviderNodes: true);
        } catch (e2) {
          commonPrint.log('Fallback applyProfile also failed: $e2');
        }
      }
    }
    StartupTiming.mark(
      connectionStateRecovered
          ? 'connection_state_recovery'
          : 'connection_state_ready',
      log: commonPrint.log,
      duration: connectionTimer.elapsed,
    );

    if (_disposed || !context.mounted) return;
    final groupsTimer = Stopwatch()..start();
    if (!_deferredStartupProfilePreparation &&
        _groupsRefreshGeneration != _coreGeneration) {
      await updateGroups();
    }
    StartupTiming.mark(
      _deferredStartupProfilePreparation
          ? 'profile_setup_deferred'
          : _groupsRefreshGeneration == _coreGeneration
          ? 'proxy_groups_ready'
          : 'proxy_groups_pending',
      log: commonPrint.log,
      duration: groupsTimer.elapsed,
    );
    if (_disposed || !context.mounted) return;

    autoLaunch?.updateStatus(_ref.read(appSettingProvider).autoLaunch);
    autoUpdateProfiles();
    autoCheckUpdate();

    final isWindowVisible = await window?.isVisible ?? false;
    if (_disposed || !context.mounted) return;
    if (isWindowVisible) {
      window?.show();
    } else {
      if (!_ref.read(appSettingProvider).silentLaunch) {
        window?.show();
      } else {
        window?.hide();
      }
    }
    await syncDesktopRuntimeState(preferCurrentState: true);
    if (_disposed || !context.mounted) return;
    await updateTray(true, false, true);

    if (_disposed || !context.mounted) return;
    await _handlePreference();
    if (_disposed || !context.mounted) return;
    await _handlerDisclaimer();
    if (_disposed || !context.mounted) return;
    if (system.isWindows) {
      unawaited(
        setProcessPriority(
          _ref.read(appSettingProvider).enableHighPriority,
        ).catchError((e) {
          commonPrint.log('Failed to set initial process priority: $e');
        }),
      );
    }
    _ref.read(initProvider.notifier).value = true;
    _scheduleDeferredStartupProfilePreparation();
    unawaited(consumePendingAutoDelayTest());
    StartupTiming.mark(
      'controller_ready',
      log: commonPrint.log,
      duration: initializationTimer.elapsed,
    );
    if (globalState.isStart) {
      StartupTiming.mark('vpn_proxy_ready', log: commonPrint.log);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && context.mounted && _ref.read(initProvider)) {
        StartupTiming.homeFrameReady(log: commonPrint.log);
      }
    });
    _drainPendingStartupDelayRetry();
    if (_localIpRequest == 0 &&
        _ref
            .read(dashboardStateProvider)
            .dashboardWidgets
            .contains(DashboardWidget.intranetIp)) {
      unawaited(updateLocalIp());
    }
  }

  Future<void> initializeConnectionState({
    bool deferProfilePreparation = false,
  }) async {
    if (system.isAndroid) {
      final generation = _connectionIntent;
      final nativeService = vpn_service.service!;
      var state = await nativeService.getRunState().timeout(
        const Duration(seconds: 3),
      );
      if (generation != _connectionIntent) return;
      final wasPending = state == 'PENDING';
      if (wasPending) {
        final cancellation = Completer<void>();
        _cancelStart = cancellation;
        _ref.read(connectionTargetProvider.notifier).state = true;
        try {
          state = await nativeService.waitForSettledRunState(
            cancellation: cancellation.future,
          );
        } finally {
          if (identical(_cancelStart, cancellation)) _cancelStart = null;
          if (generation == _connectionIntent) {
            _ref.read(connectionTargetProvider.notifier).state = null;
          }
        }
        if (generation != _connectionIntent) return;
      }
      if (state == 'START') {
        final startedAt = await globalState.readStartTime().timeout(
          const Duration(seconds: 3),
          onTimeout: () => null,
        );
        if (generation != _connectionIntent) return;
        if (clashCore.clashInterface case AndroidClashInterface nativeCore) {
          try {
            final options = await nativeCore.getAndroidVpnOptions().timeout(
              const Duration(seconds: 2),
            );
            if (generation != _connectionIntent) return;
            if (options != null) {
              _ref.read(appliedMixedPortProvider.notifier).state = options.port;
            }
          } catch (error) {
            commonPrint.log('Read running Android proxy port failed: $error');
          }
          if (generation != _connectionIntent) return;
        }
        // The service engine already applied the profile, script and selected
        // nodes. Attaching the UI must not reload that live configuration.
        globalState.startTime =
            startedAt ?? globalState.startTime ?? DateTime.now();
        if (_ref.read(runTimeProvider) == null) {
          _ref.read(runTimeProvider.notifier).value = 0;
        }
        await updateStatus(true);
        return;
      } else {
        globalState.startTime = null;
      }
      if (state == 'STOP' && await nativeService.isSmartStopped()) {
        if (generation != _connectionIntent) return;
        _ref.read(isSmartStoppedProvider.notifier).set(true);
        _ref.read(runTimeProvider.notifier).value = null;
        globalState.stopUpdateTasks();
        return;
      }
      // Respect a failed/cancelled headless attempt instead of starting a
      // second attempt just because the UI opened during the first one.
      if (wasPending) {
        if (state == 'PENDING') {
          commonPrint.log(
            'Android service startup did not settle before UI deadline',
          );
          globalState.showNotifier(appLocalizations.networkErrorRetryLater);
        }
        return;
      }
      // Persisted runtime flags may survive Task Manager Stop / Force Stop.
      // The native launch policy gives those user stops priority over recovery.
      final automaticStartAllowed = await nativeService
          .isAutomaticStartAllowed()
          .timeout(const Duration(seconds: 3), onTimeout: () => false);
      if (generation != _connectionIntent) return;
      if (!automaticStartAllowed) {
        _ref.read(runTimeProvider.notifier).value = null;
        globalState.stopUpdateTasks();
        if (deferProfilePreparation) {
          // No VPN is being restored. The Core and native stop intent are
          // already known; profile materialization can happen after the first
          // interactive frame instead of holding the connection card at
          // "initializing" while providers or scripts are read.
          _deferStartupProfilePreparation();
          return;
        }
        await applyProfile(preferCachedProviderNodes: true);
        return;
      }
    } else if (system.isDesktop) {
      await syncDesktopRuntimeState();
    }

    final needRecovery = await _detectAbnormalExit();

    if (needRecovery) {
      commonPrint.log('Abnormal exit detected');
    }
    if (system.isMacOS && !globalState.isStart) {
      await macOS?.updateDns(true);
    }
    final hasProfile = _ref.read(currentProfileProvider) != null;
    final shouldStart = shouldStartAfterAppRecovery(
      hasProfile: hasProfile,
      isRunning: globalState.isStart,
      autoRun: _ref.read(appSettingProvider).autoRun,
      needsRecovery: needRecovery,
    );

    if (shouldStart) {
      try {
        final profile = _ref.read(currentProfileProvider);
        if (globalState.isStart &&
            profile?.useScriptOverride == true &&
            globalState.config.scriptProps.currentScript != null) {
          await applyProfile(silence: true, preferCachedProviderNodes: true);
        }
        await updateStatus(true);
      } catch (e) {
        commonPrint.log('Auto start failed: $e');
        if (isProviderSnapshotReadFailure(e)) {
          commonPrint.log(
            '[Startup] skipping duplicate auto-start profile preparation after provider read failure',
          );
          _ref.read(connectionOperationErrorProvider.notifier).state =
              redactDiagnosticText(e.formatError);
        } else {
          await applyProfile(preferCachedProviderNodes: true);
        }
        addCheckIpNumDebounce();
      }
    } else {
      // Restore the last usable provider snapshot before serving requests.
      // Explicit subscription updates still use applyProfile's fresh-read default.
      if (deferProfilePreparation) {
        // A user-triggered or automatic start still prepares the full topology
        // synchronously in _fastStart. Only this idle UI warm-up is deferred.
        _deferStartupProfilePreparation();
        return;
      }
      await applyProfile(preferCachedProviderNodes: true);
      addCheckIpNumDebounce();
    }
  }

  void _deferStartupProfilePreparation() {
    _deferredStartupProfilePreparation = true;
    _deferredStartupProfileId = _ref.read(currentProfileIdProvider);
    _deferredStartupCoreGeneration = _coreGeneration;
  }

  void _cancelDeferredStartupProfilePreparation() {
    _deferredStartupProfilePreparation = false;
    _deferredStartupProfileId = null;
    _deferredStartupCoreGeneration = null;
    final cancellation = _startupProfilePreparationCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }

  void _scheduleDeferredStartupProfilePreparation() {
    if (!_deferredStartupProfilePreparation) return;
    // Let the first interactive frame render before provider/script/aggregate
    // materialization competes for the UI isolate or Controller lock.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Zone.root.run(() {
        unawaited(_runDeferredStartupProfilePreparation());
      });
    });
  }

  Future<void> _runDeferredStartupProfilePreparation() async {
    if (!_deferredStartupProfilePreparation) return;
    final profileId = _deferredStartupProfileId;
    final generation = _deferredStartupCoreGeneration;
    _deferredStartupProfilePreparation = false;
    _deferredStartupProfileId = null;
    _deferredStartupCoreGeneration = null;

    bool isCurrent() =>
        !_disposed &&
        context.mounted &&
        !globalState.isExiting &&
        !globalState.isStart &&
        profileId == _ref.read(currentProfileIdProvider) &&
        generation == _coreGeneration &&
        _ref.read(connectionTargetProvider) == null &&
        _cancelStart == null;
    if (!isCurrent()) return;

    final timer = Stopwatch()..start();
    final cancellation = Completer<void>();
    _startupProfilePreparationCancellation = cancellation;
    try {
      final prepared = await _coreLifecycleLock.synchronized(() async {
        if (!isCurrent()) return false;
        checkStartupCancellation(cancellation);
        await _applyProfile(
          preferCachedProviderNodes: true,
          cancellation: cancellation,
        );
        return true;
      });
      if (!prepared ||
          _disposed ||
          !context.mounted ||
          globalState.isExiting ||
          cancellation.isCompleted) {
        return;
      }
      addCheckIpNumDebounce();
      StartupTiming.mark(
        'background_profile_ready',
        log: commonPrint.log,
        duration: timer.elapsed,
      );
    } on StartupCancelled {
      // The user action that cancelled idle preparation now owns the lock.
    } catch (error) {
      if (_disposed ||
          !context.mounted ||
          globalState.isExiting ||
          cancellation.isCompleted) {
        return;
      }
      if (profileId == _ref.read(currentProfileIdProvider)) {
        _ref.read(connectionOperationErrorProvider.notifier).state =
            redactDiagnosticText(error.formatError);
      }
      commonPrint.log(
        '[Startup] background profile preparation failed '
        'after ${timer.elapsedMilliseconds}ms: '
        '${redactDiagnosticText(error.formatError)}',
      );
    } finally {
      if (identical(_startupProfilePreparationCancellation, cancellation)) {
        _startupProfilePreparationCancellation = null;
      }
    }
  }

  Future<void> syncDesktopRuntimeState({
    bool preferCurrentState = false,
  }) async {
    if (!system.isDesktop) return;
    if (!preferCurrentState || !globalState.isStart) {
      await globalState.updateStartTime();
    }

    if (globalState.isStart) {
      if (_ref.read(runTimeProvider) == null) {
        _ref.read(runTimeProvider.notifier).value = 0;
      }
      await globalState.startUpdateTasks([updateTraffic]);
      return;
    }

    if (_ref.read(runTimeProvider) != null) {
      _ref.read(runTimeProvider.notifier).value = null;
    }
    globalState.stopUpdateTasks();
  }

  Future<bool> _detectAbnormalExit() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;

    if (system.isAndroid) {
      final isVpnRunningFlag = prefs?.getBool('is_vpn_running') ?? false;
      return !globalState.isStart && isVpnRunningFlag;
    }

    if (system.isDesktop) {
      final wasTunRunning = prefs?.getBool('is_tun_running') ?? false;
      return !globalState.isStart && wasTunRunning;
    }

    return false;
  }

  void setDelay(Delay delay, {bool background = false, bool startup = false}) {
    final target = DelayTestTarget(name: delay.name, url: delay.url);
    final previous = _ref.read(delayDataSourceProvider)[delay.url]?[delay.name];
    if (background || startup) {
      // The core also broadcasts manual probes through the health-check hook.
      // A new successful health/startup probe may replace an old timeout,
      // but must not overwrite a user's in-flight test or measured success.
      final recovered = (previous ?? 0) < 0 && (delay.value ?? 0) > 0;
      if (_activeDelayBatchTargets.containsKey(target) ||
          (_manualDelayTargets.containsKey(target) && !recovered)) {
        return;
      }
    } else {
      _manualDelayTargets[target] = null;
    }
    // A failed node stays hidden until its retry reports a result.
    if (delay.value == 0 &&
        _ref.read(proxiesStyleSettingProvider).hideTimeoutProxies &&
        (_ref.read(delayDataSourceProvider)[delay.url]?[delay.name] ?? 0) < 0) {
      return;
    }
    final isBackgroundTimeout =
        background && delay.value != null && delay.value! < 0;
    final timeoutCount = _backgroundTimeoutCounts[target] ?? 0;
    final keepFirstTimeout =
        isBackgroundTimeout && (previous ?? 0) > 0 && timeoutCount == 0;
    if (isBackgroundTimeout) {
      _backgroundTimeoutCounts[target] = timeoutCount + 1;
    } else if (!background || (delay.value ?? 0) > 0) {
      _backgroundTimeoutCounts.remove(target);
    }
    final startedAt = globalState.startTime;
    // A health check can complete just after the tunnel comes up.
    final settling =
        _isStarting ||
        (startedAt != null &&
            DateTime.now().difference(startedAt) < httpTimeoutDuration * 2);
    final keepPreviousSuccess =
        startup || (background && (settling || keepFirstTimeout));
    _ref
        .read(delayDataSourceProvider.notifier)
        .setDelay(delay, keepPreviousSuccess: keepPreviousSuccess);
  }

  void beginDelayBatch(String batchId, Iterable<DelayTestTarget> targets) {
    for (final target in targets) {
      _manualDelayTargets[target] = batchId;
      _backgroundTimeoutCounts.remove(target);
      _activeDelayBatchTargets.update(target, (n) => n + 1, ifAbsent: () => 1);
    }
  }

  // The Core's generic health hook also fires for manual probes, but carries
  // no request identity. Keep it blocked until even invalidated batches end.
  void endDelayBatch(Iterable<DelayTestTarget> targets) {
    for (final target in targets) {
      final count = _activeDelayBatchTargets[target]!;
      if (count == 1) {
        _activeDelayBatchTargets.remove(target);
      } else {
        _activeDelayBatchTargets[target] = count - 1;
      }
    }
  }

  bool ownsDelayResult(String batchId, Delay delay) =>
      _manualDelayTargets[DelayTestTarget(name: delay.name, url: delay.url)] ==
      batchId;

  void setDelayBatch(String batchId, Iterable<Delay> delays) {
    _ref
        .read(delayDataSourceProvider.notifier)
        .setDelays(delays.where((delay) => ownsDelayResult(batchId, delay)));
  }

  Future<void> refreshAndroidPrivateDnsOnNetworkChanged() async {
    if (!system.isAndroid) return;
    _syncNetworkEnvironmentRuntime();
    final environment = networkEnvironment.ticket;
    await _coreLifecycleLock.synchronized(() async {
      final serverName = await utils.getAndroidPrivateDnsServerName();
      networkEnvironment.observe(
        EnvironmentField.privateDns,
        serverName == null || serverName.isEmpty
            ? EnvironmentValue.unknown
            : EnvironmentValue.strict,
        source: EnvironmentSource.androidCallback,
        origin: environment,
      );
      if (serverName == null ||
          serverName == globalState.androidPrivateDnsServerName) {
        return;
      }

      final previous = globalState.androidPrivateDnsServerName;
      globalState.androidPrivateDnsServerName = serverName;
      if (!globalState.isStart || globalState.config.currentProfile == null) {
        return;
      }
      try {
        final error = await clashCore.clashInterface.invoke<String>(
          method: ActionMethod.updateAndroidPrivateDns,
          data: serverName,
          timeout: const Duration(seconds: 5),
        );
        if (error.isNotEmpty) throw StateError(error);
        networkEnvironment.observe(
          EnvironmentField.dnsRefresh,
          EnvironmentValue.success,
          source: EnvironmentSource.androidCallback,
          origin: environment,
        );
      } catch (error) {
        globalState.androidPrivateDnsServerName = previous;
        networkEnvironment.observe(
          EnvironmentField.dnsRefresh,
          EnvironmentValue.failure,
          source: EnvironmentSource.androidCallback,
          origin: environment,
        );
        commonPrint.log(
          'Apply Android Private DNS after network change failed: $error',
        );
      }
    });
  }

  int? getTrayProxyDelay({required String proxyName, String? testUrl}) {
    return _ref.read(getDelayProvider(proxyName: proxyName, testUrl: testUrl));
  }

  void toPage(PageLabel pageLabel) {
    final context = globalState.navigatorKey.currentState?.context;
    if (context != null && context.mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).popUntil((route) => route.isFirst);
    }
    _ref.read(currentPageLabelProvider.notifier).value = pageLabel;
  }

  void toProfiles() {
    toPage(PageLabel.profiles);
  }

  void initLink() {
    linkManager.initAppLinksListen((url) async {
      final res = await globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(
          children: [
            TextSpan(text: appLocalizations.doYouWantToPass),
            TextSpan(
              text: ' $url ',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            TextSpan(text: appLocalizations.create),
          ],
        ),
      );

      if (res != true) {
        commonPrint.log('Install link: cancelled');
        return;
      }
      await addProfileFormURL(url);
    });
  }

  Future<bool> showDisclaimer() async {
    return await globalState.showCommonDialog<bool>(
          dismissible: false,
          child: CommonDialog(
            title: appLocalizations.disclaimer,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop<bool>(false);
                },
                child: Text(appLocalizations.exit),
              ),
              TextButton(
                onPressed: () {
                  _ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(disclaimerAccepted: true),
                      );
                  Navigator.of(context).pop<bool>(true);
                },
                child: Text(appLocalizations.agree),
              ),
            ],
            child: SelectableText(appLocalizations.disclaimerDesc),
          ),
        ) ??
        false;
  }

  Future<void> _handlerDisclaimer() async {
    if (_ref.read(appSettingProvider).disclaimerAccepted) {
      return;
    }
    final isDisclaimerAccepted = await showDisclaimer();
    if (!isDisclaimerAccepted) {
      await handleExit();
    }
    return;
  }

  Future<void> addProfileFormURL(String url, {String? ageSecretKey}) async {
    _ref.read(loadingProvider.notifier).value = true;
    try {
      final profile = await Profile.normal(
        url: url,
        ageSecretKey: ageSecretKey,
      ).update();
      if (globalState.navigatorKey.currentState?.canPop() ?? false) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
      }
      toProfiles();
      await addProfile(profile);
      commonPrint.log('Profile URL import: completed');
    } on Object catch (e) {
      commonPrint.log('Profile URL import: failed (${e.runtimeType})');
      await globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(text: e.formatError),
        cancelable: false,
      );
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFiles = await safeRun(
      () => picker.pickerFiles(
        allowMultiple: true,
        allowedExtensions: ['yaml', 'yml'],
      ),
    );
    if (platformFiles == null || platformFiles.isEmpty) {
      return;
    }
    if (!context.mounted) return;

    final validFiles = platformFiles.where((file) {
      final name = file.name.toLowerCase();
      return name.endsWith('.yaml') || name.endsWith('.yml');
    }).toList();

    if (validFiles.isEmpty) {
      return;
    }

    _ref.read(loadingProvider.notifier).value = true;
    int successCount = 0;
    try {
      for (final platformFile in validFiles) {
        final bytes = platformFile.bytes;
        if (bytes == null || bytes.isEmpty) continue;

        try {
          final profile = await Profile.normal(
            label: platformFile.name,
          ).saveFile(bytes);
          await addProfile(profile);
          successCount++;
        } on Object catch (e) {
          if (!context.mounted) break;
          await globalState.showMessage(
            title: '${platformFile.name} (${appLocalizations.add})',
            message: TextSpan(text: e.formatError),
            cancelable: false,
          );
        }
      }

      if (successCount > 0) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
        toProfiles();
      }
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormQrCode() async {
    final url = await safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    addProfileFormURL(url);
  }

  void updateViewSize(Size size) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ref.read(viewSizeProvider.notifier).value = size;
    });
  }

  void setProvider(ExternalProvider? provider) {
    _ref.read(providersProvider.notifier).setProvider(provider);
  }

  List<Proxy> _sortOfName(List<Proxy> proxies) {
    final pinyinByName = <String, String>{};
    for (final proxy in proxies) {
      pinyinByName.putIfAbsent(proxy.name, () => utils.getPinyin(proxy.name));
    }
    return List.of(proxies)..sort((a, b) {
      // Primary rule: the pinyin of the **first character**, compared
      // case-insensitively (`sortByChar` lowercases each character). This is
      // what makes `北` sort as `bei` instead of U+5317.
      final byPinyin = utils.sortByChar(
        pinyinByName[a.name]!,
        pinyinByName[b.name]!,
      );
      if (byPinyin != 0) return byPinyin;

      // Tie-break: whole-name code-point order (`String.compareTo`). Without
      // it, every node sharing a first character keeps whatever order the list
      // happened to arrive in, so the page reshuffles on every rebuild.
      // Deliberately case-**sensitive**, unlike the primary rule, and
      // deliberately whole-name — nothing else (server, port) participates.
      // Names that are byte-identical still compare equal.
      return a.name.compareTo(b.name);
    });
  }

  /// Rank of a delay value, shared with `ProfileNodesView._sortedProxies` (E5).
  ///
  /// * `null` — never tested. Always last.
  /// * `-1` — the failure sentinel written by `_testProxyDelay` and by the core
  ///   (`core/hub.go:323`). Sits just above "never tested", so a broken node is
  ///   easier to spot than an untested one.
  /// * `0` — cannot reach this map: the core normalises `delay == 0` to `-1`
  ///   (`core/hub.go:322`) and `_testProxyDelay` never writes 0. It ranks with
  ///   the failures so the rule stays total, and so it matches the profile page,
  ///   where 0 is the "test in flight" sentinel and must not float to the top.
  /// * anything else — a measured value, ordered by magnitude.
  static int _delayRank(int? value) => value == null ? 2 : (value <= 0 ? 1 : 0);

  /// Sorts by delay. [descending] reverses the **measured** values only.
  ///
  /// RC.7: unmeasured nodes always sink, in both directions — flipping to
  /// descending must not float them to the top, where they would read as the
  /// fastest ones. E5: failed (`-1`) and untested (`null`) are now separate
  /// tiers instead of one bucket, matching the profile nodes page.
  List<Proxy> _sortOfDelay({
    required List<Proxy> proxies,
    String? testUrl,
    bool descending = false,
  }) {
    // Resolve every delay **once** before sorting.
    //
    // The comparator used to call `getDelayProvider` per comparison, i.e.
    // O(n log n) provider resolutions — each one building and disposing an
    // auto-dispose provider with three dependencies, from inside a build.
    // Measured on the desktop VM: 100 nodes ≈ 0.2 s, 300 ≈ 1.4 s, 800 ≈ 10.8 s
    // for a single sort, and this runs on every rebuild. That is why a large
    // group looks like it never re-sorts after a speed test: the frame is
    // blocked long enough that the user interacts again first.
    final values = <String, int?>{};
    for (final proxy in proxies) {
      values[proxy.name] = _ref.read(
        getDelayProvider(proxyName: proxy.name, testUrl: testUrl),
      );
    }

    return List.of(proxies)..sort((a, b) {
      final aValue = values[a.name];
      final bValue = values[b.name];

      final byRank = _delayRank(aValue).compareTo(_delayRank(bValue));
      if (byRank != 0) return byRank;

      // Same tier: only measured values have an order. Failed and untested
      // nodes keep whatever order the list arrived in.
      if (aValue == null || bValue == null || aValue <= 0 || bValue <= 0) {
        return 0;
      }
      final comparison = aValue.compareTo(bValue);
      return descending ? -comparison : comparison;
    });
  }

  List<Proxy> getSortProxies({
    required List<Proxy> proxies,
    required ProxiesSortType sortType,
    String? testUrl,
    bool delayDescending = false,
  }) {
    return switch (sortType) {
      ProxiesSortType.none => proxies,
      ProxiesSortType.delay => _sortOfDelay(
        proxies: proxies,
        testUrl: testUrl,
        descending: delayDescending,
      ),
      ProxiesSortType.name => _sortOfName(proxies),
    };
  }

  Future<void> clearEffect(String profileId) =>
      ProfileExtension.withPublicationLock(profileId, () async {
        final profilePath = await appPath.getProfilePath(profileId);
        final providersDirPath = await appPath.getProvidersDirPath(profileId);
        await Isolate.run(() async {
          final profileFile = File(profilePath);
          final isExists = await profileFile.exists();
          if (isExists) {
            await profileFile.delete(recursive: true);
          }
          final providersFileDir = Directory(providersDirPath);
          final providersFileIsExists = await providersFileDir.exists();
          if (providersFileIsExists) {
            await providersFileDir.delete(recursive: true);
          }
        });
      });

  void updateTun() {
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith.tun(enable: !state.tun.enable));
    if (system.isLinux && globalState.backgroundMode.value) {
      unawaited(updateClashConfig());
    } else {
      updateClashConfigDebounce();
    }
  }

  /// Stores the next-start preference while stopped. A running service uses
  /// the existing config apply and OS observation, with rollback on failure.
  Future<void> setTunEnabled(bool enabled) => _coreLifecycleLock.synchronized(
    () async {
      final previous = _ref.read(patchClashConfigProvider).tun.enable;
      _ref
          .read(patchClashConfigProvider.notifier)
          .updateState((state) => state.copyWith.tun(enable: enabled));
      if (!_ref.read(runTimeProvider.notifier).isStart) return;
      try {
        await _updateClashConfig(requireConfirmation: true, observeTun: false);
        if (_ref.read(realTunEnableProvider) != enabled) {
          throw StateError(appLocalizations.quickControlUnconfirmed);
        }
        await _observeTun();
      } catch (_) {
        _ref
            .read(patchClashConfigProvider.notifier)
            .updateState((state) => state.copyWith.tun(enable: previous));
        rethrow;
      }
    },
  );

  /// P2.5-B (CF-3): bounded settle window between the OS SET (performed
  /// asynchronously by `ProxyManager`) and the readback, plus the number of
  /// confirm attempts. Bounded on purpose — never an open-ended poll.
  static const Duration _systemProxySetSettle = Duration(milliseconds: 400);
  static const int _systemProxyConfirmAttempts = 2;

  /// Tray / hotkey entry point: flips the desired state through
  /// [setSystemProxy] so running sessions also confirm the OS state.
  void updateSystemProxy() {
    final next = !_ref.read(networkSettingProvider).systemProxy;
    unawaited(setSystemProxy(next));
  }

  /// P2.5-B (CF-3): explicit, value-based desired-state setter.
  ///
  /// This is the ONLY entry point the system-proxy switches may use — writing
  /// `networkSettingProvider` directly would skip the OS readback and leave the
  /// UI unable to tell "requested" from "actually applied".
  ///
  /// The OS SET itself is performed asynchronously by `ProxyManager`'s listener
  /// on `proxyStateProvider`; we give that a bounded moment and then observe, so
  /// the published state is the *post-SET* one. A failed or unavailable
  /// observation yields `unknown` — never a fabricated success.
  /// While stopped, only the next-start preference is changed.
  Future<void> setSystemProxy(bool enabled) async {
    if (!system.canSetSystemProxy) return;
    final changed = _ref.read(networkSettingProvider).systemProxy != enabled;
    _ref
        .read(networkSettingProvider.notifier)
        .updateState((state) => state.copyWith(systemProxy: enabled));
    if (!_ref.read(runTimeProvider.notifier).isStart) return;
    if (changed) _scheduleCheckIpRefresh();

    // Retry once so a slow platform backend does not surface a transient false
    // mismatch. The desired state is already applied — this only affects how
    // long the *observation* takes, never the switch itself.
    final attempts = changed ? _systemProxyConfirmAttempts : 1;
    for (var attempt = 1; attempt <= attempts; attempt++) {
      await Future<void>.delayed(_systemProxySetSettle);
      if (await _observeSystemProxy(enabled)) return;
    }
  }

  /// Observes the OS state once and logs the outcome. Returns `true` when the
  /// result is conclusive (matched, unknown or unsupported) so the caller can
  /// stop retrying.
  ///
  /// Strictly read-only: it never mutates the desired state
  /// (`networkSettingProvider`), the chain config, the fallback pool or the
  /// reliability statistics — it only observes and logs.
  Future<bool> _observeSystemProxy(bool desiredEnabled) async {
    try {
      final readback = await SystemProxyReadbackService.instance.read();

      if (readback.actualState == SystemProxyActualState.unknown) {
        commonPrint.log(
          'SystemProxy readback unknown (${readback.platform}): '
          '${readback.error}',
        );
        return true;
      }
      if (readback.matchesDesired(desiredEnabled: desiredEnabled)) return true;

      commonPrint.log(
        'SystemProxy mismatch: desired=$desiredEnabled '
        'actual=${readback.actualState} (${readback.host}:${readback.port})',
      );
      return false;
    } catch (e) {
      // `read()` never throws; this is belt-and-braces so a UI-triggered
      // observation can never surface an unhandled async error.
      commonPrint.log('SystemProxy readback failed: $e');
      return true;
    }
  }

  /// P2.6-F: bounded settle window + confirm attempts between flipping the
  /// desired TUN state and observing the OS — the same shape as
  /// [setSystemProxy]. The OS TUN interface is created/destroyed asynchronously
  /// by the core, so observing immediately would report a transient (and
  /// misleading) `disabled`.
  ///
  /// Bounded on purpose — never an open-ended poll.
  static const Duration _tunSetSettle = Duration(milliseconds: 600);
  static const int _tunConfirmAttempts = 4;

  /// P2.6-F: observes the OS's **actual** TUN state and logs the outcome.
  ///
  /// Only "desired ON, interface not up *yet*" is treated as transient and
  /// retried within the bounded window; `enabled`, `unknown`, `unsupported` and
  /// a `disabled` observation while OFF was requested are all conclusive.
  ///
  /// Strictly read-only: it never mutates the desired state
  /// (`patchClashConfigProvider`), the core config, the chain config, the
  /// fallback pool, the reliability statistics or persistence — it only
  /// observes and logs. Never throws.
  Future<void> _observeTun() async {
    if (!system.isDesktop) return;
    _syncNetworkEnvironmentRuntime();
    final environment = networkEnvironment.ticket;
    final generation = _coreGeneration;
    final desired = _ref.read(patchClashConfigProvider).tun.enable;
    bool current() =>
        context.mounted &&
        generation == _coreGeneration &&
        _ref.read(runTimeProvider.notifier).isStart &&
        _ref.read(patchClashConfigProvider).tun.enable == desired;
    for (var attempt = 1; attempt <= _tunConfirmAttempts; attempt++) {
      await Future<void>.delayed(_tunSetSettle);
      if (!current()) return;
      try {
        final readback = await TunReadbackService.instance.read();
        if (!current() || !networkEnvironment.accepts(environment)) return;
        networkEnvironment.observe(
          EnvironmentField.tun,
          switch (readback.actualState) {
            TunActualState.enabled => EnvironmentValue.enabled,
            TunActualState.disabled => EnvironmentValue.disabled,
            TunActualState.unknown => EnvironmentValue.unknown,
          },
          source: EnvironmentSource.client,
          origin: environment,
        );
        final transient =
            desired && readback.actualState == TunActualState.disabled;
        if (!transient) {
          if (readback.actualState == TunActualState.unknown) {
            commonPrint.log(
              'TUN readback unknown (${readback.platform}): ${readback.error}',
            );
          }
          return;
        }
      } catch (e) {
        // `read()` never throws; this is belt-and-braces so a TUN change can
        // never surface an unhandled async error.
        networkEnvironment.observe(
          EnvironmentField.tun,
          EnvironmentValue.unknown,
          source: EnvironmentSource.client,
          origin: environment,
        );
        commonPrint.log('TUN readback failed: $e');
        return;
      }
    }
    commonPrint.log(
      'TUN readback: desired=ON but the OS interface is still absent '
      '($_tunConfirmAttempts attempts)',
    );
    if (desired && current()) {
      globalState.showNotifier(appLocalizations.tunMismatchOn);
    }
  }

  Future<List<Package>> getPackages({bool forceRefresh = false}) async {
    final cached = _ref.read(packagesProvider);
    if (!forceRefresh && cached.isNotEmpty) return cached;

    final packages = await app.getPackages(forceRefresh: forceRefresh);
    _ref.read(packagesProvider.notifier).value = packages;
    return packages;
  }

  void updateStart() {
    final pending = _ref.read(connectionTargetProvider);
    unawaited(
      updateStatus(
        !(pending ?? _ref.read(runTimeProvider.notifier).isStart),
      ).catchError(
        (Object error) => globalState.showNotifier(error.formatError),
      ),
    );
  }

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      _invalidateGroupDelays();
      final SelectedMap selectedMap = Map.from(currentProfile.selectedMap);
      if (proxyName.isEmpty) {
        selectedMap.remove(groupName);
      } else {
        selectedMap[groupName] = proxyName;
      }
      _ref
          .read(profilesProvider.notifier)
          .setProfile(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  void _invalidateGroupDelays() {
    _groupDelayGeneration++;
    final names = _ref.read(groupsProvider).map((group) => group.name).toSet();
    _manualDelayTargets.removeWhere((target, _) => names.contains(target.name));
    final delays = _ref.read(delayDataSourceProvider);
    if (!delays.values.any((values) => values.keys.any(names.contains))) return;
    _ref.read(delayDataSourceProvider.notifier).value = {
      for (final entry in delays.entries)
        entry.key: {
          for (final value in entry.value.entries)
            if (!names.contains(value.key)) value.key: value.value,
        },
    };
  }

  void updateCurrentUnfoldSet(Set<String> value) {
    final currentProfile = _ref.read(currentProfileProvider);
    if (currentProfile == null) {
      return;
    }
    _ref
        .read(profilesProvider.notifier)
        .setProfile(currentProfile.copyWith(unfoldSet: value));
  }

  Future<void> changeMode(Mode mode, {bool reportFailure = false}) =>
      _coreLifecycleLock.synchronized(
        () => _changeMode(mode, reportFailure: reportFailure),
      );

  Future<void> _changeMode(Mode mode, {required bool reportFailure}) async {
    final previousMode = _ref.read(patchClashConfigProvider).mode;
    final previousGroup = _ref.read(currentProfileProvider)?.currentGroupName;
    _lastModeChangeTime = DateTime.now();
    _ref
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith(mode: mode));

    final currentProfile = _ref.read(currentProfileProvider);
    final selectedMap = currentProfile?.selectedMap ?? {};
    final chainConfig = chainProxyManager.config;
    final dedicatedGroupName = chainConfig.dedicatedGroupName.isNotEmpty
        ? chainConfig.dedicatedGroupName
        : '🔗 链式代理';

    final hasDedicatedSelected = selectedMap.values.any(
      (val) =>
          val == dedicatedGroupName || chainProxyManager.isLandingProxy(val),
    );
    final activeLanding =
        selectedMap[dedicatedGroupName] ??
        chainProxyManager.getPrimaryLandingProxyName();

    final batchMap = <String, String>{};
    if (mode == Mode.global) {
      updateCurrentGroupName(GroupName.GLOBAL.name);
      if (hasDedicatedSelected && chainConfig.enable) {
        final target = chainConfig.createDedicatedGroup
            ? dedicatedGroupName
            : (activeLanding ?? '');
        if (target.isNotEmpty) {
          batchMap[GroupName.GLOBAL.name] = target;
        }
      }
    } else if (mode == Mode.rule) {
      final globalSelected = selectedMap[GroupName.GLOBAL.name];
      final isChainInGlobal =
          globalSelected == dedicatedGroupName ||
          (globalSelected != null &&
              chainProxyManager.isLandingProxy(globalSelected));
      if (isChainInGlobal && chainConfig.enable) {
        final groups = _ref.read(groupsProvider);
        final target = chainConfig.createDedicatedGroup
            ? dedicatedGroupName
            : (activeLanding ?? '');
        if (target.isNotEmpty) {
          final mainGroups = groups.where(
            (g) =>
                g.name != 'GLOBAL' &&
                g.name != dedicatedGroupName &&
                g.name != '✈️ 链式跳板' &&
                g.type == GroupType.Selector,
          );
          for (final mg in mainGroups) {
            final hasDedicated = mg.all.any(
              (p) => p.name == dedicatedGroupName,
            );
            final hasLanding = mg.all.any(
              (p) => p.name == (activeLanding ?? ''),
            );
            if (hasDedicated || hasLanding) {
              final toSelect =
                  (chainConfig.createDedicatedGroup && hasDedicated)
                  ? dedicatedGroupName
                  : (activeLanding ?? '');
              if (toSelect.isNotEmpty) {
                batchMap[mg.name] = toSelect;
                break;
              }
            }
          }
        }
      }
    }

    // Snapshot before the optimistic writes below, so a rejected sync can be
    // undone one group at a time.
    final previousSelected = <String, String>{
      for (final group in batchMap.keys) group: selectedMap[group] ?? '',
    };

    for (final entry in batchMap.entries) {
      updateCurrentSelectedMap(entry.key, entry.value);
      try {
        await clashCore.changeProxy(
          ChangeProxyParams(groupName: entry.key, proxyName: entry.value),
        );
      } catch (e) {
        commonPrint.log(
          'Failed to sync proxy in changeMode for ${entry.key}: $e',
        );
        // The core kept the old node; leaving the new one on screen would show
        // a selection that does not exist.
        updateCurrentSelectedMap(entry.key, previousSelected[entry.key] ?? '');
      }
    }

    try {
      await _updateClashConfig(requireConfirmation: reportFailure);
      if (reportFailure) {
        _syncNetworkEnvironmentRuntime();
        final modeEvidence = networkEnvironment.ticket;
        final activeMode = await clashCore.getMode();
        networkEnvironment.observe(
          EnvironmentField.proxyMode,
          environmentValueFromProxyMode(activeMode),
          source: EnvironmentSource.core,
          origin: modeEvidence,
        );
        if (activeMode != mode) {
          throw StateError(appLocalizations.quickControlUnconfirmed);
        }
      } else {
        // The configuration write is not a Core readback, so do not leave a
        // previously verified mode displayed as if it were still current.
        networkEnvironment.observe(
          EnvironmentField.proxyMode,
          EnvironmentValue.unknown,
          source: EnvironmentSource.client,
        );
      }
    } catch (e) {
      commonPrint.log('Failed to update clash config in changeMode: $e');
      _ref
          .read(patchClashConfigProvider.notifier)
          .updateState((state) => state.copyWith(mode: previousMode));
      for (final entry in previousSelected.entries) {
        try {
          await clashCore.changeProxy(
            ChangeProxyParams(groupName: entry.key, proxyName: entry.value),
          );
          updateCurrentSelectedMap(entry.key, entry.value);
        } catch (rollbackError) {
          commonPrint.log(
            'Mode node rollback failed: ${redactDiagnosticText(rollbackError.toString())}',
          );
        }
      }
      final profile = _ref.read(currentProfileProvider);
      if (profile != null && profile.id == currentProfile?.id) {
        _ref
            .read(profilesProvider.notifier)
            .setProfile(profile.copyWith(currentGroupName: previousGroup));
      }
      if (reportFailure) {
        // Reconcile a successful write followed by a failed readback. The
        // rollback uses the same serialized config path and the same nodes.
        try {
          await _updateClashConfig(requireConfirmation: true);
        } catch (rollbackError) {
          commonPrint.log(
            'Mode rollback failed: ${redactDiagnosticText(rollbackError.toString())}',
          );
        }
      }
      networkEnvironment.observe(
        EnvironmentField.proxyMode,
        EnvironmentValue.unknown,
        source: EnvironmentSource.client,
      );
      if (reportFailure) rethrow;
      globalState.showNotifier(redactDiagnosticText(e.toString()));
      return;
    }
    updateGroupsDebounce();
    if (_ref.read(appSettingProvider).closeConnections) {
      await clashCore.closeConnections();
    }
    await clashCore.flushDnsCache();
    if (_ref.read(runTimeProvider.notifier).isStart) {
      _scheduleCheckIpRefresh();
    } else {
      detectionState.startCheck(immediate: true, clearPrevious: true);
      addCheckIpNumDebounce();
    }
  }

  void updateAutoLaunch() {
    _ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(autoLaunch: !state.autoLaunch));
  }

  Future<void> updateVisible() async {
    final visible = await window?.isVisible;
    if (visible != null && !visible) {
      window?.show();
    } else {
      window?.hide();
    }
  }

  void updateMode() {
    _lastModeChangeTime = DateTime.now();
    _ref.read(patchClashConfigProvider.notifier).updateState((state) {
      final index = Mode.values.indexWhere((item) => item == state.mode);
      if (index == -1) {
        return null;
      }
      final nextIndex = index + 1 > Mode.values.length - 1 ? 0 : index + 1;
      return state.copyWith(mode: Mode.values[nextIndex]);
    });
  }

  Future<void> handleAddOrUpdate(
    WidgetRef ref, [
    Rule? rule,
    String? profileId,
  ]) async {
    final res = await globalState.showCommonDialog<List<Rule>>(
      child: AddRuleDialog(
        rule: rule,
        profileId: profileId,
        snippet: ref.read(
          profileOverrideStateProvider.select((state) => state.snippet!),
        ),
      ),
    );
    if (res == null) {
      return;
    }
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final model = state.copyWith.overrideData!(
        rule: state.overrideData!.rule.upsertRules(res),
      );
      return model;
    });
  }

  Future<bool> exportLogs() async {
    final logs = _ref.read(logsProvider).list;
    final data = await Isolate.run(() => encodeLogExport(logs));
    return await picker.saveFile(utils.logFile, Uint8List.fromList(data)) !=
        null;
  }

  /// Only a checked plaintext archive or a sealed envelope may leave the app.
  /// Restore comparisons use an internal snapshot, never an export.
  Future<Uint8List> backupData({
    String? password,
    bool allowUnencryptedSensitiveContent = false,
    void Function(BackupInspection)? onInspect,
  }) async {
    if (password != null && password.trim().isEmpty) {
      throw BackupValidationException(
        appLocalizations.emptyTip(appLocalizations.password),
      );
    }
    final plain = await _backupSnapshot(
      plainExport: password == null,
      allowUnencryptedSensitiveContent:
          password == null && allowUnencryptedSensitiveContent,
    );
    if (onInspect != null) onInspect(await inspectBackupData(plain));
    if (password == null) return plain;
    return Isolate.run(() => BackupCrypto.encrypt(plain, password));
  }

  Future<Uint8List> _backupSnapshot({
    required bool plainExport,
    bool allowUnencryptedSensitiveContent = false,
  }) async {
    await meshManager.init();
    final sensitiveMessage = appLocalizations.meshBackupBlocked;
    final homeDirPath = await appPath.homeDirPath;
    final config = globalState.config;
    final scripts = [
      for (final script in config.scriptProps.scripts)
        script.copyWith(content: await script.readContent()),
    ];
    final iconCollections = await IconCollectionStore().load();
    final validIds = config.profiles.map((profile) => profile.id).toSet();
    final configJson = {
      ...config.copyWith
          .scriptProps(scripts: scripts, currentId: config.scriptProps.realId)
          .toJson(),
      // A keychain reference has no meaning on another installation.
      if (config.dav?.credentialRef != null) 'dav': null,
      'chainProxy': chainProxyManager.config.toJson(),
      'meshNodes': meshManager.backup(),
      'profileChains': {
        for (final entry in profileChainManager.backupConfig().entries)
          if (validIds.contains(entry.key)) entry.key: entry.value,
      },
      'iconCollections': [
        for (final collection in iconCollections) collection.toJson(),
      ],
      'nodeOverrides': await NodeOverrideStore.instance.exportBackup(
        profileIds: validIds,
      ),
    };
    return Isolate.run(() async {
      final archive = Archive();
      var expandedBytes = 0;
      void addBytes(String name, List<int> bytes) {
        expandedBytes += bytes.length;
        if (bytes.length > backupMaxEntryBytes ||
            expandedBytes > backupMaxExpandedBytes ||
            archive.files.length >= backupMaxEntries - 1) {
          throw const BackupValidationException(
            'Backup contents exceed the supported size limit.',
          );
        }
        if (plainExport &&
            !allowUnencryptedSensitiveContent &&
            backupRequiresEncryption(name, bytes)) {
          throw BackupValidationException(sensitiveMessage);
        }
        archive.addFile(ArchiveFile.bytes(name, bytes));
      }

      void addJson(String name, Object data) {
        addBytes(name, utf8.encode(jsonEncode(data)));
      }

      addJson('.fluxora_marker', {'app': 'Fluxora', 'version': '1.0'});
      final sourceSlots = <String, List<int>>{};
      var omittedSources = 0;
      final generated = config.aggregates.map((a) => a.profileId).toSet();
      final background = config.themeProps.backgroundImage;
      if (background != null) {
        final name = 'backgrounds/$background';
        final file = File(await backupTargetPath(homeDirPath, name));
        if (await file.exists()) {
          if (await file.length() > backupMaxEntryBytes) {
            throw const BackupValidationException('Background exceeds 32 MiB.');
          }
          addBytes(name, await file.readAsBytes());
        }
      }
      for (final id in validIds) {
        for (final extension in ['yaml', 'yml']) {
          final name = 'profiles/$id.$extension';
          final file = File(await backupTargetPath(homeDirPath, name));
          if (await file.exists()) {
            if (await file.length() > backupMaxEntryBytes) {
              throw const BackupValidationException(
                'A profile exceeds 32 MiB.',
              );
            }
            addBytes(name, await file.readAsBytes());
          }
        }
        if (!generated.contains(id)) {
          final body =
              archive.findFile('profiles/$id.yaml') ??
              archive.findFile('profiles/$id.yml');
          final manual = await backupManualSources(
            homeDirPath,
            id,
            body?.content,
          );
          if (manual.slots.isNotEmpty) sourceSlots[id] = manual.slots;
          omittedSources += manual.omitted;
        }
        final providerDirectory = Directory(
          await backupTargetPath(homeDirPath, 'profiles/providers/$id'),
        );
        if (!await providerDirectory.exists()) continue;
        await for (final entity in providerDirectory.list(
          recursive: true,
          followLinks: false,
        )) {
          final name = relative(
            entity.path,
            from: homeDirPath,
          ).replaceAll('\\', '/');
          await backupTargetPath(homeDirPath, name);
          if (entity is File) {
            if (await entity.length() > backupMaxEntryBytes) {
              throw const BackupValidationException(
                'A provider cache exceeds 32 MiB.',
              );
            }
            addBytes(name, await entity.readAsBytes());
          }
        }
      }
      addJson('config.json', {
        ...configJson,
        'manualSourceSlots': sourceSlots,
        if (omittedSources > 0) 'omittedManualSources': omittedSources,
      });
      sealBackupArchive(archive, appVersion: AppIdentity.appVersion);
      final bytes = ZipEncoder().encodeBytes(archive);
      if (bytes.length > backupMaxBytes) {
        throw const BackupValidationException('Backup exceeds 128 MiB.');
      }
      return bytes;
    });
  }

  Future<BackupInspection> inspectBackupData(List<int> data) async {
    return Isolate.run(() => inspectBackup(data));
  }

  Future<BackupRestorePreview> previewRecoveryData(
    List<int> data,
    RecoveryOption option,
  ) async {
    try {
      return await _previewRecoveryData(data, option);
    } on BackupValidationException {
      rethrow;
    } catch (_) {
      throw const BackupValidationException(
        'Cannot prepare a reliable restore preview. Check the backup format and local storage.',
      );
    }
  }

  Future<BackupRestorePreview> _previewRecoveryData(
    List<int> data,
    RecoveryOption option,
  ) async {
    final inspection = await inspectBackupData(data);
    final current = await inspectBackupData(
      await _backupSnapshot(plainExport: false),
    );
    final isLegacy = inspection.archive.findFile('.fluxora_marker') == null;
    if (isLegacy) option = RecoveryOption.onlyProfiles;
    final sourceConfig = isLegacy
        ? await _readLegacyBackupConfig(inspection.archive)
        : Config.compatibleFromJson(
            jsonDecode(jsonEncode(inspection.config)) as Map<String, dynamic>,
          ).withAggregateProfiles();
    final strategy = _ref.read(appSettingProvider).recoveryStrategy;
    final plan = _backupProfileRecoveryPlan(sourceConfig);
    final incoming = _remapRecoveryConfig(sourceConfig, plan);
    final profileDiffs = <BackupProfileDiff>[];
    for (final entry in inspection.preflights.entries) {
      final remapped = plan.remapArchiveFile(
        inspection.archive.findFile(entry.key)!,
      );
      final before = current.archive.findFile(remapped.name);
      final currentText = before == null ? '' : utf8.decode(before.content);
      final candidateText = utf8.decode(
        inspection.archive.findFile(entry.key)!.content,
      );
      if (before != null && currentText == candidateText) continue;
      final currentMap =
          current.preflights[remapped.name]?.config ?? <String, dynamic>{};
      final diff = await Isolate.run(
        () => diffConfigs(
          currentMap,
          entry.value.config ?? <String, dynamic>{},
          currentText: currentText,
          candidateText: candidateText,
          maxEntries: 150,
        ),
      );
      if (diff.hasChanges) {
        profileDiffs.add(
          BackupProfileDiff(redactConfigText(remapped.name), diff),
        );
      }
    }
    final manual = await planManualRestore(
      await appPath.homeDirPath,
      inspection.manualSources,
      plan,
    );
    final currentSettings = current.config;
    final candidate = _buildRecoveryConfig(incoming, option);
    final candidateSettings = <String, dynamic>{
      ...currentSettings,
      ...candidate.toJson(),
      if (candidate.dav?.credentialRef != null) 'dav': null,
    };
    if (option == RecoveryOption.all) {
      if (inspection.config.containsKey('nodeOverrides')) {
        final overrides = _remapBackupNodeOverrides(
          inspection.config['nodeOverrides'],
          plan,
        );
        final currentOverrides = NodeOverrideStore.validateBackup(
          currentSettings['nodeOverrides'],
        );
        candidateSettings['nodeOverrides'] = {
          for (final section in ['nodes', 'renames'])
            section: {
              if (strategy == RecoveryStrategy.compatible)
                ...currentOverrides[section] as Map,
              ...overrides[section] as Map,
            },
        };
      }
      if (inspection.config['chainProxy'] != null) {
        candidateSettings['chainProxy'] = inspection.config['chainProxy'];
      }
      if (inspection.config['profileChains']
          case final Map<String, dynamic> chains) {
        candidateSettings['profileChains'] = {
          if (strategy == RecoveryStrategy.compatible)
            ...currentSettings['profileChains'] as Map<String, dynamic>,
          for (final entry in chains.entries)
            plan.targetId(entry.key)!: {
              ...entry.value as Map<String, dynamic>,
              'profileId': plan.targetId(entry.key),
            },
        };
      }
      if (inspection.config.containsKey('iconCollections')) {
        candidateSettings['iconCollections'] = [
          for (final item in IconCollectionStore.fromBackup(
            inspection.config['iconCollections'],
            existing: strategy == RecoveryStrategy.compatible
                ? await IconCollectionStore().load()
                : const [],
          ))
            item.toJson(),
        ];
      }
      if (inspection.config.containsKey('meshNodes')) {
        candidateSettings['meshNodes'] = [
          ...currentSettings['meshNodes'] as List,
          for (final node in MeshManager.importBackup(
            inspection.config['meshNodes']!,
            plan.targetId,
          ))
            node.toJson(backup: true),
        ];
      }
    }
    // Replacement also removes profile metadata; show the removed profile's
    // configuration contents, even though unused files are retained on disk.
    if (strategy == RecoveryStrategy.override) {
      final targetIds = incoming.profiles.map((profile) => profile.id).toSet();
      for (final entry in current.preflights.entries) {
        if (targetIds.contains(basenameWithoutExtension(entry.key))) continue;
        final diff = await Isolate.run(
          () => diffConfigs(entry.value.config ?? {}, {}, maxEntries: 150),
        );
        profileDiffs.add(BackupProfileDiff(redactConfigText(entry.key), diff));
      }
    }
    final settingsDiff = await Isolate.run(
      () => diffConfigs(
        currentSettings,
        candidateSettings,
        currentOverrides: currentSettings['patchClashConfig'],
        candidateOverrides: candidateSettings['patchClashConfig'],
      ),
    );
    return BackupRestorePreview(
      bytes: data,
      inspection: inspection,
      option: option,
      strategy: strategy,
      currentFingerprint:
          backupPayloadFingerprint(current.archive) + manual.fingerprint,
      manualConflicts: manual.conflicts,
      settingsDiff: settingsDiff,
      profileDiffs: List.unmodifiable(profileDiffs),
      sourceConfig: sourceConfig,
    );
  }

  Future<BackupRestorePreview> previewRecoverableProfiles(
    BackupRestorePreview original,
  ) async {
    final data = await Isolate.run(original.recoverableProfileBytes);
    final preview = await previewRecoveryData(
      data,
      RecoveryOption.onlyProfiles,
    );
    if (preview.strategy != RecoveryStrategy.compatible ||
        preview.currentFingerprint != original.currentFingerprint) {
      throw const BackupValidationException(
        'Settings changed while the preview was open. Preview the backup again.',
      );
    }
    return preview;
  }

  /// The UI calls this only after showing and confirming this exact preview.
  Future<List<String>> confirmRecovery(
    BackupRestorePreview preview,
  ) => _coreLifecycleLock.synchronized(() async {
    final current = await inspectBackupData(
      await _backupSnapshot(plainExport: false),
    );
    final source = preview.sourceConfig;
    if (source == null || !preview.canRestore) {
      throw const BackupValidationException('The backup cannot be restored.');
    }
    final manual = await planManualRestore(
      await appPath.homeDirPath,
      preview.inspection.manualSources,
      _backupProfileRecoveryPlan(source),
    );
    if (backupPayloadFingerprint(current.archive) + manual.fingerprint !=
            preview.currentFingerprint ||
        _ref.read(appSettingProvider).recoveryStrategy != preview.strategy) {
      throw const BackupValidationException(
        'Settings changed while the preview was open. Preview the backup again.',
      );
    }
    return recoveryData(
      preview.bytes,
      preview.option,
      preparedConfig: preview.sourceConfig,
    );
  });

  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {
    final trayState = _ref.read(trayStateProvider);
    await tray.update(
      trayState: trayState,
      focus: focus,
      silent: silent,
      force: force,
    );
  }

  /// Programmatic entry also validates before touching storage. UI callers use
  /// previewRecoveryData + confirmRecovery to bind consent to a fixed snapshot.
  Future<List<String>> recoveryData(
    List<int> data,
    RecoveryOption recoveryOption, {
    Config? preparedConfig,
  }) async {
    final inspection = await inspectBackupData(data);
    if (inspection.archive.findFile('.fluxora_marker') == null) {
      recoveryOption = RecoveryOption.onlyProfiles;
    }
    if (!inspection.canRestore(
      onlyProfiles: recoveryOption == RecoveryOption.onlyProfiles,
    )) {
      throw const BackupValidationException(
        'Backup is incomplete or contains invalid references. Nothing was restored.',
      );
    }
    try {
      return await _coreLifecycleLock.synchronized(
        () => _recoveryFromArchive(
          inspection.archive,
          recoveryOption,
          manualSources: inspection.manualSources,
          preparedConfig: preparedConfig,
        ),
      );
    } on BackupValidationException {
      rethrow;
    } on Object {
      throw const BackupValidationException(
        'Backup restore failed. No unverified error details are displayed.',
      );
    }
  }

  Future<List<String>> recoveryDataFromFile(
    String path,
    RecoveryOption recoveryOption,
  ) async {
    final file = File(path);
    if (await file.length() > backupMaxBytes) {
      throw const BackupValidationException('Backup exceeds 128 MiB.');
    }
    return recoveryData(await file.readAsBytes(), recoveryOption);
  }

  /// Unified recovery entry: check marker and dispatch to recovery logic
  Future<List<String>> _recoveryFromArchive(
    Archive archive,
    RecoveryOption recoveryOption, {
    required Map<String, List<Map<String, dynamic>>> manualSources,
    Config? preparedConfig,
  }) async {
    if (archive.files.isEmpty) {
      throw 'Backup file is empty or corrupted';
    }

    final homeDirPath = await appPath.homeDirPath;

    // Check for Fluxora marker
    final hasFluxoraMarker = archive.files.any(
      (file) => file.name == '.fluxora_marker',
    );

    if (hasFluxoraMarker) {
      return _recoveryFluxoraBackup(
        archive,
        recoveryOption,
        homeDirPath,
        manualSources: manualSources,
        preparedConfig: preparedConfig,
      );
    }
    await _recoveryLegacyBackup(
      archive,
      recoveryOption,
      homeDirPath,
      preparedConfig: preparedConfig,
    );
    return const [];
  }

  /// Restore Fluxora
  Future<List<String>> _recoveryFluxoraBackup(
    Archive archive,
    RecoveryOption recoveryOption,
    String homeDirPath, {
    Map<String, List<Map<String, dynamic>>> manualSources = const {},
    Config? preparedConfig,
  }) async {
    final configFile = archive.files.firstWhereOrNull(
      (file) => file.name == 'config.json' && file.isFile,
    );
    if (configFile == null || configFile.content.isEmpty) {
      throw const FormatException('Missing backup config.json');
    }
    final raw =
        json.decode(utf8.decode(configFile.content)) as Map<String, dynamic>;
    var config =
        preparedConfig ??
        Config.compatibleFromJson(raw).withAggregateProfiles();
    final fullRestore = recoveryOption == RecoveryOption.all;
    final chainData = fullRestore ? raw['chainProxy'] : null;
    final chainConfig = chainData == null
        ? null
        : ChainProxyConfig.fromJson(chainData as Map<String, dynamic>);
    final profileChainData = fullRestore
        ? raw['profileChains'] as Map<String, dynamic>?
        : null;
    final missingScripts = <String>[];
    await _coreLifecycleLock.synchronized(() async {
      final merge =
          _ref.read(appSettingProvider).recoveryStrategy ==
          RecoveryStrategy.compatible;
      // Missing data in an older backup must not erase the local library.
      final iconStore = IconCollectionStore();
      final iconCollections = fullRestore && raw.containsKey('iconCollections')
          ? IconCollectionStore.fromBackup(
              raw['iconCollections'],
              existing: merge ? await iconStore.load() : const [],
            )
          : null;
      final profileRecovery = _backupProfileRecoveryPlan(config);
      config = _remapRecoveryConfig(config, profileRecovery);
      final recoveredProfileIds = config.profiles
          .map((profile) => profile.id)
          .toSet();
      final profileChains = profileChainData == null
          ? null
          : {
              for (final entry in profileChainData.entries)
                if (recoveredProfileIds.contains(
                  profileRecovery.targetId(entry.key),
                ))
                  profileRecovery.targetId(
                    entry.key,
                  )!: ProfileChainConfig.fromJson(
                    entry.value as Map<String, dynamic>,
                  ).copyWith(profileId: profileRecovery.targetId(entry.key)!),
            };
      final previousConfig = globalState.config;
      await meshManager.init();
      final previousMesh = meshManager.nodes;
      final recoveredMesh = fullRestore && raw.containsKey('meshNodes')
          ? MeshManager.importBackup(
              raw['meshNodes']!,
              profileRecovery.targetId,
            )
          : null;
      final previousNodeOverrides = await NodeOverrideStore.instance
          .exportBackup();
      final previousChain = chainProxyManager.config;
      final previousProfileChains = {
        for (final entry in profileChainManager.backupConfig().entries)
          entry.key: ProfileChainConfig.fromJson(
            entry.value as Map<String, dynamic>,
          ),
      };
      final manual = await planManualRestore(
        homeDirPath,
        manualSources,
        profileRecovery,
      );
      if (merge && manual.conflicts > 0) {
        throw const BackupValidationException(
          'Conflicting local node sources.',
        );
      }
      final transaction = BackupTransaction(homeDirPath, [
        'profiles',
        ...manual.writes.keys,
        if (fullRestore) ...[
          'scripts',
          'backgrounds',
          'icon-sets',
          'chain_proxies.json',
          'chain_proxies.json.bak',
          'profile_chains.json',
          'profile_chains.json.bak',
          if (recoveredMesh != null) ...[
            'mesh/nodes.json',
            'mesh/nodes.json.bak',
          ],
        ],
      ]);
      final restored = await transaction.run<Config>(
        () async {
          await restoreBackupFiles(
            archive.files
                .where((file) {
                  final name = posix.normalize(file.name.replaceAll(r'\', '/'));
                  return name.startsWith('$profilesDirectoryName/');
                })
                .map(profileRecovery.remapArchiveFile),
            homeDirPath,
          );
          for (final entry in manual.writes.entries) {
            await writeBackupBytes(
              File(await backupTargetPath(homeDirPath, entry.key)),
              entry.value,
            );
          }
          if (fullRestore) {
            final background = config.themeProps.backgroundImage;
            if (background != null) {
              await restoreBackupFiles(
                archive.files.where(
                  (file) => file.name == 'backgrounds/$background',
                ),
                homeDirPath,
              );
              await PageBackgroundImage.provider(
                File(
                  await backupTargetPath(
                    homeDirPath,
                    'backgrounds/$background',
                  ),
                ),
              ).evict();
            }
            if (raw.containsKey('nodeOverrides')) {
              await NodeOverrideStore.instance.restoreBackup(
                _remapBackupNodeOverrides(
                  raw['nodeOverrides'],
                  profileRecovery,
                ),
                merge: merge,
              );
            }
            if (iconCollections != null) {
              await iconStore.save(iconCollections);
            }
            final scripts = <Script>[];
            for (final script in config.scriptProps.scripts) {
              var content = script.content;
              if (content.trim().isEmpty) {
                final entry = archive.findFile(
                  'scripts/${basename(script.id)}.js',
                );
                if (entry != null && entry.isFile) {
                  content = utf8.decode(entry.content);
                }
              }
              if (content.trim().isNotEmpty) {
                scripts.add(await script.writeContent(content));
                continue;
              }
              final local = await script.readContent();
              if (local.trim().isNotEmpty && local.toMd5() == script.digest) {
                scripts.add(script);
              } else {
                throw const BackupValidationException(
                  'A required script body is missing.',
                );
              }
            }
            final currentId = config.scriptProps.currentId;
            config = config.copyWith(
              scriptProps: ScriptProps(
                scripts: scripts,
                currentId: scripts.any((script) => script.id == currentId)
                    ? currentId
                    : null,
              ),
            );
            if (chainConfig != null) {
              await chainProxyManager.restoreBackupConfig(chainConfig);
            }
            if (profileChains != null) {
              await profileChainManager.restoreBackupConfig(
                profileChains,
                merge: merge,
              );
            }
            if (recoveredMesh != null) {
              await meshManager.update(
                (nodes) => [...nodes, ...recoveredMesh],
                apply: false,
              );
            }
          }
          final restored = _buildRecoveryConfig(
            config.withAggregateProfiles(),
            recoveryOption,
          );
          if (!await preferences.saveConfig(restored)) {
            throw StateError('Failed to save restored settings');
          }
          return restored;
        },
        recoveryState: {
          'nodeOverrides': previousNodeOverrides,
          'config': previousConfig.toJson(),
          'chainProxy': previousChain.toJson(),
          'profileChains': {
            for (final entry in previousProfileChains.entries)
              entry.key: entry.value.toJson(),
          },
        },
        rollbackState: () async {
          // Managers publish only persisted values. Restore their caches before
          // the transaction restores the byte-for-byte filesystem snapshot.
          var failed = false;
          if (fullRestore) {
            if (recoveredMesh != null) {
              try {
                await meshManager.update((_) => previousMesh, apply: false);
              } catch (_) {
                failed = true;
              }
            }
            try {
              await NodeOverrideStore.instance.restoreBackup(
                previousNodeOverrides,
                merge: false,
              );
            } catch (_) {
              failed = true;
            }
            try {
              await chainProxyManager.restoreBackupConfig(previousChain);
            } catch (_) {
              failed = true;
            }
            try {
              await profileChainManager.restoreBackupConfig(
                previousProfileChains,
                merge: false,
              );
            } catch (_) {
              failed = true;
            }
          }
          if (!await preferences.saveConfig(previousConfig)) failed = true;
          if (failed) {
            throw const BackupValidationException(
              'Rollback persistence failed.',
            );
          }
        },
      );
      _publishRecoveredConfig(restored);
    });
    return missingScripts;
  }

  /// Legacy archives retain their subscriptions-only import scope. Database
  /// metadata is read in a private temporary directory, never extracted at home.
  Future<Config> _readLegacyBackupConfig(Archive archive) async {
    final raw =
        jsonDecode(utf8.decode(archive.findFile('config.json')!.content))
            as Map<String, dynamic>;
    final backupConfig = Config.compatibleFromJson(raw);
    var profiles = backupConfig.profiles;
    final database = archive.findFile('database.sqlite');
    if (database != null) {
      if (database.content.isEmpty) {
        throw const BackupValidationException(
          'Legacy database metadata could not be read.',
        );
      }
      final temp = await Directory.systemTemp.createTemp(
        'fluxora_legacy_metadata_',
      );
      try {
        final file = await File(
          join(temp.path, 'database.sqlite'),
        ).writeAsBytes(database.content);
        profiles = await FlClashDatabaseExtractor.extractProfiles(file.path);
      } on Object {
        throw const BackupValidationException(
          'Legacy database metadata could not be read.',
        );
      } finally {
        await temp.delete(recursive: true);
      }
    }
    if (profiles.isEmpty) {
      profiles = [
        for (final file in archive.files)
          if (file.name.split('/').length == 2 &&
              file.name.startsWith('profiles/') &&
              (file.name.endsWith('.yaml') || file.name.endsWith('.yml')))
            Profile(
              id: basenameWithoutExtension(file.name),
              label: basenameWithoutExtension(file.name),
              autoUpdateDuration: defaultUpdateDuration,
            ),
      ];
    }
    return globalState.config.copyWith(
      profiles: profiles,
      currentProfileId: profiles.firstOrNull?.id,
      aggregates: const [],
      currentAggregateId: null,
    );
  }

  Future<void> _recoveryLegacyBackup(
    Archive archive,
    RecoveryOption recoveryOption,
    String homeDirPath, {
    Config? preparedConfig,
  }) async {
    final limited = preparedConfig ?? await _readLegacyBackupConfig(archive);
    final normalized = Archive();
    for (final file in archive.files) {
      if (file.name.startsWith('profiles/')) normalized.addFile(file);
    }
    normalized.addFile(
      ArchiveFile.bytes('config.json', utf8.encode(jsonEncode(limited))),
    );
    // Revalidate identities obtained from SQLite before they can form paths.
    final recheck = inspectBackup(ZipEncoder().encode(normalized));
    if (!recheck.canRestore(onlyProfiles: true)) {
      throw const BackupValidationException(
        'Legacy backup is missing a required profile.',
      );
    }
    await _recoveryFluxoraBackup(
      normalized,
      RecoveryOption.onlyProfiles,
      homeDirPath,
    );
  }

  Map<String, dynamic> _remapBackupNodeOverrides(
    Object? raw,
    ProfileRecoveryPlan plan,
  ) {
    final overrides = NodeOverrideStore.validateBackup(raw);
    return {
      for (final section in ['nodes', 'renames'])
        section: {
          for (final entry
              in (overrides[section] as Map<String, dynamic>).entries)
            plan.targetId(entry.key)!: entry.value,
        },
    };
  }

  ProfileRecoveryPlan _backupProfileRecoveryPlan(Config config) {
    final merge =
        _ref.read(appSettingProvider).recoveryStrategy ==
        RecoveryStrategy.compatible;
    final localAggregates = {
      for (final aggregate in globalState.config.aggregates)
        aggregate.id: aggregate,
    };
    final sourceIds = {
      for (final aggregate in [
        ...config.aggregates,
        ...localAggregates.values,
      ]) ...[aggregate.baseProfileId, ...aggregate.memberIds],
    };
    return merge
        ? ProfileRecoveryPlan.compatible(
            config.profiles,
            _ref.read(profilesProvider),
            generatedProfileIds: {
              for (final aggregate in config.aggregates)
                if (aggregate.profileId case final incomingId?
                    when !sourceIds.contains(incomingId))
                  if (localAggregates[aggregate.id]?.profileId
                      case final localId?
                      when !sourceIds.contains(localId) &&
                          globalState.config.profiles
                                  .getProfile(localId)
                                  ?.url ==
                              '')
                    incomingId: localId,
            },
          )
        : ProfileRecoveryPlan.exact(config.profiles);
  }

  Config _remapRecoveryConfig(
    Config config,
    ProfileRecoveryPlan profileRecovery,
  ) {
    final recoveredProfileIds = profileRecovery.profiles
        .map((profile) => profile.id)
        .toSet();
    final restoredAggregateIds = config.aggregates
        .map((aggregate) => aggregate.id)
        .toSet();
    final currentProfileId = profileRecovery.targetId(config.currentProfileId);
    return config.copyWith(
      profiles: profileRecovery.profiles,
      currentProfileId: recoveredProfileIds.contains(currentProfileId)
          ? currentProfileId
          : null,
      currentAggregateId:
          restoredAggregateIds.contains(config.currentAggregateId)
          ? config.currentAggregateId
          : null,
      aggregates: [
        for (final aggregate in config.aggregates)
          aggregate.copyWith(
            profileId: profileRecovery.targetId(aggregate.profileId),
            baseProfileId: profileRecovery.targetId(aggregate.baseProfileId),
            memberIds: <String>{
              for (final memberId in aggregate.memberIds)
                if (recoveredProfileIds.contains(
                  profileRecovery.targetId(memberId),
                ))
                  profileRecovery.targetId(memberId)!,
            }.toList(),
          ),
      ],
    );
  }

  Config _buildRecoveryConfig(Config incoming, RecoveryOption option) {
    final current = globalState.config;
    final merge =
        _ref.read(appSettingProvider).recoveryStrategy ==
        RecoveryStrategy.compatible;
    final profiles = {
      if (merge)
        for (final item in current.profiles) item.id: item,
      for (final item in incoming.profiles) item.id: item,
    }.values.toList();
    final aggregates = {
      if (merge)
        for (final item in current.aggregates) item.id: item,
      for (final item in incoming.aggregates) item.id: item,
    }.values.toList();
    var result = option == RecoveryOption.onlyProfiles ? current : incoming;
    result = result.copyWith(profiles: profiles, aggregates: aggregates);
    if (option == RecoveryOption.all) {
      result = result.copyWith(
        // Never resolve an imported pointer against this device's keychain,
        // or silently downgrade an already protected binding.
        dav:
            current.dav?.credentialRef != null ||
                incoming.dav?.credentialRef != null
            ? current.dav
            : incoming.dav ?? current.dav,
        patchClashConfig: system.isDesktop
            ? incoming.patchClashConfig.copyWith.tun(
                enable: current.patchClashConfig.tun.enable,
              )
            : incoming.patchClashConfig,
        appSetting: incoming.appSetting.copyWith(
          dashboardWidgets: system.isAndroid
              ? incoming.appSetting.mobileDashboardWidgets
              : incoming.appSetting.desktopDashboardWidgets,
        ),
        windowProps: system.isDesktop
            ? incoming.windowProps
            : current.windowProps,
        networkProps: system.isDesktop
            ? incoming.networkProps
            : current.networkProps,
        hotKeyActions: system.isDesktop
            ? incoming.hotKeyActions
            : current.hotKeyActions,
        vpnProps: system.isDesktop
            ? incoming.vpnProps.copyWith(enable: current.vpnProps.enable)
            : incoming.vpnProps.copyWith(
                accessControl:
                    incoming.vpnProps.accessControl.enable ||
                        incoming.vpnProps.accessControl.acceptList.isNotEmpty ||
                        incoming.vpnProps.accessControl.rejectList.isNotEmpty
                    ? incoming.vpnProps.accessControl
                    : current.vpnProps.accessControl,
              ),
      );
    }
    if (!profiles.any((item) => item.id == result.currentProfileId)) {
      result = result.copyWith(currentProfileId: profiles.firstOrNull?.id);
    }
    if (!aggregates.any((item) => item.id == result.currentAggregateId)) {
      result = result.copyWith(currentAggregateId: null);
    }
    return result;
  }

  /// Publish once every file and preference has committed. Existing listeners
  /// own subsequent runtime application; restore itself does not execute Core.
  void _publishRecoveredConfig(Config config) {
    globalState.config = config;
    _ref.invalidate(profilesProvider);
    _ref.invalidate(currentProfileIdProvider);
    _ref.invalidate(appSettingProvider);
    _ref.invalidate(patchClashConfigProvider);
    _ref.invalidate(appDAVSettingProvider);
    _ref.invalidate(themeSettingProvider);
    _ref.invalidate(windowSettingProvider);
    _ref.invalidate(vpnSettingProvider);
    _ref.invalidate(networkSettingProvider);
    _ref.invalidate(proxiesStyleSettingProvider);
    _ref.invalidate(overrideDnsProvider);
    _ref.invalidate(overrideNtpProvider);
    _ref.invalidate(overrideSnifferProvider);
    _ref.invalidate(overrideTunnelProvider);
    _ref.invalidate(overrideExperimentalProvider);
    _ref.invalidate(overrideTestUrlProvider);
    _ref.invalidate(hotKeyActionsProvider);
    _ref.invalidate(scriptStateProvider);
    _ref.invalidate(nodeExcludeFilterProvider);
    _ref.invalidate(healthCheckTimeoutProvider);
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    bool needLoading = false,
    bool silence = true,
  }) async {
    try {
      if (needLoading) {
        _setLoadingSafely(true);
      }
      final res = await futureFunction();
      return res;
    } on Object catch (e) {
      commonPrint.log(e.formatErrorLog);
      final errorMessage = e.formatError;
      if (needLoading) {
        _setLoadingSafely(false);
      }
      if (silence) {
        globalState.showNotifier(errorMessage);
      } else {
        try {
          await globalState.showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorMessage),
            cancelable: false,
          );
        } catch (_) {
          globalState.showNotifier(errorMessage);
        }
      }
      return null;
    } finally {
      if (needLoading) {
        _setLoadingSafely(false);
      }
    }
  }

  void _setLoadingSafely(bool value) {
    try {
      _ref.read(loadingProvider.notifier).value = value;
    } on StateError {
      // The async operation may finish after the owning ProviderScope is gone.
    }
  }
}
