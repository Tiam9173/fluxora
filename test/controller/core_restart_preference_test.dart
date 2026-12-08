import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Core extends Fake implements ClashHandlerInterface {
  int stops = 0;
  int starts = 0;
  int connectionResets = 0;
  int fakeIpResets = 0;
  int dnsResets = 0;
  int initializationChecks = 0;

  @override
  Future<bool> stopListener() async {
    stops++;
    // Test the production teardown decision without creating a real tunnel.
    throw StateError('Fixture listener stop rejected');
  }

  @override
  Future<bool> startListener() async {
    starts++;
    return true;
  }

  @override
  Future<bool> closeConnections() async {
    connectionResets++;
    return true;
  }

  @override
  Future<bool> flushFakeIP() async {
    fakeIpResets++;
    return true;
  }

  @override
  Future<bool> flushDnsCache() async {
    dnsResets++;
    return true;
  }

  @override
  Future<bool> get isInit async {
    initializationChecks++;
    return true;
  }

  @override
  Future<bool> setState(CoreState state) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface originalCore;
  late bool originalKeepService;
  late SharedPreferences prefs;
  late _Core core;
  late AppController controller;
  late WidgetRef ref;
  final nativeCalls = <String>[];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = (await preferences.sharedPreferencesCompleter.future)!;
    await AppLocalizations.load(const Locale('en'));
  });

  setUp(() async {
    originalCore = clashCore.clashInterface;
    originalKeepService = globalState.restartCoreKeepsService;
    core = _Core();
    clashCore.clashInterface = core;
    System.platformOverride = 'android';
    globalState.isInit = false;
    globalState.startTime = null;
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
      brightness: Brightness.light,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await prefs.clear();
    nativeCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), (call) async {
          nativeCalls.add(call.method);
          if (call.method != 'stopVpn') {
            throw StateError('Unexpected native request: ${call.method}');
          }
          return true;
        });
  });

  tearDown(() {
    controller.dispose();
    globalState.stopUpdateTasks();
    globalState.startTime = null;
    globalState.restartCoreKeepsService = originalKeepService;
    clashCore.clashInterface = originalCore;
    System.platformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), null);
  });

  Future<void> pumpController(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              controller = AppController(context, ref);
              globalState.appController = controller;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  for (final saved in [true, false, null]) {
    testWidgets('restart honors saved keep-service=$saved without settings UI', (
      tester,
    ) async {
      if (saved != null) {
        await prefs.setBool('restart_core_keeps_service', saved);
      }
      // Simulate cold-start/default or stale UI memory; storage is authoritative.
      globalState.restartCoreKeepsService = saved != true;
      await pumpController(tester);
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      await tester.runAsync(() async {
        await expectLater(
          controller.restartCore(),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'failed stage',
              'Fixture listener stop rejected',
            ),
          ),
        );
      });
      expect(core.stops, 1);
      expect(nativeCalls, saved == true ? isEmpty : ['stopVpn']);
      expect(ref.read(isRestartingCoreProvider), isFalse);
      expect(ref.read(runTimeProvider), isNotNull);
      expect(core.starts, 0);
    });
  }

  testWidgets('stopped restart resets Core without starting a VPN or profile', (
    tester,
  ) async {
    await pumpController(tester);
    await tester.runAsync(controller.restartCore);
    expect(core.connectionResets, 1);
    expect(core.fakeIpResets, 1);
    expect(core.dnsResets, 1);
    expect(core.initializationChecks, 1);
    expect(core.stops, 0);
    expect(core.starts, 0);
    expect(nativeCalls, isEmpty);
    expect(globalState.startTime, isNull);
    expect(ref.read(runTimeProvider), isNull);
    expect(ref.read(isRestartingCoreProvider), isFalse);
    expect(ref.read(currentProfileProvider), isNull);
  });
}
