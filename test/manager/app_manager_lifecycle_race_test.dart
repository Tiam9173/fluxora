import 'dart:async';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/app_manager.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/phase_acceptance.dart';
import '../support/test_localizations.dart';

class _Core extends Fake implements ClashHandlerInterface {
  int initReads = 0;

  @override
  Future<bool> get isInit async {
    initReads++;
    return false;
  }
}

class _Controller extends AppController {
  final Completer<void>? wakelockStarted;
  final Completer<void>? wakelockResult;

  _Controller(
    super.context,
    super.ref, {
    this.wakelockStarted,
    this.wakelockResult,
  });

  @override
  void updateGroupsDebounce() {}

  @override
  void savePreferencesDebounce() {}

  @override
  Future<void> savePreferences() async {}

  @override
  Future<void> syncWakelockIfNeeded() {
    if (wakelockStarted case final started?) {
      if (!started.isCompleted) started.complete();
    }
    return wakelockResult?.future ?? Future<void>.value();
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const windowChannel = MethodChannel('window_manager');

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('en'));
    await preferences.sharedPreferencesCompleter.future;
  });

  setUp(() {
    resetPhaseAcceptance();
    globalState.isExiting = false;
    globalState.startTime = null;
    globalState.backgroundMode.value = false;
    dashboardRefreshManager.stop();
    render?.resume();
  });

  tearDown(() {
    globalState.stopUpdateTasks();
    dashboardRefreshManager.stop();
    globalState.handleForeground();
    globalState.startTime = null;
    globalState.isExiting = false;
    globalState.backgroundMode.value = false;
    System.platformOverride = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      windowChannel,
      null,
    );
  });

  Future<void> pumpManager(
    WidgetTester tester, {
    required _Core core,
    required ValueChanged<WidgetRef> onRef,
    Completer<void>? wakelockStarted,
    Completer<void>? wakelockResult,
  }) async {
    final previousCore = clashCore.clashInterface;
    clashCore.clashInterface = core;
    addTearDown(() {
      clashCore.clashInterface = previousCore;
    });
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: Consumer(
            builder: (context, ref, _) {
              onRef(ref);
              globalState.appController = _Controller(
                context,
                ref,
                wakelockStarted: wakelockStarted,
                wakelockResult: wakelockResult,
              );
              return const AppStateManager(child: SizedBox());
            },
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a stale visible window query cannot restart dashboard refresh', (
    tester,
  ) async {
    System.platformOverride = 'windows';
    final oldVisibility = Completer<bool>();
    var visibleCalls = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(windowChannel, (
      call,
    ) async {
      if (call.method == 'isVisible') {
        visibleCalls++;
        return switch (visibleCalls) {
          1 => oldVisibility.future,
          2 => true,
          3 => false,
          _ => true,
        };
      }
      if (call.method == 'isMinimized') return false;
      return null;
    });

    final core = _Core();
    await pumpManager(tester, core: core, onRef: (_) {});
    expect(visibleCalls, 1, reason: 'the initial desktop check is pending');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(visibleCalls, 3, reason: 'the newer hidden decision has completed');

    oldVisibility.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(dashboardRefreshManager.isRunning, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a resumed continuation is ignored after a newer pause', (
    tester,
  ) async {
    System.platformOverride = 'ios';
    final wakelockStarted = Completer<void>();
    final wakelockResult = Completer<void>();
    final core = _Core();
    await pumpManager(
      tester,
      core: core,
      onRef: (_) {},
      wakelockStarted: wakelockStarted,
      wakelockResult: wakelockResult,
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wakelockStarted.future;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    wakelockResult.complete();
    await tester.pump();

    expect(core.initReads, 0);
    expect(dashboardRefreshManager.isRunning, isFalse);
    expect(tester.takeException(), isNull);
    globalState.isExiting = true;
    await globalState.handleBackground();
    render?.resume();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a resumed continuation does not access ref after disposal', (
    tester,
  ) async {
    System.platformOverride = 'ios';
    final wakelockStarted = Completer<void>();
    final wakelockResult = Completer<void>();
    final core = _Core();
    await pumpManager(
      tester,
      core: core,
      onRef: (_) {},
      wakelockStarted: wakelockStarted,
      wakelockResult: wakelockResult,
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wakelockStarted.future;
    await tester.pumpWidget(const SizedBox());
    wakelockResult.complete();
    await tester.pump();

    expect(core.initReads, 0);
    expect(dashboardRefreshManager.isRunning, isFalse);
    expect(tester.takeException(), isNull);
  });
}
