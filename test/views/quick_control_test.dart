import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/common/brand_icons.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/quick_control.dart';
import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';
import '../support/render_capture.dart';

class _Controller extends RecordingAppController {
  _Controller(super.context, super.ref);
  Completer<void>? command;
  int starts = 0;
  @override
  Future<void> updateStatus(bool start) {
    starts++;
    return (command = Completer<void>()).future;
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  tearDown(() {
    System.platformOverride = null;
    TunReadbackService.instance.lastReadback.value = null;
    SystemProxyReadbackService.instance.lastReadback.value = null;
  });
  late WidgetRef viewRef;
  late _Controller controller;

  Future<void> pump(
    WidgetTester tester, {
    String platform = 'android',
    Brightness brightness = Brightness.light,
    Size size = const Size(400, 820),
    double scale = 1,
    bool running = false,
    bool hasProfile = true,
    String? error,
    bool settings = false,
    bool showPanel = true,
    bool reduced = true,
    Locale locale = const Locale('zh', 'CN'),
  }) async {
    System.platformOverride = platform.toLowerCase();
    globalState.config = globalState.config.copyWith(
      profiles: hasProfile
          ? [
              const Profile(
                id: 'quick-test',
                autoUpdateDuration: Duration(days: 1),
                label: 'Test',
                currentGroupName: 'Proxy',
                selectedMap: {'Proxy': 'Tokyo • Streaming'},
              ),
            ]
          : [],
      currentProfileId: hasProfile ? 'quick-test' : null,
      networkProps: const NetworkProps(systemProxy: false),
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.appState = globalState.appState.copyWith(
      viewSize: size,
      brightness: brightness,
    );
    var first = true;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: locale,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: fluxoraMaterialTheme(
            ThemeData(
              platform: TargetPlatform.values.byName(platform),
              fontFamily: 'HarmonyOS_Sans',
              colorScheme: fluxoraSchemeFromSeed(
                brightness: brightness,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
            ),
            child: RepaintBoundary(
              key: const ValueKey('quick-capture'),
              child: child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              viewRef = ref;
              globalState.theme = CommonTheme.of(context, scale);
              globalState.measure = Measure.of(context, scale);
              if (first) {
                controller = _Controller(context, ref);
                globalState.appController = controller;
                first = false;
              }
              return Scaffold(
                body: settings
                    ? const QuickControlSettings()
                    : !showPanel
                    ? const SizedBox.expand()
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: QuickControlPanel(onClose: () {}),
                          ),
                        ),
                      ),
              );
            },
          ),
        ),
      ),
    );
    viewRef.read(initProvider.notifier).value = true;
    await tester.runAsync(() async {
      final image = ResizeImage(
        AssetImage(
          BrandIcons.asset(
            globalState.config.themeProps.appIconStyle,
            globalState.config.themeProps.useDarkIcon,
          ),
        ),
        width: 34,
      );
      await precacheImage(image, globalState.navigatorKey.currentContext!);
    });
    viewRef.read(groupsProvider.notifier).value = [
      Group(
        name: 'Proxy',
        type: GroupType.Selector,
        now: 'Tokyo • Streaming',
        all: [Proxy(name: 'Tokyo • Streaming', type: 'vless')],
      ),
    ];
    if (running) viewRef.read(runTimeProvider.notifier).value = 90000;
    if (error != null) {
      viewRef.read(connectionOperationErrorProvider.notifier).state = error;
    }
    viewRef.read(connectionCheckProvider.notifier).state = running
        ? ConnectionCheck.reachable
        : ConnectionCheck.untested;
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    const dir = String.fromEnvironment('QUICK_CONTROL_CAPTURE_DIR');
    if (dir.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('quick-capture')),
        '$dir/$name.png',
      );
    }
  }

  for (final platform in ['windows', 'macOS', 'linux', 'android', 'iOS']) {
    for (final brightness in Brightness.values) {
      testWidgets('$platform $brightness renders with real Flutter', (
        tester,
      ) async {
        await pump(
          tester,
          platform: platform,
          brightness: brightness,
          running: true,
        );
        expect(find.text(appLocalizations.connectionConnected), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(tester, '$platform-${brightness.name}');
      });
    }
  }

  testWidgets('320px large text long error remains scrollable', (tester) async {
    await pump(
      tester,
      size: const Size(320, 640),
      scale: 2,
      error: 'Permission denied. ' * 10,
    );
    await capture(tester, 'android-320-large-error');
    await tester.ensureVisible(
      find.byKey(const ValueKey('quick-control-power')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stale and smart-paused traffic is never shown as live speed', (
    tester,
  ) async {
    await pump(tester, running: true);
    final traffic = Traffic(up: 1024, down: 2048);
    viewRef.read(trafficsProvider.notifier).addTraffic(traffic);
    await tester.pump();
    expect(find.text('${traffic.down}/s'), findsOneWidget);
    traffic.id -= 6000;
    dashboardRefreshManager.tick1s.value++;
    await tester.pump();
    expect(find.text('${traffic.down}/s'), findsNothing);
    final fresh = Traffic(up: 2048, down: 4096);
    viewRef.read(trafficsProvider.notifier).addTraffic(fresh);
    viewRef.read(isSmartStoppedProvider.notifier).set(true);
    await tester.pump();
    expect(find.text('${fresh.down}/s'), findsNothing);
    viewRef.read(isSmartStoppedProvider.notifier).set(false);
    await tester.pump();
    expect(find.text('${fresh.down}/s'), findsOneWidget);
  });
  testWidgets('no profile state offers settings without enabling power', (
    tester,
  ) async {
    await pump(tester, hasProfile: false);
    expect(find.text(appLocalizations.checkOrAddProfile), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('quick-control-power')),
    );
    expect(button.onPressed, isNull);
    await capture(tester, 'no-profile');
  });

  testWidgets('TUN only shows enabled after OS observation confirms it', (
    tester,
  ) async {
    await pump(tester, running: true, platform: 'windows');
    viewRef.read(realTunEnableProvider.notifier).value = true;
    TunReadbackService.instance.lastReadback.value = TunReadback.unknown(
      'windows',
    );
    await tester.pumpAndSettle();
    final unknown = find.widgetWithText(CheckboxListTile, appLocalizations.tun);
    expect(unknown, findsOneWidget);
    expect(tester.widget<CheckboxListTile>(unknown).value, isNull);
    TunReadbackService.instance.lastReadback.value = TunReadback(
      actualState: TunActualState.disabled,
      platform: 'windows',
      checkedAt: DateTime.now(),
    );
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(SwitchListTile, appLocalizations.tun);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    TunReadbackService.instance.lastReadback.value = TunReadback(
      actualState: TunActualState.enabled,
      platform: 'windows',
      checkedAt: DateTime.now(),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
  });
  testWidgets(
    'pending click coalesces, failure stays visible and retry succeeds',
    (tester) async {
      await pump(tester);
      final power = find.byKey(const ValueKey('quick-control-power'));
      await tester.ensureVisible(power);
      await tester.tap(power);
      await tester.pump();
      await tester.tap(power);
      expect(controller.starts, 1);
      controller.command!.completeError(
        StateError('stop failed password=synthetic-secret'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('synthetic-secret'), findsNothing);
      expect(find.textContaining('[REDACTED]'), findsOneWidget);
      await capture(tester, 'failure');
      await tester.ensureVisible(power);
      await tester.tap(power);
      expect(controller.starts, 2);
      controller.command!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('[REDACTED]'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'system proxy displays the observed state after a refused disable',
    (tester) async {
      await pump(tester, running: true, platform: 'windows');
      viewRef.read(systemProxyAppliedProvider.notifier).state = null;
      SystemProxyReadbackService.instance.lastReadback.value =
          SystemProxyReadback(
            actualState: SystemProxyActualState.enabled,
            platform: 'windows',
            checkedAt: DateTime.now(),
            host: '127.0.0.1',
            port: 7890,
          );
      await tester.pumpAndSettle();
      final toggle = find.widgetWithText(
        SwitchListTile,
        appLocalizations.systemProxy,
      );
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      SystemProxyReadbackService.instance.lastReadback.value =
          SystemProxyReadback.unknown('windows');
      await tester.pumpAndSettle();
      final unknown = find.widgetWithText(
        CheckboxListTile,
        appLocalizations.systemProxy,
      );
      expect(tester.widget<CheckboxListTile>(unknown).value, isNull);
    },
  );
  testWidgets(
    'all shared lifecycle states update without changing the controller',
    (tester) async {
      await pump(tester);
      viewRef.read(connectionTargetProvider.notifier).state = true;
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.quickControlCancelStart),
        findsOneWidget,
      );
      await capture(tester, 'starting');
      viewRef.read(connectionTargetProvider.notifier).state = false;
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.stopVpn), findsOneWidget);
      viewRef.read(connectionTargetProvider.notifier).state = null;
      viewRef.read(isSmartStoppedProvider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.coreSuspended), findsOneWidget);
      await capture(tester, 'suspended');
      expect(controller.starts, 0);
    },
  );
  testWidgets(
    'quick settings visibility and reset do not change network config',
    (tester) async {
      await pump(tester, settings: true, platform: 'windows');
      final before = viewRef.read(networkSettingProvider);
      viewRef
          .read(appSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              quickControl: const QuickControlPreferences(showMode: false),
            ),
          );
      await tester.pumpAndSettle();
      await capture(tester, 'settings');
      final reset = find.text(appLocalizations.quickControlRestore);
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(
        viewRef.read(appSettingProvider).quickControl,
        const QuickControlPreferences(),
      );
      expect(viewRef.read(networkSettingProvider), before);
    },
  );
  testWidgets('panel opens and closes 100 times with no stacked routes', (
    tester,
  ) async {
    await pump(tester);
    for (var i = 0; i < 100; i++) {
      final opened = showQuickControl();
      await tester.pumpAndSettle();
      unawaited(showQuickControl());
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await opened;
      expect(find.byType(Dialog), findsNothing);
    }
    expect(controller.starts, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion removes the panel route transition', (
    tester,
  ) async {
    await pump(tester);
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.byType(Dialog)))!;
    expect(route.transitionDuration, Duration.zero);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await opened;
  });

  for (final locale in [const Locale('en'), const Locale('zh', 'TW')]) {
    testWidgets(
      '$locale has named controls, usable targets and keyboard close',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await pump(tester, locale: locale, size: const Size(420, 900));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await capture(tester, 'locale-${locale.toLanguageTag()}');
          final opened = showQuickControl();
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          await opened;
          expect(find.byType(Dialog), findsNothing);
          await tester.pumpWidget(const SizedBox());
          // Verify the panel releases its shared clock subscription on teardown.
          // ignore: invalid_use_of_protected_member
          expect(dashboardRefreshManager.tick1s.hasListeners, isFalse);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('panel animation is interruptible and settles without ticking', (
    tester,
  ) async {
    await pump(tester, reduced: false, showPanel: false);
    final opened = showQuickControl();
    await tester.pump();
    for (var frame = 0; frame < 7; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      await capture(tester, 'motion-$frame');
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await opened;
    expect(tester.binding.transientCallbackCount, 0);
    final interrupted = showQuickControl();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await interrupted;
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notification quick control waits for UI and is consumed once', (
    tester,
  ) async {
    await pump(tester);
    const channel = MethodChannel('vpn');
    String? pending = 'quickControl';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'isCardOnlyLaunch') return false;
      if (call.method == 'consumePendingNotificationAction') {
        final value = pending;
        pending = null;
        return value;
      }
      return null;
    });
    addTearDown(() {
      globalState.isService = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    globalState.isService = true;
    final listener = Vpn();
    await listener.consumePendingNotificationAction();
    expect(pending, 'quickControl');
    globalState.isService = false;
    viewRef.read(initProvider.notifier).value = false;
    await listener.consumePendingNotificationAction();
    expect(pending, 'quickControl');
    viewRef.read(initProvider.notifier).value = true;
    await Future.wait([
      listener.consumePendingNotificationAction(),
      listener.consumePendingNotificationAction(),
    ]);
    await tester.pumpAndSettle();
    expect(pending, isNull);
    expect(find.byType(Dialog), findsOneWidget);
    expect(controller.starts, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets('opening settings closes the old panel and can open it again', (
    tester,
  ) async {
    await pump(tester);
    final opened = showQuickControl();
    await tester.pumpAndSettle();
    final oldRoute = ModalRoute.of(tester.element(find.byType(Dialog)))!;
    await tester.tap(
      find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byIcon(Icons.tune_rounded),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(QuickControlSettings), findsOneWidget);
    expect(oldRoute.isActive, isFalse);
    await opened;
    await tester.tap(
      find.widgetWithText(FilledButton, appLocalizations.quickControlTitle),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });
}
