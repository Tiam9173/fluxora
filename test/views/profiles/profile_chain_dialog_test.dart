// Test-only platform path replacements keep fixtures out of user data.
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
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_chain_dialog.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../support/recording_app_controller.dart';
import '../../support/render_capture.dart';

class _VisualBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
}

const _entry = '香港 · 轻量入口 01';
const _exit = '日本 · 东京出口 02';
const _profile = Profile(
  id: 'profile-chain-ui-demo',
  label: '日常网络 · Asia Pacific',
  autoUpdateDuration: Duration(days: 1),
);

class _Core extends Fake implements ClashHandlerInterface {
  int reads = 0;
  bool readError = false;
  Completer<Result>? pending;
  Map<String, dynamic> source = {
    'proxies': [
      {'name': _entry, 'type': 'vless', 'server': 'entry.invalid', 'port': 443},
      {'name': _exit, 'type': 'trojan', 'server': 'exit.invalid', 'port': 443},
      {
        'name': '美国 · Seattle',
        'type': 'ss',
        'server': 'third.invalid',
        'port': 443,
      },
    ],
    'proxy-groups': [
      {
        'name': '亚洲入口',
        'type': 'select',
        'proxies': [_entry],
      },
    ],
    'rule': ['MATCH,DIRECT'],
  };
  @override
  bool get hasLiveProcess => false;
  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    reads++;
    if (readError) throw StateError('DEMO_DATA: profile read failed');
    return pending?.future ?? Result.success(source);
  }
}

void main() {
  // Keep this fixture isolated even when replayed outside test/ for a baseline.
  ClashService.skipTransportForTest = true;
  _VisualBinding();
  const output = String.fromEnvironment('PROFILE_CHAIN_UI_OUTPUT');
  late Directory temp;
  late ClashHandlerInterface originalCore;
  late PathProviderPlatform originalPaths;
  late ProviderContainer container;
  late _Core core;
  var serial = 0;

  setUpAll(() async {
    originalCore = clashCore.clashInterface;
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths();
    temp = await Directory.systemTemp.createTemp('fluxora_profile_ui_');
    WarpManager.configFilePathOverride = '${temp.path}/warp.json';
    ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
    ChainProxyManager.fallbackPoolFilePathOverride = '${temp.path}/unused.json';
    ChainProxyManager.reliabilityStatsFilePathOverride =
        '${temp.path}/stats.json';
    ChainProxyManager.coreRunningOverride = false;
    ChainProxyManager.capabilityProbeSourceOverride = const [];
    await chainProxyManager.init();
    await warpManager.init();
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    if (output.isNotEmpty) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
    }
  });

  setUp(() async {
    container = ProviderContainer();
    core = _Core();
    clashCore.clashInterface = core;
    ProfileChainManager.configFilePathOverride =
        '${temp.path}/profiles-${serial++}.json';
    ProfileChainManager.coreRunningOverride = false;
    await profileChainManager.updateChain(
      _profile.id,
      (_) => const ProfileChainConfig(
        profileId: 'profile-chain-ui-demo',
        preProxy: _entry,
        landingProxy: _exit,
      ),
      save: false,
      reloadCore: false,
    );
  });

  tearDown(() {
    container.dispose();
    System.platformOverride = null;
    ProfileChainManager.coreConfigReloadOverride = null;
    ProfileChainManager.coreRunningOverride = false;
    globalState.stopUpdateTasks();
  });

  tearDownAll(() async {
    clashCore.clashInterface = originalCore;
    PathProviderPlatform.instance = originalPaths;
    ProfileChainManager.configFilePathOverride = null;
    ProfileChainManager.coreRunningOverride = null;
    WarpManager.configFilePathOverride = null;
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    await temp.delete(recursive: true);
  });

  Future<void> open(
    WidgetTester tester, {
    String platform = 'android',
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
    bool reduceMotion = false,
    Locale locale = const Locale('zh', 'CN'),
    Profile profile = _profile,
    EdgeInsets insets = EdgeInsets.zero,
    EdgeInsets safe = EdgeInsets.zero,
    FluxoraSurfaceStyle material = FluxoraSurfaceStyle.hybrid,
    ValueNotifier<Profile>? editingProfile,
    bool showEditor = true,
  }) async {
    System.platformOverride = platform;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.config = Config(
      themeProps: const ThemeProps(),
      profiles: [profile],
      currentProfileId: profile.id,
    );
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await AppLocalizations.load(locale);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: locale,
          supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: fluxoraMaterialTheme(
            ThemeData(
              fontFamily: 'HarmonyOS_Sans',
              platform: switch (platform) {
                'windows' => TargetPlatform.windows,
                'macos' => TargetPlatform.macOS,
                'linux' => TargetPlatform.linux,
                'ios' => TargetPlatform.iOS,
                _ => TargetPlatform.android,
              },
              colorScheme: container.read(genColorSchemeProvider(brightness)),
            ),
            material,
          ),
          builder: (context, child) => RepaintBoundary(
            key: const ValueKey('profile-ui-frame'),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                disableAnimations: reduceMotion,
                viewInsets: insets,
                padding: safe,
              ),
              child: Stack(
                children: [
                  child!,
                  const Positioned(
                    top: 3,
                    left: 8,
                    child: IgnorePointer(
                      child: Text(
                        'DEMO_DATA · Flutter Widget render',
                        textDirection: TextDirection.ltr,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 10,
                          fontFamily: 'HarmonyOS_Sans',
                          color: Colors.grey,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.measure = Measure.of(context, 1);
              globalState.theme = CommonTheme.of(context, 1);
              globalState.appController = RecordingAppController(context, ref);
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => editingProfile == null
                        ? ProfileChainDialog.show(context, profile)
                        : showDialog<void>(
                            context: context,
                            builder: (_) => ValueListenableBuilder<Profile>(
                              valueListenable: editingProfile,
                              builder: (_, value, _) =>
                                  ProfileChainDialog(profile: value),
                            ),
                          ),
                    child: const Text('DEMO_DATA · Open editor'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (!showEditor) return;
    await tester.runAsync(() async {
      await tester.tap(find.text('DEMO_DATA · Open editor'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    if (core.pending == null) await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    if (output.isEmpty) return;
    await captureFlutterFrame(
      tester,
      find.byKey(const ValueKey('profile-ui-frame')),
      '$output/$name.png',
    );
  }

  for (final platform in ['android', 'windows', 'macos', 'linux', 'ios']) {
    for (final brightness in Brightness.values) {
      testWidgets('render $platform ${brightness.name}', (tester) async {
        await open(
          tester,
          platform: platform,
          brightness: brightness,
          size: platform == 'android' || platform == 'ios'
              ? const Size(390, 844)
              : const Size(1280, 800),
        );
        expect(tester.takeException(), isNull);
        await capture(tester, '$platform-${brightness.name}');
        await tester.tap(find.text(appLocalizations.cancel));
        await tester.pumpAndSettle();
        expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
      });
    }
  }

  Finder keyed(String value) => find.byKey(ValueKey(value));
  Finder getSave() => keyed('profile-chain-save');
  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(getSave());
  Future<void> waitFor(WidgetTester tester, bool Function() done) async {
    await tester.pump();
    // This fixture performs real atomic file writes and rollback. Allow the
    // host I/O to finish before advancing only the widget binding's fake clock.
    final deadline = Stopwatch()..start();
    while (!done() && deadline.elapsed < const Duration(seconds: 10)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(
      done(),
      isTrue,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .join(' | '),
    );
  }

  Future<void> pick(WidgetTester tester, bool entry, String name) async {
    final field = keyed(
      entry ? 'profile-chain-pre-picker' : 'profile-chain-exit-picker',
    );
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    final node = find
        .descendant(of: find.byType(SwitchCard), matching: find.text(name))
        .last;
    await tester.ensureVisible(node);
    await tester.tap(node);
    await tester.pumpAndSettle();
  }

  for (final scene in [
    (
      name: 'phone-320',
      size: const Size(320, 740),
      scale: 1.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'phone-360',
      size: const Size(360, 800),
      scale: 1.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'phone-430',
      size: const Size(430, 900),
      scale: 1.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'tablet',
      size: const Size(800, 1000),
      scale: 1.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'large-type-320',
      size: const Size(320, 740),
      scale: 2.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'large-type-desktop',
      size: const Size(1000, 800),
      scale: 2.0,
      locale: const Locale('en'),
    ),
    (
      name: 'small-window',
      size: const Size(640, 480),
      scale: 1.0,
      locale: const Locale('en'),
    ),
    (
      name: 'short-window',
      size: const Size(360, 300),
      scale: 1.0,
      locale: const Locale('zh', 'CN'),
    ),
    (
      name: 'phone-english',
      size: const Size(390, 844),
      scale: 1.0,
      locale: const Locale('en'),
    ),
  ]) {
    testWidgets('adaptive ${scene.name}', (tester) async {
      await open(
        tester,
        size: scene.size,
        textScale: scene.scale,
        locale: scene.locale,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(getSave()).bottom,
        lessThanOrEqualTo(scene.size.height - 8),
      );
      expect(getSave().hitTestable(), findsOneWidget);
      await capture(tester, scene.name);
      final exit = keyed('profile-chain-exit-picker');
      await tester.ensureVisible(exit);
      expect(exit.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('long names wrap with full accessible tooltips', (tester) async {
    const longName =
        '日本 · 东京家庭宽带出口 · IPv6 · 高级线路 2026 Special Extended Subscription Node';
    (core.source['proxies'] as List).add({
      'name': longName,
      'type': 'socks5',
      'server': 'long.invalid',
      'port': 443,
    });
    await profileChainManager.updateChain(
      _profile.id,
      (c) => c.copyWith(landingProxy: longName),
      save: false,
      reloadCore: false,
    );
    await open(
      tester,
      profile: _profile.copyWith(
        label: '常用订阅与私人家庭网络 · Asia Pacific Long Subscription Label 2026',
      ),
    );
    expect(find.byTooltip(longName), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await capture(tester, 'long-names');
  });

  testWidgets(
    'keyboard safe area keeps actions visible and inputs scrollable',
    (tester) async {
      await profileChainManager.updateChain(
        _profile.id,
        (c) => c.copyWith(preProxy: 'Missing node'),
        save: false,
        reloadCore: false,
      );
      await open(
        tester,
        insets: const EdgeInsets.only(bottom: 300),
        safe: const EdgeInsets.only(top: 24, bottom: 24),
      );
      final field = keyed('profile-chain-pre-name');
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(tester.getRect(getSave()).bottom, lessThan(544));
      expect(find.text(appLocalizations.cancel).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'keyboard-safe-area');
    },
  );

  testWidgets(
    'disable retains selection and cancel leaves saved state intact',
    (tester) async {
      await open(tester);
      await tester.tap(keyed('profile-chain-enable'));
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.profileChainDisabledHint),
        findsOneWidget,
      );
      expect(find.text(_entry), findsOneWidget);
      expect(profileChainManager.getChain(_profile.id).enable, isTrue);
      await capture(tester, 'disabled');
      await tester.tap(find.text(appLocalizations.cancel));
      await tester.pumpAndSettle();
      expect(profileChainManager.getChain(_profile.id).enable, isTrue);
      expect(profileChainManager.getChain(_profile.id).landingProxy, _exit);
    },
  );

  testWidgets('both picker selections only edit draft and save persists both', (
    tester,
  ) async {
    await open(tester);
    await pick(tester, true, '美国 · Seattle');
    await pick(tester, false, _entry);
    expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
    expect(find.text(appLocalizations.profileChainUnsaved), findsOneWidget);
    expect(find.text('美国 · Seattle'), findsNWidgets(2));
    await tester.runAsync(() async {
      await tester.tap(getSave());
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitFor(
      tester,
      () => find.byType(ProfileChainDialog).evaluate().isEmpty,
    );
    expect(profileChainManager.getChain(_profile.id).preProxy, '美国 · Seattle');
    expect(profileChainManager.getChain(_profile.id).landingProxy, _entry);
    expect(
      File(ProfileChainManager.configFilePathOverride!).existsSync(),
      isTrue,
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('DEMO_DATA · Open editor'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    expect(find.text('美国 · Seattle'), findsNWidgets(2));
    expect(find.text(appLocalizations.profileChainUnsaved), findsNothing);
  });

  testWidgets(
    'missing node blocks enabling but allows disabling without data loss',
    (tester) async {
      await profileChainManager.updateChain(
        _profile.id,
        (c) => c.copyWith(preProxy: 'Missing node'),
        save: false,
        reloadCore: false,
      );
      await open(tester);
      expect(saveButton(tester).onPressed, isNull);
      expect(find.text(appLocalizations.profileChainMissingNode), findsWidgets);
      expect(find.text(appLocalizations.chainNodeLocal), findsNothing);
      await capture(tester, 'missing-node');
      await tester.tap(keyed('profile-chain-enable'));
      await tester.pumpAndSettle();
      expect(saveButton(tester).onPressed, isNotNull);
      await tester.runAsync(() async {
        await tester.tap(getSave());
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await waitFor(
        tester,
        () => find.byType(ProfileChainDialog).evaluate().isEmpty,
      );
      expect(profileChainManager.getChain(_profile.id).enable, isFalse);
      expect(
        profileChainManager.getChain(_profile.id).preProxy,
        'Missing node',
      );
    },
  );

  testWidgets(
    'provider unresolved names remain editable and use deferred validation',
    (tester) async {
      core.source['proxy-providers'] = {
        'provider': {'type': 'http', 'url': 'https://provider.invalid/list'},
      };
      await profileChainManager.updateChain(
        _profile.id,
        (c) => c.copyWith(preProxy: 'Provider node'),
        save: false,
        reloadCore: false,
      );
      await open(tester);
      expect(
        find.text(appLocalizations.profileChainDeferredNode),
        findsOneWidget,
      );
      expect(saveButton(tester).onPressed, isNotNull);
      expect(core.reads, 1);
      await capture(tester, 'dynamic-source');
    },
  );

  testWidgets('cycle shows an error route and cannot save', (tester) async {
    (core.source['proxies'] as List).first['dialer-proxy'] = _exit;
    (core.source['proxies'] as List)[1]['dialer-proxy'] = _entry;
    await open(tester);
    expect(find.text(appLocalizations.profileChainInvalidPath), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
    expect(find.text(appLocalizations.chainNodeLocal), findsNothing);
    expect((core.source['proxies'] as List)[1]['dialer-proxy'], _entry);
    await capture(tester, 'cycle-error');
  });

  testWidgets('empty selection and empty source show honest state', (
    tester,
  ) async {
    core.source = {'proxies': [], 'proxy-groups': []};
    await profileChainManager.updateChain(
      _profile.id,
      (_) => ProfileChainConfig(profileId: _profile.id),
      save: false,
      reloadCore: false,
    );
    await open(tester);
    expect(find.text(appLocalizations.profileChainEmpty), findsOneWidget);
    expect(find.text(_entry), findsNothing);
    expect(saveButton(tester).onPressed, isNotNull);
    await capture(tester, 'empty');
  });

  testWidgets('load failure can retry without changing draft', (tester) async {
    core.readError = true;
    await open(tester);
    expect(find.textContaining('profile read failed'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
    await capture(tester, 'read-error');
    core.readError = false;
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.retry));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNotNull);
    expect(find.text(_entry), findsNWidgets(2));
  });

  testWidgets(
    'save awaits ACK prevents duplicate submit and blocks dismissal',
    (tester) async {
      await open(tester);
      final response = Completer<void>();
      var calls = 0;
      ProfileChainManager.coreRunningOverride = true;
      ProfileChainManager.coreConfigReloadOverride = () {
        calls++;
        return response.future;
      };
      final save = saveButton(tester).onPressed!;
      await tester.runAsync(() async {
        save();
        save();
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await waitFor(tester, () => calls == 1);
      expect(saveButton(tester).onPressed, isNull);
      expect(find.text(appLocalizations.profileChainSaving), findsOneWidget);
      await capture(tester, 'saving');
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(ProfileChainDialog), findsOneWidget);
      response.complete();
      await waitFor(
        tester,
        () => find.byType(ProfileChainDialog).evaluate().isEmpty,
      );
      expect(calls, 1);
    },
  );

  testWidgets('apply rejection rolls back and shows inline retryable failure', (
    tester,
  ) async {
    await open(tester);
    await pick(tester, true, '美国 · Seattle');
    ProfileChainManager.coreRunningOverride = true;
    var reloads = 0;
    ProfileChainManager.coreConfigReloadOverride = () async {
      reloads++;
      if (profileChainManager.getChain(_profile.id).preProxy != _entry) {
        throw StateError('DEMO_DATA rejected');
      }
    };
    await tester.runAsync(() async {
      await tester.tap(getSave());
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitFor(
      tester,
      () => reloads == 2 && saveButton(tester).onPressed != null,
    );
    expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
    expect(
      find.text(
        appLocalizations.domainConfigRestored(appLocalizations.proxyChains),
      ),
      findsOneWidget,
    );
    await capture(tester, 'save-error');
    ProfileChainManager.coreConfigReloadOverride = () async {};
    await tester.runAsync(() async {
      await tester.tap(getSave());
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitFor(
      tester,
      () => find.byType(ProfileChainDialog).evaluate().isEmpty,
    );
    expect(profileChainManager.getChain(_profile.id).preProxy, '美国 · Seattle');
  });

  testWidgets('apply error at large text keeps recovery actions visible', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 520), textScale: 2);
    ProfileChainManager.coreRunningOverride = true;
    var reloads = 0;
    ProfileChainManager.coreConfigReloadOverride = () async {
      if (++reloads == 1) {
        throw StateError(
          List.filled(12, 'DEMO_DATA invalid node binding').join(' '),
        );
      }
    };
    await tester.runAsync(() async {
      await tester.tap(getSave());
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitFor(
      tester,
      () => reloads == 2 && saveButton(tester).onPressed != null,
    );
    expect(tester.takeException(), isNull);
    expect(
      find.text(
        appLocalizations.domainConfigRestored(appLocalizations.proxyChains),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('invalid node binding'), findsNothing);
    expect(getSave().hitTestable(), findsOneWidget);
    expect(find.text(appLocalizations.cancel).hitTestable(), findsOneWidget);
    await tester.pumpAndSettle();
    await capture(tester, 'long-error-large-type');
  });

  testWidgets('help button does not open node picker', (tester) async {
    await open(tester);
    final info = keyed('profile-chain-pre-help');
    await tester.ensureVisible(info);
    await tester.tap(info);
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.preProxySectionDesc), findsOneWidget);
    expect(find.byType(SwitchCard), findsNothing);
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
  });

  testWidgets('late picker callback cannot edit a different profile', (
    tester,
  ) async {
    final profile = ValueNotifier(_profile);
    addTearDown(profile.dispose);
    await open(tester, editingProfile: profile);
    await tester.ensureVisible(keyed('profile-chain-pre-picker'));
    await tester.tap(keyed('profile-chain-pre-picker'));
    await tester.pumpAndSettle();
    final callback = tester
        .widget<SwitchCard>(find.byType(SwitchCard))
        .onSelect!;
    profile.value = _profile.copyWith(
      id: 'other-profile',
      label: 'Other profile',
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await callback('美国 · Seattle', 'GLOBAL');
    Navigator.of(tester.element(find.byType(SwitchCard))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Other profile'), findsOneWidget);
    expect(find.text('美国 · Seattle'), findsNothing);
    expect(profileChainManager.getChain('other-profile').preProxy, isNull);
  });

  testWidgets('closing during a pending read ignores its late result', (
    tester,
  ) async {
    core.pending = Completer<Result>();
    await open(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(keyed('profile-chain-close'));
    await tester.pump(const Duration(milliseconds: 300));
    core.pending!.complete(Result.success(core.source));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileChainDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resize changes layout without reloading or discarding draft', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1100, 700);
    await tester.pumpAndSettle();
    final left = tester.getRect(keyed('profile-chain-pre-picker'));
    final right = tester.getRect(keyed('profile-chain-exit-picker'));
    expect(left.top, right.top);
    expect(left.right, lessThan(right.left));
    expect(core.reads, 1);
    expect(find.text(appLocalizations.profileChainInactive), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme and language changes retain the active draft', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pumpAndSettle();
    await open(
      tester,
      brightness: Brightness.light,
      locale: const Locale('en'),
      showEditor: false,
    );
    expect(core.reads, 1);
    expect(find.text(appLocalizations.profileChainInactive), findsOneWidget);
    expect(find.text(appLocalizations.profileChainUnsaved), findsOneWidget);
    expect(profileChainManager.getChain(_profile.id).enable, isTrue);
    expect(
      Theme.of(tester.element(keyed('profile-chain-preview'))).brightness,
      Brightness.light,
    );
    expect(tester.takeException(), isNull);
    await capture(tester, 'theme-language-change');
  });

  void addLargeNodeSet() {
    core.source['proxies'] = <Map<String, dynamic>>[
      ...(core.source['proxies'] as List).cast<Map<String, dynamic>>(),
      for (var i = 0; i < 2000; i++)
        {
          'name': 'DEMO_DATA node $i',
          'type': 'socks5',
          'server': 'example.invalid',
          'port': 1080,
        },
    ];
  }

  testWidgets('large draft checks keep editing responsive and use latest draft', (
    tester,
  ) async {
    addLargeNodeSet();
    await open(tester);
    expect(find.text(appLocalizations.checking), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
    final response = Stopwatch()..start();
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pump();
    response.stop();
    expect(find.text(appLocalizations.profileChainInactive), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);
    // Turning back on while the first check runs keeps one latest draft.
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pump();
    await waitFor(tester, () => saveButton(tester).onPressed != null);
    expect(find.text(appLocalizations.profileChainInactive), findsNothing);
    expect(find.text(_entry), findsNWidgets(2));
    expect(core.reads, 1);
    expect(tester.takeException(), isNull);
    // Diagnostic timing only; not a device frame-rate benchmark.
    // ignore: avoid_print
    print(
      'DEMO_DATA 2003-node toggle feedback: ${response.elapsedMicroseconds / 1000} ms (Flutter test debug)',
    );
  });

  testWidgets('late large validation error cannot overwrite a disabled draft', (
    tester,
  ) async {
    addLargeNodeSet();
    (core.source['proxies'] as List).first['dialer-proxy'] = _exit;
    (core.source['proxies'] as List)[1]['dialer-proxy'] = _entry;
    await open(tester);
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.profileChainInvalidPath), findsNothing);
    expect(saveButton(tester).onPressed, isNotNull);
    await tester.runAsync(() => tester.tap(keyed('profile-chain-enable')));
    await tester.pump();
    await waitFor(
      tester,
      () => find
          .text(appLocalizations.profileChainInvalidPath)
          .evaluate()
          .isNotEmpty,
    );
    expect(saveButton(tester).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion idles without polling or background frames', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, reduceMotion: true);
    final reads = core.reads;
    await tester.tap(keyed('profile-chain-enable'));
    await tester.pump();
    expect(
      find.ancestor(
        of: keyed('profile-chain-preview'),
        matching: find.byType(AnimatedSize),
      ),
      findsNothing,
    );
    // Native switch/ink feedback is owned by Flutter. The route has no custom
    // motion under reduced motion, and no recurring work after tap feedback.
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(minutes: 1));
    expect(core.reads, reads);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'closing a large draft ignores background validation completion',
    (tester) async {
      addLargeNodeSet();
      await open(tester);
      await tester.tap(find.text(appLocalizations.cancel));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.pump();
      expect(find.byType(ProfileChainDialog), findsNothing);
      expect(core.reads, 1);
      expect(tester.takeException(), isNull);
      expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
    },
  );

  testWidgets('desktop keyboard focus and escape cancel the draft', (
    tester,
  ) async {
    await open(tester, platform: 'windows', size: const Size(1280, 800));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileChainDialog), findsNothing);
  });

  testWidgets('interactive targets have labels and phone sized hit areas', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (final key in [
      'profile-chain-close',
      'profile-chain-save',
      'profile-chain-pre-help',
      'profile-chain-exit-help',
      'profile-chain-pre-picker',
      'profile-chain-exit-picker',
    ]) {
      final finder = keyed(key);
      await tester.ensureVisible(finder);
      expect(
        tester.getSize(finder).height,
        greaterThanOrEqualTo(48),
        reason: key,
      );
      expect(
        tester.getSize(finder).width,
        greaterThanOrEqualTo(48),
        reason: key,
      );
    }
    expect(find.bySemanticsLabel(RegExp('前置代理')), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'policy and WARP options use existing picker and truthful metadata',
    (tester) async {
      await tester.runAsync(
        () => warpManager.updateConfig(
          (c) => c.copyWith(privateKey: 'fixture-key'),
          reloadCore: false,
        ),
      );
      addTearDown(
        () => warpManager.updateConfig(
          (_) => const WarpConfig(),
          reloadCore: false,
        ),
      );
      await open(tester);
      await pick(tester, true, '亚洲入口');
      expect(find.text(appLocalizations.profileChainPolicy), findsOneWidget);
      await pick(tester, false, 'WARP 出口');
      expect(find.text('WireGuard · WARP'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(saveButton(tester).onPressed, isNotNull);
      await capture(tester, 'policy-warp');
    },
  );

  for (final style in FluxoraSurfaceStyle.values) {
    testWidgets('material ${style.name} keeps readable actions and path', (
      tester,
    ) async {
      await open(tester, material: style);
      expect(tester.takeException(), isNull);
      expect(getSave().hitTestable(), findsOneWidget);
      await capture(tester, 'material-${style.name}');
    });
  }

  testWidgets(
    'global generated WARP stays selectable before runtime injection',
    (tester) async {
      await tester.runAsync(
        () => warpManager.updateConfig(
          (c) => c.copyWith(enable: true, privateKey: 'fixture-key'),
          reloadCore: false,
        ),
      );
      addTearDown(
        () => warpManager.updateConfig(
          (_) => const WarpConfig(),
          reloadCore: false,
        ),
      );
      final name = warpManager.config.proxyName;
      await profileChainManager.updateChain(
        _profile.id,
        (c) => c.copyWith(preProxy: name),
        save: false,
        reloadCore: false,
      );
      await open(tester);
      expect(find.text(name), findsNWidgets(2));
      expect(saveButton(tester).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('profile refresh retains draft and flags removed bindings', (
    tester,
  ) async {
    final profile = ValueNotifier(_profile);
    addTearDown(profile.dispose);
    await open(tester, editingProfile: profile);
    await pick(tester, true, '美国 · Seattle');
    (core.source['proxies'] as List).removeWhere(
      (p) => p['name'] == '美国 · Seattle',
    );
    profile.value = _profile.copyWith(lastUpdateDate: DateTime(2026, 12, 8));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
    expect(find.text('美国 · Seattle'), findsNWidgets(2));
    expect(find.text(appLocalizations.profileChainMissingNode), findsWidgets);
    expect(saveButton(tester).onPressed, isNull);
    expect(profileChainManager.getChain(_profile.id).preProxy, _entry);
    expect(core.reads, 2);
  });

  testWidgets('motion can be interrupted and settles on the final selection', (
    tester,
  ) async {
    await open(tester);
    await capture(tester, 'motion/frame-00');
    final toggle = keyed('profile-chain-enable');
    await tester.tap(toggle);
    await tester.pump();
    for (var i = 1; i <= 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (i == 3) {
        await tester.tap(toggle);
        await tester.pump();
      }
      await capture(tester, 'motion/frame-${i.toString().padLeft(2, '0')}');
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.text(_entry), findsNWidgets(2));
    expect(find.text(appLocalizations.profileChainInactive), findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
