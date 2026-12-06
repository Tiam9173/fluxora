import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/plugins/service.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/state.dart';

void main() {
  testWidgets(
    'pending service inspection has a deadline without restarting VPN',
    (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('service'),
        (call) async {
          calls.add(call.method);
          return 'PENDING';
        },
      );
      String? result;
      unawaited(
        Service()
            .waitForSettledRunState(timeout: const Duration(seconds: 2))
            .then((value) => result = value),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(result, 'PENDING');
      expect(calls, everyElement('runState'));
    },
  );
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('service');
  const vpnChannel = MethodChannel('vpn');
  bool? mockStatusResult;
  bool shouldThrow = false;
  int methodCallCount = 0;
  Completer<void>? firstStatus;

  setUp(() {
    System.platformOverride = 'android';
    globalState.testStartTimeOverride = DateTime.now();
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 1,
      viewSize: Size.zero,
      requests: FixedList(100),
      logs: FixedList(100),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.startTime = null;
    mockStatusResult = null;
    shouldThrow = false;
    methodCallCount = 0;
    firstStatus = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          if (call.method == 'startVpn') return true;
          if (call.method == 'status') {
            methodCallCount++;
            if (firstStatus?.isCompleted == false) firstStatus!.complete();
            if (shouldThrow) {
              throw PlatformException(code: 'ERROR', message: 'Test Exception');
            }
            return mockStatusResult;
          }
          return null;
        });
  });

  tearDown(() {
    System.platformOverride = null;
    globalState.testStartTimeOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(vpnChannel, null);
    globalState.stopUpdateTasks();
  });

  test('reads current physical DNS for the Android cold-start sync', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(vpnChannel, (call) async {
          if (call.method == 'getCurrentDns') return '223.5.5.5,119.29.29.29';
          return null;
        });

    expect(await Vpn().getCurrentDns(), '223.5.5.5,119.29.29.29');
  });

  test(
    'start waits for native readiness after accepting the request',
    () async {
      System.platformOverride = 'windows';
      firstStatus = Completer<void>();
      var completed = false;
      final pending = Service()
          .waitForVpnStart(pollInterval: const Duration(milliseconds: 5))
          .whenComplete(() => completed = true);
      await firstStatus!.future;
      expect(completed, isFalse);
      mockStatusResult = true;
      expect(await pending, isTrue);
      expect(methodCallCount, greaterThan(1));
    },
  );

  test('cancellation returns without waiting for native readiness', () async {
    System.platformOverride = 'windows';
    firstStatus = Completer<void>();
    final cancel = Completer<void>();
    final pending = Service().waitForVpnStart(cancellation: cancel.future);
    await firstStatus!.future;
    cancel.complete();
    expect(await pending, isFalse);
  });

  testWidgets('native STOP ends a pending start without the 90-second wait', (
    tester,
  ) async {
    System.platformOverride = 'windows';
    bool? result;
    final waiting = Service()
        .waitForVpnStart(timeout: const Duration(seconds: 2))
        .then((value) => result = value);
    await tester.pump();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'service',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('runStateChanged', 'STOP'),
      ),
      (_) {},
    );
    await tester.pump();
    final immediate = result;
    await tester.pump(const Duration(seconds: 2));
    await waiting;
    expect(immediate, isFalse);
  });

  // A. VPN Status true
  test('A. syncs VPN runtime state when native status is true', () async {
    mockStatusResult = true;

    expect(globalState.appState.runTime, isNull);
    expect(globalState.startTime, isNull);

    await globalState.testSyncVpnState();

    expect(methodCallCount, greaterThan(0));
    expect(globalState.appState.runTime, 0);
    expect(globalState.startTime, isNotNull);
  });

  // B. VPN Status false
  test('B. clears VPN runtime state when native status is false', () async {
    // Set initial flutter state to running
    globalState.appState = globalState.appState.copyWith(runTime: 100);
    globalState.startTime = DateTime.now();

    mockStatusResult = false;

    await globalState.testSyncVpnState();

    expect(methodCallCount, greaterThan(0));
    expect(globalState.appState.runTime, isNull);
    expect(globalState.startTime, isNull);
  });

  // C. VPN Status null
  test('C. handles null native VPN status (fallback to false)', () async {
    // Set initial flutter state to running
    globalState.appState = globalState.appState.copyWith(runTime: 100);
    globalState.startTime = DateTime.now();

    mockStatusResult = null; // null from MethodChannel

    await globalState.testSyncVpnState();

    expect(methodCallCount, greaterThan(0));
    // Null defaults to false, so it clears the state
    expect(globalState.appState.runTime, isNull);
    expect(globalState.startTime, isNull);
  });

  // D. VPN Status exception
  test('D. preserves state when native status throws', () async {
    // Set initial flutter state to running
    globalState.appState = globalState.appState.copyWith(runTime: 100);
    final initialStartTime = DateTime.now();
    globalState.startTime = initialStartTime;

    shouldThrow = true;

    await globalState.testSyncVpnState();

    expect(methodCallCount, greaterThan(0));
    // Error is caught, state is preserved
    expect(globalState.appState.runTime, 100);
    expect(globalState.startTime, initialStartTime);
  });

  // E. Non-Android
  test(
    'an older native status cannot overwrite a newer stopped observation',
    () async {
      final oldStatus = Completer<bool>();
      var calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'status') {
              return calls++ == 0 ? oldStatus.future : false;
            }
            return null;
          });
      final old = globalState.syncVpnState();
      await Future<void>.delayed(Duration.zero);
      await globalState.syncVpnState();
      oldStatus.complete(true);
      await old;
      expect(globalState.startTime, isNull);
      expect(globalState.appState.runTime, isNull);
    },
  );

  test('E. returns early on non-Android platforms', () async {
    System.platformOverride = 'windows'; // Bypass Android check

    // Set initial flutter state to running
    globalState.appState = globalState.appState.copyWith(runTime: 100);

    await globalState.testSyncVpnState();

    // Method channel should never be called
    expect(methodCallCount, 0);
    // State is unchanged
    expect(globalState.appState.runTime, 100);
  });

  testWidgets('restart readiness stops waiting at its shorter deadline', (
    tester,
  ) async {
    System.platformOverride = 'windows';
    mockStatusResult = false;
    bool? result;
    unawaited(
      Service()
          .waitForVpnStart(timeout: const Duration(seconds: 15))
          .then((value) => result = value),
    );
    await tester.pump(const Duration(seconds: 14));
    expect(result, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(result, isFalse);
  });
}
