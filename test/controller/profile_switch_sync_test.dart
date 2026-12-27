import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:code_forge/code_forge.dart' show RustLib;
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/common/dns_config_document.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/core_health_service.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/clash_manager.dart';
import 'package:fluxora/views/config/dns.dart';
import 'package:fluxora/views/profiles/profiles.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart';
import 'package:fluxora/views/proxies/proxies.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:yaml/yaml.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../support/render_capture.dart';
import '../support/test_localizations.dart';

class _FailOnceStore extends InMemorySharedPreferencesStore {
  _FailOnceStore() : super.empty();
  bool fail = true;
  @override
  Future<bool> setValue(String type, String key, Object value) async {
    if (fail && key == 'flutter.$configKey') {
      fail = false;
      return false;
    }
    return super.setValue(type, key, value);
  }
}

class _FailConfigWriteCountStore extends InMemorySharedPreferencesStore {
  _FailConfigWriteCountStore(this.failCount) : super.empty();
  int failCount;

  @override
  Future<bool> setValue(String type, String key, Object value) async {
    if (failCount > 0 && key == 'flutter.$configKey') {
      failCount--;
      return false;
    }
    return super.setValue(type, key, value);
  }
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _LoopbackHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = (_) => 'DIRECT';
    return client;
  }
}

class _Core extends Fake
    implements ClashHandlerInterface, AndroidClashInterface {
  int providerReads = 0;
  int configReads = 0;
  int configReadsInFlight = 0;
  int maxConfigReadsInFlight = 0;
  final providerRequests = <Map>[];
  Completer<String>? pendingTotalTraffic;
  Completer<String>? pendingTraffic;
  Completer<void>? trafficReadStarted;
  bool providerCacheAvailable = true;
  Completer<void>? pendingProviderRead;
  Completer<void>? pendingConfigRead;
  Future<void> Function()? beforeConfigRead;
  Future<void> Function()? beforeProxiesRead;
  Completer<void>? updateStarted;
  Completer<String>? pendingUpdate;
  final setupSelections = <String>[];
  int listenerStarts = 0;
  int listenerStops = 0;
  bool stopAccepted = true;
  Object? stopError;
  int externalProviderReads = 0;
  Completer<String>? pendingExternalProviders;
  int proxyReads = 0;
  final privateDnsUpdates = <String>[];
  final delayRequests = <(String, String)>[];
  final hopDelayRequests = <(String, String, String)>[];
  String privateDnsError = '';
  String dnsValidationError = '';
  String? rejectDnsListen;
  Completer<void>? dnsValidationStarted;
  Completer<void>? pendingDnsValidation;
  Completer<void>? dnsSetupStarted;
  Completer<void>? pendingDnsSetup;
  final dnsConfigurations = <Map>[];
  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    if (method == ActionMethod.updateAndroidPrivateDns) {
      privateDnsUpdates.add(data as String);
      return privateDnsError as T;
    }
    if (method != ActionMethod.readProviderNodes) {
      throw StateError('Unexpected action $method');
    }
    final request = jsonDecode(data as String) as Map;
    providerRequests.add(request);
    if (request['prefer-cache'] != true || !providerCacheAvailable) {
      await pendingProviderRead?.future;
    }
    providerReads++;
    return Result.success([
          {
            'name': 'remote-$providerReads',
            'type': 'trojan',
            'server': 'tls.example.test',
            'port': 443,
            'password': 'fixture',
            'sni': 'tls.example.test',
            'skip-cert-verify': false,
          },
        ])
        as T;
  }

  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async {
    dnsValidationStarted?.complete();
    dnsValidationStarted = null;
    await pendingDnsValidation?.future;
    if (dnsValidationError.isNotEmpty) return dnsValidationError;
    final raw = loadYaml(config);
    final seenNames = <String>{'DIRECT', 'REJECT'};
    for (final item in [...?raw['proxies'], ...?raw['proxy-groups']]) {
      final name = item['name'] as String;
      if (!seenNames.add(name)) return 'proxy $name is the duplicate name';
    }
    final names = {
      for (final item in [...?raw['proxies'], ...?raw['proxy-groups']])
        item['name'],
      'DIRECT',
      'REJECT',
    };
    for (final rule in (raw['rules'] as List? ?? const [])) {
      final target = ParsedRule.parseString(rule as String).ruleTarget;
      if (target != null && !names.contains(target)) return 'missing $target';
    }
    return '';
  }

  @override
  Future<bool> setState(CoreState state) async => true;
  @override
  Future<bool> get isInit async => true;
  @override
  Future<bool> flushFakeIP() async => true;
  @override
  Future<bool> startListener() async {
    listenerStarts++;
    return true;
  }

  @override
  Future<bool> stopListener() async {
    listenerStops++;
    if (stopError != null) throw stopError!;
    return stopAccepted;
  }

  @override
  void resetTraffic() {}
  String node = 'A-node';
  bool rejectB = false;
  bool rejectC = false;
  int emptyReads = 0;
  String groupType = 'Selector';
  String? nativeLock;
  final changes = <ChangeProxyParams>[];
  final setups = <String>[];
  final startedB = Completer<void>();
  Completer<void>? releaseB;
  Completer<void>? pendingSetup;
  int? appliedPort;
  @override
  Future<String> changeProxy(ChangeProxyParams params) async {
    changes.add(params);
    return '';
  }

  final flush = Completer<bool>();
  final closedForNodes = <String>[];
  Completer<bool>? pendingClose;
  @override
  Future<bool> forceGc({bool forceFreeOSMemory = false}) async => true;
  @override
  Future<bool> closeConnections() async {
    closedForNodes.add(node);
    return await pendingClose?.future ?? true;
  }

  @override
  Future<bool> flushDnsCache() => flush.future;
  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    configReads++;
    configReadsInFlight++;
    if (configReadsInFlight > maxConfigReadsInFlight) {
      maxConfigReadsInFlight = configReadsInFlight;
    }
    try {
      await beforeConfigRead?.call();
      await pendingConfigRead?.future;
      final config =
          jsonDecode(jsonEncode(loadYaml(await File(path).readAsString())))
              as Map<String, dynamic>;
      config['rule'] = config.remove('rules');
      return Result.success(config);
    } finally {
      configReadsInFlight--;
    }
  }

  @override
  Future<String> setupConfig(SetupParams params) async {
    final config = loadYaml(
      await File(await appPath.configFilePath).readAsString(),
    );
    final name = (config['proxies'] as List).first['name'] as String;
    dnsConfigurations.add(config['dns'] as Map);
    dnsSetupStarted?.complete();
    dnsSetupStarted = null;
    await pendingDnsSetup?.future;
    if (rejectDnsListen != null && config['dns']['listen'] == rejectDnsListen) {
      return 'Rejected DNS listener';
    }
    appliedPort = config['mixed-port'] as int?;
    setups.add(name);
    setupSelections.add('$name/${params.selectedMap['Select'] ?? ''}');
    if (releaseB case final release? when name == 'B-node') {
      startedB.complete();
      await release.future;
    }
    if (name == 'B-node' && pendingSetup != null) await pendingSetup!.future;
    if (rejectB && name == 'B-node') {
      throw StateError('Invalid B configuration');
    }
    if (rejectC && name == 'C-node') {
      throw StateError('Invalid C configuration');
    }
    node = name;
    return '';
  }

  @override
  Future<String> updateConfig(
    UpdateParams params, {
    String? externalController,
  }) async {
    updateStarted?.complete();
    updateStarted = null;
    final error = await pendingUpdate?.future ?? '';
    if (error.isEmpty) appliedPort = params.mixedPort;
    return error;
  }

  @override
  Future<AndroidVpnOptions?> getAndroidVpnOptions() async => AndroidVpnOptions(
    enable: true,
    port: appliedPort ?? 17893,
    accessControl: null,
    allowBypass: true,
    systemProxy: false,
    bypassDomain: const [],
    ipv4Address: '172.19.0.1/30',
    ipv6Address: 'fdfe:dcba:9876::1/126',
    dnsServerAddress: '172.19.0.2',
  );

  @override
  Future<String> getExternalProviders() async {
    externalProviderReads++;
    return await pendingExternalProviders?.future ?? '[]';
  }

  @override
  Future<String> getMode() async => 'rule';
  @override
  bool get hasLiveProcess => true;
  @override
  Future<String> asyncTestDelay(String url, String proxyName) async {
    delayRequests.add((url, proxyName));
    return jsonEncode(Delay(name: proxyName, url: url, value: 42));
  }

  @override
  Future<String> asyncTestHopDelay(
    String url,
    String proxyName,
    String provider, {
    required bool Function() isCurrent,
  }) async {
    hopDelayRequests.add((url, proxyName, provider));
    return isCurrent()
        ? jsonEncode(Delay(name: proxyName, url: url, value: 42))
        : '';
  }

  @override
  Future<String> getTraffic() async {
    trafficReadStarted?.complete();
    return await pendingTraffic?.future ?? '{"up":1234,"down":5678}';
  }

  @override
  Future<String> getTotalTraffic() async =>
      await pendingTotalTraffic?.future ?? '{"up":0,"down":0}';

  @override
  Future<Map> getProxies() async {
    proxyReads++;
    await beforeProxiesRead?.call();
    if (emptyReads > 0) {
      emptyReads--;
      return {};
    }
    return {
      'GLOBAL': {
        'name': 'GLOBAL',
        'type': 'Selector',
        'now': 'Select',
        'all': ['Select'],
      },
      'Select': {
        'name': 'Select',
        'type': groupType,
        if (nativeLock != null) 'fixed': nativeLock,
        'now': node,
        'all': [node],
      },
      node: {'name': node, 'type': 'Shadowsocks'},
    };
  }
}

class _ProbeClient extends Fake implements HttpClient {
  _ProbeClient(this.reply);
  final int Function(Uri, String?) reply;
  @override
  Duration? connectionTimeout;
  @override
  String Function(Uri)? findProxy;
  @override
  bool Function(X509Certificate, String, int)? badCertificateCallback;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      _ProbeRequest(reply(url, findProxy?.call(url)));
  @override
  void close({bool force = false}) {}
}

class _ProbeRequest extends Fake implements HttpClientRequest {
  _ProbeRequest(this.status);
  final int status;
  @override
  HttpConnectionInfo get connectionInfo => _ProbeSocket();
  @override
  bool followRedirects = true;
  @override
  Future<HttpClientResponse> close() async => _ProbeResponse(status);
}

class _ProbeSocket extends Fake implements HttpConnectionInfo {
  @override
  int get localPort => 45678;
}

class _ProbeResponse extends Fake implements HttpClientResponse {
  _ProbeResponse(this.statusCode);
  @override
  final int statusCode;
}

class _StoppedController extends AppController {
  _StoppedController(super.context, super.ref);
  final requested = <bool>[];
  int applied = 0;

  @override
  Future<void> updateStatus(bool isStart) async => requested.add(isStart);
  @override
  Future<void> applyProfile({
    bool silence = false,
    bool preferCachedProviderNodes = false,
  }) async {
    applied++;
  }

  @override
  void addCheckIpNumDebounce() {}
}

class _Controller extends AppController {
  _Controller(super.context, super.ref, {super.authorizeCore});
  bool runTrafficUpdatesForTest = false;
  Future<void>? lastChange;
  Future<void>? lastApply;
  Future<void>? lastAggregateSave;
  Completer<void>? nextApplyStarted;
  int restarts = 0;
  bool observeRestartsForTest = false;

  @override
  Future<void> restartCore() async {
    if (observeRestartsForTest) {
      restarts++;
    } else {
      await super.restartCore();
    }
  }

  @override
  Future<void> saveAggregate(
    AggregateProfile aggregate, {
    bool applyIfActive = true,
  }) => lastAggregateSave = super.saveAggregate(
    aggregate,
    applyIfActive: applyIfActive,
  );

  @override
  Future<void> applyProfile({
    bool silence = false,
    bool preferCachedProviderNodes = false,
  }) {
    final applied = lastApply = super.applyProfile(
      silence: silence,
      preferCachedProviderNodes: preferCachedProviderNodes,
    );
    nextApplyStarted?.complete();
    nextApplyStarted = null;
    return applied;
  }

  @override
  Future<void> handleChangeProfile({
    bool hardRestart = false,
    required String? previousProfileId,
  }) {
    return lastChange = super.handleChangeProfile(
      hardRestart: hardRestart,
      previousProfileId: previousProfileId,
    );
  }

  @override
  void addCheckIpNumDebounce() {}
  @override
  Future<void> updateTraffic() async {
    if (runTrafficUpdatesForTest) await super.updateTraffic();
  }

  @override
  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {}

  @override
  Future<void> autoUpdateProfiles() async {}

  @override
  Future<void> autoCheckUpdate() async {}

  @override
  void scheduleIdleGc({Duration delay = const Duration(seconds: 2)}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const scriptDll = String.fromEnvironment('SCRIPT_DLL');
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    // Exercise the real config/start/switch path through a system-style parent
    // alias on every host, including when no local mesh nodes exist.
    final originalDataDir = appPath.dataDir;
    final dataDir = await originalDataDir.future;
    final sandbox = await Directory.systemTemp.createTemp(
      'profile-path-alias-',
    );
    final alias = await Link(
      p.join(sandbox.path, 'data'),
    ).create(dataDir.parent.path);
    appPath.dataDir = Completer<Directory>()
      ..complete(Directory(p.join(alias.path, p.basename(dataDir.path))));
    addTearDown(() async {
      appPath.dataDir = originalDataDir;
      await alias.delete();
      await sandbox.delete();
    });
    if (scriptDll.isNotEmpty) {
      await RustLib.init(externalLibrary: ExternalLibrary.open(scriptDll));
    }
    if (scriptDll.isNotEmpty ||
        const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      final font = File('C:/Windows/Fonts/msyh.ttc');
      if (await font.exists()) {
        await (FontLoader('ScriptFixture')..addFont(
              font.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
            ))
            .load();
      }
    }
  });
  late _Core core;
  late ClashHandlerInterface original;
  late WidgetRef ref;
  late _Controller controller;
  const profiles = [
    Profile(
      id: 'switch-A',
      label: 'A',
      url: 'https://example.invalid/A',
      autoUpdateDuration: Duration(days: 1),
    ),
    Profile(
      id: 'switch-B',
      label: 'B',
      url: 'https://example.invalid/B',
      autoUpdateDuration: Duration(days: 1),
    ),
  ];
  final thirdProfile = profiles.first.copyWith(id: 'switch-C', label: 'C');

  setUp(() async {
    globalState.isInit = false;
    PathProviderPlatform.instance = _Paths();
    original = clashCore.clashInterface;
    core = _Core();
    clashCore.clashInterface = core;
    System.platformOverride = 'android';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), (call) async {
          return call.method == 'getPrivateDnsServerName' ? '' : null;
        });
    await AppLocalizations.load(const Locale('en'));
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    globalState.config = Config(
      themeProps: const ThemeProps(),
      profiles: profiles,
      currentProfileId: profiles.first.id,
      vpnProps: const VpnProps(
        portFallback: false,
        controllerPortFallback: false,
      ),
    );
    globalState.appState = AppState(
      viewSize: const Size(390, 844),
      brightness: Brightness.dark,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    for (final profile in [...profiles, thirdProfile]) {
      await (await profile.getFile()).writeAsString('''
proxies:
  - {name: ${profile.label}-node, type: ss, server: example.invalid, port: 443, cipher: aes-128-gcm, password: fixture}
proxy-groups:
  - {name: Select, type: select, proxies: [${profile.label}-node]}
rules: ['MATCH,Select']
''');
    }
  });
  tearDown(() {
    if (globalState.hasAppController) globalState.appController.dispose();
    // Silent desktop startup hides the test window and schedules background cleanup.
    if (system.isDesktop) globalState.handleForeground();
    globalState.isInit = false;
    if (!core.flush.isCompleted) core.flush.complete(true);
    globalState.stopUpdateTasks();
    clashCore.clashInterface = original;
    System.platformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), null);
    globalState.androidPrivateDnsServerName = null;
    globalState.startTime = null;
  });

  Future<void> pumpStartup(
    WidgetTester tester, {
    bool systemProxy = true,
    bool windowVisible = true,
    Future<AuthorizeCode> Function({required bool currentCoreUsesHelper})?
    authorizeCore,
  }) async {
    System.platformOverride = 'windows';
    const windowChannel = MethodChannel('window_manager');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      windowChannel,
      (call) async => switch (call.method) {
        'isVisible' => windowVisible,
        'isMinimized' => false,
        'show' || 'hide' || 'focus' || 'setSkipTaskbar' => null,
        _ => throw StateError('Unexpected window action ${call.method}'),
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        windowChannel,
        null,
      );
    });
    globalState.config = globalState.config.copyWith(
      networkProps: NetworkProps(systemProxy: systemProxy),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              controller = _Controller(
                context,
                ref,
                authorizeCore: authorizeCore,
              );
              globalState.appController = controller;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Future<void> waitForStartupGroups(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 200 && ref.read(groupsProvider).isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(ref.read(groupsProvider).last.all.single.name, 'A-node');
  }

  for (final failure in ['rejected', 'exception']) {
    testWidgets('an unconfirmed $failure stop retains a retryable session', (
      tester,
    ) async {
      await pumpStartup(tester);
      globalState.startTime = DateTime(2026, 12, 6);
      ref.read(runTimeProvider.notifier).value = 1000;
      final prefs = await tester.runAsync(
        () => preferences.sharedPreferencesCompleter.future,
      );
      await tester.runAsync(() => prefs!.setBool('is_vpn_running', true));
      core.stopAccepted = false;
      if (failure == 'exception') {
        core.stopError = StateError('fixture stop failed');
      }
      await tester.runAsync(
        () => expectLater(
          controller.updateStatus(false),
          throwsA(isA<StateError>()),
        ),
      );
      expect(globalState.isStart, isTrue);
      expect(ref.read(runTimeProvider), isNotNull);
      expect(prefs!.getBool('is_vpn_running'), isFalse);
      expect(ref.read(connectionTargetProvider), isNull);
      core.stopAccepted = true;
      core.stopError = null;
      await tester.runAsync(() => controller.updateStatus(false));
      expect(globalState.isStart, isFalse);
      expect(ref.read(runTimeProvider), isNull);
      expect(prefs.getBool('is_vpn_running'), isFalse);
    });
  }

  testWidgets(
    'partial Android stop remains retryable until the core confirms',
    (tester) async {
      await pumpStartup(tester);
      System.platformOverride = 'android';
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      core.stopAccepted = false;
      var stops = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('service'),
        (call) async {
          if (call.method == 'stopVpn') {
            stops++;
            return true;
          }
          throw StateError('Unexpected service call ${call.method}');
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('service'),
          null,
        ),
      );
      await tester.runAsync(
        () => expectLater(
          controller.updateStatus(false),
          throwsA(isA<StateError>()),
        ),
      );
      expect(stops, greaterThan(0));
      expect(ref.read(connectionTargetProvider), isNull);
      expect(ref.read(runTimeProvider), isNotNull);
      core.stopAccepted = true;
      await tester.runAsync(() => controller.updateStatus(false));
      expect(ref.read(runTimeProvider), isNull);
      expect(globalState.startTime, isNull);
    },
  );

  testWidgets('an unconfirmed user stop cannot trigger automatic recovery', (
    tester,
  ) async {
    await pumpStartup(tester);
    globalState.startTime = DateTime.now();
    ref.read(runTimeProvider.notifier).value = 1000;
    core.stopAccepted = false;
    CoreHealthService.desktopOverride = true;
    CoreHealthService.coreProbeOverride = (_) async => false;
    controller.observeRestartsForTest = true;
    controller.startCoreWatchdog();
    addTearDown(() {
      controller.stopCoreWatchdog();
      CoreHealthService.desktopOverride = null;
      CoreHealthService.coreProbeOverride = null;
    });
    await tester.runAsync(
      () => expectLater(
        controller.updateStatus(false),
        throwsA(isA<StateError>()),
      ),
    );
    await tester.pump(const Duration(seconds: 12));
    await tester.pump();
    expect(controller.restarts, 0);
  });

  testWidgets(
    'a refused stop clears recovery intent without claiming stopped',
    (tester) async {
      await pumpStartup(tester);
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      final prefs = await tester.runAsync(
        () => preferences.sharedPreferencesCompleter.future,
      );
      await tester.runAsync(() async {
        await prefs!.setBool('is_vpn_running', true);
        await prefs.setBool('is_tun_running', true);
      });
      core.stopAccepted = false;
      await tester.runAsync(
        () => expectLater(
          controller.updateStatus(false),
          throwsA(isA<StateError>()),
        ),
      );
      expect(ref.read(runTimeProvider), isNotNull);
      expect(prefs!.getBool('is_vpn_running'), isFalse);
      expect(prefs.getBool('is_tun_running'), isFalse);
    },
  );

  testWidgets(
    'native listeners are idempotent and controller disposal does not stop VPN',
    (tester) async {
      await pumpStartup(tester);
      System.platformOverride = 'android';
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('service'),
        (call) async {
          calls.add(call.method);
          return call.method == 'status' ? false : true;
        },
      );
      addTearDown(() {
        controller.dispose();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('service'),
          null,
        );
      });
      Future<void> nativeStop() =>
          tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            'service',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('runStateChanged', 'STOP'),
            ),
            (_) {},
          );
      controller.startNativeEventListening();
      controller.startNativeEventListening();
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      await tester.runAsync(() async {
        await nativeStop();
        for (var i = 0; i < 50 && globalState.isStart; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      expect(core.listenerStops, 1);
      expect(ref.read(runTimeProvider), isNull);
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      final oldCalls = calls.length;
      controller.startCoreWatchdog();
      controller.startWakelockAutoRecovery();
      controller.dispose();
      controller.dispose();
      await nativeStop();
      await tester.pump(const Duration(minutes: 4));
      expect(calls.length, oldCalls);
      expect(core.listenerStops, 1);
      expect(ref.read(runTimeProvider), isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'restart ignores its own STOP event but obeys a later user stop',
    (tester) async {
      await pumpStartup(tester);
      System.platformOverride = 'android';
      controller.startNativeEventListening();
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      core.flush.complete(true);
      final gate = core.pendingConfigRead = Completer<void>();
      final prefs = await tester.runAsync(
        () => preferences.sharedPreferencesCompleter.future,
      );
      await tester.runAsync(
        () => prefs!.setBool(Preferences.restartCoreKeepsServiceKey, false),
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('service'), (
        call,
      ) async {
        if (call.method == 'stopVpn') {
          await messenger.handlePlatformMessage(
            'service',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('runStateChanged', 'STOP'),
            ),
            (_) {},
          );
        }
        if (call.method == 'startVpn') {
          throw StateError('cancelled restart must not start a VPN');
        }
        return call.method == 'status' ? false : true;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          const MethodChannel('service'),
          null,
        ),
      );
      await tester.runAsync(() async {
        final restart = controller.restartCore();
        try {
          for (var i = 0; i < 200 && core.configReads == 0; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
          expect(
            core.configReads,
            1,
            reason: 'the restart must survive its own tunnel teardown',
          );
          await controller
              .updateStatus(false)
              .timeout(const Duration(seconds: 1));
          await restart;
          expect(core.listenerStarts, 0);
          expect(ref.read(runTimeProvider), isNull);
          expect(ref.read(isRestartingCoreProvider), false);
          expect(ref.read(connectionTargetProvider), isNull);
        } finally {
          gate.complete();
          await restart;
        }
      });
    },
  );

  testWidgets('a late visibility response cannot resurrect stopped runtime', (
    tester,
  ) async {
    await pumpStartup(tester);
    globalState.startTime = DateTime.now();
    ref.read(runTimeProvider.notifier).value = 1000;
    final visible = Completer<bool>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async => call.method == 'isVisible' ? visible.future : false,
    );
    final tick = controller.updateRunTime();
    await tester.pump();
    await tester.runAsync(() => controller.updateStatus(false));
    visible.complete(true);
    await tick;
    expect(ref.read(runTimeProvider), isNull);
    expect(globalState.startTime, isNull);
  });

  for (final read in ['speed', 'total']) {
    testWidgets('a late $read read cannot repopulate stopped traffic', (
      tester,
    ) async {
      await pumpStartup(tester);
      globalState.startTime = DateTime.now();
      ref.read(runTimeProvider.notifier).value = 1000;
      controller.runTrafficUpdatesForTest = true;
      final pending = Completer<String>();
      if (read == 'speed') {
        core.pendingTraffic = pending;
      } else {
        core.pendingTotalTraffic = pending;
      }
      final tick = controller.updateTraffic();
      await tester.pump();
      await tester.runAsync(() => controller.updateStatus(false));
      pending.complete('{"up":1234,"down":5678}');
      await tick;
      expect(ref.read(trafficsProvider).list, isEmpty);
      expect(ref.read(totalTrafficProvider).up.value, 0);
      expect(ref.read(totalTrafficProvider).down.value, 0);
    });
  }

  testWidgets('foreground native stop updates the live runtime provider', (
    tester,
  ) async {
    await pumpStartup(tester);
    final subscription = ProviderScope.containerOf(
      controller.context,
      listen: false,
    ).listen(runTimeProvider, (_, _) {});
    addTearDown(subscription.close);
    System.platformOverride = 'android';
    globalState.startTime = DateTime.now();
    ref.read(runTimeProvider.notifier).value = 1000;
    const channel = MethodChannel('service');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => false,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await globalState.syncVpnState();
    expect(ref.read(runTimeProvider), isNull);
    expect(globalState.startTime, isNull);
  });

  testWidgets('opening Android UI adopts the running scripted tile session', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    const channel = MethodChannel('service');
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      return switch (call.method) {
        'runState' => 'START',
        'status' => true,
        _ => throw StateError('Unexpected service mutation ${call.method}'),
      };
    });
    addTearDown(() {
      globalState.testStartTimeOverride = null;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    globalState.testStartTimeOverride = DateTime.now().subtract(
      const Duration(minutes: 5),
    );
    globalState.config = globalState.config.copyWith(
      profiles: [profiles.first.copyWith(useScriptOverride: true)],
      scriptProps: const ScriptProps(
        currentId: 'tile-script',
        scripts: [
          Script(
            id: 'tile-script',
            label: 'Tile',
            content: 'function main(c) { return c; }',
          ),
        ],
      ),
    );
    await tester.runAsync(controller.initializeConnectionState);
    expect(core.setups, isEmpty);
    expect(controller.effectiveMixedPort, 17893);
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((config) => config.copyWith(mixedPort: 17894));
    expect(controller.effectiveMixedPort, 17893);
    expect(controller.lastApply, isNull);
    expect(core.listenerStarts, 0);
    expect(globalState.startTime, globalState.testStartTimeOverride);
    expect(ref.read(runTimeProvider), isNotNull);
    expect(calls, isNot(contains('stopVpn')));
    globalState.stopUpdateTasks();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Android user stop overrides stale recovery and auto-run', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    ref
        .read(appSettingProvider.notifier)
        .updateState((s) => s.copyWith(autoRun: true));
    await tester.runAsync(() async {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      await prefs?.setBool('is_vpn_running', true);
    });
    const channel = MethodChannel('service');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => switch (call.method) {
        'runState' => 'STOP',
        'isSmartStopped' => false,
        'automaticStartAllowed' => false,
        _ => throw StateError('Unexpected service call ${call.method}'),
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final stopped = _StoppedController(controller.context, ref);
    await tester.runAsync(stopped.initializeConnectionState);
    expect(stopped.requested, isEmpty);
    expect(globalState.isStart, isFalse);
  });

  testWidgets('Android reentry preserves a smart-paused session', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    ref
        .read(appSettingProvider.notifier)
        .updateState((s) => s.copyWith(autoRun: true));
    const channel = MethodChannel('service');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => switch (call.method) {
        'runState' => 'STOP',
        'isSmartStopped' => true,
        'automaticStartAllowed' => true,
        _ => throw StateError('Unexpected service call ${call.method}'),
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final stopped = _StoppedController(controller.context, ref);
    await tester.runAsync(stopped.initializeConnectionState);
    expect(stopped.requested, isEmpty);
    expect(stopped.applied, 0);
    expect(ref.read(isSmartStoppedProvider), isTrue);
  });

  testWidgets('records startup speed before waiting for total traffic', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    core.pendingTotalTraffic = Completer<String>();
    core.trafficReadStarted = Completer<void>();
    controller.runTrafficUpdatesForTest = true;

    final update = controller.updateTraffic();
    try {
      await tester.runAsync(() async {
        await core.trafficReadStarted!.future.timeout(
          const Duration(milliseconds: 250),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
      });
      expect(ref.read(trafficsProvider).list, hasLength(1));
      expect(ref.read(trafficsProvider).list.single.up.value, 1234);
      expect(ref.read(trafficsProvider).list.single.down.value, 5678);
    } finally {
      if (core.pendingTotalTraffic case final pending?
          when !pending.isCompleted) {
        pending.complete('{"up":0,"down":0}');
      }
      await tester.runAsync(() => update);
    }
  });

  testWidgets(
    'cancel during config read releases startup and ignores late config',
    (tester) async {
      await pumpStartup(tester);
      await tester.runAsync(() async {
        core.pendingConfigRead = Completer<void>();
        final configFile = File(await appPath.configFilePath);
        await configFile.writeAsString('previous configuration');
        final start = controller.updateStatus(true);
        for (var i = 0; i < 100 && core.configReads == 0; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(core.configReads, 1);
        final stop = controller.updateStatus(false);
        try {
          await stop.timeout(const Duration(seconds: 1));
          await start.timeout(const Duration(seconds: 1));
          expect(ref.read(connectionTargetProvider), isNull);
          expect(core.listenerStarts, 0);
        } finally {
          core.pendingConfigRead!.complete();
          await start.timeout(const Duration(seconds: 3));
          await stop.timeout(const Duration(seconds: 3));
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(core.setups, isEmpty);
        expect(await configFile.readAsString(), 'previous configuration');
        expect(globalState.isStart, isFalse);
      });
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final settledState in ['START', 'STOP']) {
    testWidgets(
      'UI waits for pending tile startup to settle as $settledState',
      (tester) async {
        await pumpStartup(tester);
        System.platformOverride = 'android';
        var nativeState = 'PENDING';
        const channel = MethodChannel('service');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async => switch (call.method) {
            'runState' => nativeState,
            'status' => nativeState == 'START',
            'isSmartStopped' => false,
            _ => throw StateError('Unexpected mutation ${call.method}'),
          },
        );
        addTearDown(() {
          globalState.testStartTimeOverride = null;
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          );
        });
        globalState.testStartTimeOverride = DateTime.now().subtract(
          const Duration(minutes: 1),
        );
        var finished = false;
        final initialization = controller.initializeConnectionState().then(
          (_) => finished = true,
        );
        await tester.pump();
        expect(finished, isFalse);
        expect(controller.lastApply, isNull);
        expect(core.setups, isEmpty);
        nativeState = settledState;
        await tester.pump(const Duration(milliseconds: 300));
        await initialization;
        expect(core.setups, isEmpty);
        expect(core.listenerStarts, 0);
        expect(ref.read(runTimeProvider) != null, settledState == 'START');
        globalState.stopUpdateTasks();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testWidgets(
    'config reload retires manual probe ownership and loading state',
    (tester) async {
      await pumpStartup(tester);
      final sample = Delay(
        name: 'A-node',
        url: controller.getRealTestUrl(null),
        value: 0,
      );
      controller.setDelay(sample);
      await tester.runAsync(() => controller.applyProfile(silence: true));
      expect(
        ref.read(delayDataSourceProvider)[sample.url]?[sample.name],
        isNull,
      );
      controller.setDelay(sample.copyWith(value: 301), background: true);
      expect(ref.read(delayDataSourceProvider)[sample.url]?[sample.name], 301);
    },
  );

  testWidgets('cancelled provider script releases the script lock for retry', (
    tester,
  ) async {
    globalState.config = globalState.config.copyWith(
      scriptProps: const ScriptProps(
        currentId: 'cancel-script',
        scripts: [
          Script(
            id: 'cancel-script',
            label: 'Cancel script',
            content:
                "function main(c) { if (!c.proxies || !c.proxies.length) throw new Error('no proxies'); c['proxy-groups'] = [{name:'Select',type:'select',proxies:c.proxies.map(p=>p.name)}]; return c; }",
          ),
        ],
      ),
    );
    await tester.runAsync(() async {
      await (await profiles.first.getFile()).writeAsString(
        "proxy-providers:\n  remote: {type: http, url: 'https://fixture.invalid/startup', path: ./startup.yaml}\nproxy-groups:\n  - {name: Select, type: select, use: [remote]}\nrules: ['MATCH,Select']\n",
      );
    });
    await pumpStartup(tester);
    controller.connectionProbeForTest = () async => true;
    await tester.runAsync(() async {
      final pending = core.pendingProviderRead = Completer<void>();
      core.providerCacheAvailable = false;
      final startup = controller.updateStatus(true);
      try {
        for (var i = 0; i < 300 && core.providerRequests.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(core.providerRequests, hasLength(1));
        await controller
            .updateStatus(false)
            .timeout(const Duration(seconds: 1));
        await startup;
        expect(core.setups, isEmpty);
        core.pendingProviderRead = null;
        await controller.updateStatus(true).timeout(const Duration(seconds: 3));
        final applied = await File(await appPath.configFilePath).readAsString();
        expect(core.listenerStarts, 1);
        pending.complete();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(
          await File(await appPath.configFilePath).readAsString(),
          applied,
        );
        expect(core.setups, hasLength(1));
        await controller.updateStatus(false);
      } finally {
        if (!pending.isCompleted) pending.complete();
      }
    });
    await tester.pumpWidget(const SizedBox());
  }, skip: scriptDll.isEmpty);

  for (final cached in [true, false]) {
    testWidgets(
      'profile preparation can use cache or be cancelled: cached=$cached',
      (tester) async {
        globalState.config = globalState.config.copyWith(
          scriptProps: const ScriptProps(
            currentId: 'switch-script',
            scripts: [
              Script(
                id: 'switch-script',
                label: 'Switch script',
                content:
                    "function main(c) { if (!c.proxies || !c.proxies.length) throw new Error('no proxies'); c['proxy-groups'] = [{name:'Select',type:'select',proxies:c.proxies.map(p=>p.name)}]; return c; }",
              ),
            ],
          ),
        );
        await tester.runAsync(() async {
          await (await profiles.last.getFile()).writeAsString(
            "proxy-providers:\n  remote: {type: http, url: 'https://fixture.invalid/switch', path: ./switch.yaml}\nproxy-groups:\n  - {name: Select, type: select, use: [remote]}\nrules: ['MATCH,Select']\n",
          );
        });
        await pumpStartup(tester);
        controller.connectionProbeForTest = () async => true;
        await tester.runAsync(() async {
          await controller.updateStatus(true);
          ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
          final gate = core.pendingProviderRead = Completer<void>();
          core.providerCacheAvailable = cached;
          final switching = controller.handleChangeProfile(
            previousProfileId: profiles.first.id,
          );
          try {
            for (var i = 0; i < 200 && core.providerRequests.isEmpty; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 10));
            }
            expect(core.providerRequests, hasLength(1));
            if (cached) {
              await switching.timeout(const Duration(seconds: 1));
              expect(core.setups, ['A-node', 'remote-1']);
              expect(core.providerRequests.single['prefer-cache'], true);
            } else {
              await controller
                  .updateStatus(false)
                  .timeout(const Duration(seconds: 1));
              await switching;
              expect(ref.read(isRestartingCoreProvider), false);
              expect(ref.read(runTimeProvider), isNull);
              expect(ref.read(connectionTargetProvider), isNull);
              // Stop does not silently replace the subscription the user chose.
              expect(ref.read(currentProfileIdProvider), profiles.last.id);
              expect(core.setups, ['A-node']);
              final config = await File(
                await appPath.configFilePath,
              ).readAsString();
              gate.complete();
              await Future<void>.delayed(const Duration(milliseconds: 30));
              expect(
                await File(await appPath.configFilePath).readAsString(),
                config,
              );
              core.pendingProviderRead = null;
              await controller
                  .updateStatus(true)
                  .timeout(const Duration(seconds: 3));
              expect(core.setups.last, 'remote-2');
            }
          } finally {
            if (!gate.isCompleted) gate.complete();
            await switching;
            core.pendingProviderRead = null;
            await controller.updateStatus(false);
          }
        });
        await tester.pumpWidget(const SizedBox());
      },
      skip: scriptDll.isEmpty,
    );
  }

  for (final cached in [true, false]) {
    testWidgets(
      'foreground script startup uses cached nodes and waits for missing nodes: cached=$cached',
      (tester) async {
        globalState.config = globalState.config.copyWith(
          scriptProps: const ScriptProps(
            currentId: 'startup-script',
            scripts: [
              Script(
                id: 'startup-script',
                label: 'Startup script',
                content: '''function main(c) {
  if (!c.proxies || !c.proxies.length) throw new Error('no proxy nodes');
  c.rules = ['DOMAIN,script.example,Select', 'MATCH,Select'];
  return c;
}''',
              ),
            ],
          ),
        );
        await tester.runAsync(() async {
          await (await profiles.first.getFile()).writeAsString('''
proxy-providers:
  remote: {type: http, url: 'https://fixture.invalid/startup', path: ./startup.yaml}
proxy-groups:
  - {name: Select, type: select, use: [remote]}
rules: ['MATCH,Select']
''');
        });
        await pumpStartup(tester);
        controller.connectionProbeForTest = () async => true;
        core.providerCacheAvailable = cached;
        late final Completer<void> pendingRead;
        try {
          await tester.runAsync(() async {
            pendingRead = core.pendingProviderRead = Completer<void>();
            final start = controller.updateStatus(true);
            if (!cached) {
              for (var i = 0; i < 200 && core.providerRequests.isEmpty; i++) {
                await Future<void>.delayed(const Duration(milliseconds: 10));
              }
              expect(core.providerRequests, hasLength(1));
              expect(core.listenerStarts, 0);
              expect(core.setups, isEmpty);
              pendingRead.complete();
            }
            await start.timeout(const Duration(seconds: 3));
            expect(core.providerRequests.single['prefer-cache'], true);
            final definition =
                core.providerRequests.single['definition'] as Map;
            expect(
              definition['path'],
              await appPath.getProvidersFilePath(
                profiles.first.id,
                'proxies',
                'https://fixture.invalid/startup',
              ),
            );
            expect(core.listenerStarts, 1);
            expect(core.setups, ['remote-1']);
            final output = loadYaml(
              await File(await appPath.configFilePath).readAsString(),
            );
            expect(output['rules'], contains('DOMAIN,script.example,Select'));
            expect(output['proxy-groups'][0]['proxies'], ['remote-1']);
            if (!pendingRead.isCompleted) pendingRead.complete();
            core.pendingProviderRead = null;
            if (cached) {
              final blockedDownload = core.pendingProviderRead =
                  Completer<void>();
              final reload = controller.setupClashConfig(strict: true);
              try {
                await reload.timeout(const Duration(seconds: 3));
                expect(core.providerRequests.last['prefer-cache'], true);
                expect(core.setups.last, 'remote-2');
              } finally {
                blockedDownload.complete();
                core.pendingProviderRead = null;
                await reload;
              }
            }
            await controller
                .applyProfile(silence: true)
                .timeout(const Duration(seconds: 3));
            expect(core.providerRequests.last['prefer-cache'], isNot(true));
            expect(core.setups.last, cached ? 'remote-3' : 'remote-2');
            await controller
                .updateStatus(false)
                .timeout(const Duration(seconds: 3));
          });
        } finally {
          if (!pendingRead.isCompleted) pendingRead.complete();
          await tester.pumpWidget(const SizedBox());
        }
      },
      skip: scriptDll.isEmpty,
    );
  }

  testWidgets(
    'startup cannot publish a missing profile after its source is deleted',
    (tester) async {
      await pumpStartup(tester);
      await tester.runAsync(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final requestStarted = Completer<void>();
        final releaseResponse = Completer<void>();
        final requests = <HttpRequest>[];
        final listener = server.listen((request) {
          requests.add(request);
          if (!requestStarted.isCompleted) requestStarted.complete();
          unawaited(() async {
            await releaseResponse.future;
            request.response.write('proxies: []\nrules: ["MATCH,DIRECT"]\n');
            await request.response.close();
          }());
        });
        final source = profiles.first.copyWith(
          url: 'http://127.0.0.1:${server.port}/synthetic-subscription',
        );
        ref.read(profilesProvider.notifier).setProfile(source);
        final sourceFile = await source.getFile();
        await sourceFile.delete();
        final setup = HttpOverrides.runWithHttpOverrides(
          () => controller.setupClashConfig(strict: true),
          _LoopbackHttpOverrides(),
        );
        try {
          await requestStarted.future.timeout(const Duration(seconds: 3));
          expect(requests, hasLength(1));
          await controller.deleteProfile(source.id);
          expect(ref.read(profilesProvider).getProfile(source.id), isNull);
          releaseResponse.complete();
          await expectLater(setup, throwsA(isA<ProfileSyncSourceException>()));
          expect(ref.read(profilesProvider).getProfile(source.id), isNull);
          expect(await sourceFile.exists(), isFalse);
          expect(core.configReads, 0);
          expect(core.setups, isEmpty);
        } finally {
          if (!releaseResponse.isCompleted) releaseResponse.complete();
          await setup.catchError((Object _) {});
          await listener.cancel();
          await server.close(force: true);
        }
      });
    },
  );

  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    testWidgets(
      'idle startup defers profile materialization until the UI is ready: $platform',
      (tester) async {
        await pumpStartup(tester);
        System.platformOverride = platform;
        if (platform == 'android') {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('service'),
            (call) async => switch (call.method) {
              'runState' => 'STOP',
              'isSmartStopped' => false,
              'automaticStartAllowed' => false,
              _ => throw StateError('Unexpected mutation ${call.method}'),
            },
          );
        }

        await tester.runAsync(
          () => controller.initializeConnectionState(
            deferProfilePreparation: true,
          ),
        );
        expect(core.configReads, 0);
        expect(core.setups, isEmpty);
        expect(core.listenerStarts, 0);
        expect(globalState.isStart, isFalse);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'controller becomes ready before idle profile materialization starts',
    (tester) async {
      await pumpStartup(tester, windowVisible: false);
      System.platformOverride = 'linux';
      ref
          .read(appSettingProvider.notifier)
          .updateState(
            (setting) =>
                setting.copyWith(disclaimerAccepted: true, silentLaunch: true),
          );
      final prefs = await tester.runAsync(
        () => preferences.sharedPreferencesCompleter.future,
      );
      await tester.runAsync(() async {
        await prefs?.setBool('is_vpn_running', false);
        await prefs?.setBool('is_tun_running', false);
      });
      final originalErrorHandler = FlutterError.onError;
      try {
        await tester.runAsync(
          () => controller.init().timeout(const Duration(seconds: 5)),
        );
      } finally {
        FlutterError.onError = originalErrorHandler;
      }
      expect(ref.read(initProvider), isTrue);
      expect(core.configReads, 0);
      expect(core.setups, isEmpty);
      expect(core.listenerStarts, 0);

      // A queued callback cannot prepare a profile after its UI is disposed.
      controller.dispose();
      await tester.pump();
      expect(core.configReads, 0);
      expect(core.setups, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final action in ['start', 'stop', 'switch', 'dispose', 'finish']) {
    testWidgets('idle startup config read yields to $action', (tester) async {
      await pumpStartup(tester, windowVisible: false);
      System.platformOverride = 'linux';
      ref
          .read(appSettingProvider.notifier)
          .updateState(
            (setting) =>
                setting.copyWith(disclaimerAccepted: true, silentLaunch: true),
          );
      controller.connectionProbeForTest = () async => true;
      late Completer<void> release;
      final originalErrorHandler = FlutterError.onError;
      var finishedBeforeRelease = false;
      try {
        await tester.runAsync(() async {
          final entered = Completer<void>();
          release = Completer<void>();
          core.beforeConfigRead = () async {
            if (core.configReads == 1) {
              entered.complete();
              await release.future;
            }
          };
          final prefs = await preferences.sharedPreferencesCompleter.future;
          await prefs?.setBool('is_vpn_running', false);
          await prefs?.setBool('is_tun_running', false);
          await controller.init();
          FlutterError.onError = originalErrorHandler;
          await tester.pump();
          await entered.future.timeout(const Duration(seconds: 3));
          final transition = switch (action) {
            'start' => controller.updateStatus(true),
            'stop' => controller.updateStatus(false),
            'switch' =>
              controller
                  .selectProfile(profiles.last.id)
                  .then(
                    (_) => controller.handleChangeProfile(
                      previousProfileId: profiles.first.id,
                    ),
                  ),
            'dispose' => Future<void>.sync(controller.dispose),
            _ => Future<void>.value(),
          };
          try {
            await transition.timeout(const Duration(seconds: 3));
            finishedBeforeRelease = true;
          } on TimeoutException {
            // Release in finally so a failed regression cannot orphan work.
          } finally {
            release.complete();
            await transition;
          }
          if (action == 'finish') {
            // A successful idle warm-up still populates the existing node list.
            await controller.updateGroups();
          } else if (action != 'dispose') {
            await controller.updateStatus(false);
          }
        });
        expect(finishedBeforeRelease, isTrue);
        expect(core.setups, switch (action) {
          'start' || 'finish' => ['A-node'],
          'switch' => ['B-node'],
          _ => isEmpty,
        });
        if (action == 'finish') {
          expect(ref.read(groupsProvider), isNotEmpty);
        }
      } finally {
        FlutterError.onError = originalErrorHandler;
        if (!release.isCompleted) release.complete();
        controller.dispose();
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    for (final cached in [true, false]) {
      testWidgets(
        'app restoration reuses provider cache without starting VPN: $platform cached=$cached',
        (tester) async {
          globalState.config = globalState.config.copyWith(
            scriptProps: const ScriptProps(
              currentId: 'restore-script',
              scripts: [
                Script(
                  id: 'restore-script',
                  label: 'Restore script',
                  content: '''function main(c) {
  if (!c.proxies || !c.proxies.length) throw new Error('no proxy nodes');
  c.rules = ['DOMAIN,script.example,Select', 'MATCH,Select'];
  return c;
}''',
                ),
              ],
            ),
          );
          await tester.runAsync(() async {
            await (await profiles.first.getFile()).writeAsString('''
proxy-providers:
  remote: {type: http, url: 'https://fixture.invalid/restore', path: ./restore.yaml}
proxy-groups:
  - {name: Select, type: select, use: [remote]}
rules: ['MATCH,Select']
''');
          });
          await pumpStartup(tester);
          System.platformOverride = platform;
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('service'),
            (call) async => switch (call.method) {
              'runState' => 'STOP',
              'isSmartStopped' => false,
              'automaticStartAllowed' => false,
              'getPrivateDnsServerName' => '',
              _ => throw StateError(
                'Unexpected service mutation ${call.method}',
              ),
            },
          );
          core.providerCacheAvailable = cached;
          await tester.runAsync(() async {
            final gate = core.pendingProviderRead = Completer<void>();
            final restoring = controller.initializeConnectionState();
            try {
              for (var i = 0; i < 200 && core.providerRequests.isEmpty; i++) {
                await Future<void>.delayed(const Duration(milliseconds: 10));
              }
              expect(core.providerRequests, hasLength(1));
              if (!cached) {
                expect(core.setups, isEmpty);
                expect(core.listenerStarts, 0);
                gate.complete();
              }
              await restoring.timeout(const Duration(seconds: 2));
              expect(core.providerRequests.single['prefer-cache'], true);
              expect(core.setups, ['remote-1']);
              expect(core.proxyReads, 1);
              expect(core.listenerStarts, 0);
              expect(globalState.isStart, false);
              final output = loadYaml(
                await File(await appPath.configFilePath).readAsString(),
              );
              expect(output['rules'], contains('DOMAIN,script.example,Select'));
              expect(output['proxy-groups'][0]['proxies'], ['remote-1']);
            } finally {
              if (!gate.isCompleted) gate.complete();
              await restoring;
              core.pendingProviderRead = null;
            }
            // An explicit update must still read the latest remote nodes.
            await controller.applyProfile(silence: true);
            expect(core.providerRequests.last['prefer-cache'], isNot(true));
            expect(core.setups.last, 'remote-2');
          });
          await tester.pumpWidget(const SizedBox());
        },
        skip: scriptDll.isEmpty,
      );
    }
  }

  testWidgets(
    'foreground startup checks connectivity before loading core data',
    (tester) async {
      await pumpStartup(tester);
      final probe = Completer<bool>();
      controller.connectionProbeForTest = () => probe.future;
      await tester.runAsync(() => controller.updateStatus(true));
      expect(ref.read(runTimeProvider.notifier).isStart, true);
      expect(ref.read(connectionCheckProvider), ConnectionCheck.checking);
      expect(core.externalProviderReads, 0);
      expect(core.proxyReads, 0);
      probe.complete(true);
      await waitForStartupGroups(tester);
      expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
      expect(core.setups, ['A-node']);
      expect(core.changes, isEmpty);
      await tester.runAsync(() => controller.updateStatus(false));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('startup delay retry waits for app initialization', (
    tester,
  ) async {
    await pumpStartup(tester);
    ref.read(initProvider.notifier).value = false;
    controller.connectionProbeForTest = () async {
      ref.read(connectionProbeChainProvider.notifier).state = [
        'A-node',
        'Select',
      ];
      return true;
    };

    await tester.runAsync(() => controller.updateStatus(true));
    await waitForStartupGroups(tester);
    final group = ref.read(groupsProvider).getGroup('Select')!;
    controller.setDelay(
      Delay(
        name: 'A-node',
        url: controller.getRealTestUrl(group.testUrl),
        value: -1,
      ),
      background: true,
    );
    expect(core.hopDelayRequests, isEmpty);

    ref.read(initProvider.notifier).value = true;
    controller.drainPendingStartupDelayRetryForTest();
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && core.hopDelayRequests.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(core.hopDelayRequests, hasLength(1));

    await tester.runAsync(() => controller.updateStatus(false));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed short startup check loads nodes for manual recovery', (
    tester,
  ) async {
    await pumpStartup(tester);
    var probes = 0;
    controller.connectionProbeForTest = () async {
      probes++;
      return false;
    };
    await tester.runAsync(() => controller.updateStatus(true));
    expect(core.externalProviderReads, 0);
    await waitForStartupGroups(tester);
    expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
    expect(probes, 2);
    expect(core.setups, ['A-node']);
    expect(core.changes, isEmpty);
    await tester.runAsync(() => controller.updateStatus(false));
    await tester.pumpWidget(const SizedBox());
  });

  Future<void> reachLimitedState(WidgetTester tester) async {
    await pumpStartup(tester);
    ProxyOwnership.readForTest = () => const ProxySnapshot();
    addTearDown(() => ProxyOwnership.readForTest = null);
    ref.read(runTimeProvider.notifier).value = 1000;
    controller.connectionProbeForTest = () async => false;
    controller.refreshConnectionCheck(immediate: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 30));
    expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
    expect(controller.connectionCheckAttemptsForTest, 4);
  }

  testWidgets(
    'limited connection recovers after a long download only on proof',
    (tester) async {
      await reachLimitedState(tester);
      controller.runTrafficUpdatesForTest = true;
      core.pendingTotalTraffic = Completer<String>()
        ..complete('{"up":1234,"down":16106127360}');
      await controller.updateTraffic();
      expect(ref.read(totalTrafficProvider).down.value, 15 << 30);
      expect(ref.read(trafficsProvider).list.single.down.value, 5678);
      expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);

      final pending = Completer<bool>();
      controller.connectionProbeForTest = () => pending.future;
      await tester.pump(const Duration(seconds: 59));
      expect(controller.connectionCheckAttemptsForTest, 4);
      await tester.pump(const Duration(seconds: 1));
      expect(controller.connectionCheckAttemptsForTest, 5);
      await tester.pump(const Duration(minutes: 5));
      expect(controller.connectionCheckAttemptsForTest, 5);
      expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
      pending.complete(true);
      await tester.pump();
      expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
      expect(ref.read(systemProxyAppliedProvider), isFalse);
      await tester.pump(const Duration(minutes: 10));
      expect(controller.connectionCheckAttemptsForTest, 5);
      expect(core.changes, isEmpty);
    },
  );

  testWidgets('limited connection defers recovery until foreground', (
    tester,
  ) async {
    await reachLimitedState(tester);
    globalState.backgroundMode.value = true;
    addTearDown(() => globalState.backgroundMode.value = false);
    controller.connectionProbeForTest = () async => true;
    await tester.pump(const Duration(minutes: 10));
    expect(controller.connectionCheckAttemptsForTest, 4);
    expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
    globalState.backgroundMode.value = false;
    await tester.pump();
    expect(controller.connectionCheckAttemptsForTest, 5);
    expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
  });

  testWidgets('a late recovery cannot overwrite a newer connection check', (
    tester,
  ) async {
    await reachLimitedState(tester);
    final old = Completer<bool>();
    controller.connectionProbeForTest = () => old.future;
    await tester.pump(const Duration(minutes: 1));
    expect(controller.connectionCheckAttemptsForTest, 5);
    controller.connectionProbeForTest = () async => true;
    controller.refreshConnectionCheck(immediate: true);
    await tester.pump();
    old.complete(false);
    await tester.pump(const Duration(minutes: 10));
    expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
    expect(controller.connectionCheckAttemptsForTest, 6);
  });

  testWidgets('stopping cancels a pending foreground connection recovery', (
    tester,
  ) async {
    await reachLimitedState(tester);
    globalState.backgroundMode.value = true;
    addTearDown(() => globalState.backgroundMode.value = false);
    await tester.pump(const Duration(minutes: 1));
    await tester.runAsync(() => controller.updateStatus(false));
    ref.read(runTimeProvider.notifier).value = 0;
    globalState.backgroundMode.value = false;
    await tester.pump(const Duration(minutes: 10));
    expect(controller.connectionCheckAttemptsForTest, 4);
    expect(ref.read(connectionCheckProvider), ConnectionCheck.untested);
  });

  testWidgets('connection recovery ignores success on a superseded port', (
    tester,
  ) async {
    await reachLimitedState(tester);
    final old = Completer<bool>();
    controller.connectionProbeForTest = () => old.future;
    await tester.pump(const Duration(minutes: 1));
    ref.read(appliedMixedPortProvider.notifier).state = 12345;
    controller.connectionProbeForTest = () async => false;
    old.complete(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
    controller.dispose();
    await tester.pump(const Duration(minutes: 10));
    expect(controller.connectionCheckAttemptsForTest, 7);
  });

  testWidgets('alternate probe requires a 204 through the active mixed port', (
    tester,
  ) async {
    await pumpStartup(tester);
    ProxyOwnership.readForTest = () => const ProxySnapshot();
    addTearDown(() => ProxyOwnership.readForTest = null);
    ref.read(runTimeProvider.notifier).value = 1000;
    ref.read(appliedMixedPortProvider.notifier).state = 12345;
    final targets = <String>[];
    final routes = <String?>[];
    const alternate = 'https://www.google.com/generate_204';
    HttpOverrides.runZoned(
      () => controller.refreshConnectionCheck(immediate: true),
      createHttpClient: (_) => _ProbeClient((uri, route) {
        targets.add(uri.toString());
        routes.add(route);
        return uri.toString() == alternate
            ? HttpStatus.noContent
            : HttpStatus.ok;
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(ref.read(connectionCheckProvider), ConnectionCheck.limited);
    await tester.pump(const Duration(seconds: 10));
    expect(targets, [defaultTestUrl, defaultTestUrl, alternate]);
    expect(routes, everyElement('PROXY 127.0.0.1:12345'));
    expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
    expect(controller.getRealTestUrl(null), defaultTestUrl);
    controller.observeConnectionProbe(
      TrackerInfo.fromJson({
        'id': 'alternate',
        'metadata': {
          'network': 'tcp',
          'sourceIP': '127.0.0.1',
          'sourcePort': '45678',
          'destinationPort': 443,
          'host': Uri.parse(alternate).host,
        },
        'chains': ['DIRECT'],
      }),
    );
    expect(ref.read(connectionProbeChainProvider), isEmpty);
  });

  testWidgets('only the active health probe can identify the routed policy', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    const ipTestUrl = 'https://192.0.2.18/generate_204';
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(testUrl: ipTestUrl));
    ref.read(runTimeProvider.notifier).value = 1000;
    ref.read(groupsProvider.notifier).value = const [
      Group(
        name: 'First',
        type: GroupType.Selector,
        now: 'A',
        all: [Proxy(name: 'A', type: 'VLESS')],
      ),
      Group(
        name: 'Routed',
        type: GroupType.LoadBalance,
        all: [Proxy(name: 'B', type: 'VLESS')],
      ),
    ];
    HttpOverrides.runZoned(
      () => controller.refreshConnectionCheck(immediate: true),
      createHttpClient: (_) => _ProbeClient((_, _) => HttpStatus.noContent),
    );
    await tester.pump();
    void observe(
      String port,
      String host,
      List<String> chain, {
      String destinationIP = '',
    }) {
      controller.observeConnectionProbe(
        TrackerInfo.fromJson({
          'id': 'probe',
          'metadata': {
            'network': 'tcp',
            'sourceIP': '127.0.0.1',
            'sourcePort': port,
            'destinationPort': 443,
            'host': host,
            'destinationIP': destinationIP,
          },
          'chains': chain,
        }),
      );
    }

    final host = Uri.parse(ipTestUrl).host;
    observe('45679', '', ['B', 'Routed'], destinationIP: host);
    observe('45678', 'other.invalid', ['B', 'Routed']);
    expect(ref.read(runtimeOutboundProvider), isNull);
    observe('45678', '', ['B', 'Routed'], destinationIP: host);
    expect(ref.read(runtimeOutboundProvider)?.proxy.name, 'B');
    expect(ref.read(runtimeOutboundProvider)?.group, 'Routed');
    ref.read(connectionProbeChainProvider.notifier).state = ['A', 'Routed'];
    expect(ref.read(runtimeOutboundProvider), isNull);
    ref.read(connectionProbeChainProvider.notifier).state = ['B', 'Routed'];
    observe('45678', '', ['A', 'First'], destinationIP: host);
    expect(ref.read(runtimeOutboundProvider)?.proxy.name, 'B');
    ref.read(connectionProbeChainProvider.notifier).state = ['DIRECT'];
    expect(ref.read(runtimeOutboundProvider)?.proxy.name, 'DIRECT');

    // A matching socket from the old test URL cannot identify a new route.
    HttpOverrides.runZoned(
      () => controller.refreshConnectionCheck(immediate: true),
      createHttpClient: (_) => _ProbeClient((_, _) => HttpStatus.noContent),
    );
    await tester.pump();
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(testUrl: defaultTestUrl));
    observe('45678', '', ['B', 'Routed'], destinationIP: host);
    expect(ref.read(connectionProbeChainProvider), isEmpty);
    expect(ref.read(runtimeOutboundProvider), isNull);
    ref.read(runTimeProvider.notifier).value = null;
    expect(ref.read(runtimeOutboundProvider), isNull);
    ref.read(runTimeProvider.notifier).value = 1;
    expect(ref.read(runtimeOutboundProvider), isNull);
  });

  testWidgets('Android app-owned IP lookup can recover a missing home route', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    ref.read(initProvider.notifier).state = true;
    ref.read(runTimeProvider.notifier).value = 1000;
    ref.read(groupsProvider.notifier).value = const [
      Group(
        name: 'Main',
        type: GroupType.Selector,
        now: 'Node',
        all: [Proxy(name: 'Node', type: 'VLESS')],
      ),
    ];

    controller.observeConnectionProbe(
      TrackerInfo.fromJson({
        'id': 'unrelated',
        'metadata': {
          'network': 'tcp',
          'sourceIP': '127.0.0.1',
          'sourcePort': '45678',
          'destinationPort': 443,
          'host': 'example.com',
          'process': packageName,
        },
        'chains': ['Node', 'Main'],
      }),
    );
    expect(ref.read(connectionProbeChainProvider), isEmpty);

    controller.observeConnectionProbe(
      TrackerInfo.fromJson({
        'id': 'ip-lookup',
        'metadata': {
          'network': 'tcp',
          'sourceIP': '127.0.0.1',
          'sourcePort': '45679',
          'destinationPort': 443,
          'host': 'my.ippure.com',
          'process': packageName,
        },
        'chains': ['Node', 'Main'],
      }),
    );

    expect(ref.read(connectionProbeChainProvider), ['Node', 'Main']);
    expect(ref.read(runtimeOutboundProvider)?.proxy.name, 'Node');
    expect(ref.read(runtimeOutboundProvider)?.group, 'Main');
  });

  testWidgets(
    'Android IP lookup fallback ignores non-app or non-HTTPS sockets',
    (tester) async {
      await pumpStartup(tester);
      System.platformOverride = 'android';
      ref.read(initProvider.notifier).state = true;
      ref.read(runTimeProvider.notifier).value = 1000;
      ref.read(groupsProvider.notifier).value = const [
        Group(
          name: 'Main',
          type: GroupType.Selector,
          now: 'Node',
          all: [Proxy(name: 'Node', type: 'VLESS')],
        ),
      ];

      void observe({required String process, required String port}) {
        controller.observeConnectionProbe(
          TrackerInfo.fromJson({
            'id': 'ip-lookup',
            'metadata': {
              'network': 'tcp',
              'sourceIP': '127.0.0.1',
              'sourcePort': '45679',
              'destinationPort': port,
              'host': 'my.ippure.com',
              'process': process,
            },
            'chains': ['Node', 'Main'],
          }),
        );
      }

      observe(process: 'com.example.other', port: '443');
      observe(process: packageName, port: '80');
      expect(ref.read(connectionProbeChainProvider), isEmpty);
    },
  );

  testWidgets('custom probe target remains authoritative on every retry', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    const custom = 'https://probe.invalid/health';
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(testUrl: custom));
    ref.read(runTimeProvider.notifier).value = 1000;
    final targets = <String>[];
    HttpOverrides.runZoned(
      () => controller.refreshConnectionCheck(immediate: true),
      createHttpClient: (_) => _ProbeClient((uri, _) {
        targets.add(uri.toString());
        return targets.length == 3
            ? HttpStatus.ok
            : HttpStatus.serviceUnavailable;
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 10));
    expect(targets, [custom, custom, custom]);
    expect(ref.read(connectionCheckProvider), ConnectionCheck.reachable);
  });

  testWidgets(
    'a local-only desktop start probes the route without claiming device connectivity',
    (tester) async {
      await pumpStartup(tester, systemProxy: false);
      ref.read(initProvider.notifier).state = true;
      var probes = 0;
      controller.connectionProbeForTest = () async {
        probes++;
        ref.read(connectionProbeChainProvider.notifier).state = [
          'A-node',
          'Select',
        ];
        return true;
      };
      await tester.runAsync(() => controller.updateStatus(true));
      await waitForStartupGroups(tester);
      expect(probes, 1);
      expect(core.setups, ['A-node']);
      expect(controller.desktopLocalProxyOnly, isTrue);
      expect(controller.canTestProxyDelay, isTrue);
      expect(globalState.backgroundMode.value, isFalse);
      expect(ref.read(isSmartStoppedProvider), isFalse);
      expect(ref.read(runtimeOutboundProvider)?.proxy.name, 'A-node');
      await tester.runAsync(controller.refreshDashboardDelay);
      expect(core.hopDelayRequests.single.$2, 'A-node');
      expect(ref.read(connectionCheckProvider), ConnectionCheck.untested);
      expect(core.delayRequests, isEmpty);
      await tester.runAsync(() => controller.updateStatus(false));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a rejected startup script never starts an unmodified configuration',
    (tester) async {
      globalState.config = globalState.config.copyWith(
        scriptProps: const ScriptProps(
          currentId: 'rejected-startup-script',
          scripts: [
            Script(
              id: 'rejected-startup-script',
              label: 'Rejected startup script',
              content:
                  "function main(c) { throw new Error('startup rejected'); }",
            ),
          ],
        ),
      );
      await pumpStartup(tester);
      await tester.runAsync(() async {
        await expectLater(
          controller.updateStatus(true),
          throwsA(
            predicate<Object>(
              (error) => error.toString().contains('startup rejected'),
            ),
          ),
        );
      });
      expect(core.listenerStarts, 0);
      expect(core.setups, isEmpty);
      expect(ref.read(runTimeProvider), isNull);
      expect(ref.read(currentProfileIdProvider), profiles.first.id);
      await tester.pumpWidget(const SizedBox());
    },
    skip: scriptDll.isEmpty,
  );

  for (final invalidate in ['stop', 'profile', 'dispose']) {
    testWidgets(
      'startup background data ignores late reads after $invalidate',
      (tester) async {
        await pumpStartup(tester);
        controller.connectionProbeForTest = () async => true;
        final providers = core.pendingExternalProviders = Completer<String>();
        await tester.runAsync(() => controller.updateStatus(true));
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        expect(core.externalProviderReads, 1);
        if (invalidate == 'stop') {
          await tester.runAsync(() => controller.updateStatus(false));
        } else if (invalidate == 'profile') {
          ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        } else {
          globalState.stopUpdateTasks();
          await tester.runAsync(() async {
            await Future<void>.delayed(Duration.zero);
          });
          await tester.pumpWidget(const SizedBox());
        }
        providers.complete('');
        await tester.runAsync(() async {
          await Future<void>.delayed(Duration.zero);
        });
        expect(core.proxyReads, 0);
        expect(core.setups, ['A-node']);
        expect(core.changes, isEmpty);
        if (invalidate != 'dispose') {
          expect(ref.read(groupsProvider), isEmpty);
          await tester.runAsync(() => controller.updateStatus(false));
          await tester.pumpWidget(const SizedBox());
        }
      },
    );
  }

  testWidgets('node import repairs the default target in an existing group', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final profile = profiles.first;
      final file = await profile.getFile();
      await file.writeAsString('''
proxies:
  - {name: Existing, type: trojan, server: edge.example, port: 443, password: fixture}
proxy-groups:
  - {name: Select, type: select, proxies: [Existing]}
''');
      await ManualProxyHelper.addOrUpdateProxiesToProfile(profile, [
        {
          'name': 'Imported',
          'type': 'ss',
          'server': 'new.example',
          'port': 443,
          'cipher': 'aes-128-gcm',
          'password': 'fixture',
        },
      ]);
      final output = loadYaml(await file.readAsString());
      expect(output['rules'], ['MATCH,PROXY']);
      expect((output['proxy-groups'] as List).last['proxies'], [
        'Existing',
        'Imported',
      ]);
    });
  });

  testWidgets(
    'runtime repairs cached PROXY rules without changing subscription',
    (tester) async {
      await tester.runAsync(() async {
        final file = await profiles.first.getFile();
        final source = (await file.readAsString()).replaceFirst(
          'MATCH,Select',
          'MATCH,PROXY',
        );
        await file.writeAsString(source);
        final output = await globalState.patchRawConfig(
          patchConfig: globalState.config.patchClashConfig,
        );
        expect(output['rules'], ['MATCH,PROXY']);
        expect((output['proxy-groups'] as List).last, {
          'name': 'PROXY',
          'type': 'select',
          'proxies': ['A-node'],
        });
        expect(await file.readAsString(), source);
      });
    },
  );

  testWidgets(
    'background updates reject error bodies before replacing a profile',
    (tester) async {
      await tester.runAsync(() async {
        final profile = profiles.first;
        final file = await profile.getFile();
        final original = await file.readAsString();
        Future<Profile> update(String body) =>
            profile.saveFile(utf8.encode(body), validate: false);
        for (final body in [
          '',
          '<html>expired</html>',
          'proxies: [fixture-secret',
          '{"error":"fixture-secret","code":401}',
          '{"error":"unauthorized","trace_id":"fixture-secret"}',
          '{"message":"unauthorized","request_id":"fixture-secret"}',
          'proxies: expired',
          'proxy-providers: []',
          '- not-a-config',
        ]) {
          await expectLater(
            update(body),
            throwsA(
              isA<FormatException>().having(
                (e) => e.toString(),
                'message',
                isNot(contains('fixture-secret')),
              ),
            ),
          );
          expect(await file.readAsString(), original);
        }
        for (final body in [
          'proxy-providers: {local: {type: file, path: ./fixture.yaml}}',
          'dns: {enable: true}',
          'rules: [MATCH]',
        ]) {
          await update(body);
          expect(await file.readAsString(), body);
        }
      });
    },
  );

  testWidgets(
    'subscription validation repairs PROXY and retains other errors',
    (tester) async {
      await tester.runAsync(() async {
        final profile = profiles.first;
        final file = await profile.getFile();
        final original = await file.readAsString();
        final imported = original.replaceFirst('MATCH,Select', 'MATCH,PROXY');
        await profile.saveFile(Uint8List.fromList(utf8.encode(imported)));
        final raw = loadYaml(await file.readAsString());
        expect((raw['proxy-groups'] as List).last['name'], 'PROXY');
        expect(raw['rules'], ['MATCH,PROXY']);
        expect(raw['proxies'][0]['server'], 'example.invalid');
        await profile.saveFileWithString(imported);
        final accepted = await file.readAsString();
        await expectLater(
          profile.saveFileWithString(
            imported.replaceAll('MATCH,PROXY', 'MATCH,Unknown'),
          ),
          throwsA('missing Unknown'),
        );
        expect(await file.readAsString(), accepted);
      });
    },
  );

  testWidgets(
    'string saves normalize duplicate subscription nodes before core validation',
    (tester) async {
      await tester.runAsync(() async {
        final profile = profiles.first;
        const duplicateConfig = '''
proxies:
  - {name: Shared node, type: ss, server: one.example, port: 443, cipher: aes-128-gcm, password: fixture}
  - {name: Shared node, type: ss, server: two.example, port: 443, cipher: aes-128-gcm, password: fixture}
proxy-groups:
  - {name: Select, type: select, proxies: [Shared node]}
rules: ['MATCH,Select']
''';

        await profile.saveFileWithString(duplicateConfig);

        final saved = loadYaml(await (await profile.getFile()).readAsString());
        expect((saved['proxies'] as List).map((proxy) => proxy['name']), [
          'Shared node',
          'Shared node (2)',
        ]);
        expect((saved['proxy-groups'] as List).single['proxies'], [
          'Shared node',
          'Shared node (2)',
        ]);
      });
    },
  );

  for (final overrideDns in [false, true]) {
    for (final scriptEnabled in [false, true]) {
      testWidgets(
        'strict private DNS survives generation: override=$overrideDns script=$scriptEnabled',
        (tester) async {
          const host = 'resolver.private.example';
          const channel = MethodChannel('service');
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            (call) async =>
                call.method == 'getPrivateDnsServerName' ? host : null,
          );
          addTearDown(() {
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              channel,
              null,
            );
            globalState.androidPrivateDnsServerName = null;
          });
          globalState.config = globalState.config.copyWith(
            overrideDns: overrideDns,
            scriptProps: scriptEnabled
                ? const ScriptProps(
                    currentId: 'dns-script',
                    scripts: [
                      Script(
                        id: 'dns-script',
                        label: 'DNS fixture',
                        content: '''
function main(c) {
  c.dns = {enable: true, 'default-nameserver': ['192.0.2.53'],
    nameserver: ['system'], 'nameserver-policy': {'geosite:private': ['system']}};
  c.rules = ['MATCH,Select'];
  return c;
}
''',
                      ),
                    ],
                  )
                : const ScriptProps(),
          );
          await tester.runAsync(() async {
            final output = await globalState.patchRawConfig(
              patchConfig: globalState.config.patchClashConfig,
            );
            final dns = output['dns'] as Map;
            expect(dns['nameserver'], ['tls://$host:853#DIRECT']);
            final policy = dns['nameserver-policy'] as Map;
            expect(policy.keys.first, host);
            expect(policy[host], isNot(contains('tls://$host:853#DIRECT')));
            expect(output['rules'], [
              'AND,((DOMAIN,$host),(NETWORK,TCP),(DST-PORT,853)),DIRECT',
              'MATCH,Select',
            ]);
            expect(output['proxies'][0]['server'], 'example.invalid');
            expect(output['proxies'][0]['skip-cert-verify'], isNull);
          });
        },
        skip: scriptEnabled && scriptDll.isEmpty,
      );
    }
  }

  for (final scripted in [false, true]) {
    testWidgets(
      'explicit DNS YAML survives subscription and script defaults: script=$scripted',
      (tester) async {
        final edited = parseDnsConfigDocument('''
dns:
  nameserver: [192.0.2.53]
  proxy-server-nameserver: [192.0.2.54]
  proxy-server-nameserver-policy: {example.invalid: [192.0.2.55]}
  fake-ip-filter: ['+.user.test']
''');
        globalState.config = globalState.config.copyWith(
          overrideDns: true,
          patchClashConfig: globalState.config.patchClashConfig.copyWith(
            dns: edited,
          ),
          scriptProps: scripted
              ? const ScriptProps(
                  currentId: 'dns-precedence',
                  scripts: [
                    Script(
                      id: 'dns-precedence',
                      label: 'DNS precedence',
                      content: '''
function main(c) {
  c.dns['proxy-server-nameserver'] = ['192.0.2.66'];
  c.dns['proxy-server-nameserver-policy'] = {'example.invalid': ['192.0.2.67']};
  return c;
}
''',
                    ),
                  ],
                )
              : const ScriptProps(),
        );
        await tester.runAsync(() async {
          final file = await profiles.first.getFile();
          await file.writeAsString('''
dns:
  enable: true
  nameserver: [192.0.2.60]
  proxy-server-nameserver: [192.0.2.61]
  proxy-server-nameserver-policy: {example.invalid: [192.0.2.62]}
  fake-ip-filter: [example.invalid]
''', mode: FileMode.append);
          final output = await globalState.patchRawConfig(
            patchConfig: globalState.config.patchClashConfig,
            rethrowScriptErrors: true,
          );
          expect(output['dns']['nameserver'], edited.nameserver);
          expect(
            output['dns']['proxy-server-nameserver'],
            edited.proxyServerNameserver,
          );
          expect(
            output['dns']['proxy-server-nameserver-policy'],
            edited.proxyServerNameserverPolicy,
          );
          expect(output['dns']['fake-ip-filter'], edited.fakeIpFilter);
          expect(output['dns'].containsKey('x-fluxora-dns-version'), isFalse);
        });
      },
      skip: scripted && scriptDll.isEmpty,
    );
  }

  for (final scenario in ['phone', 'desktop', 'missing']) {
    testWidgets(
      'aggregate management preserves the active profile: $scenario',
      (tester) async {
        final desktop = scenario == 'desktop';
        final missing = scenario == 'missing';
        System.platformOverride = desktop ? 'windows' : 'android';
        await AppLocalizations.load(const Locale('zh', 'CN'));
        tester.view.physicalSize = Size(
          desktop ? 1024 : (missing ? 320 : 390),
          844,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        globalState.config = globalState.config
            .copyWith(
              aggregates: [
                AggregateProfile(
                  id: 'work',
                  name: '办公与旅行',
                  baseProfileId: missing ? 'missing-source' : profiles.first.id,
                  memberIds: [profiles.last.id, if (missing) 'missing-member'],
                ),
              ],
            )
            .withAggregateProfiles();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              navigatorKey: globalState.navigatorKey,
              theme: ThemeData(
                fontFamily: 'HarmonyOS_Sans',
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xff4269d2),
                  brightness: desktop ? Brightness.light : Brightness.dark,
                ),
              ),
              home: Consumer(
                builder: (context, r, _) {
                  ref = r;
                  controller = _Controller(context, ref);
                  globalState.appController = controller;
                  return RepaintBoundary(
                    key: boundary,
                    child: Scaffold(
                      appBar: AppBar(title: const Text('管理聚合')),
                      body: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(missing ? 1.3 : 1),
                        ),
                        child: const AggregateView(aggregateId: 'work'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        // Let the real profile-file reads finish before checking the controls.
        await tester.runAsync(() async {
          for (var attempt = 0; attempt < 100; attempt++) {
            final refresh = tester.widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton &&
                    widget.tooltip == appLocalizations.refresh,
              ),
            );
            if (refresh.onPressed != null) return;
            await Future<void>.delayed(const Duration(milliseconds: 10));
            await tester.pump();
          }
          fail('aggregate member statistics did not finish');
        });
        await tester.pumpAndSettle();
        if (missing) {
          expect(
            find.text(appLocalizations.aggregateSourceMissing),
            findsWidgets,
          );
        }
        if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
          await captureFlutterFrame(
            tester,
            find.byKey(boundary),
            'build/feedback-20261127/aggregate-management-$scenario.png',
          );
        }
        await tester.tap(find.byTooltip(appLocalizations.aggregateRename));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(TextField),
          ),
          '出行配置',
        );
        await tester.runAsync(() async {
          await tester.tap(find.text(appLocalizations.save));
          await controller.lastAggregateSave!.timeout(
            const Duration(seconds: 3),
          );
        });
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(globalState.config.aggregates.single.name, '出行配置');
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        await tester.ensureVisible(find.text(appLocalizations.aggregateCustom));
        await tester.runAsync(() async {
          await tester.tap(find.text(appLocalizations.aggregateCustom));
          for (var attempt = 0; attempt < 100; attempt++) {
            if ((await preferences.getConfig())?.aggregates.single.mode ==
                AggregateMode.custom) {
              return;
            }
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
          fail('aggregate merge mode was not persisted');
        });
        await tester.pumpAndSettle();
        expect(globalState.config.aggregates.single.mode, AggregateMode.custom);
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        final member = find.byKey(ValueKey(profiles.last.id));
        await tester.scrollUntilVisible(
          member,
          350,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.runAsync(() async {
          await tester.tap(
            find.descendant(of: member, matching: find.byType(Switch)),
          );
          await controller.lastAggregateSave!.timeout(
            const Duration(seconds: 3),
          );
        });
        await tester.pumpAndSettle();
        expect(
          globalState.config.aggregates.single.memberIds,
          isNot(contains(profiles.last.id)),
        );
        expect(
          globalState.config.profiles.getProfile(profiles.last.id)!.url,
          profiles.last.url,
        );
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  for (final scripted in [false, true]) {
    testWidgets(
      'provider aggregate refreshes without stale member cache: script=$scripted',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, r, _) {
                globalState.appController = _Controller(context, r);
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.runAsync(() async {
          final member = profiles.last.copyWith(
            scriptId: scripted ? 'provider-script' : null,
          );
          globalState.config = globalState.config
              .copyWith(
                profiles: [profiles.first, member],
                aggregates: const [
                  AggregateProfile(
                    id: 'provider-work',
                    name: 'Providers',
                    baseProfileId: 'switch-A',
                    memberIds: ['switch-B'],
                    mode: AggregateMode.full,
                  ),
                ],
                scriptProps: scripted
                    ? const ScriptProps(
                        scripts: [
                          Script(
                            id: 'provider-script',
                            label: 'Provider script',
                            content:
                                "function main(c) { if (!c.proxies || !c.proxies.length) throw new Error('no proxy nodes'); return c; }",
                          ),
                        ],
                      )
                    : const ScriptProps(),
              )
              .withAggregateProfiles();
          globalState.config = globalState.config.copyWith(
            currentProfileId: globalState.config.aggregates.single.profileId,
          );
          final file = await member.getFile();
          const source = '''
proxy-providers:
  remote: {type: http, url: 'https://fixture.invalid/provider', path: ./fixture.yaml}
proxy-groups:
  - {name: Remote, type: select, use: [remote]}
rules: ['MATCH,Remote']
''';
          await file.writeAsString(source);
          for (var version = 1; version <= 2; version++) {
            final output = await globalState.patchRawConfig(
              patchConfig: globalState.config.patchClashConfig,
            );
            final nodes = (output['proxies'] as List)
                .where((n) => n['type'] == 'trojan')
                .toList();
            expect(nodes, hasLength(1));
            expect(nodes.single['name'], '[B] remote-$version');
            expect(nodes.single['server'], 'tls.example.test');
            expect(nodes.single['sni'], 'tls.example.test');
            expect(nodes.single['skip-cert-verify'], false);
            final group = (output['proxy-groups'] as List).firstWhere(
              (g) => g['name'] == '[B] Remote',
            );
            expect(group['proxies'], ['[B] remote-$version']);
            expect(group.containsKey('use'), false);
            expect(core.providerReads, version);
          }
          expect(await file.readAsString(), source);
        });
      },
      skip: scripted && scriptDll.isEmpty,
    );
  }

  for (final platform in ['android', 'windows']) {
    testWidgets(
      'aggregate switches independently and preserves source profiles on $platform',
      (tester) async {
        System.platformOverride = platform;
        globalState.config = globalState.config
            .copyWith(
              currentProfileId: profiles.last.id,
              aggregates: const [
                AggregateProfile(
                  id: 'work',
                  name: 'Work',
                  baseProfileId: 'switch-A',
                  memberIds: ['switch-B'],
                  mode: AggregateMode.full,
                ),
              ],
            )
            .withAggregateProfiles();
        final aggregateId = globalState.config.aggregates.single.profileId!;
        final container = ProviderContainer();
        addTearDown(container.dispose);
        var bound = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              navigatorKey: globalState.navigatorKey,
              home: ClashManager(
                child: Consumer(
                  builder: (context, r, _) {
                    if (!bound) {
                      ref = r;
                      controller = _Controller(context, ref);
                      globalState.appController = controller;
                      bound = true;
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          final original = await (await profiles.first.getFile())
              .readAsString();
          await controller.applyProfile(silence: true);
          expect(core.node, 'B-node');
          await controller.selectAggregate('work');
          container.read(needSetupProvider);
          await controller.lastChange!.timeout(const Duration(seconds: 20));
          expect(core.node, 'A-node');
          expect(globalState.config.currentProfileId, aggregateId);
          final snapshot = loadYaml(
            await File(
              await appPath.getProfilePath(aggregateId),
            ).readAsString(),
          );
          expect(
            (snapshot['proxies'] as List).map((p) => p['name']),
            containsAll(['A-node', '[B] B-node']),
          );
          controller.updateCurrentSelectedMap('Select', '[B] B-node');
          expect(
            globalState.config.profiles.getProfile('switch-A')!.selectedMap,
            isEmpty,
          );
          expect(
            globalState.config.currentProfile!.selectedMap['Select'],
            '[B] B-node',
          );
          // Updating a member refreshes the independent runtime configuration.
          final memberFile = await profiles.last.getFile();
          await memberFile.writeAsString(
            (await memberFile.readAsString()).replaceAll('B-node', 'B-updated'),
          );
          final refreshStarted = controller.nextApplyStarted =
              Completer<void>();
          controller.setProfileAndAutoApply(profiles.last);
          await refreshStarted.future.timeout(const Duration(seconds: 20));
          // This is a correctness check; contended CI workers can spend more
          // than five seconds generating the aggregate configuration.
          await controller.lastApply!.timeout(const Duration(seconds: 20));
          final refreshed = loadYaml(
            await File(
              await appPath.getProfilePath(aggregateId),
            ).readAsString(),
          );
          expect(
            (refreshed['proxies'] as List).map((p) => p['name']),
            contains('[B] B-updated'),
          );
          await controller.selectProfile('switch-A');
          container.read(needSetupProvider);
          await controller.lastChange!.timeout(const Duration(seconds: 20));
          expect(globalState.config.currentAggregateId, isNull);
          final standalone = loadYaml(
            await File(await appPath.configFilePath).readAsString(),
          );
          expect((standalone['proxies'] as List).map((p) => p['name']), [
            'A-node',
          ]);
          expect(
            await (await profiles.first.getFile()).readAsString(),
            original,
          );

          expect(
            globalState.config.profiles.getProfile('switch-A')!.url,
            profiles.first.url,
          );
          // Editing another aggregate must not change the live selection.
          await controller.saveAggregate(
            globalState.config.aggregates.single.copyWith(name: 'Renamed'),
          );
          expect(ref.read(currentProfileIdProvider), 'switch-A');
          expect(globalState.config.currentAggregate, isNull);
          expect(
            globalState.config.profiles.getProfile(aggregateId)!.label,
            'Renamed',
          );

          // A missing base is a visible error and uses the normal rollback.
          await controller.saveAggregate(
            globalState.config.aggregates.single.copyWith(
              baseProfileId: 'missing-source',
            ),
          );
          await controller.selectAggregate('work');
          container.read(needSetupProvider);
          await controller.lastChange!.timeout(const Duration(seconds: 5));
          expect(ref.read(currentProfileIdProvider), 'switch-A');
          expect(globalState.config.currentAggregate, isNull);
          expect(core.node, 'A-node');
          // The live manager also observes the rollback selection. Drain its
          // queued application before disposing the provider scope.
          container.read(needSetupProvider);
          await controller.lastChange!.timeout(const Duration(seconds: 5));
          // Removing the generated profile preserves both source subscriptions.
          await controller.deleteProfile(aggregateId);
          expect(globalState.config.aggregates, isEmpty);
          expect(
            globalState.config.profiles.map((p) => p.id),
            profiles.map((p) => p.id),
          );
          expect(
            await (await profiles.first.getFile()).readAsString(),
            original,
          );
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  for (final platform in ['android', 'windows']) {
    testWidgets(
      'deleting an aggregate source detaches it safely on $platform',
      (tester) async {
        System.platformOverride = platform;
        globalState.config = globalState.config
            .copyWith(
              currentProfileId: profiles.last.id,
              aggregates: const [
                AggregateProfile(
                  id: 'work',
                  name: 'Work',
                  baseProfileId: 'switch-A',
                  memberIds: ['switch-B'],
                  mode: AggregateMode.full,
                ),
              ],
            )
            .withAggregateProfiles();
        final aggregateId = globalState.config.aggregates.single.profileId!;
        final container = ProviderContainer();
        addTearDown(container.dispose);
        var bound = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              navigatorKey: globalState.navigatorKey,
              home: ClashManager(
                child: Consumer(
                  builder: (context, r, _) {
                    if (!bound) {
                      ref = r;
                      controller = _Controller(context, ref);
                      globalState.appController = controller;
                      bound = true;
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          await controller.applyProfile(silence: true);
          await controller.selectAggregate('work');
          container.read(needSetupProvider);
          await controller.lastChange!.timeout(const Duration(seconds: 20));
          expect(globalState.config.currentProfileId, aggregateId);

          await controller.deleteProfile('switch-B');
          expect(globalState.config.profiles.getProfile('switch-B'), isNull);
          expect(globalState.config.aggregates.single.memberIds, isEmpty);
          expect(
            await File(await appPath.getProfilePath(profiles.last.id)).exists(),
            isFalse,
          );
          expect(globalState.config.currentProfileId, aggregateId);
          await controller.lastApply?.timeout(const Duration(seconds: 20));
          await Future<void>.delayed(const Duration(milliseconds: 700));
          await controller.lastApply?.timeout(const Duration(seconds: 20));
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  for (final platform in ['android', 'windows']) {
    testWidgets('native script profile switching on $platform', (tester) async {
      System.platformOverride = platform;
      tester.view.physicalSize = platform == 'android'
          ? const Size(390, 844)
          : const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final script = const Script(id: 'native', label: 'Native fixture')
          .copyWith(
            content: '''
async function main(c) {
  c.proxies.forEach(p => p.name += ' · script');
  c['proxy-groups'] = [{name:'Select',type:'select',proxies:c.proxies.map(p=>p.name)}];
  c['rule-providers'] = {common: {type:'http',url:'http://127.0.0.1:1/rules.yaml',behavior:'domain',format:'yaml',interval:86400}};
  c.rules = ['RULE-SET,common,DIRECT','MATCH,Select'];
  return c;
}
''',
          );
      globalState.config = globalState.config.copyWith(
        scriptProps: ScriptProps(currentId: script.id, scripts: [script]),
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            theme: ThemeData(
              fontFamily: 'ScriptFixture',
              brightness: platform == 'android'
                  ? Brightness.dark
                  : Brightness.light,
            ),
            home: Consumer(
              builder: (context, r, _) {
                globalState.measure = Measure.of(context, 1);
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return RepaintBoundary(
                  key: boundary,
                  child: ProviderScope(
                    overrides: [queryProvider.overrideWith(() => Query())],
                    child: const ProxiesView(),
                  ),
                );
              },
            ),
          ),
        ),
      );
      final paths = <String>[];
      for (final id in ['switch-A', 'switch-B', 'switch-A']) {
        await tester.runAsync(() async {
          ref.read(currentProfileIdProvider.notifier).value = id;
          await controller.applyProfile(silence: true);
          final config = loadYaml(
            await File(await appPath.configFilePath).readAsString(),
          );
          paths.add(config['rule-providers']['common']['path'] as String);
          final output = File('build/script-loading/$id.json');
          await output.parent.create(recursive: true);
          await output.writeAsString(jsonEncode(config));
        });
        await tester.pumpAndSettle();
        final expected = id.endsWith('A')
            ? 'A-node · script'
            : 'B-node · script';
        expect(find.text(expected), findsWidgets);
        expect(ref.read(groupsProvider).last.all.single.name, expected);
      }
      expect(paths.toSet(), hasLength(1));
      await captureFlutterFrame(
        tester,
        find.byKey(boundary),
        'build/script-loading/script-switch-$platform.png',
      );
      core.emptyReads = 4;
      await tester.runAsync(() => controller.applyProfile(silence: true));
      await tester.pump();
      expect(find.text('A-node · script'), findsWidgets);
      await captureFlutterFrame(
        tester,
        find.byKey(boundary),
        'build/script-loading/transient-empty-$platform.png',
      );
      await tester.runAsync(() => controller.updateGroups());
      expect(ref.read(groupsProvider).last.all.single.name, 'A-node · script');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    }, skip: scriptDll.isEmpty);
  }

  testWidgets(
    'private DNS refresh applies changes once and retries failed reloads',
    (tester) async {
      String? privateHost = 'first.private.example';
      const channel = MethodChannel('service');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        return call.method == 'getPrivateDnsServerName' ? privateHost : null;
      });
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
        globalState.androidPrivateDnsServerName = null;
      });
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        globalState.androidPrivateDnsServerName = 'previous.private.example';
        globalState.startTime = DateTime.now().subtract(
          const Duration(seconds: 1),
        );
        await controller.refreshAndroidPrivateDnsOnNetworkChanged();
        expect(core.privateDnsUpdates, ['first.private.example']);
        expect(core.setups, isEmpty);
        await controller.refreshAndroidPrivateDnsOnNetworkChanged();
        privateHost = null;
        await controller.refreshAndroidPrivateDnsOnNetworkChanged();
        expect(core.privateDnsUpdates, ['first.private.example']);
        expect(
          globalState.androidPrivateDnsServerName,
          'first.private.example',
        );

        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        core.privateDnsError = 'invalid DNS configuration';
        privateHost = 'second.private.example';
        await controller.refreshAndroidPrivateDnsOnNetworkChanged();
        expect(
          globalState.androidPrivateDnsServerName,
          'first.private.example',
        );
        core.privateDnsError = '';
        await controller.refreshAndroidPrivateDnsOnNetworkChanged();
        expect(core.privateDnsUpdates, [
          'first.private.example',
          'second.private.example',
          'second.private.example',
        ]);
        expect(core.setups, isEmpty);
        expect(core.providerReads, 0);
        expect(core.node, 'A-node');
        expect(
          globalState.androidPrivateDnsServerName,
          'second.private.example',
        );
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  for (final warm in [false, true]) {
    testWidgets(
      'port collision checks preserve a live listener and cover cold start warm=$warm',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              navigatorKey: globalState.navigatorKey,
              home: Consumer(
                builder: (context, r, _) {
                  ref = r;
                  controller = _Controller(context, ref);
                  globalState.appController = controller;
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        final fallbackState = ref.listenManual(
          mixedPortFallbackProvider,
          (_, _) {},
        );
        addTearDown(fallbackState.close);
        await tester.runAsync(() async {
          final listener = await ServerSocket.bind(
            InternetAddress.loopbackIPv4,
            0,
          );
          try {
            ref
                .read(patchClashConfigProvider.notifier)
                .updateState(
                  (config) => config.copyWith(mixedPort: listener.port),
                );
            if (warm) await controller.applyProfile(silence: true);
            globalState.startTime = DateTime.now().subtract(
              const Duration(seconds: 1),
            );
            ref
                .read(vpnSettingProvider.notifier)
                .updateState(
                  (settings) => settings.copyWith(portFallback: true),
                );
            await controller.applyProfile(silence: true);
            expect(core.appliedPort == listener.port, warm);
            if (warm) {
              expect(ref.read(mixedPortFallbackProvider), isNull);
            } else {
              expect(ref.read(mixedPortFallbackProvider), core.appliedPort);
            }
          } finally {
            await listener.close();
          }
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  testWidgets(
    'stopped VPN keeps its acknowledged controller without probing its own port',
    (tester) async {
      await pumpStartup(tester);
      ref
          .read(vpnSettingProvider.notifier)
          .updateState(
            (settings) => settings.copyWith(controllerPortFallback: true),
          );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        final accepted = controller.effectiveExternalController;
        final attemptedBinds = <int>[];
        await IOOverrides.runZoned(
          () => controller.applyProfile(silence: true),
          serverSocketBind:
              (
                address,
                port, {
                backlog = 0,
                v6Only = false,
                shared = false,
              }) async {
                attemptedBinds.add(port);
                throw const SocketException(
                  'fixture port is owned by the current Core',
                );
              },
        );
        expect(attemptedBinds, isEmpty);
        expect(controller.effectiveExternalController, accepted);
      });
    },
  );

  testWidgets(
    'clients use the acknowledged port during pending and rejected updates',
    (tester) async {
      await pumpStartup(tester);
      System.platformOverride = 'android';
      await tester.runAsync(() async {
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((config) => config.copyWith(mixedPort: 17890));
        await controller.applyProfile(silence: true);
        ref.read(runTimeProvider.notifier).value = 1;
        void expectPort(int port) {
          expect(controller.effectiveMixedPort, port);
          expect(ref.read(proxyStateProvider).port, port);
          expect(ref.read(trayStateProvider).port, port);
        }

        expectPort(17890);
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((config) => config.copyWith(mixedPort: 17891));
        expectPort(17890);
        core.updateStarted = Completer<void>();
        core.pendingUpdate = Completer<String>();
        final started = core.updateStarted!.future;
        final update = controller.updateClashConfig();
        await started;
        expectPort(17890);
        core.pendingUpdate!.complete('fixture: requested port is occupied');
        await update;
        expectPort(17890);
        core.pendingUpdate = null;
        await controller.updateClashConfig();
        expectPort(17891);
        ref.read(runTimeProvider.notifier).value = null;
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((config) => config.copyWith(mixedPort: 17892));
        expectPort(17892);
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('mixed-port fallback stays off by default', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          navigatorKey: globalState.navigatorKey,
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              controller = _Controller(context, ref);
              globalState.appController = controller;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final fallbackState = ref.listenManual(
      mixedPortFallbackProvider,
      (_, _) {},
    );
    addTearDown(fallbackState.close);

    await tester.runAsync(() async {
      final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      try {
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((config) => config.copyWith(mixedPort: listener.port));
        globalState.startTime = DateTime.now().subtract(
          const Duration(seconds: 1),
        );

        await controller.applyProfile(silence: true);

        expect(core.appliedPort, listener.port);
        expect(ref.read(mixedPortFallbackProvider), isNull);
      } finally {
        await listener.close();
      }
    });

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  for (final platform in ['android', 'windows', 'linux', 'macos']) {
    testWidgets('DNS override respects node resolver settings on $platform', (
      tester,
    ) async {
      System.platformOverride = platform;
      await tester.runAsync(() async {
        final file = await profiles.first.getFile();
        await file.writeAsString('''
dns:
  enable: true
  nameserver: [223.5.5.5]
  proxy-server-nameserver: [223.5.5.5, 119.29.29.29]
  fallback: [1.1.1.1]
  fallback-filter: {geosite: [gfw]}
''', mode: FileMode.append);
      });
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final enabled in [false, true]) {
          globalState.config = globalState.config.copyWith(
            overrideDns: enabled,
          );
          await controller.applyProfile(silence: true);
          final output = loadYaml(
            await File(await appPath.configFilePath).readAsString(),
          );
          expect(
            output['dns']['proxy-server-nameserver'],
            enabled
                ? const Dns().proxyServerNameserver
                : ['223.5.5.5', '119.29.29.29'],
          );
          if (!enabled) {
            expect(output['dns']['fallback-filter']['geosite'], ['gfw']);
          }
        }
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
      'profile selection refreshes the scoped proxy page on $platform',
      (tester) async {
        System.platformOverride = platform;
        final container = await tester.runAsync(
          () async => ProviderContainer(),
        );
        addTearDown(container!.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: testLocale,
              supportedLocales: testSupportedLocales,
              localizationsDelegates: testLocalizationsDelegates,
              navigatorKey: globalState.navigatorKey,
              home: ClashManager(
                child: Consumer(
                  builder: (context, r, _) {
                    globalState.measure = Measure.of(context, 1);
                    ref = r;
                    controller = _Controller(context, ref);
                    globalState.appController = controller;
                    return ProviderScope(
                      overrides: [queryProvider.overrideWith(() => Query())],
                      child: const ProxiesView(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() => controller.applyProfile(silence: true));
        await tester.pumpAndSettle();
        expect(find.text('A-node'), findsWidgets);
        await tester.runAsync(() async {
          container.read(currentProfileIdProvider.notifier).value =
              profiles.last.id;
          container.read(needSetupProvider);
          expect(controller.lastChange, isNotNull);
          await controller.lastChange!.timeout(const Duration(seconds: 3));
        });
        await tester.pumpAndSettle();
        expect(core.node, 'B-node');
        expect(find.text('B-node'), findsWidgets);
        expect(find.text('A-node'), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  testWidgets(
    'a slow profile remains pending and the latest selection is applied next',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var bound = false;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: ClashManager(
              child: Consumer(
                builder: (context, r, _) {
                  if (!bound) {
                    ref = r;
                    controller = _Controller(context, ref);
                    globalState.appController = controller;
                    bound = true;
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        core.pendingSetup = Completer<void>();
        await controller.selectProfile(profiles.last.id);
        container.read(needSetupProvider);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(container.read(pendingProfileIdProvider), profiles.last.id);
        expect(core.node, 'A-node');
        final nextSelection = controller.selectProfile(profiles.first.id);
        expect(container.read(pendingProfileIdProvider), profiles.first.id);
        core.pendingSetup!.complete();
        await controller.lastChange!.timeout(const Duration(seconds: 3));
        await nextSelection;
        container.read(needSetupProvider);
        await controller.lastChange!.timeout(const Duration(seconds: 3));
        expect(core.node, 'A-node');
        expect(container.read(groupsProvider).last.all.single.name, 'A-node');
        expect(container.read(pendingProfileIdProvider), isNull);
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('profile cards accept the latest choice while B is applying', (
    tester,
  ) async {
    const cards = Key('profile-cards');
    if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    }
    globalState.config = globalState.config.copyWith(
      profiles: [...profiles, thirdProfile],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          navigatorKey: globalState.navigatorKey,
          theme: ThemeData(fontFamily: 'HarmonyOS_Sans'),
          home: ClashManager(
            child: Consumer(
              builder: (context, r, _) {
                globalState.measure = Measure.of(context, 1);
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return ProviderScope(
                  overrides: [queryProvider.overrideWith(() => Query())],
                  child: const RepaintBoundary(
                    key: cards,
                    child: ProfilesView(),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => controller.applyProfile(silence: true));
    await tester.pumpAndSettle();

    Future<void> capture(String state) async {
      if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
        await captureFlutterFrame(
          tester,
          find.byKey(cards),
          'build/core-x/delay-diagnostics/profile-selection-$state.png',
        );
      }
    }

    await capture('ready');
    core.releaseB = Completer<void>();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(Key(profiles.last.id)).last);
      await core.startedB.future.timeout(const Duration(seconds: 3));
    });
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(Key(profiles.first.id)).last);
      await tester.tap(find.byKey(Key(thirdProfile.id)).last);
    });
    await tester.pump();
    expect(ref.read(currentProfileIdProvider), profiles.last.id);
    expect(ref.read(pendingProfileIdProvider), thirdProfile.id);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Configuration queued',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 240));
    await capture('pending');
    await tester.runAsync(() async {
      final applied = Completer<void>();
      final listener = ref.listenManual(groupsProvider, (_, groups) {
        if (!applied.isCompleted &&
            groups.any((group) => group.now == 'C-node')) {
          applied.complete();
        }
      });
      try {
        core.releaseB!.complete();
        await applied.future.timeout(const Duration(seconds: 3));
        await controller.lastChange;
      } finally {
        listener.close();
      }
    });
    await tester.pumpAndSettle();
    expect(ref.read(currentProfileIdProvider), thirdProfile.id);
    expect(ref.read(pendingProfileIdProvider), isNull);
    expect(core.setups, ['A-node', 'B-node', 'C-node']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'automatic groups reflect native locks and release without reasserting stale choices',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        for (final type in ['URLTest', 'Fallback']) {
          core.groupType = type;
          core.nativeLock = core.node;
          await controller.updateGroups();
          expect(ref.read(selectedMapProvider)['Select'], core.node);
          core.nativeLock = '';
          await controller.updateGroups();
          expect(ref.read(selectedMapProvider).containsKey('Select'), isFalse);
        }
        expect(core.changes, isEmpty);
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );
  testWidgets(
    'switch publishes B nodes even when old DNS flush never answers',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        expect(ref.read(groupsProvider).last.all.single.name, 'A-node');
        const measured = Delay(
          url: 'https://example.invalid/delay',
          name: 'A-node',
          value: 65,
        );
        controller.setDelay(measured);
        controller.setDelay(measured.copyWith(name: 'removed-node'));
        await controller.applyProfile(silence: true);
        controller.setDelay(measured.copyWith(value: -1), background: true);
        expect(ref.read(delayDataSourceProvider)[measured.url], {'A-node': 65});

        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        final change = controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        await change.timeout(const Duration(seconds: 3));
        expect(ref.read(groupsProvider).last.all.single.name, 'B-node');
        expect(ref.read(delayDataSourceProvider)[measured.url], isNull);
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );
  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    for (final close in [false, true]) {
      for (final rejected in [false, true]) {
        testWidgets(
          '$platform profile cleanup respects close=$close rejected=$rejected',
          (tester) async {
            await pumpStartup(tester);
            System.platformOverride = platform;
            ref
                .read(appSettingProvider.notifier)
                .updateState(
                  (value) => value.copyWith(closeConnections: close),
                );
            await tester.runAsync(() async {
              await controller.applyProfile(silence: true);
              globalState.startTime = DateTime.now();
              core.rejectB = rejected;
              core.pendingClose = Completer<bool>();
              ref.read(currentProfileIdProvider.notifier).value =
                  profiles.last.id;
              try {
                await controller
                    .handleChangeProfile(previousProfileId: profiles.first.id)
                    // Real configuration I/O and rollback can contend with
                    // parallel tests; this verifies cleanup, not disk latency.
                    .timeout(const Duration(seconds: 20));
                expect(
                  core.closedForNodes,
                  close && !rejected ? ['B-node'] : isEmpty,
                );
                expect(core.node, rejected ? 'A-node' : 'B-node');
              } finally {
                core.pendingClose!.complete(true);
              }
            });
          },
        );
      }
    }
  }

  testWidgets('stopped or unchanged profiles do not close connections', (
    tester,
  ) async {
    await pumpStartup(tester);
    System.platformOverride = 'android';
    ref
        .read(appSettingProvider.notifier)
        .updateState((value) => value.copyWith(closeConnections: true));
    await tester.runAsync(() async {
      await controller.applyProfile(silence: true);
      ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
      await controller.handleChangeProfile(
        previousProfileId: profiles.first.id,
      );
      globalState.startTime = DateTime.now();
      await controller.handleChangeProfile(previousProfileId: profiles.last.id);
      expect(core.closedForNodes, isEmpty);
    });
  });

  testWidgets(
    'connection refresh observes Windows proxy drift without taking ownership',
    (tester) async {
      await pumpStartup(tester);
      ref.read(runTimeProvider.notifier).value = 0;
      ref.read(appliedMixedPortProvider.notifier).state = 17891;
      final expected = '127.0.0.1:${controller.effectiveMixedPort}';
      var writes = 0;
      ProxyOwnership.startForTest = (_, _) async {
        writes++;
        return true;
      };
      ProxyOwnership.stopForTest = () async {
        writes++;
        return true;
      };
      addTearDown(() {
        ProxyOwnership.readForTest = null;
        ProxyOwnership.startForTest = null;
        ProxyOwnership.stopForTest = null;
      });
      for (final (snapshot, applied) in <(ProxySnapshot?, bool?)>[
        (ProxySnapshot(enable: 1, server: expected), true),
        (const ProxySnapshot(), false),
        (const ProxySnapshot(enable: 1, server: 'other'), false),
        (
          ProxySnapshot(
            enable: 1,
            server: expected,
            autoConfigUrl: 'fixture.pac',
          ),
          false,
        ),
        (null, null),
        (ProxySnapshot(enable: 1, server: expected), true),
      ]) {
        ProxyOwnership.readForTest = () => snapshot;
        controller.refreshConnectionCheck();
        expect(ref.read(systemProxyAppliedProvider), applied);
      }
      expect(writes, 0);
      controller.dispose();
    },
  );

  testWidgets(
    'overlapping switches keep selections with their source profile',
    (tester) async {
      await pumpStartup(tester);
      await tester.runAsync(() async {
        for (final profile in profiles) {
          ref
              .read(profilesProvider.notifier)
              .setProfile(
                profile.copyWith(
                  selectedMap: {'Select': '${profile.label}-node'},
                ),
              );
        }
        await controller.applyProfile(silence: true);
        final bRead = Completer<void>();
        final release = Completer<void>();
        core.beforeConfigRead = () async {
          core.beforeConfigRead = null;
          bRead.complete();
          await release.future;
        };
        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        final switchB = controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        await bRead.future;
        ref.read(currentProfileIdProvider.notifier).value = profiles.first.id;
        final switchA = controller.handleChangeProfile(
          previousProfileId: profiles.last.id,
        );
        release.complete();
        await Future.wait([switchB, switchA]);
        expect(core.setupSelections, [
          'A-node/A-node',
          'B-node/B-node',
          'A-node/A-node',
        ]);
        expect(
          ref
              .read(profilesProvider)
              .getProfile(profiles.last.id)!
              .selectedMap['Select'],
          'B-node',
        );
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'proxy observation skips stopped, transitioning and non-Windows sessions',
    (tester) async {
      await pumpStartup(tester);
      var reads = 0;
      ProxyOwnership.readForTest = () {
        reads++;
        return const ProxySnapshot();
      };
      addTearDown(() => ProxyOwnership.readForTest = null);
      controller.refreshSystemProxyStatus();
      ref.read(runTimeProvider.notifier).value = 0;
      for (final platform in ['android', 'macos', 'linux']) {
        System.platformOverride = platform;
        controller.refreshSystemProxyStatus();
      }
      System.platformOverride = 'windows';
      for (final target in [false, true]) {
        ref.read(connectionTargetProvider.notifier).state = target;
        controller.refreshSystemProxyStatus();
      }
      ref.read(connectionTargetProvider.notifier).state = null;
      ref.read(isRestartingCoreProvider.notifier).state = true;
      controller.refreshSystemProxyStatus();
      ref.read(isRestartingCoreProvider.notifier).state = false;
      ref
          .read(networkSettingProvider.notifier)
          .updateState((value) => value.copyWith(systemProxy: false));
      controller.refreshSystemProxyStatus();
      expect(reads, 0);
    },
  );

  for (final platform in ['windows', 'macos', 'linux']) {
    testWidgets(
      '$platform: denied TUN authorization rolls back the profile and allows retry',
      (tester) async {
        var authorized = false;
        // Replace the OS permission boundary, not the profile transaction.
        // Simulating Windows must not load shell32.dll on another host or
        // depend on the runner's privilege level. Helper mechanics have their
        // own Windows tests.
        await pumpStartup(
          tester,
          authorizeCore: ({required currentCoreUsesHelper}) async =>
              authorized ? AuthorizeCode.none : AuthorizeCode.error,
        );
        System.platformOverride = platform;
        await tester.runAsync(() async {
          await controller.applyProfile(silence: true);
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((config) => config.copyWith.tun(enable: true));
          ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
          await controller.handleChangeProfile(
            previousProfileId: profiles.first.id,
          );
          expect(core.node, 'A-node');
          expect(core.setups, ['A-node']);
          expect(ref.read(currentProfileIdProvider), profiles.first.id);
          expect(ref.read(realTunEnableProvider), isFalse);
          expect(ref.read(isRestartingCoreProvider), isFalse);

          authorized = true;
          ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
          await controller.handleChangeProfile(
            previousProfileId: profiles.first.id,
          );
          expect(core.node, 'B-node');
          expect(core.setups, ['A-node', 'B-node']);
          expect(ref.read(currentProfileIdProvider), profiles.last.id);
          expect(ref.read(realTunEnableProvider), isTrue);
          expect(ref.read(isRestartingCoreProvider), isFalse);
        });
      },
    );
  }

  testWidgets('late group reads cannot overwrite a newly selected profile', (
    tester,
  ) async {
    await pumpStartup(tester);
    await tester.runAsync(() async {
      await controller.applyProfile(silence: true);
      ref
          .read(profilesProvider.notifier)
          .setProfile(
            profiles.last.copyWith(selectedMap: {'Select': 'B-node'}),
          );
      final started = Completer<void>();
      final release = Completer<void>();
      core.beforeProxiesRead = () async {
        core.beforeProxiesRead = null;
        started.complete();
        await release.future;
      };
      core.node = 'A-stale';
      final refresh = controller.updateGroups();
      await started.future;
      ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
      release.complete();
      await refresh;
      expect(ref.read(selectedMapProvider)['Select'], 'B-node');
      expect(ref.read(groupsProvider).last.now, 'A-node');
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'superseded failures preserve the latest choice and restore the last applied profile',
    (tester) async {
      await pumpStartup(tester);
      await tester.runAsync(() async {
        ref.read(profilesProvider.notifier).setProfile(thirdProfile);
        await controller.applyProfile(silence: true);
        core.rejectB = true;
        core.rejectC = true;
        core.releaseB = Completer<void>();
        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        final switchB = controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        await core.startedB.future;
        ref.read(currentProfileIdProvider.notifier).value = thirdProfile.id;
        final switchC = controller.handleChangeProfile(
          previousProfileId: profiles.last.id,
        );
        core.releaseB!.complete();
        await Future.wait([switchB, switchC]);
        expect(core.setups, ['A-node', 'B-node', 'C-node', 'A-node']);
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        expect(ref.read(groupsProvider).last.now, 'A-node');
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'a rejected subscription restores A and B can be retried without restarting',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        core.rejectB = true;
        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        await controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        expect(ref.read(groupsProvider).last.all.single.name, 'A-node');
        core.rejectB = false;
        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        await controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        expect(ref.read(groupsProvider).last.all.single.name, 'B-node');
      });
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'transient empty group reads after switching do not leave A forever',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, r, _) {
                ref = r;
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        core.emptyReads = 4;
        ref.read(currentProfileIdProvider.notifier).value = profiles.last.id;
        await controller.handleChangeProfile(
          previousProfileId: profiles.first.id,
        );
        expect(ref.read(groupsProvider).last.all.single.name, 'A-node');
        await Future<void>.delayed(const Duration(milliseconds: 4200));
        expect(ref.read(groupsProvider).last.all.single.name, 'B-node');
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'rollback through the live manager serializes config generation',
    (tester) async {
      System.platformOverride = 'windows';
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var bound = false;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: ClashManager(
              child: Consumer(
                builder: (context, r, _) {
                  if (!bound) {
                    ref = r;
                    controller = _Controller(context, r);
                    globalState.appController = controller;
                    bound = true;
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await controller.applyProfile(silence: true);
        core.rejectB = true;
        await controller.selectProfile(profiles.last.id);
        container.read(needSetupProvider);
        await controller.lastChange;
        container.read(needSetupProvider);
        await controller.lastChange;
        expect(core.maxConfigReadsInFlight, 1);
        expect(ref.read(currentProfileIdProvider), profiles.first.id);
        expect(ref.read(groupsProvider).last.now, 'A-node');
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('shared config failure does not bounce between subscriptions', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var bound = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          navigatorKey: globalState.navigatorKey,
          home: ClashManager(
            child: Consumer(
              builder: (context, r, _) {
                if (!bound) {
                  ref = r;
                  controller = _Controller(context, r);
                  globalState.appController = controller;
                  bound = true;
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    var failures = 0;
    core.beforeConfigRead = () async {
      // Bound the pre-fix reproduction so an actual notification loop cannot
      // hang the test runner. Both the new and old config fail identically.
      if (++failures <= 12) {
        throw const FileSystemException('fixture storage unavailable');
      }
    };
    await tester.runAsync(() async {
      await controller.selectProfile(profiles.last.id);
      for (var i = 0; i < 6; i++) {
        container.read(needSetupProvider);
        await controller.lastChange;
        await Future<void>.delayed(Duration.zero);
      }
    });
    expect(
      failures,
      2,
      reason:
          'one attempt and one bounded restoration, without subscription ping-pong',
    );
    expect(ref.read(currentProfileIdProvider), profiles.first.id);
    expect(ref.read(pendingProfileIdProvider), isNull);
    expect(ref.read(isRestartingCoreProvider), false);
    core.beforeConfigRead = null;
    await tester.runAsync(() async {
      await controller.selectProfile(profiles.last.id);
      container.read(needSetupProvider);
      await controller.lastChange;
    });
    expect(ref.read(groupsProvider).last.all.single.name, 'B-node');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('DNS override applies without entering profile restart', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: ClashManager(
            child: Consumer(
              builder: (context, ref, _) {
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const Scaffold(body: OverrideItem());
              },
            ),
          ),
        ),
      ),
    );
    final toggle = find.byType(Switch);
    final before = tester.widget<Switch>(toggle).value;
    await tester.runAsync(() async {
      await tester.tap(toggle);
      container.read(needSetupProvider);
      await controller.lastApply!.timeout(const Duration(seconds: 3));
    });
    await tester.pump();
    expect(tester.widget<Switch>(toggle).value, !before);
    expect(controller.lastChange, isNull);
    expect(container.read(isRestartingCoreProvider), isFalse);
    expect(core.setups, ['A-node']);
    await tester.pumpWidget(const SizedBox());
  });

  Future<ProviderContainer> pumpDnsEditorTransaction(
    WidgetTester tester, {
    bool running = true,
    bool enabled = true,
  }) async {
    globalState.config = globalState.config.copyWith(overrideDns: enabled);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var bound = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: ClashManager(
            child: Consumer(
              builder: (context, r, _) {
                if (!bound) {
                  ref = r;
                  controller = _Controller(context, r);
                  globalState.appController = controller;
                  bound = true;
                }
                return const Scaffold(body: ListenItem());
              },
            ),
          ),
        ),
      ),
    );
    if (running) {
      await tester.runAsync(() => controller.applyProfile(silence: true));
      globalState.startTime = DateTime.now().subtract(
        const Duration(seconds: 1),
      );
    }
    return container;
  }

  for (final target in ['Select', 'DIRECT', 'REJECT']) {
    for (final rejected in [true, false]) {
      testWidgets(
        'connection rule target $target applies with acknowledgement and guarded undo, rejected=$rejected',
        (tester) async {
          final container = await pumpDnsEditorTransaction(
            tester,
            enabled: false,
          );
          final before = container.read(currentProfileProvider)!;
          if (target == 'Select') {
            controller.setProfile(
              before.copyWith(selectedMap: {'Select': '[old] A-node'}),
            );
          }
          final profile = container.read(currentProfileProvider)!;
          final receipt = globalState.lastAppliedConfig!;
          final change = Rule.value('DOMAIN,exact.example,$target');
          final request = ConnectionRuleEdit(
            receipt: receipt,
            profile: profile,
            next: withExactRule(profile.overrideData, change, true),
            rule: change,
            target: target,
          );
          await tester.runAsync(() async {
            final file = File(await appPath.configFilePath);
            final original = await file.readAsString();
            expect(receipt.id, profile.id);
            expect(receipt.matches(await file.readAsBytes()), isTrue);
            if (rejected) {
              core.dnsValidationError = 'fixture rejected';
              await expectLater(
                controller.saveConnectionRule(request),
                throwsA(anything),
              );
              expect(await file.readAsString(), original);
              expect(globalState.lastAppliedConfig, same(receipt));
              expect(container.read(currentProfileProvider), profile);
              expect(controller.pendingRuleUndo, isNull);
            } else {
              expect(await controller.saveConnectionRule(request), isTrue);
              final after = container.read(currentProfileProvider)!;
              expect(after.overrideData.runningRule, contains(change.value));
              if (target == 'Select') {
                expect(after.selectedMap['Select'], 'A-node');
              }
              expect(
                await readAcceptedRules(
                  file.path,
                  globalState.lastAppliedConfig!,
                ),
                contains(change.value),
              );
              final undo = controller.pendingRuleUndo!;
              expect(() => undo.edit(profile), throwsStateError);
              await expectLater(
                controller.saveConnectionRule(request),
                throwsStateError,
              );
              expect(
                await controller.saveConnectionRule(undo.edit(after)),
                isTrue,
              );
              expect(controller.pendingRuleUndo, isNull);
              expect(
                await readAcceptedRules(
                  file.path,
                  globalState.lastAppliedConfig!,
                ),
                isNot(contains(change.value)),
              );
            }
            expect(
              container.read(currentProfileProvider)!.overrideData,
              profile.overrideData,
            );
          });
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  testWidgets(
    'DNS YAML transaction applies once and synchronizes form and storage',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester);
      final original = container.read(patchClashConfigProvider).dns;
      final dns = original.copyWith(
        configurationVersion: 1,
        listen: '127.0.0.1:1053',
        nameserverPolicy: {
          '+.test': ['9.9.9.9', '1.1.1.1'],
        },
        cacheMaxSize: 1024,
        proxyServerNameserverPolicy: {
          '+.node.test': ['9.9.9.9'],
        },
      );
      await tester.runAsync(() async {
        expect(
          await controller.saveDnsOverride(dns, expected: original),
          isTrue,
        );
        container.read(needSetupProvider);
        expect(core.dnsConfigurations, hasLength(2));
        expect(core.dnsConfigurations.last['nameserver-policy']['+.test'], [
          '9.9.9.9',
          '1.1.1.1',
        ]);
        expect(core.dnsConfigurations.last['cache-max-size'], 1024);
        expect(
          core.dnsConfigurations.last.containsKey('x-fluxora-dns-version'),
          isFalse,
        );
        expect((await preferences.getConfig())!.patchClashConfig.dns, dns);
      });
      await tester.pump();
      expect(find.text('127.0.0.1:1053'), findsOneWidget);
      expect(controller.lastChange, isNull);
      expect(core.listenerStarts, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'history rule-only restore preserves the enabled DNS override at runtime',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester, enabled: true);
      final profile = container.read(currentProfileProvider)!;
      final dns = container.read(patchClashConfigProvider).dns;
      await tester.runAsync(() => ConfigHistoryStore.instance.clear(profile));
      final nextRules = OverrideData(
        enable: true,
        rule: OverrideRule(
          type: OverrideRuleType.added,
          addedRules: [Rule.value('DOMAIN,history.example,Select')],
        ),
      );
      await tester.runAsync(() async {
        expect(
          await controller.restoreConfigHistory(
            ConfigHistoryRestorePlan(
              profile: profile,
              snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
              restoreRules: true,
              nextOverrideData: nextRules,
              restoreDns: false,
              expectedDns: dns,
              nextDns: dns,
              expectedOverrideDns: true,
              nextOverrideDns: true,
            ),
          ),
          isTrue,
        );
      });
      expect(container.read(overrideDnsProvider), isTrue);
      expect(container.read(currentProfileProvider)!.overrideData, nextRules);
      expect(
        core.dnsConfigurations.last['nameserver'],
        dns.toCoreJson()['nameserver'],
      );
      final history = await tester.runAsync(
        () => ConfigHistoryStore.instance.list(profile),
      );
      expect(
        history!.map((entry) => entry.operation),
        contains(ConfigHistoryOperation.restore),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'history rule-only restore saves while the active service is stopped',
    (tester) async {
      final container = await pumpDnsEditorTransaction(
        tester,
        running: false,
        enabled: false,
      );
      final profile = container.read(currentProfileProvider)!;
      final dns = container.read(patchClashConfigProvider).dns;
      final nextRules = OverrideData(
        enable: true,
        rule: OverrideRule(
          type: OverrideRuleType.added,
          addedRules: [Rule.value('DOMAIN,offline-history.example,Select')],
        ),
      );
      await tester.runAsync(() async {
        expect(
          await controller.restoreConfigHistory(
            ConfigHistoryRestorePlan(
              profile: profile,
              snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
              restoreRules: true,
              nextOverrideData: nextRules,
              restoreDns: false,
              expectedDns: dns,
              nextDns: dns,
              expectedOverrideDns: false,
              nextOverrideDns: false,
            ),
          ),
          isFalse,
        );
        expect(
          (await preferences.getConfig())!.profiles
              .getProfile(profile.id)!
              .overrideData,
          nextRules,
        );
        expect(container.read(overrideDnsProvider), isFalse);
        expect(core.setups, isEmpty);
        expect(
          (await ConfigHistoryStore.instance.list(
            profile,
          )).map((entry) => entry.operation),
          contains(ConfigHistoryOperation.restore),
        );
      });
      expect(container.read(currentProfileProvider)!.overrideData, nextRules);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'inactive history restore reports a failed persistence rollback',
    (tester) async {
      final container = await pumpDnsEditorTransaction(
        tester,
        running: false,
        enabled: false,
      );
      final profile = container
          .read(profilesProvider)
          .getProfile(profiles.last.id)!;
      final nextRules = OverrideData(
        enable: true,
        rule: OverrideRule(
          type: OverrideRuleType.added,
          addedRules: [Rule.value('DOMAIN,rollback-history.example,Select')],
        ),
      );
      final previousStore = SharedPreferencesStorePlatform.instance;
      addTearDown(
        () => SharedPreferencesStorePlatform.instance = previousStore,
      );
      SharedPreferencesStorePlatform.instance = _FailConfigWriteCountStore(2);
      await tester.runAsync(() async {
        await expectLater(
          controller.restoreConfigHistory(
            ConfigHistoryRestorePlan(
              profile: profile,
              snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
              restoreRules: true,
              nextOverrideData: nextRules,
              restoreDns: false,
              expectedDns: container.read(patchClashConfigProvider).dns,
              nextDns: container.read(patchClashConfigProvider).dns,
              expectedOverrideDns: false,
              nextOverrideDns: false,
            ),
          ),
          throwsStateError,
        );
      });
      expect(
        container.read(profilesProvider).getProfile(profile.id)!.overrideData,
        profile.overrideData,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'history restore with DNS override disabled does not inject saved DNS into Core',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester, enabled: true);
      final profile = container.read(currentProfileProvider)!;
      final currentDns = container.read(patchClashConfigProvider).dns;
      final savedDns = currentDns.copyWith(
        configurationVersion: 1,
        listen: '127.0.0.1:1066',
      );
      await tester.runAsync(() async {
        expect(
          await controller.restoreConfigHistory(
            ConfigHistoryRestorePlan(
              profile: profile,
              snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
              restoreRules: false,
              nextOverrideData: null,
              restoreDns: true,
              expectedDns: currentDns,
              nextDns: savedDns,
              expectedOverrideDns: true,
              nextOverrideDns: false,
            ),
          ),
          isTrue,
        );
      });
      expect(container.read(overrideDnsProvider), isFalse);
      expect(container.read(patchClashConfigProvider).dns, savedDns);
      expect(core.dnsConfigurations.last['listen'], isNot('127.0.0.1:1066'));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'history DNS restore does not overwrite an override toggle made while queued',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester, enabled: true);
      final profile = container.read(currentProfileProvider)!;
      final currentDns = container.read(patchClashConfigProvider).dns;
      final savedDns = currentDns.copyWith(
        configurationVersion: 1,
        listen: '127.0.0.1:1068',
      );
      await tester.runAsync(() async {
        final setupStarted = core.dnsSetupStarted = Completer<void>();
        final releaseSetup = core.pendingDnsSetup = Completer<void>();
        final blocker = controller.saveDnsOverride(
          currentDns,
          expected: currentDns,
        );
        await setupStarted.future;
        final restore = controller.restoreConfigHistory(
          ConfigHistoryRestorePlan(
            profile: profile,
            snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
            restoreRules: false,
            nextOverrideData: null,
            restoreDns: true,
            expectedDns: currentDns,
            nextDns: savedDns,
            expectedOverrideDns: true,
            nextOverrideDns: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        container.read(overrideDnsProvider.notifier).value = false;
        releaseSetup.complete();
        await expectLater(blocker, throwsStateError);
        await expectLater(restore, throwsStateError);
        expect(container.read(overrideDnsProvider), isFalse);
        expect(container.read(patchClashConfigProvider).dns, currentDns);
      });
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'failed history restore rolls back DNS and the Core config file',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester, enabled: true);
      final profile = container.read(currentProfileProvider)!;
      final currentDns = container.read(patchClashConfigProvider).dns;
      final restoredDns = currentDns.copyWith(
        configurationVersion: 1,
        listen: '127.0.0.1:1067',
      );
      await tester.runAsync(() async {
        final file = File(await appPath.configFilePath);
        final before = await file.readAsString();
        core.rejectDnsListen = '127.0.0.1:1067';
        await expectLater(
          controller.restoreConfigHistory(
            ConfigHistoryRestorePlan(
              profile: profile,
              snapshotScope: ConfigHistoryStore.instance.scopeFor(profile),
              restoreRules: false,
              nextOverrideData: null,
              restoreDns: true,
              expectedDns: currentDns,
              nextDns: restoredDns,
              expectedOverrideDns: true,
              nextOverrideDns: true,
            ),
          ),
          throwsStateError,
        );
        expect(container.read(patchClashConfigProvider).dns, currentDns);
        expect(container.read(overrideDnsProvider), isTrue);
        expect(
          container.read(currentProfileProvider)!.overrideData,
          profile.overrideData,
        );
        expect(await file.readAsString(), before);
      });
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final failure in ['validate', 'apply']) {
    testWidgets(
      'DNS YAML $failure failure preserves settings and runtime file',
      (tester) async {
        final container = await pumpDnsEditorTransaction(tester);
        final original = container.read(patchClashConfigProvider).dns;
        await tester.runAsync(() async {
          final file = File(await appPath.configFilePath);
          final before = await file.readAsString();
          core.dnsValidationError = failure == 'validate'
              ? 'Invalid DNS fixture'
              : '';
          core.rejectDnsListen = failure == 'apply' ? '127.0.0.1:1053' : null;
          await expectLater(
            controller.saveDnsOverride(
              original.copyWith(
                configurationVersion: 1,
                listen: '127.0.0.1:1053',
              ),
              expected: original,
            ),
            throwsA(anything),
          );
          expect(container.read(patchClashConfigProvider).dns, original);
          expect(globalState.config.patchClashConfig.dns, original);
          expect(await file.readAsString(), before);
          expect(core.dnsConfigurations.last['listen'], original.listen);
        });
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final enabled in [true, false]) {
    testWidgets(
      'DNS YAML stopped save with override=$enabled never starts or applies service',
      (tester) async {
        final container = await pumpDnsEditorTransaction(
          tester,
          running: false,
          enabled: enabled,
        );
        final original = container.read(patchClashConfigProvider).dns;
        final dns = original.copyWith(
          configurationVersion: 1,
          listen: '127.0.0.1:1054',
        );
        await tester.runAsync(() async {
          expect(
            await controller.saveDnsOverride(dns, expected: original),
            isFalse,
          );
          container.read(needSetupProvider);
          expect(core.dnsConfigurations, isEmpty);
          expect(core.listenerStarts, 0);
          expect((await preferences.getConfig())!.patchClashConfig.dns, dns);
        });
        await tester.pump();
        expect(find.text('127.0.0.1:1054'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('DNS YAML stale editor does not overwrite newer form edits', (
    tester,
  ) async {
    final container = await pumpDnsEditorTransaction(
      tester,
      running: false,
      enabled: false,
    );
    final original = container.read(patchClashConfigProvider).dns;
    final newer = original.copyWith(
      configurationVersion: 1,
      listen: '127.0.0.1:1060',
    );
    container
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(dns: newer));
    await tester.runAsync(
      () => expectLater(
        controller.saveDnsOverride(
          original.copyWith(configurationVersion: 1, listen: '127.0.0.1:1070'),
          expected: original,
        ),
        throwsStateError,
      ),
    );
    expect(container.read(patchClashConfigProvider).dns, newer);
    expect(core.dnsConfigurations, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'DNS YAML persistence failure rolls back Core file and settings',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester);
      final previousStore = SharedPreferencesStorePlatform.instance;
      addTearDown(
        () => SharedPreferencesStorePlatform.instance = previousStore,
      );
      final original = container.read(patchClashConfigProvider).dns;
      await tester.runAsync(() async {
        final file = File(await appPath.configFilePath);
        final before = await file.readAsString();
        SharedPreferencesStorePlatform.instance = _FailOnceStore();
        await expectLater(
          controller.saveDnsOverride(
            original.copyWith(
              configurationVersion: 1,
              listen: '127.0.0.1:1053',
            ),
            expected: original,
          ),
          throwsStateError,
        );
        expect(container.read(patchClashConfigProvider).dns, original);
        expect(await file.readAsString(), before);
        expect(core.dnsConfigurations.last['listen'], original.listen);
        expect((await preferences.getConfig())!.patchClashConfig.dns, original);
      });
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('DNS YAML validation rejects an intervening configuration edit', (
    tester,
  ) async {
    final container = await pumpDnsEditorTransaction(
      tester,
      running: false,
      enabled: false,
    );
    final original = container.read(patchClashConfigProvider).dns;
    await tester.runAsync(() async {
      final started = core.dnsValidationStarted = Completer<void>();
      final pending = core.pendingDnsValidation = Completer<void>();
      final saving = controller.saveDnsOverride(
        original.copyWith(configurationVersion: 1, listen: '127.0.0.1:1053'),
        expected: original,
      );
      final rejected = expectLater(saving, throwsStateError);
      await started.future;
      container
          .read(patchClashConfigProvider.notifier)
          .updateState((s) => s.copyWith(ipv6: !s.ipv6));
      pending.complete();
      await rejected;
      expect(container.read(patchClashConfigProvider).dns, original);
      expect(core.dnsConfigurations, isEmpty);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'DNS YAML save interrupted by explicit stop never rolls back by starting service',
    (tester) async {
      final container = await pumpDnsEditorTransaction(tester);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('service'),
        (call) async => call.method == 'getPrivateDnsServerName' ? '' : true,
      );
      final original = container.read(patchClashConfigProvider).dns;
      await tester.runAsync(() async {
        final started = core.dnsSetupStarted = Completer<void>();
        final pending = core.pendingDnsSetup = Completer<void>();
        final saving = controller.saveDnsOverride(
          original.copyWith(configurationVersion: 1, listen: '127.0.0.1:1053'),
          expected: original,
        );
        final failed = expectLater(saving, throwsA(anything));
        await started.future;
        final stopping = controller.updateStatus(false);
        pending.complete();
        await failed;
        await stopping;
        expect(container.read(patchClashConfigProvider).dns, original);
        expect(core.listenerStarts, 0);
        expect(core.dnsConfigurations, hasLength(2));
        expect(globalState.isStart, isFalse);
      });
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'profile selection through the live manager refreshes the scoped proxy page',
    (tester) async {
      final container = await tester.runAsync(() async => ProviderContainer());
      addTearDown(container!.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            home: ClashManager(
              child: Consumer(
                builder: (context, r, _) {
                  globalState.measure = Measure.of(context, 1);
                  ref = r;
                  controller = _Controller(context, ref);
                  globalState.appController = controller;
                  return ProviderScope(
                    overrides: [queryProvider.overrideWith(() => Query())],
                    child: const ProxiesView(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() => controller.applyProfile(silence: true));
      await tester.pumpAndSettle();
      expect(find.text('A-node'), findsWidgets);
      await tester.runAsync(() async {
        container.read(currentProfileIdProvider.notifier).value =
            profiles.last.id;
        container.read(needSetupProvider);
        expect(controller.lastChange, isNotNull);
        await controller.lastChange!.timeout(const Duration(seconds: 3));
      });
      await tester.pumpAndSettle();
      expect(core.node, 'B-node');
      expect(find.text('B-node'), findsWidgets);
      expect(find.text('A-node'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );
}
