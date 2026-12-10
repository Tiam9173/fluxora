import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/state.dart';

import '../support/temp_dir_cleanup.dart';

void main() {
  final manager = ProfileChainManager();
  late Directory temp;
  late String path;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('fluxora_profile_chain_');
    path = '${temp.path}/chains.json';
    ProfileChainManager.configFilePathOverride = path;
    ProfileChainManager.coreRunningOverride = true;
    ProfileChainManager.coreConfigReloadOverride = () async {};
    globalState.config = const Config(
      themeProps: ThemeProps(),
      currentProfileId: 'current',
    );
    await manager.updateChain(
      'current',
      (_) => const ProfileChainConfig(profileId: 'current', preProxy: 'Entry'),
      reloadCore: false,
    );
  });

  tearDown(() async {
    ProfileChainManager.configFilePathOverride = null;
    ProfileChainManager.coreRunningOverride = null;
    ProfileChainManager.coreConfigReloadOverride = null;
    await deleteTempDirWithRetry(temp);
  });

  test(
    'runtime rejection restores memory, disk and runtime before returning',
    () async {
      final applied = <String?>[];
      ProfileChainManager.coreConfigReloadOverride = () async {
        final node = manager.getChain('current').preProxy;
        applied.add(node);
        if (node == 'Rejected') throw StateError('runtime rejected');
      };
      await expectLater(
        manager.updateChain('current', (c) => c.copyWith(preProxy: 'Rejected')),
        throwsStateError,
      );
      expect(manager.getChain('current').preProxy, 'Entry');
      expect(
        (await AtomicConfigStorage(path).load())!['current']['preProxy'],
        'Entry',
      );
      expect(applied, ['Rejected', 'Entry']);
      expect(
        manager.configError,
        appLocalizations.domainConfigRestored(appLocalizations.proxyChains),
      );
    },
  );

  test('overlapping saves retain both hops and wait for runtime', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    var calls = 0;
    ProfileChainManager.coreConfigReloadOverride = () async {
      if (++calls == 1) {
        entered.complete();
        await release.future;
      }
    };
    var finished = false;
    final first = manager
        .updateChain('current', (c) => c.copyWith(preProxy: 'Entry B'))
        .then((_) => finished = true);
    await entered.future;
    final second = manager.updateChain(
      'current',
      (c) => c.copyWith(landingProxy: 'Exit'),
    );
    expect(finished, isFalse);
    release.complete();
    await Future.wait([first, second]);
    expect(manager.getChain('current').preProxy, 'Entry B');
    expect(manager.getChain('current').landingProxy, 'Exit');
    final disk = (await AtomicConfigStorage(path).load())!['current'];
    expect(disk['preProxy'], 'Entry B');
    expect(disk['landingProxy'], 'Exit');
    expect(calls, 2);
  });

  test('inactive profiles and a stopped core do not reload runtime', () async {
    var calls = 0;
    ProfileChainManager.coreConfigReloadOverride = () async {
      calls++;
    };
    await manager.updateChain('other', (c) => c.copyWith(preProxy: 'Entry'));
    ProfileChainManager.coreRunningOverride = false;
    await manager.updateChain(
      'current',
      (c) => c.copyWith(preProxy: 'Entry B'),
    );
    expect(calls, 0);
  });

  test(
    'missing landing or an empty subscription cannot bypass the chain',
    () async {
      await manager.updateChain(
        'current',
        (c) => c.copyWith(landingProxy: 'Missing'),
        reloadCore: false,
      );
      expect(
        () => manager.applyToClashConfig({
          'proxies': [
            {'name': 'Entry', 'type': 'socks5'},
          ],
        }, 'current'),
        throwsFormatException,
      );
      expect(
        () => manager.applyToClashConfig({'proxies': []}, 'current'),
        throwsFormatException,
      );
    },
  );

  test('rollback failure is explicit and later edits can recover', () async {
    ProfileChainManager.coreConfigReloadOverride = () async {
      throw StateError('core unavailable');
    };
    await expectLater(
      manager.updateChain('current', (c) => c.copyWith(preProxy: 'Entry B')),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          appLocalizations.domainConfigRestoreIncomplete(
            appLocalizations.proxyChains,
          ),
        ),
      ),
    );
    expect(manager.getChain('current').preProxy, 'Entry');
    ProfileChainManager.coreConfigReloadOverride = () async {};
    await manager.updateChain(
      'current',
      (c) => c.copyWith(preProxy: 'Entry C'),
    );
    expect(manager.getChain('current').preProxy, 'Entry C');
    expect(manager.configError, isNull);
  });
}
