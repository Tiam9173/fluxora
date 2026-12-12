import 'dart:async';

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
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'dart:io';

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _Core extends Fake implements ClashHandlerInterface {
  int proxyReads = 0;
  int emptyProxyReads = 0;
  bool acceptInit = false;
  bool acceptState = false;
  bool initialized = false;
  int initializationCalls = 0;
  int stateCalls = 0;
  int restarts = 0;
  Object? transportFailure;
  Completer<void>? initializationGate;
  @override
  Future<bool> get isInit async {
    if (transportFailure != null) throw transportFailure!;
    return initialized;
  }

  @override
  Future<bool> init(InitParams params) async {
    initializationCalls++;
    await initializationGate?.future;
    return initialized = acceptInit;
  }

  @override
  Future<bool> setState(CoreState state) async {
    stateCalls++;
    return acceptState;
  }

  @override
  Future<void> reStart() async {
    restarts++;
    transportFailure = null;
    initialized = false;
  }

  @override
  void startLog() {}
  @override
  void stopLog() {}

  @override
  Future<Map> getProxies() async {
    proxyReads++;
    if (emptyProxyReads-- > 0) return {};
    return {
      'GLOBAL': {
        'name': 'GLOBAL',
        'type': 'Selector',
        'now': 'Select',
        'all': ['Select'],
      },
      'Select': {
        'name': 'Select',
        'type': 'Selector',
        'now': 'node',
        'all': ['node'],
      },
      'node': {'name': 'node', 'type': 'Shadowsocks'},
    };
  }

  @override
  Future<String> getExternalProviders() async => '[]';
  @override
  Future<String> getMode() async => 'rule';
}

class _Controller extends AppController {
  _Controller(super.context, super.ref);
  bool connectionInitializationRan = false;
  int configurationReads = 0;
  @override
  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {}
  @override
  Future<void> initializeConnectionState({
    bool deferProfilePreparation = false,
  }) async {
    connectionInitializationRan = true;
  }

  @override
  Future<void> updateGroups({
    List<ExternalProvider>? preloadedProviders,
  }) async {
    configurationReads++;
    // Stop before window integration and background tasks. This test drives
    // production initialization with a fake Core, never native host services.
    throw StateError('Configuration boundary reached');
  }
}

class _GroupRefreshController extends AppController {
  _GroupRefreshController(super.context, super.ref);

  @override
  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {}

  @override
  Future<void> initializeConnectionState({
    bool deferProfilePreparation = false,
  }) => updateGroups();

  @override
  Future<void> autoUpdateProfiles() {
    // Stop before any window or network integration; group reads use real code.
    throw StateError('Group initialization boundary reached');
  }
}

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  for (final firstReadFails in [false, true]) {
    testWidgets(
      'startup reuses only successful group refreshes: failure=$firstReadFails',
      (tester) async {
        final originalCore = clashCore.clashInterface;
        final core = _Core()
          ..initialized = true
          ..emptyProxyReads = firstReadFails ? 4 : 0;
        clashCore.clashInterface = core;
        globalState.config = const Config(themeProps: ThemeProps());
        globalState.appState = AppState(
          viewSize: const Size(1200, 800),
          brightness: Brightness.light,
          version: 1,
          requests: FixedList(10),
          logs: FixedList(10),
          traffics: FixedList(10),
          totalTraffic: Traffic(),
          systemUiOverlayStyle: const SystemUiOverlayStyle(),
        );
        late _GroupRefreshController controller;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  controller = _GroupRefreshController(context, ref);
                  globalState.appController = controller;
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        final originalErrorHandler = FlutterError.onError;
        addTearDown(() {
          controller.dispose();
          clashCore.clashInterface = originalCore;
          FlutterError.onError = originalErrorHandler;
        });
        await tester.runAsync(
          () => expectLater(
            controller.init(),
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'boundary',
                'Group initialization boundary reached',
              ),
            ),
          ),
        );
        expect(core.proxyReads, firstReadFails ? 5 : 1);
        expect(controller.ref.read(groupsProvider), isNotEmpty);
      },
    );
  }

  for (final stage in ['initialization', 'state synchronization']) {
    testWidgets('rejected core $stage cannot continue startup', (tester) async {
      final originalCore = clashCore.clashInterface;
      final originalPaths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _Paths();
      final core = _Core()..acceptInit = stage != 'initialization';
      clashCore.clashInterface = core;
      globalState.config = const Config(themeProps: ThemeProps());
      globalState.appState = AppState(
        viewSize: const Size(1200, 800),
        brightness: Brightness.light,
        version: 1,
        requests: FixedList(10),
        logs: FixedList(10),
        traffics: FixedList(10),
        totalTraffic: Traffic(),
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      late _Controller controller;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      addTearDown(() {
        controller.dispose();
        clashCore.clashInterface = originalCore;
        PathProviderPlatform.instance = originalPaths;
      });
      final originalErrorHandler = FlutterError.onError;
      Object? failure;
      await tester.runAsync(() async {
        try {
          await controller.init();
        } catch (error) {
          failure = error;
        } finally {
          FlutterError.onError = originalErrorHandler;
        }
      });
      expect(
        failure,
        isA<StateError>().having(
          (e) => e.message,
          'failed stage',
          'Core did not acknowledge $stage',
        ),
      );
      expect(controller.connectionInitializationRan, isFalse);
      expect(globalState.appState.isInit, isFalse);
      expect(
        controller.ref.read(connectionOperationErrorProvider),
        contains(
          stage == 'initialization'
              ? appLocalizations.uiErrorCoreInitUnconfirmed
              : appLocalizations.uiErrorCoreSyncUnconfirmed,
        ),
      );

      // A later explicit retry reuses the same controller and configuration.
      core.acceptInit = true;
      core.acceptState = true;
      if (stage == 'initialization') {
        core.transportFailure = StateError('Transport disconnected');
      }
      await tester.runAsync(() async {
        final gate = Completer<void>();
        core.initializationGate = gate;
        try {
          final first = controller.init(retry: true);
          final second = controller.init(retry: true);
          expect(identical(first, second), isTrue);
          final result = expectLater(
            first,
            throwsA(
              isA<StateError>().having(
                (error) => error.message,
                'boundary',
                'Configuration boundary reached',
              ),
            ),
          );
          gate.complete();
          await result;
        } finally {
          FlutterError.onError = originalErrorHandler;
        }
      });
      expect(core.restarts, stage == 'initialization' ? 1 : 0);
      expect(core.initializationCalls, stage == 'initialization' ? 2 : 1);
      expect(core.stateCalls, stage == 'initialization' ? 1 : 2);
      expect(controller.connectionInitializationRan, isTrue);
      expect(controller.configurationReads, 1);
      expect(controller.ref.read(runTimeProvider), isNull);
    });
  }
}
