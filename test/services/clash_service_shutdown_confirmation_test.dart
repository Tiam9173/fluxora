import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/system.dart';

class _OwnedProcess extends Fake implements Process {
  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) => false;
}

void main() {
  setUp(() {
    ClashService.skipTransportForTest = true;
    ClashService.resetForTest();
    System.platformOverride = 'windows';
  });
  tearDown(() {
    ClashService.startHooksForTest = null;
    ClashService.resetForTest();
    System.platformOverride = null;
  });

  test('shutdown preserves a refused helper stop for retry', () async {
    var accepted = false;
    var calls = 0;
    ClashService.startHooksForTest = ClashServiceStartHooks(
      stopCore: () async {
        calls++;
        return accepted;
      },
    );
    final service = ClashService()..coreStartedViaHelperForTest = true;
    await expectLater(service.shutdown(), throwsA(isA<StateError>()));
    expect(service.coreStartedViaHelperForTest, isTrue);
    accepted = true;
    await service.shutdown();
    await service.shutdown();
    expect(service.coreStartedViaHelperForTest, isFalse);
    expect(calls, 2);
  });

  test('shutdown retains the process handle until exit is confirmed', () async {
    var exits = false;
    final child = _OwnedProcess();
    ClashService.startHooksForTest = ClashServiceStartHooks(
      killProcess: (_, _) async {},
      awaitExit: (_) async {
        if (!exits) throw TimeoutException('fixture is still alive');
        return 0;
      },
    );
    final service = ClashService()..process = child;
    await expectLater(service.shutdown(), throwsA(isA<StateError>()));
    expect(service.process, same(child));
    exits = true;
    await service.shutdown();
    expect(service.process, isNull);
  });
}
