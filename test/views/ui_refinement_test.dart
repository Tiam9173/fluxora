import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:code_forge/code_forge.dart' show RustLib, CodeForge;
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:flutter_svg/svg.dart' show SvgPicture;
import 'package:intl/intl.dart';
// Test-only platform fakes, matching the existing AppPath isolation tests.
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:fluxora/views/views.dart'
    show RequestsConnectionsView, LogsView, ResourcesView, ScriptsView;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/brand_icons.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/app_manager.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/home.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:fluxora/views/theme.dart';
import 'package:fluxora/views/app_icons.dart';
import 'package:fluxora/views/about.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:fluxora/views/config/config.dart';
import 'package:fluxora/views/dashboard/widgets/memory_info.dart';
import 'package:fluxora/views/dashboard/widgets/intranet_ip.dart';
import 'package:fluxora/views/dashboard/widgets/network_speed.dart';
import 'package:fluxora/views/dashboard/widgets/traffic_usage.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/views/dashboard/widgets/start_button.dart';
import 'package:fluxora/views/dashboard/widgets/connection_details.dart';
import 'package:fluxora/views/tools.dart';
import 'package:fluxora/views/profiles/profiles.dart';
import 'package:fluxora/views/profiles/add_profile.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart';
import 'package:fluxora/views/profiles/profile_chain_dialog.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';
import 'package:fluxora/views/profiles/scripts.dart'
    show showGroupSwitchOptions;
import 'package:fluxora/views/other_setting.dart';
import 'package:fluxora/views/proxies/proxies.dart';
import 'package:fluxora/views/proxies/card.dart';
import 'package:fluxora/views/proxies/list.dart';
import 'package:fluxora/views/proxies/icon_library.dart' show IconLibraryView;
import 'package:fluxora/views/proxies/tab.dart' show DelayTestButton;
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:fluxora/views/proxies/chain_hop_picker.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:fluxora/widgets/liquid_backdrop.dart';

import '../support/recording_app_controller.dart';
import '../support/render_capture.dart';

// Screenshot scenes need the same soft elevation shadows as the application.
class _VisualBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _VisualPaths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _VisualController extends RecordingAppController {
  _VisualController(BuildContext context, this.bindingRef)
    : super(context, bindingRef);
  final WidgetRef bindingRef;
  Completer<void>? operation;
  Completer<void>? proxyReply;
  bool? requestedStart;
  int connectionRetries = 0;
  Completer<void>? profileUpdate;
  final updatedProfiles = <String>[];

  @override
  Future<void> updateProfile(Profile profile, {bool validate = true}) async {
    updatedProfiles.add(profile.id);
    await profileUpdate?.future;
  }

  @override
  void refreshConnectionCheck({bool immediate = false}) {
    if (immediate) connectionRetries++;
    bindingRef.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.checking;
  }

  @override
  Future<void> updateGroups({
    List<ExternalProvider>? preloadedProviders,
  }) async {
    // UI scenarios supply their group snapshot; no runtime readback is started.
  }
  @override
  Future<void> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    final reply = proxyReply;
    if (reply == null) {
      return super.changeProxy(groupName: groupName, proxyName: proxyName);
    }
    await reply.future;
    updateCurrentSelectedMap(groupName, proxyName);
  }

  @override
  Future<void> updateStatus(bool isStart) {
    final pending = Completer<void>();
    operation = pending;
    requestedStart = isStart;
    final target = bindingRef.read(connectionTargetProvider.notifier);
    target.state = isStart;
    return pending.future.whenComplete(() {
      if (identical(operation, pending)) target.state = null;
    });
  }

  @override
  void toPage(PageLabel pageLabel) {
    super.toPage(pageLabel);
    bindingRef.read(currentPageLabelProvider.notifier).value = pageLabel;
  }
}

class _VisualCore implements ClashHandlerInterface {
  Completer<Result>? configRead;
  Completer<String>? delayReply;
  Future<String> Function(String url, String proxyName)? onDelay;
  List<TrackerInfo> connections = [];
  bool live = false;
  String? speedTestOutbound;

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    if (method != ActionMethod.speedTest) throw StateError('$method');
    speedTestOutbound =
        (jsonDecode(data as String) as Map)['outbound'] as String;
    return 'started' as T;
  }

  @override
  Future<String> asyncTestDelay(String url, String proxyName) =>
      onDelay?.call(url, proxyName) ?? delayReply!.future;

  @override
  Future<String> asyncTestHopDelay(
    String url,
    String proxyName,
    String provider, {
    required bool Function() isCurrent,
  }) => isCurrent()
      ? onDelay?.call(url, proxyName) ?? delayReply!.future
      : Future.value('');

  @override
  Future<String> asyncTestDelays(String params, Duration timeout) async {
    final targets = jsonDecode(params)['targets'] as List;
    return jsonEncode(
      await Future.wait(
        targets.map((target) async {
          final reply = await asyncTestDelay(target['url'], target['name']);
          return Delay.fromJson(
            jsonDecode(reply),
          ).copyWith(name: target['name'], url: target['url']);
        }),
      ),
    );
  }

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) {
    return configRead?.future ??
        Future.value(Result.success(<String, dynamic>{}));
  }

  @override
  Future<String> getMemory() async => '0';
  @override
  bool get hasLiveProcess => live;
  @override
  Future<String> getConnections() async =>
      jsonEncode({'connections': connections});
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'Unexpected core call in UI test: ${invocation.memberName}',
  );
}

class _VisualChainManager extends ChangeNotifier implements ChainProxyManager {
  @override
  ChainProxyConfig get config => const ChainProxyConfig();
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(
    'Unexpected chain call in UI test: ${invocation.memberName}',
  );
}

void main() {
  _VisualBinding();
  late ClashHandlerInterface originalCore;
  late PathProviderPlatform originalPaths;
  late String? originalReadbackPlatform;
  setUpAll(() async {
    final library = File(
      'build/windows/x64/plugins/code_forge/cargokit_build/x86_64-pc-windows-msvc/release/code_forge.dll',
    );
    if (library.existsSync()) {
      await RustLib.init(
        externalLibrary: ExternalLibrary.open(library.absolute.path),
      );
    }
    originalReadbackPlatform = SystemProxyReadbackService.platformOverride;
    SystemProxyReadbackService.platformOverride = 'ui-fixture';
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _VisualPaths();
    originalCore = clashCore.clashInterface;
    clashCore.clashInterface = _VisualCore();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('app'), (call) async {
          if (call.method == 'getLauncherIcon') {
            return {'style': 'official', 'useDarkIcon': false};
          }
          return true;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('window_manager'), (
          call,
        ) async {
          return switch (call.method) {
            'isVisible' => true,
            'isMinimized' => false,
            _ => throw StateError('Unexpected window call: ${call.method}'),
          };
        });
    globalState.packageInfo = PackageInfo(
      appName: 'Fluxora',
      packageName: 'io.fluxora.app',
      version: '1.1.2-rc.2',
      buildNumber: '2026110701',
    );
    globalState.accentColor = FluxoraColors.brandSeed;
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    await appPath.getProfilePath('visual-fixture');
    await NodeOverrideStore.instance.ensureLoaded();
    // Own the singleton's IO queues in the real setup zone. Creating it inside
    // a widget test leaves queued futures attached to a disposed fake clock.
    await warpManager.init();
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader(
      'Icons',
    )..addFont(rootBundle.load('assets/fonts/Icons.ttf'))).load();
    await (FontLoader(
      FontFamily.twEmoji.value,
    )..addFont(rootBundle.load('assets/fonts/Twemoji.Mozilla.ttf'))).load();
  });
  tearDownAll(() {
    clashCore.clashInterface = originalCore;
    PathProviderPlatform.instance = originalPaths;
    SystemProxyReadbackService.platformOverride = originalReadbackPlatform;
  });
  tearDown(() => System.platformOverride = null);

  Future<ProviderContainer> show(
    WidgetTester tester, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
    bool empty = false,
    bool reduce = false,
    double textScale = 1,
    PageLabel page = PageLabel.dashboard,
    List<DashboardWidget>? dashboardWidgets,
    Map<String, String> dashboardWidgetLayouts = const {},
    List<Group> groups = const [],
    ThemeProps? themeProps,
    FluxoraSurfaceStyle surfaceStyle = FluxoraSurfaceStyle.hybrid,
    bool systemProxy = false,
    String? platform,
    bool sidebarOutsideNavigator = false,
    List<Override> extraOverrides = const [],
  }) async {
    System.platformOverride =
        platform ?? (size.width < 1000 ? 'android' : 'windows');
    final morePage = [
      if (utils.getViewMode(size.width) == ViewMode.mobile) ...[
        PageLabel.connections,
        PageLabel.logs,
      ],
      PageLabel.resources,
      PageLabel.script,
    ].contains(page);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.config = Config(
      networkProps: NetworkProps(systemProxy: systemProxy),
      appSetting: AppSettingProps(
        locale: 'zh_CN',
        dashboardWidgetLayouts: dashboardWidgetLayouts,
        mobileDashboardWidgets:
            dashboardWidgets ?? defaultAndroidDashboardWidgets,
        desktopDashboardWidgets: dashboardWidgets ?? defaultDashboardWidgets,
      ),
      themeProps:
          themeProps ??
          ThemeProps(useHarmonyFont: true, surfaceStyle: surfaceStyle),
      profiles: empty
          ? []
          : const [
              Profile(
                id: 'visual-fixture',
                label: '日常网络',
                currentGroupName: '节点选择',
                autoUpdateDuration: Duration(days: 1),
                selectedMap: {'节点选择': '东京 · 高速线路 01'},
              ),
            ],
      currentProfileId: empty ? null : 'visual-fixture',
    );
    globalState.appState = AppState(
      isInit: true,
      viewSize: size,
      brightness: brightness,
      pageLabel: morePage ? PageLabel.tools : page,
      groups: groups,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final container = ProviderContainer(
      overrides: [
        ...extraOverrides,
        chainProxyConfigProvider.overrideWith((ref) => _VisualChainManager()),
        if (systemProxy) systemProxyAppliedProvider.overrideWith((ref) => true),
        startButtonSelectorStateProvider.overrideWith(
          (ref) => StartButtonSelectorState(isInit: true, hasProfile: !empty),
        ),
      ],
    );
    addTearDown(container.dispose);
    var bound = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final appearance = ref.watch(themeSettingProvider);
            return MaterialApp(
              navigatorKey: globalState.navigatorKey,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: reduce,
                  textScaler: TextScaler.linear(textScale),
                  padding: const EdgeInsets.only(bottom: 24),
                ),
                child: RepaintBoundary(
                  key: const ValueKey('refinement-capture'),
                  child: sidebarOutsideNavigator
                      ? AppSidebarContainer(child: child!)
                      : child!,
                ),
              ),
              theme: fluxoraMaterialTheme(
                ThemeData(
                  platform: switch (System.platformOverride) {
                    'android' => TargetPlatform.android,
                    'macos' => TargetPlatform.macOS,
                    'linux' => TargetPlatform.linux,
                    _ => TargetPlatform.windows,
                  },
                  fontFamily: 'HarmonyOS_Sans',
                  colorScheme: ref.watch(genColorSchemeProvider(brightness)),
                ),
                appearance.surfaceStyle,
                motionStyle: appearance.motionStyle,
                glassIntensity: appearance.glassIntensity,
                glassClarity: appearance.glassClarity,
                motionIntensity: appearance.motionIntensity,
              ),
              locale: const Locale('zh', 'CN'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: reduce,
                    textScaler: TextScaler.linear(textScale),
                    padding: const EdgeInsets.only(bottom: 24),
                  ),
                  child: Consumer(
                    builder: (context, ref, _) {
                      globalState.theme = CommonTheme.of(context, textScale);
                      globalState.measure = Measure.of(context, textScale);
                      if (!bound) {
                        bound = true;
                        globalState.appController = _VisualController(
                          context,
                          ref,
                        );
                      }
                      return RepaintBoundary(
                        key: const ValueKey('refinement-home'),
                        child: Material(
                          child: sidebarOutsideNavigator
                              ? const HomePage()
                              : const AppSidebarContainer(child: HomePage()),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    if (morePage) {
      final entry = find.descendant(
        of: find.byType(ToolsView),
        matching: find.text(Intl.message(page.name)),
      );
      await tester.scrollUntilVisible(
        entry,
        280,
        scrollable: find
            .descendant(
              of: find
                  .descendant(
                    of: find.byType(ToolsView),
                    matching: find.byType(ListView),
                  )
                  .first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(entry.last);
      await tester.pumpAndSettle();
      await tester.tap(entry.last);
      await tester.pumpAndSettle();
      final expected = switch (page) {
        PageLabel.connections => RequestsConnectionsView,
        PageLabel.logs => LogsView,
        PageLabel.resources => ResourcesView,
        PageLabel.script => ScriptsView,
        _ => throw StateError('Not a secondary page'),
      };
      expect(find.byType(expected), findsOneWidget);
    }
    return container;
  }

  for (final platform in ['windows', 'macos', 'linux']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'connection details stay inside the desktop content while resizing $platform $brightness',
        (tester) async {
          final container = await show(
            tester,
            platform: platform,
            brightness: brightness,
            size: const Size(1000, 700),
            reduce: true,
            systemProxy: true,
            sidebarOutsideNavigator: true,
            dashboardWidgets: const [DashboardWidget.startButton],
          );
          container.read(runTimeProvider.notifier).value = 156000;
          container.read(connectionCheckProvider.notifier).state =
              ConnectionCheck.reachable;
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('connection-details')));
          await tester.pumpAndSettle();
          final details = find.byType(ConnectionDetails);
          final state = tester.state(details);
          final scroll = find.byKey(
            const ValueKey('connection-details-scroll'),
          );
          final scrollable = find
              .descendant(of: scroll, matching: find.byType(Scrollable))
              .first;

          for (final width in [1000.0, 1600.0, 800.0, 1200.0, 650.0]) {
            tester.view.physicalSize = Size(width, 700);
            container.read(viewSizeProvider.notifier).value = Size(width, 700);
            await tester.pumpAndSettle();
            final position = tester.state<ScrollableState>(scrollable).position;
            position.jumpTo(0);
            await tester.pumpAndSettle();
            final sidebar = tester.getRect(
              find.byKey(const ValueKey('desktop-sidebar')),
            );
            final panel = tester.getRect(details);
            expect(panel.left, greaterThanOrEqualTo(sidebar.right));
            expect(panel.right, lessThanOrEqualTo(width));
            if (width >= 800) {
              // Leave actual home content visible, beyond the navigation rail.
              expect(panel.left - sidebar.right, greaterThanOrEqualTo(200));
            }
            if (width >= 800 && width <= 1200) {
              expect(panel.width, lessThanOrEqualTo(560));
            } else if (width == 650) {
              // On very narrow windows readability takes priority over a sliver
              // of backdrop; the panel still stays clear of the sidebar.
              expect(panel.left, sidebar.right);
            }
            expect(tester.state(details), same(state));
            final title = find.text(appLocalizations.connectionDetails);
            final close = find.descendant(
              of: details,
              matching: find.byType(CloseButton),
            );
            expect(title.hitTestable(), findsOneWidget);
            expect(close.hitTestable(), findsOneWidget);
            expect(
              tester
                  .getRect(find.text(appLocalizations.connectionCurrentNode))
                  .left,
              greaterThanOrEqualTo(panel.left),
            );
            final zone = tester.getRect(
              find.text(appLocalizations.connectionEnvironment),
            );
            final node = tester.getRect(
              find.text(appLocalizations.connectionCurrentNode),
            );
            if (width <= 1200) {
              expect(zone.top, greaterThan(node.bottom));
            } else {
              expect(zone.left, greaterThan(node.right));
            }
            await capture(
              tester,
              'connection-details-$platform-${brightness.name}-${width.toInt()}',
            );
            await tester.ensureVisible(
              find.byKey(const ValueKey('connection-advanced')),
            );
            await tester.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('connection-advanced')).hitTestable(),
              findsOneWidget,
            );
            expect(close.hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
          await tester.tap(
            find.descendant(of: details, matching: find.byType(CloseButton)),
          );
          await tester.pumpAndSettle();
          expect(details, findsNothing);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    for (final brightness in Brightness.values) {
      final mobile = platform == 'android';
      final size = Size(
        mobile
            ? (brightness == Brightness.dark ? 320 : 390)
            : (brightness == Brightness.dark ? 800 : 1100),
        844,
      );
      for (final page in [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.connections,
        PageLabel.logs,
        PageLabel.tools,
        PageLabel.resources,
        PageLabel.script,
      ]) {
        testWidgets('capsule page $platform $brightness $page', (tester) async {
          final container = await show(
            tester,
            page: page,
            size: size,
            platform: platform,
            brightness: brightness,
            reduce: true,
            textScale: mobile ? 1.3 : 1.1,
            systemProxy: true,
            dashboardWidgets: [
              DashboardWidget.startButton,
              DashboardWidget.outboundModeV2,
            ],
            groups: [
              Group(
                type: GroupType.Selector,
                name: '节点选择',
                all: const [
                  Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
                  Proxy(name: '新加坡 · 长名称节点用于验证窄屏显示 02', type: 'Trojan'),
                ],
              ),
            ],
          );
          if (page == PageLabel.dashboard) {
            container.read(runTimeProvider.notifier).value = 156000;
            container.read(connectionCheckProvider.notifier).state =
                ConnectionCheck.reachable;
            await tester.pump();
            expect(
              tester
                  .widget<Text>(find.byKey(const ValueKey('connection-status')))
                  .data,
              appLocalizations.connectionConnected,
            );
          } else if (page == PageLabel.proxies) {
            expect(
              find.text(appLocalizations.hideTimeoutProxies),
              findsNothing,
            );
            expect(find.text(appLocalizations.showHiddenItems), findsNothing);
            await tester.tap(find.byTooltip(appLocalizations.more));
            await tester.pumpAndSettle();
            await tester.tap(find.text(appLocalizations.hideTimeoutProxies));
            await tester.pumpAndSettle();
            expect(
              container.read(proxiesStyleSettingProvider).hideTimeoutProxies,
              isTrue,
            );
            await tester.tap(find.byTooltip(appLocalizations.more));
            await tester.pumpAndSettle();
            await tester.tap(find.text(appLocalizations.hideTimeoutProxies));
            await tester.pumpAndSettle();
            expect(
              container.read(proxiesStyleSettingProvider).hideTimeoutProxies,
              isFalse,
            );
          }
          final capsule = find
              .byKey(const ValueKey('toolbar-action-capsule'))
              .hitTestable();
          expect(capsule, findsOneWidget);
          expect(tester.getRect(capsule).right, lessThanOrEqualTo(size.width));
          if (page == PageLabel.dashboard) {
            final edit = find.byKey(const ValueKey('dashboard-edit-toggle'));
            await tester.tap(edit);
            await tester.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('dashboard-organize')),
              findsOneWidget,
            );
            expect(
              tester.getRect(capsule).right,
              lessThanOrEqualTo(size.width),
            );
            await capture(
              tester,
              'capsule-$platform-${brightness.name}-dashboard-edit',
            );
            await tester.tap(edit);
            await tester.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('dashboard-organize')),
              findsNothing,
            );
          }
          if (page == PageLabel.logs || page == PageLabel.connections) {
            final titleText = page == PageLabel.logs
                ? appLocalizations.logs
                : appLocalizations.connections;
            final title = find.descendant(
              of: find.byType(AppBar),
              matching: find.text(titleText),
            );
            final titleContext = tester.element(title);
            final painter = TextPainter(
              text: TextSpan(
                text: titleText,
                style: DefaultTextStyle.of(titleContext).style,
              ),
              textScaler: MediaQuery.textScalerOf(titleContext),
              textDirection: ui.TextDirection.ltr,
            )..layout();
            expect(
              tester.getSize(title).width,
              greaterThanOrEqualTo(painter.width),
            );
            painter.dispose();
          }
          expect(tester.takeException(), isNull);
          await capture(
            tester,
            'capsule-$platform-${brightness.name}-${page.name}',
          );
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }

  for (final platform in ['android', 'windows']) {
    for (final brightness in Brightness.values) {
      testWidgets('proxy menu motion $platform $brightness', (tester) async {
        final container = await show(
          tester,
          page: PageLabel.proxies,
          platform: platform,
          size: Size(platform == 'android' ? 390 : 1100, 844),
          brightness: brightness,
          surfaceStyle: FluxoraSurfaceStyle.liquid,
          groups: const [
            Group(
              type: GroupType.Selector,
              name: '节点选择',
              all: [Proxy(name: '东京 · 高速线路 01', type: 'VLESS')],
            ),
          ],
        );
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(type: ProxiesType.list));
        await tester.pumpAndSettle();
        final before = container.read(proxiesStyleSettingProvider);
        final path = 'proxy-menu-$platform-${brightness.name}';
        await capture(tester, '$path/000');
        await tester.tap(find.byTooltip(appLocalizations.more));
        await tester.pump();
        await capture(tester, '$path/001');
        for (var i = 2; i < 19; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          await capture(tester, '$path/${i.toString().padLeft(3, '0')}');
        }
        expect(
          find.text(appLocalizations.hideTimeoutProxies).hitTestable(),
          findsOneWidget,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        for (var i = 19; i < 29; i++) {
          await capture(tester, '$path/${i.toString().padLeft(3, '0')}');
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();
        expect(container.read(proxiesStyleSettingProvider), before);
        expect(find.byType(CommonPopupMenu), findsNothing);
        expect(
          find.byTooltip(appLocalizations.more).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  for (final width in [320.0, 390.0, 1100.0]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'proxy group capsule keeps expand separate $width $brightness',
        (tester) async {
          const groupName = '节点选择';
          const node = '东京 · 高速线路 01';
          final container = await show(
            tester,
            page: PageLabel.proxies,
            size: Size(width, 844),
            brightness: brightness,
            textScale: width == 320 ? 1.7 : 1,
            surfaceStyle: FluxoraSurfaceStyle.liquid,
            reduce: true,
            groups: const [
              Group(
                type: GroupType.Selector,
                name: groupName,
                all: [Proxy(name: node, type: 'VLESS')],
              ),
            ],
          );
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState((state) => state.copyWith(type: ProxiesType.list));
          await tester.pumpAndSettle();
          final capsule = find.byKey(
            const ValueKey('group-actions-$groupName'),
          );
          final toggle = find.byKey(const ValueKey('toggle-group-$groupName'));
          expect(capsule, findsNothing);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(capsule, findsOneWidget);
          expect(find.descendant(of: capsule, matching: toggle), findsNothing);
          expect(
            tester.getRect(capsule).overlaps(tester.getRect(toggle)),
            isFalse,
          );
          final actions = find.descendant(
            of: capsule,
            matching: find.byType(IconButton),
          );
          expect(actions, findsNWidgets(2));
          for (final element in actions.evaluate()) {
            final size = tester.getSize(find.byWidget(element.widget));
            expect(size.width, greaterThanOrEqualTo(48));
            expect(size.height, greaterThanOrEqualTo(48));
          }
          await tester.tap(
            find.descendant(
              of: capsule,
              matching: find.byTooltip(appLocalizations.locate),
            ),
          );
          await tester.pumpAndSettle();
          expect(container.read(unfoldSetProvider), contains(groupName));
          expect(
            find.byKey(const ValueKey('$groupName.$node')).hitTestable(),
            findsOneWidget,
          );
          await capture(
            tester,
            'proxy-group-capsule-${width.toInt()}-${brightness.name}',
          );

          final core = clashCore.clashInterface as _VisualCore;
          final pending = Completer<void>();
          final requested = <String>[];
          core.live = true;
          core.onDelay = (url, name) async {
            requested.add(name);
            await pending.future;
            return jsonEncode(Delay(url: url, name: name, value: 62));
          };
          addTearDown(() {
            if (!pending.isCompleted) pending.complete();
            core.onDelay = null;
            core.live = false;
          });
          final testButton = find.descendant(
            of: capsule,
            matching: find.widgetWithIcon(IconButton, Icons.network_ping),
          );
          await tester.tap(testButton);
          await tester.pump();
          expect(requested, [node]);
          expect(container.read(unfoldSetProvider), contains(groupName));
          expect(
            find.descendant(
              of: capsule,
              matching: find.byType(CircularProgressIndicator),
            ),
            findsOneWidget,
          );
          expect(tester.widget<IconButton>(actions.last).onPressed, isNull);
          pending.complete();
          await tester.pumpAndSettle();
          expect(tester.widget<IconButton>(actions.last).onPressed, isNotNull);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(capsule, findsNothing);
          expect(container.read(unfoldSetProvider), isNot(contains(groupName)));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  testWidgets('capsule log export retains its long-press clear action', (
    tester,
  ) async {
    final container = await show(tester, page: PageLabel.logs, reduce: true);
    container
        .read(logsProvider.notifier)
        .addLog(Log.app('Capsule interaction fixture'));
    await tester.pumpAndSettle();
    expect(container.read(logsProvider).list, isNotEmpty);
    final export = find.widgetWithIcon(IconButton, Icons.save_as_outlined);
    expect(tester.widget<IconButton>(export).onPressed, isNotNull);
    await tester.longPress(export);
    await tester.pumpAndSettle();
    expect(container.read(logsProvider).list, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in [const Size(390, 844), const Size(1200, 820)]) {
    testWidgets(
      'profile card ordering is explicit and preserves concurrent changes $size',
      (tester) async {
        final container = await show(
          tester,
          page: PageLabel.profiles,
          size: size,
          reduce: true,
        );
        final first = container.read(profilesProvider).first;
        final second = first.copyWith(id: 'second', label: '备用订阅');
        container.read(profilesProvider.notifier).value = [first, second];
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.drag_indicator), findsNothing);
        expect(
          tester.widget<SuperGrid>(find.byType(SuperGrid)).reorderEnabled,
          isFalse,
        );
        await tester.tap(find.byKey(const ValueKey('profile-sort')));
        await tester.pumpAndSettle();
        // A subscription update and an import may finish while this sheet is open.
        container.read(profilesProvider.notifier).value = [
          first.copyWith(label: '更新后的订阅'),
          second,
          first.copyWith(id: 'third', label: '新导入订阅'),
        ];
        await tester.tap(find.byKey(const ValueKey('profile-card-reorder')));
        await tester.pumpAndSettle();
        expect(find.byType(ReorderableProfilesSheet), findsNothing);
        expect(container.read(profilesProvider).first.label, '更新后的订阅');
        expect(container.read(profilesProvider).length, 3);
        final cards = find.byType(ProfileItem);
        final start = tester.getCenter(cards.at(0));
        final destination = tester.getCenter(cards.at(1));
        final gesture = await tester.startGesture(start);
        await tester.pump(const Duration(milliseconds: 650));
        await gesture.moveTo(destination);
        await tester.pump(const Duration(milliseconds: 600));
        await gesture.up();
        await tester.pumpAndSettle();
        expect(container.read(profilesProvider).map((p) => p.id), [
          'second',
          first.id,
          'third',
        ]);
        expect(find.byType(EditorPage), findsNothing);
        await capture(tester, 'profiles-drag-sort-${size.width.toInt()}');
        await tester.tap(find.byKey(const ValueKey('profile-reorder-done')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<SuperGrid>(find.byType(SuperGrid)).reorderEnabled,
          isFalse,
        );
        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    for (final brightness in Brightness.values) {
      testWidgets(
        'navigation preview works for every material $size $brightness',
        (tester) async {
          final container = await show(
            tester,
            page: PageLabel.tools,
            size: size,
            brightness: brightness,
          );
          await capture(
            tester,
            'more-rounded-icons-${size.width.toInt()}-${brightness.name}',
          );
          await tester.tap(find.text(appLocalizations.theme).first);
          await tester.pumpAndSettle();
          await capture(
            tester,
            'theme-header-${size.width.toInt()}-${brightness.name}',
          );
          final preview = find.byKey(const ValueKey('motion-preview'));
          for (final style in FluxoraSurfaceStyle.values) {
            container
                .read(themeSettingProvider.notifier)
                .updateState(
                  (s) => s.copyWith(
                    surfaceStyle: style,
                    motionStyle: FluxoraMotionStyle.fluid,
                  ),
                );
            await tester.pumpAndSettle();
            await tester.ensureVisible(preview);
            await tester.pumpAndSettle();
            final nav = tester.widget<AuroraBottomNavBar>(preview);
            expect(FluxoraMaterial.of(tester.element(preview)).style, style);
            final lens = find.descendant(
              of: preview,
              matching: find.byKey(const ValueKey('aurora-dock-lens')),
            );
            final before = tester.getCenter(lens);
            if (size.width == 390 && brightness == Brightness.dark) {
              await capture(tester, 'navigation-${style.name}/start');
            }
            final index = nav.selectedIndex == 0 ? 2 : 0;
            final icon = index == 0
                ? Icons.space_dashboard_outlined
                : Icons.tune_rounded;
            await tester.tap(
              find.descendant(of: preview, matching: find.byIcon(icon)).last,
            );
            await tester.pump();
            for (var frame = 0; frame < 6; frame++) {
              await tester.pump(const Duration(milliseconds: 40));
              if (size.width == 390 && brightness == Brightness.dark) {
                await capture(tester, 'navigation-${style.name}/$frame');
              }
            }
            final during = tester.getCenter(lens);
            await tester.pumpAndSettle();
            if (size.width == 390 && brightness == Brightness.dark) {
              await capture(tester, 'navigation-${style.name}/end');
            }
            expect(
              tester.widget<AuroraBottomNavBar>(preview).selectedIndex,
              index,
            );
            expect((during.dx - before.dx).abs(), greaterThan(1));
            expect(tester.takeException(), isNull);
            await capture(
              tester,
              'theme-motion-${style.name}-${size.width.toInt()}-${brightness.name}',
            );
            container
                .read(themeSettingProvider.notifier)
                .updateState(
                  (s) => s.copyWith(motionStyle: FluxoraMotionStyle.off),
                );
            await tester.pumpAndSettle();
            expect(
              FluxoraMotion.ofContext(tester.element(preview)).reduceMotion,
              isTrue,
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  for (final size in [const Size(390, 844), const Size(1200, 820)]) {
    for (final brightness in Brightness.values) {
      for (final page in [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.tools,
      ]) {
        testWidgets(
          'cosmic pages ${size.width.toInt()} ${brightness.name} ${page.name}',
          (tester) async {
            await show(
              tester,
              size: size,
              brightness: brightness,
              page: page,
              groups: [
                Group(
                  type: GroupType.Selector,
                  name: '节点选择',
                  all: const [
                    Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
                    Proxy(name: '新加坡 · 长名称节点用于验证窄屏显示 02', type: 'Trojan'),
                    Proxy(name: '法兰克福 03', type: 'Shadowsocks'),
                  ],
                ),
              ],
            );
            expect(tester.takeException(), isNull);
            final filters = find.byType(BackdropFilter);
            expect(
              filters.evaluate().length,
              lessThanOrEqualTo(size.width < 1000 ? 1 : 0),
            );
            for (final element in filters.evaluate()) {
              expect(
                tester.getSize(find.byWidget(element.widget)).height,
                lessThan(120),
              );
            }
            await capture(
              tester,
              'cosmic-${size.width.toInt()}-${brightness.name}-${page.name}',
            );
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final scenario in [
    (const Size(280, 640), 1.4, 'android'),
    (const Size(320, 720), 1.3, 'android'),
    (const Size(390, 844), 1.0, 'android'),
    (const Size(640, 320), 1.3, 'android'),
    (const Size(780, 600), 1.4, 'windows'),
    (const Size(1100, 800), 1.0, 'windows'),
    (const Size(1100, 800), 1.0, 'macos'),
    (const Size(700, 640), 1.4, 'linux'),
  ]) {
    for (final brightness in Brightness.values) {
      for (final page in [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.tools,
      ]) {
        testWidgets(
          'phase16 primary ${scenario.$1} ${scenario.$3} $brightness $page',
          (tester) async {
            await show(
              tester,
              size: scenario.$1,
              textScale: scenario.$2,
              platform: scenario.$3,
              brightness: brightness,
              page: page,
              reduce: true,
              groups: [
                const Group(
                  type: GroupType.Selector,
                  name: '策略组与很长的名称',
                  all: [
                    Proxy(
                      name:
                          'Tokyo · deliberately long name for narrow phone screens',
                      type: 'VLESS',
                    ),
                    Proxy(name: 'DIRECT', type: 'Direct'),
                  ],
                ),
              ],
            );
            expect(tester.takeException(), isNull);
            await capture(
              tester,
              'phase16-${scenario.$3}-${scenario.$1.width.toInt()}-${brightness.name}-${page.name}',
            );
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final platform in ['android', 'windows', 'macos', 'linux']) {
    for (final home in [true, false]) {
      testWidgets('switch card follows routing mode $platform home=$home', (
        tester,
      ) async {
        final container = await show(
          tester,
          platform: platform,
          size: Size(platform == 'android' ? 390 : 1000, 844),
          reduce: true,
          groups: const [
            Group(
              name: 'GLOBAL',
              type: GroupType.Selector,
              now: 'Unused global node',
              all: [Proxy(name: 'Unused global node', type: 'VLESS')],
            ),
            Group(
              name: '节点选择',
              type: GroupType.Selector,
              now: '东京 · 高速线路 01',
              all: [Proxy(name: '东京 · 高速线路 01', type: 'VLESS')],
            ),
            Group(
              name: '自动组',
              type: GroupType.URLTest,
              now: 'Auto node',
              all: [Proxy(name: 'Auto node', type: 'VLESS')],
            ),
            Group(
              name: '隐藏组',
              type: GroupType.Selector,
              hidden: true,
              all: [Proxy(name: 'Hidden node', type: 'VLESS')],
            ),
          ],
        );
        container
            .read(patchClashConfigProvider.notifier)
            .updateState((s) => s.copyWith(mode: Mode.rule));
        // Saved focus may still refer to GLOBAL after switching modes.
        globalState.appController.updateCurrentGroupName('GLOBAL');
        await tester.pumpAndSettle();
        if (home) {
          await tester.tap(
            find.byKey(const ValueKey('connection-node-picker')),
          );
        } else {
          showNotificationSwitchCard(tester.element(find.byType(HomePage)));
        }
        await tester.pumpAndSettle();
        final card = find.byType(SwitchCard);
        Finder textInCard(String value) =>
            find.descendant(of: card, matching: find.text(value));
        expect(textInCard('GLOBAL'), findsNothing);
        expect(textInCard('Unused global node'), findsNothing);
        expect(textInCard('东京 · 高速线路 01'), findsOneWidget);
        expect(textInCard('隐藏组'), findsNothing);
        expect(
          tester.getTopLeft(textInCard('节点选择').last).dx,
          lessThan(tester.getTopLeft(textInCard('自动组')).dx),
        );
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((s) => s.copyWith(showHiddenItems: true));
        await tester.pumpAndSettle();
        expect(textInCard('隐藏组'), findsOneWidget);

        // A stale local chip selection must not override the global entry.
        await tester.tap(textInCard('自动组'));
        await tester.pumpAndSettle();
        container
            .read(patchClashConfigProvider.notifier)
            .updateState((s) => s.copyWith(mode: Mode.global));
        await tester.pumpAndSettle();
        expect(textInCard('Unused global node'), findsOneWidget);
        await capture(tester, 'switch-card-global-$platform-$home');
        container
            .read(patchClashConfigProvider.notifier)
            .updateState((s) => s.copyWith(mode: Mode.direct));
        await tester.pumpAndSettle();
        expect(textInCard('GLOBAL'), findsNothing);
        expect(textInCard('自动组'), findsNothing);
        expect(textInCard('Unused global node'), findsNothing);
        expect(textInCard(appLocalizations.direct), findsOneWidget);
        expect(container.read(trayStateProvider).groups, isEmpty);
        await capture(tester, 'switch-card-direct-$platform-$home');
        container
            .read(patchClashConfigProvider.notifier)
            .updateState((s) => s.copyWith(mode: Mode.rule));
        await tester.pumpAndSettle();
        expect(textInCard('GLOBAL'), findsNothing);
        expect(textInCard('东京 · 高速线路 01'), findsOneWidget);
        await capture(tester, 'switch-card-rule-$platform-$home');
        Navigator.of(tester.element(card)).pop();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets('connection and notification ignore stale GLOBAL in rule mode', (
    tester,
  ) async {
    final container = await show(
      tester,
      reduce: true,
      groups: const [
        Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          now: 'Unused global node',
          all: [Proxy(name: 'Unused global node', type: 'VLESS')],
        ),
        Group(
          name: '节点选择',
          type: GroupType.Selector,
          now: 'Rule node',
          all: [Proxy(name: 'Rule node', type: 'VLESS')],
        ),
      ],
    );
    final profile = container.read(currentProfileProvider)!;
    container
        .read(profilesProvider.notifier)
        .setProfile(
          profile.copyWith(
            currentGroupName: 'GLOBAL',
            selectedMap: const {
              'GLOBAL': 'Unused global node',
              '节点选择': 'Rule node',
            },
          ),
        );
    container
        .read(vpnSettingProvider.notifier)
        .updateState((s) => s.copyWith(notificationShowNode: true));
    container
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(mode: Mode.rule));
    await tester.pumpAndSettle();
    expect(container.read(notificationDetailsProvider).nodeName, 'Rule node');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('connection-node-picker')),
        matching: find.text('Rule node'),
      ),
      findsOneWidget,
    );
    expect(container.read(trayStateProvider).groups.map((g) => g.name), [
      '节点选择',
    ]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('rule mode speed test ignores saved GLOBAL focus', (
    tester,
  ) async {
    final container = await show(
      tester,
      reduce: true,
      groups: const [
        Group(name: 'GLOBAL', type: GroupType.Selector),
        Group(name: '节点选择', type: GroupType.Selector),
      ],
    );
    globalState.appController.updateCurrentGroupName('GLOBAL');
    container
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(mode: Mode.rule));
    final core = clashCore.clashInterface as _VisualCore;
    core.live = true;
    addTearDown(() => core.live = false);
    await globalState.appController.speedTest();
    expect((clashCore.clashInterface as _VisualCore).speedTestOutbound, '节点选择');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('home latency waits for an observed rule path', (tester) async {
    final container = await show(
      tester,
      reduce: true,
      groups: const [
        Group(
          name: '节点选择',
          type: GroupType.Selector,
          now: 'Unverified',
          all: [Proxy(name: 'Unverified', type: 'VLESS')],
        ),
      ],
    );
    final core = clashCore.clashInterface as _VisualCore;
    var attempts = 0;
    core.live = true;
    core.onDelay = (url, name) async {
      attempts++;
      return '';
    };
    addTearDown(() {
      core.live = false;
      core.onDelay = null;
    });
    container.read(runTimeProvider.notifier).value = 1000;
    container.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    dashboardRefreshManager.tick1s.value++;
    await tester.pumpAndSettle();
    expect(container.read(runtimeOutboundProvider), isNull);
    expect(attempts, 0);
    expect(find.text('Unverified'), findsNothing);
    expect(find.text(appLocalizations.runtimeRoutePending), findsOneWidget);
    expect(find.text(appLocalizations.timeoutLabel), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final nested in [false, true]) {
    testWidgets('home latency reads the selected path URL nested=$nested', (
      tester,
    ) async {
      const node = '东京 · 高速线路 01';
      const groupUrl = 'https://group.example.test/204';
      const nestedUrl = 'https://nested.example.test/204';
      final container = await show(
        tester,
        reduce: true,
        groups: [
          Group(
            name: '节点选择',
            type: GroupType.Selector,
            testUrl: groupUrl,
            now: nested ? '自动选择' : node,
            all: [
              Proxy(
                name: nested ? '自动选择' : node,
                type: nested ? 'URLTest' : 'VLESS',
              ),
            ],
          ),
          if (nested)
            const Group(
              name: '自动选择',
              type: GroupType.URLTest,
              testUrl: nestedUrl,
              now: node,
              all: [Proxy(name: node, type: 'VLESS')],
            ),
        ],
      );
      container.read(overrideTestUrlProvider.notifier).value = false;
      container.read(runTimeProvider.notifier).value = 1000;
      container.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      container.read(connectionProbeChainProvider.notifier).state = [
        node,
        if (nested) '自动选择',
        '节点选择',
      ];
      final selected = nested ? '自动选择' : node;
      final results = container.read(delayDataSourceProvider.notifier);
      results.setDelay(Delay(url: defaultTestUrl, name: selected, value: 21));
      results.setDelay(
        Delay(url: nested ? nestedUrl : groupUrl, name: selected, value: 345),
      );
      final core = clashCore.clashInterface as _VisualCore;
      core.live = true;
      final requests = <(String, String)>[];
      core.onDelay = (url, name) async {
        requests.add((url, name));
        return jsonEncode(
          Delay(
            url: url,
            name: name,
            value: url == defaultTestUrl ? -1 : 86,
            timedOut: url == defaultTestUrl,
          ),
        );
      };
      addTearDown(() => core.onDelay = null);
      dashboardRefreshManager.tick1s.value++;
      await tester.pumpAndSettle();
      expect(requests, [(nested ? nestedUrl : groupUrl, node)]);
      final start = find.byType(StartButton);
      expect(
        find.descendant(of: start, matching: find.text(node)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: start, matching: find.text('86 ms')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: start,
          matching: find.text(appLocalizations.timeoutLabel),
        ),
        findsNothing,
      );
      // Enabling the override deliberately switches to that endpoint's own result.
      container.read(overrideTestUrlProvider.notifier).value = true;
      dashboardRefreshManager.tick1s.value++;
      await tester.pumpAndSettle();
      expect(requests.last, (defaultTestUrl, node));
      expect(
        find.descendant(
          of: start,
          matching: find.text(appLocalizations.timeoutLabel),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets(
    'home latency can retry a real timeout without changing the node',
    (tester) async {
      const node = '东京 · 高速线路 01';
      const url = 'https://group.example.test/204';
      final container = await show(
        tester,
        reduce: true,
        groups: const [
          Group(
            name: '节点选择',
            type: GroupType.Selector,
            now: node,
            testUrl: url,
            all: [Proxy(name: node, type: 'VLESS')],
          ),
        ],
      );
      container.read(overrideTestUrlProvider.notifier).value = false;
      container.read(runTimeProvider.notifier).value = 1000;
      container.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      container.read(connectionProbeChainProvider.notifier).state = [
        node,
        '节点选择',
      ];
      final core = clashCore.clashInterface as _VisualCore;
      core.live = true;
      core.onDelay = (url, name) async =>
          jsonEncode(Delay(url: url, name: name, value: -1, timedOut: true));
      await globalState.appController.refreshDashboardDelay();
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
      final reply = Completer<String>();
      var probes = 0;
      core.onDelay = (targetUrl, name) {
        expect(targetUrl, url);
        expect(name, node);
        probes++;
        return reply.future;
      };
      addTearDown(() {
        core.live = false;
        core.onDelay = null;
      });
      final selection = container.read(selectedMapProvider);
      await tester.pumpAndSettle();
      final retry = find.byKey(const ValueKey('connection-latency'));
      expect(retry, findsOneWidget);
      expect(find.byKey(const ValueKey('connection-retry')), findsNothing);
      await capture(tester, 'home-latency-timeout');
      await tester.tap(retry);
      await tester.pump();
      await tester.tap(retry);
      await tester.pump();
      expect(probes, 1);
      reply.complete(jsonEncode(const Delay(url: url, name: node, value: 73)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(StartButton),
          matching: find.text('73 ms'),
        ),
        findsOneWidget,
      );
      expect(container.read(selectedMapProvider), selection);
      await capture(tester, 'home-latency-retry');
      // Invalid or mismatched replies are not timeout measurements.
      core.onDelay = (url, name) async => '';
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: retry,
          matching: find.text(appLocalizations.checkError),
        ),
        findsOneWidget,
      );
      expect(find.text(appLocalizations.timeoutLabel), findsNothing);
      expect(container.read(selectedMapProvider), selection);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('switch card displays nested group probe at its own URL', (
    tester,
  ) async {
    const url = 'https://nested.example.test/204';
    final container = await show(
      tester,
      reduce: true,
      groups: const [
        Group(
          name: '节点选择',
          type: GroupType.Selector,
          all: [Proxy(name: '自动选择', type: 'URLTest')],
        ),
        Group(
          name: '自动选择',
          type: GroupType.URLTest,
          testUrl: url,
          now: '东京 · 高速线路 01',
          all: [Proxy(name: '东京 · 高速线路 01', type: 'VLESS')],
        ),
      ],
    );
    container.read(overrideTestUrlProvider.notifier).value = false;
    container
        .read(delayDataSourceProvider.notifier)
        .setDelay(const Delay(url: url, name: '自动选择', value: 62));
    showNotificationSwitchCard(tester.element(find.byType(HomePage)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SwitchCard),
        matching: find.text('62 ms'),
      ),
      findsOneWidget,
    );
    Navigator.of(tester.element(find.byType(SwitchCard))).pop();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('notification content switches are independent', (tester) async {
    const node = '东京 · 高速线路 01';
    final container = await show(
      tester,
      size: const Size(360, 760),
      groups: const [
        Group(
          type: GroupType.Selector,
          name: '节点选择',
          all: [Proxy(name: node, type: 'VLESS')],
        ),
      ],
    );
    final route = globalState.navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: SingleChildScrollView(child: NotificationContentSection()),
        ),
      ),
    );
    unawaited(route);
    await tester.pumpAndSettle();

    final initial = container.read(notificationDetailsProvider);
    expect(initial.showProfile, isTrue);
    expect(initial.showNode, isFalse);
    expect(initial.showSpeed, isTrue);
    expect(initial.nodeName, isEmpty);
    await tester.tap(find.text('通知栏显示当前节点'));
    await tester.tap(find.text(appLocalizations.networkSpeedNotification));
    await tester.tap(find.text('通知栏显示订阅'));
    await tester.pumpAndSettle();

    final selected = container.read(notificationDetailsProvider);
    expect(selected.showProfile, isFalse);
    expect(selected.showNode, isTrue);
    expect(selected.showSpeed, isFalse);
    expect(selected.nodeName, node);
    final restored = VpnProps.fromJson(
      jsonDecode(jsonEncode(container.read(vpnSettingProvider)))
          as Map<String, dynamic>,
    );
    expect(restored.notificationShowProfile, isFalse);
    expect(restored.notificationShowNode, isTrue);
    expect(restored.networkSpeedNotification, isFalse);
    expect(VpnProps.fromJson({}).notificationShowProfile, isTrue);
    expect(VpnProps.fromJson({}).notificationShowNode, isFalse);
    await capture(tester, 'notification-content-options');

    container
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(mode: Mode.direct));
    await tester.pump();
    expect(container.read(notificationDetailsProvider).nodeName, isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final layout in [ProxiesType.tab, ProxiesType.list]) {
    testWidgets('filtered proxy batch and manual retest in $layout', (
      tester,
    ) async {
      const groupName = 'Second';
      final container = await show(
        tester,
        page: PageLabel.proxies,
        reduce: true,
        groups: const [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: [Proxy(name: 'Tokyo', type: 'VLESS')],
          ),
          Group(
            type: GroupType.Selector,
            name: groupName,
            all: [
              Proxy(name: 'Osaka A', type: 'VLESS'),
              Proxy(name: 'Osaka B', type: 'Trojan'),
              Proxy(name: 'Tokyo B', type: 'Trojan'),
            ],
          ),
        ],
      );
      if (layout == ProxiesType.list) {
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(type: layout));
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.byTooltip(appLocalizations.search).hitTestable().first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).hitTestable().first,
        'osaka',
      );
      await tester.pumpAndSettle();
      if (layout == ProxiesType.list) {
        await tester.tap(find.byKey(const ValueKey('toggle-group-Second')));
        await tester.pumpAndSettle();
      }
      expect(find.text('Osaka A'), findsOneWidget);
      expect(find.text('Tokyo B'), findsNothing);
      final core = clashCore.clashInterface as _VisualCore;
      final requested = <String>[];
      final batch = Completer<void>();
      core.onDelay = (url, name) async {
        requested.add(name);
        final manual = requested.length > 2;
        if (!manual) await batch.future;
        return jsonEncode(Delay(url: url, name: name, value: manual ? 37 : 96));
      };
      addTearDown(() {
        if (!batch.isCompleted) batch.complete();
        core.onDelay = null;
      });
      await tester.tap(
        layout == ProxiesType.tab
            ? find.byType(DelayTestButton)
            : find.widgetWithIcon(IconButton, Icons.network_ping),
      );
      await tester.pump();
      expect(requested, ['Osaka A', 'Osaka B']);
      await tester.tap(
        find.byKey(const ValueKey('proxy-delay-testing-Second-Osaka A')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(requested, ['Osaka A', 'Osaka B', 'Osaka A']);
      expect(find.text('37 ms'), findsOneWidget);
      await capture(tester, 'proxy-filter-single-${layout.name}');
      batch.complete();
      await tester.pumpAndSettle();
      expect(find.text('37 ms'), findsOneWidget);
      expect(find.text('96 ms'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('proxy latency stays visible until a manual retest', (
    tester,
  ) async {
    const name = 'Tokyo 01';
    await show(
      tester,
      brightness: Brightness.dark,
      size: const Size(390, 844),
      page: PageLabel.proxies,
      reduce: true,
      groups: const [
        Group(
          type: GroupType.Selector,
          name: 'Test group',
          all: [Proxy(name: name, type: 'VLESS')],
        ),
      ],
    );
    final controller = globalState.appController;
    final core = clashCore.clashInterface as _VisualCore;
    final result = Delay(
      url: controller.getRealTestUrl(''),
      name: name,
      value: 88,
    );
    addTearDown(() => core.delayReply = null);
    core.delayReply = Completer<String>();
    await tester.tap(find.byType(DelayTestButton));
    await tester.pump();
    controller.setDelay(result.copyWith(value: -1), background: true);
    core.delayReply!.complete(jsonEncode(result));
    await tester.pumpAndSettle();
    controller.setDelay(result.copyWith(value: 140), background: true);
    controller.setDelay(result.copyWith(value: -1), background: true);
    await tester.pumpAndSettle();
    expect(find.text('88 ms'), findsOneWidget);
    await capture(tester, 'delay-manual-stable');

    core.delayReply = Completer<String>();
    await tester.tap(find.text('88 ms'));
    core.delayReply!.complete(jsonEncode(result.copyWith(value: -1)));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
    await capture(tester, 'delay-manual-timeout');
  });

  testWidgets('script overflow reads undo redo and selection after each edit', (
    tester,
  ) async {
    await show(tester, reduce: true);
    Future<void> settleEditor() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
    }

    const initial = 'const value = 1;';
    Navigator.of(tester.element(find.byType(HomePage))).push(
      MaterialPageRoute(
        builder: (_) => EditorPage(
          title: 'demo.js',
          content: initial,
          languages: const [Language.javaScript],
          onSave: (_, _, _) {},
        ),
      ),
    );
    await settleEditor();
    final editor = find.byType(CodeForge);
    final fallbackEditor = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.expands,
    );
    if (editor.evaluate().isNotEmpty) {
      final controller = tester.widget<CodeForge>(editor).controller!;
      controller.setSelectionImmediately(
        TextSelection.collapsed(offset: initial.length),
      );
      controller.insertAtCurrentCursor('\n// edited');
    } else {
      await tester.tap(fallbackEditor);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.enterText(fallbackEditor, '$initial\n// edited');
    }
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byTooltip(appLocalizations.undo), findsNothing);
    expect(find.byTooltip(appLocalizations.redo), findsNothing);
    await tester.tap(find.byTooltip(appLocalizations.more).last);
    await settleEditor();
    await capture(tester, 'editor-overflow-after-edit');
    await tester.tap(find.text(appLocalizations.undo));
    await settleEditor();
    String currentText() => editor.evaluate().isNotEmpty
        ? tester.widget<CodeForge>(editor).controller!.text
        : tester.widget<TextField>(fallbackEditor).controller!.text;
    expect(currentText(), initial);
    await tester.tap(find.byTooltip(appLocalizations.more).last);
    await settleEditor();
    await tester.tap(find.text(appLocalizations.redo));
    await settleEditor();
    expect(currentText(), '$initial\n// edited');
    if (editor.evaluate().isNotEmpty) {
      final controller = tester.widget<CodeForge>(editor).controller!;
      await tester.tap(find.byTooltip(appLocalizations.more).last);
      await settleEditor();
      await tester.tap(find.text(appLocalizations.selectAll));
      await settleEditor();
      expect(controller.selection.isCollapsed, isFalse);
      await tester.tap(find.byTooltip(appLocalizations.more).last);
      await settleEditor();
      await tester.tap(find.text(appLocalizations.cancelSelectAll));
      await settleEditor();
      expect(controller.selection.isCollapsed, isTrue);
      final finder = tester.widget<CodeForge>(editor).findController!;
      for (final replace in [false, true]) {
        await tester.tap(find.byTooltip(appLocalizations.more).last);
        await settleEditor();
        await tester.tap(
          find
              .text(
                replace ? appLocalizations.replace : appLocalizations.search,
              )
              .last,
        );
        await settleEditor();
        expect(finder.isActive, isTrue);
        expect(finder.isReplaceMode, replace);
        finder.isActive = false;
        await settleEditor();
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'jump picker selects a policy group from GLOBAL without switching the live node',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        groups: const [
          Group(
            type: GroupType.Selector,
            name: 'GLOBAL',
            all: [
              Proxy(name: 'Demo node', type: 'SS'),
              Proxy(name: 'Demo policy', type: 'Selector'),
            ],
          ),
          Group(
            type: GroupType.Selector,
            name: 'Demo policy',
            all: [Proxy(name: 'Demo node', type: 'SS')],
          ),
        ],
      );
      final core = clashCore.clashInterface as _VisualCore;
      core.live = true;
      addTearDown(() => core.live = false);
      String? selected;
      showChainHopPicker(
        context: tester.element(find.byType(HomePage)),
        title: '选择跳板',
        excludeNames: const {},
        allowPolicyGroups: true,
        onSelect: (name) => selected = name,
      );
      await tester.pumpAndSettle();
      core.delayReply = Completer<String>();
      addTearDown(() => core.delayReply = null);
      await tester.tap(find.byTooltip(appLocalizations.startTest));
      await tester.pump();
      core.delayReply!.complete(
        jsonEncode(const Delay(name: 'Demo node', url: '', value: 42)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('42'), findsWidgets);
      await capture(tester, 'hop-picker-policy-groups');
      await tester.tap(
        find
            .descendant(
              of: find.byType(ListView),
              matching: find.text('Demo policy'),
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(selected, 'Demo policy');
      expect(
        (globalState.appController as _VisualController).operation,
        isNull,
      );
      expect(container.read(selectedMapProvider)['GLOBAL'], isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('profile chain picker displays latency in the open dialog', (
    tester,
  ) async {
    final container = await show(tester, reduce: true);
    final core = clashCore.clashInterface as _VisualCore;
    core.live = true;
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: 'Fixture group',
        type: GroupType.Selector,
        all: [Proxy(name: 'Fixture relay', type: 'ss')],
      ),
    ];
    core.configRead = Completer<Result>()
      ..complete(
        Result.success(<String, dynamic>{
          'proxies': [
            {'name': 'Fixture relay', 'type': 'ss'},
          ],
        }),
      );
    core.delayReply = Completer<String>();
    addTearDown(() {
      core.live = false;
      core.configRead = null;
      core.delayReply = null;
    });
    ProfileChainDialog.show(
      tester.element(find.byType(HomePage)),
      container.read(currentProfileProvider)!,
    );
    await tester.pump(const Duration(milliseconds: 300));
    final pre = find.text(appLocalizations.preProxyOptionNone);
    for (var i = 0; i < 100 && pre.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    await tester.ensureVisible(pre);
    await tester.tap(pre);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hop-delay-test')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    core.delayReply!.complete(
      jsonEncode(const Delay(name: 'Fixture relay', url: '', value: 62)),
    );
    await tester.pumpAndSettle();
    expect(
      container
          .read(delayDataSourceProvider)
          .values
          .any((measurements) => measurements['Fixture relay'] == 62),
      isTrue,
    );
    final nodeRow = find
        .ancestor(
          of: find.text('Fixture relay'),
          matching: find.byType(InkWell),
        )
        .first;
    expect(
      find.descendant(of: nodeRow, matching: find.text('62 ms')),
      findsOneWidget,
    );
    await capture(tester, 'profile-chain-picker-latency');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'profile pickers retain WARP entry and exit outside live GLOBAL',
    (tester) async {
      final container = await show(tester, reduce: true);
      await tester.runAsync(() => warpManager.init());
      final previous = warpManager.config;
      final previousPath = WarpManager.configFilePathOverride;
      WarpManager.configFilePathOverride =
          '${Directory.systemTemp.path}/fluxora-warp-picker-$pid.json';
      await tester.runAsync(
        () => warpManager.updateConfig(
          (c) => c.copyWith(privateKey: 'fixture-key'),
          reloadCore: false,
        ),
      );
      addTearDown(() async {
        await warpManager.updateConfig((_) => previous, reloadCore: false);
        await File(WarpManager.configFilePathOverride!).delete();
        WarpManager.configFilePathOverride = previousPath;
      });
      final core = clashCore.clashInterface as _VisualCore;
      core.configRead = Completer<Result>()
        ..complete(
          Result.success(<String, dynamic>{
            'proxies': [
              {'name': 'Fixture relay', 'type': 'ss'},
            ],
          }),
        );
      addTearDown(() => core.configRead = null);
      ProfileChainDialog.show(
        tester.element(find.byType(HomePage)),
        container.read(currentProfileProvider)!,
      );
      await tester.pump(const Duration(milliseconds: 300));
      for (
        var i = 0;
        i < 15 &&
            find.text(appLocalizations.preProxyOptionNone).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      await tester.ensureVisible(
        find.text(appLocalizations.preProxyOptionNone).first,
      );
      await tester.tap(find.text(appLocalizations.preProxyOptionNone).first);
      await tester.pumpAndSettle();
      expect(find.text('WARP 入口'), findsOneWidget);
      await capture(tester, 'profile-warp-entry-picker');
      await tester.tap(find.text('WARP 入口'));
      await tester.pumpAndSettle();
      final landing = find.text(appLocalizations.landingProxyOptionNone).last;
      await tester.ensureVisible(landing);
      await tester.tap(landing);
      await tester.pumpAndSettle();
      expect(find.text('WARP 出口'), findsOneWidget);
      await capture(tester, 'profile-warp-exit-picker');
      await tester.tap(find.text('WARP 出口'));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchCard), findsNothing);
      expect(find.text('WARP 出口'), findsWidgets);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'auto-hide dock follows vertical drags and reappears on scroll back',
    (tester) async {
      final container = await show(
        tester,
        page: PageLabel.proxies,
        reduce: true,
        groups: [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: [
              for (var index = 1; index <= 40; index++)
                Proxy(name: '节点 $index', type: 'SS'),
            ],
          ),
        ],
      );
      final navigator = Navigator.of(tester.element(find.byType(HomePage)));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: ThemeView()),
        ),
      );
      await tester.pumpAndSettle();
      final setting = find.text('自动隐藏导航栏');
      await tester.ensureVisible(setting);
      await tester.tap(setting);
      await tester.pumpAndSettle();
      expect(
        container.read(themeSettingProvider).autoHideNavigationBar,
        isTrue,
      );
      await capture(tester, 'auto-hide-dock-setting');
      navigator.pop();
      await tester.pumpAndSettle();
      final dock = find.byType(AuroraBottomNavBar);
      final shownY = tester.getTopLeft(dock).dy;
      await capture(tester, 'auto-hide-dock-visible');
      await tester.dragFrom(const Offset(170, 460), const Offset(0, -235));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(dock).dy, greaterThan(shownY));
      await capture(tester, 'auto-hide-dock-hidden');
      await tester.dragFrom(const Offset(170, 375), const Offset(0, 160));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(dock).dy, shownY);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('Snell v6 form exposes its mode in place of simple obfuscation', (
    tester,
  ) async {
    final container = await show(
      tester,
      size: const Size(390, 844),
      reduce: true,
    );
    ProfileNodesView.proxiesOverrideForTest = const [];
    addTearDown(() => ProfileNodesView.proxiesOverrideForTest = null);
    Navigator.of(tester.element(find.byType(HomePage))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProfileNodesView(profile: container.read(currentProfileProvider)!),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.manualEntry));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<ManualProtocol>));
    await tester.pumpAndSettle();
    final snell = find.text('Snell').last;
    await tester.ensureVisible(snell);
    await tester.tap(snell);
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.obfsModeLabel), findsOneWidget);
    await capture(tester, 'snell-v4-form');
    final versionPicker = find.byType(DropdownButton<int>);
    await tester.ensureVisible(versionPicker);
    await tester.tap(versionPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('6').last);
    await tester.pumpAndSettle();
    expect(find.text('Snell v6 模式'), findsOneWidget);
    expect(find.text(appLocalizations.obfsModeLabel), findsNothing);
    await capture(tester, 'snell-v6-form');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'logs filter by source and module and prepare an AI query without secrets',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        size: const Size(320, 740),
      );
      const logs = [
        Log(
          logLevel: LogLevel.debug,
          payload: '[Adapter] Loaded',
          dateTime: '2000-01-01 11:59:59',
        ),
        Log(
          logLevel: LogLevel.info,
          payload: '[TCP] Connection established',
          dateTime: '2000-01-01 12:00:00',
        ),
        Log(
          logLevel: LogLevel.error,
          payload: '[DNS Server] Resolver failed token=sample-secret',
          dateTime: '2000-01-01 12:00:01',
        ),
      ];
      container
          .read(logsProvider.notifier)
          .addLog(Log.app('Local settings saved'));
      Navigator.of(tester.element(find.byType(HomePage))).push(
        MaterialPageRoute<void>(
          builder: (_) => LogsView(historyLoader: () async => logs),
        ),
      );
      await tester.pumpAndSettle();
      await capture(tester, 'logs-all-categories');
      await tester.tap(find.widgetWithText(ChoiceChip, appLocalizations.app));
      await tester.pumpAndSettle();
      expect(find.text('Local settings saved'), findsOneWidget);
      expect(find.text('Connection established'), findsNothing);
      final categoryStrip = find.byKey(const ValueKey('log-category-strip'));
      final dnsFilter = find.widgetWithText(ChoiceChip, 'DNS');
      expect(dnsFilter.hitTestable(), findsNothing);
      await tester.drag(categoryStrip, const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tester.tap(dnsFilter);
      await tester.pumpAndSettle();
      expect(find.text('Connection established'), findsNothing);
      expect(container.read(logsCategoryFilterProvider), 'DNS');
      await capture(tester, 'logs-dns-filter-narrow');
      const safeMessage = 'Resolver failed [REDACTED]';
      expect(find.textContaining('sample-secret'), findsNothing);
      await tester.tap(find.text(safeMessage));
      await tester.pumpAndSettle();
      // The selectable detail is also the source for clipboard actions.
      final detail = find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == '[DNS Server] $safeMessage',
      );
      expect(detail, findsOneWidget);
      expect(find.textContaining('sample-secret'), findsNothing);
      await tester.tap(find.text('AI 搜索'));
      await tester.pumpAndSettle();
      final input = find.descendant(
        of: find.byType(InputDialog),
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(input).controller.text,
        'Mihomo error dns resolver',
      );
      await capture(tester, 'logs-ai-query-preview');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'connections merge history with live rows and filter by protocol',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        size: const Size(360, 760),
        brightness: Brightness.light,
      );
      TrackerInfo tracker(String id, String type) => TrackerInfo(
        id: id,
        start: DateTime(2026, 11, 18),
        metadata: Metadata(
          host: '$id.example.test',
          network: type,
          destinationPort: '443',
        ),
        chains: const ['DIRECT'],
        rule: 'Match',
        rulePayload: '',
      );
      final tcp = tracker('active', 'tcp');
      final udp = tracker('finished', 'udp');
      final core = clashCore.clashInterface as _VisualCore;
      core.live = true;
      core.connections = [tcp, udp];
      addTearDown(() {
        core.live = false;
        core.connections = [];
      });
      Navigator.of(tester.element(find.byType(HomePage))).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const RequestsConnectionsView(startOnConnections: true),
        ),
      );
      await tester.pumpAndSettle();
      container.read(requestsProvider.notifier).addRequest(udp);
      await tester.pump();
      await tester.tap(
        find.widgetWithText(ChoiceChip, appLocalizations.filterAll),
      );
      await tester.pump();
      final activeEndpoint = find.text('active.example.test:443');
      final closedEndpoint = find.text('finished.example.test:443');
      expect(activeEndpoint, findsOneWidget);
      expect(closedEndpoint, findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
      await capture(tester, 'connections-all-deduplicated');
      final categoryStrip = find.byKey(
        const ValueKey('connection-category-strip'),
      );
      final udpFilter = find.widgetWithText(ChoiceChip, 'UDP');
      expect(udpFilter.hitTestable(), findsNothing);
      await tester.drag(
        categoryStrip,
        const Offset(-240, 0),
        kind: ui.PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.tap(udpFilter);
      await tester.pumpAndSettle();
      expect(activeEndpoint, findsNothing);
      expect(closedEndpoint, findsOneWidget);
      expect(find.byIcon(Icons.block), findsNothing);
      await capture(tester, 'connections-udp-filter');
      await tester.tap(udpFilter);
      await tester.pumpAndSettle();
      expect(activeEndpoint, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  for (final size in [const Size(390, 844), const Size(1200, 820)]) {
    for (final brightness in Brightness.values) {
      for (final entry in ['tab', 'list', 'nested', 'hidden']) {
        testWidgets(
          'policy group long press $entry ${size.width.toInt()} $brightness',
          (tester) async {
            const groupName = '子策略组';
            const first = '东京测试节点';
            const second = '新加坡测试节点';
            const url = 'https://probe.example.test/generate_204';
            final container = await show(
              tester,
              size: size,
              brightness: brightness,
              page: PageLabel.proxies,
              reduce: true,
              groups: [
                const Group(
                  name: '节点选择',
                  type: GroupType.Selector,
                  all: [Proxy(name: groupName, type: 'Selector')],
                ),
                Group(
                  name: groupName,
                  type: GroupType.Selector,
                  hidden: entry == 'hidden',
                  testUrl: url,
                  all: const [
                    Proxy(name: first, type: 'VLESS'),
                    Proxy(name: second, type: 'Trojan'),
                  ],
                ),
              ],
            );
            if (entry == 'list') {
              container
                  .read(proxiesStyleSettingProvider.notifier)
                  .updateState(
                    (state) => state.copyWith(type: ProxiesType.list),
                  );
            }
            final effectiveUrl = container.read(getRealTestUrlProvider(url));
            container
                .read(delayDataSourceProvider.notifier)
                .setDelay(Delay(url: effectiveUrl, name: first, value: 88));
            await tester.pumpAndSettle();
            final target = switch (entry) {
              'tab' => find.ancestor(
                of: find.text(groupName),
                matching: find.byType(Tab),
              ),
              'list' => find.byKey(const ValueKey('header_$groupName')),
              _ => find.ancestor(
                of: find.text(groupName),
                matching: find.byType(ProxyCard),
              ),
            };
            await tester.longPress(target.first);
            await tester.pumpAndSettle();
            final card = find.byType(SwitchCard);
            expect(card, findsOneWidget);
            Finder inCard(Finder finder) =>
                find.descendant(of: card, matching: finder);
            expect(inCard(find.text(first)), findsOneWidget);
            expect(inCard(find.text(second)), findsOneWidget);
            expect(inCard(find.text('88 ms')), findsOneWidget);
            expect(
              container.read(currentProfileProvider)!.currentGroupName,
              '节点选择',
            );
            await capture(
              tester,
              'policy-$entry-${size.width.toInt()}-${brightness.name}',
            );

            final core = clashCore.clashInterface as _VisualCore;
            final requested = <String>[];
            final pending = Completer<void>();
            core.live = true;
            core.onDelay = (actualUrl, name) async {
              expect(actualUrl, effectiveUrl);
              requested.add(name);
              await pending.future;
              return jsonEncode(Delay(url: actualUrl, name: name, value: 62));
            };
            addTearDown(() {
              if (!pending.isCompleted) pending.complete();
              core.onDelay = null;
              core.live = false;
            });
            await tester.tap(
              inCard(find.byTooltip(appLocalizations.startTest)),
            );
            await tester.pump();
            expect(requested, unorderedEquals([first, second]));
            expect(
              inCard(find.byType(CircularProgressIndicator)),
              findsWidgets,
            );
            pending.complete();
            await tester.pumpAndSettle();
            expect(inCard(find.text('62 ms')), findsNWidgets(2));
            requested.clear();
            await tester.longPress(inCard(find.text(first)));
            await tester.pumpAndSettle();
            expect(requested, [first]);

            final controller = globalState.appController as _VisualController;
            controller.proxyReply = Completer<void>()..complete();
            await tester.tap(inCard(find.text(second)));
            await tester.pumpAndSettle();
            expect(container.read(selectedMapProvider)[groupName], second);
            if (entry == 'tab') {
              globalState.navigatorKey.currentState!.pop();
              await tester.pumpAndSettle();
              await tester.tap(target.first);
              await tester.pumpAndSettle();
              expect(
                container.read(currentProfileProvider)!.currentGroupName,
                groupName,
              );
              expect(find.byType(SwitchCard), findsNothing);
            }
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets('node details from long press $brightness', (tester) async {
      const name = '东京 · 高速线路 01';
      final narrow = brightness == Brightness.light;
      final container = await show(
        tester,
        brightness: brightness,
        size: narrow ? const Size(340, 690) : const Size(390, 844),
        textScale: narrow ? 1.2 : 1,
        page: PageLabel.proxies,
        reduce: true,
        surfaceStyle: FluxoraSurfaceStyle.liquid,
        groups: const [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: [Proxy(name: name, type: 'VLESS')],
          ),
        ],
      );
      final url = globalState.appController.getRealTestUrl(
        container.read(getRealTestUrlProvider()),
      );
      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(Delay(url: url, name: name, value: 88));
      final core = clashCore.clashInterface as _VisualCore;
      core.configRead = Completer<Result>()
        ..complete(
          Result.success(<String, dynamic>{
            'proxies': [
              {
                'name': name,
                'type': 'VLESS',
                'server': 'edge-routing-tokyo.example.invalid',
                'port': 443,
                'tls': true,
                'reality-opts': {'private-key': 'abcdefghijklmxyz'},
                'headers': {
                  'Authorization': 'Bearer fixture-sensitive-token',
                  'Cookie': 'session=fixture-sensitive-cookie',
                },
              },
            ],
          }),
        );
      addTearDown(() => core.configRead = null);
      await tester.pumpAndSettle();
      await tester.longPress(find.text(name));
      await tester.pump(const Duration(milliseconds: 300));
      final dialog = find.byType(GlassAlertDialog);
      expect(dialog, findsOneWidget);
      final loading = find.descendant(
        of: dialog,
        matching: find.byType(LinearProgressIndicator),
      );
      for (var i = 0; i < 15 && loading.evaluate().isNotEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      expect(loading, findsNothing);
      Finder inDialog(Finder child) =>
          find.descendant(of: dialog, matching: child);
      expect(dialog, findsOneWidget);
      expect(inDialog(find.text('VLESS')), findsOneWidget);
      expect(inDialog(find.text('88 ms')), findsOneWidget);
      expect(
        inDialog(find.text('edge-routing-tokyo.example.invalid')),
        findsOneWidget,
      );
      expect(inDialog(find.text('reality-opts')), findsNothing);
      await capture(tester, 'node-details-${brightness.name}');
      await tester.tap(inDialog(find.text(appLocalizations.advancedSettings)));
      await tester.pumpAndSettle();
      expect(inDialog(find.text('reality-opts')), findsOneWidget);
      expect(inDialog(find.textContaining('ab****yz')), findsOneWidget);
      expect(inDialog(find.textContaining('abcdefghijklmxyz')), findsNothing);
      expect(
        inDialog(find.textContaining('Bearer fixture-sensitive-token')),
        findsNothing,
      );
      expect(
        inDialog(find.textContaining('session=fixture-sensitive-cookie')),
        findsNothing,
      );
      expect(inDialog(find.textContaining('Be****en')), findsOneWidget);
      await capture(tester, 'node-details-expanded-${brightness.name}');
      await tester.tap(inDialog(find.text(appLocalizations.nodeDetailClose)));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'picker locates the current node without changing it with motion off',
    (tester) async {
      final group = Group(
        type: GroupType.Selector,
        name: '节点选择',
        now: '节点 55',
        all: [for (var i = 0; i < 60; i++) Proxy(name: '节点 $i', type: 'VLESS')],
      );
      final container = await show(tester, reduce: true, groups: [group]);
      final profile = container.read(currentProfileProvider)!;
      container
          .read(profilesProvider.notifier)
          .setProfile(profile.copyWith(selectedMap: {'节点选择': '节点 55'}));
      await tester.pump();
      showNotificationSwitchCard(tester.element(find.byType(HomePage)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('switch-card-locate')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(SwitchCard),
          matching: find.text('节点 55'),
        ),
        findsOneWidget,
      );
      expect(container.read(selectedMapProvider)['节点选择'], '节点 55');
      expect(tester.takeException(), isNull);
      await capture(tester, 'switch-card-located');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('liquid dock stretches under drag and switches on release', (
    tester,
  ) async {
    final container = await show(
      tester,
      surfaceStyle: FluxoraSurfaceStyle.liquid,
      dashboardWidgets: [DashboardWidget.startButton],
    );
    final lens = find.byKey(const ValueKey('aurora-dock-lens'));
    final rest = tester.getRect(lens);
    final drag = await tester.startGesture(rest.center);
    await tester.pump(const Duration(milliseconds: 510));
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getRect(lens).top, lessThan(rest.top));
    expect(tester.getRect(lens).bottom, greaterThan(rest.bottom));
    await drag.moveBy(const Offset(42, 0));
    await drag.moveBy(const Offset(105, 0));
    await tester.pump();
    expect(tester.getRect(lens).width, greaterThan(rest.width));
    expect(tester.getCenter(lens).dx, greaterThan(rest.center.dx + 80));
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    await capture(tester, 'liquid-dock-drag');
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.getRect(lens), rest);
    final nextDrag = await tester.startGesture(rest.center);
    await nextDrag.moveBy(const Offset(42, 0));
    await nextDrag.moveBy(const Offset(120, 0));
    await nextDrag.up();
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.profiles);
    expect(tester.getSize(lens).width, rest.width);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'script editor font controls preview and commit without editing content $brightness',
      (tester) async {
        await show(
          tester,
          brightness: brightness,
          dashboardWidgets: [DashboardWidget.startButton],
        );
        final content = List.generate(
          160,
          (i) => 'const route$i = { name: "Singapore $i", port: 443 };',
        ).join('\n');
        Navigator.of(tester.element(find.byType(HomePage))).push(
          MaterialPageRoute(
            builder: (_) => EditorPage(
              title: '路由脚本.js',
              content: content,
              languages: const [Language.javaScript],
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await capture(tester, 'editor-script-${brightness.name}');
        await tester.tap(find.byTooltip(appLocalizations.more).last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.textContaining('字体大小').first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        final slider = find.descendant(
          of: find.bySubtype<AlertDialog>(),
          matching: find.byType(Slider),
        );
        await tester.drag(slider, const Offset(35, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await capture(tester, 'editor-font-${brightness.name}');
        await tester.tap(find.text(appLocalizations.confirm));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        if (find.byType(CodeForge).evaluate().isNotEmpty) {
          final editor = tester.widget<CodeForge>(find.byType(CodeForge));
          expect(editor.zoom, greaterThan(1));
          expect(editor.controller!.text, content);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  for (final expanded in [false, true]) {
    testWidgets(
      'many strategy groups remain reachable above the dock expanded=$expanded',
      (tester) async {
        final groups = [
          for (var i = 0; i < 24; i++)
            Group(
              type: i.isEven ? GroupType.URLTest : GroupType.Selector,
              name: '策略组 $i',
              now: '节点 $i',
              all: [Proxy(name: '节点 $i', type: 'VLESS')],
            ),
        ];
        final container = await show(
          tester,
          size: const Size(320, 740),
          textScale: 2,
          page: PageLabel.proxies,
          reduce: true,
          groups: groups,
        );
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((s) => s.copyWith(type: ProxiesType.list));
        final profile = container.read(currentProfileProvider)!;
        container
            .read(profilesProvider.notifier)
            .setProfile(
              profile.copyWith(
                unfoldSet: expanded ? groups.map((g) => g.name).toSet() : {},
              ),
            );
        await tester.pumpAndSettle();
        final scrollable = find
            .descendant(
              of: find.byType(ProxiesListView),
              matching: find.byType(Scrollable),
            )
            .first;
        final position = tester.state<ScrollableState>(scrollable).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        final last = find.byKey(const ValueKey('header_策略组 23'));
        expect(last, findsOneWidget);
        final dockTop = tester.getTopLeft(find.byType(AuroraBottomNavBar)).dy;
        expect(tester.getBottomRight(last).dy, lessThanOrEqualTo(dockTop));
        if (expanded) {
          final node = find.byKey(const ValueKey('策略组 23.节点 23'));
          expect(tester.getBottomRight(node).dy, lessThanOrEqualTo(dockTop));
        }
        expect(tester.takeException(), isNull);
        await capture(tester, 'groups-last-expanded-$expanded');
        await tester.tap(find.byKey(const ValueKey('toggle-group-策略组 23')));
        await tester.pumpAndSettle();
        expect(container.read(unfoldSetProvider).contains('策略组 23'), !expanded);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'proxy list content returns after inactive-page memory eviction',
    (tester) async {
      const node = '东京 · 高速线路 01';
      final container = await show(
        tester,
        page: PageLabel.proxies,
        reduce: true,
        groups: const [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: [Proxy(name: node, type: 'VLESS')],
          ),
        ],
      );
      container
          .read(proxiesStyleSettingProvider.notifier)
          .updateState((state) => state.copyWith(type: ProxiesType.list));
      final profile = container.read(currentProfileProvider)!;
      container
          .read(profilesProvider.notifier)
          .setProfile(profile.copyWith(unfoldSet: const {'节点选择'}));
      await tester.pumpAndSettle();

      expect(find.text(node), findsOneWidget);
      globalState.appController.toPage(PageLabel.dashboard);
      await tester.pumpAndSettle();
      tester.binding.handleMemoryPressure();
      await tester.pumpAndSettle();
      globalState.appController.toPage(PageLabel.proxies);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('toggle-group-节点选择')), findsOneWidget);
      expect(find.byKey(const ValueKey('节点选择.$node')), findsOneWidget);
      expect(find.text(node), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'proxies-list-memory-pressure-return');
    },
  );

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1200.0]) {
      testWidgets(
        'list icon styles preserve group content ${brightness.name} $width',
        (tester) async {
          const node = '东京 · 高速线路 01';
          const nodes = [Proxy(name: node, type: 'VLESS')];
          const group = Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: nodes,
          );
          const customIcon = 'asset://assets/images/platforms/apple.svg';
          final container = await show(
            tester,
            brightness: brightness,
            size: Size(width, 844),
            page: PageLabel.proxies,
            reduce: true,
            groups: const [
              group,
              Group(
                type: GroupType.URLTest,
                name: '自动选择',
                now: node,
                all: nodes,
              ),
              Group(
                type: GroupType.Fallback,
                name: '故障转移',
                now: node,
                all: nodes,
              ),
              Group(type: GroupType.LoadBalance, name: '负载均衡', all: nodes),
              Group(
                type: GroupType.Selector,
                name: '流媒体',
                icon: customIcon,
                all: nodes,
              ),
            ],
          );
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  type: ProxiesType.list,
                  iconStyle: ProxiesIconStyle.standard,
                ),
              );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'standard icon style');
          final defaultIcon = find.byKey(
            const ValueKey('change-group-icon-节点选择'),
          );
          expect(
            find.descendant(
              of: defaultIcon,
              matching: find.byIcon(IconsExt.target),
            ),
            findsOneWidget,
          );
          expect(find.byIcon(Icons.add_photo_alternate_outlined), findsNothing);
          expect(
            tester
                .widget<CommonTargetIcon>(
                  find.descendant(
                    of: find.byKey(const ValueKey('change-group-icon-流媒体')),
                    matching: find.byType(CommonTargetIcon),
                  ),
                )
                .src,
            customIcon,
          );
          await capture(
            tester,
            'proxies-list-standard-${brightness.name}-${width.toInt()}',
          );
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(iconStyle: ProxiesIconStyle.icon),
              );
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: defaultIcon,
              matching: find.byIcon(IconsExt.target),
            ),
            findsOneWidget,
          );
          await capture(
            tester,
            'proxies-list-icon-only-${brightness.name}-${width.toInt()}',
          );
          final profile = container.read(currentProfileProvider)!;
          container
              .read(profilesProvider.notifier)
              .setProfile(profile.copyWith(unfoldSet: const {'节点选择'}));
          await tester.pumpAndSettle();

          expect(find.text('节点选择'), findsOneWidget);
          expect(find.text(node), findsOneWidget);
          expect(find.byType(ErrorWidget), findsNothing);
          expect(
            find.byKey(const ValueKey('change-group-icon-节点选择')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(iconStyle: ProxiesIconStyle.none),
              );
          await tester.pumpAndSettle();
          expect(defaultIcon, findsNothing);
          expect(find.text('节点选择'), findsOneWidget);
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(iconStyle: ProxiesIconStyle.icon),
              );
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(const ValueKey('change-group-icon-节点选择')),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.byType(IconLibraryView), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'navigation lens moves continuously to a tapped nonadjacent tab',
    (tester) async {
      final container = await show(
        tester,
        dashboardWidgets: [DashboardWidget.startButton],
      );
      final lens = find.byKey(const ValueKey('aurora-dock-lens'));
      final before = tester.getCenter(lens).dx;
      await capture(tester, 'motion-lens/000');
      await tester.tap(
        find
            .descendant(
              of: find.byType(AuroraBottomNavBar),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final middle = tester.getCenter(lens).dx;
      expect(middle, greaterThan(before));
      await capture(tester, 'motion-lens/001');
      for (var i = 2; i <= 8; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        await capture(tester, 'motion-lens/${i.toString().padLeft(3, '0')}');
      }
      expect(tester.getCenter(lens).dx, greaterThan(middle));
      expect(container.read(currentPageLabelProvider), PageLabel.tools);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  for (final brightness in Brightness.values) {
    for (final size in [const Size(390, 844), const Size(1280, 850)]) {
      testWidgets(
        'legacy theme opens Fluxora settings without a theme picker $brightness $size',
        (tester) async {
          final expected = ThemeProps(
            useHarmonyFont: true,
            themeMode: brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            colorSource: ColorSource.custom,
            primaryColor: 0xFFAB391C,
            primaryColors: const [0xFFAB391C],
            surfaceStyle: FluxoraSurfaceStyle.liquid,
            glassIntensity: .8,
            glassClarity: .7,
            motionIntensity: .6,
          );
          final legacy =
              jsonDecode(jsonEncode(expected)) as Map<String, dynamic>
                ..['visualStyle'] = 'obsidian';
          final container = await show(
            tester,
            brightness: brightness,
            size: size,
            themeProps: ThemeProps.safeFromJson(legacy),
            dashboardWidgets: [
              DashboardWidget.startButton,
              DashboardWidget.networkSpeed,
              DashboardWidget.trafficUsage,
            ],
          );
          final suffix = size.width > 1000 ? '-desktop' : '';
          await capture(tester, 'migrated-home-${brightness.name}$suffix');
          container.read(currentPageLabelProvider.notifier).value =
              PageLabel.tools;
          await tester.pumpAndSettle();
          await tester.tap(find.text(appLocalizations.theme).first);
          await tester.pumpAndSettle();
          expect(find.byType(ThemeView), findsOneWidget);
          expect(find.byKey(const ValueKey('visual-obsidian')), findsNothing);
          expect(find.byKey(const ValueKey('visual-fluxora')), findsNothing);
          expect(find.text('曜石玻璃'), findsNothing);
          expect(find.text('Obsidian glass'), findsNothing);
          expect(container.read(themeSettingProvider), expected);
          await capture(tester, 'migrated-theme-${brightness.name}$suffix');

          final mode = find.byKey(const ValueKey('theme-mode-system'));
          await tester.ensureVisible(mode);
          await tester.tap(mode);
          await tester.pumpAndSettle();
          final reduced = find.byKey(const ValueKey('surface-style-reduced'));
          await tester.ensureVisible(reduced);
          await tester.tap(reduced);
          await tester.pumpAndSettle();
          final motion = find.byKey(const ValueKey('motion-off'));
          await tester.ensureVisible(motion);
          await tester.tap(motion);
          await tester.pumpAndSettle();
          final brand = find.widgetWithText(
            ChoiceChip,
            AppIdentity.displayName,
          );
          await tester.ensureVisible(brand);
          await tester.tap(brand);
          await tester.pumpAndSettle();
          expect(
            container.read(themeSettingProvider),
            expected.copyWith(
              themeMode: ThemeMode.system,
              surfaceStyle: FluxoraSurfaceStyle.reduced,
              motionStyle: FluxoraMotionStyle.off,
              colorSource: ColorSource.fluxora,
              primaryColor: defaultPrimaryColor,
            ),
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'liquid reference surfaces across lists and menus $brightness',
      (tester) async {
        for (final page in [
          PageLabel.dashboard,
          PageLabel.proxies,
          PageLabel.profiles,
          PageLabel.tools,
        ]) {
          await show(
            tester,
            brightness: brightness,
            page: page,
            surfaceStyle: FluxoraSurfaceStyle.liquid,
            groups: [
              Group(
                type: GroupType.Selector,
                name: '节点选择',
                all: const [
                  Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
                  Proxy(name: '新加坡 · 长名称节点用于验证窄屏显示 02', type: 'Trojan'),
                  Proxy(name: '法兰克福 03', type: 'Shadowsocks'),
                ],
              ),
            ],
          );
          await capture(tester, 'reference-${page.name}-${brightness.name}');
          if (page == PageLabel.dashboard) {
            expect(find.byType(StartButton), findsOneWidget);
            await tester.tap(
              find.byKey(const ValueKey('connection-node-picker')),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 500));
            expect(
              find.descendant(
                of: find.byType(SwitchCard),
                matching: find.byType(LiquidBackdrop),
              ),
              findsOneWidget,
            );
            await capture(tester, 'reference-node-menu-${brightness.name}');
            Navigator.of(tester.element(find.byType(SwitchCard))).pop();
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 500));
          }
          if (page == PageLabel.proxies) {
            expect(
              find.descendant(
                of: find.byType(AppBar),
                matching: find.byIcon(Icons.folder_open_outlined),
              ),
              findsNothing,
            );
            await tester.tap(find.byTooltip(appLocalizations.more).first);
            await tester.pumpAndSettle();
            expect(find.text(appLocalizations.switchProxy), findsNothing);
            expect(find.text(appLocalizations.settings), findsOneWidget);
            await capture(tester, 'reference-proxy-menu-${brightness.name}');
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }
      },
    );

    testWidgets(
      'compact locked computed nodes keep names and latency readable $brightness',
      (tester) async {
        const name = '新加坡 · 专线连接 01';
        final container = await show(
          tester,
          brightness: brightness,
          size: const Size(320, 740),
          page: PageLabel.proxies,
          reduce: true,
          groups: [
            Group(
              type: GroupType.URLTest,
              name: '自动选择',
              now: name,
              all: const [
                Proxy(name: name, type: 'VLESS'),
                Proxy(name: '东京 · 高速线路 02', type: 'Trojan'),
                Proxy(name: '法兰克福 03', type: 'Shadowsocks'),
              ],
            ),
          ],
        );
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(
                cardType: ProxyCardType.min,
                layout: ProxiesLayout.tight,
              ),
            );
        final profile = container.read(currentProfileProvider)!;
        container
            .read(profilesProvider.notifier)
            .setProfile(profile.copyWith(selectedMap: {'自动选择': name}));
        final url = globalState.appController.getRealTestUrl(
          container.read(getRealTestUrlProvider()),
        );
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(Delay(url: url, name: name, value: 88));
        await tester.pumpAndSettle();
        expect(find.text('88 ms'), findsOneWidget);
        expect(find.byIcon(Icons.lock_rounded), findsWidgets);
        expect(tester.takeException(), isNull);
        await capture(tester, 'compact-locked-${brightness.name}');
      },
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets('node card layout gallery $brightness', (tester) async {
      const nodes = [
        Proxy(name: '香港 · 家宽住宅 IP 01', type: 'AnyTLS'),
        Proxy(name: '台湾 · 住宅线路 02', type: 'AnyTLS'),
        Proxy(name: '东京 · 低延迟线路 03', type: 'VLESS'),
        Proxy(name: '新加坡 · 备用线路 04', type: 'Trojan'),
        Proxy(name: '剩余流量：280.18 GB · 已用 19.82 GB', type: 'Shadowsocks'),
        Proxy(name: '到期：2027年01月01日', type: 'AnyTLS'),
        Proxy(name: '🇭🇰', type: 'AnyTLS'),
        Proxy(name: '洛杉矶 · 长名称节点用于验证内容截断 08', type: 'Hysteria2'),
        Proxy(name: '法兰克福 · 高速线路 09', type: 'VLESS'),
      ];
      final container = await show(
        tester,
        brightness: brightness,
        page: PageLabel.proxies,
        surfaceStyle: FluxoraSurfaceStyle.liquid,
        groups: [
          Group(
            type: GroupType.URLTest,
            name: '自动选择',
            now: nodes.first.name,
            all: nodes,
          ),
        ],
      );
      final url = globalState.appController.getRealTestUrl(
        container.read(getRealTestUrlProvider()),
      );
      for (var i = 0; i < nodes.length; i++) {
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(
              Delay(
                url: url,
                name: nodes[i].name,
                value: [88, 383, -1, 0, 245, 382, 149, 1201, 251][i],
              ),
            );
      }
      for (final layout in ProxiesLayout.values) {
        for (final cardType in ProxyCardType.values) {
          container
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (s) => s.copyWith(layout: layout, cardType: cardType),
              );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: '$layout $cardType');
          await capture(
            tester,
            'nodes-${brightness.name}-${layout.name}-${cardType.name}',
          );
        }
      }
      // Automatic selection gets its own marker, never the manual-lock mark.
      expect(find.byTooltip('自动选中'), findsWidgets);
      expect(find.byTooltip('已锁定 · 再次点击恢复自动'), findsNothing);
      (globalState.appController as _VisualController).proxyReply =
          Completer<void>()..complete();
      await tester.tap(find.byType(FluxoraProxyTile).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(container.read(selectedMapProvider)['自动选择'], nodes.first.name);
      container
          .read(proxiesStyleSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              layout: ProxiesLayout.tight,
              cardType: ProxyCardType.min,
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byTooltip('已锁定 · 再次点击恢复自动'), findsOneWidget);
      expect(find.text('88 ms'), findsWidgets);
      expect(find.text('AnyTLS'), findsWidgets);
      await capture(tester, 'nodes-${brightness.name}-locked-tight');
      container
          .read(proxiesStyleSettingProvider.notifier)
          .updateState((s) => s.copyWith(type: ProxiesType.list));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      await capture(tester, 'nodes-${brightness.name}-list-locked');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      for (final size in [const Size(320, 780), const Size(1280, 850)]) {
        final scene = await show(
          tester,
          size: size,
          textScale: size.width < 400 ? 1.4 : 1,
          brightness: brightness,
          page: PageLabel.proxies,
          surfaceStyle: FluxoraSurfaceStyle.liquid,
          groups: [
            Group(
              type: GroupType.URLTest,
              name: '自动选择',
              now: nodes.first.name,
              all: nodes,
            ),
          ],
        );
        scene
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((s) => s.copyWith(layout: ProxiesLayout.tight));
        final testUrl = globalState.appController.getRealTestUrl(
          scene.read(getRealTestUrlProvider()),
        );
        for (final node in nodes) {
          scene
              .read(delayDataSourceProvider.notifier)
              .setDelay(Delay(url: testUrl, name: node.name, value: 383));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        if (size.width == 320) expect(scene.read(getProxiesColumnsProvider), 2);
        await capture(tester, 'nodes-${brightness.name}-${size.width.toInt()}');
        scene
            .read(themeSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(surfaceStyle: FluxoraSurfaceStyle.classic),
            );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await capture(
          tester,
          'nodes-classic-${brightness.name}-${size.width.toInt()}',
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }

  testWidgets('node display settings preview follows size and layout choices', (
    tester,
  ) async {
    final container = await show(
      tester,
      page: PageLabel.proxies,
      surfaceStyle: FluxoraSurfaceStyle.liquid,
      groups: [
        Group(
          type: GroupType.Selector,
          name: '节点选择',
          all: const [Proxy(name: '香港 · 住宅线路 01', type: 'VLESS')],
        ),
      ],
    );
    await tester.tap(find.byTooltip(appLocalizations.more).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.settings));
    await tester.pumpAndSettle();
    final preview = find.byKey(const ValueKey('proxy-card-preview'));
    expect(preview, findsOneWidget);
    expect(
      find.ancestor(of: preview, matching: find.byType(LiquidBackdrop)),
      findsOneWidget,
    );
    await capture(tester, 'nodes-settings-preview-default');
    await tester.tap(find.text(appLocalizations.min).first);
    await tester.pumpAndSettle();
    expect(
      container.read(proxiesStyleSettingProvider).cardType,
      ProxyCardType.min,
    );
    expect(
      tester
          .widget<FluxoraProxyTile>(
            find
                .descendant(
                  of: preview,
                  matching: find.byType(FluxoraProxyTile),
                )
                .first,
          )
          .nameMaxLines,
      1,
    );
    await tester.ensureVisible(preview);
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.tight).first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: preview, matching: find.byType(FluxoraProxyTile)),
      findsNWidgets(3),
    );
    await capture(tester, 'nodes-settings-preview-min');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'connection node opens the shared picker and subscriptions without toggling VPN',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        groups: [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: const [Proxy(name: '东京 · 高速线路 01', type: 'VLESS')],
          ),
        ],
      );
      await tester.tap(find.byKey(const ValueKey('connection-node-picker')));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchCard), findsOneWidget);
      expect(
        (globalState.appController as _VisualController).operation,
        isNull,
      );
      await capture(tester, 'home-node-picker');
      final picker = tester.widget<CommonDialog>(find.byType(CommonDialog));
      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(
            const Delay(url: defaultTestUrl, name: '东京 · 高速线路 01', value: 137),
          );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(SwitchCard),
          matching: find.text('137 ms'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<CommonDialog>(find.byType(CommonDialog)),
        same(picker),
      );
      await tester.tap(find.byKey(const ValueKey('switch-card-profiles')));
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);
      expect(find.byType(SwitchCard), findsNothing);
      expect(
        (globalState.appController as _VisualController).operation,
        isNull,
      );
      final page = find.byType(StartButton, skipOffstage: false);
      expect(page, findsOneWidget);
      expect(find.byType(StartButton), findsNothing);
      expect(TickerMode.valuesOf(tester.element(page)).enabled, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  final stackProfiles = [
    Profile(
      id: 'stack-home',
      label: '日常网络 · 高速订阅',
      url: 'https://example.invalid/home',
      autoUpdateDuration: const Duration(days: 1),
      lastUpdateDate: DateTime(2026, 11, 29, 12),
      subscriptionInfo: SubscriptionInfo(
        download: 42 * 1024 * 1024 * 1024,
        total: 200 * 1024 * 1024 * 1024,
        expire: DateTime(2027, 12, 31).millisecondsSinceEpoch ~/ 1000,
      ),
    ),
    const Profile(
      id: 'stack-work',
      label: '工作专线',
      url: 'https://example.invalid/work',
      autoUpdateDuration: Duration(days: 1),
    ),
    const Profile(
      id: 'stack-local',
      label: '本地配置',
      autoUpdateDuration: Duration(days: 1),
    ),
  ];

  testWidgets('profile stack action buttons share a consistent right edge', (
    tester,
  ) async {
    final container = await show(
      tester,
      size: const Size(1200, 900),
      dashboardWidgets: [DashboardWidget.profileConfig],
      dashboardWidgetLayouts: {'profileConfig': 'fourByTwo'},
    );
    container.read(profilesProvider.notifier).value = stackProfiles;
    container.read(currentProfileIdProvider.notifier).value =
        stackProfiles.first.id;
    await tester.pumpAndSettle();

    final refresh = tester.getRect(
      find.byKey(const ValueKey('profile-stack-refresh')),
    );
    final next = tester.getRect(
      find.byKey(const ValueKey('profile-stack-next')),
    );
    expect(refresh.size, const Size(40, 40));
    expect(next.size, const Size(40, 40));
    expect(refresh.center.dx, closeTo(next.center.dx, 1));
    expect(tester.takeException(), isNull);
    await capture(tester, 'profile-stack-action-controls-aligned');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    for (final brightness in Brightness.values) {
      testWidgets('liquid profile stack surfaces $size $brightness', (
        tester,
      ) async {
        final container = await show(
          tester,
          size: size,
          brightness: brightness,
          reduce: true,
          surfaceStyle: FluxoraSurfaceStyle.liquid,
          dashboardWidgets: [DashboardWidget.profileConfig],
        );
        container.read(profilesProvider.notifier).value = stackProfiles;
        container.read(currentProfileIdProvider.notifier).value =
            stackProfiles.first.id;
        for (final clarity in [.5, 1.0]) {
          container
              .read(themeSettingProvider.notifier)
              .updateState((s) => s.copyWith(glassClarity: clarity));
          for (final layout in [
            DashboardWidgetLayout.twoByTwo,
            DashboardWidgetLayout.fourByTwo,
          ]) {
            container
                .read(appSettingProvider.notifier)
                .updateState(
                  (s) => s.copyWith(
                    dashboardWidgetLayouts: {'profileConfig': layout.name},
                  ),
                );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            const prefix = String.fromEnvironment(
              'PROFILE_STACK_CAPTURE_PREFIX',
            );
            await capture(
              tester,
              '${prefix}liquid-profile-stack-${size.width.toInt()}-${brightness.name}-${layout.name}-$clarity',
            );
          }
        }
        await tester.tap(find.byKey(const ValueKey('profile-stack-next')));
        await tester.pump();
        expect(container.read(currentProfileIdProvider), 'stack-work');
        expect(
          tester
              .widget<IconButton>(
                find.byKey(const ValueKey('profile-stack-next')),
              )
              .onPressed,
          isNull,
        );
        container.read(pendingProfileIdProvider.notifier).state = null;
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    for (final brightness in Brightness.values) {
      testWidgets('profile stack layouts and switching $size $brightness', (
        tester,
      ) async {
        final container = await show(
          tester,
          size: size,
          brightness: brightness,
          reduce: true,
          dashboardWidgets: [
            DashboardWidget.profileConfig,
            DashboardWidget.memoryInfo,
          ],
        );
        container.read(profilesProvider.notifier).value = stackProfiles;
        container.read(currentProfileIdProvider.notifier).value =
            stackProfiles.first.id;
        for (final layout in [
          DashboardWidgetLayout.twoByTwo,
          DashboardWidgetLayout.fourByTwo,
          DashboardWidgetLayout.twoByOne,
          DashboardWidgetLayout.fourByOne,
          DashboardWidgetLayout.oneByTwo,
          DashboardWidgetLayout.oneByFour,
        ]) {
          container
              .read(appSettingProvider.notifier)
              .updateState(
                (s) => s.copyWith(
                  dashboardWidgetLayouts: {'profileConfig': layout.name},
                ),
              );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: layout.name);
          await capture(
            tester,
            'profile-stack-${layout.name}-${brightness.name}-${size.width.toInt()}',
          );
        }
        container
            .read(appSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(
                dashboardWidgetLayouts: {'profileConfig': 'fourByTwo'},
              ),
            );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('profile-stack-next')));
        await tester.pump();
        expect(container.read(currentProfileIdProvider), 'stack-work');
        expect(
          tester
              .widget<IconButton>(
                find.byKey(const ValueKey('profile-stack-next')),
              )
              .onPressed,
          isNull,
        );
        await capture(
          tester,
          'profile-stack-pending-${brightness.name}-${size.width.toInt()}',
        );
        container.read(pendingProfileIdProvider.notifier).state = null;
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const ValueKey('profile-stack-switch')),
          const Offset(100, 0),
        );
        await tester.pump();
        expect(container.read(currentProfileIdProvider), 'stack-home');
        container.read(pendingProfileIdProvider.notifier).state = null;
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('profile-stack-switch')));
        await tester.pumpAndSettle();
        await capture(
          tester,
          'profile-stack-picker-${brightness.name}-${size.width.toInt()}',
        );
        await tester.tap(
          find.byKey(const ValueKey('profile-stack-select-stack-local')),
        );
        await tester.pump();
        expect(container.read(currentProfileIdProvider), 'stack-local');
        container.read(pendingProfileIdProvider.notifier).state = null;
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('profile-stack-refresh')),
          findsNothing,
        );

        // Size changes belong to dashboard edit mode; the live card stays
        // focused on switching profiles and refreshing the current source.
        expect(
          find.byKey(const ValueKey('profile-stack-layout')),
          findsNothing,
        );
        await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('quick-layout-profileConfig')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('size-profileConfig-twoByTwo')),
        );
        await tester.pumpAndSettle();
        expect(
          container
              .read(appSettingProvider)
              .dashboardWidgetLayouts['profileConfig'],
          'twoByTwo',
        );
        await tester.tap(
          find.byKey(const ValueKey('quick-layout-profileConfig')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('size-profileConfig-fourByTwo')),
        );
        await tester.pumpAndSettle();
        expect(
          container
              .read(appSettingProvider)
              .dashboardWidgetLayouts['profileConfig'],
          'fourByTwo',
        );
        expect(
          container.read(dashboardStateProvider).dashboardWidgets,
          contains(DashboardWidget.profileConfig),
        );
        final grid = tester.state<SuperGridState>(find.byType(SuperGrid));
        expect(
          grid.children
              .singleWhere(
                (item) =>
                    DashboardWidget.getDashboardWidget(item) ==
                    DashboardWidget.profileConfig,
              )
              .mainAxisCellCount,
          2,
        );
        await capture(
          tester,
          'profile-stack-edit-${brightness.name}-${size.width.toInt()}',
        );
        await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets('profile stack update failure retains edits and can retry', (
    tester,
  ) async {
    final container = await show(
      tester,
      reduce: true,
      dashboardWidgets: [DashboardWidget.profileConfig],
    );
    container.read(profilesProvider.notifier).value = stackProfiles;
    container.read(currentProfileIdProvider.notifier).value =
        stackProfiles.first.id;
    final controller = globalState.appController as _VisualController;
    controller.profileUpdate = Completer<void>();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-stack-refresh')));
    await tester.pump();
    expect(container.read(profilesProvider).first.isUpdating, isTrue);
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('profile-stack-refresh')),
          )
          .onPressed,
      isNull,
    );
    container
        .read(profilesProvider.notifier)
        .updateProfile('stack-home', (p) => p.copyWith(label: '编辑后的名称'));
    controller.profileUpdate!.completeError(StateError('Update unavailable'));
    await tester.pumpAndSettle();
    expect(container.read(profilesProvider).first.label, '编辑后的名称');
    expect(container.read(profilesProvider).first.isUpdating, isFalse);
    expect(find.textContaining('Update unavailable'), findsNothing);
    await capture(tester, 'profile-stack-update-error');
    controller.profileUpdate = null;
    await tester.tap(find.byKey(const ValueKey('profile-stack-refresh')));
    await tester.pumpAndSettle();
    expect(controller.updatedProfiles, ['stack-home', 'stack-home']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('profile stack switching motion stays bounded', (tester) async {
    final container = await show(
      tester,
      dashboardWidgets: [DashboardWidget.profileConfig],
      dashboardWidgetLayouts: {'profileConfig': 'fourByTwo'},
    );
    container.read(profilesProvider.notifier).value = stackProfiles;
    container.read(currentProfileIdProvider.notifier).value =
        stackProfiles.first.id;
    await tester.pumpAndSettle();
    final before = tester.getRect(
      find.byKey(const ValueKey('profile-stack-face')),
    );
    for (var frame = 0; frame < 25; frame++) {
      if (frame == 6) {
        await tester.tap(find.byKey(const ValueKey('profile-stack-next')));
      }
      if (frame == 13) {
        container.read(pendingProfileIdProvider.notifier).state = null;
      }
      if (frame == 17) {
        await tester.tap(find.byKey(const ValueKey('profile-stack-previous')));
      }
      if (frame == 23) {
        container.read(pendingProfileIdProvider.notifier).state = null;
      }
      await tester.pump(const Duration(milliseconds: 40));
      expect(
        tester.getRect(find.byKey(const ValueKey('profile-stack-face'))),
        before,
      );
      expect(tester.takeException(), isNull);
      await capture(
        tester,
        'profile-stack-motion/${frame.toString().padLeft(3, '0')}',
      );
    }
    await tester.pumpAndSettle();
    expect(container.read(currentProfileIdProvider), 'stack-home');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('profile stack aggregate refresh updates remote sources only', (
    tester,
  ) async {
    final container = await show(
      tester,
      reduce: true,
      dashboardWidgets: [DashboardWidget.profileConfig],
    );
    const aggregate = Profile(
      id: 'stack-aggregate',
      label: '旅行聚合',
      autoUpdateDuration: Duration(days: 1),
    );
    globalState.config = globalState.config.copyWith(
      aggregates: [
        const AggregateProfile(
          id: 'aggregate',
          name: '旅行聚合',
          profileId: 'stack-aggregate',
          baseProfileId: 'stack-home',
          memberIds: ['stack-work', 'stack-local', 'stack-home'],
        ),
      ],
    );
    container.read(profilesProvider.notifier).value = [
      ...stackProfiles,
      aggregate,
    ];
    container.read(currentProfileIdProvider.notifier).value = aggregate.id;
    await tester.pumpAndSettle();
    expect(
      find.text(
        '${appLocalizations.aggregateMembers} · '
        '${stackProfiles.map((profile) => profile.label).join(' · ')}',
      ),
      findsOneWidget,
    );
    await capture(tester, 'profile-stack-aggregate-names');
    await tester.tap(find.byKey(const ValueKey('profile-stack-refresh')));
    await tester.pumpAndSettle();
    expect((globalState.appController as _VisualController).updatedProfiles, [
      'stack-home',
      'stack-work',
    ]);
    expect(container.read(currentProfileIdProvider), aggregate.id);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final empty in [false, true]) {
    testWidgets('profile stack long text and empty state $empty', (
      tester,
    ) async {
      final container = await show(
        tester,
        size: const Size(320, 800),
        empty: empty,
        textScale: 2,
        reduce: true,
        dashboardWidgets: [DashboardWidget.profileConfig],
      );
      if (!empty) {
        container.read(profilesProvider.notifier).value = [
          stackProfiles.first.copyWith(
            label: '非常长的订阅名称 · A long profile name that should stay readable',
          ),
        ];
        container.read(currentProfileIdProvider.notifier).value =
            stackProfiles.first.id;
      }
      for (final layout in [
        DashboardWidgetLayout.twoByOne,
        DashboardWidgetLayout.twoByTwo,
        DashboardWidgetLayout.fourByTwo,
      ]) {
        container
            .read(appSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(
                dashboardWidgetLayouts: {'profileConfig': layout.name},
              ),
            );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: layout.name);
        await capture(tester, 'profile-stack-accessible-$empty-${layout.name}');
      }
      if (empty) {
        await tester.tap(find.byKey(const ValueKey('profile-stack-switch')));
        await tester.pumpAndSettle();
        expect(
          (globalState.appController as _VisualController).pages.last,
          PageLabel.profiles,
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final size in [const Size(390, 844), const Size(1280, 900)]) {
    testWidgets('connection node search and explicit start on $size', (
      tester,
    ) async {
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      final container = await show(
        tester,
        size: size,
        brightness: size.width < 600 ? Brightness.dark : Brightness.light,
        reduce: true,
        systemProxy: true,
        groups: [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            now: '东京 · 高速线路 01',
            all: [
              const Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
              for (var index = 1; index <= 10; index++)
                Proxy(name: 'Singapore $index', type: 'VLESS'),
            ],
          ),
        ],
      );
      final controller = globalState.appController as _VisualController;
      controller.proxyReply = Completer<void>();
      await tester.tap(find.byKey(const ValueKey('connection-node-picker')));
      await settle();
      final search = find.byKey(const ValueKey('switch-card-search'));
      final start = find.byKey(const ValueKey('switch-card-start'));
      final suffix = size.width.toInt();
      await capture(tester, 'connection-picker-default-$suffix');
      if (size.width < 600) {
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        addTearDown(tester.view.resetViewInsets);
      }
      await tester.enterText(search, 'absent');
      await settle();
      expect(find.text(appLocalizations.nodeNoMatches), findsOneWidget);
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await capture(tester, 'connection-search-empty-$suffix');
      tester.view.resetViewInsets();
      await tester.enterText(search, 'singapore 9');
      await settle();
      await tester.tap(find.text('Singapore 9'));
      await tester.pump();
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      expect(controller.operation, isNull);
      controller.proxyReply!.complete();
      await settle();
      expect(container.read(selectedMapProvider)['节点选择'], 'Singapore 9');
      expect(controller.operation, isNull);
      await capture(tester, 'connection-select-and-start-$suffix');
      await tester.tap(start);
      await tester.pump();
      expect(controller.requestedStart, isTrue);
      expect(container.read(connectionTargetProvider), isTrue);
      container.read(groupsProvider.notifier).value = [
        container.read(groupsProvider).single.copyWith(now: 'Singapore 9'),
      ];
      container.read(runTimeProvider.notifier).value = 0;
      controller.operation!.complete();
      await tester.pump();
      container.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.limited;
      await settle();
      await capture(tester, 'connection-retry-$suffix');
      expect(find.byKey(const ValueKey('connection-retry')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await settle();
      final recheck = find.byKey(const ValueKey('details-recheck'));
      await tester.ensureVisible(recheck);
      await tester.tap(recheck);
      await tester.pump();
      expect(controller.connectionRetries, 1);
      expect(find.text(appLocalizations.checking), findsWidgets);
      expect(container.read(runTimeProvider), 0);
      expect(find.byType(SwitchCard), findsNothing);
      Navigator.of(tester.element(recheck)).pop();
      await settle();
      controller.proxyReply = Completer<void>();
      await tester.tap(find.byKey(const ValueKey('connection-node-picker')));
      await settle();
      expect(start, findsNothing);
      await tester.enterText(search, 'singapore 7');
      await settle();
      await tester.tap(find.text('Singapore 7'));
      await tester.pump();
      controller.proxyReply!.complete();
      await settle();
      expect(find.byType(SwitchCard), findsNothing);
      expect(container.read(selectedMapProvider)['节点选择'], 'Singapore 7');
      expect(container.read(runTimeProvider), 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets(
    'custom options opens immediately with retryable failure and no global loading strip',
    (tester) async {
      final core = clashCore.clashInterface as _VisualCore;
      core.configRead = Completer<Result>();
      addTearDown(() => core.configRead = null);
      final container = await show(tester, page: PageLabel.proxies);
      await tester.runAsync(() async {
        await tester.tap(find.byTooltip(appLocalizations.custom));
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await capture(tester, 'custom-options-before-load');
      expect(
        find.text('正在读取配置选项'),
        findsOneWidget,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data)
            .join(' | '),
      );
      expect(container.read(loadingProvider), isFalse);
      await capture(tester, 'custom-options-loading');
      core.configRead!.complete(Result.error('离线测试：读取失败'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('options-retry')), findsOneWidget);
      await capture(tester, 'custom-options-error');
      core.configRead = Completer<Result>()
        ..complete(
          Result.success(<String, dynamic>{
            'proxy-groups': [
              {'name': '测试分组'},
            ],
            'rule': [],
          }),
        );
      await tester.tap(find.byKey(const ValueKey('options-retry')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pumpAndSettle();
      expect(find.text('测试分组'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'inactive scripts expose declared custom options without enabling them',
    (tester) async {
      final container = await show(
        tester,
        page: PageLabel.script,
        reduce: true,
      );
      const script = Script(
        id: 'inactive-with-options',
        label: '可自定义的未启用脚本',
        content:
            'const ruleOptionsEnable = { ads: false }; function main(c) { return c; }',
      );
      container.read(scriptStateProvider.notifier).setScript(script);
      await container.read(scriptOptionsAvailableProvider(script).future);
      await tester.pumpAndSettle();
      final row = find.byKey(
        const ValueKey('script-row-inactive-with-options'),
      );
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byTooltip(appLocalizations.more),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.custom), findsOneWidget);
      expect(container.read(scriptStateProvider).currentId, isNull);
      await capture(tester, 'inactive-script-custom-options');
    },
  );

  testWidgets(
    'group custom rules retain the icon from the evaluated configuration',
    (tester) async {
      final container = await show(
        tester,
        page: PageLabel.proxies,
        reduce: true,
      );
      const icon =
          'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyNCIgaGVpZ2h0PSIyNCI+PGNpcmNsZSBjeD0iMTIiIGN5PSIxMiIgcj0iMTAiIGZpbGw9IiM2QTlCRkYiLz48L3N2Zz4=';
      final core = clashCore.clashInterface as _VisualCore;
      core.configRead = Completer<Result>()
        ..complete(
          Result.success(<String, dynamic>{
            'proxy-groups': [
              {'name': '带图标的规则', 'icon': icon},
              {'name': '其他规则'},
            ],
            'rule': ['MATCH,带图标的规则'],
          }),
        );
      addTearDown(() => core.configRead = null);
      showGroupSwitchOptions(
        tester.element(find.byType(HomePage)),
        (globalState.appController as _VisualController).bindingRef,
        profileId: container.read(currentProfileIdProvider)!,
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is CommonTargetIcon && widget.src == icon,
        ),
        findsOneWidget,
      );
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.text('带图标的规则'), findsOneWidget);
      await capture(tester, 'group-custom-rule-icons');
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'inactive script options persist and reach native execution $brightness',
      (tester) async {
        final container = await show(
          tester,
          page: PageLabel.script,
          reduce: true,
          brightness: brightness,
        );
        final script = await tester.runAsync(
          () => Script.create(label: '原生选项验证').writeContent(
            'const Compatible_With_Fluxora = {policyGroupOptions: ["AI"]}; const ruleOptionsEnable = { AI: true, ads: true }; '
            'const serviceConfigs = [{key:"AI",name:"AI",icon:"data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyNCIgaGVpZ2h0PSIyNCI+PGNpcmNsZSBjeD0iMTIiIGN5PSIxMiIgcj0iMTAiIGZpbGw9IiM2QTlCRkYiLz48L3N2Zz4="}]; '
            'function main(config) { config.flags = ruleOptionsEnable; return config; }',
          ),
        );
        container.read(scriptStateProvider.notifier).setScript(script!);
        final declared = await tester.runAsync(
          () async => JavaScriptRuntimeManager.extractScriptOptions(
            await script.readContent(),
          ),
        );
        expect(declared?['options'], {'AI': true, 'ads': true});
        await tester.pumpAndSettle();
        final row = find.byKey(ValueKey('script-row-${script.id}'));
        await tester.tap(
          find.descendant(
            of: row,
            matching: find.byTooltip(appLocalizations.more),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(appLocalizations.custom));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 120)),
        );
        await tester.pump();
        for (
          var attempt = 0;
          attempt < 20 && find.text('AI').evaluate().isEmpty;
          attempt++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump();
        }
        expect(find.text('AI'), findsOneWidget);
        final otherRules = find.byKey(const ValueKey('script-other-rules'));
        expect(otherRules, findsOneWidget);
        expect(find.text('ads').hitTestable(), findsNothing);
        await capture(tester, 'script-others-collapsed-${brightness.name}');
        await tester.tap(otherRules);
        await tester.pumpAndSettle();
        expect(
          find.text('ads'),
          findsOneWidget,
          reason: tester
              .widgetList<Text>(find.byType(Text))
              .map((text) => text.data)
              .join(' | '),
        );
        await tester.tap(find.byType(Switch).last);
        await tester.pumpAndSettle();
        await capture(
          tester,
          'inactive-script-options-native-${brightness.name}',
        );
        await tester.runAsync(() async {
          await tester.tap(find.byTooltip(appLocalizations.save));
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pumpAndSettle();
        final saved = container.read(scriptStateProvider).scripts.single;
        expect(saved.customOptions, {'AI': true, 'ads': false});
        expect(container.read(scriptStateProvider).currentId, isNull);
        final restored = await tester.runAsync(() => preferences.getConfig());
        expect(restored?.scriptProps.scripts.single.customOptions, {
          'AI': true,
          'ads': false,
        });
        final result = await tester.runAsync(
          () async => JavaScriptRuntimeManager.evaluateScript(
            await saved.readContent(),
            {},
            customOptions: saved.customOptions,
          ),
        );
        expect(result?['flags'], {'AI': true, 'ads': false});
      },
      skip: !const bool.fromEnvironment('SCRIPT_NATIVE'),
    );
  }

  for (final availableResult in [true, false]) {
    testWidgets(
      'script options do not open after profile changes while waiting ($availableResult)',
      (tester) async {
        final available = Completer<bool>();
        final script = Script(
          id: 'r42-script-source',
          label: 'R42 synthetic script',
          content:
              'const Compatible_With_Fluxora = {}; const ruleOptionsEnable = { sample: true };',
          compatible: true,
        );
        final container = await show(
          tester,
          page: PageLabel.proxies,
          reduce: true,
          groups: const [Group(name: 'R42 group', type: GroupType.Selector)],
          extraOverrides: [
            scriptOptionsAvailableProvider(
              script,
            ).overrideWith((ref) => available.future),
          ],
        );
        container.read(scriptStateProvider.notifier).setScript(script);
        await tester.runAsync(
          () => container.read(scriptStateProvider.notifier).setId(script.id),
        );
        await tester.pumpAndSettle();

        final customButton = find.byTooltip(appLocalizations.custom);
        expect(customButton, findsOneWidget);
        await tester.tap(customButton);
        await tester.pump();
        expect(available.isCompleted, isFalse);

        container
            .read(profilesProvider.notifier)
            .setProfile(
              const Profile(
                id: 'r42-next-profile',
                label: 'Next profile',
                autoUpdateDuration: Duration(days: 1),
              ),
            );
        container.read(currentProfileIdProvider.notifier).value =
            'r42-next-profile';
        available.complete(availableResult);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.text(appLocalizations.uiLoadingConfigurationOptions),
          findsNothing,
        );
        expect(find.text(appLocalizations.custom), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'a rejected picker selection stays open and preserves the previous node',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        dashboardWidgets: [DashboardWidget.startButton],
        groups: [
          Group(
            type: GroupType.URLTest,
            name: '节点选择',
            now: '东京 · 高速线路 01',
            all: const [
              Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
              Proxy(name: '新加坡线路', type: 'Trojan'),
            ],
          ),
        ],
      );
      final controller = globalState.appController as _VisualController;
      controller.proxyReply = Completer<void>();
      await tester.tap(find.byKey(const ValueKey('connection-node-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('新加坡线路'));
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(
              find.byKey(const ValueKey('switch-card-profiles')),
            )
            .onPressed,
        isNull,
      );
      controller.proxyReply!.completeError(StateError('离线测试：内核拒绝选择'));
      await tester.pumpAndSettle();
      expect(find.text('离线测试：内核拒绝选择'), findsOneWidget);
      expect(container.read(selectedMapProvider)['节点选择'], '东京 · 高速线路 01');
      expect(find.byType(SwitchCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'node-picker-error');
    },
  );

  testWidgets(
    'material and motion controls stay independent and persist in the existing settings',
    (tester) async {
      final container = await show(tester, page: PageLabel.tools);
      await tester.tap(find.text(appLocalizations.theme).first);
      await tester.pumpAndSettle();
      final sliderFinder = find.byKey(const ValueKey('glass-intensity'));
      await tester.ensureVisible(sliderFinder);
      final slider = tester.widget<Slider>(sliderFinder);
      slider.onChanged!(.9);
      await tester.pump();
      expect(container.read(themeSettingProvider).glassIntensity, .55);
      slider.onChangeEnd!(.9);
      await tester.pumpAndSettle();
      expect(container.read(themeSettingProvider).glassIntensity, .9);
      await tester.ensureVisible(find.byKey(const ValueKey('motion-fluid')));
      await tester.tap(find.byKey(const ValueKey('motion-fluid')));
      await tester.pumpAndSettle();
      expect(
        container.read(themeSettingProvider).motionStyle,
        FluxoraMotionStyle.fluid,
      );
      await capture(tester, 'custom-material-motion');
      await tester.tap(find.byKey(const ValueKey('motion-off')));
      await tester.pumpAndSettle();
      expect(
        FluxoraMotion.ofContext(
          tester.element(find.byType(ThemeView)),
        ).reduceMotion,
        isTrue,
      );
      expect(
        container.read(themeSettingProvider).surfaceStyle,
        FluxoraSurfaceStyle.hybrid,
      );
    },
  );

  for (final size in [const Size(390, 844), const Size(1200, 820)]) {
    for (final brightness in Brightness.values) {
      testWidgets('liquid cards remain readable $size $brightness', (
        tester,
      ) async {
        final container = await show(
          tester,
          size: size,
          brightness: brightness,
          surfaceStyle: FluxoraSurfaceStyle.liquid,
          reduce: true,
          groups: [
            Group(
              name: '节点选择',
              type: GroupType.Selector,
              all: [
                for (var index = 0; index < 12; index++)
                  Proxy(name: 'Tokyo Relay / 测试节点 $index', type: 'VLESS'),
              ],
            ),
          ],
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(LiquidBackdrop).evaluate().length,
          lessThanOrEqualTo(1),
        );
        expect(tester.takeException(), isNull);
        final suffix = '${size.width.toInt()}-${brightness.name}';
        await capture(tester, 'liquid-cards-home-$suffix');
        container.read(currentPageLabelProvider.notifier).value =
            PageLabel.profiles;
        await tester.pumpAndSettle();
        expect(find.text('日常网络'), findsWidgets);
        expect(
          find.byType(LiquidBackdrop).evaluate().length,
          lessThanOrEqualTo(1),
        );
        await capture(tester, 'liquid-cards-profiles-$suffix');
        await tester.tap(find.byIcon(Icons.more_vert).first);
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.edit), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(tester, 'liquid-cards-profile-menu-$suffix');
        Navigator.of(tester.element(find.byType(CommonPopupMenu).first)).pop();
        await tester.pumpAndSettle();
        container.read(currentPageLabelProvider.notifier).value =
            PageLabel.proxies;
        container
            .read(themeSettingProvider.notifier)
            .updateState((state) => state.copyWith(glassClarity: 1));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(appLocalizations.more).first);
        await tester.pumpAndSettle();
        expect(find.text('显示与筛选'), findsOneWidget);
        expect(find.text('路由工具'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(tester, 'liquid-proxy-menu-$suffix');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  for (final brightness in Brightness.values) {
    for (final size in [const Size(390, 844), const Size(1200, 820)]) {
      testWidgets('profile action menu follows material $brightness $size', (
        tester,
      ) async {
        final container = await show(
          tester,
          size: size,
          brightness: brightness,
          page: PageLabel.profiles,
          reduce: true,
        );
        for (final style in FluxoraSurfaceStyle.values) {
          container
              .read(themeSettingProvider.notifier)
              .updateState((state) => state.copyWith(surfaceStyle: style));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.more_vert).first);
          await tester.pumpAndSettle();
          final menu = find.byType(CommonPopupMenu);
          expect(menu, findsOneWidget);
          expect(
            find.descendant(of: menu, matching: find.byType(LiquidBackdrop)),
            style == FluxoraSurfaceStyle.liquid ? findsOneWidget : findsNothing,
          );
          expect(
            find.descendant(of: menu, matching: find.byType(BackdropFilter)),
            style == FluxoraSurfaceStyle.hybrid ? findsOneWidget : findsNothing,
          );
          expect(find.text(appLocalizations.exportFile), findsNothing);
          expect(
            find.text(appLocalizations.setSubscriptionWebsite),
            findsNothing,
          );
          expect(tester.getRect(menu).right, lessThanOrEqualTo(size.width));
          expect(tester.takeException(), isNull);
          await capture(
            tester,
            'profile-actions-${style.name}-${brightness.name}-${size.width.toInt()}',
          );
          Navigator.of(tester.element(menu)).pop();
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text(appLocalizations.addProfile));
        await tester.pumpAndSettle();
        expect(find.byType(AddProfileView), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('add-aggregate-profile')).first,
        );
        await tester.tap(
          find.byKey(const ValueKey('add-aggregate-profile')).first,
        );
        await tester.pump();
        for (var i = 0; i < 50; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
          if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
        }
        await tester.pumpAndSettle();
        expect(find.byType(AddProfileView), findsNothing);
        expect(find.byType(AggregateView), findsOneWidget);
        Navigator.of(tester.element(find.byType(AggregateView))).pop();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets('all four materials preview their real surface', (tester) async {
    final container = await show(
      tester,
      brightness: Brightness.light,
      page: PageLabel.tools,
    );
    await tester.tap(find.text(appLocalizations.theme).first);
    await tester.pumpAndSettle();
    final preview = find.byKey(const ValueKey('glass-preview'));
    for (final style in FluxoraSurfaceStyle.values) {
      final choice = find.byKey(ValueKey('surface-style-${style.name}'));
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      expect(container.read(themeSettingProvider).surfaceStyle, style);
      expect(
        find.descendant(of: preview, matching: find.byType(LiquidBackdrop)),
        style == FluxoraSurfaceStyle.liquid ? findsOneWidget : findsNothing,
      );
      expect(
        find.descendant(of: preview, matching: find.byType(BackdropFilter)),
        style == FluxoraSurfaceStyle.hybrid ? findsOneWidget : findsNothing,
      );
      await capture(tester, 'material-${style.name}-light');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('icon palettes apply without replacing saved custom colours', (
    tester,
  ) async {
    globalState.accentColor = FluxoraColors.brandSeed;
    final container = await show(tester, page: PageLabel.tools);
    const saved = 0xFFAB391C;
    container
        .read(themeSettingProvider.notifier)
        .updateState(
          (p) => p.copyWith(
            colorSource: ColorSource.custom,
            primaryColors: [saved],
          ),
        );
    await tester.tap(find.text(appLocalizations.theme).first);
    await tester.pumpAndSettle();
    final sunset = find.byKey(const ValueKey('icon-palette-sunset'));
    await tester.ensureVisible(sunset);
    await tester.tap(sunset);
    await tester.pumpAndSettle();
    final props = container.read(themeSettingProvider);
    expect(props.primaryColor, BrandIcons.paletteSeeds['sunset']);
    expect(props.primaryColors, [saved]);
    expect(tester.widget<ChoiceChip>(sunset).selected, isTrue);
    await capture(tester, 'icon-inspired-palettes');
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('overflowing group tabs leave room for picker $brightness', (
      tester,
    ) async {
      final groups = [
        for (var i = 0; i < 7; i++)
          Group(
            name: '策略组 $i',
            type: GroupType.Selector,
            all: [Proxy(name: '节点 $i', type: 'VLESS')],
          ),
      ];
      await show(
        tester,
        size: const Size(340, 760),
        brightness: brightness,
        page: PageLabel.proxies,
        groups: groups,
        surfaceStyle: FluxoraSurfaceStyle.liquid,
      );
      await tester.pumpAndSettle();
      final picker = find.byKey(const ValueKey('proxy-group-picker'));
      final tabs = find.byType(TabBar);
      expect(picker, findsOneWidget);
      expect(
        tester.getRect(tabs).right,
        lessThanOrEqualTo(tester.getRect(picker).left),
      );
      await capture(tester, 'proxy-group-picker-${brightness.name}');
      await tester.tap(picker);
      await tester.pumpAndSettle();
      final sheet = find.byType(AdaptiveSheetScaffold);
      final lastGroup = find.descendant(
        of: sheet,
        matching: find.text(groups.last.name),
      );
      await tester.tap(lastGroup);
      await tester.pumpAndSettle();
      expect(find.text('节点 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'liquid material preview is visible, draggable and can be disabled $brightness',
      (tester) async {
        final container = await show(
          tester,
          brightness: brightness,
          page: PageLabel.tools,
        );
        await tester.tap(find.text(appLocalizations.theme).first);
        await tester.pumpAndSettle();
        final liquid = find.byKey(const ValueKey('surface-style-liquid'));
        await tester.ensureVisible(liquid);
        await tester.tap(liquid);
        await tester.pumpAndSettle();
        expect(
          container.read(themeSettingProvider).surfaceStyle,
          FluxoraSurfaceStyle.liquid,
        );
        final clarityFinder = find.byKey(const ValueKey('glass-clarity'));
        await tester.ensureVisible(clarityFinder);
        final clarity = tester.widget<Slider>(clarityFinder);
        clarity.onChanged!(.9);
        await tester.pump();
        expect(container.read(themeSettingProvider).glassClarity, .5);
        clarity.onChangeEnd!(.9);
        await tester.pumpAndSettle();
        expect(container.read(themeSettingProvider).glassClarity, .9);
        expect(container.read(themeSettingProvider).glassIntensity, .55);
        final preview = find.byKey(const ValueKey('glass-preview'));
        await tester.ensureVisible(preview);
        await tester.pumpAndSettle();
        await capture(tester, 'liquid-theme-${brightness.name}');
        final glass = find
            .descendant(of: preview, matching: find.byType(GlassSurface))
            .first;
        final before = tester.getCenter(glass).dx;
        await tester.drag(glass, const Offset(36, 0));
        await tester.pumpAndSettle();
        expect(tester.getCenter(glass).dx, greaterThan(before));
        await capture(tester, 'liquid-theme-dragged-${brightness.name}');
        final scroll = find
            .ancestor(of: preview, matching: find.byType(Scrollable))
            .first;
        final position = tester.state<ScrollableState>(scroll).position;
        final viewportTop = tester.getTopLeft(scroll).dy;
        position.jumpTo(
          position.pixels + tester.getTopLeft(preview).dy - viewportTop + 58,
        );
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(preview).dy, lessThan(viewportTop));
        expect(tester.getBottomLeft(preview).dy, greaterThan(viewportTop));
        await capture(tester, 'liquid-theme-clipped-${brightness.name}');
        final classic = find.byKey(const ValueKey('surface-style-classic'));
        await tester.ensureVisible(classic);
        await tester.tap(classic);
        await tester.pumpAndSettle();
        expect(
          container.read(themeSettingProvider).surfaceStyle,
          FluxoraSurfaceStyle.classic,
        );
        container
            .read(themeSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(surfaceStyle: FluxoraSurfaceStyle.liquid),
            );
        globalState.navigatorKey.currentState!.pop();
        container.read(currentPageLabelProvider.notifier).value =
            PageLabel.dashboard;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 350));
        await capture(tester, 'liquid-home-${brightness.name}');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testWidgets(
    'notification subscription action navigates without stopping the service',
    (tester) async {
      final container = await show(
        tester,
        reduce: true,
        dashboardWidgets: [DashboardWidget.startButton],
      );
      container.read(initProvider.notifier).value = true;
      const channel = MethodChannel('vpn');
      final calls = <String>[];
      var pending = '';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'isCardOnlyLaunch' => false,
              'consumePendingNotificationAction' => pending,
              _ => null,
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      final listener = Vpn();
      await tester.pump();
      pending = 'profiles';
      await listener.consumePendingNotificationAction();
      await tester.pumpAndSettle();
      expect(container.read(currentPageLabelProvider), PageLabel.profiles);
      expect(calls, isNot(contains('stop')));
      expect(calls, isNot(contains('stopVpn')));
      expect(
        (globalState.appController as _VisualController).operation,
        isNull,
      );
    },
  );

  testWidgets('Classic app bar uses the existing scrolled-under surface role', (
    tester,
  ) async {
    final container = await show(tester, page: PageLabel.tools, reduce: true);
    container
        .read(themeSettingProvider.notifier)
        .updateState(
          (s) => s.copyWith(surfaceStyle: FluxoraSurfaceStyle.classic),
        );
    await tester.pumpAndSettle();
    final bar = find
        .descendant(of: find.byType(ToolsView), matching: find.byType(AppBar))
        .first;
    Color? painted() => tester
        .widget<Material>(
          find.descendant(of: bar, matching: find.byType(Material)).first,
        )
        .color;
    final scheme = Theme.of(tester.element(bar)).colorScheme;
    expect(painted(), scheme.surface);
    await capture(tester, 'classic-toolbar-rest');
    final scroll = find
        .descendant(
          of: find.byType(ToolsView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(scroll, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(painted(), scheme.surfaceContainer);
    await capture(tester, 'classic-toolbar-scrolled');
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 800),
    const Size(390, 844),
    const Size(1280, 900),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('dashboard supported sizes $size $brightness', (
        tester,
      ) async {
        final platform = size.width < 1000
            ? SupportPlatform.Android
            : SupportPlatform.Windows;
        final widgets = DashboardWidget.unique(
          DashboardWidget.values.where(
            (item) => item.platforms.contains(platform),
          ),
        );
        final container = await show(
          tester,
          size: size,
          brightness: brightness,
          textScale: size.width == 320 && brightness == Brightness.light
              ? 2
              : 1,
          reduce: true,
          dashboardWidgets: widgets,
        );
        for (final layout in [
          DashboardWidgetLayout.twoByOne,
          DashboardWidgetLayout.fourByOne,
          DashboardWidgetLayout.twoByTwo,
          DashboardWidgetLayout.fourByTwo,
          DashboardWidgetLayout.oneByFour,
        ]) {
          container
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  dashboardWidgetLayouts: {
                    for (final item in widgets) item.name: layout.name,
                  },
                ),
              );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: layout.name);
          final scrollable = find
              .descendant(
                of: find.byKey(const ValueKey('refinement-home')),
                matching: find.byType(Scrollable),
              )
              .first;
          final position = tester.state<ScrollableState>(scrollable).position;
          position.jumpTo(0);
          await tester.pump();
          await capture(
            tester,
            'sizes-${size.width.toInt()}-${brightness.name}-${layout.name}',
          );
          for (double offset = 0; offset < position.maxScrollExtent;) {
            offset = (offset + size.height * .65).clamp(
              0,
              position.maxScrollExtent,
            );
            position.jumpTo(offset);
            await tester.pump();
            expect(tester.takeException(), isNull, reason: layout.name);
          }
          for (final card in find.byType(CommonCard).evaluate()) {
            expect(card.size!.width, greaterThan(100), reason: layout.name);
            expect(card.size!.height, greaterThan(40), reason: layout.name);
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  testWidgets('dashboard catalog excludes installed widget variants', (
    tester,
  ) async {
    await show(tester, reduce: true);
    await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard-add-components')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('catalog-networkSpeedSmall')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('catalog-outboundMode')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('dashboard compact speed tile shows both rates', (tester) async {
    final container = await show(
      tester,
      size: const Size(320, 800),
      reduce: true,
      dashboardWidgets: [DashboardWidget.networkSpeed],
      dashboardWidgetLayouts: {'networkSpeed': 'twoByOne'},
    );
    container
        .read(trafficsProvider.notifier)
        .addTraffic(Traffic(down: 32768, up: 4096));
    dashboardRefreshManager.tick1s.value++;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('32.0 KB/s'), findsOneWidget);
    expect(find.text('4.0 KB/s'), findsOneWidget);
    await capture(tester, 'compact-speed-with-data');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in [const Size(390, 844), const Size(1280, 900)]) {
    testWidgets('intranet IP content aligns at $size', (tester) async {
      final container = await show(
        tester,
        size: size,
        dashboardWidgets: [DashboardWidget.intranetIp],
      );
      container.read(localIpProvider.notifier).state = '192.168.1.42';
      await tester.pump();

      final card = tester.getRect(find.byType(IntranetIP));
      final title = tester.getRect(find.text(appLocalizations.intranetIP));
      final value = tester.getRect(find.text('192.168.1.42'));
      final icon = tester.getRect(
        find.descendant(
          of: find.byType(IntranetIP),
          matching: find.byType(SectionIcon),
        ),
      );
      expect(title.left, closeTo(icon.right + 8, 1));
      expect(icon.left, closeTo(card.left + 16, 1));
      expect(value.left, closeTo(card.left + 16, 1));
      expect(tester.takeException(), isNull);
      await capture(tester, 'intranet-ip-aligned-${size.width.toInt()}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('dashboard variant resize retains order and identity', (
    tester,
  ) async {
    final container = await show(
      tester,
      reduce: true,
      dashboardWidgets: [
        DashboardWidget.startButton,
        DashboardWidget.networkSpeedSmall,
        DashboardWidget.memoryInfo,
      ],
    );
    await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('quick-layout-networkSpeedSmall')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('size-networkSpeedSmall-oneByFour')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const ValueKey('size-networkSpeedSmall-fourByTwo')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(container.read(appSettingProvider).mobileDashboardWidgets, [
      DashboardWidget.startButton,
      DashboardWidget.networkSpeedSmall,
      DashboardWidget.memoryInfo,
    ]);
    expect(
      container
          .read(appSettingProvider)
          .dashboardWidgetLayouts['networkSpeedSmall'],
      'fourByTwo',
    );
    await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(NetworkSpeed)).height, closeTo(184, 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'idle speed chart stays flat until its first sample $brightness',
      (tester) async {
        final container = await show(
          tester,
          brightness: brightness,
          size: const Size(390, 844),
          reduce: true,
          dashboardWidgets: [DashboardWidget.networkSpeed],
        );
        final idleChart = tester.widget<LineChart>(find.byType(LineChart));
        expect(idleChart.points.every((point) => point.y == 0), true);
        expect(idleChart.duration, Duration.zero);
        expect(find.byType(FluxoraSpeedGauge), findsNWidgets(2));

        container
            .read(trafficsProvider.notifier)
            .addTraffic(Traffic(down: 32768, up: 4096));
        dashboardRefreshManager.tick1s.value++;
        await tester.pump();
        expect(find.byType(LineChart), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(tester, 'theme-speed-sampled-${brightness.name}');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    for (final size in [const Size(390, 844), const Size(1280, 900)]) {
      testWidgets('actual home and settings $brightness $size', (tester) async {
        final container = await show(
          tester,
          brightness: brightness,
          size: size,
        );
        expect(tester.takeException(), isNull);
        final screen = size.width < 600 ? 'mobile' : 'desktop';
        final scheme = Theme.of(
          tester.element(find.byType(StartButton)),
        ).colorScheme;
        final backgrounds = [
          Color.alphaBlend(
            FluxoraColors.flowViolet.withValues(alpha: .22),
            scheme.surfaceContainer,
          ),
          Color.alphaBlend(
            FluxoraColors.auroraBlue.withValues(alpha: .06),
            scheme.surfaceContainer,
          ),
          scheme.surfaceContainerHigh,
        ];
        for (final foreground in [scheme.onSurface, scheme.onSurfaceVariant]) {
          for (final background in backgrounds) {
            final a = foreground.computeLuminance();
            final b = background.computeLuminance();
            expect(
              a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
        expect(
          tester
              .getSize(find.byKey(const ValueKey('connection-power')))
              .shortestSide,
          greaterThanOrEqualTo(48),
        );
        if (size.width < 600) {
          expect(
            tester
                .getSize(
                  find
                      .ancestor(
                        of: find.byKey(const ValueKey('aurora-dock-selection')),
                        matching: find.byType(InkWell),
                      )
                      .first,
                )
                .shortestSide,
            greaterThanOrEqualTo(48),
          );
        }
        await capture(tester, '$screen-home-${brightness.name}');
        if (size.width >= 1000) {
          final toggle = find.byKey(const ValueKey('toggle-desktop-sidebar'));
          await tester.tap(toggle);
          await tester.pump();
          expect(
            tester.getSize(find.byKey(const ValueKey('desktop-sidebar'))).width,
            AuroraNavigationRail.collapsedWidth,
          );
          await capture(tester, 'desktop-home-folded-${brightness.name}');
          expect(find.byType(StartButton), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        if (size.width < 600) {
          await tester.ensureVisible(find.byType(MemoryInfo));
          await tester.pump(const Duration(milliseconds: 500));
          final dockTop = tester.getTopLeft(find.byType(AuroraBottomNavBar)).dy;
          expect(
            tester.getBottomRight(find.byType(MemoryInfo)).dy,
            lessThanOrEqualTo(dockTop),
          );
          await capture(tester, '$screen-home-scrolled-${brightness.name}');
        }
        final navigation = size.width < 600
            ? find.byType(AuroraBottomNavBar)
            : find.byType(AuroraNavigationRail);
        await tester.tap(
          find.descendant(
            of: navigation,
            matching: find.byIcon(Icons.tune_rounded),
          ),
        );
        await tester.pump();
        expect(find.byType(ToolsView), findsOneWidget);
        await capture(
          tester,
          '$screen-settings-first-frame-${brightness.name}',
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(ToolsView), findsOneWidget);
        expect(
          find.byKey(const ValueKey('settings-appearance')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await capture(tester, '$screen-settings-${brightness.name}');
        final toolsScroll = find
            .descendant(
              of: find.byType(ToolsView),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('settings-resources')),
          300,
          scrollable: toolsScroll,
        );
        await tester.pumpAndSettle();
        await capture(tester, '$screen-settings-resources-${brightness.name}');
        await tester.drag(toolsScroll, const Offset(0, 1800));
        await tester.pumpAndSettle();

        await tester.tap(find.text(appLocalizations.theme).first);
        await tester.pumpAndSettle();
        expect(find.byType(ThemeView), findsOneWidget);
        await capture(tester, 'theme-$screen-${brightness.name}');
        final reduced = find.byKey(const ValueKey('surface-style-reduced'));
        await tester.ensureVisible(reduced);
        await tester.tap(reduced);
        await tester.pumpAndSettle();
        expect(
          container.read(themeSettingProvider).surfaceStyle,
          FluxoraSurfaceStyle.reduced,
        );
        expect(tester.takeException(), isNull);
        if (size.width < 600) {
          await tester.ensureVisible(find.byType(AppIconsItem));
          await tester.tap(find.byType(AppIconsItem));
          await tester.pumpAndSettle();
          expect(find.byType(AppIconsView), findsOneWidget);
          await capture(tester, 'app-icons-${brightness.name}');
          await tester.ensureVisible(find.byType(NotificationIconsItem));
          await tester.pumpAndSettle();
          await capture(tester, 'notification-icons-${brightness.name}');
          Navigator.of(tester.element(find.byType(AppIconsView))).pop();
          await tester.pumpAndSettle();
        }
        final back = find.byIcon(Icons.arrow_back);
        await tester.tap(
          back.evaluate().isNotEmpty
              ? back.first
              : find.byIcon(Icons.close).first,
        );
        await tester.pumpAndSettle();
        if (size.width >= 600) {
          expect(find.byType(ThemeView), findsNothing);
          expect(find.byType(ToolsView), findsOneWidget);
        }
        expect(find.byType(ToolsView), findsOneWidget);
        await capture(tester, '$screen-settings-return-${brightness.name}');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  for (final brightness in Brightness.values) {
    for (final size in [const Size(390, 844), const Size(1280, 900)]) {
      testWidgets('all dashboard components $brightness $size', (tester) async {
        final platform = size.width < 1000
            ? SupportPlatform.Android
            : SupportPlatform.Windows;
        final widgets = DashboardWidget.unique(
          DashboardWidget.values.where(
            (item) => item.platforms.contains(platform),
          ),
        );
        await show(
          tester,
          brightness: brightness,
          size: size,
          dashboardWidgets: widgets,
          reduce: true,
        );
        expect(tester.takeException(), isNull);
        for (final item in widgets) {
          expect(
            find.byType(item.widget.child.runtimeType),
            findsOneWidget,
            reason: item.name,
          );
        }
        final scrollable = find
            .descendant(
              of: find.byKey(const ValueKey('refinement-home')),
              matching: find.byType(Scrollable),
            )
            .first;
        final position = tester.state<ScrollableState>(scrollable).position;
        final offsets = <double>[0];
        while (offsets.last < position.maxScrollExtent) {
          offsets.add(
            (offsets.last + size.height * .65).clamp(
              0,
              position.maxScrollExtent,
            ),
          );
        }
        for (var index = 0; index < offsets.length; index++) {
          position.jumpTo(offsets[index]);
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);
          await capture(
            tester,
            'components-${platform.name}-${brightness.name}-$index',
          );
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  for (final size in [const Size(390, 844), const Size(1280, 900)]) {
    testWidgets('dashboard catalog, reorder and removal persist $size', (
      tester,
    ) async {
      final container = await show(
        tester,
        size: size,
        reduce: true,
        textScale: size.width < 1000 ? 2 : 1,
        dashboardWidgets: [
          DashboardWidget.startButton,
          DashboardWidget.networkSpeedSmall,
        ],
      );
      await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard-add-components')));
      await tester.pumpAndSettle();
      final catalog = find.byKey(const ValueKey('catalog-memoryInfo'));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('add-memoryInfo')),
        220,
        scrollable: find
            .descendant(
              of: find.byType(GridView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(catalog, findsOneWidget);
      // The catalog must never instantiate live controls merely to preview them.
      expect(
        find.descendant(of: catalog, matching: find.byType(FluxoraSpeedGauge)),
        findsNothing,
      );
      await capture(tester, 'catalog-${size.width.toInt()}');
      await tester.tap(find.byKey(const ValueKey('add-memoryInfo')));
      await tester.tap(find.byKey(const ValueKey('add-memoryInfo')));
      await tester.pumpAndSettle();
      List<DashboardWidget> saved() => size.width < 1000
          ? container.read(appSettingProvider).mobileDashboardWidgets
          : container.read(appSettingProvider).desktopDashboardWidgets;
      expect(saved(), [
        DashboardWidget.startButton,
        DashboardWidget.networkSpeedSmall,
        DashboardWidget.memoryInfo,
      ]);
      await tester.tapAt(Offset(size.width < 1000 ? 8 : 300, 100));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard-organize')));
      await tester.pumpAndSettle();
      await capture(tester, 'organize-initial-${size.width.toInt()}');
      final protected = tester.widget<IconButton>(
        find.byKey(const ValueKey('remove-startButton')),
      );
      expect(protected.onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('move-down-startButton')));
      await tester.pumpAndSettle();
      expect(saved().first, DashboardWidget.networkSpeedSmall);
      await capture(tester, 'organize-${size.width.toInt()}');
      await tester.tap(find.byKey(const ValueKey('remove-memoryInfo')));
      await tester.pumpAndSettle();
      expect(saved(), [
        DashboardWidget.networkSpeedSmall,
        DashboardWidget.startButton,
      ]);
      await tester.tapAt(Offset(size.width < 1000 ? 8 : 300, 100));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard-edit-toggle')));
      await tester.pumpAndSettle();
      expect(find.byType(SuperGrid), findsNothing);
      expect(saved().contains(DashboardWidget.startButton), isTrue);
      expect(tester.takeException(), isNull);
      // Recreate the widget tree using the saved preference, as after reopening.
      final retained = saved();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      final reopened = await show(
        tester,
        size: size,
        reduce: true,
        dashboardWidgets: retained,
      );
      expect(
        size.width < 1000
            ? reopened.read(appSettingProvider).mobileDashboardWidgets
            : reopened.read(appSettingProvider).desktopDashboardWidgets,
        retained,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final brightness in Brightness.values) {
    for (final page in [
      PageLabel.profiles,
      PageLabel.proxies,
      PageLabel.connections,
      PageLabel.logs,
      PageLabel.resources,
      PageLabel.script,
    ]) {
      testWidgets('secondary page $page $brightness', (tester) async {
        await show(
          tester,
          brightness: brightness,
          page: page,
          empty: true,
          reduce: true,
        );
        expect(tester.takeException(), isNull);
        await capture(tester, 'page-${page.name}-${brightness.name}');
        if (page == PageLabel.proxies) {
          await tester.tap(find.byKey(const ValueKey('import-first-profile')));
          await tester.pumpAndSettle();
          expect(find.text(appLocalizations.addProfile), findsWidgets);
        }
        if (page == PageLabel.profiles) {
          final action = find.descendant(
            of: find.byType(FluxoraEmptyState),
            matching: find.byType(FilledButton),
          );
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await capture(tester, 'profile-add-${brightness.name}');
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('traffic totals and detail keep sampled values $brightness', (
      tester,
    ) async {
      final container = await show(
        tester,
        brightness: brightness,
        reduce: !const bool.fromEnvironment('MOTION_CAPTURE'),
        dashboardWidgets: [DashboardWidget.trafficUsage],
      );
      container.read(totalTrafficProvider.notifier).value = Traffic(
        up: 2048,
        down: 2097152,
      );
      await tester.pumpAndSettle();
      expect(find.text('2.00 KiB'), findsOneWidget);
      expect(find.text('2.00 MiB'), findsNWidgets(2));
      await tester.tap(find.byType(TrafficUsage));
      await tester.pump();
      if (const bool.fromEnvironment('MOTION_CAPTURE')) {
        for (var i = 0; i < 7; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await capture(
            tester,
            'motion-dialog-${brightness.name}/${i.toString().padLeft(3, '0')}',
          );
        }
      }
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TrafficInsightsView), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'traffic-detail-${brightness.name}');
      globalState.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.byType(TrafficInsightsView), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('populated profiles and proxy list $brightness', (
      tester,
    ) async {
      await show(
        tester,
        brightness: brightness,
        page: PageLabel.profiles,
        reduce: true,
      );
      expect(find.text('日常网络'), findsWidgets);
      expect(tester.takeException(), isNull);
      await capture(tester, 'profiles-populated-${brightness.name}');
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.edit), findsOneWidget);
      await capture(tester, 'profile-actions-${brightness.name}');
      Navigator.of(tester.element(find.byType(CommonPopupMenu).first)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('profile-sort')));
      await tester.pumpAndSettle();
      expect(find.byType(ReorderableProfilesSheet), findsOneWidget);
      Navigator.of(tester.element(find.byType(ReorderableProfilesSheet))).pop();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await show(
        tester,
        brightness: brightness,
        page: PageLabel.proxies,
        reduce: true,
        groups: [
          Group(
            type: GroupType.Selector,
            name: '节点选择',
            all: const [
              Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
              Proxy(name: '新加坡 · 长名称节点用于验证窄屏显示 02', type: 'Trojan'),
              Proxy(name: '法兰克福 03', type: 'Shadowsocks'),
            ],
          ),
        ],
      );
      expect(find.text('东京 · 高速线路 01'), findsWidgets);
      expect(tester.takeException(), isNull);
      await capture(tester, 'proxies-populated-${brightness.name}');
      await tester.tap(find.byTooltip(appLocalizations.more).first);
      await tester.pumpAndSettle();
      expect(find.text('显示与筛选'), findsOneWidget);
      expect(find.text(appLocalizations.switchProxy), findsNothing);
      expect(find.text('路由工具'), findsOneWidget);
      await capture(tester, 'proxy-actions-${brightness.name}');
      final beforeHidden = ProviderScope.containerOf(
        tester.element(find.byType(ProxiesView)),
      ).read(proxiesStyleSettingProvider).showHiddenItems;
      await tester.tap(find.text(appLocalizations.showHiddenItems));
      await tester.pumpAndSettle();
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(ProxiesView)),
        ).read(proxiesStyleSettingProvider).showHiddenItems,
        !beforeHidden,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    for (final surfaceStyle in [
      FluxoraSurfaceStyle.hybrid,
      FluxoraSurfaceStyle.liquid,
    ]) {
      for (final width in [390.0, 1200.0]) {
        testWidgets(
          'connection configuration sections $brightness $surfaceStyle $width',
          (tester) async {
            await show(
              tester,
              brightness: brightness,
              page: PageLabel.tools,
              reduce: true,
              size: Size(width, 844),
              surfaceStyle: surfaceStyle,
            );
            final config = find.text(appLocalizations.basicConfig).first;
            await tester.ensureVisible(config);
            await tester.tap(config);
            await tester.pumpAndSettle();
            expect(find.byType(ConfigView), findsOneWidget);
            expect(find.text('连接基础'), findsOneWidget);
            final suffix =
                '${surfaceStyle.name}-${brightness.name}-${width.toInt()}';
            await capture(tester, 'config-$suffix');
            await tester.scrollUntilVisible(
              find.text(appLocalizations.experimental),
              240,
              scrollable: find
                  .descendant(
                    of: find.byType(ConfigView),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            await tester.pumpAndSettle();
            await capture(tester, 'config-advanced-$suffix');
            await tester.scrollUntilVisible(
              find.text(appLocalizations.general),
              -280,
              scrollable: find
                  .descendant(
                    of: find.byType(ConfigView),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            await tester.tap(find.text(appLocalizations.general));
            await tester.pumpAndSettle();
            await capture(tester, 'config-general-$suffix');
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets('About shows the applied artwork $brightness', (tester) async {
      final container = await show(
        tester,
        brightness: brightness,
        page: PageLabel.tools,
        reduce: true,
      );
      final scroll = find
          .descendant(
            of: find.byType(ToolsView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text(appLocalizations.about),
        350,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.about));
      await tester.pumpAndSettle();
      expect(find.byType(AboutView), findsOneWidget);
      container
          .read(themeSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              appIconStyle: 'sunset',
              useDarkIcon: brightness == Brightness.dark,
            ),
          );
      await tester.pumpAndSettle();
      await capture(tester, 'about-${brightness.name}');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('theme keeps controls reachable at 320px and double text size', (
    tester,
  ) async {
    await show(
      tester,
      size: const Size(320, 740),
      textScale: 2,
      page: PageLabel.tools,
      reduce: true,
    );
    await tester.ensureVisible(find.text(appLocalizations.theme).first);
    await tester.tap(find.text(appLocalizations.theme).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await capture(tester, 'theme-narrow-large-text');
    final dark = find.byKey(const ValueKey('theme-mode-dark'));
    await tester.ensureVisible(dark);
    await tester.tap(dark);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in [
    const Size(375, 812),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('empty dashboard, large text and reduced motion $size', (
      tester,
    ) async {
      await show(tester, size: size, empty: true, reduce: true, textScale: 2);
      expect(tester.takeException(), isNull);
      await capture(tester, 'empty-${size.width.toInt()}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
  for (final brightness in Brightness.values) {
    for (final size in [const Size(390, 844), const Size(1280, 900)]) {
      testWidgets('motion state and navigation frames $brightness $size', (
        tester,
      ) async {
        final container = await show(
          tester,
          brightness: brightness,
          size: size,
          systemProxy: true,
        );
        final controller = globalState.appController as _VisualController;
        final prefix = 'motion-${size.width.toInt()}-${brightness.name}';
        var frame = 0;
        Future<void> frames(int count) async {
          for (var i = 0; i < count; i++) {
            await tester.pump(const Duration(milliseconds: 40));
            await capture(
              tester,
              '$prefix/${(frame++).toString().padLeft(3, '0')}',
            );
          }
        }

        await frames(2);
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump();
        expect(find.text(appLocalizations.startVpn), findsOneWidget);
        expect(find.byKey(const ValueKey('connection-power')), findsOneWidget);
        expect(find.text(appLocalizations.connectionConnected), findsNothing);
        await frames(6);
        container.read(runTimeProvider.notifier).value = 156000;
        controller.operation!.complete();
        await tester.pump();
        await frames(7);
        expect(find.text(appLocalizations.serviceRunning), findsOneWidget);
        container.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.checking;
        await frames(2);
        expect(find.text(appLocalizations.checking), findsOneWidget);
        container.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.limited;
        await frames(2);
        expect(find.text(appLocalizations.connectionLimited), findsOneWidget);
        container.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.reachable;
        await frames(2);
        expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump();
        expect(find.text(appLocalizations.stopVpn), findsOneWidget);
        await frames(6);
        container.read(runTimeProvider.notifier).value = null;
        controller.operation!.complete();
        await tester.pump();
        await frames(7);
        expect(
          find.text(appLocalizations.connectionDisconnected),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump();
        controller.operation!.completeError(
          StateError('Controlled connection failure'),
        );
        await tester.pump();
        await frames(4);
        expect(find.text('Controlled connection failure'), findsOneWidget);
        if (size.width < 600) {
          expect(
            tester
                .getRect(find.textContaining('Controlled connection failure'))
                .bottom,
            lessThan(tester.getRect(find.byType(AuroraBottomNavBar)).top),
            reason: 'failure feedback must stay above the floating navigation',
          );
        } else {
          expect(
            tester
                .getSize(find.textContaining('Controlled connection failure'))
                .width,
            greaterThanOrEqualTo(240),
            reason: 'sidebar content must retain a readable snackbar width',
          );
        }
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final starting = controller.operation!;
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump();
        expect(container.read(connectionTargetProvider), isFalse);
        starting.complete();
        controller.operation!.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(container.read(connectionTargetProvider), isNull);
        expect(
          find.text(appLocalizations.connectionDisconnected),
          findsOneWidget,
        );
        final navigation = size.width < 600
            ? find.byType(AuroraBottomNavBar)
            : find.byType(AuroraNavigationRail);
        await tester.tap(
          find.descendant(
            of: navigation,
            matching: find.byIcon(Icons.tune_rounded),
          ),
        );
        await tester.pump();
        await frames(6);
        expect(find.byType(ToolsView), findsOneWidget);
        expect(container.read(currentPageLabelProvider), PageLabel.tools);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
  for (final brightness in Brightness.values) {
    testWidgets(
      'network result motion uses only supplied result states $brightness',
      (tester) async {
        final prior = detectionState.state.value;
        addTearDown(() => detectionState.state.value = prior);
        detectionState.state.value = const NetworkDetectionState(
          isLoading: true,
          ipInfo: null,
        );
        await show(
          tester,
          brightness: brightness,
          dashboardWidgets: [DashboardWidget.startButton],
        );
        var frame = 0;
        for (final result in [
          const NetworkDetectionState(
            isLoading: false,
            ipInfo: IpInfo(ip: '2001:db8::42', countryCode: '', country: '日本'),
          ),
          const NetworkDetectionState(
            isLoading: false,
            ipInfo: IpInfo(ip: '192.0.2.42', countryCode: 'SG'),
          ),
          const NetworkDetectionState(
            isLoading: false,
            ipInfo: IpInfo(ip: '192.0.2.43', countryCode: 'ZZ'),
          ),
          const NetworkDetectionState(
            isLoading: false,
            ipInfo: null,
            errorMessage: '检测失败',
          ),
        ]) {
          detectionState.state.value = result;
          await tester.pump();
          expect(
            find.descendant(
              of: find.byKey(const ValueKey('connection-ip')),
              matching: find.text(result.ipInfo?.ip ?? '—'),
            ),
            findsOneWidget,
          );
          expect(find.byType(FadeThroughBox), findsNothing);
          for (var i = 0; i < 7; i++) {
            await tester.pump(const Duration(milliseconds: 40));
            await capture(
              tester,
              'motion-network-${brightness.name}/${(frame++).toString().padLeft(3, '0')}',
            );
          }
          expect(
            find.descendant(
              of: find.byKey(const ValueKey('connection-ip')),
              matching: find.text(result.ipInfo?.ip ?? '—'),
            ),
            findsOneWidget,
          );
          switch (result.ipInfo?.ip) {
            case '2001:db8::42':
              expect(find.text('🇯🇵'), findsOneWidget);
            case '192.0.2.42':
              expect(find.text('🇸🇬'), findsOneWidget);
            default:
              expect(find.text('🇯🇵'), findsNothing);
          }
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets(
      'proxy selection motion follows persisted selection $brightness',
      (tester) async {
        final container = await show(
          tester,
          brightness: brightness,
          page: PageLabel.proxies,
          groups: [
            Group(
              type: GroupType.Selector,
              name: '节点选择',
              all: const [
                Proxy(name: '东京 · 高速线路 01', type: 'VLESS'),
                Proxy(name: '新加坡 02', type: 'Trojan'),
              ],
            ),
          ],
        );
        await capture(tester, 'motion-node-${brightness.name}/000');
        final profile = container.read(currentProfileProvider)!;
        container
            .read(profilesProvider.notifier)
            .setProfile(profile.copyWith(selectedMap: {'节点选择': '新加坡 02'}));
        await tester.pump();
        for (var i = 1; i <= 7; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await capture(
            tester,
            'motion-node-${brightness.name}/${i.toString().padLeft(3, '0')}',
          );
        }
        final tiles = tester.widgetList<FluxoraProxyTile>(
          find.byType(FluxoraProxyTile),
        );
        expect(tiles.singleWhere((w) => w.name == '新加坡 02').selected, isTrue);
        expect(
          tiles.singleWhere((w) => w.name == '东京 · 高速线路 01').selected,
          isFalse,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets(
      'speed graph renders supplied samples with local motion $brightness',
      (tester) async {
        final container = await show(
          tester,
          brightness: brightness,
          dashboardWidgets: [DashboardWidget.networkSpeed],
        );
        final samples = container.read(trafficsProvider.notifier);
        samples.addTraffic(Traffic(down: 16384, up: 2048));
        samples.addTraffic(Traffic(down: 32768, up: 4096));
        dashboardRefreshManager.tick1s.value++;
        await tester.pump(const Duration(milliseconds: 400));
        await capture(tester, 'motion-chart-${brightness.name}/000');
        samples.addTraffic(Traffic(down: 65536, up: 8192));
        dashboardRefreshManager.tick1s.value++;
        await tester.pump();
        for (var i = 1; i <= 9; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await capture(
            tester,
            'motion-chart-${brightness.name}/${i.toString().padLeft(3, '0')}',
          );
        }
        expect(find.text('64.0 KB/s'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets(
      'desktop card hover keeps layout and pointer feedback $brightness',
      (tester) async {
        await show(tester, brightness: brightness, size: const Size(1280, 900));
        final target = find.byType(NetworkSpeed);
        final before = tester.getRect(target);
        final mouse = await tester.createGesture(
          kind: ui.PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(target));
        for (var i = 0; i < 7; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await capture(
            tester,
            'motion-hover-${brightness.name}/${i.toString().padLeft(3, '0')}',
          );
        }
        expect(tester.getRect(target), before);
        await mouse.removePointer();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }
}

Future<void> capture(WidgetTester tester, String name) async {
  final output = Platform.environment['FLUXORA_PHASE16_CAPTURE_DIR'];
  const aurora = bool.fromEnvironment('AURORA_CAPTURE');
  const motion = bool.fromEnvironment('MOTION_CAPTURE');
  if (output == null &&
      !motion &&
      !aurora &&
      !const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
    return;
  }
  final folder = motion
      ? 'motion_full'
      : aurora
      ? 'aurora_refresh'
      : 'ui_refinement';
  await tester.runAsync(() async {
    for (final element in tester.elementList(find.byType(Image))) {
      final image = element.widget as Image;
      final source = image.image is ResizeImage
          ? (image.image as ResizeImage).imageProvider
          : image.image;
      if (source is AssetImage) await precacheImage(image.image, element);
    }
  });
  await tester.pump();
  await captureFlutterFrame(
    tester,
    find.byKey(const ValueKey('refinement-capture')),
    output == null ? 'build/$folder/captures/$name.png' : '$output/$name.png',
  );
}
