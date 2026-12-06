import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import 'package:flutter/material.dart' hide Action;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/smart_auto_stop_manager.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/clash/lib.dart';
import '../support/recording_app_controller.dart';

/// P2.6-A — `SmartAutoStopManager` teardown safety.
///
/// The manager schedules a ~1s debounced network check
/// (`_debouncedCheckCurrentNetwork`). Before P2.6-A that callback stayed live
/// across `dispose()`, so it could run `_checkCurrentNetwork()` against a
/// disposed `ref`. `dispose()` now invalidates the queued checks (the existing
/// `_checkSequence` token) and the callback re-checks `mounted`.
///
/// These tests mount the REAL widget — it is a `ConsumerStatefulWidget`, so
/// teardown cannot be exercised without pumping it.
void main() {
  // The connectivity plugin is an EventChannel: both `listen()` and `cancel()`
  // touch `ServicesBinding.instance`.
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget managerTree() => ProviderScope(
    child: MaterialApp(home: SmartAutoStopManager(child: const SizedBox())),
  );

  Widget emptyTree() =>
      ProviderScope(child: MaterialApp(home: const SizedBox()));

  testWidgets('rejected native smart resume never reports a connected UI', (
    tester,
  ) async {
    final oldConfig = globalState.config;
    System.platformOverride = 'android';
    globalState.config = const Config(
      themeProps: ThemeProps(),
      vpnProps: VpnProps(smartAutoStop: true),
    );
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 1,
      viewSize: Size.zero,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    const channel = MethodChannel('service');
    late ReceivePort port;
    final resumeCalled = Completer<void>();
    late ClashLib bridge;
    const connectivityChannel = MethodChannel(
      'dev.fluttercommunity.plus/connectivity_status',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      connectivityChannel,
      (_) async => null,
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'reconnectIpc') {
        IsolateNameServer.lookupPortByName(mainIsolate)!.send(port.sendPort);
        return true;
      }
      if (call.method == 'smartResume') {
        resumeCalled.complete();
        return false;
      }
      return switch (call.method) {
        'isSmartStopped' || 'isServiceEngineRunning' => true,
        'status' => false,
        'runState' => 'STOP',
        _ => null,
      };
    });
    await tester.runAsync(() async {
      port = ReceivePort();
      port.listen((raw) {
        final request = jsonDecode(raw as String) as Map<String, dynamic>;
        final action = Action.fromJson(request);
        bridge.handleResult(
          ActionResult(method: action.method, id: action.id, data: ''),
        );
      });
      bridge = ClashLib();
      await bridge.preload();
    });
    addTearDown(() {
      System.platformOverride = null;
      globalState.config = oldConfig;
      globalState.startTime = null;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        connectivityChannel,
        null,
      );
      port.close();
      bridge.receiverPort.close();
      IsolateNameServer.removePortNameMapping(mainIsolate);
    });
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, value, _) {
              ref = value;
              globalState.appController = RecordingAppController(context, ref);
              return const SmartAutoStopManager(child: SizedBox());
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(ref.read(isSmartStoppedProvider), isTrue);
    ref
        .read(vpnSettingProvider.notifier)
        .updateState((s) => s.copyWith(smartAutoStop: false));
    for (
      var attempt = 0;
      attempt < 20 && !resumeCalled.isCompleted;
      attempt++
    ) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(resumeCalled.isCompleted, isTrue);
    await tester.pumpAndSettle();
    expect(ref.read(runTimeProvider), isNull);
    expect(globalState.startTime, isNull);
    expect(ref.read(isSmartStoppedProvider), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('A. dispose() leaves no live delayed check behind', (
    tester,
  ) async {
    await tester.pumpWidget(managerTree());
    await tester.pump();

    // Tear the manager down, then wait past the 1s debounce window. A callback
    // that survived dispose() would now touch a disposed `ref` and surface as
    // an exception.
    await tester.pumpWidget(emptyTree());
    await tester.pump(const Duration(milliseconds: 1200));

    expect(tester.takeException(), isNull);
  });

  testWidgets('B. repeated mount → dispose cycles stay clean', (tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.pumpWidget(managerTree());
      await tester.pump();

      await tester.pumpWidget(emptyTree());
      await tester.pump(const Duration(milliseconds: 1200));

      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('C. the manager renders its child and does not throw', (
    tester,
  ) async {
    await tester.pumpWidget(managerTree());
    await tester.pump();

    expect(find.byType(SmartAutoStopManager), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
