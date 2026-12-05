import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/state.dart';

/// Phase 10 — `setEnable` must not report a false success.
///
/// The defect this pins down: `_autoSelectChainGroup` used to return `void`,
/// swallow every exception and only log, while `setEnable` returned `void` too.
/// The view then unconditionally showed "chain enabled" — even when the live
/// selector had never moved onto the chain, so traffic was not routing through
/// it. `setEnable` now returns a bool: `false` means "config says enabled, but
/// routing did not follow".
///
/// Everything runs against `systemTemp` and a no-op reload override, so no
/// core, no socket and no network is involved. The *positive* path (a real
/// selector actually moving) needs a live core and is NOT covered here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late ChainProxyManager manager;

  String join(String dir, String name) => '$dir${Platform.pathSeparator}$name';

  /// The persisted config, read straight off disk — this is what a restart
  /// would pick up, so it is the state that matters, not just `_config`.
  Map<String, dynamic> persistedConfig() {
    final file = File(ChainProxyManager.configFilePathOverride!);
    if (!file.existsSync()) return <String, dynamic>{};
    return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fluxora_cpm_setenable_');
    ChainProxyManager.configFilePathOverride = join(
      tmp.path,
      'chain_proxies.json',
    );
    ChainProxyManager.fallbackPoolFilePathOverride = join(
      tmp.path,
      'chain_fallback_pool.json',
    );
    ChainProxyManager.reliabilityStatsFilePathOverride = join(
      tmp.path,
      'chain_reliability_stats.json',
    );
    ChainProxyManager.coreConfigReloadOverride = () async {};
    ChainProxyManager.coreRunningOverride = true;
    ChainProxyManager.capabilityProbeSourceOverride = const [];

    ChainProxyManager.resetInstanceForTest();
    manager = ChainProxyManager();
    await manager.init();
  });

  tearDown(() async {
    ChainProxyManager.coreConfigReloadOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  test('disable always reports success — there is nothing to select', () async {
    final ok = await manager.setEnable(false);

    expect(ok, isTrue, reason: 'turning the chain off cannot half-apply');
    expect(manager.config.enable, isFalse);
    expect(persistedConfig()['enable'], isFalse);
  });

  test('enable reports false when the selector could not be driven', () async {
    // No app is booted in this test, so `globalState.appController` is null and
    // `_autoSelectChainGroup` cannot even attempt a selection. That is exactly
    // the "enabled but not routing" case the caller must not call a success.
    expect(
      globalState.hasAppController,
      isFalse,
      reason: 'precondition: this test runs without a booted app',
    );

    final ok = await manager.setEnable(true);

    expect(
      ok,
      isFalse,
      reason: 'was void + unconditional "enabled" snackbar before the fix',
    );
    // The config *did* land — enable and "actually routing" are separate
    // states, and only the second one failed.
    expect(manager.config.enable, isFalse);
    expect(persistedConfig()['enable'], isFalse);
  });

  test(
    'a reload failure throws out of setEnable instead of being swallowed',
    () async {
      ChainProxyManager.coreConfigReloadOverride = () async {
        throw StateError('core reload failed');
      };

      await expectLater(manager.setEnable(true), throwsA(isA<StateError>()));

      // `updateConfig` writes and persists before reloading, so the failed
      // enable is already on disk. This is why the caller must roll back — a
      // swallowed throw would leave the switch ON over a config that never
      // applied, surviving a restart.
      expect(manager.config.enable, isFalse);
      expect(persistedConfig()['enable'], isFalse);

      // The rollback the view performs must be able to succeed.
      ChainProxyManager.coreConfigReloadOverride = () async {};
      expect(await manager.setEnable(false), isTrue);
      expect(persistedConfig()['enable'], isFalse);
    },
  );

  test('setEnable(true) does not touch the runtime when it is off', () async {
    ChainProxyManager.coreRunningOverride = false;
    var reloads = 0;
    ChainProxyManager.coreConfigReloadOverride = () async {
      reloads++;
    };

    await manager.setEnable(false);

    expect(reloads, 0);
    expect(manager.config.enable, isFalse);
  });

  test('save failure preserves config and ends the busy state', () async {
    final before = manager.config;
    var notifications = 0;
    manager.addListener(() => notifications++);
    final blocked = Directory(join(tmp.path, 'blocked'))..createSync();
    ChainProxyManager.configFilePathOverride = blocked.path;
    await expectLater(
      manager.setHop1Node('Entry'),
      throwsA(isA<FileSystemException>()),
    );
    expect(manager.config, same(before));
    expect(notifications, 2);
    expect(manager.isApplying, isFalse);
  });

  test(
    'queued edits read the last committed config and survive reload',
    () async {
      await manager.updateConfig(
        (c) => c.copyWith(enable: true),
        reloadCore: false,
      );
      final started = Completer<void>();
      final release = Completer<void>();
      var reloads = 0;
      ChainProxyManager.coreConfigReloadOverride = () async {
        if (++reloads == 1) {
          started.complete();
          await release.future;
        }
      };
      final first = manager.setHop1Node('Entry');
      await started.future;
      final second = manager.setHop2Node('Exit');
      release.complete();
      await Future.wait([first, second]);
      expect(manager.config.hop1Node, 'Entry');
      expect(manager.config.hop2Node, 'Exit');
      expect(persistedConfig()['hop1Node'], 'Entry');
      expect(persistedConfig()['hop2Node'], 'Exit');
    },
  );

  test('a failed edit restores disk and reloads the previous config', () async {
    await manager.updateConfig(
      (c) => c.copyWith(enable: true),
      reloadCore: false,
    );
    await manager.setHop1Node('Before');
    final applied = <String>[];
    ChainProxyManager.coreConfigReloadOverride = () async {
      applied.add(manager.config.hop1Node);
      if (manager.config.hop1Node == 'Rejected') throw StateError('rejected');
    };
    await expectLater(manager.setHop1Node('Rejected'), throwsStateError);
    expect(applied, ['Rejected', 'Before']);
    expect(manager.config.hop1Node, 'Before');
    expect(persistedConfig()['hop1Node'], 'Before');
    await manager.setHop2Node('Next');
    expect(manager.config.hop2Node, 'Next');
  });
  test(
    'disabled chain settings persist without reloading a running core',
    () async {
      var reloads = 0;
      ChainProxyManager.coreConfigReloadOverride = () async {
        reloads++;
      };
      await manager.setFrontHopAt(0, 'Entry');
      expect(manager.config.effectiveFrontHops, ['Entry']);
      expect(persistedConfig()['frontHops'], ['Entry']);
      expect(reloads, 0);
    },
  );

  test(
    'concurrent relay edits preserve request order and reject hidden deletion',
    () async {
      await manager.setFrontHops(['Entry']);
      await Future.wait([
        manager.addFrontHop('Relay A'),
        manager.addFrontHop('Relay B'),
      ]);
      expect(manager.config.effectiveFrontHops, [
        'Entry',
        'Relay A',
        'Relay B',
      ]);
      await Future.wait([
        manager.setFrontHopAt(1, 'Replaced'),
        manager.removeFrontHopAt(2),
      ]);
      expect(manager.config.effectiveFrontHops, ['Entry', 'Replaced']);
      await expectLater(manager.setFrontHopAt(1, ''), throwsFormatException);
      await expectLater(
        manager.setFrontHopAt(1, 'Entry'),
        throwsFormatException,
      );
      expect(persistedConfig()['frontHops'], ['Entry', 'Replaced']);
    },
  );
}
