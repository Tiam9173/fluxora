import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/chain_proxy_view.dart';
import 'package:fluxora/views/proxies/injection_groups.dart';
import 'package:fluxora/views/proxies/warp_view.dart';

import '../../support/l10n_acceptance_fonts.dart';
import '../../support/l10n_page_harness.dart';
import '../../support/phase_acceptance.dart';

class _ProfileCore extends Fake implements ClashHandlerInterface {
  final reads = <String>[];
  final providerReads = <Map>[];
  List<Map<String, String>>? providerNodes;
  bool missingCache = false;
  Completer<void>? pending;
  bool failRead = false;

  @override
  bool get hasLiveProcess => false;

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.readProviderNodes);
    providerReads.add(jsonDecode(data as String) as Map);
    if (missingCache) return Result.error('synthetic cache error') as T;
    return Result.success(providerNodes!) as T;
  }

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    reads.add(path);
    if (failRead) return Result.error('synthetic source detail');
    if (pending case final read?) {
      pending = null;
      await read.future;
    }
    return Result.success(<String, dynamic>{
      if (providerNodes != null)
        'proxy-providers': {
          'Airport': {
            'type': 'http',
            'url': 'https://fixture.invalid/provider',
            'filter': '^Remote',
          },
        },
      'proxies': [
        {'name': 'Entry', 'type': 'vless'},
      ],
      'proxy-groups': [
        for (final name in ['节点选择', '流媒体', '工作', 'GLOBAL', '前置子组', '隐藏'])
          {
            'name': name,
            'type': 'select',
            if (name == '隐藏') 'hidden': true,
            'proxies': ['Entry'],
          },
        {
          'name': '前置组',
          'type': 'select',
          'proxies': ['前置子组'],
        },
        {
          'name': '测速',
          'type': 'url-test',
          'proxies': ['Entry'],
        },
      ],
      'rule': ['MATCH,节点选择'],
    });
  }
}

void main() {
  PhaseAcceptanceBinding();
  late Directory temp;
  late ClashHandlerInterface previous;
  late _ProfileCore core;

  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
    await (FontLoader(
      'Twemoji',
    )..addFont(rootBundle.load('assets/fonts/Twemoji.Mozilla.ttf'))).load();
    await appPath.homeDirPath;
    await Preferences().isInit;
    temp = await Directory.systemTemp.createTemp('fluxora_injection_ui_');
    ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
    ChainProxyManager.fallbackPoolFilePathOverride = '${temp.path}/pool.json';
    ChainProxyManager.reliabilityStatsFilePathOverride =
        '${temp.path}/stats.json';
    ChainProxyManager.coreRunningOverride = false;
    ChainProxyManager.capabilityProbeSourceOverride = const [];
    WarpManager.configFilePathOverride = '${temp.path}/warp.json';
    previous = clashCore.clashInterface;
    await chainProxyManager.init();
    await warpManager.init();
  });

  setUp(() async {
    resetPhaseAcceptance();
    clashCore.clashInterface = core = _ProfileCore();
    globalState.config = globalState.config.copyWith(
      currentProfileId: 'home',
      profiles: const [
        Profile(id: 'home', label: '日常订阅', autoUpdateDuration: Duration.zero),
        Profile(id: 'work', label: '公司订阅', autoUpdateDuration: Duration.zero),
      ],
    );
    await chainProxyManager.updateConfig(
      (_) => const ChainProxyConfig(defaultDialerProxy: '前置组'),
      reloadCore: false,
    );
    await warpManager.updateConfig(
      (_) => const WarpConfig(
        defaultDialerProxy: '前置组',
        injectionGroupsByProfile: {
          'home': ['已移除的组', '工作'],
          'work': ['节点选择'],
        },
      ),
      reloadCore: false,
    );
  });

  tearDownAll(() async {
    clashCore.clashInterface = previous;
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    WarpManager.configFilePathOverride = null;
    await temp.delete(recursive: true);
  });

  final tile = find.byType(InjectionGroupsTile);
  Future<void> startRead(WidgetTester tester) async {
    await tester.ensureVisible(tile);
    await tester.runAsync(() async {
      await tester.tap(
        find.descendant(
          of: tile,
          matching: find.text(appLocalizations.injectionGroups),
        ),
      );
      await Future<void>.delayed(Duration.zero);
    });
  }

  Future<void> open(WidgetTester tester) async {
    await startRead(tester);
    await tester.pumpAndSettle();
  }

  Future<void> persist(
    WidgetTester tester,
    Finder control, {
    bool warp = false,
  }) async {
    await tester.runAsync(() async {
      await tester.tap(control);
      // Wait behind the tap's save on the real manager queue.
      if (warp) {
        await warpManager.updateConfig((c) => c, reloadCore: false);
      } else {
        await chainProxyManager.updateConfig((c) => c, reloadCore: false);
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets(
    'chain picker commits only selected safe groups and preserves the master switch',
    (tester) async {
      await pumpL10nPage(
        tester,
        const ChainProxyView(),
        locale: const Locale('zh', 'CN'),
        brightness: Brightness.dark,
        scale: 1,
      );
      expect(core.reads, isEmpty);
      await open(tester);
      expect(core.reads.single, endsWith('home.yaml'));
      expect(find.byType(BottomSheet), findsOneWidget);
      for (final name in ['前置组', '前置子组', '测速', '隐藏', 'GLOBAL']) {
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text(name),
          ),
          findsNothing,
        );
      }
      await tester.tap(find.text('流媒体'));
      await tester.tap(find.text('工作'));
      await tester.pumpAndSettle();
      await captureL10nPage(tester, 'chain-picker-mobile');
      await persist(tester, find.text(appLocalizations.confirm));
      expect(chainProxyManager.config.injectionGroupsByProfile['home'], [
        '流媒体',
        '工作',
      ]);
      expect(find.textContaining('自定义 (2)'), findsOneWidget);
      await captureL10nPage(tester, 'chain-settings-mobile');
      final toggle = find.descendant(of: tile, matching: find.byType(Switch));
      await persist(tester, toggle);
      expect(chainProxyManager.config.autoInjectGroups, isFalse);
      await persist(tester, toggle);
      expect(chainProxyManager.config.injectionGroupsByProfile['home'], [
        '流媒体',
        '工作',
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'WARP exit group is independent of targets and survives mode changes',
    (tester) async {
      await pumpL10nPage(
        tester,
        const WarpView(),
        locale: const Locale('zh', 'CN'),
        brightness: Brightness.dark,
        width: 390,
        scale: 1,
      );
      final toggle = find.byKey(const ValueKey('warp-dedicated-group'));
      final bindings = warpManager.config.injectionGroupsByProfile;
      await Scrollable.ensureVisible(tester.element(toggle), alignment: .45);
      await tester.pumpAndSettle();
      expect(toggle.hitTestable(), findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      await persist(tester, toggle, warp: true);
      expect(warpManager.config.createDedicatedGroup, isFalse);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(warpManager.config.injectionGroupsByProfile, bindings);
      await captureL10nPage(tester, 'warp-group-off-mobile');
      await tester.runAsync(
        () => warpManager.setRoutingMode(WarpRoutingMode.proxyOverWarp),
      );
      await tester.pumpAndSettle();
      expect(toggle, findsNothing);
      expect(tile, findsOneWidget);
      await tester.runAsync(
        () => warpManager.setRoutingMode(WarpRoutingMode.direct),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      await tester.ensureVisible(toggle);
      await persist(tester, toggle, warp: true);
      expect(warpManager.config.createDedicatedGroup, isTrue);
      expect(warpManager.config.injectionGroupsByProfile, bindings);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'WARP shows retired targets and keeps empty, cancelled and automatic distinct',
    (tester) async {
      await pumpL10nPage(
        tester,
        const WarpView(),
        locale: const Locale('zh', 'CN'),
        width: 1000,
        scale: 1,
      );
      final toggle = find.byKey(const ValueKey('warp-dedicated-group'));
      await Scrollable.ensureVisible(tester.element(toggle), alignment: .45);
      await tester.pumpAndSettle();
      expect(toggle.hitTestable(), findsOneWidget);
      await captureL10nPage(tester, 'warp-group-on-desktop');
      await open(tester);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(appLocalizations.domainUnavailable), findsOneWidget);
      await captureL10nPage(tester, 'warp-picker-desktop');
      await tester.tap(find.text('已移除的组'));
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(warpManager.config.injectionGroupsByProfile['home'], [
        '已移除的组',
        '工作',
      ]);
      await open(tester);
      await tester.tap(find.text('已移除的组'));
      await tester.tap(find.text('工作'));
      await persist(tester, find.text(appLocalizations.confirm), warp: true);
      expect(warpManager.config.injectionGroupsByProfile['home'], isEmpty);
      expect(
        find.textContaining(appLocalizations.injectionNone),
        findsOneWidget,
      );
      await open(tester);
      await persist(
        tester,
        find.text(appLocalizations.injectionAuto),
        warp: true,
      );
      expect(warpManager.config.injectionGroupsByProfile, {
        'work': ['节点选择'],
      });
      await captureL10nPage(tester, 'warp-settings-desktop');
      expect(tester.takeException(), isNull);
    },
  );

  for (final warp in [false, true]) {
    testWidgets(
      '${warp ? 'WARP' : 'chain'} excludes provider hop dependencies and lets stale hops be repaired',
      (tester) async {
        core.providerNodes = [
          {'name': 'Remote A', 'dialer-proxy': 'Remote B'},
          {'name': 'Remote B', 'dialer-proxy': '前置组'},
        ];
        await tester.runAsync(() async {
          if (warp) {
            await warpManager.updateConfig(
              (_) => const WarpConfig(defaultDialerProxy: 'Remote A'),
              reloadCore: false,
            );
          } else {
            await chainProxyManager.updateConfig(
              (_) => const ChainProxyConfig(defaultDialerProxy: 'Remote A'),
              reloadCore: false,
            );
          }
        });
        await pumpL10nPage(
          tester,
          warp
              ? const InjectionGroupsTile.warp()
              : const InjectionGroupsTile.chain(),
        );
        await open(tester);
        final request = core.providerReads.single;
        expect(request['type'], 'file');
        expect(request['path'], contains('home'));
        expect(request['filter'], '^Remote');
        expect(find.text('前置组'), findsNothing);
        expect(find.text('前置子组'), findsNothing);
        expect(find.text('Remote A'), findsNothing);
        expect(find.text('工作'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        core.missingCache = true;
        await open(tester);
        expect(find.text('工作'), findsOneWidget);
        expect(find.textContaining('synthetic cache error'), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        core.missingCache = false;
        core.providerNodes = [];
        await open(tester);
        expect(find.text('前置组'), findsOneWidget);
        expect(core.providerReads, hasLength(3));
        expect(core.providerReads.map((r) => r['type']), everyElement('file'));
        await tester.tap(find.text('工作'));
        await persist(tester, find.text(appLocalizations.confirm), warp: warp);
        final targets = warp
            ? warpManager.config.injectionGroupsByProfile
            : chainProxyManager.config.injectionGroupsByProfile;
        expect(targets['home'], ['工作']);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a read failure is recoverable and confirming keeps auto', (
    tester,
  ) async {
    await pumpL10nPage(tester, const InjectionGroupsTile.chain());
    core.failRead = true;
    await open(tester);
    expect(
      find.text(appLocalizations.uiCannotReadSavedConfiguration),
      findsOneWidget,
    );
    expect(find.textContaining('synthetic source detail'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    core.failRead = false;
    await open(tester);
    await persist(tester, find.text(appLocalizations.confirm));
    expect(core.reads, hasLength(2));
    expect(chainProxyManager.config.injectionGroupsByProfile, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile changes discard pending reads and staged choices', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      const InjectionGroupsTile.chain(),
      width: 320,
      scale: 1.6,
    );
    final container = ProviderScope.containerOf(
      tester.element(tile),
      listen: false,
    );
    final read = core.pending = Completer<void>();
    await startRead(tester);
    await tester.pump();
    expect(core.reads, hasLength(1));
    container.read(currentProfileIdProvider.notifier).value = 'work';
    await tester.runAsync(() async {
      read.complete();
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.textContaining('公司订阅'), findsOneWidget);
    await open(tester);
    expect(core.reads.last, endsWith('work.yaml'));
    await tester.enterText(
      find.byKey(const ValueKey('choice-picker-search')),
      '流媒',
    );
    await tester.pumpAndSettle();
    expect(find.text('工作'), findsNothing);
    await tester.tap(find.text('流媒体'));
    container.read(currentProfileIdProvider.notifier).value = 'home';
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pumpAndSettle();
    expect(chainProxyManager.config.injectionGroupsByProfile, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
