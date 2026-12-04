import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:path/path.dart' as p;

import '../support/temp_dir_cleanup.dart';

/// P2.4-C — CF-4: Core runtime reload error propagation.
///
/// Drives the real `ChainProxyManager.updateConfig` entry point and its own
/// `coreConfigReloadOverride` seam to make the runtime reload succeed or fail.
/// The seam replaces the *reload* step only — the manager's state mutation,
/// persistence and notification logic run for real.
void main() {
  late Directory tmp;
  late String configPath;
  late ChainProxyManager manager;

  setUp(() {
    ChainProxyManager.resetInstanceForTest();
    tmp = Directory.systemTemp.createTempSync('fluxora_p24c_');
    configPath = p.join(tmp.path, 'chain_proxies.json');
    ChainProxyManager.configFilePathOverride = configPath;
    ChainProxyManager.fallbackPoolFilePathOverride = p.join(
      tmp.path,
      'chain_fallback_pool.json',
    );
    ChainProxyManager.reliabilityStatsFilePathOverride = p.join(
      tmp.path,
      'chain_reliability_stats.json',
    );
    ChainProxyManager.coreConfigReloadOverride = null;
    ChainProxyManager.coreRunningOverride = true;
    ChainProxyManager.chainProbeOverride = null;
    manager = ChainProxyManager();
  });

  tearDown(() async {
    ChainProxyManager.coreConfigReloadOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.chainProbeOverride = null;
    await manager.flushReliabilityStats();
    ChainProxyManager.resetInstanceForTest();
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.reliabilityStatsFilePathOverride = null;
    await deleteTempDirWithRetry(tmp);
  });

  // ── A. success path is unchanged ─────────────────────────────────────────
  test('A. a successful reload completes normally and updates state', () async {
    var reloads = 0;
    ChainProxyManager.coreConfigReloadOverride = () async => reloads++;

    await manager.updateConfig(
      (c) => c.copyWith(enable: true, hop1Node: 'A-1', hop2Node: 'A-2'),
    );

    expect(reloads, 1, reason: 'the reload must actually run');
    expect(manager.config.enable, isTrue);
    expect(manager.config.hop1Node, 'A-1');
    expect(await File(configPath).exists(), isTrue);
  });

  // ── B. reload failure (e.g. setupClashConfig) must propagate ─────────────
  test(
    'B. a reload failure propagates out of updateConfig (was swallowed)',
    () async {
      var reloads = 0;
      ChainProxyManager.coreConfigReloadOverride = () async {
        if (++reloads == 1) throw StateError('setupClashConfig failed');
      };

      await expectLater(
        manager.updateConfig((c) => c.copyWith(enable: true)),
        throwsA(isA<StateError>()),
      );
      expect(reloads, 2, reason: 'the prior runtime must be reapplied');
      expect(manager.config.enable, isFalse);
      final persisted =
          jsonDecode(await File(configPath).readAsString())
              as Map<String, dynamic>;
      expect(persisted['enable'], isFalse);
    },
  );

  // ── C. a failure at a later reload step also propagates ──────────────────
  // The seam models the reload as one unit, so this covers "setupClashConfig
  // succeeded but a later step (updateGroups) failed" — the manager must not
  // treat a partially-applied reload as success.
  test('C. a later-step reload failure also propagates', () async {
    var reloads = 0;
    ChainProxyManager.coreConfigReloadOverride = () async {
      if (++reloads == 1) throw StateError('updateGroups failed');
    };

    await expectLater(
      manager.updateConfig((c) => c.copyWith(hop1Node: 'C-1')),
      throwsA(isA<StateError>()),
    );
    expect(reloads, 2, reason: 'the prior runtime must be reapplied');
    expect(manager.config.hop1Node, isEmpty);
    final persisted =
        jsonDecode(await File(configPath).readAsString())
            as Map<String, dynamic>;
    expect(persisted['hop1Node'], isEmpty);
  });

  // ── D. capability refresh is deliberately best-effort ────────────────────
  // `refreshCapabilityProfiles` catches and logs internally, so it can never
  // turn into a reload failure. Documented contract — not changed by CF-4.
  test(
    'D. capability refresh stays best-effort (does not fail updateConfig)',
    () async {
      var reloads = 0;
      ChainProxyManager.coreConfigReloadOverride = () async => reloads++;
      // No profile → `refreshCapabilityProfiles` has nothing to build.
      ChainProxyManager.capabilityProbeSourceOverride = null;

      await manager.updateConfig((c) => c.copyWith(enable: true));
      expect(reloads, 1);
    },
  );

  // ── E. no false success notification on failure ──────────────────────────
  test('E. a failed reload does not emit the success notification', () async {
    // Success publishes once after the candidate runtime has been applied.
    var successNotifications = 0;
    final successfulStates = <bool>[];
    void counter() {
      successNotifications++;
      successfulStates.add(manager.config.enable);
    }

    ChainProxyManager.coreConfigReloadOverride = () async {};
    manager.addListener(counter);
    await manager.updateConfig((c) => c.copyWith(enable: true));
    manager.removeListener(counter);
    expect(successNotifications, 1);
    expect(successfulStates, [true]);

    // A failed candidate is never published; observers only see the restored
    // config when the failure is reported.
    var failureNotifications = 0;
    final failedStates = <String>[];
    void counter2() {
      failureNotifications++;
      failedStates.add(manager.config.hop1Node);
    }

    ChainProxyManager.coreConfigReloadOverride = () async =>
        throw StateError('boom');
    manager.addListener(counter2);
    await expectLater(
      manager.updateConfig((c) => c.copyWith(hop1Node: 'E-1')),
      throwsA(isA<StateError>()),
    );
    manager.removeListener(counter2);
    expect(
      failureNotifications,
      1,
      reason: 'the post-reload success notification must not fire',
    );
    expect(failedStates, ['']);
  });

  // ── Config rollback failure must not be swallowed ───────────────────────
}
