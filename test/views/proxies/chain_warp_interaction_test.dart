// Same platform test doubles as the shared UI acceptance fixtures.
// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'dart:io';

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

class _StoppedCore extends Fake implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => false;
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
            child: child!,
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
    ChainProxyManager.coreRunningOverride = true;
    ChainProxyManager.coreConfigReloadOverride = () async {
      if (chainProxyManager.config.createDedicatedGroup != before) {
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
    for (
      var i = 0;
      i < 100 && chainProxyManager.config.createDedicatedGroup == before;
      i++
    ) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pump();
    expect(chainProxyManager.config.createDedicatedGroup, !before);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.widget<Switch>(toggle).onChanged, isNull);
    release.complete();
    for (var i = 0; i < 100 && chainProxyManager.isApplying; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, before);
    expect(tester.widget<Switch>(toggle).onChanged, isNotNull);
    expect(find.textContaining('已恢复之前的配置'), findsWidgets);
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
      expect(find.textContaining('链路配置保存失败'), findsWidgets);
      final save = find.widgetWithText(
        FilledButton,
        appLocalizations.saveAndApply,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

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
