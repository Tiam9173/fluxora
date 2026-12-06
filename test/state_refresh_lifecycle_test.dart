import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _RefreshController extends Fake implements AppController {
  final calls = <String>[];
  @override
  Future<void> updateRunTime() async {
    calls.add('runtime');
  }

  @override
  Future<void> updateTraffic() async {
    calls.add('traffic');
  }

  @override
  void addLog(Log log) {}
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('window_manager');
  setUp(() {
    System.platformOverride = 'windows';
    globalState.isExiting = false;
    globalState.startTime = null;
    globalState.isInit = false;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'isVisible') return true;
      if (call.method == 'isMinimized') return false;
      return null;
    });
  });
  tearDown(() {
    globalState.stopUpdateTasks();
    dashboardRefreshManager.stop();
    render?.resume();
    globalState.isExiting = false;
    globalState.backgroundMode.value = false;
    globalState.animationEnabled.value = true;
    System.platformOverride = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });
  testWidgets('exit stops refresh while the desktop window remains visible', (
    tester,
  ) async {
    var calls = 0;
    await globalState.startUpdateTasks([
      () {
        calls++;
      },
    ]);
    dashboardRefreshManager.start();
    globalState.isExiting = true;
    await globalState.handleBackground();
    expect(dashboardRefreshManager.isRunning, isFalse);
    expect(globalState.timer, isNull);
    await tester.pump(const Duration(seconds: 3));
    expect(calls, 1);
  });
  testWidgets('an in-flight refresh cannot run more work after exit begins', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    final running = globalState.startUpdateTasks([
      () => pending.future,
      () {
        calls++;
      },
    ]);
    globalState.isExiting = true;
    await globalState.handleBackground();
    pending.complete();
    await running;
    await globalState.startUpdateTasks([
      () {
        calls++;
      },
    ]);
    await globalState.resumeForegroundUpdates();
    dashboardRefreshManager.start();
    await tester.pump(const Duration(seconds: 2));
    expect(calls, 0);
    expect(globalState.timer, isNull);
    expect(dashboardRefreshManager.isRunning, isFalse);
  });
  testWidgets(
    'slow window visibility checks never accumulate or deliver stale ticks',
    (tester) async {
      var queries = 0;
      final pending = Completer<bool>();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'isVisible') {
          queries++;
          return pending.future;
        }
        return false;
      });
      final refresh = DashboardRefreshManager();
      addTearDown(refresh.stop);
      refresh.start();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      refresh.stop();
      pending.complete(true);
      await tester.pump();
      expect(queries, 1);
      expect(refresh.tick1s.value, 0);
    },
  );
  testWidgets(
    'foreground refresh reads runtime and traffic once before the timer',
    (tester) async {
      final controller = _RefreshController();
      globalState.appController = controller;
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 2),
      );
      await globalState.resumeForegroundUpdates();
      expect(controller.calls, ['runtime', 'traffic']);
      await tester.pump(const Duration(seconds: 1));
      expect(controller.calls, ['runtime', 'traffic', 'runtime', 'traffic']);
      globalState.stopUpdateTasks();
      dashboardRefreshManager.stop();
    },
  );
  testWidgets('a failed window query can recover on the next refresh', (
    tester,
  ) async {
    var fail = true;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (fail) throw PlatformException(code: 'unavailable');
      return call.method == 'isVisible';
    });
    final refresh = DashboardRefreshManager();
    addTearDown(refresh.stop);
    refresh.start();
    await tester.pump(const Duration(seconds: 1));
    expect(refresh.tick1s.value, 0);
    fail = false;
    await tester.pump(const Duration(seconds: 1));
    expect(refresh.tick1s.value, 1);
    refresh.stop();
  });

  testWidgets('stopping updates cancels the rest of an in-flight task batch', (
    tester,
  ) async {
    final pending = Completer<void>();
    var staleCalls = 0;
    final running = globalState.startUpdateTasks([
      () => pending.future,
      () => staleCalls++,
    ]);
    globalState.stopUpdateTasks();
    pending.complete();
    await running;
    expect(staleCalls, 0);
    expect(globalState.timer, isNull);
  });
}
