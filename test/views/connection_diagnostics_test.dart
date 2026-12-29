import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_path.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/views/connection/item.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/recording_app_controller.dart';

TrackerInfo connection({
  String id = 'diagnostic',
  List<String> chains = const ['Tokyo', 'Auto', 'Proxy'],
  String rule = 'DomainSuffix',
  String host = 'example.test',
}) => TrackerInfo(
  id: id,
  start: DateTime.utc(2026, 12, 1),
  metadata: Metadata(
    host: host,
    network: 'tcp',
    process: 'Browser',
    processPath: '/applications/browser',
    destinationPort: '443',
    destinationIP: '203.0.113.5',
    sourceIP: '192.0.2.1',
    sourcePort: '50400',
  ),
  chains: chains,
  rule: rule,
  rulePayload: 'example.test',
);

class _FakeConnections implements ClashHandlerInterface {
  String reply = '{"connections":[]}';
  Future<String>? pending;
  bool live = true;
  int reads = 0;
  @override
  bool get hasLiveProcess => live;
  @override
  Future<String> getConnections() {
    reads++;
    return pending ?? Future.value(reply);
  }

  @override
  FutureOr<Object?> getConnectionCount() {
    reads++;
    return reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected Core operation: ${invocation.memberName}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface originalCore;
  late _FakeConnections fake;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    originalCore = clashCore.clashInterface;
  });
  tearDownAll(() => clashCore.clashInterface = originalCore);
  setUp(() {
    fake = _FakeConnections();
    clashCore.clashInterface = fake;
    System.platformOverride = 'android';
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: const Size(390, 844),
      brightness: Brightness.light,
      requests: FixedList(20),
      logs: FixedList(20),
      traffics: FixedList(20),
      version: 1,
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
      groups: const [
        Group(name: 'Proxy', type: GroupType.Selector),
        Group(name: 'Auto', type: GroupType.URLTest),
      ],
    );
  });
  tearDown(() => System.platformOverride = null);

  Future<ProviderContainer> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double scale = 1,
    Locale locale = const Locale('zh', 'CN'),
    List<TrackerInfo> live = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.appState = globalState.appState.copyWith(
      viewSize: size,
      brightness: brightness,
    );
    final container = ProviderContainer();
    container.read(connectionsProvider.notifier).state = live;
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          theme: fluxoraMaterialTheme(
            ThemeData(fontFamily: 'HarmonyOS_Sans', brightness: brightness),
            FluxoraSurfaceStyle.hybrid,
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.theme = CommonTheme.of(context, scale);
              globalState.measure = Measure.of(context, scale);
              globalState.appController = RecordingAppController(context, ref);
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: RepaintBoundary(
                  key: const ValueKey('diagnostic-capture'),
                  child: Scaffold(body: child),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  Future<void> capture(WidgetTester tester, String name) async {
    final output = Platform.environment['FLUXORA_PHASE_ACCEPTANCE_DIR'];
    if (output == null) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('diagnostic-capture')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final dir = Directory(output)..createSync(recursive: true);
      File(
        '${dir.path}/$name.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  test(
    'path uses the recorded inner-to-outer ordering without current selections',
    () {
      final path = ConnectionPath(connection(), knownGroups: {'Proxy', 'Auto'});
      expect(path.observed, ['Proxy', 'Auto', 'Tokyo']);
      expect(path.groups, ['Proxy', 'Auto']);
      expect(path.terminal, 'Tokyo');
      expect(ConnectionPath(connection(chains: [])).terminal, isNull);
      expect(ConnectionPath(connection(chains: [''])).terminal, isNull);
      expect(
        ConnectionPath(
          connection(chains: ['Auto']),
          knownGroups: {'Auto'},
        ).terminal,
        isNull,
      );
      expect(
        ConnectionPath(
          connection(chains: ['Auto']),
          knownGroups: {'Proxy'},
        ).terminal,
        isNull,
      );
      expect(ConnectionPath(connection(chains: ['DIRECT'])).direct, isTrue);
      expect(ConnectionPath(connection(chains: ['REJECT'])).rejected, isTrue);
      expect(
        ConnectionPath(connection(chains: ['REJECT-DROP'])).rejected,
        isTrue,
      );
    },
  );

  test(
    'missing optional fields and future DNS modes remain explicitly unknown',
    () {
      final info = TrackerInfo.fromJson({
        'id': 'unknown',
        'metadata': {'dnsMode': 'future-mode', 'destinationPort': 443},
      });
      expect(info.hasKnownStart, isFalse);
      expect(info.metadata.dnsMode, isNull);
      expect(info.metadata.destinationPort, '443');
      expect(info.chains, isEmpty);
      expect(info.rule, isEmpty);
      expect(
        TrackerInfo.fromJson(jsonDecode(jsonEncode(info))).hasKnownStart,
        isFalse,
      );
    },
  );

  test(
    'strict connection reads distinguish malformed replies from empty snapshots',
    () async {
      fake.reply = 'not-json';
      await expectLater(
        clashCore.getConnections(throwOnError: true),
        throwsFormatException,
      );
      fake.reply = '';
      await expectLater(
        clashCore.getConnections(throwOnError: true),
        throwsFormatException,
      );
      fake.reply = '{"connections":[]}';
      expect(await clashCore.getConnections(throwOnError: true), isEmpty);
    },
  );

  test(
    'large connection snapshots parse fully without changing model data',
    () async {
      final host = List.filled(700, 'x').join();
      fake.reply = jsonEncode({
        'connections': [
          for (var i = 0; i < 900; i++)
            {
              'id': 'large-$i',
              'upload': i,
              'download': i * 2,
              'start': '2026-12-17T00:00:00Z',
              'metadata': {
                'network': 'tcp',
                'host': host,
                'destinationPort': 443,
              },
              'chains': ['Proxy', 'DIRECT'],
              'rule': 'MATCH',
              'rulePayload': 'fixture',
            },
        ],
      });

      expect(await clashCore.getConnectionCount(), 900);
      final result = await clashCore.getConnections(throwOnError: true);

      expect(fake.reads, 2);
      expect(result, hasLength(900));
      expect(result.first.id, 'large-0');
      expect(result.first.metadata.destinationPort, '443');
      expect(result.last.upload, 899);
      expect(result.last.chains, ['Proxy', 'DIRECT']);
    },
  );

  test('list rule chips and rule payload search use the same connection', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final expected = connection();
    container.read(connectionsProvider.notifier).state = [
      expected,
      connection(id: 'other', rule: 'Match'),
    ];
    container.read(connectionsKeywordsProvider.notifier).state = [
      'DomainSuffix',
    ];
    expect(container.read(filteredConnectionsProvider), [expected]);
    container.read(connectionsKeywordsProvider.notifier).state = [];
    container.read(connectionsSearchProvider.notifier).state = 'domainsuffix';
    expect(container.read(filteredConnectionsProvider), [expected]);
  });

  for (final size in [const Size(280, 640), const Size(1100, 800)]) {
    for (final brightness in Brightness.values) {
      testWidgets('path layout ${size.width} $brightness', (tester) async {
        final info = connection(host: '${'long-domain-' * 8}.example.test');
        await show(
          tester,
          TrackerInfoDetailView(trackerInfo: info, detailTitle: '详情'),
          size: size,
          brightness: brightness,
          scale: size.width == 280 ? 1.4 : 1,
          live: [info],
        );
        await tester.pumpAndSettle();
        expect(find.text('Proxy → Auto → Tokyo'), findsOneWidget);
        expect(find.text('活跃'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          'connection-${size.width.toInt()}-${brightness.name}',
        );
      });
    }
  }

  testWidgets(
    'live updates and close retain only this connection latest fields',
    (tester) async {
      final info = connection();
      final container = await show(
        tester,
        TrackerInfoDetailView(trackerInfo: info, detailTitle: '详情'),
        live: [info],
      );
      final next = info.copyWith(
        chains: ['DIRECT'],
        rule: 'IPCIDR',
        rulePayload: '203.0.113.0/24',
      );
      container.read(connectionsProvider.notifier).state = [
        next,
        connection(id: 'other', chains: ['wrong-node']),
      ];
      await tester.pump();
      expect(find.text('已观测末端：DIRECT'), findsOneWidget);
      expect(find.textContaining('观测到的路径使用 DIRECT'), findsOneWidget);
      expect(find.text('IPCIDR · 203.0.113.0/24'), findsOneWidget);
      expect(find.textContaining('wrong-node'), findsNothing);
      container
          .read(requestsProvider.notifier)
          .addRequest(next.copyWith(upload: 123));
      await tester.pump();
      container.read(connectionsProvider.notifier).state = [];
      await tester.pump();
      expect(find.text('已结束'), findsOneWidget);
      expect(find.text('已观测末端：DIRECT'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      container.read(connectionsProvider.notifier).state = [info];
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(fake.reads, 0);
    },
  );

  testWidgets('missing data and rejected connection stay readable', (
    tester,
  ) async {
    final info = TrackerInfo.fromJson({
      'id': 'sparse',
      'chains': ['REJECT'],
    });
    await show(
      tester,
      TrackerInfoDetailView(
        trackerInfo: info,
        detailTitle: '详情',
        initiallyActive: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('已结束'), findsOneWidget);
    expect(find.text('已观测末端：REJECT'), findsOneWidget);
    expect(find.textContaining('观测到的策略拒绝了此连接'), findsOneWidget);
    expect(find.textContaining('如果与预期不符，请核对命中的规则'), findsNothing);
    expect(find.textContaining('1970'), findsNothing);
    expect(find.byKey(const ValueKey('connection-dns-query')), findsNothing);
    await capture(tester, 'connection-missing-fields');
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty path explains the missing evidence without guessing', (
    tester,
  ) async {
    final info = TrackerInfo.fromJson({
      'id': 'empty-path',
      'chains': const <String>[],
    });
    await show(
      tester,
      TrackerInfoDetailView(
        trackerInfo: info,
        detailTitle: '详情',
        initiallyActive: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('现有证据不足以确认此连接的路径'), findsOneWidget);
    expect(find.textContaining('可在应用中重新发起请求'), findsOneWidget);
    expect(find.textContaining('DNS'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('path guidance fits narrow RTL large-text layouts', (
    tester,
  ) async {
    final info = connection(chains: const ['DIRECT']);
    await show(
      tester,
      TrackerInfoDetailView(trackerInfo: info, detailTitle: 'جزئیات'),
      size: const Size(320, 720),
      brightness: Brightness.dark,
      scale: 1.8,
      locale: const Locale('fa'),
      live: [info],
    );
    await tester.pumpAndSettle();

    expect(find.text('فعال'), findsOneWidget);
    expect(find.textContaining('DIRECT'), findsWidgets);
    expect(
      find.textContaining('مسیر مشاهده‌شده از DIRECT استفاده می‌کند'),
      findsOneWidget,
    );
    await capture(tester, 'connection-320-rtl-dark-large');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'domain navigation only prefills DNS and does not issue a Core call',
    (tester) async {
      final info = connection();
      await show(
        tester,
        TrackerInfoDetailView(trackerInfo: info, detailTitle: '详情'),
      );
      final action = find.byKey(const ValueKey('connection-dns-query'));
      await tester.scrollUntilVisible(action, 220);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byType(DnsQueriesView), findsOneWidget);
      expect(
        tester.widget<DnsQueriesView>(find.byType(DnsQueriesView)).initialName,
        'example.test',
      );
      expect(fake.reads, 0);
      Navigator.of(tester.element(find.byType(DnsQueriesView))).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refresh error preserves last snapshot, retry and dispose are safe',
    (tester) async {
      final info = connection();
      fake.reply = 'invalid';
      final container = await show(
        tester,
        const ConnectionsView(respectCurrentPage: false),
        live: [info],
      );
      await tester.pump();
      expect(find.textContaining('连接刷新失败'), findsOneWidget);
      expect(find.text('example.test:443'), findsOneWidget);
      await capture(tester, 'connection-refresh-error');
      fake.reply = jsonEncode({'connections': []});
      await tester.tap(find.text('重试'));
      await tester.pump();
      expect(find.textContaining('连接刷新失败'), findsNothing);
      expect(container.read(connectionsProvider), isEmpty);
      final pending = Completer<String>();
      fake.pending = pending.future;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox());
      pending.complete('{"connections":[]}');
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
