import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

class _DelayedCore extends Fake implements ClashHandlerInterface {
  final gate = Completer<void>();
  final started = Completer<void>();
  int calls = 0, active = 0, peak = 0;
  @override
  bool get hasLiveProcess => false;
  @override
  Future<String> asyncTestDelay(String url, String proxyName) async {
    calls++;
    active++;
    if (active > peak) peak = active;
    if (!started.isCompleted) started.complete();
    await gate.future;
    await Future<void>.delayed(Duration.zero);
    active--;
    return jsonEncode({'name': proxyName, 'url': url, 'value': 123});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late _DelayedCore core;
  late ClashHandlerInterface previous;
  late ChainProxyManager manager;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('chain_delay_batch_');
    ChainProxyManager.resetInstanceForTest();
    ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
    ChainProxyManager.fallbackPoolFilePathOverride = '${temp.path}/pool.json';
    ChainProxyManager.coreRunningOverride = false;
    ChainProxyManager.capabilityProbeSourceOverride = const [];
    manager = ChainProxyManager();
    previous = clashCore.clashInterface;
    core = _DelayedCore();
    clashCore.clashInterface = core;
    globalState.config = const Config(
      themeProps: ThemeProps(),
      proxiesStyle: ProxiesStyle(concurrencyLimit: 2),
    );
    await manager.init();
    await manager.updateConfig(
      (c) => c.copyWith(
        landingProxies: List.generate(
          23,
          (i) => LandingProxy(
            id: '$i',
            name: 'Node $i',
            server: '127.0.0.1',
            port: 1080,
          ),
        ),
      ),
      reloadCore: false,
    );
  });
  tearDown(() async {
    if (!core.gate.isCompleted) core.gate.complete();
    await Future<void>.delayed(Duration.zero);
    clashCore.clashInterface = previous;
    ChainProxyManager.resetInstanceForTest();
    ChainProxyManager.configFilePathOverride = null;
    ChainProxyManager.fallbackPoolFilePathOverride = null;
    ChainProxyManager.coreRunningOverride = null;
    ChainProxyManager.capabilityProbeSourceOverride = null;
    await temp.delete(recursive: true);
  });

  test(
    'batch limits concurrency, coalesces repeated taps and emits one pending state',
    () async {
      var notifications = 0;
      manager.addListener(() => notifications++);
      final first = manager.testAllDelays('https://example.test');
      final second = manager.testAllDelays('https://example.test');
      expect(identical(first, second), isTrue);
      await core.started.future;
      expect(core.peak, lessThanOrEqualTo(2));
      expect(notifications, 1);
      core.gate.complete();
      await first;
      expect(core.calls, 23);
      expect(core.peak, 2);
      expect(notifications, 24);
      expect(manager.delays.values, everyElement(123));
    },
  );

  test('single node repeated taps share the same pending test', () async {
    final proxy = manager.config.landingProxies.first;
    final first = manager.testProxyDelay(proxy, 'https://example.test');
    final second = manager.testProxyDelay(proxy, 'https://example.test');
    expect(identical(first, second), isTrue);
    core.gate.complete();
    await first;
    expect(core.calls, 1);
    expect(manager.getDelayForProxy(proxy.id), 123);
  });

  test(
    'changed routes stop old batch launches and discard late results',
    () async {
      final batch = manager.testAllDelays('https://example.test');
      await core.started.future;
      await manager.updateConfig(
        (c) => c.copyWith(defaultDialerProxy: 'Changed hop'),
        reloadCore: false,
      );
      core.gate.complete();
      await batch;
      expect(core.calls, 2);
      expect(manager.delays, isEmpty);
    },
  );
  test(
    'health checks share pending work and do not claim residential classification',
    () async {
      ChainProxyManager.coreRunningOverride = true;
      final proxy = manager.config.landingProxies.first;
      final first = manager.checkProxyHealth(proxy);
      final second = manager.checkProxyHealth(proxy);
      expect(identical(first, second), isTrue);
      core.gate.complete();
      final result = await first;
      expect(core.calls, TargetService.values.length);
      expect(result.status, HealthStatus.healthy);
      expect(result.diagnosticTips, isNot(contains('原生住宅')));
      expect(manager.getHealthReport(proxy.id), same(result));
    },
  );

  test(
    'health results from an old route cannot repopulate cleared state',
    () async {
      ChainProxyManager.coreRunningOverride = true;
      final proxy = manager.config.landingProxies.first;
      final pending = manager.checkProxyHealth(proxy);
      await core.started.future;
      await manager.updateConfig(
        (c) => c.copyWith(defaultDialerProxy: 'New hop'),
        reloadCore: false,
      );
      core.gate.complete();
      await pending;
      expect(manager.getHealthReport(proxy.id), isNull);
      expect(manager.delays, isEmpty);
    },
  );
}
