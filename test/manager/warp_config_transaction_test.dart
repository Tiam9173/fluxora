import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/atomic_config_storage.dart';

import '../support/temp_dir_cleanup.dart';

class _RunningCore extends Fake implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => true;
}

void main() {
  final manager = WarpManager();
  late Directory tmp;
  late String path;
  late ClashHandlerInterface original;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fluxora_warp_transaction_');
    path = '${tmp.path}/warp.json';
    WarpManager.configFilePathOverride = path;
    original = clashCore.clashInterface;
    clashCore.clashInterface = _RunningCore();
    WarpManager.coreConfigReloadOverride = () async {};
    await manager.updateConfig(
      (_) => const WarpConfig(enable: true),
      reloadCore: false,
    );
  });

  tearDown(() async {
    clashCore.clashInterface = original;
    WarpManager.coreConfigReloadOverride = null;
    WarpManager.configFilePathOverride = null;
    await deleteTempDirWithRetry(tmp);
  });

  test(
    'rejected runtime config restores memory, disk and previous runtime',
    () async {
      final applied = <int>[];
      final before = manager.config.mtu;
      WarpManager.coreConfigReloadOverride = () async {
        applied.add(manager.config.mtu);
        if (manager.config.mtu == 1400) throw StateError('runtime rejected');
      };
      await expectLater(manager.setMtu(1400), throwsStateError);
      expect(manager.config.mtu, before);
      expect((await AtomicConfigStorage(path).load())!['mtu'], before);
      expect(applied, [1400, before]);
      await manager.setPort(500);
      expect(manager.config.port, 500);
    },
  );

  test(
    'a subscription group survives a rejected WARP exit group toggle',
    () async {
      await manager.updateConfig(
        (_) => const WarpConfig(
          enable: true,
          privateKey: 'fixture',
          routingMode: WarpRoutingMode.direct,
          dedicatedGroupName: 'Office',
          injectionGroupsByProfile: {'work': []},
        ),
        reloadCore: false,
      );
      final raw = <String, dynamic>{
        'proxy-groups': [
          {
            'name': 'Office',
            'type': 'select',
            'proxies': ['REJECT'],
          },
        ],
        'rules': ['MATCH,Office'],
      };
      final applied = <bool>[];
      WarpManager.coreConfigReloadOverride = () async {
        applied.add(manager.config.createDedicatedGroup);
        manager.applyToClashConfig(raw, profileId: 'work');
      };
      await manager.setCreateDedicatedGroup(false);
      expect(
        (await AtomicConfigStorage(path).load())!['createDedicatedGroup'],
        isFalse,
      );
      await expectLater(
        manager.setCreateDedicatedGroup(true),
        throwsFormatException,
      );
      expect(applied, [false, true, false]);
      expect(manager.config.createDedicatedGroup, isFalse);
      expect(
        (await AtomicConfigStorage(path).load())!['createDedicatedGroup'],
        isFalse,
      );
      expect((raw['proxy-groups'] as List).single['proxies'], ['REJECT']);
      expect(raw['rules'], contains('MATCH,Office'));
    },
  );

  test('concurrent edits publish and persist in request order', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    var reloads = 0;
    WarpManager.coreConfigReloadOverride = () async {
      if (++reloads == 1) {
        entered.complete();
        await release.future;
      }
    };
    var notifications = 0;
    void listener() => notifications++;
    manager.addListener(listener);
    try {
      final first = manager.setMtu(1400);
      await entered.future;
      final second = manager.setPort(500);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 1);
      expect(manager.isApplying, isTrue);
      release.complete();
      await Future.wait([first, second]);
      expect(manager.config.mtu, 1400);
      expect(manager.config.port, 500);
      final disk = (await AtomicConfigStorage(path).load())!;
      expect(disk['mtu'], 1400);
      expect(disk['port'], 500);
    } finally {
      if (!release.isCompleted) release.complete();
      manager.removeListener(listener);
    }
  });

  test(
    'provider hop selection applies and missing hop restores the route',
    () async {
      await manager.updateConfig(
        (_) => const WarpConfig(
          enable: true,
          privateKey: 'fixture',
          defaultDialerProxy: 'Entry',
        ),
        reloadCore: false,
      );
      final applied = <String>[];
      WarpManager.coreConfigReloadOverride = () async {
        final raw = <String, dynamic>{
          'proxy-providers': {
            'source': {
              'type': 'inline',
              'payload': [
                for (final name in ['Entry', 'Exit'])
                  {
                    'name': name,
                    'type': 'socks5',
                    'server': '127.0.0.1',
                    'port': 1080,
                  },
              ],
            },
          },
          'proxy-groups': [
            {
              'name': 'Main',
              'type': 'select',
              'use': ['source'],
            },
          ],
        };
        await bindProviderRouteNodes(
          raw,
          [manager.config.defaultDialerProxy],
          (source) async =>
              (source['payload'] as List).cast<Map<String, dynamic>>(),
        );
        manager.applyToClashConfig(raw);
        applied.add((raw['proxies'] as List).single['dialer-proxy']);
      };
      await manager.setDefaultDialer('Exit');
      expect(applied, ['Exit']);
      await expectLater(
        manager.setDefaultDialer('Missing'),
        throwsFormatException,
      );
      expect(applied, ['Exit', 'Exit']);
      expect(manager.config.defaultDialerProxy, 'Exit');
      expect(
        (await AtomicConfigStorage(path).load())!['defaultDialerProxy'],
        'Exit',
      );
    },
  );
  test('disabled WARP edits persist without a runtime reload', () async {
    await manager.updateConfig(
      (c) => c.copyWith(enable: false),
      reloadCore: false,
    );
    var reloads = 0;
    WarpManager.coreConfigReloadOverride = () async {
      reloads++;
    };
    await manager.setDefaultDialer('Entry');
    expect(manager.config.defaultDialerProxy, 'Entry');
    expect(
      (await AtomicConfigStorage(path).load())!['defaultDialerProxy'],
      'Entry',
    );
    expect(reloads, 0);
  });
  test(
    'profile WARP hop applies identity changes while global WARP is disabled',
    () async {
      final oldConfig = globalState.config;
      addTearDown(() {
        globalState.config = oldConfig;
      });
      globalState.config = const Config(
        themeProps: ThemeProps(),
        currentProfileId: 'warp-hop',
      );
      await profileChainManager.updateChain(
        'warp-hop',
        (c) => c.copyWith(preProxy: ProfileChainConfig.warpEntry),
        reloadCore: false,
        save: false,
      );
      await manager.updateConfig(
        (c) => c.copyWith(enable: false),
        reloadCore: false,
      );
      var reloads = 0;
      WarpManager.coreConfigReloadOverride = () async {
        reloads++;
      };
      await manager.setMtu(1360);
      expect(reloads, 1);
    },
  );
}
