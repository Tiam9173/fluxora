import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/manual_profile_fixture.dart';
import '../../support/render_capture.dart';

class _RejectingCore extends Fake implements ClashHandlerInterface {
  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async =>
      'Synthetic config rejected';
}

class _ProviderCore extends Fake implements ClashHandlerInterface {
  bool fail = false;
  int reads = 0;
  final delays = <Completer<String>>[];
  final delayRequests = <({String url, String proxyName})>[];
  Map<dynamic, dynamic> runtimeProxies = {};
  Completer<Map>? runtimeProxySnapshot;
  int runtimeProxyReads = 0;
  String externalProvidersJson = '[]';

  @override
  Future<String> asyncTestDelay(String url, String proxyName) {
    delayRequests.add((url: url, proxyName: proxyName));
    final pending = Completer<String>();
    delays.add(pending);
    return pending.future;
  }

  @override
  Future<Map> getProxies() {
    runtimeProxyReads++;
    return runtimeProxySnapshot?.future ?? Future.value(runtimeProxies);
  }

  @override
  FutureOr<String> getExternalProviders() async => externalProvidersJson;

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.readProviderNodes);
    reads++;
    if (fail) throw StateError('Provider node read timed out');
    return Result.success([
          {
            'name': 'Provider node',
            'type': 'trojan',
            'server': 'provider.example.invalid',
            'port': 443,
            'password': 'synthetic-secret',
          },
        ])
        as T;
  }
}

class _VisualBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _MemoryNodeQualityHistory extends NodeQualityHistory {
  final records = <({DelayHistoryKey? key, Delay result})>[];

  @override
  Future<void> record(
    DelayHistoryKey? key,
    Delay result, {
    DateTime? now,
    NetworkContext network = NetworkContext.unknown,
    EnvironmentTicket? environment,
  }) async {
    records.add((key: key, result: result));
  }
}

void main() {
  _VisualBinding();
  const output = String.fromEnvironment('NODE_AUDIT_OUTPUT');
  late ManualProfileFixture fixture;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await NodeOverrideStore.instance.ensureLoaded();
    await AppLocalizations.load(const Locale('zh', 'CN'));
    if (output.isNotEmpty) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      await (FontLoader(
            'monospace',
          )..addFont(rootBundle.load('assets/fonts/JetBrainsMono-Regular.ttf')))
          .load();
    }
  });
  setUp(() async {
    fixture = ManualProfileFixture('node-view-audit');
    await fixture.init();
    await fixture.seed(1);
  });
  tearDown(() async {
    ProfileNodesView.proxiesOverrideForTest = null;
    ProfileNodesView.runtimeConfigOverrideForTest = null;
    ProfileNodesView.parseImportOverrideForTest = null;
    ProfileNodesView.testUrlGroupIndexBuiltForTest = null;
    System.platformOverride = null;
    await fixture.dispose();
  });

  Future<AppController?> open(
    WidgetTester tester, {
    String platform = 'android',
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double scale = 1,
    TextDirection? textDirection,
    int count = 3,
    bool realSource = false,
    bool bindController = false,
    NodeQualityHistory? qualityHistory,
    String url = '',
    Profile? profile,
  }) async {
    AppController? testController;
    System.platformOverride = platform;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    ProfileNodesView.proxiesOverrideForTest = realSource
        ? null
        : [
            for (var i = 0; i < count; i++)
              {
                'name': '节点 $i · 旅行与办公的长名称',
                'type': 'trojan',
                'server': 'node-$i.example.invalid',
                'port': 443,
              },
          ];
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            if (bindController) {
              testController ??= AppController(context, ref);
              globalState.appController = testController!;
            }
            return MaterialApp(
              navigatorKey: globalState.navigatorKey,
              locale: const Locale('zh', 'CN'),
              supportedLocales: const [Locale('zh', 'CN')],
              localizationsDelegates: const [
                AppLocalizationDelegate(),
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: fluxoraMaterialTheme(
                ThemeData(
                  fontFamily: 'HarmonyOS_Sans',
                  colorScheme: ref.read(genColorSchemeProvider(brightness)),
                ),
                FluxoraSurfaceStyle.hybrid,
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: textDirection == null
                    ? RepaintBoundary(
                        key: const ValueKey('node-audit'),
                        child: child!,
                      )
                    : Directionality(
                        textDirection: textDirection,
                        child: RepaintBoundary(
                          key: const ValueKey('node-audit'),
                          child: child!,
                        ),
                      ),
              ),
              home: ProfileNodesView(
                profile: (profile ?? fixture.profile).copyWith(url: url),
                qualityHistory: qualityHistory,
              ),
            );
          },
        ),
      ),
    );
    if (realSource) {
      await tester.runAsync(() async {
        for (var i = 0; i < 200; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
          if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
        }
        fail('Node loading did not finish');
      });
    }
    await tester.pumpAndSettle();
    return testController;
  }

  Future<void> startBatchTest(WidgetTester tester) async {
    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pumpAndSettle();
  }

  Future<void> finishRuntimeProxySnapshot(
    WidgetTester tester,
    _ProviderCore core,
  ) async {
    final snapshot = core.runtimeProxySnapshot;
    if (snapshot != null && !snapshot.isCompleted) {
      snapshot.complete(core.runtimeProxies);
    }
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    for (var index = 0; index < core.delays.length; index++) {
      if (core.delays[index].isCompleted) continue;
      final request = core.delayRequests[index];
      core.delays[index].complete(
        jsonEncode({
          'name': request.proxyName,
          'url': request.url,
          'value': 15,
        }),
      );
    }
    await tester.pumpAndSettle();
  }

  void enableTestScript(String profileId) {
    globalState.config = globalState.config.copyWith(
      currentProfileId: profileId,
      scriptProps: const ScriptProps(
        currentId: 'active-script',
        scripts: [
          Script(
            id: 'active-script',
            label: 'Active script',
            content: 'function main(config) { return config; }',
          ),
        ],
      ),
    );
  }

  Future<void> seedProviders({bool mixed = true}) async {
    await fixture.configFile.writeAsString(
      jsonEncode({
        if (mixed)
          'proxies': [
            {
              'name': 'Manual node',
              'type': 'socks5',
              'server': 'localhost',
              'port': 1080,
            },
          ],
        'proxy-providers': {
          'Subscription': {
            'type': 'http',
            'url': 'https://fixture.invalid/sub',
          },
        },
        'proxy-groups': [
          {
            'name': 'Select',
            'type': 'select',
            'use': ['Subscription'],
          },
        ],
        'rules': ['MATCH,Select'],
      }),
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets('real provider list and source details ${brightness.name}', (
      tester,
    ) async {
      await tester.runAsync(() => seedProviders());
      final core = _ProviderCore();
      clashCore.clashInterface = core;
      await open(tester, realSource: true, brightness: brightness);
      expect(find.text('Provider node'), findsOneWidget);
      expect(find.text('Manual node'), findsOneWidget);
      expect(find.text('Subscription'), findsOneWidget);
      expect(find.byTooltip(appLocalizations.deleteNode), findsOneWidget);
      expect(
        find.byTooltip(appLocalizations.nodeProviderReadOnly),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/provider-nodes-${brightness.name}.png',
        );
      }
      await tester.longPress(find.text('Provider node'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('provider.example.invalid'), findsOneWidget);
      expect(find.text('synthetic-secret'), findsNothing);
      expect(find.text(appLocalizations.nodeDetailEdit), findsNothing);
      expect(core.reads, 1, reason: 'Details reuse this source snapshot');
      await tester.tap(find.text(appLocalizations.nodeDetailClose));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('removed proxy types retain the manual delete action', (
    tester,
  ) async {
    final nodes = [
      {'name': 'old-tor', 'type': 'tor'},
      {'name': 'old-psiphon', 'type': 'psiphon'},
      {'name': 'old-aether', 'type': 'aether-wg'},
    ];
    await tester.runAsync(() async {
      await fixture.storeFile.writeAsString(jsonEncode(nodes));
      await fixture.configFile.writeAsString(
        jsonEncode({
          'proxies': nodes,
          'proxy-groups': [
            {
              'name': 'Select',
              'type': 'select',
              'proxies': ['DIRECT', ...nodes.map((node) => node['name'])],
            },
          ],
          'rules': ['MATCH,Select'],
        }),
      );
    });
    fixture.core.rejectRemovedProxyTypes = true;
    await open(tester, realSource: true);
    expect(find.text('old-tor'), findsOneWidget);
    expect(find.text('old-psiphon'), findsOneWidget);
    expect(find.text('old-aether'), findsOneWidget);
    expect(find.byTooltip(appLocalizations.deleteNode), findsNWidgets(3));
    expect(find.text(appLocalizations.meshUnsupported), findsNWidgets(3));
    expect(find.byType(FluxoraLatencyBadge), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'deleting a retired store entry leaves a same-name live node intact',
    (tester) async {
      final original = await tester.runAsync(() async {
        await fixture.storeFile.writeAsString(
          jsonEncode([
            {'name': 'node-0', 'type': 'aether-wg', 'fluxora-id': 'fixture'},
          ]),
        );
        return fixture.configFile.readAsString();
      });
      await open(tester, realSource: true);
      expect(find.text('node-0'), findsNWidgets(2));
      expect(find.byType(FluxoraLatencyBadge), findsOneWidget);
      expect(find.text(appLocalizations.meshUnsupported), findsOneWidget);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/retired-store-entry.png',
        );
      }
      await tester.tap(find.byTooltip(appLocalizations.deleteNode).last);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(appLocalizations.confirm));
        for (var i = 0; i < 200; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
          if (find.text('node-0').evaluate().length == 1) break;
        }
        expect(await fixture.configFile.readAsString(), original);
        expect(await fixture.readStore(), isEmpty);
      });
      await tester.pumpAndSettle();
      expect(find.text('node-0'), findsOneWidget);
      expect(find.byType(FluxoraLatencyBadge), findsOneWidget);
      expect(find.text('AETHER-WG'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed provider read is retryable instead of an empty node page',
    (tester) async {
      await tester.runAsync(() => seedProviders(mixed: false));
      final core = _ProviderCore()..fail = true;
      clashCore.clashInterface = core;
      await open(tester, realSource: true);
      expect(find.text(appLocalizations.noNodesInGroup), findsNothing);
      expect(find.text(appLocalizations.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/provider-read-error.png',
        );
      }
      core.fail = false;
      await tester.runAsync(() async {
        await tester.tap(find.text(appLocalizations.retry));
        for (
          var i = 0;
          i < 200 && find.text('Provider node').evaluate().isEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('Provider node'), findsOneWidget);
      expect(find.text(appLocalizations.retry), findsNothing);
      expect(core.reads, 2);
      expect(tester.takeException(), isNull);
      core.fail = true;
      await tester.runAsync(() async {
        await tester.tap(find.byTooltip(appLocalizations.refresh));
        for (var i = 0; i < 200; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
          if (find.text(appLocalizations.retry).evaluate().isNotEmpty) break;
        }
      });
      expect(find.text('Provider node'), findsNothing);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton &&
                    widget.tooltip == appLocalizations.nodeExport,
              ),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('manual TLS nodes validate certificates by default', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text(appLocalizations.manualAddNode));
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(
      SwitchListTile,
      appLocalizations.skipCertVerify,
    );
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pumpAndSettle();
  });

  testWidgets('manual Naive nodes expose and save the SNI field', (
    tester,
  ) async {
    await open(tester, textDirection: TextDirection.rtl);
    await tester.tap(find.text(appLocalizations.manualAddNode));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<ManualProtocol>));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(ManualProtocol.naive.displayName),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(ManualProtocol.naive.displayName).last);
    await tester.pumpAndSettle();

    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    await tester.enterText(
      field(appLocalizations.nodeNameLabel),
      'Naive probe',
    );
    await tester.enterText(
      field(appLocalizations.serverAddressLabel),
      'naive.example.invalid',
    );
    await tester.enterText(field(appLocalizations.portLabel), '443');
    await tester.enterText(
      field(appLocalizations.usernameOptional),
      'synthetic-user',
    );
    await tester.enterText(
      field(appLocalizations.passwordAuth),
      'synthetic-password',
    );

    final sniField = field(appLocalizations.sniLabel);
    expect(sniField, findsOneWidget);
    await tester.scrollUntilVisible(
      sniField,
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(sniField, 'front.example.invalid');
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.saveNode));
      for (var i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 20));
        if (find.byType(Dialog).evaluate().isEmpty) return;
      }
      fail('Naive node save did not finish');
    });
    await tester.pumpAndSettle();

    final nodes = await tester.runAsync(
      () => ManualProxyHelper.getProfileNodes(fixture.profile),
    );
    final saved = nodes!
        .singleWhere((node) => node.name == 'Naive probe')
        .config;
    expect(saved['type'], 'naive');
    expect(saved['username'], 'synthetic-user');
    expect(saved['password'], 'synthetic-password');
    expect(saved['sni'], 'front.example.invalid');
  });

  testWidgets('invalid custom node YAML is rejected without adding DIRECT', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text(appLocalizations.manualAddNode));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<ManualProtocol>));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(appLocalizations.custom),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(appLocalizations.custom).last);
    await tester.pumpAndSettle();

    final configField = find.byType(TextField).last;
    for (final invalid in [
      '',
      'type: [broken',
      'type: vless\nserver: 192.0.2.1\nport: 443',
    ]) {
      await tester.enterText(configField, invalid);
      await tester.tap(find.text(appLocalizations.saveNode));
      await tester.pump();
      expect(find.text(appLocalizations.formatError), findsOneWidget);
      expect(find.text(appLocalizations.saveNode), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('refresh discards pending delay state and late results', (
    tester,
  ) async {
    await tester.runAsync(() => seedProviders(mixed: false));
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    await open(tester, realSource: true);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
    );
    final badge = find.byType(FluxoraLatencyBadge);
    await tester.tap(badge);
    await tester.pump();
    expect(core.delays, hasLength(1));
    expect(tester.widget<FluxoraLatencyBadge>(badge).delay, 0);
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip(appLocalizations.refresh));
      for (var i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (badge.evaluate().isNotEmpty) break;
      }
    });
    expect(core.reads, 2);
    expect(tester.widget<FluxoraLatencyBadge>(badge).delay, isNull);
    await tester.tap(badge);
    await tester.pump();
    expect(core.delays, hasLength(2));
    core.delays.last.complete(
      jsonEncode({'name': 'Provider node', 'url': defaultTestUrl, 'value': 12}),
    );
    await tester.pump();
    core.delays.first.complete(
      jsonEncode({
        'name': 'Provider node',
        'url': defaultTestUrl,
        'value': 999,
      }),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FluxoraLatencyBadge>(badge).delay, 12);
    expect(tester.takeException(), isNull);
  });

  testWidgets('batch delay works for a subscription in the active aggregate', (
    tester,
  ) async {
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    await open(tester, count: 1);
    globalState.config = globalState.config.copyWith(
      currentProfileId: 'active-aggregate-profile',
      currentAggregateId: 'active-aggregate',
      aggregates: [
        AggregateProfile(
          id: 'active-aggregate',
          name: 'Active aggregate',
          profileId: 'active-aggregate-profile',
          memberIds: [fixture.profile.id],
        ),
      ],
    );

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();

    expect(
      core.delays,
      hasLength(1),
      reason: 'the selected aggregate includes this subscription',
    );
    core.delays.single.complete(
      jsonEncode({
        'name': '节点 0 · 旅行与办公的长名称',
        'url': defaultTestUrl,
        'value': 25,
      }),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      25,
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> cleanupMenu(WidgetTester tester, String action) async {
    // Only the persisted, disabled Mesh binding refers to F at cold start.
    await tester.runAsync(() async {
      final file = File(await meshManager.filePath);
      if (await file.exists()) return;
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'version': 1,
          'nodes': [
            {
              'id': '00000000-0000-4000-8000-000000000001',
              'type': 'tailscale',
              'displayName': 'Offline',
              'bindings': [
                {
                  'profileId': fixture.profile.id,
                  'groups': ['Select'],
                  'front': 'F',
                },
              ],
            },
          ],
        }),
      );
    });
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(action));
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      for (var i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (find.byType(GlassAlertDialog).evaluate().isNotEmpty ||
            find.byType(SnackBar).evaluate().isNotEmpty) {
          break;
        }
      }
      expect(
        meshManager.nodes,
        isEmpty,
        reason: 'Preview must not initialize Mesh',
      );
    });
    await tester.pumpAndSettle();
  }

  testWidgets(
    'cleanup previews kept, removed and protected names before cancel',
    (tester) async {
      final source = jsonEncode({
        'proxies': [
          for (final name in ['A', 'B', 'C', 'D', 'E', 'F'])
            {
              'name': name,
              'server': 'same.invalid',
              'type': 'socks5',
              'port': 1080,
              'password': name == 'E' ? 'synthetic-only-2' : 'synthetic-only',
            },
        ],
        'proxy-groups': [
          {
            'name': 'Select',
            'type': 'select',
            'proxies': ['C'],
          },
        ],
        'rules': ['MATCH,Select'],
      });
      final store = await tester.runAsync(() async {
        await fixture.configFile.writeAsString(source);
        return fixture.storeFile.readAsString();
      });
      await open(
        tester,
        realSource: true,
        url: 'https://example.invalid/profile',
        size: const Size(320, 700),
        scale: 1.3,
      );
      globalState.config = globalState.config.copyWith(
        profiles: [
          fixture.profile.copyWith(selectedMap: {'Saved': 'D'}),
        ],
      );
      final l = appLocalizations;
      await cleanupMenu(tester, l.nodeDeleteDuplicates);
      expect(find.text(l.nodeCleanupIdentical), findsOneWidget);
      expect(find.text(l.nodeCleanupRenewal), findsOneWidget);
      expect(find.text('${l.nodeCleanupKeep} · A'), findsOneWidget);
      expect(find.text('${l.delete} · B'), findsOneWidget);
      for (final name in ['C', 'D', 'F']) {
        expect(find.text('${l.nodeCleanupProtected} · $name'), findsOneWidget);
      }
      expect(find.text('${l.nodeCleanupDifferent} · E'), findsOneWidget);
      expect(find.textContaining('synthetic-only'), findsNothing);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/nodes-cleanup.png',
        );
      }
      await tester.tap(find.text(l.cancel));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        expect(await fixture.configFile.readAsString() == source, isTrue);
        expect(await fixture.storeFile.readAsString() == store, isTrue);
      });
      expect(fixture.core.validations, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cleanup requires two consecutive matching failures and resets on success',
    (tester) async {
      final core = _ProviderCore();
      clashCore.clashInterface = core;
      await open(
        tester,
        count: 1,
        platform: 'windows',
        size: const Size(1060, 780),
        brightness: Brightness.dark,
      );
      globalState.config = globalState.config.copyWith(
        currentProfileId: fixture.profile.id,
        profiles: [fixture.profile],
      );
      final l = appLocalizations;
      Future<void> measure(int value) async {
        await tester.tap(find.byTooltip(l.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.nodeTestAll));
        await tester.pump();
        final request = core.delayRequests.last;
        core.delays.last.complete(
          jsonEncode({
            'name': request.proxyName,
            'url': request.url,
            'value': value,
          }),
        );
        await tester.pumpAndSettle();
      }

      await measure(-1);
      await cleanupMenu(tester, l.nodeCleanUnavailable);
      expect(find.byType(GlassAlertDialog), findsNothing);
      await measure(29);
      await measure(-1);
      await cleanupMenu(tester, l.nodeCleanUnavailable);
      expect(find.byType(GlassAlertDialog), findsNothing);
      await measure(-1);
      await cleanupMenu(tester, l.nodeCleanUnavailable);
      expect(find.byType(GlassAlertDialog), findsOneWidget);
      expect(find.text('${l.delete} (1)'), findsOneWidget);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/nodes-unavailable.png',
        );
      }
      await tester.tap(find.text(l.cancel));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('node menu uses the compact grouped glass menu', (tester) async {
    await open(tester, count: 1);
    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();

    expect(find.byType(CommonPopupMenu), findsOneWidget);
    expect(find.byType(PopupMenuButton<Object>), findsNothing);
    expect(find.text(appLocalizations.tools), findsOneWidget);
    expect(find.text(appLocalizations.uiDisplayFilters), findsOneWidget);
    expect(find.text(appLocalizations.nodeSortDefault), findsOneWidget);
    expect(tester.takeException(), isNull);
    if (output.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('node-audit')),
        '$output/nodes-actions-menu.png',
      );
    }
  });

  testWidgets(
    'script snapshot is single-flight and cancellable before probes start',
    (tester) async {
      const nodeName = '节点 0 · 旅行与办公的长名称';
      final profile = fixture.profile.copyWith(useScriptOverride: true);
      final core = _ProviderCore()
        ..runtimeProxySnapshot = Completer<Map>()
        ..runtimeProxies = {
          nodeName: {
            'name': nodeName,
            'type': 'trojan',
            'id': 'runtime-proxy-id',
            'provider-name': '',
          },
        };
      clashCore.clashInterface = core;
      await open(tester, count: 1, profile: profile);
      enableTestScript(profile.id);

      await startBatchTest(tester);
      expect(core.runtimeProxyReads, 1);
      expect(core.delayRequests, isEmpty);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.tap(find.byTooltip(appLocalizations.more));
      await tester.pumpAndSettle();
      final cancel = find.text(appLocalizations.nodeTestCancel);
      final cancelWasAvailable = cancel.evaluate().isNotEmpty;
      if (cancelWasAvailable) {
        await tester.tap(cancel);
      } else {
        await tester.tap(find.text(appLocalizations.nodeTestAll));
      }
      await tester.pump();
      await finishRuntimeProxySnapshot(tester, core);

      expect(
        cancelWasAvailable,
        isTrue,
        reason: 'the pending snapshot must already be represented as a batch',
      );
      expect(core.runtimeProxyReads, 1);
      expect(core.delayRequests, isEmpty);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('profile refresh drops a pending script snapshot', (
    tester,
  ) async {
    const nodeName = '节点 0 · 旅行与办公的长名称';
    final profile = fixture.profile.copyWith(useScriptOverride: true);
    final core = _ProviderCore()
      ..runtimeProxySnapshot = Completer<Map>()
      ..runtimeProxies = {
        nodeName: {
          'name': nodeName,
          'type': 'trojan',
          'id': 'runtime-proxy-id',
          'provider-name': '',
        },
      };
    clashCore.clashInterface = core;
    await open(tester, count: 1, profile: profile);
    enableTestScript(profile.id);
    await startBatchTest(tester);
    expect(core.runtimeProxyReads, 1);

    await open(
      tester,
      count: 1,
      profile: profile.copyWith(id: '${profile.id}-replacement'),
    );
    await finishRuntimeProxySnapshot(tester, core);

    expect(core.delayRequests, isEmpty);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposed node page ignores a late script snapshot', (
    tester,
  ) async {
    const nodeName = '节点 0 · 旅行与办公的长名称';
    final profile = fixture.profile.copyWith(useScriptOverride: true);
    final core = _ProviderCore()
      ..runtimeProxySnapshot = Completer<Map>()
      ..runtimeProxies = {
        nodeName: {
          'name': nodeName,
          'type': 'trojan',
          'id': 'runtime-proxy-id',
          'provider-name': '',
        },
      };
    clashCore.clashInterface = core;
    await open(tester, count: 1, profile: profile);
    enableTestScript(profile.id);
    await startBatchTest(tester);
    expect(core.runtimeProxyReads, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await finishRuntimeProxySnapshot(tester, core);

    expect(core.delayRequests, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('batch delay uses the matching policy group test URL', (
    tester,
  ) async {
    const policyTestUrl = 'https://policy.example.test/204';
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    await open(tester, count: 1);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
    );
    final context = tester.element(find.byType(ProfileNodesView));
    final container = ProviderScope.containerOf(context);
    container.read(overrideTestUrlProvider.notifier).value = false;
    container.read(groupsProvider.notifier).value = [
      Group(
        name: 'Policy',
        type: GroupType.Selector,
        testUrl: policyTestUrl,
        all: [const Proxy(name: '节点 0 · 旅行与办公的长名称', type: 'trojan')],
      ),
    ];

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();

    expect(core.delayRequests, hasLength(1));
    expect(core.delayRequests.single.url, policyTestUrl);
    expect(core.delayRequests.single.proxyName, '节点 0 · 旅行与办公的长名称');
    core.delays.single.complete(
      jsonEncode({
        'name': '节点 0 · 旅行与办公的长名称',
        'url': policyTestUrl,
        'value': 18,
      }),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      18,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'batch delay indexes group membership once and refreshes on group change',
    (tester) async {
      const firstUrl = 'https://first.example.test/204';
      const preferredUrl = 'https://preferred.example.test/204';
      const changedUrl = 'https://changed.example.test/204';
      const node0 = '节点 0 · 旅行与办公的长名称';
      const node1 = '节点 1 · 旅行与办公的长名称';
      final core = _ProviderCore();
      clashCore.clashInterface = core;
      final profile = fixture.profile.copyWith(currentGroupName: 'Preferred');
      await open(tester, count: 2, profile: profile);
      globalState.config = globalState.config.copyWith(
        currentProfileId: fixture.profile.id,
        proxiesStyle: globalState.config.proxiesStyle.copyWith(
          concurrencyLimit: 1,
        ),
      );
      final context = tester.element(find.byType(ProfileNodesView));
      final container = ProviderScope.containerOf(context);
      container.read(overrideTestUrlProvider.notifier).value = false;
      container.read(profilesProvider.notifier).setProfile(profile);
      container.read(groupsProvider.notifier).value = [
        Group(
          name: 'First',
          type: GroupType.Selector,
          testUrl: firstUrl,
          all: [
            for (var index = 0; index < 4998; index++)
              Proxy(name: 'synthetic-$index', type: 'trojan'),
            const Proxy(name: node0, type: 'trojan'),
            const Proxy(name: node1, type: 'trojan'),
          ],
        ),
        Group(
          name: 'Preferred',
          type: GroupType.Selector,
          testUrl: preferredUrl,
          all: const [
            Proxy(name: node0, type: 'trojan'),
            Proxy(name: node1, type: 'trojan'),
          ],
        ),
      ];
      final indexedMembershipCounts = <int>[];
      ProfileNodesView.testUrlGroupIndexBuiltForTest =
          indexedMembershipCounts.add;

      await tester.tap(find.byTooltip(appLocalizations.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.nodeTestAll));
      await tester.pump();

      expect(core.delayRequests, hasLength(1));
      expect(core.delayRequests.single.proxyName, node0);
      expect(core.delayRequests.single.url, preferredUrl);
      core.delays.single.complete(
        jsonEncode({'name': node0, 'url': preferredUrl, 'value': 18}),
      );
      await tester.pump();
      expect(core.delayRequests, hasLength(2));
      expect(core.delayRequests.last.proxyName, node1);
      expect(core.delayRequests.last.url, preferredUrl);
      core.delays.last.complete(
        jsonEncode({'name': node1, 'url': preferredUrl, 'value': 21}),
      );
      await tester.pumpAndSettle();
      expect(indexedMembershipCounts, [5002]);

      container.read(groupsProvider.notifier).value = [
        Group(
          name: 'Changed',
          type: GroupType.Selector,
          testUrl: changedUrl,
          all: const [
            Proxy(name: node0, type: 'trojan'),
            Proxy(name: node1, type: 'trojan'),
          ],
        ),
      ];
      await tester.tap(find.byType(FluxoraLatencyBadge).first);
      await tester.pump();
      expect(core.delayRequests, hasLength(3));
      expect(core.delayRequests.last.url, changedUrl);
      expect(indexedMembershipCounts, [5002, 2]);
      core.delays.last.complete(
        jsonEncode({'name': node0, 'url': changedUrl, 'value': 19}),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'test URL group index follows order, members, preferred group and objects',
    (tester) async {
      const firstUrl = 'https://first.example.test/204';
      const secondUrl = 'https://second.example.test/204';
      const changedUrl = 'https://changed.example.test/204';
      const node0 = '节点 0 · 旅行与办公的长名称';
      const node1 = '节点 1 · 旅行与办公的长名称';
      final profile = fixture.profile.copyWith(currentGroupName: 'Missing');
      final firstGroup = Group(
        name: 'First',
        type: GroupType.Selector,
        testUrl: firstUrl,
        all: const [
          Proxy(name: node0, type: 'trojan'),
          Proxy(name: node1, type: 'trojan'),
        ],
      );
      final secondGroup = Group(
        name: 'Second',
        type: GroupType.Selector,
        testUrl: secondUrl,
        all: const [
          Proxy(name: node0, type: 'trojan'),
          Proxy(name: node1, type: 'trojan'),
        ],
      );
      final core = _ProviderCore();
      clashCore.clashInterface = core;
      await open(tester, count: 2, profile: profile);
      globalState.config = globalState.config.copyWith(
        currentProfileId: profile.id,
      );
      final context = tester.element(find.byType(ProfileNodesView));
      final container = ProviderScope.containerOf(context);
      container.read(overrideTestUrlProvider.notifier).value = false;
      container.read(groupsProvider.notifier).value = [firstGroup, secondGroup];
      container.read(profilesProvider.notifier).setProfile(profile);
      final indexedMembershipCounts = <int>[];
      ProfileNodesView.testUrlGroupIndexBuiltForTest =
          indexedMembershipCounts.add;

      Future<void> probe(int index, String expectedUrl) async {
        await tester.tap(find.byType(FluxoraLatencyBadge).at(index));
        await tester.pump();
        final request = core.delayRequests.last;
        expect(request.url, expectedUrl);
        core.delays.last.complete(
          jsonEncode({
            'name': request.proxyName,
            'url': request.url,
            'value': 18,
          }),
        );
        await tester.pumpAndSettle();
      }

      await probe(0, firstUrl);
      expect(indexedMembershipCounts, [4]);

      container.read(groupsProvider.notifier).value = [secondGroup, firstGroup];
      await probe(0, secondUrl);
      expect(indexedMembershipCounts, [4, 4]);

      final secondGroupWithoutFirstNode = secondGroup.copyWith(
        all: const [Proxy(name: node1, type: 'trojan')],
      );
      container.read(groupsProvider.notifier).value = [
        firstGroup,
        secondGroupWithoutFirstNode,
      ];
      await probe(0, firstUrl);
      expect(indexedMembershipCounts, [4, 4, 3]);

      final changedFirstGroup = firstGroup.copyWith(testUrl: changedUrl);
      container.read(groupsProvider.notifier).value = [
        changedFirstGroup,
        secondGroupWithoutFirstNode,
      ];
      await probe(0, changedUrl);
      expect(indexedMembershipCounts, [4, 4, 3, 3]);

      container.read(groupsProvider.notifier).value = [firstGroup, secondGroup];
      await probe(0, firstUrl);
      expect(indexedMembershipCounts, [4, 4, 3, 3, 4]);

      container
          .read(profilesProvider.notifier)
          .setProfile(profile.copyWith(currentGroupName: 'Second'));
      await probe(0, secondUrl);
      expect(indexedMembershipCounts, [4, 4, 3, 3, 4, 4]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('delay-sorted list moves a node when its live result arrives', (
    tester,
  ) async {
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    await open(tester, count: 2);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
    );

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(appLocalizations.nodeSortDelay),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FluxoraLatencyBadge).first);
    await tester.pump();
    expect(core.delays, hasLength(1));
    core.delays.single.complete(
      jsonEncode({
        'name': '节点 0 · 旅行与办公的长名称',
        'url': defaultTestUrl,
        'value': 25,
      }),
    );
    await tester.pumpAndSettle();

    final measuredNode = tester.getTopLeft(find.text('节点 0 · 旅行与办公的长名称'));
    final unmeasuredNode = tester.getTopLeft(find.text('节点 1 · 旅行与办公的长名称'));
    expect(
      measuredNode.dy,
      lessThan(unmeasuredNode.dy),
      reason: 'the live latency update invalidates the cached delay order',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('delay test trusts Core when script group state is stale', (
    tester,
  ) async {
    final core = _ProviderCore()
      ..runtimeProxies = {
        '节点 0 · 旅行与办公的长名称': {
          'name': '节点 0 · 旅行与办公的长名称',
          'type': 'trojan',
          'id': 'runtime-proxy-id',
          'provider-name': '',
        },
      };
    clashCore.clashInterface = core;
    await open(tester, count: 1);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
      scriptProps: const ScriptProps(
        currentId: 'active-script',
        scripts: [
          Script(
            id: 'active-script',
            label: 'Active script',
            content: 'function main(config) { return config; }',
          ),
        ],
      ),
    );

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(
      core.delays,
      hasLength(1),
      reason: 'the running Core, not a stale UI group snapshot, owns the probe',
    );
    core.delays.single.complete(
      jsonEncode({
        'name': '节点 0 · 旅行与办公的长名称',
        'url': defaultTestUrl,
        'value': 31,
      }),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      31,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'script-enabled batch delay accepts the Core status snapshot shape',
    (tester) async {
      final core = _ProviderCore()
        ..runtimeProxies = {
          '节点 0 · 旅行与办公的长名称': {
            'name': '节点 0 · 旅行与办公的长名称',
            // Scripts may adjust connection fields while preserving the name.
            // The real Core snapshot returns status metadata, not server/port.
            'type': 'vless',
            'id': 'runtime-proxy-id',
            'provider-name': '',
          },
        };
      clashCore.clashInterface = core;
      await open(tester, count: 1);
      globalState.config = globalState.config.copyWith(
        currentProfileId: fixture.profile.id,
        scriptProps: const ScriptProps(
          currentId: 'active-script',
          scripts: [
            Script(
              id: 'active-script',
              label: 'Active script',
              content: 'function main(config) { return config; }',
            ),
          ],
        ),
      );

      await tester.tap(find.byTooltip(appLocalizations.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.nodeTestAll));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(core.delayRequests, hasLength(1));
      expect(core.delayRequests.single.proxyName, '节点 0 · 旅行与办公的长名称');
      core.delays.single.complete(
        jsonEncode({
          'name': '节点 0 · 旅行与办公的长名称',
          'url': defaultTestUrl,
          'value': 24,
        }),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
            .delay,
        24,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('script-renamed node maps through the applied Core config', (
    tester,
  ) async {
    final core = _ProviderCore()
      ..runtimeProxies = {
        '改写后的节点名': {
          'name': '改写后的节点名',
          'type': 'trojan',
          'id': 'runtime-proxy-id',
          'provider-name': '',
        },
      };
    clashCore.clashInterface = core;
    await open(tester, count: 1);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
      scriptProps: const ScriptProps(
        currentId: 'active-script',
        scripts: [
          Script(
            id: 'active-script',
            label: 'Active script',
            content: 'function main(config) { return config; }',
          ),
        ],
      ),
    );
    ProfileNodesView.runtimeConfigOverrideForTest = {
      'proxies': [
        {
          'name': '改写后的节点名',
          'type': 'trojan',
          'server': 'node-0.example.invalid',
          'port': 443,
        },
      ],
    };

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(core.delayRequests, hasLength(1));
    expect(core.delayRequests.single.proxyName, '改写后的节点名');
    core.delays.single.complete(
      jsonEncode({'name': '改写后的节点名', 'url': defaultTestUrl, 'value': 24}),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      24,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('script-renamed provider node keeps its provider identity', (
    tester,
  ) async {
    await tester.runAsync(() => seedProviders(mixed: false));
    final core = _ProviderCore()
      ..externalProvidersJson = jsonEncode([
        {
          'name': 'Subscription',
          'type': 'proxy',
          'vehicle-type': 'inline',
          'count': 1,
          'update-at': DateTime.utc(2026).toIso8601String(),
          'proxies': [
            {
              'name': '改写后的 Provider 节点',
              'type': 'trojan',
              'id': 'provider-proxy-id',
              'provider-name': 'Subscription',
            },
          ],
        },
      ]);
    clashCore.clashInterface = core;
    await open(tester, realSource: true);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
      scriptProps: const ScriptProps(
        currentId: 'active-script',
        scripts: [
          Script(
            id: 'active-script',
            label: 'Active script',
            content: 'function main(config) { return config; }',
          ),
        ],
      ),
    );
    ProfileNodesView.runtimeConfigOverrideForTest = {
      'proxies': [
        {
          'name': '改写后的 Provider 节点',
          'type': 'trojan',
          'server': 'provider.example.invalid',
          'port': 443,
          'password': 'synthetic-secret',
          'provider-name': 'Subscription',
        },
      ],
    };

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(core.delayRequests, hasLength(1));
    expect(core.delayRequests.single.proxyName, '改写后的 Provider 节点');
    core.delays.single.complete(
      jsonEncode({
        'name': '改写后的 Provider 节点',
        'url': defaultTestUrl,
        'value': 26,
      }),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      26,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('script-filtered subscription node is not reported as timeout', (
    tester,
  ) async {
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    await open(tester, count: 1);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
      scriptProps: const ScriptProps(
        currentId: 'active-script',
        scripts: [
          Script(
            id: 'active-script',
            label: 'Active script',
            content: 'function main(config) { return config; }',
          ),
        ],
      ),
    );

    await tester.tap(find.byTooltip(appLocalizations.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.nodeTestAll));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(core.delayRequests, isEmpty);
    expect(
      tester
          .widget<FluxoraLatencyBadge>(find.byType(FluxoraLatencyBadge))
          .delay,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  for (final cancel in [false, true]) {
    testWidgets(
      'pending batch import ignores ${cancel ? 'cancelled' : 'edited'} input',
      (tester) async {
        await open(tester);
        final before = fixture.configFile.readAsStringSync();
        final pending = Completer<List<Map<String, dynamic>>>();
        var requests = 0;
        ProfileNodesView.parseImportOverrideForTest = (_) {
          requests++;
          return pending.future;
        };
        await tester.tap(find.byTooltip(appLocalizations.batchImportLinks));
        await tester.pumpAndSettle();
        final input = find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(input, 'socks5://node.example.invalid:1080#New');
        await tester.tap(find.text(appLocalizations.confirmImport));
        await tester.pump();
        await tester.tap(find.text(appLocalizations.confirmImport));
        expect(requests, 1);
        if (cancel) {
          await tester.tap(find.text(appLocalizations.cancel));
          await tester.pump(const Duration(seconds: 1));
        } else {
          await tester.enterText(
            input,
            'socks5://different.example.invalid:1080',
          );
        }
        pending.complete([
          {
            'name': 'New',
            'type': 'socks5',
            'server': 'node.example.invalid',
            'port': 1080,
          },
        ]);
        await tester.pump();
        await tester.pump();
        expect(fixture.configFile.readAsStringSync(), before);
        expect(fixture.core.validations, 0);
        expect(tester.takeException(), isNull);
        if (!cancel) {
          await tester.tap(find.text(appLocalizations.cancel));
        }
        await tester.pump(const Duration(seconds: 5));
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );
  }

  testWidgets('pending batch import rejects text edited and restored', (
    tester,
  ) async {
    await open(tester);
    final before = fixture.configFile.readAsStringSync();
    const original = 'socks5://node.example.invalid:1080#New';
    final pending = Completer<List<Map<String, dynamic>>>();
    var requests = 0;
    ProfileNodesView.parseImportOverrideForTest = (_) {
      requests++;
      return pending.future;
    };
    await tester.tap(find.byTooltip(appLocalizations.batchImportLinks));
    await tester.pumpAndSettle();
    final input = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, original);
    await tester.tap(find.text(appLocalizations.confirmImport));
    await tester.pump();
    await tester.enterText(input, 'socks5://edited.example.invalid:1080');
    await tester.enterText(input, original);
    pending.complete([
      {
        'name': 'New',
        'type': 'socks5',
        'server': 'node.example.invalid',
        'port': 1080,
      },
    ]);
    await tester.pump();
    await tester.pump();
    expect(requests, 1);
    expect(fixture.configFile.readAsStringSync(), before);
    expect(fixture.core.validations, 0);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('rejected batch import leaves the node page usable', (
    tester,
  ) async {
    await open(tester);
    clashCore.clashInterface = _RejectingCore();
    await tester.tap(find.byTooltip(appLocalizations.batchImportLinks));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      ),
      'socks5://localhost:1080#New',
    );
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.confirmImport));
      for (var i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      }
    });
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('socks5://localhost:1080#New'), findsOneWidget);
    expect(find.text('节点 0 · 旅行与办公的长名称'), findsOneWidget);
    if (output.isNotEmpty) {
      await tester.pumpAndSettle();
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('node-audit')),
        '$output/nodes-import-rejected.png',
      );
    }
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pump(const Duration(seconds: 5));
  });

  for (final platform in ['windows', 'macos', 'linux', 'android', 'ios']) {
    for (final brightness in Brightness.values) {
      testWidgets('$platform ${brightness.name} node management layout', (
        tester,
      ) async {
        final mobile = platform == 'android' || platform == 'ios';
        await open(
          tester,
          platform: platform,
          brightness: brightness,
          size: mobile ? const Size(390, 844) : const Size(1050, 800),
        );
        expect(tester.takeException(), isNull);
        if (output.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('node-audit')),
            '$output/nodes-$platform-${brightness.name}.png',
          );
        }
      });
    }
  }

  for (final size in [const Size(320, 740), const Size(800, 1000)]) {
    testWidgets('node page at 200 percent text $size', (tester) async {
      await open(tester, size: size, scale: 2);
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/nodes-text200-${size.width.toInt()}.png',
        );
      }
    });
  }

  testWidgets('10k nodes stay lazy and searchable', (tester) async {
    await open(tester, count: 10000);
    expect(find.byType(Card).evaluate().length, lessThan(30));
    await tester.fling(find.byType(ListView), const Offset(0, -1800), 2500);
    await tester.pumpAndSettle();
    expect(find.byType(Card).evaluate().length, lessThan(30));
    await tester.enterText(find.byType(TextField).first, '节点 9999');
    await tester.pumpAndSettle();
    expect(find.text('节点 9999 · 旅行与办公的长名称'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    expect(tester.takeException(), isNull);
    if (output.isNotEmpty) {
      await tester.runAsync(
        () => File('$output/list-stress.json').writeAsString(
          jsonEncode({
            'nodes': 10000,
            'visibleCardBound': 30,
            'filteredCards': 1,
            'mode':
                'Flutter widget JIT; synthetic nodes; not native frame timing',
          }),
        ),
      );
    }
  });

  testWidgets('the final node clears the floating add action when scrolled', (
    tester,
  ) async {
    await open(tester, count: 10);
    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, -2400),
      2600,
    );
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.byType(Card).last);
    final addButton = tester.getRect(find.byType(FloatingActionButton));
    expect(
      lastCard.bottom,
      lessThan(addButton.top),
      reason: 'the final node must be readable above the persistent add action',
    );
    expect(tester.takeException(), isNull);
    if (output.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('node-audit')),
        '$output/nodes-final-row-clear.png',
      );
    }
  });

  testWidgets('large text keeps the final node above the floating add action', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 740), scale: 2, count: 10);
    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, -2400),
      2600,
    );
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.byType(Card).last);
    final addButton = tester.getRect(find.byType(FloatingActionButton));
    expect(
      lastCard.bottom,
      lessThan(addButton.top),
      reason: 'large text must not put the final node behind the add action',
    );
    expect(tester.takeException(), isNull);
    if (output.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('node-audit')),
        '$output/nodes-final-row-clear-text200.png',
      );
    }
  });

  testWidgets('profile node tests update persistent quality history', (
    tester,
  ) async {
    final history = _MemoryNodeQualityHistory();
    final core = _ProviderCore();
    clashCore.clashInterface = core;
    final controller = await open(
      tester,
      realSource: true,
      bindController: true,
      qualityHistory: history,
    );
    addTearDown(controller!.dispose);
    globalState.config = globalState.config.copyWith(
      currentProfileId: fixture.profile.id,
    );

    final badge = find.byType(FluxoraLatencyBadge);
    await tester.tap(badge);
    await tester.pump();
    expect(core.delays, hasLength(1));
    final testUrl = core.delayRequests.single.url;
    core.delays.single.complete(
      jsonEncode({'name': 'node-0', 'url': testUrl, 'value': 23}),
    );
    await tester.pumpAndSettle();

    expect(history.records, hasLength(1));
    expect(history.records.single.key?.profileId, fixture.profile.id);
    expect(history.records.single.key?.name, 'node-0');
    expect(history.records.single.result.value, 23);
    expect(tester.takeException(), isNull);
  });
}
