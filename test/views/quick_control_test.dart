import 'dart:async';
import 'dart:convert';
import 'package:fluxora/application.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:fluxora/manager/clash_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/common/brand_icons.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/quick_control.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/widgets/app_brand_icon.dart';
import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';
import '../support/render_capture.dart';

class _Controller extends RecordingAppController {
  _Controller(super.context, super.ref);
  Completer<void>? command;
  int starts = 0;
  int configSchedules = 0;
  @override
  void updateClashConfigDebounce() => configSchedules++;
  @override
  Future<void> updateStatus(bool start) {
    starts++;
    return (command = Completer<void>()).future;
  }
}

class _Settings extends AppSetting {
  Future<void>? saving;
  @override
  Future<void> updateQuickControl(QuickControlPreferences value) =>
      saving = super.updateQuickControl(value);
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUpAll(() async {
    // Complete the singleton before widget tests create their fake-time zones.
    await preferences.sharedPreferencesCompleter.future;
    // Pin the desktop singleton before individual tests override the platform.
    System.platformOverride = 'windows';
    expect(window, isNotNull);
    System.platformOverride = null;
  });
  setUp(resetPhaseAcceptance);
  tearDown(() {
    globalState.cardOnlyMode.value = false;
    System.platformOverride = null;
    TunReadbackService.instance.lastReadback.value = null;
    SystemProxyReadbackService.instance.lastReadback.value = null;
  });
  late WidgetRef viewRef;
  late _Controller controller;
  QuickControlWindow? floatingWindow;
  var windowCalls = <MethodCall>[];

  Future<void> pump(
    WidgetTester tester, {
    String platform = 'android',
    Brightness brightness = Brightness.light,
    Size size = const Size(400, 820),
    double scale = 1,
    bool running = false,
    bool hasProfile = true,
    String? error,
    bool settings = false,
    bool floating = false,
    bool sharedFloating = false,
    bool mockDesktopWindow = false,
    bool mobileFloating = false,
    VoidCallback? onClose,
    EdgeInsets viewInsets = EdgeInsets.zero,
    bool liveConfigListener = false,
    bool showPanel = true,
    bool reduced = true,
    Locale locale = const Locale('zh', 'CN'),
  }) async {
    System.platformOverride = platform.toLowerCase();
    if (floating || mockDesktopWindow) {
      windowCalls = [];
      floatingWindow = sharedFloating
          ? quickControlWindow
          : QuickControlWindow(
              onForeground: () async {},
              onBackground: () async {},
            );
      const windowChannel = MethodChannel('window_manager');
      const trayChannel = MethodChannel('tray_manager');
      const screenChannel = MethodChannel(
        'dev.leanflutter.plugins/screen_retriever',
      );
      const nativeChannel = MethodChannel('fluxora/quick_control_window');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        windowChannel,
        (call) async {
          windowCalls.add(call);
          if (call.method == 'getBounds') {
            return {'x': 100.0, 'y': 80.0, 'width': 1000.0, 'height': 720.0};
          }
          if (call.method.startsWith('is')) return call.method == 'isResizable';
          return null;
        },
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        trayChannel,
        (_) async => {'x': 1800.0, 'y': 1042.0, 'width': 24.0, 'height': 24.0},
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        screenChannel,
        (_) async => {
          'displays': [
            {
              'id': 'main',
              'size': {'width': 1920.0, 'height': 1080.0},
              'visiblePosition': {'dx': 0.0, 'dy': 0.0},
              'visibleSize': {'width': 1920.0, 'height': 1040.0},
              'scaleFactor': 1,
            },
          ],
        },
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        nativeChannel,
        (_) async => true,
      );
      addTearDown(() async {
        await floatingWindow!.dismiss();
        if (!sharedFloating) floatingWindow!.dispose();
        for (final channel in [
          windowChannel,
          trayChannel,
          screenChannel,
          nativeChannel,
        ]) {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          );
        }
      });
    }
    globalState.config = globalState.config.copyWith(
      profiles: hasProfile
          ? [
              const Profile(
                id: 'quick-test',
                autoUpdateDuration: Duration(days: 1),
                label: 'Test',
                currentGroupName: 'Proxy',
                selectedMap: {'Proxy': 'Tokyo • Streaming'},
              ),
            ]
          : [],
      currentProfileId: hasProfile ? 'quick-test' : null,
      networkProps: const NetworkProps(systemProxy: false),
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.appState = globalState.appState.copyWith(
      viewSize: size,
      brightness: brightness,
    );
    Widget configListener(Widget child) =>
        liveConfigListener ? ClashManager(child: child) : child;
    var first = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSettingProvider.overrideWith(_Settings.new)],
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: locale,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: fluxoraMaterialTheme(
            ThemeData(
              platform: TargetPlatform.values.byName(platform),
              fontFamily: 'HarmonyOS_Sans',
              colorScheme: fluxoraSchemeFromSeed(
                brightness: brightness,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
              viewInsets: viewInsets,
            ),
            child: RepaintBoundary(
              key: const ValueKey('quick-capture'),
              child: floating
                  ? QuickControlWindowHost(
                      controller: floatingWindow,
                      child: child!,
                    )
                  : mobileFloating
                  ? MobileQuickControlHost(
                      onClose: onClose ?? () {},
                      child: child!,
                    )
                  : child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              viewRef = ref;
              globalState.theme = CommonTheme.of(context, scale);
              globalState.measure = Measure.of(context, scale);
              if (first) {
                controller = _Controller(context, ref);
                globalState.appController = controller;
                first = false;
              }
              return configListener(
                Scaffold(
                  body: settings
                      ? const QuickControlSettings()
                      : !showPanel || floating || mobileFloating
                      ? const SizedBox.expand()
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: QuickControlPanel(onClose: () {}),
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
    viewRef.read(initProvider.notifier).value = true;
    await tester.runAsync(() async {
      final image = ResizeImage(
        AssetImage(
          BrandIcons.asset(
            globalState.config.themeProps.appIconStyle,
            globalState.config.themeProps.useDarkIcon,
          ),
        ),
        width: 34,
      );
      await precacheImage(image, globalState.navigatorKey.currentContext!);
    });
    viewRef.read(groupsProvider.notifier).value = [
      Group(
        name: 'Proxy',
        type: GroupType.Selector,
        now: 'Tokyo • Streaming',
        all: [Proxy(name: 'Tokyo • Streaming', type: 'vless')],
      ),
    ];
    if (running) viewRef.read(runTimeProvider.notifier).value = 90000;
    if (error != null) {
      viewRef.read(connectionOperationErrorProvider.notifier).state = error;
    }
    viewRef.read(connectionCheckProvider.notifier).state = running
        ? ConnectionCheck.reachable
        : ConnectionCheck.untested;
    if (floating) {
      expect(await floatingWindow!.toggle(), isTrue);
    }
    if (mobileFloating) globalState.cardOnlyMode.value = true;
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    const dir = String.fromEnvironment('QUICK_CONTROL_CAPTURE_DIR');
    if (dir.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('quick-capture')),
        '$dir/$name.png',
      );
    }
  }

  Future<void> tapPersistedSetting(WidgetTester tester, Finder target) async {
    // The real persistence implementation encodes in an isolate. Run the tap
    // and await that operation outside fake time, then render the result.
    await tester.runAsync(() async {
      await tester.tap(target);
      final settings = viewRef.read(appSettingProvider.notifier) as _Settings;
      try {
        await settings.saving;
      } catch (_) {
        // QuickControlSettings displays save failures; assert that below.
      }
    });
    await tester.pumpAndSettle();
  }

  for (final platform in ['windows', 'macOS', 'linux', 'android', 'iOS']) {
    for (final brightness in Brightness.values) {
      testWidgets('$platform $brightness renders with real Flutter', (
        tester,
      ) async {
        await pump(
          tester,
          platform: platform,
          brightness: brightness,
          running: true,
        );
        expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(tester, '$platform-${brightness.name}');
      });
    }
  }

  for (final platform in ['android', 'iOS']) {
    testWidgets(
      '$platform brand opens the app without changing its page or VPN',
      (tester) async {
        await pump(tester, platform: platform, showPanel: false);
        final navigator = globalState.navigatorKey.currentState!;
        final opened = showQuickControl();
        await tester.pumpAndSettle();
        // Opening the main UI must remain available during a pending connection.
        viewRef.read(connectionTargetProvider.notifier).state = true;
        await tester.pump();
        await tester.tap(find.text('Fluxora'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(globalState.navigatorKey.currentState, same(navigator));
        expect(navigator.canPop(), isFalse);
        expect(controller.starts, 0);
        expect(viewRef.read(connectionTargetProvider), isTrue);
        await opened;
      },
    );
  }

  for (final platform in ['windows', 'macOS', 'linux']) {
    testWidgets('$platform brand restores the main application', (
      tester,
    ) async {
      // Exercise window operations with fake channels, without background Core
      // refreshes or host network changes.
      globalState.isExiting = true;
      addTearDown(() => globalState.isExiting = false);
      await pump(
        tester,
        platform: platform,
        showPanel: false,
        mockDesktopWindow: true,
        floating: platform == 'windows',
        sharedFloating: platform == 'windows',
      );
      final navigator = globalState.navigatorKey.currentState!;
      Future<void>? opened;
      if (platform != 'windows') {
        opened = showQuickControl();
        await tester.pumpAndSettle();
      }
      windowCalls.clear();
      await tester.tap(find.byType(AppBrandIcon));
      await tester.pumpAndSettle();
      expect(find.byType(QuickControlPanel), findsNothing);
      expect(globalState.navigatorKey.currentState, same(navigator));
      expect(
        windowCalls.map((c) => c.method),
        containsAllInOrder(['show', 'focus']),
      );
      if (platform == 'windows') {
        expect(quickControlWindow.active, isFalse);
        expect(quickControlWindow.ownsGeometry, isFalse);
        expect(
          windowCalls.any(
            (c) => c.method == 'setBounds' && c.arguments['width'] == 1000,
          ),
          isTrue,
        );
      }
      if (platform != 'macOS') {
        expect(
          windowCalls
              .lastWhere((c) => c.method == 'setSkipTaskbar')
              .arguments['isSkipTaskbar'],
          isFalse,
        );
      }
      expect(controller.starts, 0);
      await opened;
    });
  }

  testWidgets(
    'brand entry has a touch target and supports keyboard activation',
    (tester) async {
      await pump(tester, showPanel: false);
      final opened = showQuickControl();
      await tester.pumpAndSettle();
      final brand = find.byTooltip(appLocalizations.quickControlApplication);
      expect(tester.getSize(brand).height, greaterThanOrEqualTo(48));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(controller.starts, 0);
      await opened;
    },
  );

  testWidgets('repeated close animates without popping the underlying page', (
    tester,
  ) async {
    await pump(tester, showPanel: false, reduced: false);
    final navigator = globalState.navigatorKey.currentState!;
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Text('Existing application page')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    final close = find.byTooltip(appLocalizations.close);
    final closeAgain = tester
        .widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.close_rounded),
        )
        .onPressed!;
    await tester.tap(close);
    closeAgain();
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Existing application page'), findsOneWidget);
    expect(navigator.canPop(), isTrue);
    await opened;
  });

  testWidgets('Android brand hands off once and waits for the native host', (
    tester,
  ) async {
    await pump(tester, mobileFloating: true);
    const channel = MethodChannel('vpn');
    final handoff = Completer<bool>();
    var launches = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'openApplication') {
        launches++;
        return handoff.future;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final brand = find.byTooltip(appLocalizations.quickControlApplication);
    await tester.tap(brand);
    await tester.tap(brand);
    await tester.pump();
    expect(launches, 1);
    handoff.complete(true);
    await tester.pumpAndSettle();
    expect(globalState.cardOnlyMode.value, isTrue);
    expect(controller.starts, 0);
    // Only Android's confirmed host change may reveal the main UI.
    globalState.cardOnlyMode.value = false;
    await tester.pumpAndSettle();
    expect(find.byType(QuickControlPanel), findsNothing);
  });

  testWidgets('Android long-press tile preference defaults to quick control', (
    tester,
  ) async {
    await pump(tester, platform: 'android', settings: true);
    const channel = MethodChannel('vpn');
    final saved = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'setTileLongPressQuickControl') {
        saved.add(call.arguments as bool);
        return true;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final tileBehavior = find.widgetWithText(
      SwitchListTile,
      appLocalizations.quickControlTileLongPress,
    );
    expect(tileBehavior, findsOneWidget);
    expect(tester.widget<SwitchListTile>(tileBehavior).value, isTrue);
    await tapPersistedSetting(tester, tileBehavior);
    expect(tester.widget<SwitchListTile>(tileBehavior).value, isFalse);
    expect(
      viewRef.read(appSettingProvider).quickControl.tileLongPressQuickControl,
      isFalse,
    );
    expect(saved, [false]);
    final storage = await tester.runAsync(
      () => preferences.sharedPreferencesCompleter.future,
    );
    expect(
      Config.fromJson(
        jsonDecode(storage!.getString(configKey)!),
      ).appSetting.quickControl.tileLongPressQuickControl,
      isFalse,
    );
    await capture(tester, 'android-tile-settings');
    final reset = find.widgetWithText(
      OutlinedButton,
      appLocalizations.quickControlRestore,
    );
    await tester.ensureVisible(reset);
    await tapPersistedSetting(tester, reset);
    expect(
      viewRef.read(appSettingProvider).quickControl.tileLongPressQuickControl,
      isTrue,
    );
    expect(saved, [false, true]);
    expect(
      Config.fromJson(
        jsonDecode(storage.getString(configKey)!),
      ).appSetting.quickControl.tileLongPressQuickControl,
      isTrue,
    );
  });

  testWidgets('failed tile preference remains unchanged and can be retried', (
    tester,
  ) async {
    await pump(tester, platform: 'android', settings: true);
    const channel = MethodChannel('vpn');
    var saved = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'setTileLongPressQuickControl') return saved;
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final tileBehavior = find.widgetWithText(
      SwitchListTile,
      appLocalizations.quickControlTileLongPress,
    );
    await tapPersistedSetting(tester, tileBehavior);
    expect(
      viewRef.read(appSettingProvider).quickControl.tileLongPressQuickControl,
      isTrue,
    );
    expect(
      find.text(appLocalizations.uiSettingsCouldNotBeSavedPleaseRetry),
      findsOneWidget,
    );
    saved = true;
    await tapPersistedSetting(tester, tileBehavior);
    expect(
      viewRef.read(appSettingProvider).quickControl.tileLongPressQuickControl,
      isFalse,
    );
    expect(
      find.text(appLocalizations.uiSettingsCouldNotBeSavedPleaseRetry),
      findsNothing,
    );
    expect(controller.starts, 0);
  });

  testWidgets('failed brand handoff keeps the card and allows retry', (
    tester,
  ) async {
    await pump(tester, mobileFloating: true, running: true);
    const channel = MethodChannel('vpn');
    var succeed = false;
    var launches = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'openApplication') {
        launches++;
        if (!succeed) throw PlatformException(code: 'activity-unavailable');
        return true;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final brand = find.byTooltip(appLocalizations.quickControlApplication);
    await tester.tap(brand);
    await tester.pumpAndSettle();
    expect(find.textContaining('activity-unavailable'), findsOneWidget);
    expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
    expect(globalState.cardOnlyMode.value, isTrue);
    expect(controller.starts, 0);
    succeed = true;
    await tester.tap(brand);
    await tester.pumpAndSettle();
    expect(launches, 2);
    expect(find.textContaining('activity-unavailable'), findsNothing);
  });

  testWidgets(
    'floating host hover has an overlay and does not replace content',
    (tester) async {
      await pump(
        tester,
        platform: 'windows',
        floating: true,
        size: const Size(400, 660),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        tester.getCenter(find.byTooltip(appLocalizations.quickControlSettings)),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(find.byKey(const ValueKey('quick-control-power')), findsOneWidget);
      await mouse.removePointer();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'stopped desktop controls edit desired modes without a running service',
    (tester) async {
      await pump(tester, platform: 'windows', liveConfigListener: true);
      controller.configSchedules = 0;
      var observations = 0;
      SystemProxyReadbackService.processRunOverride = (_, _) async {
        observations++;
        throw StateError('Stopped controls must not read the host proxy');
      };
      TunReadbackService.listInterfaceNamesOverride = () async {
        observations++;
        throw StateError('Stopped controls must not enumerate host TUN');
      };
      addTearDown(() {
        SystemProxyReadbackService.processRunOverride = null;
        TunReadbackService.listInterfaceNamesOverride = null;
      });
      for (final label in [
        appLocalizations.systemProxy,
        appLocalizations.tun,
      ]) {
        final finder = find.widgetWithText(SwitchListTile, label);
        expect(tester.widget<SwitchListTile>(finder).onChanged, isNotNull);
        await tester.ensureVisible(finder);
        for (final enabled in [true, false]) {
          await tester.tap(finder);
          await tester.pumpAndSettle();
          expect(tester.widget<SwitchListTile>(finder).value, enabled);
          expect(
            label == appLocalizations.tun
                ? viewRef.read(patchClashConfigProvider).tun.enable
                : viewRef.read(networkSettingProvider).systemProxy,
            enabled,
          );
        }
      }
      expect(viewRef.read(runTimeProvider), isNull);
      expect(viewRef.read(quickActionActivityProvider).error, isNull);
      expect(controller.starts, 0);
      expect(controller.configSchedules, 0);
      expect(observations, 0);
    },
  );

  testWidgets('idle TUN preference guard preserves other config updates', (
    tester,
  ) async {
    await pump(tester, platform: 'windows', liveConfigListener: true);
    controller.configSchedules = 0;
    viewRef
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith(mixedPort: state.mixedPort + 1));
    await tester.pumpAndSettle();
    expect(controller.configSchedules, 1);
    viewRef.read(runTimeProvider.notifier).value = 100;
    await tester.pumpAndSettle();
    controller.configSchedules = 0;
    viewRef
        .read(patchClashConfigProvider.notifier)
        .updateState((state) => state.copyWith.tun(enable: !state.tun.enable));
    await tester.pumpAndSettle();
    expect(controller.configSchedules, 1);
    expect(controller.starts, 0);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('floating destinations stay in the panel $brightness', (
      tester,
    ) async {
      await pump(
        tester,
        platform: 'windows',
        floating: true,
        brightness: brightness,
        size: const Size(400, 660),
      );
      await capture(tester, 'floating-${brightness.name}-home');
      await tester.tap(find.byTooltip(appLocalizations.quickControlSettings));
      await tester.pumpAndSettle();
      expect(floatingWindow!.active, isTrue);
      expect(floatingWindow!.page, QuickControlPage.settings);
      expect(find.byType(QuickControlSettings), findsOneWidget);
      await capture(tester, 'floating-${brightness.name}-settings');
      // Dropdowns and tooltips require the same local Overlay as dialogs.
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(floatingWindow!.page, QuickControlPage.home);
      await tester.tap(find.text(appLocalizations.quickControlDiagnostics));
      await tester.pumpAndSettle();
      expect(floatingWindow!.page, QuickControlPage.diagnostics);
      await capture(tester, 'floating-${brightness.name}-diagnostics');
      expect(find.text(appLocalizations.connectionDns), findsNothing);
      final dns = find.byKey(const ValueKey('details-dns-query'));
      expect(dns, findsNothing);
      final advanced = find.byKey(const ValueKey('connection-advanced'));
      await tester.ensureVisible(advanced);
      await tester.tap(advanced);
      await tester.pumpAndSettle();
      await tester.ensureVisible(dns);
      await tester.pumpAndSettle();
      await capture(tester, 'floating-${brightness.name}-diagnostics-advanced');
      await tester.tap(dns);
      await tester.pumpAndSettle();
      expect(find.byType(DnsQueriesView), findsOneWidget);
      expect(floatingWindow!.active, isTrue);
      expect(globalState.navigatorKey.currentState!.canPop(), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DnsQueriesView), findsNothing);
      expect(floatingWindow!.page, QuickControlPage.diagnostics);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(floatingWindow!.page, QuickControlPage.home);
      await tester.tap(find.text(appLocalizations.switchProxy));
      await tester.pumpAndSettle();
      expect(floatingWindow!.page, QuickControlPage.nodes);
      await capture(tester, 'floating-${brightness.name}-nodes');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(floatingWindow!.active, isTrue);
      expect(floatingWindow!.page, QuickControlPage.home);
      expect(controller.pages, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'diagnostics status updates do not rebuild the full details scroll view',
    (tester) async {
      await pump(
        tester,
        platform: 'windows',
        floating: true,
        running: true,
        size: const Size(400, 660),
      );
      await tester.tap(find.text(appLocalizations.quickControlDiagnostics));
      await tester.pumpAndSettle();

      final scroll = find.byKey(const ValueKey('connection-details-scroll'));
      final before = tester.widget<SingleChildScrollView>(scroll);
      viewRef.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.limited;
      await tester.pump();

      expect(
        identical(before, tester.widget<SingleChildScrollView>(scroll)),
        isTrue,
        reason: 'diagnostic status belongs to its card, not the whole page',
      );
      expect(find.byKey(const ValueKey('details-recheck')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('floating stop confirmation stays inside the panel', (
    tester,
  ) async {
    await pump(
      tester,
      platform: 'windows',
      floating: true,
      running: true,
      size: const Size(400, 660),
    );
    viewRef
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            quickControl: const QuickControlPreferences(confirmStop: true),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-control-power')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(globalState.navigatorKey.currentState!.canPop(), isFalse);
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pumpAndSettle();
    expect(controller.starts, 0);
    expect(floatingWindow!.active, isTrue);
    await tester.tap(find.byKey(const ValueKey('quick-control-power')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(appLocalizations.stop),
      ),
    );
    await tester.pump();
    expect(controller.starts, 1);
    controller.command!.complete();
    await tester.pumpAndSettle();
    expect(floatingWindow!.active, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short floating window supports large text and long node lists', (
    tester,
  ) async {
    await pump(
      tester,
      platform: 'windows',
      floating: true,
      size: const Size(320, 400),
      scale: 2,
    );
    viewRef.read(groupsProvider.notifier).value = [
      Group(
        name: 'Proxy',
        type: GroupType.Selector,
        all: List.generate(60, (i) => Proxy(name: 'Node $i', type: 'vless')),
      ),
    ];
    await tester.ensureVisible(find.text(appLocalizations.switchProxy));
    await tester.tap(find.text(appLocalizations.switchProxy));
    await tester.pumpAndSettle();
    expect(floatingWindow!.page, QuickControlPage.nodes);
    expect(tester.takeException(), isNull);
    await capture(tester, 'floating-short-nodes');
    await tester.drag(find.text('Node 0'), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(floatingWindow!.page, QuickControlPage.home);
  });

  testWidgets('320px large text long error remains scrollable', (tester) async {
    await pump(
      tester,
      size: const Size(320, 640),
      scale: 2,
      error: 'Permission denied. ' * 10,
    );
    await capture(tester, 'android-320-large-error');
    await tester.ensureVisible(
      find.byKey(const ValueKey('quick-control-power')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stale and smart-paused traffic is never shown as live speed', (
    tester,
  ) async {
    await pump(tester, running: true);
    final traffic = Traffic(up: 1024, down: 2048);
    viewRef.read(trafficsProvider.notifier).addTraffic(traffic);
    await tester.pump();
    expect(find.text('${traffic.down}/s'), findsOneWidget);
    traffic.id -= 6000;
    dashboardRefreshManager.tick1s.value++;
    await tester.pump();
    expect(find.text('${traffic.down}/s'), findsNothing);
    final fresh = Traffic(up: 2048, down: 4096);
    viewRef.read(trafficsProvider.notifier).addTraffic(fresh);
    viewRef.read(isSmartStoppedProvider.notifier).set(true);
    await tester.pump();
    expect(find.text('${fresh.down}/s'), findsNothing);
    viewRef.read(isSmartStoppedProvider.notifier).set(false);
    await tester.pump();
    expect(find.text('${fresh.down}/s'), findsOneWidget);
  });
  testWidgets('a pending node operation does not prevent an explicit stop', (
    tester,
  ) async {
    await pump(tester, running: true);
    final gate = Completer<void>();
    final activity = viewRef.read(quickActionActivityProvider);
    final selecting = activity.run('node', () => gate.future);
    await tester.pump();
    await capture(tester, 'node-pending-stop');
    await tester.tap(find.byKey(const ValueKey('quick-control-power')));
    await tester.pump();
    try {
      expect(controller.starts, 1);
      expect(activity.pending, 'stop');
      gate.complete();
      await selecting;
      expect(activity.pending, 'stop');
    } finally {
      if (!gate.isCompleted) gate.complete();
      controller.command?.complete();
      await selecting;
      await tester.pumpAndSettle();
    }
  });

  testWidgets('no profile state offers settings without enabling power', (
    tester,
  ) async {
    await pump(tester, hasProfile: false);
    expect(find.text(appLocalizations.checkOrAddProfile), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('quick-control-power')),
    );
    expect(button.onPressed, isNull);
    await capture(tester, 'no-profile');
  });

  testWidgets('TUN only shows enabled after OS observation confirms it', (
    tester,
  ) async {
    await pump(tester, running: true, platform: 'windows');
    viewRef.read(realTunEnableProvider.notifier).value = true;
    TunReadbackService.instance.lastReadback.value = TunReadback.unknown(
      'windows',
    );
    await tester.pumpAndSettle();
    final unknown = find.widgetWithText(CheckboxListTile, appLocalizations.tun);
    expect(unknown, findsOneWidget);
    expect(tester.widget<CheckboxListTile>(unknown).value, isNull);
    TunReadbackService.instance.lastReadback.value = TunReadback(
      actualState: TunActualState.disabled,
      platform: 'windows',
      checkedAt: DateTime.now(),
    );
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(SwitchListTile, appLocalizations.tun);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    TunReadbackService.instance.lastReadback.value = TunReadback(
      actualState: TunActualState.enabled,
      platform: 'windows',
      checkedAt: DateTime.now(),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
  });
  testWidgets(
    'pending click coalesces, failure stays visible and retry succeeds',
    (tester) async {
      await pump(tester);
      final power = find.byKey(const ValueKey('quick-control-power'));
      await tester.ensureVisible(power);
      await tester.tap(power);
      await tester.pump();
      await tester.tap(power);
      expect(controller.starts, 1);
      controller.command!.completeError(
        StateError('stop failed password=synthetic-secret'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('synthetic-secret'), findsNothing);
      expect(find.textContaining('[REDACTED]'), findsOneWidget);
      await capture(tester, 'failure');
      await tester.ensureVisible(power);
      await tester.tap(power);
      expect(controller.starts, 2);
      controller.command!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('[REDACTED]'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'system proxy displays the observed state after a refused disable',
    (tester) async {
      await pump(tester, running: true, platform: 'windows');
      viewRef.read(systemProxyAppliedProvider.notifier).state = null;
      SystemProxyReadbackService.instance.lastReadback.value =
          SystemProxyReadback(
            actualState: SystemProxyActualState.enabled,
            platform: 'windows',
            checkedAt: DateTime.now(),
            host: '127.0.0.1',
            port: 7890,
          );
      await tester.pumpAndSettle();
      final toggle = find.widgetWithText(
        SwitchListTile,
        appLocalizations.systemProxy,
      );
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      SystemProxyReadbackService.instance.lastReadback.value =
          SystemProxyReadback.unknown('windows');
      await tester.pumpAndSettle();
      final unknown = find.widgetWithText(
        CheckboxListTile,
        appLocalizations.systemProxy,
      );
      expect(tester.widget<CheckboxListTile>(unknown).value, isNull);
    },
  );
  testWidgets(
    'all shared lifecycle states update without changing the controller',
    (tester) async {
      await pump(tester);
      viewRef.read(connectionTargetProvider.notifier).state = true;
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.quickControlCancelStart),
        findsOneWidget,
      );
      await capture(tester, 'starting');
      viewRef.read(connectionTargetProvider.notifier).state = false;
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.stopVpn), findsOneWidget);
      viewRef.read(connectionTargetProvider.notifier).state = null;
      viewRef.read(isSmartStoppedProvider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.coreSuspended), findsOneWidget);
      await capture(tester, 'suspended');
      expect(controller.starts, 0);
    },
  );
  testWidgets(
    'quick settings visibility and reset do not change network config',
    (tester) async {
      await pump(tester, settings: true, platform: 'windows');
      final before = viewRef.read(networkSettingProvider);
      viewRef
          .read(appSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              quickControl: const QuickControlPreferences(showMode: false),
            ),
          );
      await tester.pumpAndSettle();
      await capture(tester, 'settings');
      final reset = find.text(appLocalizations.quickControlRestore);
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(
        viewRef.read(appSettingProvider).quickControl,
        const QuickControlPreferences(),
      );
      expect(viewRef.read(networkSettingProvider), before);
    },
  );
  testWidgets('panel opens and closes 100 times with no stacked routes', (
    tester,
  ) async {
    await pump(tester);
    for (var i = 0; i < 100; i++) {
      final opened = showQuickControl();
      await tester.pumpAndSettle();
      unawaited(showQuickControl());
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await opened;
      expect(find.byType(Dialog), findsNothing);
    }
    expect(controller.starts, 0);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'mobile floating destinations return without replacing app $brightness',
      (tester) async {
        var closes = 0;
        await pump(
          tester,
          mobileFloating: true,
          brightness: brightness,
          onClose: () => closes++,
        );
        final mainNavigator = globalState.navigatorKey.currentState;
        final activeController = globalState.appController;
        await capture(tester, 'mobile-floating-${brightness.name}-home');
        await tester.tap(find.byTooltip(appLocalizations.quickControlSettings));
        await tester.pumpAndSettle();
        expect(find.byType(QuickControlSettings), findsOneWidget);
        await capture(tester, 'mobile-floating-${brightness.name}-settings');
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(appLocalizations.quickControlDiagnostics));
        await tester.pumpAndSettle();
        await capture(tester, 'mobile-floating-${brightness.name}-diagnostics');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tap(find.text(appLocalizations.switchProxy));
        await tester.pumpAndSettle();
        await capture(tester, 'mobile-floating-${brightness.name}-nodes');
        expect(mobileQuickControlNavigatorKey.currentState!.canPop(), isTrue);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(closes, 0);
        expect(mobileQuickControlNavigatorKey.currentState!.canPop(), isFalse);
        expect(globalState.navigatorKey.currentState, same(mainNavigator));
        expect(mainNavigator!.canPop(), isFalse);
        expect(globalState.appController, same(activeController));
        // The transparent area below a compact card is also dismissible.
        await tester.tapAt(const Offset(200, 720));
        await tester.pumpAndSettle();
        expect(closes, 1);
        globalState.cardOnlyMode.value = false;
        await tester.pumpAndSettle();
        expect(find.byType(QuickControlFloatingPanel), findsNothing);
        expect(globalState.navigatorKey.currentState, same(mainNavigator));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'mobile Android back returns inside the card before closing its host',
    (tester) async {
      await pump(tester, mobileFloating: true);
      var nativeCloses = 0;
      const channel = MethodChannel('vpn');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'closeCardActivity') nativeCloses++;
        return true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.tap(find.byTooltip(appLocalizations.quickControlSettings));
      await tester.pumpAndSettle();
      final application = ApplicationState();
      expect(await application.didPopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(QuickControlSettings), findsNothing);
      expect(nativeCloses, 0);
      expect(await application.didPopRoute(), isTrue);
      expect(nativeCloses, 1);
      // Native finishes the transparent Activity before clearing the mode.
      expect(globalState.cardOnlyMode.value, isTrue);
      globalState.cardOnlyMode.value = false;
      expect(await application.didPopRoute(), isFalse);
    },
  );

  testWidgets(
    'mobile floating controls handle landscape, keyboard and large text',
    (tester) async {
      await pump(
        tester,
        mobileFloating: true,
        size: const Size(740, 360),
        scale: 1.6,
        viewInsets: const EdgeInsets.only(bottom: 100),
        error:
            'Connection failed. Please check the selected subscription and retry.',
      );
      final control = find.byType(QuickControlFloatingPanel);
      expect(tester.getRect(control).bottom, lessThanOrEqualTo(248));
      await tester.tap(find.byTooltip(appLocalizations.quickControlSettings));
      await tester.pumpAndSettle();
      expect(find.byType(QuickControlSettings), findsOneWidget);
      expect(
        tester.getRect(find.byType(QuickControlSettings)).bottom,
        tester.getRect(control).bottom,
        reason: 'the detail page must not reserve the keyboard height twice',
      );
      await capture(tester, 'mobile-floating-landscape-keyboard');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('mobile quick settings stay in the control card and return', (
    tester,
  ) async {
    await pump(tester, platform: 'android', showPanel: false);
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(appLocalizations.quickControlSettings));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(QuickControlSettings), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quick-control-power')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await opened;
  });

  testWidgets('reduced motion removes the panel route transition', (
    tester,
  ) async {
    await pump(tester);
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.byType(Dialog)))!;
    expect(route.transitionDuration, Duration.zero);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await opened;
  });

  for (final locale in [const Locale('en'), const Locale('zh', 'TW')]) {
    testWidgets(
      '$locale has named controls, usable targets and keyboard close',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await pump(tester, locale: locale, size: const Size(420, 900));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await capture(tester, 'locale-${locale.toLanguageTag()}');
          final opened = showQuickControl();
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          await opened;
          expect(find.byType(Dialog), findsNothing);
          await tester.pumpWidget(const SizedBox());
          // Verify the panel releases its shared clock subscription on teardown.
          // ignore: invalid_use_of_protected_member
          expect(dashboardRefreshManager.tick1s.hasListeners, isFalse);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('panel animation is interruptible and settles without ticking', (
    tester,
  ) async {
    await pump(tester, reduced: false, showPanel: false);
    final opened = showQuickControl();
    await tester.pump();
    for (var frame = 0; frame < 7; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      await capture(tester, 'motion-$frame');
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await opened;
    expect(tester.binding.transientCallbackCount, 0);
    final interrupted = showQuickControl();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await interrupted;
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notification quick control waits for UI and is consumed once', (
    tester,
  ) async {
    await pump(tester);
    const channel = MethodChannel('vpn');
    String? pending = 'quickControl';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'isCardOnlyLaunch') return false;
      if (call.method == 'consumePendingNotificationAction') {
        final value = pending;
        pending = null;
        return value;
      }
      return null;
    });
    addTearDown(() {
      globalState.isService = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    globalState.isService = true;
    final listener = Vpn();
    await listener.consumePendingNotificationAction();
    expect(pending, 'quickControl');
    globalState.isService = false;
    viewRef.read(initProvider.notifier).value = false;
    await listener.consumePendingNotificationAction();
    expect(pending, 'quickControl');
    viewRef.read(initProvider.notifier).value = true;
    await Future.wait([
      listener.consumePendingNotificationAction(),
      listener.consumePendingNotificationAction(),
    ]);
    await tester.pumpAndSettle();
    expect(pending, isNull);
    expect(find.byType(Dialog), findsOneWidget);
    expect(controller.starts, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets('tray handoff dismisses the in-app panel and preserves home', (
    tester,
  ) async {
    await pump(tester, showPanel: false);
    final navigator = globalState.navigatorKey.currentState!;
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await dismissQuickControl();
    await tester.pumpAndSettle();
    await opened;
    expect(find.byType(Dialog), findsNothing);
    expect(globalState.navigatorKey.currentState, same(navigator));
    expect(navigator.canPop(), isFalse);
    expect(controller.starts, 0);
    final reopened = showQuickControl();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await dismissQuickControl();
    await tester.pumpAndSettle();
    await reopened;
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening settings closes the old panel and can open it again', (
    tester,
  ) async {
    await pump(tester);
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    final oldRoute = ModalRoute.of(tester.element(find.byType(Dialog)))!;
    // A standalone settings entry (for example the tray menu) still replaces
    // the dialog. Navigation from inside the control card stays in that card.
    unawaited(showQuickControlSettings());
    await tester.pumpAndSettle();
    expect(find.byType(QuickControlSettings), findsOneWidget);
    expect(oldRoute.isActive, isFalse);
    await opened;
    await tester.tap(
      find.widgetWithText(FilledButton, appLocalizations.quickControlTitle),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });
}
