import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/media_unlock.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/start_button.dart';
import 'package:fluxora/views/dashboard/widgets/connection_details.dart';
import 'package:fluxora/widgets/widgets.dart' show CommonCard;
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/services/chain_probe_service.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/providers/warp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/phase_acceptance.dart' show PhaseAcceptanceBinding;
import '../../support/render_capture.dart';

/// Exercises the production card with controlled lifecycle futures and sandbox data.
/// Only the dedicated power button can start or stop; body, node and detail taps
/// must not change service state.
class _ControllableController extends AppController {
  _ControllableController(BuildContext context, this.bindingRef)
    : super(context, bindingRef);
  final WidgetRef bindingRef;

  int updateStatusCalls = 0;
  bool? lastRequestedStart;
  int restartCoreCalls = 0;
  int initializationRetries = 0;
  int autoDelayRequests = 0;
  bool delegateAutoDelayAfterStart = false;
  Completer<void>? pendingInitialization;
  int refreshConnectionCheckCalls = 0;
  bool? lastConnectionCheckWasImmediate;
  int connectionRetries = 0;
  bool delegateHealthCheck = false;
  Completer<void>? pending;
  Object? failure;

  @override
  Future<void> autoDelayTestAfterStart() async {
    autoDelayRequests++;
    if (delegateAutoDelayAfterStart) {
      await super.autoDelayTestAfterStart();
    }
  }

  @override
  void refreshConnectionCheck({bool immediate = false}) {
    connectionRetries++;
    refreshConnectionCheckCalls++;
    lastConnectionCheckWasImmediate = immediate;
    bindingRef.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.checking;
    if (delegateHealthCheck) {
      super.refreshConnectionCheck(immediate: immediate);
    }
  }

  @override
  Future<void> updateStatus(bool isStart) {
    updateStatusCalls++;
    lastRequestedStart = isStart;
    if (failure != null) return Future<void>.error(failure!);
    final completer = Completer<void>();
    pending = completer;
    return completer.future;
  }

  @override
  Future<void> restartCore() {
    restartCoreCalls++;
    if (failure != null) return Future<void>.error(failure!);
    return Future<void>.value();
  }

  @override
  Future<void> init({bool retry = false}) async {
    if (retry) initializationRetries++;
    bindingRef.read(connectionOperationErrorProvider.notifier).state = null;
    pendingInitialization = Completer<void>();
    try {
      await pendingInitialization!.future;
      bindingRef.read(initProvider.notifier).value = true;
    } catch (error) {
      bindingRef.read(connectionOperationErrorProvider.notifier).state = error
          .toString();
      rethrow;
    }
  }
}

class _DetailsChain extends ChangeNotifier implements ChainProxyManager {
  @override
  ChainProxyConfig get config => const ChainProxyConfig();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DetailsWarp extends ChangeNotifier implements WarpManager {
  @override
  WarpConfig get config => const WarpConfig();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DetailsCore extends Fake implements ClashHandlerInterface {
  int delayProbes = 0;
  int delayValue = 92;
  final targets = <String>[];
  final hopProviders = <String>[];
  Completer<int>? pendingDelay;
  @override
  Future<String> asyncTestDelay(String url, String proxyName) async {
    delayProbes++;
    targets.add(proxyName);
    final ms = await pendingDelay?.future ?? delayValue;
    return jsonEncode(Delay(name: proxyName, url: url, value: ms));
  }

  @override
  Future<String> asyncTestHopDelay(
    String url,
    String proxyName,
    String provider, {
    required bool Function() isCurrent,
  }) async {
    delayProbes++;
    targets.add(proxyName);
    hopProviders.add(provider);
    if (!isCurrent()) return '';
    final ms = await pendingDelay?.future ?? delayValue;
    return jsonEncode(
      Delay(name: proxyName, url: url, value: ms, timedOut: ms == -1),
    );
  }

  @override
  bool get hasLiveProcess => true;
  @override
  Future<String> getConnections() async => '{"connections":[]}';
}

void main() {
  PhaseAcceptanceBinding();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    detectionState.cancel();
    await Future<void>.delayed(Duration.zero);
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader('HarmonyOS_Sans')..addFont(
          rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
        ))
        .load();
    for (final (family, asset) in [
      ('Twemoji', 'Twemoji.Mozilla.ttf'),
      ('JetBrainsMono', 'JetBrainsMono-Regular.ttf'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$asset'))).load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    final previousCore = clashCore.clashInterface;
    clashCore.clashInterface = _DetailsCore();
    addTearDown(() => clashCore.clashInterface = previousCore);
    globalState.config = const Config(
      themeProps: ThemeProps(),
      networkProps: NetworkProps(systemProxy: true),
    );
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
      brightness: Brightness.dark,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  tearDown(() {
    ProxyOwnership.readForTest = null;
    System.platformOverride = null;
    dashboardRefreshManager.stop();
  });

  /// Pumps the real hero and returns the controller it talks to.
  Future<_ControllableController> pumpHero(
    WidgetTester tester, {
    Brightness brightness = Brightness.dark,
    double textScale = 1.0,
    Size size = const Size(400, 800),
    bool systemProxy = true,
    bool isInit = true,
    bool hasProfile = true,
    bool? proxyApplied = true,
    bool reduceMotion = false,
    bool highContrast = false,
    Locale locale = const Locale('zh', 'CN'),
    TargetPlatform platform = TargetPlatform.windows,
    FluxoraSurfaceStyle material = FluxoraSurfaceStyle.hybrid,
    double? cardWidth,
    Profile? profile,
    ValueNotifier<bool>? activity,
  }) async {
    globalState.config = globalState.config.copyWith(
      networkProps: NetworkProps(systemProxy: systemProxy),
      profiles: profile == null ? [] : [profile],
      currentProfileId: profile?.id,
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    globalState.appState = globalState.appState.copyWith(
      isInit: isInit,
      viewSize: size,
      brightness: brightness,
    );
    _ControllableController? controller;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chainProxyConfigProvider.overrideWith((ref) => _DetailsChain()),
          warpProvider.overrideWith((ref) => _DetailsWarp()),
          startButtonSelectorStateProvider.overrideWith(
            (ref) => StartButtonSelectorState(
              isInit: ref.watch(initProvider),
              hasProfile: hasProfile,
            ),
          ),
          isRestartingCoreProvider.overrideWith((ref) => false),
          systemProxyAppliedProvider.overrideWith((ref) => proxyApplied),
        ],
        child: RepaintBoundary(
          key: const ValueKey('connection-scene'),
          child: MaterialApp(
            navigatorKey: globalState.navigatorKey,
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                disableAnimations: reduceMotion,
                highContrast: highContrast,
              ),
              child: child!,
            ),
            theme: fluxoraMaterialTheme(
              ThemeData(
                platform: platform,
                fontFamily: 'HarmonyOS_Sans',
                fontFamilyFallback: const ['JetBrainsMono'],
                colorScheme: fluxoraSchemeFromSeed(
                  seed: FluxoraColors.brandSeed,
                  brightness: brightness,
                  variant: DynamicSchemeVariant.tonalSpot,
                ),
              ),
              material,
            ),
            home: Consumer(
              builder: (ctx, ref, _) {
                globalState.theme = CommonTheme.of(ctx, textScale);
                globalState.measure = Measure.of(ctx, textScale);
                controller ??= _ControllableController(ctx, ref);
                globalState.appController = controller!;
                return MediaQuery(
                  data: MediaQuery.of(ctx).copyWith(
                    textScaler: TextScaler.linear(textScale),
                    disableAnimations: reduceMotion,
                    highContrast: highContrast,
                  ),
                  child: Scaffold(
                    body: Center(
                      child: RepaintBoundary(
                        key: const ValueKey('start-capture'),
                        child: SizedBox(
                          width:
                              cardWidth ??
                              (size.width < 600 ? size.width - 32 : 520),
                          child: activity == null
                              ? const StartButton()
                              : ValueListenableBuilder<bool>(
                                  valueListenable: activity,
                                  builder: (_, enabled, child) => TickerMode(
                                    enabled: enabled,
                                    child: child!,
                                  ),
                                  child: const StartButton(),
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // Connectivity retries now also observe WinINET. Keep this UI fixture
    // independent of the machine's real proxy settings.
    ProxyOwnership.readForTest = () => proxyApplied == null
        ? null
        : ProxySnapshot(
            enable: proxyApplied ? 1 : 0,
            server: '127.0.0.1:${controller!.effectiveMixedPort}',
          );
    return controller!;
  }

  Future<void> capture(WidgetTester tester, String name) async {
    const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
    if (path.isEmpty) return;
    await captureFlutterFrame(
      tester,
      find.byKey(const ValueKey('start-capture')),
      '$path/$name.png',
    );
  }

  testWidgets(
    'headless auto-delay remains pending until initialization is ready',
    (tester) async {
      final controller = await pumpHero(tester, isInit: false);
      final previousStartTime = globalState.startTime;
      System.platformOverride = 'android';
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 1),
      );
      controller.bindingRef.read(appSettingProvider.notifier).value = controller
          .bindingRef
          .read(appSettingProvider)
          .copyWith(smartDelayLaunch: true);
      addTearDown(() => globalState.startTime = previousStartTime);
      await tester.runAsync(() async {
        await preferences.markPendingAutoDelayTest();
        try {
          await controller.consumePendingAutoDelayTest();
          expect(await preferences.hasPendingAutoDelayTest(), isTrue);
          expect(controller.autoDelayRequests, 0);
          controller.bindingRef.read(initProvider.notifier).value = true;
          await controller.consumePendingAutoDelayTest();
          expect(await preferences.hasPendingAutoDelayTest(), isFalse);
          expect(controller.autoDelayRequests, 1);
          await controller.consumePendingAutoDelayTest();
          expect(controller.autoDelayRequests, 1);
        } finally {
          await preferences.consumePendingAutoDelayTest();
          controller.dispose();
        }
      });
    },
  );

  testWidgets('startup auto-delay checks the setting again before dispatch', (
    tester,
  ) async {
    final previousStartTime = globalState.startTime;
    final previousPlatform = System.platformOverride;
    final controller = await pumpHero(
      tester,
      profile: const Profile(
        id: 'auto-delay-fixture',
        currentGroupName: 'Main',
        autoUpdateDuration: Duration(days: 1),
        selectedMap: {'Main': 'node'},
      ),
    );
    addTearDown(() {
      controller.dispose();
      globalState.startTime = previousStartTime;
      System.platformOverride = previousPlatform;
    });
    System.platformOverride = 'android';
    globalState.startTime = DateTime.now().subtract(const Duration(seconds: 1));
    final ref = controller.bindingRef;
    ref.read(appSettingProvider.notifier).value = ref
        .read(appSettingProvider)
        .copyWith(smartDelayLaunch: true);
    controller.delegateAutoDelayAfterStart = true;
    ref.read(runTimeProvider.notifier).value = 1;
    ref.read(groupsProvider.notifier).value = const [
      Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'node',
        all: [Proxy(name: 'node', type: 'VLESS')],
      ),
    ];
    ref.read(connectionProbeChainProvider.notifier).state = ['node', 'Main'];
    final core = clashCore.clashInterface as _DetailsCore;

    for (var attempt = 0; attempt < 20; attempt++) {
      ref.read(appSettingProvider.notifier).value = ref
          .read(appSettingProvider)
          .copyWith(smartDelayLaunch: true);
      final pending = controller.autoDelayTestAfterStart();
      await tester.pump(const Duration(milliseconds: 2499));
      ref.read(appSettingProvider.notifier).value = ref
          .read(appSettingProvider)
          .copyWith(smartDelayLaunch: false);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      await pending;
    }
    expect(core.delayProbes, 0);
    expect(ref.read(runtimeDelayTestingProvider), isFalse);

    ref.read(appSettingProvider.notifier).value = ref
        .read(appSettingProvider)
        .copyWith(smartDelayLaunch: true);
    final positiveControl = controller.autoDelayTestAfterStart();
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump();
    await positiveControl;
    expect(core.delayProbes, 1);
    expect(ref.read(runtimeDelayTestingProvider), isFalse);
  });

  testWidgets('startup auto-delay protects the real chain manager branch', (
    tester,
  ) async {
    final previousStartTime = globalState.startTime;
    final previousPlatform = System.platformOverride;
    final previousChainConfig = chainProxyManager.config;
    final previousProbeReport = chainProxyManager.lastProbeReport;
    final previousProbeOverride = ChainProxyManager.chainProbeOverride;
    var chainProbes = 0;

    try {
      ChainProxyManager.chainProbeOverride = (_) async {
        chainProbes++;
        return ChainProbeReport(
          mode: ChainHopMode.twoHop,
          isOverallHealthy: true,
          hops: const [],
          timestamp: DateTime.now(),
        );
      };
      ChainProxyManager.setConfigForTest(
        previousChainConfig.copyWith(enable: true),
      );

      final controller = await pumpHero(
        tester,
        profile: const Profile(
          id: 'chain-auto-delay-fixture',
          currentGroupName: 'Main',
          autoUpdateDuration: Duration(days: 1),
          selectedMap: {'Main': 'node'},
        ),
      );
      addTearDown(() {
        controller.dispose();
        globalState.startTime = previousStartTime;
        System.platformOverride = previousPlatform;
      });
      System.platformOverride = 'android';
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 1),
      );
      final ref = controller.bindingRef;
      ref.read(appSettingProvider.notifier).value = ref
          .read(appSettingProvider)
          .copyWith(smartDelayLaunch: true);
      controller.delegateAutoDelayAfterStart = true;
      ref.read(runTimeProvider.notifier).value = 1;
      ref.read(groupsProvider.notifier).value = const [
        Group(
          type: GroupType.Selector,
          name: 'Main',
          now: 'node',
          all: [Proxy(name: 'node', type: 'VLESS')],
        ),
      ];
      final core = clashCore.clashInterface as _DetailsCore;

      for (var attempt = 0; attempt < 20; attempt++) {
        final positive = controller.autoDelayTestAfterStart();
        await tester.pump(const Duration(milliseconds: 2500));
        await tester.pump();
        await positive;
        expect(chainProbes, attempt + 1);

        final cancelled = controller.autoDelayTestAfterStart();
        await tester.pump(const Duration(milliseconds: 2499));
        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: false);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await cancelled;
        expect(chainProbes, attempt + 1);
        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: true);
      }

      expect(chainProbes, 20);
      expect(core.delayProbes, 0);
      expect(ref.read(runtimeDelayTestingProvider), isFalse);
    } finally {
      ChainProxyManager.setConfigForTest(previousChainConfig);
      ChainProxyManager.restoreLastProbeReportForTest(previousProbeReport);
      ChainProxyManager.chainProbeOverride = previousProbeOverride;
    }
  });

  testWidgets(
    'startup auto-delay does not replace an active manual chain probe',
    (tester) async {
      final previousStartTime = globalState.startTime;
      final previousPlatform = System.platformOverride;
      final previousChainConfig = chainProxyManager.config;
      final previousProbeReport = chainProxyManager.lastProbeReport;
      final previousProbeOverride = ChainProxyManager.chainProbeOverride;
      final controller = await pumpHero(
        tester,
        profile: const Profile(
          id: 'chain-probe-overlap-fixture',
          currentGroupName: 'Main',
          autoUpdateDuration: Duration(days: 1),
          selectedMap: {'Main': 'node'},
        ),
      );
      addTearDown(() {
        controller.dispose();
        globalState.startTime = previousStartTime;
        System.platformOverride = previousPlatform;
      });

      var probeCalls = 0;
      var holdNextProbe = false;
      Completer<ChainProbeReport>? pendingManualProbe;
      ChainProbeReport reportFor(int marker) => ChainProbeReport(
        mode: ChainHopMode.twoHop,
        isOverallHealthy: true,
        hops: const [],
        timestamp: DateTime.fromMillisecondsSinceEpoch(marker, isUtc: true),
      );
      final autoReport = reportFor(9000);

      try {
        System.platformOverride = 'android';
        globalState.startTime = DateTime.now().subtract(
          const Duration(seconds: 1),
        );
        ChainProxyManager.setConfigForTest(
          previousChainConfig.copyWith(enable: true),
        );
        ChainProxyManager.chainProbeOverride = (_) {
          probeCalls++;
          if (holdNextProbe) {
            holdNextProbe = false;
            pendingManualProbe = Completer<ChainProbeReport>();
            return pendingManualProbe!.future;
          }
          return Future<ChainProbeReport>.value(autoReport);
        };

        final ref = controller.bindingRef;
        ref.read(runTimeProvider.notifier).value = 1;
        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: true);
        controller.delegateAutoDelayAfterStart = true;
        final core = clashCore.clashInterface as _DetailsCore;

        for (var attempt = 0; attempt < 20; attempt++) {
          final callsBefore = probeCalls;
          final manualReport = reportFor(1000 + attempt);
          holdNextProbe = true;
          final auto = controller.autoDelayTestAfterStart();

          await tester.pump(const Duration(milliseconds: 2300));
          final manualToken = CancelToken();
          final manual = chainProxyManager.probeCurrentChain(
            cancelToken: manualToken,
          );
          final pending = pendingManualProbe!;
          expect(probeCalls, callsBefore + 1);
          expect(chainProxyManager.isProbingChain, isTrue);
          expect(manualToken.isCancelled, isFalse);

          try {
            await tester.pump(const Duration(milliseconds: 200));
            await tester.pump();
            await auto;

            expect(
              probeCalls,
              callsBefore + 1,
              reason: 'startup must not dispatch over the active manual probe',
            );
            expect(manualToken.isCancelled, isFalse);
            expect(chainProxyManager.isProbingChain, isTrue);
            expect(core.delayProbes, 0);
          } finally {
            if (!pending.isCompleted) pending.complete(manualReport);
            await manual;
            await tester.pump();
          }

          expect(
            identical(chainProxyManager.lastProbeReport, manualReport),
            isTrue,
          );
          expect(chainProxyManager.isProbingChain, isFalse);
        }

        final callsBeforeDisable = probeCalls;
        final disableReport = reportFor(3000);
        holdNextProbe = true;
        final autoBeforeDisable = controller.autoDelayTestAfterStart();
        await tester.pump(const Duration(milliseconds: 2300));
        final disableToken = CancelToken();
        final manualBeforeDisable = chainProxyManager.probeCurrentChain(
          cancelToken: disableToken,
        );
        final pendingBeforeDisable = pendingManualProbe!;
        await tester.pump(const Duration(milliseconds: 199));
        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: false);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await autoBeforeDisable;
        expect(probeCalls, callsBeforeDisable + 1);
        expect(disableToken.isCancelled, isFalse);
        expect(chainProxyManager.isProbingChain, isTrue);
        if (!pendingBeforeDisable.isCompleted) {
          pendingBeforeDisable.complete(disableReport);
        }
        await manualBeforeDisable;
        await tester.pump();
        expect(
          identical(chainProxyManager.lastProbeReport, disableReport),
          isTrue,
        );

        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: true);
        final positive = controller.autoDelayTestAfterStart();
        await tester.pump(const Duration(milliseconds: 2500));
        await tester.pump();
        await positive;
        expect(probeCalls, callsBeforeDisable + 2);
        expect(
          identical(chainProxyManager.lastProbeReport, autoReport),
          isTrue,
        );
        expect(chainProxyManager.isProbingChain, isFalse);
      } finally {
        if (chainProxyManager.isProbingChain) {
          chainProxyManager.cancelCurrentProbe();
        }
        ChainProxyManager.setConfigForTest(previousChainConfig);
        ChainProxyManager.restoreLastProbeReportForTest(previousProbeReport);
        ChainProxyManager.chainProbeOverride = previousProbeOverride;
      }
    },
  );

  testWidgets('startup auto-delay stops before reading a disposed WidgetRef', (
    tester,
  ) async {
    final previousStartTime = globalState.startTime;
    final previousPlatform = System.platformOverride;
    final originalDebugPrint = debugPrint;
    final autoDelayErrors = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message?.contains('Auto delay test after start failed') ?? false) {
        autoDelayErrors.add(message!);
      }
    };

    try {
      System.platformOverride = 'android';
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 1),
      );

      for (var attempt = 0; attempt < 20; attempt++) {
        final controller = await pumpHero(tester);
        final ref = controller.bindingRef;
        ref.read(appSettingProvider.notifier).value = ref
            .read(appSettingProvider)
            .copyWith(smartDelayLaunch: true);
        controller.delegateAutoDelayAfterStart = true;

        final pending = controller.autoDelayTestAfterStart();
        await tester.pump(const Duration(milliseconds: 2499));
        await tester.pumpWidget(const SizedBox.shrink());
        try {
          await tester.pump(const Duration(milliseconds: 1));
          await tester.pump();
          await pending;

          expect((clashCore.clashInterface as _DetailsCore).delayProbes, 0);
          expect(tester.takeException(), isNull);
        } finally {
          controller.dispose();
        }
      }
      expect(autoDelayErrors, isEmpty);
    } finally {
      debugPrint = originalDebugPrint;
      globalState.startTime = previousStartTime;
      System.platformOverride = previousPlatform;
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'initialization failure can retry without toggling VPN $brightness',
      (tester) async {
        final controller = await pumpHero(
          tester,
          isInit: false,
          brightness: brightness,
        );
        final power = find.byKey(const ValueKey('connection-power'));
        expect(tester.widget<InkResponse>(power).onTap, isNull);
        expect(controller.canTestProxyDelay, isFalse);
        controller.bindingRef
                .read(connectionOperationErrorProvider.notifier)
                .state =
            'Core startup failed';
        await tester.pumpAndSettle();
        expect(
          find.text(appLocalizations.connectionOperationFailed),
          findsOneWidget,
        );
        expect(find.byTooltip(appLocalizations.retry), findsOneWidget);
        await capture(tester, 'initialization-error-${brightness.name}');

        await tester.tap(power);
        await tester.pump();
        expect(controller.initializationRetries, 1);
        expect(find.text(appLocalizations.init), findsOneWidget);
        expect(tester.widget<InkResponse>(power).onTap, isNull);
        await tester.tap(power, warnIfMissed: false);
        expect(controller.initializationRetries, 1);
        controller.pendingInitialization!.complete();
        await tester.pumpAndSettle();
        expect(controller.canTestProxyDelay, isTrue);
        expect(
          find.text(appLocalizations.connectionDisconnected),
          findsOneWidget,
        );
        expect(controller.updateStatusCalls, 0);
        expect(controller.restartCoreCalls, 0);
        await capture(tester, 'initialization-recovered-${brightness.name}');
      },
    );
  }

  testWidgets('a rejected initialization retry remains actionable', (
    tester,
  ) async {
    final controller = await pumpHero(tester, isInit: false);
    controller.bindingRef
            .read(connectionOperationErrorProvider.notifier)
            .state =
        'Core startup failed';
    await tester.pumpAndSettle();
    final power = find.byKey(const ValueKey('connection-power'));
    await tester.tap(power);
    await tester.pump();
    controller.pendingInitialization!.completeError(
      StateError('Core unavailable'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(appLocalizations.connectionOperationFailed),
      findsOneWidget,
    );
    expect(tester.widget<InkResponse>(power).onTap, isNotNull);
    expect(controller.updateStatusCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'initialization diagnostics are available in connection details',
    (tester) async {
      final controller = await pumpHero(tester, isInit: false);
      controller.bindingRef
              .read(connectionOperationErrorProvider.notifier)
              .state =
          'Core did not acknowledge initialization';
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      expect(
        find.text('Core did not acknowledge initialization'),
        findsOneWidget,
      );
      expect(controller.updateStatusCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  Future<Finder> openRestartAction(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    final advanced = find.byKey(const ValueKey('connection-advanced'));
    await tester.ensureVisible(advanced);
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    final restart = find.widgetWithText(
      OutlinedButton,
      appLocalizations.restartCore,
    );
    expect(restart, findsOneWidget);
    await tester.ensureVisible(restart);
    await tester.pumpAndSettle();
    return restart;
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'stopped details can confirm a core restart $platform $brightness',
        (tester) async {
          final controller = await pumpHero(
            tester,
            platform: platform,
            brightness: brightness,
            size: platform == TargetPlatform.windows
                ? const Size(1100, 760)
                : const Size(400, 800),
          );
          final restart = await openRestartAction(tester);
          expect(tester.widget<OutlinedButton>(restart).onPressed, isNotNull);
          const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
          if (path.isNotEmpty) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('connection-scene')),
              '$path/${platform.name}-${brightness.name}-stopped-restart.png',
            );
          }
          await tester.tap(restart);
          await tester.pumpAndSettle();
          expect(controller.restartCoreCalls, 0);
          await tester.tap(find.text(appLocalizations.cancel));
          await tester.pumpAndSettle();
          expect(controller.restartCoreCalls, 0);
          await tester.tap(restart);
          await tester.pumpAndSettle();
          await tester.tap(find.text(appLocalizations.confirm));
          await tester.pumpAndSettle();
          expect(controller.restartCoreCalls, 1);
          expect(controller.updateStatusCalls, 0);
          expect(controller.bindingRef.read(runTimeProvider), isNull);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('failed details keep core restart available and report failure', (
    tester,
  ) async {
    final controller = await pumpHero(tester, isInit: false);
    controller.bindingRef
            .read(connectionOperationErrorProvider.notifier)
            .state =
        'Core did not acknowledge initialization';
    final restart = await openRestartAction(tester);
    controller.failure = StateError('Core restart rejected');
    await tester.tap(restart);
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(controller.restartCoreCalls, 1);
    expect(find.textContaining('Core restart rejected'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(restart).onPressed, isNotNull);
    expect(controller.updateStatusCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details disable restart during start stop and core restart', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    final restart = await openRestartAction(tester);
    final ref = controller.bindingRef;
    for (final target in [true, false]) {
      ref.read(connectionTargetProvider.notifier).state = target;
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(restart).onPressed, isNull);
      await tester.tap(restart);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.confirm), findsNothing);
    }
    ref.read(connectionTargetProvider.notifier).state = null;
    ref.read(isRestartingCoreProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(restart).onPressed, isNull);
    ref.read(isRestartingCoreProvider.notifier).state = false;
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(restart).onPressed, isNotNull);
    expect(controller.restartCoreCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('restart confirmation does not queue behind a new stop intent', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    final restart = await openRestartAction(tester);
    await tester.tap(restart);
    await tester.pumpAndSettle();
    controller.bindingRef.read(connectionTargetProvider.notifier).state = false;
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(controller.restartCoreCalls, 0);
    expect(tester.takeException(), isNull);
  });

  group('the control is not re-entrant while a toggle is in flight', () {
    testWidgets('a second tap cannot start a second updateStatus', (
      tester,
    ) async {
      final controller = await pumpHero(tester);

      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pump();
      expect(controller.updateStatusCalls, 1);

      // Still in flight: the card must have dropped its tap target.
      expect(
        tester
            .widget<InkResponse>(find.byKey(const ValueKey('connection-power')))
            .onTap,
        isNull,
        reason: 'a busy control must not look — or behave — pressable',
      );

      await tester.tap(
        find.byKey(const ValueKey('connection-power')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(
        controller.updateStatusCalls,
        1,
        reason: 'the second tap must not reach updateStatus',
      );

      controller.pending!.complete();
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<InkResponse>(find.byKey(const ValueKey('connection-power')))
            .onTap,
        isNotNull,
        reason: 'the control comes back once the operation finishes',
      );
    });
  });

  testWidgets(
    'pending start and stop never claim success before runtime evidence',
    (tester) async {
      final controller = await pumpHero(tester);
      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pump();
      expect(find.text(appLocalizations.startVpn), findsOneWidget);
      expect(find.text(appLocalizations.serviceRunning), findsNothing);
      controller.pending!.complete();
      await tester.pumpAndSettle();
      // Completing an operation alone does not prove the core is connected.
      expect(find.text(appLocalizations.serviceRunning), findsNothing);
      controller.bindingRef.read(runTimeProvider.notifier).value = 156000;
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.serviceRunning), findsWidgets);
      expect(find.text(appLocalizations.connectionConnected), findsNothing);
      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pump();
      expect(find.text(appLocalizations.stopVpn), findsOneWidget);
      expect(find.text(appLocalizations.serviceReady), findsNothing);
      controller.bindingRef.read(runTimeProvider.notifier).value = null;
      controller.pending!.complete();
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.connectionDisconnected),
        findsOneWidget,
      );
    },
  );

  testWidgets('a failed check can retry in details without a footer button', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    final ref = controller.bindingRef;
    ref.read(runTimeProvider.notifier).value = 156000;
    ref.read(connectionCheckProvider.notifier).state = ConnectionCheck.limited;
    await tester.pump();
    expect(find.text(appLocalizations.connectionLimited), findsOneWidget);
    expect(find.byKey(const ValueKey('connection-retry')), findsNothing);
    await tester.pumpAndSettle();
    await capture(tester, 'check-failed');
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    final retry = find.byKey(const ValueKey('details-recheck'));
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pump();
    expect(controller.refreshConnectionCheckCalls, 1);
    expect(controller.lastConnectionCheckWasImmediate, isTrue);
    expect(controller.restartCoreCalls, 0);
    expect(find.text(appLocalizations.checking), findsWidgets);
    await tester.pump(const Duration(milliseconds: 120));
    const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
    if (path.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('connection-scene')),
        '$path/check-retry.png',
      );
    }
  });

  for (final value in [92, -1]) {
    testWidgets(
      'reachable connection rechecks a stale timeout with actual result $value',
      (tester) async {
        final controller = await pumpHero(
          tester,
          profile: const Profile(
            id: 'latency',
            currentGroupName: '节点选择',
            autoUpdateDuration: Duration(days: 1),
            selectedMap: {'节点选择': 'node'},
          ),
        );
        final ref = controller.bindingRef;
        ref.read(groupsProvider.notifier).value = const [
          Group(
            name: '节点选择',
            type: GroupType.Selector,
            now: 'node',
            all: [Proxy(name: 'node', type: 'VLESS')],
          ),
        ];
        final core = clashCore.clashInterface as _DetailsCore;
        core.delayValue = value;
        final url = controller.getRealTestUrl(null);
        controller.setDelay(Delay(url: url, name: 'node', value: -1));
        ref.read(runTimeProvider.notifier).value = 1000;
        ref.read(connectionProbeChainProvider.notifier).state = [
          'node',
          '节点选择',
        ];
        controller.connectionProbeForTest = () async => true;
        controller.delegateHealthCheck = true;
        controller.refreshConnectionCheck(immediate: true);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump(const Duration(milliseconds: 1));
        expect(core.delayProbes, 1);
        expect(ref.read(delayDataSourceProvider)[url]?['node'], value);
        expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
        expect(controller.restartCoreCalls, 0);
        expect(ref.read(selectedMapProvider), {'节点选择': 'node'});
        detectionState.cancel();
        controller.dispose();
        await tester.pump(const Duration(seconds: 2));
      },
    );
  }

  testWidgets('a failed connection check recovers on its own', (tester) async {
    final controller = await pumpHero(tester);
    final ref = controller.bindingRef;
    var probes = 0;
    controller.connectionProbeForTest = () async => ++probes == 2;
    controller.delegateHealthCheck = true;
    ref.read(runTimeProvider.notifier).value = 156000;
    expect(controller.canCheckConnectionForTest, isTrue);
    controller.refreshConnectionCheck(immediate: true);
    await tester.pump(const Duration(milliseconds: 1));
    expect(controller.connectionCheckAttemptsForTest, 1);
    expect(probes, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(appLocalizations.connectionLimited), findsNothing);
    expect(find.text(appLocalizations.checking), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(probes, 2);
    expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
    expect(controller.restartCoreCalls, 0);
    detectionState.cancel();
    controller.dispose();
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'persistent probe failure remains visible after the first retry',
    (tester) async {
      final controller = await pumpHero(tester);
      controller.connectionProbeForTest = () async => false;
      controller.delegateHealthCheck = true;
      controller.bindingRef.read(runTimeProvider.notifier).value = 156000;
      controller.refreshConnectionCheck(immediate: true);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text(appLocalizations.connectionLimited), findsNothing);
      await tester.pump(const Duration(milliseconds: 601));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(appLocalizations.connectionLimited), findsWidgets);
      expect(controller.restartCoreCalls, 0);
      controller.bindingRef.read(connectionTargetProvider.notifier).state =
          false;
      await tester.pump(const Duration(seconds: 10));
    },
  );

  testWidgets('retry with no known route observes before probing a hop', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    final ref = controller.bindingRef;
    ref.read(runTimeProvider.notifier).value = 1000;
    ref.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('connection-latency')));
    await tester.pump();
    expect(controller.refreshConnectionCheckCalls, 1);
    expect(controller.lastConnectionCheckWasImmediate, isTrue);
    expect((clashCore.clashInterface as _DetailsCore).targets, isEmpty);
    expect(find.text(appLocalizations.timeoutLabel), findsNothing);
  });

  testWidgets('a stop request disables the latency retry', (tester) async {
    final controller = await pumpHero(tester);
    final ref = controller.bindingRef;
    ref.read(runTimeProvider.notifier).value = 156000;
    ref.read(connectionCheckProvider.notifier).state = ConnectionCheck.limited;
    ref.read(connectionTargetProvider.notifier).state = false;
    await tester.pump();
    final retry = tester.widget<TextButton>(
      find.byKey(const ValueKey('connection-latency')),
    );
    expect(retry.onPressed, isNull);
    expect(controller.refreshConnectionCheckCalls, 0);
  });

  testWidgets('a stop request cancels a scheduled health-check retry', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    final ref = controller.bindingRef;
    var probes = 0;
    controller.connectionProbeForTest = () async {
      probes++;
      return false;
    };
    controller.delegateHealthCheck = true;
    ref.read(runTimeProvider.notifier).value = 156000;
    controller.refreshConnectionCheck(immediate: true);
    await tester.pump(const Duration(milliseconds: 1));
    expect(probes, 1);
    ref.read(connectionTargetProvider.notifier).state = false;
    await tester.pump(const Duration(seconds: 3));
    expect(probes, 1);
  });

  testWidgets('desktop without system proxy or TUN reports local proxy', (
    tester,
  ) async {
    System.platformOverride = 'windows';
    final controller = await pumpHero(
      tester,
      brightness: Brightness.light,
      size: const Size(640, 500),
      systemProxy: false,
    );
    final ref = controller.bindingRef;
    ref.read(runTimeProvider.notifier).value = 156000;
    ref.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    await tester.pumpAndSettle();

    expect(controller.desktopLocalProxyOnly, isTrue);
    expect(find.text(appLocalizations.localProxyOnly), findsOneWidget);
    expect(find.text(appLocalizations.connectionConnected), findsNothing);
    await capture(tester, 'local-proxy-only');

    controller.refreshConnectionCheck(immediate: true);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('startup errors redact subscription credentials in the UI', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    controller.failure = StateError(
      'Failed to load https://fixture.invalid/private?token=fixture-secret',
    );
    await tester.tap(find.byKey(const ValueKey('connection-power')));
    await tester.pumpAndSettle();
    expect(find.textContaining('fixture-secret'), findsNothing);
    expect(find.textContaining('[REDACTED]'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    expect(find.textContaining('fixture-secret'), findsNothing);
    expect(find.textContaining('[REDACTED]'), findsWidgets);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    for (final brightness in Brightness.values) {
      for (final state in ['empty', 'stopping', 'permission-denied']) {
        testWidgets('lifecycle capture $platform $brightness $state', (
          tester,
        ) async {
          final controller = await pumpHero(
            tester,
            platform: platform,
            brightness: brightness,
            size: platform == TargetPlatform.android
                ? const Size(390, 844)
                : const Size(1100, 760),
            hasProfile: state != 'empty',
          );
          await tester.pumpAndSettle();
          if (state == 'stopping') {
            controller.bindingRef.read(runTimeProvider.notifier).value = 1000;
            controller.bindingRef.read(connectionCheckProvider.notifier).state =
                ConnectionCheck.reachable;
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const ValueKey('connection-power')));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 120));
            expect(controller.lastRequestedStart, isFalse);
            expect(find.text(appLocalizations.stopVpn), findsOneWidget);
          } else if (state == 'permission-denied') {
            controller.failure = PlatformException(
              code: 'VPN_PERMISSION_DENIED',
              message: '系统 VPN 授权已拒绝，请重新连接并允许授权。',
            );
            await tester.tap(find.byKey(const ValueKey('connection-power')));
            await tester.pumpAndSettle();
            expect(
              find.text(appLocalizations.connectionOperationFailed),
              findsOneWidget,
            );
          } else {
            expect(controller.updateStatusCalls, 0);
          }
          await capture(tester, '${platform.name}-${brightness.name}-$state');
          const output = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
          if (output.isNotEmpty && state == 'permission-denied') {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('connection-scene')),
              '$output/${platform.name}-${brightness.name}-permission-error-scene.png',
            );
          }
          controller.pending?.complete();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets(
    'power interaction renders feedback in the next frame across 20 retries',
    (tester) async {
      final controller = await pumpHero(tester, reduceMotion: true);
      await tester.pumpAndSettle();
      for (var attempt = 0; attempt < 20; attempt++) {
        await tester.tap(find.byKey(const ValueKey('connection-power')));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text(appLocalizations.startVpn), findsOneWidget);
        expect(controller.updateStatusCalls, attempt + 1);
        controller.pending!.complete();
        await tester.pumpAndSettle();
      }
      debugPrint(
        'Power feedback: 20/20 interactions visible at the next simulated 16ms frame; not device input latency.',
      );
    },
  );

  group('failures reach the user', () {
    testWidgets('a failed toggle surfaces a snackbar', (tester) async {
      final controller = await pumpHero(tester);
      controller.failure = Exception('core refused to start');

      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('core refused to start'),
        findsOneWidget,
        reason:
            'the primary action used to fail silently — the card just snapped '
            'back with no explanation',
      );
    });

    testWidgets('a successful toggle shows no error', (tester) async {
      final controller = await pumpHero(tester);

      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pump();
      controller.pending!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('layout holds at the edges', () {
    testWidgets('narrow window at 2.0x renders without overflow', (
      tester,
    ) async {
      await pumpHero(tester, size: const Size(320, 640), textScale: 2.0);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('connection-power')), findsOneWidget);
      // The status row and the read-out are still present, not clipped away.
      expect(find.byKey(const ValueKey('connection-status')), findsOneWidget);
    });

    testWidgets('light theme keeps the same structure', (tester) async {
      await pumpHero(tester, brightness: Brightness.light);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('connection-status')), findsOneWidget);
    });

    testWidgets('the idle connection panel compacts around status and route', (
      tester,
    ) async {
      await pumpHero(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StartButton)).height,
        inInclusiveRange(160, getWidgetHeight(2) - 8),
      );
      await tester.pumpAndSettle();
      expect(find.text('连接后查看网络状态'), findsNothing);
      expect(
        find.byKey(const ValueKey('connection-node-picker')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('connection-power')))
            .shortestSide,
        greaterThanOrEqualTo(48),
      );
      final footer = tester
          .getBottomRight(find.byKey(const ValueKey('connection-details')))
          .dy;
      final bottom = tester
          .getBottomRight(find.byKey(const ValueKey('connection-card')))
          .dy;
      expect(
        bottom - footer,
        lessThanOrEqualTo(8),
        reason: 'removed hint must not leave blank space below the footer',
      );
      await capture(tester, 'start-default');
    });
  });

  for (final brightness in Brightness.values) {
    for (final size in [const Size(320, 680), const Size(1280, 800)]) {
      testWidgets('network retry recovers without reconnecting $brightness $size', (
        tester,
      ) async {
        final controller = await pumpHero(
          tester,
          brightness: brightness,
          size: size,
          textScale: size.width < 600 ? 1.6 : 1,
        );
        controller.bindingRef.read(runTimeProvider.notifier).value = 156000;
        controller.bindingRef.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.limited;
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('connection-retry')), findsNothing);
        expect(find.text(appLocalizations.connectionLimited), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('start-capture')),
            'build/feedback_fixes/screenshots/start-retry-${brightness.name}-${size.width.toInt()}.png',
          );
        }
        await tester.tap(find.byKey(const ValueKey('connection-details')));
        await tester.pumpAndSettle();
        final retry = find.byKey(const ValueKey('details-recheck'));
        await tester.ensureVisible(retry);
        await tester.tap(retry);
        await tester.pump();
        expect(controller.connectionRetries, 1);
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('details-recheck')),
              )
              .onPressed,
          isNull,
        );
        expect(find.text(appLocalizations.checking), findsWidgets);
        expect(controller.updateStatusCalls, 0);
        expect(controller.restartCoreCalls, 0);
        controller.bindingRef.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.reachable;
        Navigator.of(tester.element(retry)).pop();
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
        expect(find.text(appLocalizations.connectionLimited), findsNothing);
        expect(controller.bindingRef.read(runTimeProvider), 156000);
        if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('start-capture')),
            'build/feedback_fixes/screenshots/start-recovered-${brightness.name}-${size.width.toInt()}.png',
          );
        }
      });
    }
  }
  testWidgets('body and details do not toggle the service or invent a node', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.connectionNoSelection), findsOneWidget);
    expect(find.text('—'), findsWidgets);
    expect(find.textContaining('IPv6'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('connection-status')));
    expect(controller.updateStatusCalls, 0);
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.connectionExitScope), findsOneWidget);
    expect(controller.updateStatusCalls, 0);
    await tester.tap(find.byTooltip(appLocalizations.back));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('connection-power')), findsOneWidget);
  });

  testWidgets('IP tap refreshes detection and details has its own action', (
    tester,
  ) async {
    final previousBackground = globalState.backgroundMode.value;
    addTearDown(() {
      globalState.backgroundMode.value = previousBackground;
      detectionState.cancel();
    });
    globalState.backgroundMode.value = true;
    await pumpHero(tester, reduceMotion: true);
    final before = detectionState.requestRevision;
    await tester.tap(find.byKey(const ValueKey('connection-ip')));
    await tester.pump();
    expect(detectionState.requestRevision, greaterThan(before));
    expect(
      find.byKey(const ValueKey('connection-details-scroll')),
      findsNothing,
    );

    globalState.backgroundMode.value = false;
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('connection-details-scroll')),
      findsOneWidget,
    );
  });

  testWidgets('IP card keeps the last result while a refresh is in flight', (
    tester,
  ) async {
    final previous = detectionState.state.value;
    addTearDown(() => detectionState.state.value = previous);
    await pumpHero(tester, reduceMotion: true);
    detectionState.state.value = const NetworkDetectionState(
      isLoading: true,
      isStale: true,
      ipInfo: IpInfo(ip: '192.0.2.10', countryCode: 'US'),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('connection-ip')),
        matching: find.text('192.0.2.10'),
      ),
      findsOneWidget,
    );

    detectionState.state.value = const NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '192.0.2.11', countryCode: 'US'),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('connection-ip')),
        matching: find.text('192.0.2.11'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('direct mode uses the measured IP probe latency', (tester) async {
    final previous = detectionState.state.value;
    addTearDown(() => detectionState.state.value = previous);
    final controller = await pumpHero(tester, reduceMotion: true);
    final ref = controller.bindingRef;
    detectionState.state.value = const NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '192.0.2.20', countryCode: 'US', probeDurationMs: 23),
    );
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((config) => config.copyWith(mode: Mode.direct));
    ref.read(runTimeProvider.notifier).value = 1;
    await tester.pump();
    expect(find.text('23 ms'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    final advanced = find.byKey(const ValueKey('connection-advanced'));
    await tester.ensureVisible(advanced);
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('23 ms · ${appLocalizations.runtimeIpDelay}'),
      findsOneWidget,
    );
  });

  testWidgets('the running card ignores tabs and stale samples across routes', (
    tester,
  ) async {
    const profile = Profile(
      id: 'running',
      currentGroupName: 'Video',
      selectedMap: {'Main': 'Saved', 'Auto': 'Saved', 'Video': 'Other'},
      autoUpdateDuration: defaultUpdateDuration,
    );
    final active = ValueNotifier(true);
    addTearDown(active.dispose);
    final controller = await pumpHero(
      tester,
      profile: profile,
      activity: active,
    );
    final ref = controller.bindingRef;
    final core = clashCore.clashInterface as _DetailsCore;
    const groups = [
      Group(
        name: 'GLOBAL',
        type: GroupType.Selector,
        now: 'Video',
        all: [Proxy(name: 'Video', type: 'Selector')],
      ),
      Group(
        name: 'Main',
        type: GroupType.Selector,
        now: 'Auto',
        all: [Proxy(name: 'Auto', type: 'Selector')],
      ),
      Group(
        name: 'Auto',
        type: GroupType.Selector,
        now: 'Live',
        all: [
          Proxy(name: 'Live', type: 'VLESS'),
          Proxy(name: 'New', type: 'VLESS'),
        ],
      ),
      Group(
        name: 'Video',
        type: GroupType.Selector,
        now: 'Other',
        all: [Proxy(name: 'Other', type: 'VLESS')],
      ),
    ];
    ref.read(providersProvider.notifier).state = [
      ExternalProvider(
        name: 'live-provider',
        type: 'proxy',
        count: 1,
        vehicleType: 'HTTP',
        updateAt: DateTime.now(),
        proxies: const [
          {'name': 'Live', 'type': 'VLESS'},
        ],
      ),
    ];
    ref.read(runTimeProvider.notifier).value = 1;
    ref.read(connectionProbeChainProvider.notifier).state = [
      'Live',
      'Auto',
      'Main',
    ];
    Future<void> tick() async {
      dashboardRefreshManager.tick1s.value++;
      await tester.pumpAndSettle();
    }

    await tick();
    expect(core.targets, isEmpty);
    expect(find.text('Other'), findsNothing);
    ref.read(groupsProvider.notifier).value = groups;
    ref.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    final old = Completer<int>();
    core.pendingDelay = old;
    await tick();
    expect(find.text('Live'), findsOneWidget);
    expect(find.text(appLocalizations.checking), findsOneWidget);
    await capture(tester, 'runtime-checking');
    controller.updateCurrentGroupName('GLOBAL');
    await tick();
    expect(core.targets, ['Live']);
    expect(core.hopProviders, ['live-provider']);
    core.pendingDelay = null;
    ref.read(groupsProvider.notifier).value = [
      ...groups.take(2),
      groups[2].copyWith(now: 'New'),
      groups.last,
    ];
    ref.read(connectionProbeChainProvider.notifier).state = [
      'New',
      'Auto',
      'Main',
    ];
    await tick();
    expect(core.targets, ['Live', 'New']);
    expect(core.hopProviders, ['live-provider', '']);
    old.complete(333);
    controller.setDelay(
      Delay(name: 'New', url: controller.getRealTestUrl(null), value: 456),
    );
    await tick();
    expect(find.text('New'), findsOneWidget);
    expect(find.text('92 ms'), findsOneWidget);
    expect(core.targets, ['Live', 'New']);
    await capture(tester, 'runtime-auto');

    // A name alone cannot distinguish two providers. Drop the old result
    // without guessing which one to test or reporting a timeout.
    ref.read(providersProvider.notifier).state = [
      for (final source in ['first', 'second'])
        ExternalProvider(
          name: source,
          type: 'proxy',
          count: 1,
          vehicleType: 'HTTP',
          updateAt: DateTime.now(),
          proxies: const [
            {'name': 'New', 'type': 'VLESS'},
          ],
        ),
    ];
    await tick();
    expect(ref.read(runtimeOutboundProvider)?.canProbe, isFalse);
    expect(core.targets, ['Live', 'New']);
    expect(find.text('92 ms'), findsNothing);
    expect(find.text(appLocalizations.timeoutLabel), findsNothing);

    active.value = false;
    await tester.pump();
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(mode: Mode.global));
    await tick();
    expect(core.targets, ['Live', 'New']);
    active.value = true;
    await tester.pump();
    core.delayValue = -1;
    await tick();
    expect(core.targets.last, 'Other');
    expect(find.text('Other'), findsOneWidget);
    expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
    await capture(tester, 'runtime-timeout');
    final sample = ref.read(runtimeDelayProvider.notifier);
    sample.state = (
      ms: -1,
      at: DateTime.now().subtract(const Duration(minutes: 2)),
    );
    core.delayValue = 61;
    await tick();
    expect(find.text('61 ms'), findsOneWidget);
    ref.read(runTimeProvider.notifier).value = null;
    await tick();
    expect(core.targets, ['Live', 'New', 'Other', 'Other']);
  });

  testWidgets('proxy card keeps the last successful delay during a retest', (
    tester,
  ) async {
    const node = 'Tokyo / fast';
    const profile = Profile(
      id: 'proxy-delay-fixture',
      autoUpdateDuration: defaultUpdateDuration,
      label: 'Proxy delay fixture',
      currentGroupName: 'Main',
      selectedMap: {'Main': 'Auto'},
    );
    final controller = await pumpHero(
      tester,
      profile: profile,
      reduceMotion: true,
    );
    final ref = controller.bindingRef;
    ref.read(groupsProvider.notifier).value = [
      const Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'Auto',
        all: [Proxy(name: 'Auto', type: 'URLTest')],
      ),
      const Group(
        type: GroupType.URLTest,
        name: 'Auto',
        now: node,
        all: [Proxy(name: node, type: 'VLESS')],
      ),
    ];
    final url = ref.read(getRealTestUrlProvider());
    final core = clashCore.clashInterface as _DetailsCore;
    core.delayValue = 48;
    ref.read(runTimeProvider.notifier).value = 1;
    ref.read(connectionProbeChainProvider.notifier).state = [
      node,
      'Auto',
      'Main',
    ];
    dashboardRefreshManager.tick1s.value++;
    await tester.pumpAndSettle();
    expect(find.text('48 ms'), findsOneWidget);

    core.pendingDelay = Completer<int>();
    await tester.tap(find.byKey(const ValueKey('connection-latency')));
    ref
        .read(delayDataSourceProvider.notifier)
        .setDelay(Delay(name: node, value: 0, url: url));
    await tester.pump();
    expect(find.text('48 ms'), findsOneWidget);
    core.pendingDelay!.complete(67);
    await tester.pumpAndSettle();
    expect(find.text('67 ms'), findsOneWidget);
    expect(core.targets, [node, node]);
  });

  testWidgets('real latency clicks distinguish timeout from a later success', (
    tester,
  ) async {
    const node = 'Tokyo / click fixture';
    const profile = Profile(
      id: 'proxy-click-fixture',
      autoUpdateDuration: defaultUpdateDuration,
      label: 'Proxy click fixture',
      currentGroupName: 'Main',
      selectedMap: {'Main': 'Auto'},
    );
    final controller = await pumpHero(
      tester,
      profile: profile,
      reduceMotion: true,
    );
    final ref = controller.bindingRef;
    ref.read(groupsProvider.notifier).value = [
      const Group(
        type: GroupType.Selector,
        name: 'Main',
        now: 'Auto',
        all: [Proxy(name: 'Auto', type: 'URLTest')],
      ),
      const Group(
        type: GroupType.URLTest,
        name: 'Auto',
        now: node,
        all: [Proxy(name: node, type: 'VLESS')],
      ),
    ];
    ref.read(runTimeProvider.notifier).value = 1;
    ref.read(connectionProbeChainProvider.notifier).state = [
      node,
      'Auto',
      'Main',
    ];
    final core = clashCore.clashInterface as _DetailsCore;
    core.delayValue = -1;

    await tester.pumpAndSettle();
    expect(core.targets, isEmpty);
    await tester.tap(find.byKey(const ValueKey('connection-latency')));
    await tester.pumpAndSettle();
    expect(core.targets, [node]);
    expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
    expect(ref.read(runtimeDelayTestingProvider), isFalse);

    core.delayValue = 67;
    await tester.tap(find.byKey(const ValueKey('connection-latency')));
    await tester.pumpAndSettle();
    expect(core.targets, [node, node]);
    expect(find.text('67 ms'), findsOneWidget);
    expect(find.text(appLocalizations.timeoutLabel), findsNothing);
    expect(ref.read(runtimeDelayTestingProvider), isFalse);
  });

  testWidgets(
    'startup auto-delay does not duplicate an active manual latency probe',
    (tester) async {
      const node = 'Tokyo / overlap fixture';
      final previousStartTime = globalState.startTime;
      final previousPlatform = System.platformOverride;
      final controller = await pumpHero(
        tester,
        profile: const Profile(
          id: 'proxy-overlap-fixture',
          autoUpdateDuration: Duration(days: 1),
          label: 'Proxy overlap fixture',
          currentGroupName: 'Main',
          selectedMap: {'Main': 'Auto'},
        ),
        reduceMotion: true,
      );
      addTearDown(() {
        controller.dispose();
        globalState.startTime = previousStartTime;
        System.platformOverride = previousPlatform;
      });
      System.platformOverride = 'android';
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 1),
      );
      final ref = controller.bindingRef;
      ref.read(runTimeProvider.notifier).value = 1;
      ref.read(appSettingProvider.notifier).value = ref
          .read(appSettingProvider)
          .copyWith(smartDelayLaunch: true);
      ref.read(groupsProvider.notifier).value = const [
        Group(
          type: GroupType.Selector,
          name: 'Main',
          now: 'Auto',
          all: [Proxy(name: 'Auto', type: 'URLTest')],
        ),
        Group(
          type: GroupType.URLTest,
          name: 'Auto',
          now: node,
          all: [Proxy(name: node, type: 'VLESS')],
        ),
      ];
      ref.read(connectionProbeChainProvider.notifier).state = [
        node,
        'Auto',
        'Main',
      ];
      controller.delegateAutoDelayAfterStart = true;
      final core = clashCore.clashInterface as _DetailsCore;

      await tester.pumpAndSettle();
      for (var attempt = 0; attempt < 20; attempt++) {
        final pending = Completer<int>();
        core.pendingDelay = pending;
        final autoDeadline = tester.binding.clock.now().add(
          const Duration(milliseconds: 2500),
        );
        final auto = controller.autoDelayTestAfterStart();

        await tester.pump(const Duration(milliseconds: 2300));
        await tester.tap(find.byKey(const ValueKey('connection-latency')));
        await tester.pump();
        expect(core.delayProbes, attempt + 1);
        expect(ref.read(runtimeDelayTestingProvider), isTrue);

        final remaining = autoDeadline.difference(tester.binding.clock.now());
        expect(
          remaining,
          greaterThan(const Duration(milliseconds: 1)),
          reason: 'the real manual button must be clicked before auto dispatch',
        );
        await tester.pump(remaining - const Duration(milliseconds: 1));
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await auto;

        expect(
          core.delayProbes,
          attempt + 1,
          reason: 'startup probe must respect the active manual probe',
        );
        expect(pending.isCompleted, isFalse);
        final result = 41 + attempt;
        pending.complete(result);
        await tester.pumpAndSettle();
        expect(find.text('$result ms'), findsOneWidget);
        expect(ref.read(runtimeDelayTestingProvider), isFalse);
      }
    },
  );

  testWidgets(
    'ready core cannot report success before requested TUN is ready',
    (tester) async {
      final controller = await pumpHero(tester, reduceMotion: true);
      final ref = controller.bindingRef;
      ref.read(runTimeProvider.notifier).value = 1;
      ref.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      ref
          .read(patchClashConfigProvider.notifier)
          .updateState((s) => s.copyWith(tun: s.tun.copyWith(enable: true)));
      await tester.pump();
      expect(find.text(appLocalizations.connectionConnected), findsNothing);
      expect(find.text(appLocalizations.startVpn), findsOneWidget);
      ref.read(realTunEnableProvider.notifier).value = true;
      await tester.pump();
      expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
    },
  );

  testWidgets(
    'system proxy pending and failure do not borrow a healthy probe',
    (tester) async {
      System.platformOverride = 'windows';
      final controller = await pumpHero(
        tester,
        proxyApplied: null,
        reduceMotion: true,
      );
      final ref = controller.bindingRef;
      ref.read(runTimeProvider.notifier).value = 1;
      ref.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      await tester.pump();
      expect(find.text(appLocalizations.connectionConnected), findsNothing);
      ref.read(systemProxyAppliedProvider.notifier).state = false;
      await tester.pump();
      expect(find.text(appLocalizations.connectionLimited), findsOneWidget);
      expect(controller.updateStatusCalls, 0);
    },
  );

  testWidgets('profile preparation can be stopped from the home card', (
    tester,
  ) async {
    final controller = await pumpHero(tester, reduceMotion: true);
    controller.bindingRef.read(runTimeProvider.notifier).value = 0;
    controller.bindingRef.read(isRestartingCoreProvider.notifier).state = true;
    await tester.pump();
    await capture(tester, 'profile-preparing-stop');
    await tester.tap(find.byKey(const ValueKey('connection-power')));
    await tester.pump();
    try {
      expect(controller.updateStatusCalls, 1);
      expect(controller.lastRequestedStart, false);
    } finally {
      controller.pending?.complete();
      controller.bindingRef.read(isRestartingCoreProvider.notifier).state =
          false;
      await tester.pumpAndSettle();
    }
  });

  testWidgets('start can be cancelled through the existing intent controller', (
    tester,
  ) async {
    final controller = await pumpHero(tester, reduceMotion: true);
    controller.bindingRef.read(connectionTargetProvider.notifier).state = true;
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('connection-power')));
    await tester.pump();
    expect(controller.updateStatusCalls, 1);
    expect(controller.lastRequestedStart, isFalse);
    controller.bindingRef.read(connectionTargetProvider.notifier).state = false;
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('connection-power')),
      warnIfMissed: false,
    );
    expect(controller.updateStatusCalls, 1);
    controller.pending!.complete();
    controller.bindingRef.read(connectionTargetProvider.notifier).state = null;
    await tester.pumpAndSettle();
  });

  testWidgets('operation failure remains visible and a new attempt clears it', (
    tester,
  ) async {
    final controller = await pumpHero(tester);
    controller.failure = StateError('fixture could not stop');
    controller.bindingRef.read(runTimeProvider.notifier).value = 100;
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('connection-power')));
    await tester.pumpAndSettle();
    expect(
      find.text(appLocalizations.connectionOperationFailed),
      findsOneWidget,
    );
    expect(controller.bindingRef.read(runTimeProvider), 100);
    await capture(tester, 'operation-failed');
    controller.failure = null;
    await tester.tap(find.byKey(const ValueKey('connection-power')));
    await tester.pump();
    expect(find.text(appLocalizations.connectionOperationFailed), findsNothing);
    expect(find.text(appLocalizations.stopVpn), findsOneWidget);
    controller.pending!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'current group and resolved node update without claiming connectivity',
    (tester) async {
      const longNode =
          'Tokyo / 日本 / a very long user-selected node with multiple labels';
      const profile = Profile(
        id: 'fixture',
        autoUpdateDuration: defaultUpdateDuration,
        label: 'My profile',
        currentGroupName: 'Main',
        selectedMap: {'Main': 'Auto'},
      );
      final controller = await pumpHero(tester, profile: profile);
      final ref = controller.bindingRef;
      final previousDetection = detectionState.state.value;
      addTearDown(() => detectionState.state.value = previousDetection);
      detectionState.state.value = const NetworkDetectionState(
        isLoading: false,
        ipInfo: IpInfo(
          ip: '192.0.2.48',
          countryCode: 'US',
          probeDurationMs: 17,
        ),
      );
      ref.read(groupsProvider.notifier).value = [
        const Group(
          type: GroupType.Selector,
          name: 'Main',
          now: 'Auto',
          all: [Proxy(name: 'Auto', type: 'URLTest')],
        ),
        const Group(
          type: GroupType.URLTest,
          name: 'Auto',
          now: longNode,
          all: [Proxy(name: longNode, type: 'VLESS')],
        ),
      ];
      final url = ref.read(getRealTestUrlProvider());
      ref
          .read(delayDataSourceProvider.notifier)
          .setDelay(Delay(name: longNode, value: 48, url: url));
      await tester.pumpAndSettle();
      expect(find.text('Auto'), findsOneWidget);
      // The core is stopped, so the card shows the real IP probe duration
      // instead of the selected proxy node's cached 48 ms delay.
      expect(find.text('17 ms'), findsOneWidget);
      expect(find.text(appLocalizations.connectionConnected), findsNothing);
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('connection-advanced')),
      );
      await tester.tap(find.byKey(const ValueKey('connection-advanced')));
      await tester.pumpAndSettle();
      expect(find.text(longNode), findsOneWidget);
      expect(find.text('VLESS'), findsOneWidget);
      expect(controller.updateStatusCalls, 0);
      ref
          .read(delayDataSourceProvider.notifier)
          .setDelay(Delay(name: longNode, value: -1, url: url));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
      expect(
        find.textContaining('17 ms · ${appLocalizations.runtimeIpDelay}'),
        findsOneWidget,
      );
      expect(find.textContaining(appLocalizations.uiCached), findsOneWidget);
      await tester.tap(find.byTooltip(appLocalizations.back));
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.connectionDisconnected),
        findsOneWidget,
      );
    },
  );

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('keyboard ${key.keyLabel} activates the focused power button', (
      tester,
    ) async {
      final controller = await pumpHero(tester, reduceMotion: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(controller.updateStatusCalls, 1);
      controller.pending!.complete();
      await tester.pumpAndSettle();
    });
  }

  for (final style in FluxoraSurfaceStyle.values) {
    testWidgets('reduced motion leaves no scheduled busy animation $style', (
      tester,
    ) async {
      final controller = await pumpHero(
        tester,
        reduceMotion: true,
        material: style,
      );
      controller.bindingRef.read(connectionTargetProvider.notifier).state =
          true;
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
      await capture(tester, 'reduced-motion-${style.name}');
    });
  }

  testWidgets(
    'details follow an in-flight failure and respect the displayed IP',
    (tester) async {
      final previous = detectionState.state.value;
      addTearDown(() => detectionState.state.value = previous);
      detectionState.state.value = const NetworkDetectionState(
        isLoading: false,
        ipInfo: IpInfo(ip: '*** *** *** ***', countryCode: 'US'),
        errorMessage: null,
      );
      final controller = await pumpHero(tester, reduceMotion: true);
      await tester.tap(find.byKey(const ValueKey('connection-power')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      expect(find.text('*** *** *** ***'), findsOneWidget);
      controller.pending!.completeError(StateError('fixture startup rejected'));
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.connectionOperationFailed),
        findsOneWidget,
      );
      expect(find.textContaining('fixture startup rejected'), findsWidgets);
      const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
      if (path.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('connection-scene')),
          '$path/details-operation-failed.png',
        );
      }
      expect(controller.updateStatusCalls, 1);
      await tester.tap(find.byTooltip(appLocalizations.back));
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.connectionOperationFailed),
        findsOneWidget,
      );
    },
  );

  testWidgets('runtime and dashboard ticks do not rebuild the resting card', (
    tester,
  ) async {
    final controller = await pumpHero(tester, reduceMotion: true);
    final ref = controller.bindingRef;
    ref.read(runTimeProvider.notifier).value = 1000;
    ref.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    await tester.pumpAndSettle();
    final card = tester.widget(find.byKey(const ValueKey('connection-card')));
    for (var second = 2; second <= 21; second++) {
      ref.read(runTimeProvider.notifier).value = second * 1000;
      dashboardRefreshManager.tick1s.value++;
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.widget(find.byKey(const ValueKey('connection-card'))),
        same(card),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    debugPrint(
      'Connection card: 20 runtime/tick updates, 0 resting card rebuilds.',
    );
  });

  for (final (platform, brightness, size) in [
    (TargetPlatform.android, Brightness.light, const Size(390, 844)),
    (TargetPlatform.windows, Brightness.dark, const Size(1100, 900)),
  ]) {
    testWidgets('details clear the old route IP while refreshing $platform', (
      tester,
    ) async {
      final controller = await pumpHero(
        tester,
        platform: platform,
        brightness: brightness,
        size: size,
        reduceMotion: true,
      );
      controller.bindingRef.read(runTimeProvider.notifier).value = 1000;
      controller.bindingRef.read(initProvider.notifier).value = true;
      final previous = detectionState.state.value;
      addTearDown(() {
        detectionState.cancel();
        detectionState.state.value = previous;
      });
      const ipv4 = IpInfo(ip: '192.0.2.42', countryCode: 'JP', country: '日本');
      const ipv6 = IpInfo(ip: '2001:db8::42', countryCode: 'JP', country: '日本');
      detectionState.state.value = NetworkDetectionState(
        isLoading: false,
        ipInfo: ipv6,
        ipv4: ipv4,
        ipv6: ipv6,
        checkedAt: DateTime.now(),
      );
      await tester.pumpAndSettle();
      detectionState.pause();
      detectionState.tryStartCheck();
      await tester.pumpAndSettle();
      expect(find.text(ipv6.ip), findsOneWidget);
      await capture(tester, 'ip-resumed-${platform.name}');

      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(appLocalizations.connectionExit));
      await tester.pumpAndSettle();
      const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
      if (path.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('connection-scene')),
          '$path/ip-before-switch-${platform.name}.png',
        );
      }
      final ipv4Text = find.text(ipv4.ip);
      expect(ipv4Text, findsOneWidget);
      detectionState.startCheck(clearPrevious: true);
      await tester.pump();
      expect(ipv4Text, findsNothing);
      expect(find.text(ipv4.ip), findsNothing);
      expect(find.text(ipv6.ip), findsNothing);
      expect(tester.takeException(), isNull);
      if (path.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('connection-scene')),
          '$path/ip-after-switch-${platform.name}.png',
        );
      }
      detectionState.cancel();
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('details preserve IP tools and mask an open information dialog', (
    tester,
  ) async {
    await pumpHero(tester, size: const Size(1100, 900), reduceMotion: true);
    final previous = detectionState.state.value;
    final wasMasked = detectionState.isIpMasked;
    if (wasMasked) detectionState.toggleIpPrivacy();
    addTearDown(() {
      if (detectionState.isIpMasked != wasMasked) {
        detectionState.toggleIpPrivacy();
      }
      detectionState.state.value = previous;
    });
    detectionState.state.value = const NetworkDetectionState(
      isLoading: false,
      ipInfo: IpInfo(ip: '192.0.2.42', countryCode: 'JP', country: '日本'),
    );
    await tester.tap(find.byKey(const ValueKey('connection-details')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(appLocalizations.networkDetection));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.switchToDomesticIp), findsOneWidget);
    await tester.tap(find.text(appLocalizations.networkDetectionUrl));
    await tester.pumpAndSettle();
    expect(find.text(defaultNetworkDetectionUrl), findsWidgets);
    globalState.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    final more = find.byKey(const ValueKey('details-ip-info'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.text('192.0.2.42'), findsWidgets);
    await tester.tap(find.text(appLocalizations.ipInfoFieldsTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ip-info-field-country')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ip-info-field-country')));
    await tester.pump();
    globalState.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    detectionState.toggleIpPrivacy();
    await tester.pumpAndSettle();
    expect(find.text('192.0.2.42'), findsNothing);
    expect(find.text('*** *** *** ***'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'busy animation pauses with its page and ends after cancellation',
    (tester) async {
      final activity = ValueNotifier(true);
      addTearDown(activity.dispose);
      final controller = await pumpHero(tester, activity: activity);
      controller.bindingRef.read(connectionTargetProvider.notifier).state =
          true;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);
      activity.value = false;
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      activity.value = true;
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
      controller.bindingRef.read(connectionTargetProvider.notifier).state =
          null;
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('hover and keyboard focus retain a visible power target', (
    tester,
  ) async {
    await pumpHero(tester);
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(find.byKey(const ValueKey('connection-power'))),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'power-hover');
    await mouse.moveTo(Offset.zero);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await capture(tester, 'power-focus');
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(appLocalizations.start), findsWidgets);
    semantics.dispose();
    await mouse.removePointer();
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('connection card renders $platform $brightness', (
        tester,
      ) async {
        System.platformOverride = switch (platform) {
          TargetPlatform.android => 'android',
          TargetPlatform.macOS => 'macos',
          TargetPlatform.linux => 'linux',
          TargetPlatform.iOS => 'ios',
          _ => 'windows',
        };
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        const profile = Profile(
          id: 'visual',
          autoUpdateDuration: defaultUpdateDuration,
          label: 'Preview fixture',
          currentGroupName: 'Main',
          selectedMap: {'Main': 'Tokyo · Line 01'},
        );
        final controller = await pumpHero(
          tester,
          platform: platform,
          brightness: brightness,
          size: mobile ? const Size(390, 844) : const Size(1100, 760),
          profile: profile,
        );
        final ref = controller.bindingRef;
        ref.read(groupsProvider.notifier).value = [
          const Group(
            type: GroupType.Selector,
            name: 'Main',
            now: 'Tokyo · Line 01',
            all: [Proxy(name: 'Tokyo · Line 01', type: 'VLESS')],
          ),
        ];
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .getSize(find.byKey(const ValueKey('connection-power')))
              .shortestSide,
          greaterThanOrEqualTo(48),
        );
        await capture(tester, '${platform.name}-${brightness.name}-idle');
        final idleSize = tester.getSize(find.byType(StartButton));
        ref.read(connectionTargetProvider.notifier).state = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text(appLocalizations.startVpn), findsOneWidget);
        expect(tester.getSize(find.byType(StartButton)), idleSize);
        await capture(tester, '${platform.name}-${brightness.name}-starting');
        ref.read(connectionTargetProvider.notifier).state = null;
        ref.read(runTimeProvider.notifier).value = 156000;
        ref.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.reachable;
        ref
            .read(delayDataSourceProvider.notifier)
            .setDelay(
              Delay(
                name: 'Tokyo · Line 01',
                value: 48,
                url: ref.read(getRealTestUrlProvider()),
              ),
            );
        await tester.pumpAndSettle();
        final priorIp = detectionState.state.value;
        addTearDown(() => detectionState.state.value = priorIp);
        final ipv6 = IpInfo(
          ip: '2001:db8::42',
          countryCode: 'JP',
          country: '日本',
          city: '东京',
          timezone: 'Asia/Tokyo',
          source: 'fixture.geo.example',
          observedAt: DateTime.now(),
        );
        final ipv4 = IpInfo(ip: '192.0.2.42', countryCode: 'JP', country: '日本');
        detectionState.state.value = NetworkDetectionState(
          isLoading: false,
          ipInfo: ipv6,
          ipv4: ipv4,
          ipv6: ipv6,
          checkedAt: DateTime.now(),
        );
        ref
            .read(trafficsProvider.notifier)
            .addTraffic(Traffic(down: 1908408, up: 215040));
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(StartButton)), idleSize);
        expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
        expect(
          find.text(appLocalizations.connectionPathVerified),
          findsNothing,
        );
        await capture(tester, '${platform.name}-${brightness.name}-connected');
        await tester.tap(find.byKey(const ValueKey('connection-details')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
        if (path.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('connection-scene')),
            '$path/${platform.name}-${brightness.name}-details.png',
          );
          if (mobile) {
            await tester.drag(
              find.byKey(const ValueKey('connection-details-scroll')),
              const Offset(0, -550),
            );
            await tester.pumpAndSettle();
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('connection-scene')),
              '$path/${platform.name}-${brightness.name}-details-lower.png',
            );
          }
        }
        if (platform == TargetPlatform.android ||
            platform == TargetPlatform.windows) {
          final advanced = find.byKey(const ValueKey('connection-advanced'));
          await tester.ensureVisible(advanced);
          await tester.pumpAndSettle();
          final panel = find
              .ancestor(of: advanced, matching: find.byType(CommonCard))
              .first;
          var height = tester.getSize(panel).height;
          await tester.tap(advanced);
          await tester.pump();
          for (var frame = 0; frame < 8; frame++) {
            await tester.pump(const Duration(milliseconds: 40));
            final next = tester.getSize(panel).height;
            expect(next, greaterThanOrEqualTo(height));
            height = next;
            if (path.isNotEmpty) {
              await captureFlutterFrame(
                tester,
                find.byKey(const ValueKey('connection-scene')),
                '$path/motion-${platform.name}-${brightness.name}/$frame.png',
              );
            }
          }
          expect(tester.takeException(), isNull);
          final dns = find.byKey(const ValueKey('details-dns-query'));
          await tester.ensureVisible(dns);
          await tester.pumpAndSettle();
          expect(dns.hitTestable(), findsOneWidget);
          if (path.isNotEmpty) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('connection-scene')),
              '$path/${platform.name}-${brightness.name}-details-advanced.png',
            );
          }
        }
      });
    }
  }

  for (final width in [280.0, 360.0, 700.0, 1280.0]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'details remain usable at $width with large text $brightness',
        (tester) async {
          final controller = await pumpHero(
            tester,
            brightness: brightness,
            textScale: 2,
            size: Size(width, 900),
            reduceMotion: true,
          );
          final previous = detectionState.state.value;
          addTearDown(() => detectionState.state.value = previous);
          detectionState.state.value = NetworkDetectionState(
            isLoading: false,
            ipInfo: const IpInfo(
              ip: '2001:db8:ffff:1234:abcd:abcd:abcd:abcd',
              countryCode: 'JP',
            ),
            isStale: true,
            errorMessage: appLocalizations.ipCheckTimeout,
          );
          await tester.tap(find.byKey(const ValueKey('connection-details')));
          await tester.pumpAndSettle();
          expect(find.byType(ConnectionDetails), findsOneWidget);
          expect(
            MediaQuery.textScalerOf(
              tester.element(find.byType(ConnectionDetails)),
            ).scale(14),
            28,
          );
          expect(find.text(appLocalizations.connectionStale), findsOneWidget);
          expect(tester.takeException(), isNull);
          const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
          if (path.isNotEmpty && width == 360) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('connection-scene')),
              '$path/details-stale-large-text-${brightness.name}.png',
            );
          }
          await tester.ensureVisible(
            find.byKey(const ValueKey('connection-advanced')),
          );
          await tester.tap(find.byKey(const ValueKey('connection-advanced')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(controller.updateStatusCalls, 0);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'details include shared connectivity results and the full test page',
    (tester) async {
      final previous = mediaUnlockState.state.value;
      addTearDown(() => mediaUnlockState.state.value = previous);
      globalState.config = globalState.config.copyWith(
        appSetting: globalState.config.appSetting.copyWith(
          pinnedMediaPlatforms: [
            MediaPlatform.openai,
            MediaPlatform.youtube,
            MediaPlatform.telegram,
            MediaPlatform.github,
          ],
        ),
      );
      final results = MediaUnlockState(
        results: const {
          MediaPlatform.openai: MediaUnlockResult(
            platform: MediaPlatform.openai,
            status: MediaUnlockStatus.unlocked,
            region: 'US',
            latency: 63,
          ),
          MediaPlatform.youtube: MediaUnlockResult(
            platform: MediaPlatform.youtube,
            status: MediaUnlockStatus.limited,
            latency: 85,
          ),
          MediaPlatform.github: MediaUnlockResult(
            platform: MediaPlatform.github,
            status: MediaUnlockStatus.failed,
            latency: 8000,
          ),
        },
        lastChecked: DateTime(2026, 12, 6, 12, 30),
      );
      mediaUnlockState.state.value = results;
      final controller = await pumpHero(tester, size: const Size(1280, 1000));
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('details-service-checks')),
        findsOneWidget,
      );
      expect(find.text('63 ms'), findsOneWidget);
      expect(find.textContaining('US'), findsOneWidget);
      expect(
        find.text('8000 ms'),
        findsNothing,
        reason: 'a failed probe duration is not a successful latency',
      );
      expect(
        mediaUnlockState.state.value,
        same(results),
        reason: 'opening details must not silently start network probes',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('details-services-more')),
      );
      await tester.tap(find.byKey(const ValueKey('details-services-more')));
      await tester.pumpAndSettle();
      expect(find.byType(MediaUnlockPage), findsOneWidget);
      expect(
        find.byTooltip(appLocalizations.mediaUnlockDisplaySettings),
        findsOneWidget,
      );
      await tester.tap(
        find.byTooltip(appLocalizations.mediaUnlockDisplaySettings),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.mediaUnlockPinnedSettingsDesc),
        findsOneWidget,
      );
      expect(controller.updateStatusCalls, 0);
      expect(mediaUnlockState.state.value, same(results));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'connection status updates do not rebuild the full details scroll view',
    (tester) async {
      final controller = await pumpHero(tester);
      controller.bindingRef.read(runTimeProvider.notifier).value = 90000;
      controller.bindingRef.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();

      final scroll = find.byKey(const ValueKey('connection-details-scroll'));
      final before = tester.widget<SingleChildScrollView>(scroll);
      controller.bindingRef.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.limited;
      await tester.pump();

      expect(
        identical(before, tester.widget<SingleChildScrollView>(scroll)),
        isTrue,
        reason: 'health changes should rebuild their card, not the page',
      );
      expect(find.text(appLocalizations.connectionLimited), findsWidgets);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(
        identical(before, tester.widget<SingleChildScrollView>(scroll)),
        isTrue,
        reason: 'resuming or pausing the app should only update the rate card',
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'details update connectivity loading and failure without changing route health',
    (tester) async {
      final previous = mediaUnlockState.state.value;
      addTearDown(() => mediaUnlockState.state.value = previous);
      mediaUnlockState.state.value = const MediaUnlockState();
      final controller = await pumpHero(tester);
      controller.bindingRef.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.reachable;
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      final platform = defaultPinnedMediaPlatforms.first;
      mediaUnlockState.state.value = MediaUnlockState(
        testingPlatforms: {platform},
      );
      await tester.pump();
      final retry = find.byKey(ValueKey('details-service-${platform.name}'));
      expect(tester.widget<IconButton>(retry).onPressed, isNull);
      mediaUnlockState.state.value = MediaUnlockState(
        results: {
          platform: MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          ),
        },
      );
      await tester.pump();
      expect(tester.widget<IconButton>(retry).onPressed, isNotNull);
      expect(
        controller.bindingRef.read(connectionCheckProvider),
        ConnectionCheck.reachable,
      );
      expect(controller.updateStatusCalls, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'details service actions target one service or just the pinned services',
    (tester) async {
      mediaUnlockState.invalidate();
      addTearDown(mediaUnlockState.invalidate);
      await pumpHero(tester);
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      final platform = defaultPinnedMediaPlatforms.first;
      tester
          .widget<IconButton>(
            find.byKey(ValueKey('details-service-${platform.name}')),
          )
          .onPressed!();
      expect(mediaUnlockState.state.value.testingPlatforms, {platform});
      await tester.pumpAndSettle();
      expect(mediaUnlockState.state.value.results.keys, [platform]);
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('details-services-refresh')),
          )
          .onPressed!();
      expect(
        mediaUnlockState.state.value.testingPlatforms,
        defaultPinnedMediaPlatforms.toSet(),
      );
      await tester.pumpAndSettle();
      expect(
        mediaUnlockState.state.value.results.keys,
        unorderedEquals(defaultPinnedMediaPlatforms),
      );
      expect(mediaUnlockState.state.value.testingPlatforms, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final brightness in Brightness.values) {
    for (final (platform, width, scale) in [
      (TargetPlatform.android, 390.0, 1.0),
      (TargetPlatform.windows, 720.0, 1.0),
      (TargetPlatform.windows, 1280.0, 1.0),
      (TargetPlatform.linux, 280.0, 2.0),
      (TargetPlatform.macOS, 900.0, 1.0),
      (TargetPlatform.iOS, 390.0, 1.6),
    ]) {
      testWidgets('service checks adapt to $platform $width $scale $brightness', (
        tester,
      ) async {
        System.platformOverride = platform.name.toLowerCase();
        final previous = mediaUnlockState.state.value;
        addTearDown(() => mediaUnlockState.state.value = previous);
        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(
            pinnedMediaPlatforms: [
              MediaPlatform.openai,
              MediaPlatform.youtube,
              MediaPlatform.telegram,
              MediaPlatform.github,
            ],
          ),
        );
        mediaUnlockState.state.value = MediaUnlockState(
          results: const {
            MediaPlatform.openai: MediaUnlockResult(
              platform: MediaPlatform.openai,
              status: MediaUnlockStatus.unlocked,
              latency: 63,
              region: 'US',
            ),
            MediaPlatform.youtube: MediaUnlockResult(
              platform: MediaPlatform.youtube,
              status: MediaUnlockStatus.limited,
              latency: 85,
              region: 'JP',
            ),
            MediaPlatform.github: MediaUnlockResult(
              platform: MediaPlatform.github,
              status: MediaUnlockStatus.failed,
            ),
          },
          testingPlatforms: const {MediaPlatform.telegram},
          lastChecked: DateTime(2026, 12, 6, 12, 30),
        );
        final controller = await pumpHero(
          tester,
          platform: platform,
          brightness: brightness,
          size: Size(width, 960),
          textScale: scale,
          reduceMotion: true,
        );
        controller.bindingRef.read(runTimeProvider.notifier).value = 1000;
        if (platform == TargetPlatform.android) {
          controller.bindingRef.read(realTunEnableProvider.notifier).value =
              true;
        }
        controller.bindingRef.read(connectionCheckProvider.notifier).state =
            ConnectionCheck.reachable;
        await tester.tap(find.byKey(const ValueKey('connection-details')));
        await tester.pumpAndSettle();
        final section = find.byKey(const ValueKey('details-service-checks'));
        await tester.ensureVisible(section);
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.stPhaseFailed), findsOneWidget);
        expect(find.text(appLocalizations.testing), findsOneWidget);
        expect(tester.takeException(), isNull);
        const path = String.fromEnvironment('START_BUTTON_CAPTURE_DIR');
        if (path.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('connection-scene')),
            '$path/health-${platform.name}-${width.toInt()}-${brightness.name}.png',
          );
        }
        mediaUnlockState.state.value = const MediaUnlockState();
        await tester.pumpAndSettle();
        final lastRetry = find.byKey(const ValueKey('details-service-github'));
        await tester.ensureVisible(lastRetry);
        await tester.pumpAndSettle();
        expect(lastRetry.hitTestable(), findsOneWidget);
        expect(tester.getSize(lastRetry).height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets(
    'details traffic expires while the static sections do not rebuild',
    (tester) async {
      final controller = await pumpHero(
        tester,
        size: const Size(1280, 900),
        reduceMotion: true,
      );
      final ref = controller.bindingRef;
      ref.read(runTimeProvider.notifier).value = 1000;
      final sample = Traffic(down: 1024, up: 2048);
      ref.read(trafficsProvider.notifier).addTraffic(sample);
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      expect(find.text('1.00 KB/s'), findsOneWidget);
      final oldCards = tester
          .widgetList<CommonCard>(find.byType(CommonCard))
          .toList();
      sample.id = DateTime.now()
          .subtract(const Duration(seconds: 10))
          .millisecondsSinceEpoch;
      dashboardRefreshManager.tick1s.value++;
      await tester.pump();
      expect(find.text('1.00 KB/s'), findsNothing);
      final download = tester.widget<Text>(
        find.byKey(const ValueKey('details-download')),
      );
      expect(download.data, '—');
      final newCards = tester
          .widgetList<CommonCard>(find.byType(CommonCard))
          .toList();
      expect(
        newCards.where((c) => oldCards.any((old) => identical(old, c))).length,
        greaterThanOrEqualTo(4),
      );
      expect(find.text(appLocalizations.connectionDns), findsNothing);
      expect(find.text(appLocalizations.connectionDnsScope), findsNothing);
      final dns = find.byKey(const ValueKey('details-dns-query'));
      expect(dns, findsNothing);
      final advanced = find.byKey(const ValueKey('connection-advanced'));
      await tester.ensureVisible(advanced);
      await tester.tap(advanced);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.connectionDnsConfig), findsOneWidget);
      await tester.ensureVisible(dns);
      await tester.tap(dns);
      await tester.pumpAndSettle();
      expect(find.byType(DnsQueriesView), findsOneWidget);
      Navigator.of(tester.element(find.byType(DnsQueriesView))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ConnectionDetails), findsOneWidget);
      expect(dns.hitTestable(), findsOneWidget);
      expect(controller.updateStatusCalls, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [280.0, 320.0, 359.0]) {
    for (final locale in [const Locale('en'), const Locale('zh', 'CN')]) {
      testWidgets('narrow container and large text $width $locale', (
        tester,
      ) async {
        final controller = await pumpHero(
          tester,
          size: const Size(1200, 900),
          cardWidth: width,
          textScale: 2,
          locale: locale,
          highContrast: true,
          reduceMotion: true,
          profile: const Profile(
            id: 'long',
            autoUpdateDuration: defaultUpdateDuration,
            label: 'Do not show as node',
            currentGroupName: 'Main',
            selectedMap: {
              'Main':
                  'Long node name / 日本东京 / a label that must never overlap the power button',
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .getSize(find.byKey(const ValueKey('connection-power')))
              .shortestSide,
          greaterThanOrEqualTo(48),
        );
        controller.bindingRef.read(connectionTargetProvider.notifier).state =
            true;
        await tester.pumpAndSettle();
        await capture(tester, 'narrow-${width.toInt()}-${locale.languageCode}');
        expect(tester.takeException(), isNull);
        expect(find.text(appLocalizations.connectionConnected), findsNothing);
      });
    }
  }
}
