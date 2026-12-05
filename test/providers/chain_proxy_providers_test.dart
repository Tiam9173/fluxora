import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/chain_telemetry.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/providers/warp.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/services/chain_telemetry_service.dart';

/// P2.5-D — provider cleanup / wiring.
///
/// After P2.5-D the retained providers must expose **real** manager state (no
/// mock, no second telemetry store), and the six zero-consumer providers are
/// gone (their absence is enforced by compilation: this file references only
/// the retained set).
void main() {
  late ProviderContainer container;

  setUpAll(() {
    container = ProviderContainer();
  });

  tearDownAll(() {
    container.dispose();
  });

  setUp(() => chainTelemetryService.clear());
  tearDown(() => chainTelemetryService.clear());

  test('A. the retained providers expose REAL manager state (no mock)', () {
    // Seed the REAL telemetry service before the first read.
    chainTelemetryService.record(
      ChainTelemetryEvent(
        type: ChainTelemetryEventType.probeStarted,
        timestamp: DateTime.now(),
      ),
    );

    // telemetry provider → the real manager telemetry snapshot
    expect(container.read(chainTelemetryProvider).totalEvents, 1);

    // support provider → null until a package is actually generated
    expect(container.read(chainSupportPackageProvider), isNull);

    // probing provider → the real manager flag
    expect(container.read(isProbingChainProvider), isFalse);

    // the config provider is backed by the production singleton, not a copy
    expect(
      identical(container.read(chainProxyConfigProvider), chainProxyManager),
      isTrue,
    );
  });

  test('B. delay providers read through the real manager', () {
    expect(container.read(chainProxyDelaysProvider), isEmpty);
    expect(container.read(chainProxyDelayProvider('any-node')), isNull);
  });
  test('temporary provider scopes do not dispose process-owned managers', () {
    final temporary = ProviderContainer();
    expect(temporary.read(chainProxyConfigProvider), same(chainProxyManager));
    expect(temporary.read(warpProvider), same(warpManager));
    temporary.dispose();
    var updates = 0;
    void listener() => updates++;
    chainProxyManager.addListener(listener);
    warpManager.addListener(listener);
    chainProxyManager.setDelayForProxy('after scope', 42);
    warpManager.notifyListeners();
    expect(updates, 2);
    chainProxyManager.removeListener(listener);
    warpManager.removeListener(listener);
  });
}
