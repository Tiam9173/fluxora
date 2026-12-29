import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/node_exclusion.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/plugins/service.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/state.dart' as providers_state;

import 'package:fluxora/widgets/dialog.dart';
import 'package:flutter/foundation.dart'
    show ValueListenable, compute, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as flutter_riverpod;
import 'package:material_color_utilities/palettes/core_palette.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common/common.dart';
import 'common/config_provenance.dart';
import 'common/node_details.dart';
import 'common/connection_timezone.dart';
import 'common/quick_control_window.dart';
import 'common/startup_cancellation.dart';
import 'controller.dart';
import 'manager/chain_proxy_manager.dart';
import 'manager/warp_manager.dart';
import 'manager/profile_chain_manager.dart';
import 'manager/mesh_manager.dart';
import 'services/mesh_config.dart';
import 'services/network_environment.dart';
import 'models/models.dart';
import 'package:fluxora/common/node_overrides.dart';

typedef UpdateTasks = List<FutureOr Function()>;

/// A request-local aggregate preview. It deliberately does not update any of
/// GlobalState's last-* fields: opening a preview must never become a new
/// applied-config baseline.
class AggregatePreviewResult {
  const AggregatePreviewResult({
    required this.config,
    required this.summary,
    required this.diff,
    required this.baselineAvailable,
    required this.mergeReport,
    required this.limited,
    this.providerReadStatuses = const <ProviderReadStatus>{},
  });

  final Map<String, dynamic> config;
  final AggregateConfigSummary summary;
  final AggregateConfigDiff? diff;
  final bool baselineAvailable;
  final AggregateMergeReport? mergeReport;
  final bool limited;
  final Set<ProviderReadStatus> providerReadStatuses;
}

/// Resolves the controller endpoint without requiring a UI-owned AppController.
/// A headless service has no session fallback, so it uses the normal loopback
/// default; the UI path passes its actual session endpoint and keeps port
/// collision avoidance intact.
String resolveExternalControllerValue({
  required ExternalControllerStatus configured,
  required bool forceLoopback,
  String? sessionController,
}) {
  if (configured != ExternalControllerStatus.open && !forceLoopback) {
    return configured.value;
  }
  return sessionController ?? ExternalControllerStatus.open.value;
}

({String endpoint, String secret}) applyExternalControllerConfig(
  Map<String, dynamic> rawConfig, {
  required ExternalControllerStatus configured,
  required bool forceLoopback,
  String? sessionController,
  String? configuredSecret,
}) {
  final endpoint = resolveExternalControllerValue(
    configured: configured,
    forceLoopback: forceLoopback,
    sessionController: sessionController,
  );
  final secret = configuredSecret == null || configuredSecret.isEmpty
      ? rawConfig['secret']?.toString() ?? ''
      : configuredSecret;
  rawConfig['external-controller'] = endpoint;
  if (secret.isEmpty) {
    rawConfig.remove('secret');
  } else {
    rawConfig['secret'] = secret;
  }
  return (endpoint: endpoint, secret: secret);
}

class GlobalState {
  static GlobalState? _instance;
  Map<CacheTag, FixedMap<String, double>> computeHeightMapCache = {};
  AggregateMergeReport? lastAggregateMergeReport;
  AggregateConfigSummary? lastAggregateConfigSummary;
  AggregateConfigDiff? lastAggregateConfigDiff;
  String? lastGeneratedConfigProfileId;
  AppliedConfig? lastAppliedConfig;
  ChainPolicyAliases chainPolicyAliases = {};
  Map<String, String> injectionLabels = const {};
  final Map<String, Map<String, dynamic>> _aggregateMemberCache = {};
  bool isService = false;
  bool isExiting = false;
  bool isScreenOn = true;
  String? androidPrivateDnsServerName;

  /// 重启内核时是否保持 VPN 服务在线。
  ///
  /// `false`（默认）沿用 Bettbox 的行为：服务状态跟着内核走，通知栏会看到
  /// 服务短暂断开。`true` 保持隧道不断，避免所有 App 在重启窗口内掉网。
  bool restartCoreKeepsService = false;
  Timer? timer;
  Timer? groupsUpdateTimer;
  Config? _config;

  bool get hasConfig => _config != null;

  Config get config => _config ?? initialConfig();

  static Config initialConfig() => Config(
    themeProps: defaultThemeProps,
    patchClashConfig: system.isAndroid
        ? const ClashConfig(findProcessMode: FindProcessMode.always)
        : defaultClashConfig,
    networkProps: defaultNetworkProps.copyWith(systemProxy: system.isDesktop),
  );

  set config(Config value) => _config = value;
  late AppState appState;
  bool isPre = true;
  String? coreSHA256;

  /// Memoised core SHA, shared by [initApp] and the helper identity probe.
  ///
  /// The probe runs from `ClashService`'s constructor, which `preload()`
  /// triggers — and `main.dart` awaits `preload()` **concurrently** with
  /// `initApp()` inside one `Future.wait`. When the SHA had to be computed at
  /// runtime (no `CORE_SHA256` define) that hashing took ~200 ms while the
  /// probe reached `_pingHelper` in ~60–120 ms, so the probe read a still-null
  /// [coreSHA256] and reported "not our helper". The app then silently fell
  /// back to spawning the core directly and never used the helper at all.
  ///
  /// One future, awaited by everyone: a late arrival waits instead of guessing.
  Future<String?>? _coreShaFuture;

  /// Test-only: replaces the SHA computation so a test can hold it open and
  /// observe whether a concurrent caller waits or gives up.
  @visibleForTesting
  static Future<String?> Function()? coreShaComputerForTest;

  /// The core SHA, computed at most once.
  ///
  /// Returns `null` only when it genuinely cannot be determined (non-Windows
  /// without a define, or an unreadable core file).
  Future<String?> ensureCoreSha() => _coreShaFuture ??= _computeCoreSha();

  @visibleForTesting
  void resetCoreShaForTest() {
    _coreShaFuture = null;
    coreShaComputerForTest = null;
    coreSHA256 = null;
  }

  Future<String?> _computeCoreSha() async {
    final injected = coreShaComputerForTest;
    if (injected != null) {
      coreSHA256 = await injected();
      return coreSHA256;
    }
    const fromDefine = String.fromEnvironment('CORE_SHA256');
    if (fromDefine.isNotEmpty) {
      coreSHA256 = fromDefine;
      return coreSHA256;
    }
    if (!system.isWindows) return null;
    coreSHA256 = await _calcCoreSHA256();
    return coreSHA256;
  }

  late PackageInfo packageInfo;
  Function? updateCurrentDelayDebounce;
  VoidCallback? focusDashboardStartSwitch;
  bool isDashboardStartSwitchFocused = false;
  late Measure measure;
  late CommonTheme theme;
  late Color accentColor;
  // ignore: deprecated_member_use
  CorePalette? corePalette;
  DateTime? startTime;
  UpdateTasks tasks = [];
  final navigatorKey = GlobalKey<NavigatorState>();
  final backgroundMode = ValueNotifier<bool>(false);
  final animationEnabled = ValueNotifier<bool>(true);

  /// True while the app is only hosting the notification switch card over the
  /// desktop. The window is translucent in that mode, so anything the app drew
  /// besides the card would float on the launcher.
  final cardOnlyMode = ValueNotifier<bool>(false);
  AppController? _appController;
  bool? _isAndroidTV;
  int _taskLoopToken = 0;
  bool _isExecutingTasks = false;
  bool _needsTaskRestart = false;
  Timer? _backgroundCleanupTimer;
  final Lock _scriptEvaluateLock = Lock();
  bool isInit = false;

  bool get hasMediaUnlockWidget {
    final widgets = system.isAndroid
        ? config.appSetting.mobileDashboardWidgets
        : config.appSetting.desktopDashboardWidgets;
    return widgets.contains(DashboardWidget.mediaUnlock) ||
        widgets.contains(DashboardWidget.mediaUnlockSmall);
  }

  bool get isStart => startTime != null && startTime!.isBeforeNow;

  /// Whether [appController] has been bound. Production binds it once in
  /// `application.dart`; unit tests that never boot the app must not be forced
  /// to construct an [AppController] just to read global state.
  bool get hasAppController => _appController != null;

  /// Null in the Android headless service isolate; non-null values retain the
  /// UI session's actual controller endpoint (including fallback ports).
  String? get sessionExternalController =>
      _appController?.effectiveExternalController;

  AppController get appController => _appController!;

  set appController(AppController appController) {
    _appController = appController;
    isInit = true;
  }

  GlobalState._internal();

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  Future<void> initApp(int version) async {
    isExiting = false;
    // P9 — one shared computation. `preload()` starts the first core launch
    // concurrently with this method, so the helper probe may ask for the SHA
    // before this line finishes; it now awaits the same future instead of
    // reading a half-initialised field.
    await ensureCoreSha();
    isPre = const String.fromEnvironment('APP_ENV') != 'stable';
    appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await Future.wait([_initDynamicColor(), init()]);
  }

  Future<String?> _calcCoreSHA256() async {
    try {
      final file = File(appPath.corePath);
      if (!await file.exists()) return null;
      final digest = await sha256.bind(file.openRead()).first;
      return digest.toString();
    } catch (e) {
      commonPrint.log('Failed to calculate core SHA256: $e');
      return null;
    }
  }

  Future<void> _initDynamicColor() async {
    try {
      corePalette = await DynamicColorPlugin.getCorePalette();
      accentColor =
          await DynamicColorPlugin.getAccentColor() ??
          Color(defaultPrimaryColor);
    } catch (_) {}
  }

  Future<void> init() async {
    final platformInfo = await PackageInfo.fromPlatform();
    packageInfo = PackageInfo(
      appName: AppIdentity.displayName,
      packageName: AppIdentity.packageId,
      version: AppIdentity.appVersion.isNotEmpty
          ? AppIdentity.appVersion
          : platformInfo.version,
      buildNumber: AppIdentity.appVersion.isNotEmpty
          ? ''
          : platformInfo.buildNumber,
      buildSignature: platformInfo.buildSignature,
      installerStore: platformInfo.installerStore,
    );
    if (system.isAndroid) {
      _isAndroidTV = await app.isAndroidTV();
    }
    config = await preferences.getConfig() ?? initialConfig();
    // P1 ② — move legacy inline script content into side files before
    // anything reads it, and persist right away so the migration runs once.
    final scriptProps = await config.scriptProps.externalize();
    if (scriptProps != config.scriptProps) {
      config = config.copyWith(scriptProps: scriptProps);
      await preferences.saveConfig(config);
    }
    await globalState.migrateOldData(config);
    await chainProxyManager.init();
    await warpManager.init();
    await profileChainManager.init();
    // Native notification/Tile entry points also run without a Flutter view.
    // Persist their locale before resolving "follow system" on API 33+.
    await app.setAppLocale(config.appSetting.locale);
    final locale =
        utils.getLocaleForString(config.appSetting.locale) ??
        utils.getSystemLocale();
    await AppLocalizations.load(locale);
  }

  bool get isAndroidTV => _isAndroidTV ?? false;

  String get ua => subscriptionUserAgent(config.patchClashConfig.globalUa);

  Future<void> startUpdateTasks([UpdateTasks? tasks]) async {
    if (isExiting) return;
    if (tasks != null) {
      this.tasks = tasks;
    }
    final token = ++_taskLoopToken;
    timer?.cancel();
    timer = null;
    if (_isExecutingTasks) {
      _needsTaskRestart = true;
      return;
    }
    await _runUpdateLoop(token);
  }

  Future<void> _runUpdateLoop(int token) async {
    if (isExiting || token != _taskLoopToken) return;
    _isExecutingTasks = true;
    try {
      await executorUpdateTask(token);
    } finally {
      _isExecutingTasks = false;
    }
    if (_needsTaskRestart) {
      _needsTaskRestart = false;
      await _runUpdateLoop(_taskLoopToken);
      return;
    }
    if (isExiting || token != _taskLoopToken) return;
    timer = Timer(const Duration(seconds: 1), () {
      unawaited(_runUpdateLoop(token));
    });
  }

  Future<void> executorUpdateTask(int token) async {
    for (final task in tasks) {
      if (isExiting || token != _taskLoopToken) break;
      try {
        await task();
      } catch (e) {
        commonPrint.log('Background task failed: $e');
      }
    }
    timer = null;
  }

  void stopUpdateTasks() {
    _taskLoopToken++;
    _needsTaskRestart = false;
    timer?.cancel();
    timer = null;
  }

  int _foregroundRevision = 0;

  Future<void> handleBackground() async {
    if (isExiting) {
      animationEnabled.value = false;
      stopUpdateTasks();
      dashboardRefreshManager.stop();
      _backgroundCleanupTimer?.cancel();
      _backgroundCleanupTimer = null;
      return;
    }
    if (system.isDesktop) {
      final revision = _foregroundRevision;
      final isMinimized = await window?.isMinimized ?? false;
      final isVisible = await window?.isVisible ?? true;
      if (revision != _foregroundRevision ||
          quickControlWindow.active ||
          (!isMinimized && isVisible)) {
        return;
      }
      animationEnabled.value = false;
    }
    if (!backgroundMode.value) {
      backgroundMode.value = true;
      _scheduleBackgroundCleanup();
    }
    render?.pause();

    final vpnProps = appController.ref.read(vpnSettingProvider);
    final keepTrafficUpdates =
        (system.isAndroid && vpnProps.networkSpeedNotification) ||
        (system.isMacOS && vpnProps.enableTraySpeed);
    if (!keepTrafficUpdates) {
      stopUpdateTasks();
    }

    dashboardRefreshManager.stop();
  }

  void handleForeground() {
    if (isExiting) return;
    _foregroundRevision++;
    if (system.isDesktop) {
      animationEnabled.value = true;
    }
    if (!backgroundMode.value) {
      return;
    }
    backgroundMode.value = false;
    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = null;
    _syncVpnState();
  }

  Future<void> syncVpnState() => _syncVpnState();

  @visibleForTesting
  Future<void> testSyncVpnState() => _syncVpnState();

  int _vpnSyncGeneration = 0;

  Future<void> _syncVpnState() async {
    if (!system.isAndroid) return;
    final generation = ++_vpnSyncGeneration;
    final previousStart = startTime;
    final controller = _appController;
    bool current() =>
        !isExiting &&
        generation == _vpnSyncGeneration &&
        startTime == previousStart &&
        (controller == null ||
            (controller.context.mounted &&
                controller.ref.read(connectionTargetProvider) == null &&
                !controller.ref.read(isRestartingCoreProvider)));
    void publish(int? elapsed) {
      if (controller != null) {
        controller.ref.read(runTimeProvider.notifier).value = elapsed;
      } else {
        appState = appState.copyWith(runTime: elapsed);
      }
    }

    try {
      if (!current()) return;
      final actuallyRunning =
          await service?.getStatus().timeout(const Duration(seconds: 3)) ??
          false;
      if (!current()) return;
      final flutterState = appState.runTime != null;

      if (actuallyRunning && !flutterState) {
        final observed = await readStartTime().timeout(
          const Duration(seconds: 3),
        );
        if (!current()) return;
        startTime = observed ?? previousStart ?? DateTime.now();
        publish(0);
        if (controller != null) {
          unawaited(
            startUpdateTasks([
              controller.updateRunTime,
              controller.updateTraffic,
            ]),
          );
        }
      } else if (!actuallyRunning) {
        stopUpdateTasks();
        startTime = null;
        publish(null);
        if (controller != null) {
          controller.ref.read(connectionCheckProvider.notifier).state =
              ConnectionCheck.untested;
          controller.ref.read(trafficsProvider.notifier).clear();
          controller.ref.read(totalTrafficProvider.notifier).value = Traffic();
        }
      }
    } catch (e) {
      commonPrint.log('Sync VPN state error: $e');
    }
  }

  Future<void> resumeForegroundUpdates() async {
    if (isExiting) return;
    dashboardRefreshManager.start();
    if (!isStart) {
      return;
    }

    await startUpdateTasks([
      appController.updateRunTime,
      appController.updateTraffic,
    ]);
  }

  void _scheduleBackgroundCleanup() {
    _backgroundCleanupTimer?.cancel();
    _backgroundCleanupTimer = Timer(const Duration(minutes: 3), () {
      _backgroundCleanupTimer = null;
      if (!backgroundMode.value) {
        return;
      }
      cleanupBackgroundResources();
    });
  }

  void cleanupBackgroundResources() async {
    if (!backgroundMode.value) return;

    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clearLiveImages();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!backgroundMode.value) return;
    WidgetsBinding.instance.handleMemoryPressure();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!backgroundMode.value) return;
    await clashCore.requestGc();
  }

  Future<void> handleStart({
    UpdateTasks? tasks,
    bool includeVpnService = true,
    Completer<void>? cancellation,
    Duration vpnStartTimeout = Service.defaultVpnStartTimeout,
  }) async {
    final nativeService = includeVpnService ? service : null;
    _vpnSyncGeneration++;
    checkStartupCancellation(cancellation);
    try {
      final started = system.isAndroid && isService
          ? await clashLibHandler?.startListener()
          : await clashCore.startListener();
      if (started != true) throw StateError(appLocalizations.checkError);
      checkStartupCancellation(cancellation);
      if (nativeService != null &&
          !await nativeService.waitForVpnStart(
            timeout: vpnStartTimeout,
            cancellation: cancellation?.future,
          )) {
        if (cancellation?.isCompleted == true) {
          throw const StartupCancelled();
        }
        throw StateError(appLocalizations.networkErrorRetryLater);
      }
      checkStartupCancellation(cancellation);
    } catch (error) {
      try {
        await handleStop(includeVpnService);
      } catch (cleanupError) {
        commonPrint.log('Connection rollback failed: $cleanupError');
      }
      rethrow;
    }
    startTime ??= DateTime.now();
    unawaited(startUpdateTasks(tasks));
    try {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_vpn_running', true);
      if (system.isAndroid) {
        await service?.setQuickResponse(config.vpnProps.quickResponse);
        await service?.setHighPriorityNotification(
          config.vpnProps.highPriorityNotification,
        );
      }
    } catch (error) {
      commonPrint.log('Could not save running session settings: $error');
    }

    // 启动后自动延迟测速（smartDelayLaunch，默认关）。先写一次性标记：
    // UI 进程立刻消费并执行；headless service 没有可展示结果的控制器，
    // 留给 UI 下次可见时消费。两条路径共用同一份去重标记，避免 UI 重新
    // 附着到已运行服务时测两次。
    if (config.appSetting.smartDelayLaunch) {
      if (hasAppController) {
        unawaited(
          preferences.markPendingAutoDelayTest().then((_) {
            unawaited(appController.consumePendingAutoDelayTest());
          }),
        );
      } else if (isService) {
        unawaited(preferences.markPendingAutoDelayTest());
      }
    }
  }

  @visibleForTesting
  DateTime? testStartTimeOverride;

  Future updateStartTime() async {
    startTime = await readStartTime();
  }

  Future<DateTime?> readStartTime() async =>
      testStartTimeOverride ?? await clashLib?.getRunTime();

  void updateWakelockState(bool enabled) {
    if (_appController != null) {
      final container = _appController!.context;
      if (container.mounted) {
        final providerContainer = flutter_riverpod.ProviderScope.containerOf(
          container,
          listen: false,
        );
        providerContainer
                .read(providers_state.wakelockStateProvider.notifier)
                .state =
            enabled;
      }
    }
  }

  /// VPN 服务当前是否真的在跑。
  ///
  /// `stopVpn()` 返回不代表系统已经拆完隧道，重启内核时要靠这个轮询确认，
  /// 否则紧接着的 start 会撞上旧会话。
  Future<bool> isVpnServiceRunning() async =>
      await service?.getStatus() ?? false;

  Future handleStop([bool includeVpnService = true]) async {
    _vpnSyncGeneration++;
    stopUpdateTasks();
    try {
      if (system.isAndroid) {
        await Service().stopCoreAndVpn(
          stopListener: () async {
            if (isService) {
              if (await clashLibHandler?.stopListener() != true) {
                throw StateError('Core did not acknowledge listener shutdown');
              }
            } else {
              await clashCore.stopListener();
            }
          },
          includeVpnService: includeVpnService,
        );
      } else {
        await clashCore.stopListener();
      }
    } finally {
      stopUpdateTasks();
      // These flags authorize recovery after an abnormal exit; they are not
      // proof of cleanup. A stop request must revoke that intent even when
      // cleanup fails, while startTime below remains available for a retry.
      if (includeVpnService) {
        final prefs = await preferences.sharedPreferencesCompleter.future;
        await prefs?.setBool('is_vpn_running', false);
        if (system.isDesktop) await prefs?.setBool('is_tun_running', false);
      }
    }
    // An unacknowledged stop must retain its session so the UI can retry.
    startTime = null;
  }

  Future<bool?> showMessage({
    String? title,
    required InlineSpan message,
    String? confirmText,
    bool cancelable = true,
  }) async {
    return await showCommonDialog<bool>(
      child: Builder(
        builder: (context) {
          return CommonDialog(
            title: title ?? appLocalizations.tip,
            actions: [
              if (cancelable)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(appLocalizations.cancel),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: Text(confirmText ?? appLocalizations.confirm),
              ),
            ],
            child: Container(
              width: 300,
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: SelectableText.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.labelLarge,
                    children: [message],
                  ),
                  style: const TextStyle(overflow: TextOverflow.visible),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    bool dismissible = true,
  }) async {
    final state = navigatorKey.currentState;
    if (state == null) return null;
    final context = state.context;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final liquid = FluxoraMaterial.of(context).liquid;
    return await showGeneralDialog<T>(
      context: context,
      barrierColor: Colors.black.withValues(
        alpha: liquid ? (isDark ? .42 : .27) : (isDark ? .8 : .6),
      ),
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: FluxoraMotion.ofContext(context).fast,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Keep the liquid backdrop out of the fade's intermediate opacity layer.
        if (liquid || FluxoraMotion.ofContext(context).reduceMotion) {
          return child;
        }
        final curved = animation.drive(CurveTween(curve: FluxoraMotion.enter));
        return RepaintBoundary(
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  bool _dialogWarmedUp = false;

  void warmupCommonDialog() {
    if (_dialogWarmedUp) return;
    _dialogWarmedUp = true;

    final state = navigatorKey.currentState;
    if (state == null) return;
    final overlayState = state.overlay;
    if (overlayState == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          entry.remove();
          entry.dispose();
        });
        return Offstage(
          offstage: true,
          child: RepaintBoundary(
            child: Material(
              type: MaterialType.transparency,
              child: FadeTransition(
                opacity: const AlwaysStoppedAnimation(1.0),
                child: ScaleTransition(
                  scale: const AlwaysStoppedAnimation(1.0),
                  child: Container(
                    padding: const EdgeInsets.all(FluxoraSpacing.lg),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black12),
                      ],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline),
                        SizedBox(height: 8),
                        Text('warmup'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlayState.insert(entry);
  }

  void showNotifier(
    String text, {
    VoidCallback? onAction,
    String? actionLabel,
    bool showCountdown = false,
  }) {
    if (text.isEmpty) return;
    navigatorKey.currentContext?.showNotifier(
      text,
      onAction: onAction,
      actionLabel: actionLabel,
      showCountdown: showCountdown,
    );
  }

  /// Opens a validated web link in the system browser.
  ///
  /// Returns false instead of throwing when the URL is unsafe or no browser can
  /// handle it; callers can offer a copy fallback.
  Future<bool> openSafeWebUrl(String url) async {
    if (!url.isSafeWebUrl) return false;
    try {
      return await launchUrl(
        Uri.parse(url.trim()),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      commonPrint.log('openSafeWebUrl failed: $e');
      return false;
    }
  }

  Future<void> openUrl(String url, {bool needConfirm = false}) async {
    if (needConfirm) {
      final res = await showMessage(
        message: TextSpan(text: url),
        title: appLocalizations.externalLink,
        confirmText: appLocalizations.go,
      );
      if (res != true) {
        return;
      }
    }
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> migrateOldData(Config config) async {
    final clashConfig = await preferences.getClashConfig();
    if (clashConfig != null) {
      config = config.copyWith(patchClashConfig: clashConfig);
      preferences.clearClashConfig();
      preferences.saveConfig(config);
    }

    if (config.appSetting.locale == null) {
      // First run: store the "follow system" sentinel rather than the locale
      // resolved right now. Writing the concrete value pinned a fresh install
      // to whatever language the device happened to use at that moment, so
      // changing the system language afterwards had no effect.
      config = config.copyWith(
        appSetting: config.appSetting.copyWith(locale: systemLocaleValue),
      );
      preferences.saveConfig(config);
      this.config = config;
    }
  }

  CoreState getCoreState() {
    final currentProfile = config.currentProfile;
    return CoreState(
      vpnProps: config.vpnProps,
      onlyStatisticsProxy: config.appSetting.onlyStatisticsProxy,
      currentProfileName: currentProfile?.label ?? currentProfile?.id ?? '',
      bypassDomain: config.networkProps.bypassDomain,
    );
  }

  Future<SetupParams> getSetupParams({
    required ClashConfig pathConfig,
    Profile? profile,
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
    bool? overrideDns,
    bool validateBeforeWrite = false,
    ConfigTrace? trace,
    void Function(Map<String, dynamic>)? verifyCandidate,
    void Function(void Function())? deferControllerPreferences,
  }) async {
    final setupTimer = preferCachedProviderNodes
        ? (Stopwatch()..start())
        : null;
    final config = this.config;
    final sourceProfile = profile ?? config.currentProfile;
    final sourceProfileId = sourceProfile?.id;
    var selectedMap = Map<String, String>.of(sourceProfile?.selectedMap ?? {});
    final aliases = <String, ({String source, Map<String, String> members})>{};
    final labels = <String, String>{};
    final clashConfig = await patchRawConfig(
      patchConfig: pathConfig,
      trace: trace,
      deferControllerPreferences: deferControllerPreferences,
      profile: sourceProfile,
      onSelectionRemapped: (selection) => selectedMap = Map.of(selection),
      policyAliases: aliases,
      aggregateLabels: labels,
      rethrowScriptErrors: true,
      preferCachedProviderNodes: preferCachedProviderNodes,
      cancellation: cancellation,
      overrideDns: overrideDns,
    );
    checkStartupCancellation(cancellation);
    verifyCandidate?.call(clashConfig);
    if (validateBeforeWrite) {
      final error = await clashCore.validateConfig(
        await encodeYamlTask(clashConfig),
      );
      if (error.isNotEmpty) throw FormatException(error);
      checkStartupCancellation(cancellation);
    }
    await _writeRunningConfig(clashConfig, trace: trace);
    final aggregate = config.aggregateForProfile(sourceProfileId);
    if (aggregate?.profileId case final id?) {
      await _writeRunningConfig(
        clashConfig,
        path: await appPath.getProfilePath(id),
      );
    }
    if (setupTimer != null) {
      commonPrint.log(
        '[Startup] prepareConfig=${setupTimer.elapsedMilliseconds}ms',
      );
    }
    lastGeneratedConfigProfileId = sourceProfileId;
    chainPolicyAliases = aliases;
    injectionLabels = labels;
    return SetupParams(
      selectedMap: selectedMap,
      testUrl: config.appSetting.testUrl,
      overrideTestUrl: config.overrideTestUrl,
    );
  }

  Future<void> _writeRunningConfig(
    Map<String, dynamic> clashConfig, {
    String? path,
    ConfigTrace? trace,
  }) async {
    final content = await encodeCompactYamlTask(clashConfig);
    trace?.written(content);
    final configPath = path ?? await appPath.configFilePath;
    await writeTextAtomically(File(configPath), content, ownerOnly: true);
  }

  /// Builds the aggregate candidate without publishing preferences, caches,
  /// selection remaps or a global diff baseline.
  Future<AggregatePreviewResult> previewAggregate(
    Profile profile, {
    Completer<void>? cancellation,
  }) async {
    checkStartupCancellation(cancellation);
    final baselineReceipt = lastAppliedConfig;
    final previous = await _readAppliedAggregateConfig(profile.id);
    AggregateMergeReport? report;
    final providerReadStatuses = <ProviderReadStatus>{};
    final candidate = await patchRawConfig(
      patchConfig: config.patchClashConfig,
      profile: profile,
      preferCachedProviderNodes: true,
      cancellation: cancellation,
      previewOnly: true,
      includeMesh: false,
      onAggregateMergeReport: (value) => report = value,
      onProviderReadStatus: (status) {
        providerReadStatuses.add(status);
      },
    );
    checkStartupCancellation(cancellation);
    final summary = AggregateConfigSummary.fromConfig(candidate);
    final previousSummary = previous == null
        ? null
        : AggregateConfigSummary.fromConfig(previous);
    final baselineStable = identical(lastAppliedConfig, baselineReceipt);
    final providerInputIncomplete = providerReadStatuses.any(
      (status) =>
          status == ProviderReadStatus.missing ||
          status == ProviderReadStatus.unreadable ||
          status == ProviderReadStatus.parseFailure,
    );
    final providerDefinitions = candidate['proxy-providers'];
    final limited =
        providerInputIncomplete ||
        (providerDefinitions is Map && providerDefinitions.isNotEmpty);
    return AggregatePreviewResult(
      config: candidate,
      summary: summary,
      diff: !baselineStable || previousSummary == null
          ? null
          : providerInputIncomplete
          ? const AggregateConfigDiff(comparable: false)
          : AggregateConfigDiff.between(previousSummary, summary),
      baselineAvailable: baselineStable && previousSummary != null,
      mergeReport: report,
      limited: limited,
      providerReadStatuses: Set.unmodifiable(providerReadStatuses),
    );
  }

  Future<Map<String, dynamic>?> _readAppliedAggregateConfig(
    String profileId,
  ) async {
    final receipt = lastAppliedConfig;
    if (receipt == null || receipt.id != profileId) return null;
    final paths = <String>[
      await appPath.configFilePath,
      await appPath.getProfilePath(profileId),
    ];
    for (final path in paths.toSet()) {
      final file = File(path);
      if (!await file.exists()) continue;
      try {
        final bytes = await file.readAsBytes();
        if (!receipt.matches(bytes)) continue;
        return await compute(decodeNodeConfig, utf8.decode(bytes));
      } on Object {
        // A missing or malformed candidate is an unavailable baseline.
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> patchRawConfig({
    ConfigTrace? trace,
    required ClashConfig patchConfig,
    Profile? profile,
    void Function(Map<String, String>)? onSelectionRemapped,
    void Function(void Function())? deferControllerPreferences,
    ChainPolicyAliases? policyAliases,
    Map<String, String>? aggregateLabels,
    bool rethrowScriptErrors = false,
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
    bool? overrideDns,
    bool includeMesh = true,
    bool forInjectionPicker = false,
    bool previewOnly = false,
    void Function(AggregateMergeReport report)? onAggregateMergeReport,
    void Function(ProviderReadStatus status)? onProviderReadStatus,
  }) async {
    final selectedId = profile?.id ?? this.config.currentProfileId;
    final aggregate = this.config.aggregateForProfile(selectedId);
    final config = this.config.copyWith(
      currentProfileId: selectedId,
      currentAggregateId: aggregate?.id,
    );
    final targetProfile = profile ?? config.currentProfile;
    if (targetProfile == null) {
      return <String, dynamic>{};
    }
    final profileId = targetProfile.id;
    final labels = aggregateLabels ?? <String, String>{};
    if (!forInjectionPicker && !previewOnly) lastAggregateMergeReport = null;
    final configMap = await awaitStartupRead(
      getProfileConfig(profileId, trace: trace),
      cancellation,
    );
    final scriptConfigured =
        config.scriptProps.currentScript != null &&
        targetProfile.useScriptOverride;
    final postMergeScript =
        (aggregate != null ||
            (config.aggregates.isEmpty &&
                config.profiles.any(
                  (p) => p.joinAggregate && p.id != profileId,
                ))) &&
        scriptConfigured;
    var rawConfig = postMergeScript
        ? configMap
        : await awaitStartupRead(
            handleEvaluate(
              configMap,
              profile: targetProfile,
              rethrowScriptErrors: rethrowScriptErrors,
              preferCachedProviderNodes: preferCachedProviderNodes,
              cancellation: cancellation,
              previewOnly: previewOnly,
              onProviderReadStatus: onProviderReadStatus,
            ),
            cancellation,
          );
    if (scriptConfigured && !postMergeScript) {
      trace?.observe(ConfigStage.script, rawConfig);
    }
    var aggregateProxies = const <String, Map<String, dynamic>>{};
    if (postMergeScript) {
      // Merge first so the script sees every aggregate node and can generate
      // groups/rules that cover them. App-level settings are applied below and
      // therefore still win over anything the script writes.
      aggregateProxies = await awaitStartupRead(
        _injectAggregateProviders(
          rawConfig,
          aggregate?.baseProfileId ?? targetProfile.id,
          applyMemberTransforms: false,
          labels: labels,
          forInjectionPicker: forInjectionPicker,
          previewOnly: previewOnly,
          onAggregateMergeReport: onAggregateMergeReport,
          onProviderReadStatus: onProviderReadStatus,
          settings: config,
          preferCachedProviderNodes: preferCachedProviderNodes,
          cancellation: cancellation,
        ),
        cancellation,
      );
      trace?.observe(ConfigStage.aggregate, rawConfig);
      final beforeProxies = rawConfig['proxies'];
      final beforeGroups = rawConfig['proxy-groups'];
      final beforeRules = rawConfig['rules'];
      commonPrint.log(
        'aggregate script input: nodes=${beforeProxies is List ? beforeProxies.length : 0}, '
        'groups=${beforeGroups is List ? beforeGroups.length : 0}, '
        'rules=${beforeRules is List ? beforeRules.length : 0}',
      );
      rawConfig = await awaitStartupRead(
        handleEvaluate(
          rawConfig,
          profile: targetProfile,
          rethrowScriptErrors: rethrowScriptErrors,
          preferCachedProviderNodes: preferCachedProviderNodes,
          cancellation: cancellation,
          previewOnly: previewOnly,
          onProviderReadStatus: onProviderReadStatus,
        ),
        cancellation,
      );
      trace?.observe(ConfigStage.script, rawConfig);
      final afterProxies = rawConfig['proxies'];
      final afterGroups = rawConfig['proxy-groups'];
      final afterRules = rawConfig['rules'];
      commonPrint.log(
        'aggregate script output: nodes=${afterProxies is List ? afterProxies.length : 0}, '
        'groups=${afterGroups is List ? afterGroups.length : 0}, '
        'rules=${afterRules is List ? afterRules.length : 0}',
      );
    }
    final normalizedNames = normalizeDuplicateProxyNamesInConfig(rawConfig);
    rawConfig = normalizedNames.config;
    if (normalizedNames.renamedCount > 0) {
      commonPrint.log(
        '[Config] assigned unique names to '
        '${normalizedNames.renamedCount} duplicate proxy nodes',
      );
    }
    final originalProxyGroups = rawConfig['proxy-groups'];

    final realPatchConfig = patchConfig.copyWith(
      dns: patchConfig.dns.copyWith(
        fakeIpRangeV6: patchConfig.dns.effectiveFakeIpRangeV6(
          ipv6Enabled: patchConfig.ipv6,
        ),
      ),
      tun: patchConfig.tun.getRealTun(
        config.networkProps.bypassPrivateRoute,
        fakeIpRange: patchConfig.dns.fakeIpRange,
        fakeIpRangeV6: patchConfig.dns.effectiveFakeIpRangeV6(
          ipv6Enabled: patchConfig.ipv6,
        ),
        bypassPrivateRouteAddress:
            config.networkProps.realBypassPrivateRouteAddress,
      ),
    );
    // allow-lan 只控制代理入口。回环控制器是独立设置。
    //
    // 这里必须能容忍"读不到"：没有 SharedPreferences 插件时（单元测试、
    // 早期启动）那个 future 永远不会完成，一旦无条件 await，配置生成就会
    // 卡死在这一行，appState 也永远赋不上值。
    var forceLoopback = true;
    try {
      if (!forInjectionPicker) {
        final prefs = await Preferences().sharedPreferencesCompleter.future
            .timeout(const Duration(milliseconds: 300), onTimeout: () => null);
        forceLoopback = prefs?.getBool('force_loopback_controller') ?? true;
      }
    } catch (e) {
      commonPrint.log('read force_loopback_controller failed: $e');
    }
    // 用会话里实际生效的地址：控制器端口被占用时会被避让到别的端口，这里
    // 若还写配置里的 9090，内核监听的和 App/通知栏卡片连的就不是同一个端口。
    final controller = applyExternalControllerConfig(
      rawConfig,
      configured: realPatchConfig.externalController,
      forceLoopback: forceLoopback,
      sessionController: sessionExternalController,
      configuredSecret: realPatchConfig.secret,
    );
    // Keep the controller on its configured/session endpoint. `allow-lan`
    // controls proxy listeners and must not expose the management API.
    if (!forInjectionPicker && !previewOnly) {
      void persistController() {
        unawaited(_persistCoreEndpoint(controller.endpoint, controller.secret));
        unawaited(_persistSwitchCardPreferences());
      }

      if (deferControllerPreferences == null) {
        persistController();
      } else {
        deferControllerPreferences(persistController);
      }
      rawConfig['external-ui'] = await optionalResources.prepareDashboardPath();
    }
    rawConfig['external-ui-url'] =
        'https://github.com/Zephyruso/zashboard/releases/latest/download/dist.zip';
    rawConfig.remove('external-ui-name');
    if (rawConfig['interface-name'] == null) {
      rawConfig['interface-name'] = '';
    }
    rawConfig['tcp-concurrent'] = realPatchConfig.tcpConcurrent;
    rawConfig['unified-delay'] = realPatchConfig.unifiedDelay;
    rawConfig['ipv6'] = realPatchConfig.ipv6;
    rawConfig['log-level'] = realPatchConfig.logLevel.name;
    rawConfig['port'] = 0;
    rawConfig['socks-port'] = 0;
    rawConfig['keep-alive-interval'] = realPatchConfig.keepAliveInterval;
    rawConfig['mixed-port'] = realPatchConfig.mixedPort;
    rawConfig['port'] = realPatchConfig.port;
    rawConfig['socks-port'] = realPatchConfig.socksPort;
    rawConfig['redir-port'] = realPatchConfig.redirPort;
    rawConfig['tproxy-port'] = realPatchConfig.tproxyPort;
    rawConfig['find-process-mode'] = realPatchConfig.findProcessMode.name;
    rawConfig['allow-lan'] = realPatchConfig.allowLan;
    // item 6 (Bettbox 1.19.3) — LAN proxy credentials.
    //
    // Only emitted when there is something to authenticate: an absent key and an
    // empty array both mean "no credentials required" to mihomo, but leaving the
    // key out keeps the generated config identical to before for every user who
    // never touches this feature. `skip-auth-prefixes` rides along because it is
    // meaningless without credentials to skip.
    if (realPatchConfig.authentication.isNotEmpty) {
      rawConfig['authentication'] = realPatchConfig.authentication;
      rawConfig['skip-auth-prefixes'] = realPatchConfig.skipAuthPrefixes;
    }
    rawConfig['mode'] = realPatchConfig.mode.name;
    if (rawConfig['tun'] == null) {
      rawConfig['tun'] = <String, dynamic>{};
    }
    rawConfig['tun']['enable'] = realPatchConfig.tun.enable;
    rawConfig['tun']['device'] = realPatchConfig.tun.device;
    final dnsHijack = realPatchConfig.tun.dnsHijack;
    rawConfig['tun']['dns-hijack'] = dnsHijack.isEmpty
        ? const ['any:53']
        : dnsHijack;
    rawConfig['tun']['stack'] = realPatchConfig.tun.stack.name;
    rawConfig['tun']['route-address'] = realPatchConfig.tun.routeAddress;
    rawConfig['tun']['route-exclude-address'] =
        realPatchConfig.tun.routeExcludeAddress;
    rawConfig['tun']['auto-route'] = !system.isAndroid;
    rawConfig['tun']['auto-detect-interface'] = !system.isAndroid;
    rawConfig['tun']['auto-redirect'] = system.isLinux;
    rawConfig['tun']['strict-route'] = realPatchConfig.tun.strictRoute;
    rawConfig['tun']['endpoint-independent-nat'] =
        realPatchConfig.tun.endpointIndependentNat;
    rawConfig['tun']['disable-icmp-forwarding'] =
        realPatchConfig.tun.disableIcmpForwarding;
    rawConfig['tun']['mtu'] = realPatchConfig.tun.mtu;
    rawConfig['geodata-loader'] = realPatchConfig.geodataLoader.name;
    rawConfig['geodata-mode'] = false;
    if (rawConfig['sniffer']?['sniff'] != null) {
      for (final value in (rawConfig['sniffer']?['sniff'] as Map).values) {
        if (value['ports'] != null && value['ports'] is List) {
          value['ports'] =
              value['ports']?.map((item) => item.toString()).toList() ?? [];
        }
      }
    }
    if (rawConfig['profile'] == null) {
      rawConfig['profile'] = <String, dynamic>{};
    }
    if (rawConfig['proxy-providers'] != null) {
      final proxyProviders = rawConfig['proxy-providers'] as Map;
      for (final key in proxyProviders.keys) {
        final proxyProvider = proxyProviders[key];
        if (proxyProvider['type'] != 'http') {
          continue;
        }
        if (proxyProvider['url'] != null) {
          proxyProvider['path'] = await appPath.getProvidersFilePath(
            targetProfile.id,
            'proxies',
            proxyProvider['url'],
          );
        }
      }
    }

    if (!forInjectionPicker &&
        !previewOnly &&
        rawConfig['rule-providers'] != null) {
      final ruleProviders = rawConfig['rule-providers'] as Map;
      for (final key in ruleProviders.keys) {
        final ruleProvider = ruleProviders[key];
        if (ruleProvider['type'] != 'http') {
          continue;
        }
        if (ruleProvider['url'] != null) {
          ruleProvider['path'] = await awaitStartupRead(
            prepareRuleProviderCache(
              targetProfile.id,
              ruleProvider,
              userAgent: realPatchConfig.globalUa,
            ),
            cancellation,
          );
        }
      }
    }

    if (rawConfig['profile']['store-selected'] == null) {
      rawConfig['profile']['store-selected'] = true;
    }
    if (rawConfig['profile']['store-fake-ip'] == null) {
      rawConfig['profile']['store-fake-ip'] = true;
    }
    rawConfig['geox-url'] = realPatchConfig.geoXUrl.toJson();
    rawConfig['global-ua'] = subscriptionUserAgent(realPatchConfig.globalUa);
    if (rawConfig['hosts'] == null) {
      rawConfig['hosts'] = <String, dynamic>{};
    }
    for (final host in realPatchConfig.hosts.entries) {
      rawConfig['hosts'][host.key] = host.value.splitByMultipleSeparators;
    }

    rawConfig['hosts']['dns.msftncsi.com'] = [
      '131.107.255.255',
      'fd3e:4f5a:5b81::1',
    ];

    trace?.observe(
      ConfigStage.client,
      rawConfig,
      keys: const ['rule-providers', 'proxy-providers', 'proxy-groups'],
    );
    if (rawConfig['dns'] == null) {
      rawConfig['dns'] = <String, dynamic>{};
    }
    final isEnableDns = rawConfig['dns']['enable'] == true;
    overrideDns ??= globalState.config.overrideDns;
    if (overrideDns || !isEnableDns) {
      final originalDns = rawConfig['dns'] is Map
          ? (rawConfig['dns'] as Map).cast<String, dynamic>()
          : null;
      // A TUN still needs a DNS handler when the subscription omits DNS.
      // Keep that system-resolver mode separate from the user's DNS override.
      final dns = overrideDns
          ? realPatchConfig.dns
          : const Dns(
              enhancedMode: DnsMode.redirHost,
              nameserver: ['system'],
              defaultNameserver: ['system'],
              proxyServerNameserver: ['system'],
              nameserverPolicy: {},
              fakeIpFilter: [],
            );
      rawConfig['dns'] = dns.toCoreJson();
      applyDnsNodeOverride(
        rawConfig,
        originalDns: originalDns,
        keepSubscriptionPublicNodeResolvers: !overrideDns,
        preserveConfiguredResolvers:
            overrideDns && dns.configurationVersion >= 1,
      );
    }

    trace?.observe(
      overrideDns ? ConfigStage.user : ConfigStage.client,
      rawConfig,
      keys: const ['dns'],
    );
    if (system.isAndroid && rawConfig['dns']['listen'] != null) {
      final listen = rawConfig['dns']['listen'] as String;
      if (listen.endsWith(':53')) {
        rawConfig['dns']['listen'] = listen.replaceAll(':53', ':10053');
      }
      final noProviders =
          rawConfig['proxy-providers'] == null &&
          rawConfig['rule-providers'] == null;
      final proxyServerNameserver = rawConfig['dns']['proxy-server-nameserver'];
      final hasLocalProxyServerNameserver = switch (proxyServerNameserver) {
        List list => list.any((e) => e.toString().startsWith('127.0.0.1')),
        String str => str.startsWith('127.0.0.1'),
        _ => false,
      };
      if (noProviders &&
          hasLocalProxyServerNameserver &&
          listen.startsWith('0.0.0.0')) {
        rawConfig['dns']['listen'] =
            '127.0.0.1${listen.substring('0.0.0.0'.length)}';
      }
    }

    String? privateDnsHost;
    if (system.isAndroid && !forInjectionPicker) {
      final privateDnsServerName = await awaitStartupRead(
        utils.requireAndroidPrivateDnsServerName(),
        cancellation,
      );
      if (privateDnsServerName.isNotEmpty &&
          normalizeAndroidPrivateDnsHost(privateDnsServerName) == null) {
        throw const FormatException('Invalid Android Private DNS hostname');
      }
      privateDnsHost = privateDnsServerName;
    }

    if (rawConfig['ntp'] == null) {
      rawConfig['ntp'] = {};
    }
    final overrideNtp = globalState.config.overrideNtp;
    if (overrideNtp) {
      final ntp = realPatchConfig.ntp;
      rawConfig['ntp'] = ntp.toJson();
    }
    if (system.isAndroid) {
      rawConfig['ntp']['write-to-system'] = false;
    }
    if (rawConfig['sniffer'] == null) {
      rawConfig['sniffer'] = {};
    }
    final overrideSniffer = globalState.config.overrideSniffer;
    if (overrideSniffer) {
      final sniffer = realPatchConfig.sniffer;
      rawConfig['sniffer'] = sniffer.toJson();
    }
    final guiTunnels = realPatchConfig.tunnels;
    if (guiTunnels.isNotEmpty) {
      final existingTunnels = rawConfig['tunnels'] as List? ?? [];
      final allTunnels = [
        ...existingTunnels,
        ...guiTunnels.map((t) => t.toClashJson()),
      ];
      rawConfig['tunnels'] = allTunnels;
    }
    if (rawConfig['experimental'] == null) {
      rawConfig['experimental'] = {};
    }
    final overrideExperimental = globalState.config.overrideExperimental;
    if (overrideExperimental) {
      final experimental = realPatchConfig.experimental;
      rawConfig['experimental'] = experimental.toJson();
    }

    applyNodeExclusion(rawConfig, globalState.config.nodeExcludeFilter);
    final healthCheckTimeout = globalState.config.healthCheckTimeout;
    if (healthCheckTimeout != 5000 && rawConfig['proxy-groups'] is List) {
      for (final group
          in (rawConfig['proxy-groups'] as List).whereType<Map>()) {
        group['timeout'] ??= healthCheckTimeout;
      }
    }

    if (rawConfig['proxy-groups'] is List) {
      final proxyGroups = rawConfig['proxy-groups'] as List;
      for (final group in proxyGroups) {
        if (group is! Map) continue;
        final tolerance = group['tolerance'];
        if (tolerance != null) {
          if (tolerance is double) {
            group['tolerance'] = tolerance.toInt();
          } else if (tolerance is String) {
            group['tolerance'] = int.tryParse(tolerance) ?? tolerance;
          }
        }
      }
    }

    var rules = [];
    if (rawConfig['rules'] != null) {
      rules = rawConfig['rules'];
      rawConfig.remove('rules');
    } else if (rawConfig['rule'] != null) {
      rules = rawConfig['rule'];
      rawConfig.remove('rule');
    }

    final scriptActive =
        config.scriptProps.currentScript != null &&
        targetProfile.useScriptOverride;

    final overrideData = targetProfile.overrideData;
    if (overrideData.enable && !scriptActive) {
      if (overrideData.rule.type == OverrideRuleType.override) {
        rules = overrideData.runningRule;
      } else {
        rules = [...overrideData.runningRule, ...rules];
      }
    }

    if (overrideData.enable && !scriptActive) {
      trace?.observe(ConfigStage.user, {'rules': rules}, keys: const ['rules']);
    }
    // item 6 (Bettbox 1.19.3) — loopback protection. A packet inside the tunnel
    // aimed at one of our own listener ports would be routed back into the proxy
    // itself: no useful work, and a plausible way to spin. Reject it outright.
    if (config.vpnProps.loopbackProtection) {
      rules = [
        ...buildLoopbackRules(patchConfig, isAndroid: system.isAndroid),
        ...rules,
      ];
    }

    if (config.vpnProps.disableQuic) {
      // Resolve "follow system" / unset before the language check.
      final isRussian =
          (utils.getLocaleForString(config.appSetting.locale) ??
                  utils.getSystemLocale())
              .languageCode ==
          'ru';
      rules = [
        ...buildQuicDisableRules(
          excludeChina: config.vpnProps.excludeChina,
          isRussian: isRussian,
        ),
        ...rules,
      ];
    }

    if (rawConfig['proxy-groups'] == null && originalProxyGroups != null) {
      rawConfig['proxy-groups'] = originalProxyGroups;
    }

    final globalClientFingerprint = rawConfig['global-client-fingerprint'];
    if (rawConfig['proxies'] is List) {
      final proxiesList = rawConfig['proxies'] as List;
      for (final proxy in proxiesList) {
        if (proxy is! Map) continue;

        final type = proxy['type']?.toString().toLowerCase();
        final isTls = proxy['tls'] == true;

        bool supportClientFingerprint = false;
        if (type == 'trojan' || type == 'anytls') {
          supportClientFingerprint = true;
        } else if ((type == 'vmess' || type == 'vless') && isTls) {
          supportClientFingerprint = true;
        }

        if (supportClientFingerprint) {
          if (globalClientFingerprint != null &&
              proxy['client-fingerprint'] == null) {
            proxy['client-fingerprint'] = globalClientFingerprint;
          }
        }

        final realityOpts = proxy['reality-opts'];
        if (realityOpts is Map) {
          final shortId = realityOpts['short-id'];
          if (shortId is int) {
            realityOpts['short-id'] = shortId.toString();
          }
        }
      }
    }

    if (targetProfile.groupSwitches.isNotEmpty &&
        !scriptActive &&
        rawConfig['proxy-groups'] is List) {
      final disabledGroups = targetProfile.groupSwitches.entries
          .where((e) => !e.value)
          .map((e) => e.key)
          .toSet();
      if (disabledGroups.isNotEmpty) {
        final proxyGroups = rawConfig['proxy-groups'] as List;
        proxyGroups.removeWhere((g) {
          if (g is Map && g['name'] is String) {
            return disabledGroups.contains(g['name']);
          }
          return false;
        });
        // Removing a group is not enough: every other group that lists it in
        // `proxies` now points at something that no longer exists, and mihomo
        // rejects the whole file —
        //   proxy group[1]: 陆: '故障转移' not found
        // Drop those references too. A group emptied by this falls back to
        // DIRECT so it stays valid.
        for (final g in proxyGroups) {
          if (g is! Map) continue;
          final members = g['proxies'];
          if (members is! List) continue;
          members.removeWhere((m) => disabledGroups.contains(m));
          if (members.isEmpty) members.add('DIRECT');
        }
        for (int i = 0; i < rules.length; i++) {
          if (rules[i] is String) {
            final parsed = ParsedRule.parseString(rules[i] as String);
            if (parsed.ruleTarget != null &&
                disabledGroups.contains(parsed.ruleTarget)) {
              rules[i] = parsed.copyWith(ruleTarget: 'PASS').value;
            }
          }
        }
      }
    }

    rawConfig.remove('rule');
    rawConfig['rules'] = rules;

    trace?.observe(ConfigStage.client, rawConfig);
    // 多订阅聚合：先注入 provider，后面的链路/组生成才能看到聚合节点。
    // Post-merge script mode already injected and scripted the aggregate above;
    // doing it again here would duplicate nodes/groups.
    if (!postMergeScript) {
      aggregateProxies = await awaitStartupRead(
        _injectAggregateProviders(
          rawConfig,
          aggregate?.baseProfileId ?? targetProfile.id,
          labels: labels,
          forInjectionPicker: forInjectionPicker,
          previewOnly: previewOnly,
          onAggregateMergeReport: onAggregateMergeReport,
          onProviderReadStatus: onProviderReadStatus,
          settings: config,
          preferCachedProviderNodes: preferCachedProviderNodes,
          cancellation: cancellation,
        ),
        cancellation,
      );
    }

    if (!postMergeScript &&
        (aggregate != null || aggregateProxies.isNotEmpty)) {
      trace?.observe(ConfigStage.aggregate, rawConfig);
    }
    // Aggregate-level override runs after merge and after the optional
    // post-merge script, so it is the final say on rules.
    final aggregateOverride = aggregate == null && config.aggregates.isNotEmpty
        ? const OverrideData()
        : config.effectiveAggregateOverride;
    if (aggregateOverride.enable) {
      final currentRules = rawConfig['rules'] is List
          ? (rawConfig['rules'] as List).whereType<String>().toList()
          : <String>[];
      rawConfig['rules'] =
          aggregateOverride.rule.type == OverrideRuleType.override
          ? aggregateOverride.runningRule
          : [...aggregateOverride.runningRule, ...currentRules];
    }

    if (aggregateOverride.enable) {
      trace?.observe(ConfigStage.user, rawConfig, keys: const ['rules']);
    }
    // Repair older node imports before chain/WARP transforms consume the groups.
    if (ensureDefaultProxyTarget(rawConfig)) {
      commonPrint.log('config: restored missing default PROXY selector');
    }

    // The picker needs the subscription's final groups, before any generated
    // exits or provider bindings. A stale dialer must not block this preview.
    if (forInjectionPicker) {
      checkStartupCancellation(cancellation);
      return {
        for (final key in ['proxy-groups', 'proxies', 'proxy-providers'])
          if (rawConfig.containsKey(key)) key: rawConfig[key],
      };
    }

    // Apply chain proxy configuration if enabled (including WebRTC leak prevention rules)
    final chain = chainProxyManager.config;
    final warp = warpManager.config;
    final chainTwoHop =
        chain.hopMode == ChainHopMode.twoHop &&
        chain.hop2Node.trim().isNotEmpty;
    final chainThreeHop =
        chain.hopMode == ChainHopMode.threeHop &&
        chain.hop2Node.trim().isNotEmpty &&
        chain.hop3Node.trim().isNotEmpty;
    final chainHasLanding = chain.landingProxies.any(
      (landing) => landing.enable,
    );
    if (!previewOnly) {
      await awaitStartupRead(
        bindProviderRouteNodes(
          rawConfig,
          [
            if (chain.enable &&
                (chainTwoHop || chainThreeHop || chainHasLanding))
              ...[
                ...chain.effectiveFrontHops,
                if (chainTwoHop || chainThreeHop) chain.hop2Node,
                if (chainThreeHop) chain.hop3Node,
              ].where(
                (name) => !chain.landingProxies.any(
                  (landing) => landing.enable && landing.name == name,
                ),
              ),
            if (warp.enable &&
                warp.privateKey.trim().isNotEmpty &&
                warp.routingMode == WarpRoutingMode.warpOverProxy)
              warp.defaultDialerProxy,
          ],
          (definition) => awaitStartupRead(
            ClashCore.readProviderNodes(
              definition,
              preferCache: preferCachedProviderNodes,
            ),
            cancellation,
          ),
        ),
        cancellation,
      );
    }
    chainProxyManager.applyToClashConfig(
      rawConfig,
      profileId: profileId,
      injectionLabels: labels,
      extraProxyConfigs: aggregateProxies,
      selectedMap: targetProfile.selectedMap,
      policyAliases: policyAliases,
    );

    // Apply Cloudflare WARP on Proxy configuration if enabled (including Google anti-redirect & AI unlock rules)
    warpManager.applyToClashConfig(
      rawConfig,
      profileId: profileId,
      injectionLabels: labels,
      protectedRuleCount: chainProxyManager.config.webRtcProtectionRuleCount,
    );

    // 旧的两槽位链路（profile_chain_dialog）仍然保留，但它会把**所有**节点的
    // dialer-proxy 改成 preProxy。新链路系统已经写好了 dialer-proxy，这里再跑
    // 一遍会把结果整个覆盖掉——两套都开时，以新系统为准。
    if (!chainProxyManager.config.enable) {
      profileChainManager.applyToClashConfig(
        rawConfig,
        targetProfile.id,
        warp: warpManager.config,
        selectedMap: targetProfile.selectedMap,
        policyAliases: policyAliases,
      );
    }

    if (includeMesh && !previewOnly) {
      await awaitStartupRead(meshManager.init(), cancellation);
      await awaitStartupRead(
        applyMeshConfig(
          rawConfig,
          meshManager.nodes,
          targetProfile.id,
          (definition) => ClashCore.readProviderNodes(
            definition,
            preferCache: preferCachedProviderNodes,
          ),
        ),
        cancellation,
      );
    }

    trace?.observe(ConfigStage.client, rawConfig);
    if (system.isAndroid) {
      rawConfig['fluxora-android-private-dns'] = {
        'server-name': privateDnsHost ?? '',
        'dns': Map<String, dynamic>.from(rawConfig['dns'] as Map? ?? const {}),
        'rules': List<dynamic>.from(rawConfig['rules'] as List? ?? const []),
      };
      // Apply after scripts, DNS overrides, aggregation, Chain and WARP so
      // their resolver policies cannot silently bypass the system provider.
      applyAndroidPrivateDnsServer(rawConfig, privateDnsHost ?? '');
      applyPrivateDnsBypass(rawConfig, privateDnsHost);
      applyAndroidPrivateDnsRules(rawConfig, privateDnsHost);
      trace?.observe(
        ConfigStage.privateDns,
        rawConfig,
        keys: const ['dns', 'rules'],
      );
    } else {
      // Runtime Android metadata is app-owned, including when a generated
      // Android config was imported on a desktop.
      rawConfig.remove('fluxora-android-private-dns');
    }

    // Scripts may rename aggregate nodes (for example, adding a region flag).
    // Keep a best-effort selection mapping so the user does not have to pick the
    // same node again after a config apply.
    checkStartupCancellation(cancellation);
    final finalProxies = rawConfig['proxies'];
    final finalNames = finalProxies is List
        ? finalProxies
              .whereType<Map>()
              .map((proxy) => proxy['name'])
              .whereType<String>()
              .toList()
        : <String>[];
    final remappedSelection = remapAggregateNodeSelections(
      targetProfile.selectedMap,
      finalNames,
      allowLegacyUnprefixed:
          aggregate == null &&
          !(config.aggregates.isEmpty &&
              config.profiles.any(
                (p) => p.joinAggregate && p.id != targetProfile.id,
              )),
    );
    onSelectionRemapped?.call(remappedSelection);
    var selectionChanged = false;
    for (final entry in remappedSelection.entries) {
      if (targetProfile.selectedMap[entry.key] != entry.value) {
        selectionChanged = true;
        break;
      }
    }
    // A transactional editor owns the candidate, including its selection.
    // Return the remap in SetupParams and publish only after acknowledgement.
    if (selectionChanged &&
        deferControllerPreferences == null &&
        !previewOnly) {
      final remappedProfile = targetProfile.copyWith(
        selectedMap: remappedSelection,
      );
      if (isService) {
        // Quick-start parameters need this selection without a UI controller
        // or a stale whole-config write from the service isolate.
        this.config = this.config.copyWith(
          profiles: [
            for (final profile in this.config.profiles)
              if (profile.id == remappedProfile.id)
                remappedProfile
              else
                profile,
          ],
        );
      } else {
        Future.microtask(() {
          if (cancellation?.isCompleted != true &&
              globalState.config.currentProfileId == targetProfile.id) {
            globalState.appController.setProfile(remappedProfile);
          }
        });
      }
    }

    if (!previewOnly) {
      final summary = AggregateConfigSummary.fromConfig(rawConfig);
      lastAggregateConfigDiff = lastAggregateConfigSummary == null
          ? null
          : AggregateConfigDiff.between(lastAggregateConfigSummary!, summary);
      lastAggregateConfigSummary = summary;
    }

    if (!previewOnly) {
      await awaitStartupRead(
        optionalResources.prepareForConfig(rawConfig),
        cancellation,
      );
    }
    return rawConfig;
  }

  /// Merge evaluated member nodes into a derived configuration. Source
  /// subscriptions stay independent and aliases keep their node names unique.
  Future<Map<String, Map<String, dynamic>>> _injectAggregateProviders(
    Map<String, dynamic> rawConfig,
    String currentProfileId, {
    required Map<String, String> labels,
    bool applyMemberTransforms = true,
    bool forInjectionPicker = false,
    bool previewOnly = false,
    void Function(AggregateMergeReport report)? onAggregateMergeReport,
    void Function(ProviderReadStatus status)? onProviderReadStatus,
    Config? settings,
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
  }) async {
    final config = settings ?? this.config;
    final activeAggregate = config.currentAggregate;
    if (activeAggregate == null && config.aggregates.isNotEmpty) {
      return const {};
    }
    final memberIds = activeAggregate == null
        ? config.profiles.where((p) => p.joinAggregate).map((p) => p.id).toSet()
        : activeAggregate.memberIds.toSet();
    final others = config.profiles
        .where(
          (p) =>
              p.id != currentProfileId &&
              memberIds.contains(p.id) &&
              config.aggregateForProfile(p.id) == null,
        )
        .toList();
    final customNodeMode =
        config.effectiveAggregateMode == AggregateMode.custom &&
        config.effectiveMergeNodes;
    if (others.isEmpty && activeAggregate == null) return const {};

    final nodePool = config.effectiveAggregateMode == AggregateMode.nodePool;
    final baseGroups = [
      for (final group in rawConfig['proxy-groups'] as List? ?? const [])
        if (group is Map) Map<String, dynamic>.from(group),
    ];
    final expanded = await awaitStartupRead(
      materializeProviderNodes(
        rawConfig,
        (definition) => _readProfileProviderNodes(
          definition,
          currentProfileId,
          preferCache: preferCachedProviderNodes,
          previewOnly: previewOnly,
          onProviderReadStatus: onProviderReadStatus,
        ),
        flattenGroups: true,
      ),
      cancellation,
    );
    if (!identical(expanded, rawConfig)) {
      rawConfig
        ..clear()
        ..addAll(expanded);
    }

    final providerProxies = <String, Map<String, dynamic>>{};
    final originalNodeNames = <String, String>{};
    final aggregateNodeNames = <String>[];
    final memberGroups = <Map<String, dynamic>>[];
    final mergeMembers = <AggregateMemberConfig>[];
    final usedAliases = <String>{};
    final healthCheckUrl = config.appSetting.testUrl.trim().isNotEmpty
        ? config.appSetting.testUrl.trim()
        : 'https://www.gstatic.com/generate_204';
    final baseProxies = rawConfig['proxies'];
    final baseProxyNames = baseProxies is List
        ? baseProxies
              .whereType<Map>()
              .map((node) => node['name'])
              .whereType<String>()
              .toList()
        : <String>[];
    for (final profile in others) {
      checkStartupCancellation(cancellation);
      final path = await appPath.getProfilePath(profile.id);
      if (!await File(path).exists()) {
        // 还没下载过就跳过：注入一个指向空文件的 provider 会让内核直接报错。
        onProviderReadStatus?.call(ProviderReadStatus.missing);
        commonPrint.log('aggregate: skip ${profile.id}, no cached config');
        continue;
      }

      final stat = await File(path).stat();
      final cacheKey = [
        profile.id,
        stat.modified.millisecondsSinceEpoch,
        stat.size,
        applyMemberTransforms,
        config.effectiveApplyNodeOverrides,
        NodeOverrideStore.instance.revision,
        profile.overrideData.hashCode,
      ].join('|');
      Map<String, dynamic> evaluated;
      final cached = _aggregateMemberCache[cacheKey];
      if (cached != null) {
        evaluated = previewOnly
            ? jsonDecode(jsonEncode(cached)) as Map<String, dynamic>
            : Map<String, dynamic>.from(cached);
      } else {
        evaluated = await awaitStartupRead(
          getProfileConfig(
            profile.id,
            applyNodeOverrides: config.effectiveApplyNodeOverrides,
          ),
          cancellation,
        );
        final hasProviderSource =
            evaluated['proxy-providers'] is Map &&
            (evaluated['proxy-providers'] as Map).isNotEmpty;
        if (applyMemberTransforms) {
          _applyAggregateMemberOverride(evaluated, profile);
        }
        if (_aggregateMemberCache.length > 16 && !previewOnly) {
          _aggregateMemberCache.clear();
        }
        if (!hasProviderSource && !previewOnly) {
          _aggregateMemberCache[cacheKey] = evaluated;
        }
      }
      final hasProviders =
          evaluated['proxy-providers'] is Map &&
          (evaluated['proxy-providers'] as Map).isNotEmpty;
      if (nodePool || hasProviders) {
        // Provider 内容可独立更新，不能随订阅文件永久命中成员缓存。
        if (hasProviders && !previewOnly) {
          _aggregateMemberCache.remove(cacheKey);
        }
        evaluated = await awaitStartupRead(
          materializeProviderNodes(
            evaluated,
            (definition) => _readProfileProviderNodes(
              definition,
              profile.id,
              preferCache: preferCachedProviderNodes,
              previewOnly: previewOnly,
              onProviderReadStatus: onProviderReadStatus,
            ),
            flattenGroups: true,
          ),
          cancellation,
        );
        if (config.effectiveApplyNodeOverrides) {
          NodeOverrideStore.instance.apply(profile.id, evaluated);
        }
      }
      final nodes = evaluated['proxies'];
      if (nodes is! List || nodes.isEmpty) {
        commonPrint.log(
          'aggregate: skip ${profile.id}, no nodes after evaluate',
        );
        continue;
      }

      final dialerGroups = nodePool
          ? aggregateDialerGroups(evaluated)
          : <Map>[];
      final dialerGroupNames = {
        for (final group in dialerGroups) group['name'],
      };
      var alias = uniqueAggregateAlias(
        profile.aggregateAlias.isNotEmpty
            ? profile.aggregateAlias
            : (profile.label ?? profile.id),
        usedAliases,
      );
      final usedNames = {
        ...baseProxyNames,
        ...providerProxies.keys,
        for (final group in baseGroups) group['name'],
        for (final member in mergeMembers)
          for (final group
              in member.config['proxy-groups'] as List? ?? const [])
            if (group is Map) '[${member.alias}] ${group['name']}',
      };
      while ([
        ...nodes.whereType<Map>(),
        ...dialerGroups,
      ].any((node) => usedNames.contains('[$alias] ${node['name']}'))) {
        alias = uniqueAggregateAlias(alias, usedAliases);
      }
      final memberNodeNames = {
        for (final node in nodes)
          if (node is Map && node['name'] is String) node['name'] as String,
      };
      final prefixedNodes = <Map<String, dynamic>>[];
      final prefixedNames = <String>[];
      final seenNodeNames = <String>{};
      for (final node in nodes) {
        if (node is! Map || node['name'] == null) continue;
        final name = node['name'] as String;
        if (!seenNodeNames.add(name)) {
          commonPrint.log(
            'aggregate: drop duplicate node "$name" from ${profile.id}',
          );
          continue;
        }
        final prefixed = '[$alias] $name';
        final copy = Map<String, dynamic>.from(node);
        copy['name'] = prefixed;
        final dialer = copy['dialer-proxy'];
        if (dialer is String &&
            (memberNodeNames.contains(dialer) ||
                dialerGroupNames.contains(dialer))) {
          copy['dialer-proxy'] = '[$alias] $dialer';
        }
        prefixedNodes.add(copy);
        prefixedNames.add(prefixed);
        providerProxies[prefixed] = copy;
        originalNodeNames[prefixed] = name;
      }
      if (prefixedNodes.isEmpty) {
        commonPrint.log('aggregate: skip ${profile.id}, no named nodes');
        continue;
      }

      final existingProxies = rawConfig['proxies'];
      rawConfig['proxies'] = [
        if (existingProxies is List) ...existingProxies,
        ...prefixedNodes,
      ];
      aggregateNodeNames.addAll(prefixedNames);

      if (!customNodeMode && !nodePool) {
        final groupName = appLocalizations.aggregateMemberGroup(alias);
        labels['$memberSelectorPrefix${profile.id}'] = groupName;
        memberGroups.add(<String, dynamic>{
          'name': groupName,
          'type': 'select',
          'proxies': prefixedNames,
        });
        memberGroups.add(<String, dynamic>{
          'name': appLocalizations.aggregateMemberAuto(alias),
          'type': 'url-test',
          'url': healthCheckUrl,
          'interval': 300,
          'proxies': prefixedNames,
        });
      }
      mergeMembers.add(
        AggregateMemberConfig(
          profile: nodePool ? profile.copyWith(groupSwitches: {}) : profile,
          config: nodePool
              ? {...evaluated, 'proxy-groups': dialerGroups}
              : evaluated,
          alias: alias,
        ),
      );
    }
    if (aggregateNodeNames.isEmpty) return const {};

    if (nodePool) {
      extendAggregateNodePool(
        rawConfig,
        baseNodeNames: baseProxyNames.toSet(),
        memberNodes: providerProxies,
        originalNames: originalNodeNames,
        baseGroups: baseGroups,
      );
      await mergeAggregateMembers(
        rawConfig,
        mergeMembers,
        resolveRuleProviderPath: previewOnly
            ? (_, provider) async => provider['path'] as String?
            : _resolveAggregateRuleProviderPath,
        mergeRules: false,
        mergeRuleProviders: false,
      );
      return providerProxies;
    }

    final existingGroups = rawConfig['proxy-groups'];
    if (existingGroups is! List) return providerProxies;
    final groups = [
      for (final group in existingGroups)
        if (group is Map) Map<String, dynamic>.from(group) else group,
    ];
    rawConfig['proxy-groups'] = groups;
    groups.addAll(memberGroups);
    final aggregateGroup = appLocalizations.aggregateGroupNodes;
    labels[aggregateSelectorKey] = aggregateGroup;
    final aggregateAutoGroup = appLocalizations.aggregateGroupAuto;
    final aggregateGroupProxies = customNodeMode
        ? <String>{...baseProxyNames, ...aggregateNodeNames}.toList()
        : aggregateNodeNames;
    groups.add(<String, dynamic>{
      'name': aggregateGroup,
      'type': 'select',
      'proxies': aggregateGroupProxies,
    });
    if (!customNodeMode) {
      groups.add(<String, dynamic>{
        'name': aggregateAutoGroup,
        'type': 'url-test',
        'url': healthCheckUrl,
        'interval': 300,
        'proxies': aggregateNodeNames,
      });
    }

    // 挂进主选择组，否则用户得先去代理页手动找这个组。
    // 约定第一个 select 组就是主选择组；没有 select 时退到第一个有 proxies
    // 的组，避免聚合组完全不出现在主视图里。
    var mounted = false;
    for (final group in groups) {
      if (group is! Map) continue;
      if (group['type'] != 'select') continue;
      if (group['name'] == aggregateGroup) continue;
      final proxies = group['proxies'];
      if (proxies is! List) continue;
      if (!proxies.contains(aggregateGroup)) {
        group['proxies'] = [aggregateGroup, ...proxies];
      }
      mounted = true;
      break;
    }
    if (!mounted) {
      for (final group in groups) {
        if (group is! Map || group['name'] == aggregateGroup) continue;
        final proxies = group['proxies'];
        if (proxies is! List) continue;
        if (!proxies.contains(aggregateGroup)) {
          group['proxies'] = [aggregateGroup, ...proxies];
        }
        mounted = true;
        break;
      }
      if (!mounted) {
        commonPrint.log(
          'aggregate: no group available to mount "$aggregateGroup"',
        );
      }
    }
    if (config.effectiveAggregateMode == AggregateMode.custom) {
      final report = await mergeAggregateMembers(
        rawConfig,
        mergeMembers,
        resolveRuleProviderPath: forInjectionPicker || previewOnly
            ? (_, provider) async => provider['path'] as String?
            : _resolveAggregateRuleProviderPath,
        mergeGroups: config.effectiveMergeGroups,
        mergeRules: config.effectiveMergeRules,
        mergeRuleProviders: config.effectiveMergeRuleProviders,
        log: commonPrint.log,
      );
      if (!forInjectionPicker && !previewOnly) {
        lastAggregateMergeReport = report;
      }
      onAggregateMergeReport?.call(report);
    }
    return providerProxies;
  }

  /// Applies a member's rule override before its config is merged. The base
  /// profile already does this in `patchRawConfig`; aggregate members used to
  /// skip it entirely.
  void _applyAggregateMemberOverride(
    Map<String, dynamic> config,
    Profile profile,
  ) {
    final overrideData = profile.overrideData;
    if (!overrideData.enable) return;
    final current = config['rules'] is List
        ? (config['rules'] as List).whereType<String>().toList()
        : <String>[];
    final next = overrideData.rule.type == OverrideRuleType.override
        ? overrideData.runningRule
        : [...overrideData.runningRule, ...current];
    config['rules'] = next;
  }

  Future<String?> _resolveAggregateRuleProviderPath(
    String profileId,
    Map<String, dynamic> provider,
  ) async {
    final type = provider['type'];
    if (type == 'http' && provider['url'] is String) {
      return prepareRuleProviderCache(
        profileId,
        provider,
        userAgent: config.patchClashConfig.globalUa,
      );
    }
    if (type != 'file') return null;
    final rawPath = provider['path'];
    if (rawPath is! String || rawPath.isEmpty) return null;
    if (p.isAbsolute(rawPath)) {
      return await File(rawPath).exists() ? rawPath : null;
    }
    final profilesPath = await appPath.profilesPath;
    final dataPath = (await appPath.dataDir.future).path;
    for (final candidate in [
      p.join(profilesPath, rawPath),
      p.join(dataPath, rawPath),
    ]) {
      if (await File(candidate).exists()) return candidate;
    }
    return null;
  }

  Future<void> _persistSwitchCardPreferences() async {
    try {
      final prefs = await Preferences().sharedPreferencesCompleter.future;
      // 卡片默认停在用户当前用的分组上，而不是每次都从第一个组开始。
      final group = config.currentProfile?.currentGroupName;
      if (group != null && group.isNotEmpty) {
        await prefs?.setString('core_group', group);
      }
      // 卡片测速要用和 App 相同的目标地址，否则同一节点两边数字对不上。
      await prefs?.setInt(
        'core_test_timeout',
        max(config.healthCheckTimeout, delayTestTimeout.inMilliseconds),
      );
      final testUrl = config.appSetting.testUrl;
      if (testUrl.isNotEmpty) {
        await prefs?.setString('core_test_url', testUrl);
      }
    } catch (e) {
      commonPrint.log('persist switch card preferences failed: $e');
    }
  }

  Future<void> _persistCoreEndpoint(String? endpoint, String? secret) async {
    try {
      final prefs = await Preferences().sharedPreferencesCompleter.future;
      if (endpoint != null && endpoint.isNotEmpty) {
        await prefs?.setString('core_endpoint', endpoint);
      }
      await prefs?.setString('core_secret', secret ?? '');
    } catch (e) {
      commonPrint.log('persist core endpoint failed: $e');
    }
  }

  /// Rule targets follow script output; editable subscription rules stay intact.
  Future<ClashConfigSnippet> getProfileRuleSnippet(
    String profileId, {
    List<Group>? appliedGroups,
  }) async {
    final raw = await getProfileConfig(profileId);
    final original = ClashConfigSnippet.fromJson(raw);
    if (appliedGroups != null && appliedGroups.isNotEmpty) {
      return original.copyWith(
        proxyGroups: [
          for (final group in appliedGroups)
            ProxyGroup(name: group.name, type: group.type),
        ],
      );
    }
    final evaluated = await handleEvaluate(
      raw,
      profile: config.profiles.getProfile(profileId),
      preferCachedProviderNodes: true,
    );
    return ClashConfigSnippet.fromJson(evaluated).copyWith(rule: original.rule);
  }

  Future<Map<String, dynamic>> getProfileConfig(
    String profileId, {
    bool applyNodeOverrides = true,
    ConfigTrace? trace,
  }) async {
    final aggregate = config.aggregateForProfile(profileId);
    if (aggregate != null) {
      final baseId = aggregate.baseProfileId;
      if (baseId == null ||
          config.profiles.getProfile(baseId) == null ||
          config.aggregateForProfile(baseId) != null) {
        throw StateError(
          'Aggregate "${aggregate.name}" has no source subscription',
        );
      }
      final raw = await getProfileConfig(
        baseId,
        applyNodeOverrides: applyNodeOverrides,
        trace: trace,
      );
      if (applyNodeOverrides) {
        NodeOverrideStore.instance.apply(profileId, raw);
        trace?.observe(
          ConfigStage.user,
          raw,
          keys: const ['proxy-groups', 'proxy-providers'],
        );
      }
      return raw;
    }
    final profile = config.profiles.getProfile(profileId);
    final ageSecretKey = profile?.ageSecretKey;
    final configMap = await switch (clashLibHandler != null) {
      true => clashLibHandler!.getConfig(profileId, ageSecretKey: ageSecretKey),
      false => clashCore.getConfig(profileId, ageSecretKey: ageSecretKey),
    };
    configMap['rules'] = configMap['rule'];
    configMap.remove('rule');
    trace?.observe(ConfigStage.subscription, configMap);
    // 本地覆盖在离开这个函数之前叠加：`patchRawConfig` 直接消费它的结果，
    // 所以内核、链路生成、详情面板看到的是同一份「用户改过」的配置。
    if (applyNodeOverrides) {
      await NodeOverrideStore.instance.ensureLoaded();
      NodeOverrideStore.instance.apply(profileId, configMap);
      trace?.observe(
        ConfigStage.user,
        configMap,
        keys: const ['proxy-groups', 'proxy-providers'],
      );
    }
    return configMap;
  }

  Future<List<Map<String, dynamic>>> _readProfileProviderNodes(
    Map definition,
    String? profileId, {
    required bool preferCache,
    bool previewOnly = false,
    void Function(ProviderReadStatus status)? onProviderReadStatus,
  }) async {
    final sourceId =
        config.aggregateForProfile(profileId)?.baseProfileId ?? profileId;
    final timer = preferCache ? (Stopwatch()..start()) : null;
    try {
      if (previewOnly && definition['type'] == 'http') {
        if (sourceId == null || definition['url'] is! String) {
          onProviderReadStatus?.call(ProviderReadStatus.missing);
          return const [];
        }
        final path = await appPath.getProvidersFilePath(
          sourceId,
          'proxies',
          definition['url'] as String,
        );
        if (!await File(path).exists()) {
          onProviderReadStatus?.call(ProviderReadStatus.missing);
          return const [];
        }
        final cached = Map<String, dynamic>.from(definition)
          ..['type'] = 'file'
          ..['path'] = path;
        final nodes = await ClashCore.readProviderNodes(cached);
        onProviderReadStatus?.call(
          nodes.isEmpty ? ProviderReadStatus.empty : ProviderReadStatus.loaded,
        );
        return nodes;
      }
      final nodes = await ClashCore.readProfileProviderNodes(
        definition,
        sourceId,
        preferCache: preferCache,
      );
      if (timer != null) {
        commonPrint.log(
          '[ProviderSnapshot] type=${definition['type']} '
          'status=ready nodes=${nodes.length} '
          'elapsed_ms=${timer.elapsedMilliseconds}',
        );
      }
      onProviderReadStatus?.call(
        nodes.isEmpty ? ProviderReadStatus.empty : ProviderReadStatus.loaded,
      );
      return nodes;
    } catch (error) {
      onProviderReadStatus?.call(providerReadStatusForError(error));
      if (timer != null) {
        commonPrint.log(
          '[ProviderSnapshot] type=${definition['type']} status=failed '
          'elapsed_ms=${timer.elapsedMilliseconds}',
        );
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> handleEvaluate(
    Map<String, dynamic> config, {
    Profile? profile,
    Script? script,
    bool applyProviderNodeOverrides = true,
    bool rethrowScriptErrors = false,
    bool preferCachedProviderNodes = false,
    Completer<void>? cancellation,
    bool previewOnly = false,
    void Function(ProviderReadStatus status)? onProviderReadStatus,
  }) async {
    final currentScript =
        script ?? globalState.config.scriptProps.currentScript;
    if (currentScript == null || profile?.useScriptOverride == false) {
      return config;
    }
    return _scriptEvaluateLock.synchronized(() async {
      checkStartupCancellation(cancellation);
      config['proxy-providers'] ??= <String, dynamic>{};

      try {
        final content = await awaitStartupRead(
          currentScript.readContent(),
          cancellation,
        );
        if (content.trim().isEmpty) {
          throw StateError(
            'Script "${currentScript.label}" has no saved content',
          );
        }
        return await evaluateProviderScript(
          config,
          (input) {
            checkStartupCancellation(cancellation);
            // Keep the script lock until the runtime finishes, even if the
            // caller cancels; a second invocation cannot overlap this one.
            return JavaScriptRuntimeManager.evaluateScript(
              content,
              input,
              customOptions: currentScript.customOptions,
            );
          },
          (definition) => awaitStartupRead(
            _readProfileProviderNodes(
              definition,
              profile?.id ?? this.config.currentProfileId,
              preferCache: preferCachedProviderNodes,
              previewOnly: previewOnly,
              onProviderReadStatus: onProviderReadStatus,
            ),
            cancellation,
          ),
          applyNodeOverrides: (input) {
            if (profile != null && applyProviderNodeOverrides) {
              final baseId = this.config
                  .aggregateForProfile(profile.id)
                  ?.baseProfileId;
              if (baseId != null) {
                NodeOverrideStore.instance.apply(baseId, input);
              }
              NodeOverrideStore.instance.apply(profile.id, input);
            }
          },
        );
      } on StartupCancelled {
        rethrow;
      } catch (e) {
        checkStartupCancellation(cancellation);
        final message = e is StateError ? e.message : e;
        commonPrint.log('Script execution failed: ${e.runtimeType}');
        globalState.showNotifier(
          '${appLocalizations.profileParseErrorDesc}: $message',
        );
        if (rethrowScriptErrors) rethrow;
        return config;
      }
    });
  }
}

class DashboardRefreshManager {
  Timer? _timer;
  bool _isRunning = false;
  bool _checkingActive = false;
  int _counter = 0;
  int _tickToken = 0;

  final tick1s = ValueNotifier<int>(0);
  final tick2s = ValueNotifier<int>(0);
  final tick5s = ValueNotifier<int>(0);
  final ValueListenable<int> paused = ValueNotifier<int>(0);

  bool get isRunning => _isRunning;

  Future<bool> _isActive() async {
    if (system.isDesktop) {
      final isPinned = globalState.config.windowProps.isPinned;
      if (isPinned || quickControlWindow.active) return true;
      final visible = await window?.isVisible;
      if (visible == false) {
        return false;
      }
      final minimized = await window?.isMinimized ?? false;
      if (minimized) {
        return false;
      }
      return true;
    }

    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null && lifecycleState != AppLifecycleState.resumed) {
      return false;
    }
    return true;
  }

  Future<void> _tryTick(int token) async {
    if (_checkingActive || globalState.isExiting) return;
    _checkingActive = true;
    try {
      if (!await _isActive() || token != _tickToken || globalState.isExiting) {
        return;
      }
      _counter++;
      tick1s.value++;
      if (_counter % 2 == 0) {
        tick2s.value++;
      }
      if (_counter % 5 == 0) {
        tick5s.value++;
      }
    } catch (error) {
      commonPrint.log('Dashboard visibility check failed: $error');
    } finally {
      _checkingActive = false;
    }
  }

  void start() {
    if (_isRunning || globalState.isExiting) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tryTick(_tickToken);
    });
  }

  void stop() {
    if (!_isRunning) return;
    _tickToken++;
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }
}

final dashboardRefreshManager = DashboardRefreshManager();

final globalState = GlobalState();

class DetectionState {
  static DetectionState? _instance;
  static const _ipPrivacyKey = 'network_detection_hide_ip';
  static const _foregroundCacheDuration = Duration(minutes: 5);
  bool? _preIsStart;
  int _requestId = 0;
  int _ipPrivacyRevision = 0;
  CancelToken? _cancelToken;
  bool _isIpMasked = false;
  IpInfo? _rawIpInfo;
  IpInfo? _ipv4;
  IpInfo? _ipv6;
  final _observedIpTypes = <InternetAddressType>{};
  DateTime? _lastManualRefresh;
  Future<void> _ipPrivacySave = Future<void>.value();
  EnvironmentTicket? _environmentTicket;

  final state = ValueNotifier<NetworkDetectionState>(
    const NetworkDetectionState(isLoading: false, ipInfo: null),
  );

  DetectionState._internal() {
    unawaited(_restoreIpPrivacy());
  }

  Future<void> _restoreIpPrivacy() async {
    final revision = _ipPrivacyRevision;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (revision != _ipPrivacyRevision) return;
    _isIpMasked = prefs?.getBool(_ipPrivacyKey) ?? false;
    _publish();
  }

  factory DetectionState() => _instance ??= DetectionState._internal();

  bool get isIpMasked => _isIpMasked;
  int get requestRevision => _requestId;
  IpInfo? get rawIpInfo => _ipv6 ?? _rawIpInfo;

  IpInfo? _maskIpInfo(IpInfo? info) => info == null
      ? null
      : _isIpMasked
      ? info.copyWith(ip: '*** *** *** ***')
      : info;

  void _publish() {
    state.value = state.value.copyWith(
      ipInfo: _maskIpInfo(rawIpInfo),
      ipv4: _maskIpInfo(_ipv4),
      ipv6: _maskIpInfo(_ipv6),
      isIpMasked: _isIpMasked,
    );
  }

  void toggleIpPrivacy() {
    _isIpMasked = !_isIpMasked;
    final revision = ++_ipPrivacyRevision;
    final masked = _isIpMasked;
    _ipPrivacySave = _ipPrivacySave.then((_) async {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      if (revision == _ipPrivacyRevision) {
        await prefs?.setBool(_ipPrivacyKey, masked);
      }
    });
    _publish();
  }

  void _cancelPending() {
    debouncer.cancel(FunctionTag.checkIp);
    ++_requestId;
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  /// Invalidate before debouncing so a late result cannot describe a new route.
  void invalidate({bool clearPrevious = false}) {
    _cancelPending();
    if (clearPrevious) {
      _rawIpInfo = null;
      _ipv4 = null;
      _ipv6 = null;
    }
    final previous = state.value;
    state.value = previous.copyWith(
      isLoading: false,
      isStale: true,
      ipInfo: clearPrevious ? null : previous.ipInfo,
      ipv4: clearPrevious ? null : previous.ipv4,
      ipv6: clearPrevious ? null : previous.ipv6,
      checkedAt: clearPrevious ? null : previous.checkedAt,
      errorMessage: clearPrevious ? null : previous.errorMessage,
    );
  }

  bool get _hasRecentResult {
    final snapshot = state.value;
    final checkedAt = snapshot.checkedAt;
    if (snapshot.ipInfo == null || checkedAt == null) return false;
    final age = DateTime.now().difference(checkedAt);
    return !age.isNegative && age < _foregroundCacheDuration;
  }

  /// Backgrounding cancels work, but does not itself change the network route.
  void pause() {
    _cancelPending();
    state.value = state.value.copyWith(
      isLoading: false,
      isStale: state.value.isStale || !_hasRecentResult,
    );
  }

  void cancel() => invalidate();

  void manualRefresh() {
    final now = DateTime.now();
    if (state.value.isLoading ||
        (_lastManualRefresh != null &&
            now.difference(_lastManualRefresh!) < const Duration(seconds: 1))) {
      return;
    }
    _lastManualRefresh = now;
    startCheck(immediate: true, showLoading: true);
  }

  void _onIpProgress(int requestId, IpInfo info) {
    if (requestId != _requestId) return;
    final type = InternetAddress.tryParse(info.ip)?.type;
    if (type == null) return;
    _observedIpTypes.add(type);
    if (info.timezone?.contains('/') == true ||
        info.timezone == 'UTC' ||
        info.timezone == 'Etc/UTC') {
      ensureConnectionTimeZones();
    }
    final primaryHost = Uri.tryParse(
      globalState.config.appSetting.networkDetectionUrl,
    )?.host;
    final previous = type == InternetAddressType.IPv6 ? _ipv6 : _ipv4;
    if (previous != null &&
        primaryHost != null &&
        previous.source == primaryHost &&
        info.source != primaryHost) {
      info = previous.withCountryCodeFrom(info);
    }
    if (type == InternetAddressType.IPv6) {
      _ipv6 = info;
      networkEnvironment.observe(
        EnvironmentField.ipv6,
        EnvironmentValue.success,
        source: EnvironmentSource.detection,
        origin: _environmentTicket,
      );
    } else {
      _ipv4 = info;
      networkEnvironment.observe(
        EnvironmentField.ipv4,
        EnvironmentValue.success,
        source: EnvironmentSource.detection,
        origin: _environmentTicket,
      );
    }
    _rawIpInfo = info;
    state.value = state.value.copyWith(
      isLoading: false,
      isStale: false,
      checkedAt: info.observedAt ?? DateTime.now(),
      errorMessage: null,
    );
    _publish();
  }

  Future<void> switchToDomesticIp() async {
    if (state.value.isLoading) return;
    final requestId = _begin(domestic: true);
    final res = await request.checkIpDomestic(
      cancelToken: _cancelToken,
      direct: state.value.isDirect,
      onObservation: (info) => _onIpProgress(requestId, info),
    );
    if (requestId == _requestId) _handleResponse(res, requestId);
  }

  int _begin({required bool domestic}) {
    invalidate();
    _environmentTicket = networkEnvironment.ticket;
    _cancelToken = CancelToken();
    _rawIpInfo = null;
    _ipv4 = null;
    _ipv6 = null;
    _observedIpTypes.clear();
    state.value = state.value.copyWith(
      isLoading: true,
      isStale: state.value.ipInfo != null,
      errorMessage: null,
      isDomestic: domestic,
      isDirect:
          globalState.appState.runTime == null ||
          globalState.config.patchClashConfig.mode == Mode.direct ||
          (globalState.hasAppController &&
              globalState.appController.desktopLocalProxyOnly),
    );
    return _requestId;
  }

  void startCheck({
    bool immediate = false,
    bool showLoading = false,
    bool clearPrevious = false,
  }) {
    invalidate(clearPrevious: clearPrevious);
    if (!globalState.appState.isInit) return;
    if (globalState.backgroundMode.value || globalState.isExiting) return;
    if (showLoading || clearPrevious || state.value.ipInfo == null) {
      state.value = state.value.copyWith(isLoading: true, errorMessage: null);
    }
    final generation = _requestId;
    debouncer.call(
      FunctionTag.checkIp,
      () {
        if (generation == _requestId) _checkIp();
      },
      duration: immediate ? Duration.zero : const Duration(milliseconds: 1000),
    );
  }

  void tryStartCheck() {
    if (!state.value.isLoading && (state.value.isStale || !_hasRecentResult)) {
      startCheck();
    }
  }

  void _handleResponse(Result<IpInfo?> res, int requestId) {
    if (res.data != null && _rawIpInfo == null) {
      _onIpProgress(requestId, res.data!);
    }
    for (final type in [InternetAddressType.IPv4, InternetAddressType.IPv6]) {
      if (_observedIpTypes.contains(type)) continue;
      networkEnvironment.observe(
        type == InternetAddressType.IPv6
            ? EnvironmentField.ipv6
            : EnvironmentField.ipv4,
        EnvironmentValue.unknown,
        source: EnvironmentSource.detection,
        origin: _environmentTicket,
      );
    }
    networkEnvironment.observe(
      EnvironmentField.connection,
      res.data == null ? EnvironmentValue.failure : EnvironmentValue.success,
      source: EnvironmentSource.detection,
      origin: _environmentTicket,
    );
    state.value = state.value.copyWith(
      isLoading: false,
      isStale: _rawIpInfo == null,
      errorMessage: _rawIpInfo == null ? _ipFailureMessage() : null,
    );
  }

  String _ipFailureMessage() => switch (request.lastIpFailureReason) {
    IpFailureReason.timeout => appLocalizations.ipCheckTimeout,
    IpFailureReason.coreNotReady => appLocalizations.ipCheckCoreNotReady,
    null => appLocalizations.tryManualRefresh,
  };

  Future<void> _checkIp() async {
    final appState = globalState.appState;
    if (!appState.isInit ||
        globalState.backgroundMode.value ||
        globalState.isExiting) {
      invalidate();
      return;
    }
    final isStart = appState.runTime != null;
    if (!isStart &&
        _rawIpInfo != null &&
        !state.value.isStale &&
        !state.value.isLoading &&
        _preIsStart == isStart) {
      return;
    }
    _preIsStart = isStart;
    final requestId = _begin(domestic: !isStart);
    const timeout = Duration(seconds: 12);
    final res = isStart
        ? await request.checkIp(
            cancelToken: _cancelToken,
            timeout: timeout,
            direct: state.value.isDirect,
            onObservation: (info) => _onIpProgress(requestId, info),
          )
        : await request.checkIpDomestic(
            cancelToken: _cancelToken,
            timeout: timeout,
            direct: state.value.isDirect,
            onObservation: (info) => _onIpProgress(requestId, info),
          );
    if (requestId != _requestId) return;
    _handleResponse(res, requestId);
    // The existing bounded source retries already cover transient failures.
    // A failed lookup stays visible until a runtime event or a manual retry.
  }
}

final detectionState = DetectionState();

class MediaUnlockStateNotifier {
  static MediaUnlockStateNotifier? _instance;
  final MediaUnlockChecker _checker;
  int _requestId = 0;
  final _pendingPlatforms = <MediaPlatform>{};
  Future<void>? _checkFuture;
  Timer? _nodeChangeTimer;
  static const _nodeChangeDelay = Duration(milliseconds: 800);

  final state = ValueNotifier<MediaUnlockState>(const MediaUnlockState());

  MediaUnlockStateNotifier._internal() : _checker = MediaUnlockChecker();

  @visibleForTesting
  MediaUnlockStateNotifier.withChecker(this._checker);

  factory MediaUnlockStateNotifier() {
    _instance ??= MediaUnlockStateNotifier._internal();
    return _instance!;
  }

  List<MediaPlatform> get pinnedPlatforms {
    final pinned = globalState.config.appSetting.pinnedMediaPlatforms;
    return (pinned.isNotEmpty ? pinned : defaultPinnedMediaPlatforms)
        .take(4)
        .toList();
  }

  Future<void> checkSingle(MediaPlatform platform) =>
      checkPlatforms([platform], force: true);

  Future<void> checkPlatforms(
    List<MediaPlatform> platforms, {
    bool force = false,
    bool isFullCheck = false,
  }) {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning && !force) return Future<void>.value();

    final targetPlatforms = platforms
        .where((p) => !state.value.testingPlatforms.contains(p))
        .toSet();
    if (targetPlatforms.isEmpty) return _checkFuture ?? Future<void>.value();

    _nodeChangeTimer?.cancel();
    _pendingPlatforms.addAll(targetPlatforms);
    final pendingTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
      ..addAll(targetPlatforms);
    state.value = state.value.copyWith(
      isLoading: isFullCheck || state.value.isLoading,
      testingPlatforms: pendingTesting,
    );
    // All entry points share one bounded checker. New work joins its queue;
    // starting a second batch would cancel the first batch's HTTP requests.
    return _checkFuture ??= _drainChecks(_requestId);
  }

  Future<void> _drainChecks(int requestId) async {
    try {
      while (requestId == _requestId && _pendingPlatforms.isNotEmpty) {
        final targets = _pendingPlatforms.toList();
        _pendingPlatforms.clear();
        await _checkBatch(targets, requestId);
      }
    } finally {
      if (requestId == _requestId) {
        _checkFuture = null;
        state.value = state.value.copyWith(isLoading: false);
      }
    }
  }

  Future<void> _checkBatch(
    List<MediaPlatform> targetPlatforms,
    int requestId,
  ) async {
    Timer? throttleTimer;
    final bufferResults = <MediaPlatform, MediaUnlockResult>{};
    final completedResults = <MediaPlatform, MediaUnlockResult>{};
    var accepting = true;

    void flushUpdates() {
      throttleTimer?.cancel();
      throttleTimer = null;
      if (requestId != _requestId || bufferResults.isEmpty) return;
      final updates = Map<MediaPlatform, MediaUnlockResult>.from(bufferResults);
      bufferResults.clear();
      final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
        state.value.results,
      )..addAll(updates);
      final nextTesting = Set<MediaPlatform>.from(state.value.testingPlatforms)
        ..removeWhere(
          (p) => updates.containsKey(p) && !_pendingPlatforms.contains(p),
        );
      state.value = state.value.copyWith(
        results: nextResults,
        testingPlatforms: nextTesting,
      );
    }

    try {
      final results = await _checker
          .checkAll(
            platforms: targetPlatforms,
            onProgress: (res) {
              if (!accepting || requestId != _requestId) return;
              completedResults[res.platform] = res;
              bufferResults[res.platform] = res;
              throttleTimer ??= Timer(
                const Duration(milliseconds: 100),
                flushUpdates,
              );
            },
          )
          .timeout(
            Duration(seconds: (targetPlatforms.length / 8).ceil() * 8 + 5),
            onTimeout: () {
              if (requestId == _requestId) _checker.cancel();
              return completedResults;
            },
          );
      completedResults.addAll(results);
    } catch (_) {
      // Keep this batch's completed probes, never an earlier success for an
      // unfinished probe. The missing entries become failures below.
    } finally {
      accepting = false;
      throttleTimer?.cancel();
    }
    if (requestId != _requestId) return;
    final nextResults = Map<MediaPlatform, MediaUnlockResult>.from(
      state.value.results,
    );
    for (final platform in targetPlatforms) {
      nextResults[platform] =
          completedResults[platform] ??
          MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          );
    }
    state.value = state.value.copyWith(
      results: nextResults,
      testingPlatforms: Set<MediaPlatform>.from(state.value.testingPlatforms)
        ..removeWhere(
          (p) => targetPlatforms.contains(p) && !_pendingPlatforms.contains(p),
        ),
      lastChecked: DateTime.now(),
    );
  }

  void checkPinned({bool force = false, List<MediaPlatform>? platforms}) {
    checkPlatforms(platforms ?? pinnedPlatforms, force: force);
  }

  void checkAll({bool force = false, List<MediaPlatform>? platforms}) {
    final targets = platforms ?? MediaPlatform.values;
    final isFull = targets.length >= MediaPlatform.values.length;
    checkPlatforms(targets, force: force, isFullCheck: isFull);
  }

  void invalidate() {
    _requestId++;
    _checker.cancel();
    _nodeChangeTimer?.cancel();
    _pendingPlatforms.clear();
    _checkFuture = null;
    state.value = const MediaUnlockState();
  }

  void startCheckOnNodeChange() {
    invalidate();
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning) return;
    if (!globalState.hasMediaUnlockWidget) return;
    if (!globalState.config.appSetting.mediaUnlockRefreshOnNodeChange) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    _nodeChangeTimer = Timer(_nodeChangeDelay, () {
      checkPinned();
    });
  }

  void tryStartCheck() {
    final isRunning = globalState.appState.runTime != null;
    if (!isRunning) return;
    if (!globalState.hasMediaUnlockWidget) return;
    if (state.value.isLoading || state.value.testingPlatforms.isNotEmpty) {
      return;
    }
    final needsInitialCheck = pinnedPlatforms.any(
      (p) => !state.value.results.containsKey(p),
    );
    if (!needsInitialCheck) return;
    checkPinned();
  }
}

final mediaUnlockState = MediaUnlockStateNotifier();

List<String> buildQuicDisableRules({
  required bool excludeChina,
  required bool isRussian,
}) => [
  if (excludeChina && !isRussian)
    'AND,((NETWORK,UDP),(DST-PORT,443),(NOT,((OR,((GEOSITE,geolocation-cn),(GEOIP,CN,no-resolve)))))),REJECT'
  else
    'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT',
];

/// item 6 (Bettbox 1.19.3) — the rules that make up loopback protection.
///
/// A packet inside the tunnel aimed at one of our own listener ports would be
/// routed back into the proxy itself: no useful work, and a plausible way to
/// spin. Both address families are covered because a v6 misroute loops just as
/// well as a v4 one.
///
/// The Android extra blocks the DoT port against TEST-NET-2, which is where the
/// platform's private-DNS probe lands.
///
/// Pure and top-level so the rule text can be asserted directly — the call site
/// sits in the middle of a large async config patch and is not reachable from a
/// unit test.
List<String> buildLoopbackRules(
  ClashConfig patchConfig, {
  required bool isAndroid,
}) {
  final listenPorts = patchConfig.listenPorts;
  return [
    if (listenPorts.isNotEmpty) ...[
      'AND,((DST-PORT,$listenPorts),(IP-CIDR,127.0.0.0/8,no-resolve)),REJECT',
      'AND,((DST-PORT,$listenPorts),(IP-CIDR6,::1/128,no-resolve)),REJECT',
    ],
    if (isAndroid)
      'AND,((DST-PORT,853),(IP-CIDR,198.51.100.0/30,no-resolve)),REJECT',
  ];
}
