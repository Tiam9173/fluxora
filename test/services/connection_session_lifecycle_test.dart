import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/startup_cancellation.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/plugins/service.dart';
import 'package:fluxora/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Core extends Fake implements ClashHandlerInterface {
  final started = Completer<bool>();
  int stops = 0;
  int starts = 0;

  @override
  Future<bool> shutdown() async => false;

  @override
  Future<bool> startListener() {
    starts++;
    return started.future;
  }

  @override
  Future<bool> stopListener() async {
    stops++;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface original;
  late _Core core;
  setUp(() async {
    original = clashCore.clashInterface;
    core = _Core();
    clashCore.clashInterface = core;
    System.platformOverride = 'windows';
    globalState.startTime = null;
    globalState.isExiting = false;
    globalState.config = const Config(themeProps: ThemeProps());
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
  });
  tearDown(() {
    clashCore.clashInterface = original;
    System.platformOverride = null;
    globalState.stopUpdateTasks();
    globalState.startTime = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), null);
  });

  test('an unconfirmed core shutdown is reported as a failure', () async {
    await expectLater(clashCore.shutdown(), throwsA(isA<StateError>()));
  });

  test(
    '100 start-stop cycles publish only confirmed sessions and release updates',
    () async {
      core.started.complete(true);
      final durations = <int>[];
      for (var cycle = 0; cycle < 100; cycle++) {
        final watch = Stopwatch()..start();
        await globalState.handleStart(tasks: []);
        expect(globalState.startTime, isNotNull);
        await globalState.handleStop();
        durations.add(watch.elapsedMicroseconds);
        expect(globalState.startTime, isNull);
        expect(globalState.timer?.isActive ?? false, isFalse);
      }
      expect(core.starts, 100);
      expect(core.stops, 100);
      durations.sort();
      // Debug fixture costs only; no real Core, tunnel or network is involved.
      debugPrint(
        'Lifecycle fixture: 100 cycles, p50=${durations[49]}us, p95=${durations[94]}us',
      );
    },
  );

  test(
    'cancellation during listener activation rolls back before publishing running',
    () async {
      final cancel = Completer<void>();
      final start = globalState.handleStart(tasks: [], cancellation: cancel);
      final result = expectLater(start, throwsA(isA<StartupCancelled>()));
      cancel.complete();
      core.started.complete(true);
      await result;
      expect(globalState.startTime, isNull);
      expect(core.stops, 1);
      expect(
        (await preferences.sharedPreferencesCompleter.future)!.getBool(
          'is_vpn_running',
        ),
        isNot(true),
      );
    },
  );

  test(
    'keeping the VPN during restart must not swallow a failed core stop',
    () async {
      await expectLater(
        Service().stopCoreAndVpn(
          stopListener: () async => throw StateError('fixture stop failed'),
          includeVpnService: false,
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'a failed core stop still requests VPN cleanup and reports failure',
    () async {
      var vpnStops = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('service'), (
            call,
          ) async {
            if (call.method != 'stopVpn') {
              throw StateError('Unexpected ${call.method}');
            }
            vpnStops++;
            return true;
          });
      await expectLater(
        Service().stopCoreAndVpn(
          stopListener: () async => throw StateError('fixture stop failed'),
        ),
        throwsA(isA<StateError>()),
      );
      expect(vpnStops, 1);
    },
  );
}
