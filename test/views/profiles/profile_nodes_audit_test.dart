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
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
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

  @override
  Future<String> asyncTestDelay(String url, String proxyName) {
    final pending = Completer<String>();
    delays.add(pending);
    return pending.future;
  }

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
    System.platformOverride = null;
    await fixture.dispose();
  });

  Future<void> open(
    WidgetTester tester, {
    String platform = 'android',
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double scale = 1,
    int count = 3,
    bool realSource = false,
  }) async {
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
                child: RepaintBoundary(
                  key: const ValueKey('node-audit'),
                  child: child!,
                ),
              ),
              home: ProfileNodesView(profile: fixture.profile),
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

  Future<void> choose(WidgetTester tester, Finder picker, String label) async {
    await tester.ensureVisible(picker);
    await tester.tap(picker);
    await tester.pumpAndSettle();
    final option = find.text(label);
    if (option.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        option,
        220,
        scrollable: find.byType(Scrollable).last,
      );
    } else {
      await tester.ensureVisible(option.last);
    }
    await tester.pumpAndSettle();
    await tester.tap(option.last);
    await tester.pumpAndSettle();
  }

  for (final protocol in [ManualProtocol.psiphon, ManualProtocol.tor]) {
    testWidgets('carrier create and edit ${protocol.name}', (tester) async {
      final tor = protocol == ManualProtocol.tor;
      final l10n = appLocalizations;
      final name = 'Test ${protocol.displayName}';
      addTearDown(
        () => NodeOverrideStore.instance.clear(fixture.profile.id, name),
      );
      await open(
        tester,
        platform: tor ? 'windows' : 'android',
        size: tor ? const Size(1050, 800) : const Size(360, 780),
        brightness: tor ? Brightness.dark : Brightness.light,
        realSource: true,
      );
      await tester.tap(find.text(l10n.manualAddNode));
      await tester.pumpAndSettle();
      await choose(
        tester,
        find.byType(DropdownButtonFormField<ManualProtocol>),
        protocol.displayName,
      );
      expect(find.text(l10n.serverAddressLabel), findsNothing);
      expect(find.text(l10n.portLabel), findsNothing);
      expect(find.text(l10n.enableUdpForwarding), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, l10n.nodeNameLabel),
        name,
      );
      if (tor) {
        await choose(
          tester,
          find.byKey(const ValueKey('bridges')),
          l10n.carrierNever,
        );
        expect(find.byKey(const ValueKey('relays')), findsNothing);
        await choose(
          tester,
          find.byKey(const ValueKey('bridges')),
          l10n.carrierFirst,
        );
        await choose(
          tester,
          find.byKey(const ValueKey('relays')),
          l10n.carrierRelaysOnly,
        );
      } else {
        final region = find.byType(TextFormField);
        await tester.enterText(region, 'ABC');
        await tester.tap(find.text(l10n.saveNode));
        await tester.pump();
        expect(find.byType(Dialog), findsOneWidget);
        expect(fixture.core.validations, 0);
        await tester.enterText(region, 'de');
        await choose(
          tester,
          find.byKey(const ValueKey('mode')),
          l10n.carrierCdn,
        );
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/${protocol.name}-create.png',
        );
      }
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.saveNode));
        for (var i = 0; i < 250; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump(const Duration(milliseconds: 30));
          if (find.byType(Dialog).evaluate().isEmpty &&
              find.text(name).evaluate().isNotEmpty) {
            break;
          }
        }
        expect((await fixture.readStore()).last, {
          'name': name,
          'type': protocol.typeKey,
          if (tor) ...{
            'bridges': 'first',
            'relays': 'only',
          } else ...{
            'region': 'DE',
            'mode': 'cdn',
          },
        });
      });
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.nodeDetailEdit));
      await tester.pumpAndSettle();
      if (tor) {
        await choose(
          tester,
          find.byKey(const ValueKey('relays')),
          l10n.carrierBridgeDbOnly,
        );
      } else {
        await tester.enterText(find.byType(TextFormField), '');
      }
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.nodeDetailSave));
        for (var i = 0; i < 80; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump(const Duration(milliseconds: 30));
          if (find.byType(Dialog).evaluate().isEmpty) break;
        }
      });
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(
        find.textContaining(tor ? l10n.carrierBridgeDbOnly : l10n.carrierCdn),
        findsOneWidget,
      );
      expect(
        NodeOverrideStore.instance.overridesFor(fixture.profile.id, name),
        tor ? {'relays': 'off'} : {'region': ''},
      );
      expect(tester.takeException(), isNull);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('node-audit')),
          '$output/${protocol.name}-list.png',
        );
      }
      if (tor) {
        String? link;
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') link = call.arguments['text'];
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await tester.tap(find.byTooltip(l10n.nodeExport));
        await tester.pumpAndSettle();
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.nodeExport));
        await tester.pumpAndSettle();
        expect(ManualProxyHelper.parseShareLink(link!), {
          'name': name,
          'type': 'tor',
          'bridges': 'first',
          'relays': 'off',
        });
      }
    });
  }

  testWidgets('Aether WireGuard create and rename preserve local identity', (
    tester,
  ) async {
    const originalName = 'Local Aether';
    const renamedName = 'Renamed Aether';
    addTearDown(
      () => NodeOverrideStore.instance.clear(fixture.profile.id, originalName),
    );
    await open(
      tester,
      platform: 'windows',
      size: const Size(1050, 800),
      realSource: true,
    );
    await tester.tap(find.text(appLocalizations.manualAddNode));
    await tester.pumpAndSettle();
    await choose(
      tester,
      find.byType(DropdownButtonFormField<ManualProtocol>),
      ManualProtocol.aetherWg.displayName,
    );
    expect(find.text(appLocalizations.serverAddressLabel), findsNothing);
    expect(find.text(appLocalizations.portLabel), findsNothing);
    expect(find.text(appLocalizations.aetherWgNotice), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, appLocalizations.nodeNameLabel),
      originalName,
    );
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.saveNode));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 30));
        if (find.byType(Dialog).evaluate().isEmpty) break;
      }
    });
    await tester.pumpAndSettle();
    late Map stored;
    await tester.runAsync(() async {
      stored = (await fixture.readStore()).whereType<Map>().singleWhere(
        (node) => node['name'] == originalName,
      );
    });
    final identity = stored['fluxora-id'];
    expect(stored, {
      'name': originalName,
      'type': 'aether-wg',
      'fluxora-id': isA<String>(),
    });
    expect(identity, matches(RegExp(r'^[0-9a-f-]{36}$')));

    await tester.tap(find.text(originalName));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.aetherWgNotice), findsOneWidget);
    await tester.tap(find.text(appLocalizations.nodeDetailEdit));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'name'), renamedName);
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.nodeDetailSave));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 30));
        if (find.byType(Dialog).evaluate().length < 2) break;
      }
    });
    await tester.pumpAndSettle();
    expect(find.text(renamedName), findsOneWidget);
    expect(
      NodeOverrideStore.instance.renameFor(fixture.profile.id, originalName),
      renamedName,
    );
    await tester.runAsync(() async {
      final saved = (await fixture.readStore()).whereType<Map>().singleWhere(
        (node) => node['name'] == originalName,
      );
      expect(saved['fluxora-id'], identity);
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'carrier private bridge or malformed custom YAML writes nothing',
    (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip(appLocalizations.batchImportLinks));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        'psiphon://?mode=auto#A\ntor://?bridges_own=synthetic#B',
      );
      await tester.tap(find.text(appLocalizations.confirmImport));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.carrierInvalid), findsOneWidget);
      expect(fixture.core.validations, 0);
      await tester.tap(find.text(appLocalizations.cancel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.manualAddNode));
      await tester.pumpAndSettle();
      await choose(
        tester,
        find.byType(DropdownButtonFormField<ManualProtocol>),
        appLocalizations.custom,
      );
      await tester.enterText(
        find.widgetWithText(TextField, appLocalizations.customConfigLabel),
        'name: T\ntype: tor\nbridges: [bad',
      );
      await tester.tap(find.text(appLocalizations.saveNode));
      await tester.pumpAndSettle();
      expect(fixture.core.validations, 0);
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text(appLocalizations.cancel));
      await tester.pumpAndSettle();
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
}
