import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/common/native_localizations.dart';
import 'package:fluxora/common/startup_timing.dart';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/external_control.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/manager/hotkey_manager.dart';
import 'package:fluxora/manager/manager.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controller.dart';
import 'pages/pages.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/views/quick_control.dart';
import 'package:fluxora/widgets/fluxora/fluxora_launch_reveal.dart';
import 'package:flutter/services.dart';

List<NetworkAccess> networkAccessFromConnectivityResults(
  List<ConnectivityResult> results,
) => [
  for (final result in results)
    switch (result) {
      ConnectivityResult.wifi => NetworkAccess.wifi,
      ConnectivityResult.mobile => NetworkAccess.mobile,
      ConnectivityResult.ethernet => NetworkAccess.ethernet,
      ConnectivityResult.vpn => NetworkAccess.vpn,
      ConnectivityResult.bluetooth => NetworkAccess.bluetooth,
      ConnectivityResult.satellite => NetworkAccess.other,
      ConnectivityResult.none => NetworkAccess.none,
      ConnectivityResult.other => NetworkAccess.other,
    },
];

@visibleForTesting
EnvironmentValue environmentValueFromAppLifecycle(AppLifecycleState? state) =>
    switch (state) {
      AppLifecycleState.resumed => EnvironmentValue.foreground,
      AppLifecycleState.inactive => EnvironmentValue.inactive,
      AppLifecycleState.paused => EnvironmentValue.background,
      AppLifecycleState.hidden => EnvironmentValue.hidden,
      AppLifecycleState.detached => EnvironmentValue.detached,
      null => EnvironmentValue.unknown,
    };

/// P2.6-D: error boundary for fire-and-forget background tasks.
///
/// `unawaited(...)` only silences the "discarded future" signal — it does **not**
/// stop an async failure from becoming an *unhandled* async error. A `Timer`
/// callback has no `await` boundary above it, so a failure there surfaces as a
/// raw zone error instead of a diagnosable log line.
///
/// This keeps the task fire-and-forget (the caller is never awaited, so startup
/// and the timer loop are not blocked) while making a failure observable. The
/// error is **not** swallowed: it is handed to [onError] when provided, and
/// logged otherwise.
Future<void> runDetachedTask(
  Future<void> Function() task, {
  String label = 'detached task',
  void Function(Object error, StackTrace stackTrace)? onError,
}) async {
  try {
    await task();
  } catch (error, stackTrace) {
    if (onError != null) {
      onError(error, stackTrace);
      return;
    }
    commonPrint.log('[$label] failed: $error\n$stackTrace');
  }
}

/// Finish only the transient Android host, leaving the VPN session intact.
Future<void> _closeCardOnlyMode() async {
  // The native host clears card mode after it is hidden. Clearing it here
  // would flash the main app through the transparent Activity before finish.
  try {
    final closed = await const MethodChannel(
      'vpn',
    ).invokeMethod<bool>('closeCardActivity');
    if (closed == false) globalState.cardOnlyMode.value = false;
  } catch (_) {
    // 通道不可用（例如桌面端）时退回默认行为。
    SystemNavigator.pop();
  }
}

class _LocaleIntegrationSync extends StatefulWidget {
  const _LocaleIntegrationSync({required this.child, required this.onChanged});
  final Widget child;
  final VoidCallback onChanged;

  @override
  State<_LocaleIntegrationSync> createState() => _LocaleIntegrationSyncState();
}

class _LocaleIntegrationSyncState extends State<_LocaleIntegrationSync> {
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_locale == locale) return;
    _locale = locale;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _locale == locale) widget.onChanged();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application>
    with WidgetsBindingObserver {
  Timer? _autoUpdateGroupTaskTimer;
  Timer? _autoUpdateProfilesTaskTimer;
  Future<void> _localeSync = Future<void>.value();

  final _pageTransitionsTheme = const PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    },
  );

  ColorScheme _getAppColorScheme({
    required Brightness brightness,
    int? primaryColor,
  }) {
    return ref.watch(genColorSchemeProvider(brightness));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _observeLifecycle(WidgetsBinding.instance.lifecycleState);
    globalState.backgroundMode.addListener(_syncAutoUpdateTasks);
    _syncAutoUpdateTasks();
    globalState.appController = AppController(context, ref);
    ref.listenManual(appSettingProvider.select((s) => s.locale), (_, locale) {
      // Serialize native requests: rapid language changes must finish in order.
      _localeSync = _localeSync.then(
        (_) => runDetachedTask(() async {
          await app.setAppLocale(locale);
          if (mounted) setState(() {});
        }, label: 'native locale sync'),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initApp());
    });
  }

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  Future<void> _initApp() async {
    if (!mounted) return;
    final currentContext = globalState.navigatorKey.currentContext;
    if (currentContext != null && currentContext != context) {
      // P2.6-D: re-target the single controller at the mounted navigator context
      // instead of constructing a second `AppController`.
      //
      // The second construction used to replace the instance created in
      // `initState` and orphan it. That is not merely a wasted allocation: every
      // per-instance guard (`_coreLifecycleLock`, `_coreGeneration`, the
      // in-flight `_isUpdatingGroups` / `_updatingProfileIds` state) is per
      // object, so the single-flight and stale-result guarantees were silently
      // split across two controllers for the rest of the session.
      globalState.appController.rebindContext(currentContext);
    }
    // A failed initial attempt can later be retried from the connection card.
    // Finish app integrations exactly once after either attempt succeeds.
    ref.listenManual(initProvider, (previous, ready) {
      if (ready && previous != true) {
        unawaited(runDetachedTask(_onInitialized, label: 'app integrations'));
      }
    });
    try {
      await globalState.appController.init();
    } catch (error) {
      commonPrint.log(
        'Application initialization failed: ${redactDiagnosticText(error.formatError)}',
      );
    }
  }

  Future<void> _onInitialized() async {
    if (!mounted) return;
    if (system.isAndroid && mounted) {
      unawaited(
        runDetachedTask(
          Vpn().consumePendingNotificationAction,
          label: 'notification action',
        ),
      );
    }
    try {
      await ExternalControl.start();
    } catch (e) {
      commonPrint.log('ExternalControl start failed: $e');
    }
    if (!mounted) return;
    globalState.appController.initLink();
    if (system.isAndroid) {
      app.initShortcuts();
    }
    Future.delayed(const Duration(seconds: 3), () {
      globalState.warmupCommonDialog();
    });
  }

  @override
  Future<bool> didPopRoute() async {
    if (!globalState.cardOnlyMode.value) return false;
    final navigator = mobileQuickControlNavigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator!.pop();
    } else {
      await _closeCardOnlyMode();
    }
    return true;
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final selected = ref.read(appSettingProvider).locale;
    if (selected == null || selected == systemLocaleValue) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _observeLifecycle(state);
    _syncAutoUpdateTasks();
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshConnectivitySnapshot());
      globalState.appController.refreshSystemProxyStatus();
      // A notification button can bring the app back from the background; the
      // request is stored natively and only Dart can act on it.
      unawaited(
        runDetachedTask(
          Vpn().consumePendingNotificationAction,
          label: 'notification action',
        ),
      );
      unawaited(globalState.appController.consumePendingAutoDelayTest());
      if (system.isAndroid &&
          globalState.config.appSetting.enableHighRefreshRate) {
        _restoreHighRefreshRate();
      }
      // A wallpaper / system-theme change happens while we are in the
      // background; this is the only moment we can notice it.
      unawaited(_refreshDynamicPalette());
    }
  }

  Future<void> _refreshConnectivitySnapshot() async {
    final ticket = networkEnvironment.ticket;
    try {
      final results = await Connectivity().checkConnectivity();
      if (!mounted || !networkEnvironment.accepts(ticket)) return;
      networkEnvironment.observeAccess(
        networkAccessFromConnectivityResults(results),
      );
    } catch (_) {
      // A platform readback is optional and must not affect resume behavior.
    }
  }

  void _observeLifecycle(AppLifecycleState? state) {
    networkEnvironment.observe(
      EnvironmentField.lifecycle,
      environmentValueFromAppLifecycle(state),
      source: EnvironmentSource.client,
    );
  }

  void _syncAutoUpdateTasks() {
    final shouldRun = _isForeground && !globalState.backgroundMode.value;
    if (!shouldRun) {
      _autoUpdateGroupTaskTimer?.cancel();
      _autoUpdateGroupTaskTimer = null;
      if (!system.isDesktop) {
        _autoUpdateProfilesTaskTimer?.cancel();
        _autoUpdateProfilesTaskTimer = null;
      }
      return;
    }
    if (_autoUpdateGroupTaskTimer == null) {
      _autoUpdateGroupTask();
    }
    if (_autoUpdateProfilesTaskTimer == null) {
      _autoUpdateProfilesTask();
    }
  }

  Future<void> _restoreHighRefreshRate() async {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (e) {
      commonPrint.log('Failed to restore high refresh rate: $e');
    }
  }

  void _autoUpdateGroupTask() {
    _autoUpdateGroupTaskTimer = Timer.periodic(const Duration(seconds: 60), (
      _,
    ) {
      globalState.appController.refreshSystemProxyStatus();
      globalState.appController.updateGroupsDebounce();
    });
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer.periodic(
      const Duration(hours: 24),
      // P2.6-D: fire-and-forget by design (the 24h tick must not be blocked),
      // but routed through an explicit boundary: a `Timer` callback has no
      // `await` above it, so a bare `unawaited(...)` let a failure escape as an
      // unhandled async error.
      (_) => unawaited(
        runDetachedTask(
          globalState.appController.autoUpdateProfiles,
          label: 'profile auto-update',
        ),
      ),
    );
  }

  Widget _buildPlatformState(Widget child) {
    if (system.isDesktop) {
      return WindowManager(
        child: TrayManager(
          child: HotKeyManager(
            child: ProxyManager(child: SmartAutoStopManager(child: child)),
          ),
        ),
      );
    }
    return AndroidManager(
      child: TileManager(child: SmartAutoStopManager(child: child)),
    );
  }

  Widget _buildState(Widget child) {
    return AppStateManager(
      child: ClashManager(
        child: ConnectivityManager(
          onConnectivityChanged: (results) async {
            if (system.isMacOS || system.isLinux) {
              // Wait for DHCP and the default route to settle before moving the
              // managed DNS from the previous network to the new one.
              await Future.delayed(const Duration(seconds: 1));
              if (!mounted) return;
              final dnsState = ref.read(autoSetSystemDnsStateProvider);
              final restore = !(dnsState.a && dnsState.b);
              if (system.isMacOS) {
                await macOS?.updateDns(restore);
              } else {
                await linuxSystemDns?.updateDns(restore);
              }
            }
            globalState.appController.updateLocalIp();
            if (globalState.isStart) {
              globalState.appController.refreshConnectionCheck();
            } else {
              globalState.appController.addCheckIpNumDebounce();
            }
            // item 6 (Bettbox 1.19.5 alignment) — a network change invalidates
            // every DNS answer cached against the previous network, so flush the
            // core cache. Kept last: when the core is idle the underlying invoke
            // only resolves on its 30 s timeout (`common/future.dart:13`), and
            // the local-IP refresh above must not wait on that.
            if (globalState.isStart) await clashCore.flushDnsCache();
          },
          child: child,
        ),
      ),
    );
  }

  Widget _buildPlatformApp(Widget child) {
    if (system.isDesktop) {
      return WindowHeaderContainer(child: child);
    }
    return VpnManager(child: child);
  }

  Widget _buildApp(Widget child) {
    return MessageManager(child: ThemeManager(child: child));
  }

  /// Re-reads the platform palette and pushes it into
  /// [dynamicPaletteProvider].
  ///
  /// `globalState.corePalette` is filled once by `init()`, so a wallpaper change
  /// used to require a full restart. Changing the wallpaper means leaving the
  /// app, so refreshing on `resumed` covers the real flow.
  ///
  /// Deliberately not `DynamicColorBuilder`: that widget only catches
  /// `PlatformException`, while an unregistered channel throws
  /// `MissingPluginException` — an unhandled async error in tests and on any
  /// platform that does not ship the plugin.
  Future<void> _refreshDynamicPalette() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (!mounted) return;
      globalState.corePalette = palette;
      ref
          .read(dynamicPaletteProvider.notifier)
          .update(
            palette?.toColorScheme(brightness: Brightness.light),
            palette?.toColorScheme(brightness: Brightness.dark),
          );
    } catch (e) {
      commonPrint.log('Failed to refresh the dynamic palette: $e');
    }
  }

  @override
  Widget build(context) {
    return _buildPlatformState(
      _buildState(
        Consumer(
          builder: (_, ref, child) {
            final locale = ref.watch(
              appSettingProvider.select((state) => state.locale),
            );
            // Native icon preferences must not restart the app's theme transition.
            ref.watch(
              themeSettingProvider.select(
                (props) => (
                  props.primaryColor,
                  props.themeMode,
                  props.schemeVariant,
                  props.colorSource,
                  props.pureBlack,
                  props.textScale,
                  props.surfaceStyle,
                  props.motionStyle,
                  props.glassIntensity,
                  props.glassClarity,
                  props.motionIntensity,
                  props.useHarmonyFont,
                  props.launchAnimation,
                  props.backgroundImage,
                  props.backgroundBlur,
                  props.backgroundShade,
                  props.backgroundCardOpacity,
                ),
              ),
            );
            final themeProps = ref.read(themeSettingProvider);
            final fontFamily = themeProps.useHarmonyFont
                ? 'HarmonyOS_Sans'
                : null;
            final lightColorScheme = _getAppColorScheme(
              brightness: Brightness.light,
              primaryColor: themeProps.primaryColor,
            );
            final darkColorScheme = _getAppColorScheme(
              brightness: Brightness.dark,
              primaryColor: themeProps.primaryColor,
            ).toPureBlack(themeProps.pureBlack);

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              // MaterialApp 自己会画一层背景色，卡片模式的透明 Material 只是
              // 盖在它上面 —— 不把它也设透明，卡片周围永远是纯黑。
              // 正常模式下每个页面都有自己的 Scaffold 背景，这层看不到。
              color: Colors.transparent,
              navigatorKey: globalState.navigatorKey,
              localizationsDelegates: const [
                FluxoraLocalizationDelegate(),
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              builder: (localizedContext, child) {
                return MobileQuickControlHost(
                  onClose: _closeCardOnlyMode,
                  child: _LocaleIntegrationSync(
                    onChanged: () {
                      unawaited(
                        runDetachedTask(
                          () => syncNativeMenuLabels(appLocalizations),
                          label: 'native menu locale',
                        ),
                      );
                      // These providers cache presentation strings above the
                      // MaterialApp. Refresh only after its delegate is loaded.
                      ref.invalidate(navigationItemsStateProvider);
                      if (system.isDesktop && ref.read(initProvider)) {
                        globalState.appController.updateTray();
                      }
                    },
                    child: ValueListenableBuilder<bool>(
                      valueListenable: globalState.animationEnabled,
                      builder: (_, enabled, _) {
                        return TickerMode(
                          enabled: enabled,
                          // 这里已经在 MaterialApp 之下，`Theme.of` 拿到的是
                          // 解析后的主题；单色通知图标的着色由 Android 管理。
                          child: _NotificationIconSync(
                            child: QuickControlWindowHost(
                              child: _buildApp(
                                AppSidebarContainer(
                                  child: _buildPlatformApp(child!),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              scrollBehavior: BaseScrollBehavior(),
              title: appName,
              locale: materialLocale(
                utils.getLocaleForString(locale) ?? utils.getSystemLocale(),
              ),
              supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
              themeMode: themeProps.themeMode,
              theme: fluxoraMaterialTheme(
                ThemeData(
                  useMaterial3: true,
                  pageTransitionsTheme: _pageTransitionsTheme,
                  colorScheme: lightColorScheme,
                  fontFamily: fontFamily,
                  // Fluxora typography (D4.2 §9): 6 levels, 3 weights. The token
                  // styles leave `fontFamily` null, so they inherit the
                  // `fontFamily` above (HarmonyOS_Sans or the platform default).
                  textTheme: FluxoraTypography.textTheme(),
                  floatingActionButtonTheme:
                      const FloatingActionButtonThemeData(
                        shape: RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.fabAll,
                        ),
                        elevation: FluxoraElevation.raised,
                        hoverElevation: FluxoraElevation.menu,
                      ),
                  dialogTheme: DialogThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FluxoraRadius.dialog),
                    ),
                    elevation: FluxoraElevation.modal,
                    // One scrim role for every modal surface (Phase 04.4). This is
                    // the value the framework already used by default, so dialogs
                    // do not change — it is now explicit and shared with the side
                    // sheet, which used to dim the page half as much.
                    barrierColor: FluxoraColors.scrim,
                  ),
                  // Raw cards and shared cards use the same surface geometry.
                  cardTheme: const CardThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.cardAll,
                    ),
                  ),
                  bottomSheetTheme: const BottomSheetThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(FluxoraRadius.sheet),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    modalBarrierColor: FluxoraColors.scrim,
                  ),
                  popupMenuTheme: const PopupMenuThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.menuAll,
                    ),
                    elevation: FluxoraElevation.menu,
                  ),
                  menuTheme: const MenuThemeData(
                    style: MenuStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.menuAll,
                        ),
                      ),
                    ),
                  ),
                  menuButtonTheme: const MenuButtonThemeData(
                    style: ButtonStyle(
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.listItemAll,
                        ),
                      ),
                    ),
                  ),
                  listTileTheme: const ListTileThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.listItemAll,
                    ),
                  ),
                  dividerTheme: DividerThemeData(
                    color: _getAppColorScheme(
                      brightness: Brightness.light,
                      primaryColor: themeProps.primaryColor,
                    ).outline.withValues(alpha: 0.75),
                    thickness: 1,
                    space: 1,
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    // 表单里字段多，默认高度会把弹窗撑得很长；紧凑一点。
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    labelStyle: const TextStyle(fontSize: 12),
                    hintStyle: const TextStyle(fontSize: 12),
                    border: const OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        // A field edge is a necessary component boundary (WCAG
                        // 1.4.11, 3:1). The Lines roles are 1.4–1.8:1 here, and at
                        // 45–75 % alpha the border was 1.1–1.3:1 — invisible.
                        color: fluxoraFieldBorder(
                          _getAppColorScheme(
                            brightness: Brightness.light,
                            primaryColor: themeProps.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.light,
                          primaryColor: themeProps.primaryColor,
                        ).primary,
                        width: 2,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: lightColorScheme.outlineVariant,
                      ),
                    ),
                    // Keep the field outline stable when validation changes.
                    errorBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.light,
                          primaryColor: themeProps.primaryColor,
                        ).error,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.light,
                          primaryColor: themeProps.primaryColor,
                        ).error,
                        width: 2,
                      ),
                    ),
                  ),
                  chipTheme: ChipThemeData(
                    shape: const StadiumBorder(),
                    side: BorderSide(
                      color: _getAppColorScheme(
                        brightness: Brightness.light,
                        primaryColor: themeProps.primaryColor,
                      ).outline.withValues(alpha: 0.75),
                    ),
                  ),
                  tooltipTheme: TooltipThemeData(
                    decoration: BoxDecoration(
                      color: lightColorScheme.inverseSurface,
                      borderRadius: FluxoraRadius.tooltipAll,
                    ),
                    textStyle: TextStyle(
                      color: lightColorScheme.onInverseSurface,
                      fontSize: 12,
                    ),
                  ),
                ),
                themeProps.surfaceStyle,
                motionStyle: themeProps.motionStyle,
                glassIntensity: themeProps.glassIntensity,
                glassClarity: themeProps.glassClarity,
                motionIntensity: themeProps.motionIntensity,
                backgroundImage: themeProps.backgroundImage ?? '',
                backgroundBlur: themeProps.backgroundBlur,
                backgroundShade: themeProps.backgroundShade,
                backgroundCardOpacity: themeProps.backgroundCardOpacity,
              ),
              darkTheme: fluxoraMaterialTheme(
                ThemeData(
                  useMaterial3: true,
                  pageTransitionsTheme: _pageTransitionsTheme,
                  colorScheme: darkColorScheme,
                  fontFamily: fontFamily,
                  // Same Fluxora typography scale as the light theme.
                  textTheme: FluxoraTypography.textTheme(),
                  floatingActionButtonTheme:
                      const FloatingActionButtonThemeData(
                        shape: RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.fabAll,
                        ),
                        elevation: FluxoraElevation.raised,
                        hoverElevation: FluxoraElevation.menu,
                      ),
                  dialogTheme: DialogThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FluxoraRadius.dialog),
                    ),
                    elevation: FluxoraElevation.modal,
                    // One scrim role for every modal surface (Phase 04.4). This is
                    // the value the framework already used by default, so dialogs
                    // do not change — it is now explicit and shared with the side
                    // sheet, which used to dim the page half as much.
                    barrierColor: FluxoraColors.scrim,
                  ),
                  // Raw cards and shared cards use the same surface geometry.
                  cardTheme: const CardThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.cardAll,
                    ),
                  ),
                  bottomSheetTheme: const BottomSheetThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(FluxoraRadius.sheet),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    modalBarrierColor: FluxoraColors.scrim,
                  ),
                  popupMenuTheme: const PopupMenuThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.menuAll,
                    ),
                    elevation: FluxoraElevation.menu,
                  ),
                  menuTheme: const MenuThemeData(
                    style: MenuStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.menuAll,
                        ),
                      ),
                    ),
                  ),
                  menuButtonTheme: const MenuButtonThemeData(
                    style: ButtonStyle(
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: FluxoraRadius.listItemAll,
                        ),
                      ),
                    ),
                  ),
                  listTileTheme: const ListTileThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: FluxoraRadius.listItemAll,
                    ),
                  ),
                  dividerTheme: DividerThemeData(
                    color:
                        _getAppColorScheme(
                              brightness: Brightness.dark,
                              primaryColor: themeProps.primaryColor,
                            )
                            .toPureBlack(themeProps.pureBlack)
                            .outlineVariant
                            .withValues(alpha: 0.45),
                    thickness: 1,
                    space: 1,
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    // 表单里字段多，默认高度会把弹窗撑得很长；紧凑一点。
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    labelStyle: const TextStyle(fontSize: 12),
                    hintStyle: const TextStyle(fontSize: 12),
                    border: const OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: fluxoraFieldBorder(
                          _getAppColorScheme(
                            brightness: Brightness.dark,
                            primaryColor: themeProps.primaryColor,
                          ).toPureBlack(themeProps.pureBlack),
                        ),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.dark,
                          primaryColor: themeProps.primaryColor,
                        ).toPureBlack(themeProps.pureBlack).primary,
                        width: 2,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: darkColorScheme.outlineVariant,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.dark,
                          primaryColor: themeProps.primaryColor,
                        ).toPureBlack(themeProps.pureBlack).error,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: FluxoraRadius.fieldAll,
                      borderSide: BorderSide(
                        color: _getAppColorScheme(
                          brightness: Brightness.dark,
                          primaryColor: themeProps.primaryColor,
                        ).toPureBlack(themeProps.pureBlack).error,
                        width: 2,
                      ),
                    ),
                  ),
                  chipTheme: ChipThemeData(
                    shape: const StadiumBorder(),
                    side: BorderSide(
                      color:
                          _getAppColorScheme(
                                brightness: Brightness.dark,
                                primaryColor: themeProps.primaryColor,
                              )
                              .toPureBlack(themeProps.pureBlack)
                              .outlineVariant
                              .withValues(alpha: 0.45),
                    ),
                  ),
                  tooltipTheme: TooltipThemeData(
                    decoration: BoxDecoration(
                      color: darkColorScheme.inverseSurface,
                      borderRadius: FluxoraRadius.tooltipAll,
                    ),
                    textStyle: TextStyle(
                      color: darkColorScheme.onInverseSurface,
                      fontSize: 12,
                    ),
                  ),
                ),
                themeProps.surfaceStyle,
                motionStyle: themeProps.motionStyle,
                glassIntensity: themeProps.glassIntensity,
                glassClarity: themeProps.glassClarity,
                motionIntensity: themeProps.motionIntensity,
                backgroundImage: themeProps.backgroundImage ?? '',
                backgroundBlur: themeProps.backgroundBlur,
                backgroundShade: themeProps.backgroundShade,
                backgroundCardOpacity: themeProps.backgroundCardOpacity,
              ),
              home: FluxoraLaunchReveal(
                enabled: themeProps.launchAnimation,
                onRevealed: () =>
                    StartupTiming.launchOverlayRemoved(log: commonPrint.log),
                child: child!,
              ),
            );
          },
          child: const HomePage(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    globalState.backgroundMode.removeListener(_syncAutoUpdateTasks);
    WidgetsBinding.instance.removeObserver(this);
    linkManager.destroy();
    _autoUpdateGroupTaskTimer?.cancel();
    _autoUpdateProfilesTaskTimer?.cancel();
    globalState.appController.dispose();
    ExternalControl.stop();
    if (!system.isAndroid && !globalState.isExiting) {
      unawaited(globalState.appController.handleExit());
    }
    super.dispose();
  }
}

/// 把解析后的主题亮度同步给原生层（仅 Android）。
///
/// 保留原生外观兼容接口；通知始终使用单色 F，不附加彩色大图标。
class _NotificationIconSync extends StatefulWidget {
  const _NotificationIconSync({required this.child});

  final Widget child;

  @override
  State<_NotificationIconSync> createState() => _NotificationIconSyncState();
}

class _NotificationIconSyncState extends State<_NotificationIconSync> {
  bool? _lastIsDark;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!system.isAndroid) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_lastIsDark == isDark) return;
    _lastIsDark = isDark;
    app.setNotificationDarkIcon(isDark);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
