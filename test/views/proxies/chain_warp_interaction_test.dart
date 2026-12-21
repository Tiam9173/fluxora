// Same platform test doubles as the shared UI acceptance fixtures.
// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:fluxora/services/residential_ip_check_service.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/chain_proxy_view.dart';
import 'package:fluxora/views/proxies/warp_view.dart';
import 'package:fluxora/views/profiles/profile_chain_dialog.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../support/recording_app_controller.dart';
import '../../support/render_capture.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';

class _PendingResidentialCheck extends ResidentialIpCheckService {
  final result = Completer<ResidentialIpCheckResult>();
  LandingProxy? tested;
  CancelToken? cancellation;
  @override
  Future<ResidentialIpCheckResult> check(
    LandingProxy proxy, {
    String? expectedIp,
    int? mixedPort,
    CancelToken? cancelToken,
  }) {
    tested = proxy;
    cancellation = cancelToken;
    return result.future;
  }
}

class _StoppedCore extends Fake implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => false;

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async =>
      Result.success({
        'proxies': [
          {'name': 'Entry A', 'type': 'vless'},
          {'name': 'Entry B', 'type': 'trojan'},
        ],
        'proxy-groups': [
          {
            'name': 'Main',
            'type': 'select',
            'proxies': ['Entry A', 'Entry B'],
          },
        ],
        'rule': ['MATCH,Main'],
      });
}

class _ProfileReadCore extends _StoppedCore {
  bool failRead = true;

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    if (failRead) throw StateError('candidate read failed');
    return super.getConfig(path, ageSecretKey: ageSecretKey);
  }
}

class _VisualBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _TestPaths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

void main() {
  _VisualBinding();
  const auditOutput = String.fromEnvironment('NODE_AUDIT_OUTPUT');
  late Directory temp;
  late ProviderContainer container;
  late ClashHandlerInterface originalCore;
  late PathProviderPlatform originalPaths;

  setUpAll(() async {
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TestPaths();
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    if (auditOutput.isNotEmpty) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
    }
    temp = await Directory.systemTemp.createTemp('fluxora_chain_warp_ui_');
    ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
    ChainProxyManager.fallbackPoolFilePathOverride = '${temp.path}/pool.json';
    ChainProxyManager.reliabilityStatsFilePathOverride =
        '${temp.path}/stats.json';
    ChainProxyManager.coreRunningOverride = false;
    ChainProxyManager.capabilityProbeSourceOverride = const [];
    WarpManager.configFilePathOverride = '${temp.path}/warp.json';
    originalCore = clashCore.clashInterface;
    clashCore.clashInterface = _StoppedCore();
    await chainProxyManager.init();
    await warpManager.init();
  });

  setUp(() async {
    // The managers are process singletons; each scene needs its own saved state.
    await chainProxyManager.updateConfig(
      (_) => const ChainProxyConfig(),
      reloadCore: false,
    );
    await warpManager.updateConfig(
      (_) => const WarpConfig(),
      reloadCore: false,
    );
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  tearDownAll(() async {
    PathProviderPlatform.instance = originalPaths;
    clashCore.clashInterface = originalCore;
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    WarpManager.configFilePathOverride = null;
    await temp.delete(recursive: true);
  });

  Future<void> open(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(1000, 1600),
    Brightness brightness = Brightness.dark,
    String platform = 'windows',
    double textScale = 1,
  }) async {
    System.platformOverride = platform;
    addTearDown(() => System.platformOverride = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      groups: const [
        Group(
          name: 'Main',
          type: GroupType.Selector,
          all: [
            Proxy(name: 'Entry A', type: 'vless'),
            Proxy(name: 'Entry B', type: 'trojan'),
          ],
        ),
      ],
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('zh', 'CN')],
          theme: fluxoraMaterialTheme(
            ThemeData(
              fontFamily: 'HarmonyOS_Sans',
              colorScheme: container.read(genColorSchemeProvider(brightness)),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => RepaintBoundary(
            key: const ValueKey('chain-warp-capture'),
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.measure = Measure.of(context, 1);
              globalState.theme = CommonTheme.of(context, 1);
              globalState.appController = RecordingAppController(context, ref);
              return page;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('chain switch reflects a real persisted manager edit', (
    tester,
  ) async {
    await open(tester, const ChainProxyView());
    final row = find.ancestor(
      of: find.text(appLocalizations.dedicatedGroup),
      matching: find.byType(ListItem),
    );
    final toggle = find.descendant(of: row, matching: find.byType(Switch));
    final before = chainProxyManager.config.createDedicatedGroup;
    await tester.runAsync(() async {
      await tester.tap(toggle);
      // Queue behind the real tap; no second configuration edit.
      await chainProxyManager.updateConfig((c) => c, reloadCore: false);
    });
    await tester.pumpAndSettle();
    expect(chainProxyManager.config.createDedicatedGroup, !before);
    expect(tester.widget<Switch>(toggle).value, !before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WARP switch reflects a real persisted manager edit', (
    tester,
  ) async {
    await open(tester, const WarpView());
    final toggle = find.byKey(const ValueKey('warp-handshake-compatibility'));
    await tester.ensureVisible(toggle);
    final before = warpManager.config.handshakeCompatibility;
    await tester.runAsync(() async {
      await tester.tap(toggle);
      await warpManager.updateConfig((c) => c, reloadCore: false);
    });
    await tester.pumpAndSettle();
    expect(warpManager.config.handshakeCompatibility, !before);
    expect(tester.widget<SwitchListTile>(toggle).value, !before);
    expect(tester.takeException(), isNull);
  });
  testWidgets('selected front hop persists and updates both row and topology', (
    tester,
  ) async {
    await open(tester, const ChainProxyView());
    await tester.tap(find.text(appLocalizations.defaultDialerProxy));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Entry A'));
      await chainProxyManager.updateConfig((c) => c, reloadCore: false);
    });
    await tester.pumpAndSettle();
    expect(find.byType(SwitchCard), findsNothing);
    expect(chainProxyManager.config.effectiveFrontHops, ['Entry A']);
    expect(find.text('Entry A'), findsAtLeastNWidgets(2));
    if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('chain-warp-capture')),
        'build/connection-card/chain-warp/chain-selected.png',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('running chain shows pending apply and recovers from rejection', (
    tester,
  ) async {
    final release = Completer<void>();
    await tester.runAsync(
      () => chainProxyManager.updateConfig(
        (c) => c.copyWith(enable: true),
        reloadCore: false,
      ),
    );
    final before = chainProxyManager.config.createDedicatedGroup;
    var receivedCandidate = false;
    ChainProxyManager.coreRunningOverride = true;
    ChainProxyManager.coreConfigReloadOverride = () async {
      if (chainProxyManager.config.createDedicatedGroup != before) {
        receivedCandidate = true;
        await release.future;
        throw StateError('runtime rejected');
      }
    };
    addTearDown(() {
      if (!release.isCompleted) release.complete();
      ChainProxyManager.coreRunningOverride = false;
      ChainProxyManager.coreConfigReloadOverride = null;
    });
    await open(tester, const ChainProxyView());
    final toggle = find.descendant(
      of: find.ancestor(
        of: find.text(appLocalizations.dedicatedGroup),
        matching: find.byType(ListItem),
      ),
      matching: find.byType(Switch),
    );
    await tester.runAsync(() => tester.tap(toggle));
    // Both the initial save and rollback use real atomic file operations.
    // Pump the widget zone and observe the actual reload, not a fixed delay.
    Future<void> waitForPhase(bool Function() reached) async {
      final elapsed = Stopwatch()..start();
      while (!reached() && elapsed.elapsed < const Duration(seconds: 30)) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
    }

    await waitForPhase(() => receivedCandidate);
    await tester.pump();
    expect(receivedCandidate, isTrue);
    expect(chainProxyManager.config.createDedicatedGroup, !before);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.widget<Switch>(toggle).onChanged, isNull);

    expect(chainProxyManager.isApplying, isTrue);
    release.complete();
    await waitForPhase(() => !chainProxyManager.isApplying);
    expect(chainProxyManager.isApplying, isFalse);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, before);
    expect(tester.widget<Switch>(toggle).onChanged, isNotNull);
    expect(
      find.text(
        appLocalizations.domainConfigRestored(appLocalizations.chainProxy),
      ),
      findsWidgets,
    );
    if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('chain-warp-capture')),
        'build/connection-card/chain-warp/chain-rejected.png',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('WARP front hop selection publishes the saved node', (
    tester,
  ) async {
    await open(tester, const WarpView());
    final hop = find.text(appLocalizations.warpStr41);
    await tester.ensureVisible(hop);
    await tester.tap(hop);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Entry B'));
      await warpManager.updateConfig((c) => c, reloadCore: false);
    });
    await tester.pumpAndSettle();
    expect(find.byType(SwitchCard), findsNothing);
    expect(warpManager.config.defaultDialerProxy, 'Entry B');
    expect(find.textContaining('Entry B'), findsWidgets);
    if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('chain-warp-capture')),
        'build/connection-card/chain-warp/warp-selected.png',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'profile chain save failure keeps the editor open and retryable',
    (tester) async {
      final blocked = Directory('${temp.path}/blocked-chains');
      await tester.runAsync(() => blocked.create());
      ProfileChainManager.configFilePathOverride = blocked.path;
      addTearDown(() => ProfileChainManager.configFilePathOverride = null);
      await open(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => ProfileChainDialog.show(
                  context,
                  const Profile(
                    id: 'test-profile',
                    autoUpdateDuration: Duration(days: 1),
                  ),
                ),
                child: const Text('编辑订阅链路'),
              );
            },
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('编辑订阅链路'));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.saveAndApply));
      for (var i = 0; i < 100 && profileChainManager.configError == null; i++) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      await tester.pumpAndSettle();
      expect(find.byType(ProfileChainDialog), findsOneWidget);
      expect(
        find.text(
          appLocalizations.domainConfigSaveFailed(appLocalizations.proxyChains),
        ),
        findsWidgets,
      );
      final save = find.widgetWithText(
        FilledButton,
        appLocalizations.saveAndApply,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  Future<void> openProfileChain(
    WidgetTester tester,
    String id, {
    String platform = 'windows',
    Size size = const Size(1000, 900),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
  }) async {
    await open(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => ProfileChainDialog.show(
              context,
              Profile(id: id, autoUpdateDuration: const Duration(days: 1)),
            ),
            child: const Text('编辑配置前置与落地'),
          ),
        ),
      ),
      platform: platform,
      size: size,
      brightness: brightness,
      textScale: textScale,
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('编辑配置前置与落地'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('profile chain candidate read failure is visible and retryable', (
    tester,
  ) async {
    final previous = clashCore.clashInterface;
    final core = _ProfileReadCore();
    clashCore.clashInterface = core;
    addTearDown(() => clashCore.clashInterface = previous);
    await openProfileChain(tester, 'read-error-profile');
    expect(find.textContaining('candidate read failed'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, appLocalizations.saveAndApply),
          )
          .onPressed,
      isNull,
    );
    if (auditOutput.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('chain-warp-capture')),
        '$auditOutput/profile-chain-read-error.png',
      );
    }
    core.failRead = false;
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.retry));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('candidate read failed'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, appLocalizations.saveAndApply),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'profile chain unknown custom names stay editable with an invalid preview',
    (tester) async {
      await profileChainManager.updateChain(
        'custom-profile',
        (_) => const ProfileChainConfig(
          profileId: 'custom-profile',
          preProxy: 'Missing Entry',
        ),
        save: false,
        reloadCore: false,
      );
      await openProfileChain(tester, 'custom-profile');
      await tester.enterText(find.byType(TextField), 'Changed Entry');
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Changed Entry'), findsNWidgets(2));
      expect(find.text(appLocalizations.profileChainMissingNode), findsWidgets);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('profile-chain-save')),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final platform in ['windows', 'macos', 'linux', 'android', 'ios']) {
    for (final brightness in Brightness.values) {
      testWidgets('profile chain $platform ${brightness.name} layout', (
        tester,
      ) async {
        final id = 'visual-profile-$platform-${brightness.name}';
        await profileChainManager.updateChain(
          id,
          (_) => ProfileChainConfig(
            profileId: id,
            preProxy: 'Entry A',
            landingProxy: 'Entry B',
          ),
          save: false,
          reloadCore: false,
        );
        await openProfileChain(
          tester,
          id,
          platform: platform,
          brightness: brightness,
          size: platform == 'android' || platform == 'ios'
              ? const Size(390, 844)
              : const Size(1000, 900),
        );
        expect(find.text('Entry A'), findsNWidgets(2));
        expect(find.text('Entry B'), findsNWidgets(2));
        expect(tester.takeException(), isNull);
        if (auditOutput.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('chain-warp-capture')),
            '$auditOutput/profile-chain-$platform-${brightness.name}.png',
          );
        }
        await tester.tap(find.text(appLocalizations.cancel));
        await tester.pumpAndSettle();
        expect(find.byType(ProfileChainDialog), findsNothing);
      });
    }
  }

  for (final size in [const Size(320, 740), const Size(800, 1000)]) {
    testWidgets('profile chain large text at width ${size.width}', (
      tester,
    ) async {
      await openProfileChain(
        tester,
        'large-text-profile',
        platform: 'android',
        size: size,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(appLocalizations.cancel));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileChainDialog), findsNothing);
    });
  }

  for (final platform in ['android', 'windows']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$platform ${brightness.name} unified availability editor and floating label',
        (tester) async {
          final checker = _PendingResidentialCheck();
          container.dispose();
          container = ProviderContainer(
            overrides: [
              residentialIpCheckServiceProvider.overrideWithValue(checker),
            ],
          );
          await tester.runAsync(
            () => chainProxyManager.updateConfig(
              (c) => c.copyWith(
                landingProxies: const [
                  LandingProxy(
                    id: 'edit',
                    name: 'Residential Example',
                    server: '127.0.0.1',
                    port: 1080,
                    username: 'saved-user',
                    password: 'old',
                    tls: true,
                    sni: 'proxy.example',
                    enable: false,
                  ),
                ],
              ),
              reloadCore: false,
            ),
          );
          await open(
            tester,
            const ChainProxyView(),
            platform: platform,
            brightness: brightness,
            size: platform == 'android'
                ? const Size(360, 740)
                : const Size(1100, 850),
          );
          final edit = find.byWidgetPredicate(
            (w) => w is IconButton && w.tooltip == appLocalizations.chainEdit,
          );
          await tester.scrollUntilVisible(
            edit,
            400,
            scrollable: find
                .descendant(
                  of: find.byKey(const ValueKey('chain-proxy-list')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          await tester.tap(edit);
          await tester.pumpAndSettle();
          final password = find.widgetWithText(
            TextField,
            appLocalizations.password,
          );
          await tester.ensureVisible(password);
          await tester.enterText(password, ' new password ');
          await tester.tap(find.byKey(const ValueKey('landing-proxy-check')));
          await tester.pump();
          expect(checker.tested!.password, ' new password ');
          expect(
            checker.tested!.enable,
            isFalse,
            reason: 'unsaved and disabled entries can be checked',
          );
          expect(checker.tested!.tls, isTrue);
          expect(checker.tested!.sni, 'proxy.example');
          checker.result.complete(
            const ResidentialIpCheckResult(
              verdict: ResidentialIpVerdict.usable,
              message: '代理可用，已通过 HTTPS 获取出口 IP',
              authentication: ProxyAuthentication.verified,
              tunnelEstablished: true,
              exitIp: '198.51.100.42',
              country: 'Test Country',
              latencyMs: 85,
            ),
          );
          await tester.pumpAndSettle();
          final result = find.byKey(
            const ValueKey('landing-proxy-check-result'),
          );
          await tester.ensureVisible(result);
          await tester.pumpAndSettle();
          expect(find.textContaining('198.51.100.42'), findsOneWidget);
          expect(
            find.textContaining(appLocalizations.proxyCheckAuthVerified),
            findsOneWidget,
          );
          expect(
            chainProxyManager.config.landingProxies.single.password,
            'old',
          );
          if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('chain-warp-capture')),
              'build/connection-card/chain-warp/$platform-${brightness.name}-availability.png',
            );
          }
          final scroll = find.byKey(
            const ValueKey('landing-proxy-editor-scroll'),
          );
          final scrollState = tester.state<ScrollableState>(
            find
                .descendant(of: scroll, matching: find.byType(Scrollable))
                .first,
          );
          scrollState.position.jumpTo(0);
          await tester.pumpAndSettle();
          final label = tester.getRect(find.text(appLocalizations.nodeName));
          expect(
            label.top,
            greaterThanOrEqualTo(tester.getTopLeft(scroll).dy),
            reason:
                'floating label must remain inside the viewport after a result expands the form',
          );
          if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('chain-warp-capture')),
              'build/connection-card/chain-warp/$platform-${brightness.name}-editor-top.png',
            );
          }
          // Input changes invalidate the old result immediately.
          await tester.ensureVisible(password);
          await tester.enterText(password, 'changed');
          await tester.pumpAndSettle();
          expect(result, findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        },
      );
    }
  }

  testWidgets('closing the availability editor cancels pending network work', (
    tester,
  ) async {
    final checker = _PendingResidentialCheck();
    container.dispose();
    container = ProviderContainer(
      overrides: [residentialIpCheckServiceProvider.overrideWithValue(checker)],
    );
    await open(tester, const ChainProxyView());
    final add = find.byTooltip(appLocalizations.addLandingProxy);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, appLocalizations.serverAddress),
      '127.0.0.1',
    );
    await tester.tap(find.byKey(const ValueKey('landing-proxy-check')));
    await tester.pump();
    await tester.tap(
      find.widgetWithText(TextButton, appLocalizations.cancel).last,
    );
    await tester.pumpAndSettle();
    expect(checker.cancellation!.isCancelled, isTrue);
    checker.result.complete(
      const ResidentialIpCheckResult(
        verdict: ResidentialIpVerdict.cancelled,
        message: 'Cancelled',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'small screen large text authentication failure remains readable',
    (tester) async {
      final checker = _PendingResidentialCheck();
      container.dispose();
      container = ProviderContainer(
        overrides: [
          residentialIpCheckServiceProvider.overrideWithValue(checker),
        ],
      );
      await open(
        tester,
        const ChainProxyView(),
        platform: 'android',
        size: const Size(320, 640),
        textScale: 1.3,
      );
      final add = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == appLocalizations.addLandingProxy,
      );
      await tester.scrollUntilVisible(
        add,
        300,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('chain-proxy-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, appLocalizations.serverAddress),
        '127.0.0.1',
      );
      await tester.tap(find.byKey(const ValueKey('landing-proxy-check')));
      await tester.pump();
      checker.result.complete(
        const ResidentialIpCheckResult(
          verdict: ResidentialIpVerdict.authFailed,
          authentication: ProxyAuthentication.rejected,
          message: '代理拒绝了认证，请核对账号密码及供应商访问权限',
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('landing-proxy-check-result')),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(appLocalizations.proxyCheckAuthRejected),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('chain-warp-capture')),
          'build/connection-card/chain-warp/android-small-auth-rejected.png',
        );
      }
    },
  );

  testWidgets('chain delay updates stay local with a large node list', (
    tester,
  ) async {
    await tester.runAsync(
      () => chainProxyManager.updateConfig(
        (c) => c.copyWith(
          landingProxies: List.generate(
            400,
            (i) => LandingProxy(
              id: 'perf-$i',
              name: 'Residential $i',
              server: '127.0.0.1',
              port: 1080,
            ),
          ),
        ),
        reloadCore: false,
      ),
    );
    await open(tester, const ChainProxyView(), size: const Size(1100, 850));
    var pageBuilds = 0;
    var cardBuilds = 0;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is ChainProxyView) pageBuilds++;
      if (element.widget.runtimeType.toString() == '_LandingProxyCard') {
        cardBuilds++;
      }
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    final watch = Stopwatch()..start();
    for (var i = 0; i < 30; i++) {
      chainProxyManager.setDelayForProxy('perf-399', 100 + i);
      await tester.pump();
    }
    watch.stop();
    final metrics = {
      'updates': 30,
      'nodes': 400,
      'pageBuilds': pageBuilds,
      'cardBuilds': cardBuilds,
      'elapsedUs': watch.elapsedMicroseconds,
    };
    // This measures widget-test work, not GPU frame timing on a device.
    const capture = String.fromEnvironment('CHAIN_PERF_OUTPUT');
    if (capture.isNotEmpty) {
      await tester.runAsync(() async {
        final file = File(capture);
        await file.parent.create(recursive: true);
        await file.writeAsString(jsonEncode(metrics));
      });
    }
    if (!const bool.fromEnvironment('CHAIN_PERF_BASELINE')) {
      expect(pageBuilds, 0);
      expect(
        cardBuilds,
        0,
        reason: 'offscreen delays should not rebuild visible cards',
      );
    }
    expect(tester.takeException(), isNull);
  });

  for (final platform in ['android', 'windows', 'macos', 'linux', 'ios']) {
    for (final brightness in Brightness.values) {
      testWidgets('$platform ${brightness.name} chain and WARP layout', (
        tester,
      ) async {
        final mobile = platform == 'android' || platform == 'ios';
        for (final page in [const ChainProxyView(), const WarpView()]) {
          await open(
            tester,
            page,
            size: mobile ? const Size(390, 844) : const Size(1100, 850),
            brightness: brightness,
            platform: platform,
          );
          expect(tester.takeException(), isNull);
          if (const bool.fromEnvironment('FEEDBACK_CAPTURE')) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('chain-warp-capture')),
              'build/connection-card/chain-warp/$platform-${brightness.name}-${page is ChainProxyView ? 'chain' : 'warp'}.png',
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
