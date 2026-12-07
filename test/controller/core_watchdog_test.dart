import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/services/core_health_service.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';

class _HelperOwnedCore implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WatchdogController extends AppController {
  _WatchdogController(super.context, super.ref);

  int restarts = 0;

  @override
  Future<void> restartCore() async {
    restarts++;
  }
}

void main() {
  group('core watchdog', () {
    for (final stopDuringProbe in [false, true]) {
      testWidgets(
        'watchdog rechecks intent and recovery after backoff (stop=$stopDuringProbe)',
        (tester) async {
          await AppLocalizations.load(const Locale('en'));
          late _WatchdogController controller;
          late WidgetRef ref;
          await tester.pumpWidget(
            ProviderScope(
              child: Consumer(
                builder: (context, r, _) {
                  ref = r;
                  controller = _WatchdogController(context, r);
                  return const SizedBox();
                },
              ),
            ),
          );
          final previousStart = globalState.startTime;
          final previousExiting = globalState.isExiting;
          globalState.startTime = DateTime.utc(2000);
          globalState.isExiting = false;
          CoreHealthService.desktopOverride = true;
          final recheck = Completer<bool>();
          var probes = 0;
          CoreHealthService.coreProbeOverride = (_) async {
            if (++probes == 3) return recheck.future;
            return false;
          };
          controller.startCoreWatchdog();
          try {
            await tester.pump(const Duration(seconds: 5));
            await tester.pump(const Duration(seconds: 5));
            await tester.pump(const Duration(seconds: 1));
            expect(probes, 3);
            if (stopDuringProbe) {
              ref.read(connectionTargetProvider.notifier).state = false;
            }
            recheck.complete(!stopDuringProbe);
            await tester.pump();
            expect(controller.restarts, 0);
          } finally {
            controller.dispose();
            globalState.startTime = previousStart;
            globalState.isExiting = previousExiting;
            CoreHealthService.coreProbeOverride = null;
            CoreHealthService.desktopOverride = null;
          }
        },
      );
    }
    testWidgets('helper ownership does not mask an unreachable core', (
      tester,
    ) async {
      await AppLocalizations.load(const Locale('en'));
      late WidgetRef ref;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, value, child) {
              ref = value;
              return const SizedBox();
            },
          ),
        ),
      );

      final originalCore = clashCore.clashInterface;
      final originalStartTime = globalState.startTime;
      final originalExiting = globalState.isExiting;
      addTearDown(() {
        clashCore.clashInterface = originalCore;
        globalState.startTime = originalStartTime;
        globalState.isExiting = originalExiting;
        CoreHealthService.coreProbeOverride = null;
        CoreHealthService.desktopOverride = null;
      });
      clashCore.clashInterface = _HelperOwnedCore();
      globalState.startTime = DateTime.utc(2000);
      globalState.isExiting = false;
      CoreHealthService.desktopOverride = true;
      var probes = 0;
      CoreHealthService.coreProbeOverride = (_) async {
        probes++;
        return false;
      };

      final controller = _WatchdogController(
        tester.element(find.byType(SizedBox)),
        ref,
      );
      controller.startCoreWatchdog();
      try {
        await tester.pump(const Duration(seconds: 12));
        await tester.pump();

        expect(probes, greaterThanOrEqualTo(3));
        expect(controller.restarts, 1);
      } finally {
        controller.stopCoreWatchdog();
      }
    });

    testWidgets('watchdog waits while the desktop core is still starting', (
      tester,
    ) async {
      await AppLocalizations.load(const Locale('en'));
      late WidgetRef ref;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, value, child) {
              ref = value;
              return const SizedBox();
            },
          ),
        ),
      );

      final service = clashService!;
      final originalStarting = service.isStarting;
      final originalStartTime = globalState.startTime;
      final originalExiting = globalState.isExiting;
      addTearDown(() {
        service.isStarting = originalStarting;
        globalState.startTime = originalStartTime;
        globalState.isExiting = originalExiting;
        CoreHealthService.coreProbeOverride = null;
        CoreHealthService.desktopOverride = null;
      });
      service.isStarting = true;
      globalState.startTime = DateTime.utc(2000);
      globalState.isExiting = false;
      CoreHealthService.coreProbeOverride = null;
      CoreHealthService.desktopOverride = true;

      final controller = _WatchdogController(
        tester.element(find.byType(SizedBox)),
        ref,
      );
      controller.startCoreWatchdog();
      try {
        await tester.pump(const Duration(seconds: 12));
        await tester.pump();

        expect(controller.restarts, 0);
      } finally {
        controller.stopCoreWatchdog();
      }
    });

    test('one dead tick is not enough', () {
      // 内核启动/重启的瞬间 hasLiveProcess 会短暂为 false，一拍就动手会
      // 变成自己打断自己。
      expect(
        AppController.coreWatchdogWantsRestart(deadTicks: 1, attempts: 0),
        isFalse,
      );
    });

    test('two dead ticks trigger the first restart', () {
      expect(
        AppController.coreWatchdogWantsRestart(deadTicks: 2, attempts: 0),
        isTrue,
      );
    });

    test('it keeps retrying up to the backoff length', () {
      expect(
        AppController.coreWatchdogWantsRestart(deadTicks: 2, attempts: 2),
        isTrue,
      );
    });

    test('it gives up after the backoff is exhausted', () {
      // 三档退避用完之后不再无限重启，交给用户处理。
      expect(
        AppController.coreWatchdogWantsRestart(deadTicks: 2, attempts: 3),
        isFalse,
      );
      expect(
        AppController.coreWatchdogWantsRestart(deadTicks: 2, attempts: 9),
        isFalse,
      );
    });
  });
}
