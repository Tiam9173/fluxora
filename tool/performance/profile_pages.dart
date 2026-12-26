// Standalone Profile fixtures. This file is never imported by the application.
// The test seams below are intentionally reused by this isolated executable.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/config.dart';
import 'package:fluxora/views/dashboard/dashboard.dart';
import 'package:fluxora/views/dashboard/widgets/connection_details.dart';
import 'package:fluxora/views/network_environment/network_environment_page.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';
import 'package:fluxora/views/proxies/proxies.dart';
import 'package:fluxora/views/tools.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'node_fixture.dart';

const profilePageNames = [
  'home',
  'proxies',
  'config',
  'more',
  'connection',
  'nodes',
  'traffic',
  'network',
];

const _profile = Profile(
  id: 'isolated-performance',
  label: 'Synthetic performance fixture',
  autoUpdate: false,
  autoUpdateDuration: Duration.zero,
  currentGroupName: 'Group-0',
  useScriptOverride: false,
);
const _dashboardWidgets = [
  DashboardWidget.startButton,
  DashboardWidget.networkSpeed,
  DashboardWidget.outboundMode,
  DashboardWidget.trafficUsage,
  DashboardWidget.connectionsCount,
];
final _connectionActions = ValueNotifier<int>(0);
late NetworkEnvironmentHistory _environment;
late NodeQualityHistory _quality;
late _TrafficFixture _traffic;
late TrafficReminderStore _reminders;
late WidgetRef _ref;
_ProfileController? _controller;
bool _prepared = false;
final profileFixtureSetupMetrics = <String, int>{};
var _profileEventSequence = 0;

/// Diagnostic ablation only. Eager data setup excludes synthetic JSON generation
/// from the production widget's first-open measurement.
void prepareTrafficFixtureData() {
  final watch = Stopwatch()..start();
  final ledger = _traffic.ledger;
  profileFixtureSetupMetrics['traffic_seed_and_decode_us'] =
      watch.elapsedMicroseconds;
  profileFixtureSetupMetrics['traffic_app_count'] = ledger.apps.length;
}

AppController get profileController =>
    _controller ?? (throw StateError('Profile context has not been bound.'));
WidgetRef get profileRef {
  if (_controller == null) {
    throw StateError('Profile context has not been bound.');
  }
  return _ref;
}

/// Resolves every persistent collaborator before mounting production widgets.
///
/// The application, native plugins and controller initialization are omitted.
/// The local Core is replaced with a read-only in-memory collaborator before a
/// production widget can read it. Its real transport is never initialized.
Future<void> prepareProfileFixture(Directory output) async {
  if (_prepared) throw StateError('The fixture can only be prepared once.');
  if (!p.isAbsolute(output.path)) {
    throw ArgumentError('The fixture requires an absolute output directory.');
  }
  if (Platform.environment['FLUTTER_TEST'] != 'true') {
    throw StateError('The isolated fixture safety marker is required.');
  }
  final repository = Platform.environment['FLUXORA_PERF_REPOSITORY'];
  if (repository == null || repository.isEmpty) {
    throw StateError('The isolated repository boundary is required.');
  }
  final outputPath = p.normalize(output.absolute.path);
  final repositoryPath = p.normalize(p.absolute(repository));
  if (p.equals(repositoryPath, outputPath) ||
      p.isWithin(repositoryPath, outputPath)) {
    throw StateError('The fixture output must remain outside the repository.');
  }
  // AppPath deliberately uses this same per-process directory when
  // FLUTTER_TEST is set by the isolated VM-service driver.
  final root = Directory(p.join(outputPath, 'fixture'));
  final support = Directory(
    p.join(Directory.systemTemp.path, 'fluxora_test_data_$pid'),
  );
  if (!p.isWithin(outputPath, p.normalize(support.absolute.path))) {
    throw StateError('The test data directory must remain in the output path.');
  }
  final temporary = Directory(p.join(root.path, 'temporary'));
  final downloads = Directory(p.join(root.path, 'downloads'));
  for (final directory in [support, temporary, downloads]) {
    await directory.create(recursive: true);
  }

  // Both seams are set before reading any lazy application singleton.
  SharedPreferences.setMockInitialValues({});
  ClashService.skipTransportForTest = true;
  PathProviderPlatform.instance = _ProfilePaths(
    support.path,
    temporary.path,
    downloads.path,
  );
  final originalPlatform = System.platformOverride;
  try {
    // AppPath's Windows portable/APPDATA resolution and Android's native Core
    // selection must not run in this isolated executable.
    System.platformOverride = 'linux';
    clashCore.clashInterface = _ReadOnlyProfileCore();
    await Future.wait([
      appPath.dataDir.future,
      appPath.tempDir.future,
      appPath.downloadDir.future,
    ]);
  } finally {
    System.platformOverride = originalPlatform;
  }
  final resolved = await appPath.dataDir.future;
  if (p.normalize(resolved.absolute.path) !=
      p.normalize(support.absolute.path)) {
    throw StateError(
      'Application storage was initialized outside the fixture.',
    );
  }
  await preferences.sharedPreferencesCompleter.future;

  final count =
      int.tryParse(Platform.environment['FLUXORA_PERF_NODE_COUNT'] ?? '') ??
      const int.fromEnvironment('FLUXORA_PERF_NODE_COUNT', defaultValue: 1000);
  if (![100, 1000, 5000].contains(count)) {
    throw ArgumentError('FLUXORA_PERF_NODE_COUNT must be 100, 1000 or 5000.');
  }
  final fixture = NodeScaleFixture(count);
  final proxies = [
    for (final node in fixture.nodes)
      Proxy(name: node['name'] as String, type: node['type'] as String),
  ];
  final groups = [
    for (var i = 0; i < 4; i++)
      Group(
        name: 'Group-$i',
        type: GroupType.Selector,
        all: proxies,
        now: proxies.first.name,
      ),
  ];
  globalState.config = const Config(
    themeProps: ThemeProps(),
    profiles: [_profile],
    currentProfileId: _profileId,
    networkProps: NetworkProps(systemProxy: false),
    proxiesStyle: ProxiesStyle(type: ProxiesType.tab),
    appSetting: AppSettingProps(
      locale: 'en',
      autoRun: false,
      dashboardWidgets: _dashboardWidgets,
      mobileDashboardWidgets: _dashboardWidgets,
      desktopDashboardWidgets: _dashboardWidgets,
    ),
  );
  globalState.appState = AppState(
    isInit: true,
    viewSize: const Size(1280, 800),
    brightness: Brightness.light,
    groups: groups,
    requests: FixedList(20),
    logs: FixedList(20),
    traffics: FixedList(
      30,
      list: [
        for (var i = 0; i < 30; i++) Traffic(up: i * 4000, down: i * 24000),
      ],
    ),
    version: 1,
    totalTraffic: Traffic(up: 2600000, down: 18200000),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.packageInfo = PackageInfo(
    appName: 'Fluxora isolated performance fixture',
    packageName: 'invalid.example.fluxora.performance',
    version: '0.0.0',
    buildNumber: '0',
  );
  ProfileNodesView.proxiesOverrideForTest = fixture.nodes;
  ProfileNodesView.delaysOverrideForTest = {
    for (var i = 0; i < count; i++)
      proxies[i].name: i % 17 == 0 ? -1 : i % 400 + 1,
  };
  ProfileNodesView.runtimeConfigOverrideForTest = fixture.config;
  _environment = NetworkEnvironmentHistory();
  _environment.observeAccess([NetworkAccess.wifi]);
  _environment.observe(EnvironmentField.service, EnvironmentValue.stopped);
  _environment.observeAccess([NetworkAccess.ethernet]);
  _environment.observe(
    EnvironmentField.ipv6,
    EnvironmentValue.unknown,
    source: EnvironmentSource.detection,
  );
  _environment.observe(EnvironmentField.privateDns, EnvironmentValue.unknown);
  _environment.observe(EnvironmentField.lifecycle, EnvironmentValue.foreground);
  _quality = NodeQualityHistory(
    filePathOverride: p.join(support.path, 'node-quality.json'),
    environmentHistory: _environment,
  );
  _traffic = _TrafficFixture();
  _reminders = TrafficReminderStore(
    loadPreferences: SharedPreferences.getInstance,
  );
  _prepared = true;
}

/// Updates one synthetic visible node without starting a probe or Core call.
Delay updateOneProfileNodeDelay(int value) {
  final group = profileRef.read(groupsProvider).firstOrNull;
  final node = group?.all.firstOrNull;
  if (node == null) throw StateError('The synthetic profile has no nodes.');
  final url = profileRef.read(
    getRealTestUrlProvider('https://benchmark.invalid/generate_204'),
  );
  final delay = Delay(url: url, name: node.name, value: value);
  profileRef.read(delayDataSourceProvider.notifier).setDelay(delay);
  return delay;
}

/// Emits bounded in-memory fixture updates. It never calls Core or a network
/// collaborator and retains only the production FixedList capacities.
void pushProfileEvent() {
  final sequence = ++_profileEventSequence;
  final state = globalState.appState;
  final logs = state.logs.copyWith()
    ..add(Log.app('Synthetic profile event $sequence'));
  final requests = state.requests.copyWith()
    ..add(
      TrackerInfo(
        id: 'synthetic-$sequence',
        start: DateTime.fromMillisecondsSinceEpoch(
          1700000000000 + sequence,
          isUtc: true,
        ),
        metadata: const Metadata(),
        chains: const ['Group-0', 'Synthetic node'],
        rule: 'MATCH',
        rulePayload: 'Synthetic fixture',
      ),
    );
  globalState.appState = state.copyWith(
    logs: logs,
    requests: requests,
    version: state.version + 1,
  );
}

const _profileId = 'isolated-performance';

/// Binds the single controller to the long-lived fixture root, never a page.
void bindProfileContext(BuildContext context, WidgetRef ref) {
  if (!_prepared) throw StateError('Prepare the fixture before mounting it.');
  _ref = ref;
  final size = MediaQuery.sizeOf(context);
  final brightness = Theme.of(context).brightness;
  if (_controller == null) {
    // Providers are lazy and will take these initial dimensions on first read.
    globalState.appState = globalState.appState.copyWith(
      viewSize: size,
      brightness: brightness,
    );
    _controller = _ProfileController(context, ref);
    globalState.appController = _controller!;
  } else {
    _controller!.rebindContext(context);
  }
  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
  globalState.theme = CommonTheme.of(context, scale);
  globalState.measure = Measure.of(context, scale);
}

/// Production page rendering with fixture-owned data and disabled input.
///
/// Programmatic scrolling still uses the real ScrollPositions. Pointer and
/// keyboard activation are blocked so a human cannot launch host settings,
/// external URLs, service actions or a native permission flow in this runner.
Widget buildProfilePage(String name) {
  final page = switch (name) {
    'home' => const DashboardView(),
    'proxies' => const ProxiesView(),
    'config' => const ConfigView(),
    'more' => const ToolsView(),
    'connection' => ConnectionDetails(
      type: SheetType.page,
      actionUpdates: _connectionActions,
      presentation: (_) => (
        kind: FluxoraStatusKind.disconnected,
        label: 'Synthetic fixture · service stopped',
        value: '',
      ),
      operationError: () => null,
      onRestart: _rejectAction,
    ),
    'nodes' => ProfileNodesView(profile: _profile, qualityHistory: _quality),
    'traffic' => TrafficInsightsView(
      repository: _traffic,
      reminderStore: _reminders,
      now: () => _traffic.now,
    ),
    'network' => NetworkEnvironmentPage(
      history: _environment,
      save: (_, _) async => throw StateError('Fixture export is disabled.'),
    ),
    _ => throw ArgumentError.value(name, 'name', 'Unknown profile page'),
  };
  return ExcludeFocus(child: AbsorbPointer(child: page));
}

Never _rejectAction() => throw StateError('Fixture operations are read-only.');

class _ProfilePaths extends PathProviderPlatform {
  _ProfilePaths(this.support, this.temporary, this.downloads);
  final String support;
  final String temporary;
  final String downloads;
  @override
  Future<String?> getApplicationSupportPath() async => support;
  @override
  Future<String?> getTemporaryPath() async => temporary;
  @override
  Future<String?> getDownloadsPath() async => downloads;
  @override
  Future<String?> getApplicationDocumentsPath() async => support;
  @override
  Future<String?> getLibraryPath() async => support;
}

class _ProfileController extends AppController {
  _ProfileController(super.context, super.ref);
  @override
  void backBlock() {}
  @override
  void unBackBlock() {}
  @override
  void toPage(PageLabel pageLabel) => _rejectAction();
  @override
  void savePreferencesDebounce() {}
  @override
  Future<void> savePreferences() async {}
  @override
  void updateGroupsDebounce() {}
  @override
  void refreshConnectionCheck({bool immediate = false}) => _rejectAction();
  @override
  Future<void> refreshDashboardDelay({bool manual = false}) async =>
      _rejectAction();
}

/// The real Core transport cannot be reached through this instance. New reads
/// must be deliberately added; every other command fails instead of succeeding
/// with a fabricated acknowledgment.
class _ReadOnlyProfileCore extends ClashHandlerInterface {
  @override
  bool get hasLiveProcess => false;
  @override
  Future<bool> get isInit async => false;
  @override
  Future<bool> preload() async => false;
  @override
  Future<Map> getProxies() async => const {'proxies': {}};
  @override
  String getExternalProviders() => '{}';
  @override
  String getConnections() => '{"connections":[]}';
  @override
  Object? getConnectionCount() => 0;
  @override
  String getTraffic() => '{"up":0,"down":0}';
  @override
  String getTotalTraffic() => '{"up":0,"down":0}';
  @override
  String getMemory() => '0';
  @override
  String getCoreStatus() => '{}';
  @override
  String getLogs() => '[]';
  @override
  FutureOr<void> sendMessage(String message) => _rejectAction();
  @override
  FutureOr<void> reStart() => _rejectAction();
  @override
  FutureOr<bool> destroy() => _rejectAction();
}

class _TrafficFixture implements TrafficRepository {
  final now = DateTime.now();
  TrafficLedger? _ledger;
  TrafficLedger get ledger {
    if (_ledger case final ledger?) return ledger;
    final start = developer.Timeline.now;
    final json = _makeLedger(now);
    final generated = developer.Timeline.now;
    final ledger = TrafficLedger.fromJson(json);
    final decoded = developer.Timeline.now;
    profileFixtureSetupMetrics.addAll({
      'traffic_seed_start_timeline_us': start,
      'traffic_seed_end_timeline_us': decoded,
      'traffic_generate_us': generated - start,
      'traffic_decode_us': decoded - generated,
    });
    return _ledger = ledger;
  }

  @override
  Future<TrafficSnapshot> read() async =>
      TrafficSnapshot(ledger: ledger, online: false);
  @override
  Future<TrafficSnapshot> change(
    String action, {
    bool? enabled,
    String? key,
  }) async => _rejectAction();
}

// Core MaxApps is 256. Larger node fixtures exercise a separate client workload.
Map<String, dynamic> _makeLedger(DateTime now) {
  final start = DateTime(now.year, now.month, now.day - 35, 12);
  final days = <String, dynamic>{};
  final hours = <String, dynamic>{};
  final months = <String, dynamic>{};
  var totalUp = 0;
  var totalDown = 0;
  Map<String, int> bytes(int up, int down) => {'up': up, 'down': down};
  Map<String, dynamic> bucket(int up, int down, DateTime at) => {
    ...bytes(up, down),
    'first': at.toIso8601String(),
    'last': at.add(const Duration(seconds: 5)).toIso8601String(),
    'partial': true,
  };
  for (var i = 0; i < 36; i++) {
    final at = DateTime(start.year, start.month, start.day + i, 12);
    final up = (i + 1) * 320000;
    final down = (i % 7 + 1) * 1800000;
    totalUp += up;
    totalDown += down;
    final day = trafficDayKey(at);
    days[day] = bucket(up, down, at);
    hours['${day}T12'] = bucket(up, down, at);
    final month = day.substring(0, 7);
    final previous = months[month] as Map<String, dynamic>?;
    months[month] = bucket(
      (previous?['up'] as int? ?? 0) + up,
      (previous?['down'] as int? ?? 0) + down,
      at,
    );
  }
  Map<String, dynamic> history(int divisor) => {
    'total': bytes(totalUp ~/ divisor, totalDown ~/ divisor),
    'unassigned': bytes(0, 0),
    'partial': true,
    'days': days.map(
      (key, value) => MapEntry(key, {
        ...value as Map,
        'up': (value['up'] as int) ~/ divisor,
        'down': (value['down'] as int) ~/ divisor,
      }),
    ),
    'hours': divisor == 1 ? hours : {},
    'months': months.map(
      (key, value) => MapEntry(key, {
        ...value as Map,
        'up': (value['up'] as int) ~/ divisor,
        'down': (value['down'] as int) ~/ divisor,
      }),
    ),
  };
  return {
    'version': 1,
    'enabled': true,
    'since': start.toIso8601String(),
    'updated': now.toIso8601String(),
    'sessionSince': now.subtract(const Duration(hours: 1)).toIso8601String(),
    'appsSince': start.toIso8601String(),
    'appsEnabled': true,
    'appsPartial': true,
    'session': bytes(2600000, 18200000),
    'global': history(1),
    'sessionPoints': [
      for (var i = 0; i < 24; i++)
        {
          'at': now.subtract(Duration(seconds: (24 - i) * 5)).toIso8601String(),
          ...bytes((i % 5 + 1) * 18000, (i % 7 + 1) * 28000),
        },
    ],
    'apps': {
      for (var i = 0; i < 256; i++)
        (i == 255 ? 'unknown' : 'synthetic-$i'): {
          'key': i == 255 ? 'unknown' : 'synthetic-$i',
          'name': i == 255 ? 'unknown' : 'Synthetic application $i',
          'status': i == 255 ? 'unattributed' : 'process',
          'since': start.toIso8601String(),
          'history': history(256),
          'session': bytes(2600000 ~/ 256, 18200000 ~/ 256),
        },
    },
  };
}
