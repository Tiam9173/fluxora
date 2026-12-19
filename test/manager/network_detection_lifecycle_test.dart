import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/app_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/network_detection.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/phase_acceptance.dart' show resetPhaseAcceptance;
import '../support/test_localizations.dart';

class _Core extends Fake implements ClashHandlerInterface {
  @override
  Future<bool> get isInit async => false;
}

class _Controller extends AppController {
  _Controller(super.context, super.ref);

  @override
  void updateGroupsDebounce() {}

  @override
  void savePreferencesDebounce() {}

  @override
  Future<void> savePreferences() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('en'));
    await preferences.sharedPreferencesCompleter.future;
    detectionState.cancel();
    await Future<void>.delayed(Duration.zero);
  });

  late WidgetRef ref;

  Future<void> pump(WidgetTester tester, {bool withCard = true}) async {
    final previousCore = clashCore.clashInterface;
    clashCore.clashInterface = _Core();
    resetPhaseAcceptance();
    System.platformOverride = 'ios';
    globalState.startTime = null;
    globalState.backgroundMode.value = false;
    globalState.appState = globalState.appState.copyWith(isInit: true);
    globalState.config = globalState.config.copyWith(
      appSetting: globalState.config.appSetting.copyWith(
        mobileDashboardWidgets: withCard ? [DashboardWidget.startButton] : [],
        desktopDashboardWidgets: withCard ? [DashboardWidget.startButton] : [],
      ),
    );
    addTearDown(() {
      detectionState.cancel();
      mediaUnlockState.invalidate();
      globalState.handleForeground();
      globalState.stopUpdateTasks();
      dashboardRefreshManager.stop();
      clashCore.clashInterface = previousCore;
      System.platformOverride = null;
    });
    const ipv4 = IpInfo(ip: '192.0.2.10', countryCode: 'US');
    const ipv6 = IpInfo(ip: '2001:db8::10', countryCode: 'US');
    detectionState.state.value = NetworkDetectionState(
      isLoading: false,
      ipInfo: ipv6,
      ipv4: ipv4,
      ipv6: ipv6,
      checkedAt: DateTime.now(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (!withCard)
            dashboardStateProvider.overrideWith(
              (ref) =>
                  const DashboardState(dashboardWidgets: [], viewWidth: 390),
            ),
        ],
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: Consumer(
            builder: (context, widgetRef, _) {
              ref = widgetRef;
              globalState.appController = _Controller(context, ref);
              return AppStateManager(
                child: Scaffold(body: ConnectionIpLabel(onTap: () {})),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    detectionState.cancel();
    globalState.stopUpdateTasks();
    dashboardRefreshManager.stop();
  }

  testWidgets('returning to the same route keeps a recent IP visible', (
    tester,
  ) async {
    await pump(tester);
    final checkedAt = detectionState.state.value.checkedAt;
    for (var attempt = 0; attempt < 2; attempt++) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(find.text('2001:db8::10'), findsOneWidget);
      expect(detectionState.state.value.isStale, isFalse);
      expect(detectionState.state.value.isLoading, isFalse);
      expect(detectionState.state.value.checkedAt, checkedAt);
    }
    await unmount(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a route change in background drops IP even without the card', (
    tester,
  ) async {
    await pump(tester, withCard: false);
    final previousRoute = ref.read(connectionRouteKeyProvider);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((config) => config.copyWith(mode: Mode.direct));
    await tester.pump();

    expect(ref.read(connectionRouteKeyProvider), isNot(previousRoute));
    expect(detectionState.state.value.ipv4, isNull);
    expect(detectionState.state.value.ipv6, isNull);
    expect(detectionState.state.value.isLoading, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('2001:db8::10'), findsNothing);
    await unmount(tester);
  });

  testWidgets('a network change drops IP even without the card', (
    tester,
  ) async {
    await pump(tester, withCard: false);
    ref.read(checkIpNumProvider.notifier).add();
    await tester.pump();

    expect(detectionState.state.value.ipv4, isNull);
    expect(detectionState.state.value.ipv6, isNull);
    expect(find.text('2001:db8::10'), findsNothing);
    await unmount(tester);
  });

  testWidgets('an old snapshot stays visible while foreground refresh starts', (
    tester,
  ) async {
    await pump(tester);
    detectionState.state.value = detectionState.state.value.copyWith(
      checkedAt: DateTime.now().subtract(const Duration(minutes: 6)),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final beforeResume = detectionState.requestRevision;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(detectionState.state.value.isStale, isTrue);
    expect(
      find.text('2001:db8::10'),
      findsOneWidget,
      reason: 'the last successful IP remains visible until a new result arrives',
    );
    expect(detectionState.requestRevision, greaterThan(beforeResume));
    await unmount(tester);
  });
}
