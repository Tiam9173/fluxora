import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluxora/widgets/tab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/common/system.dart';
import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/common/process_icon.dart';
import 'package:fluxora/services/traffic_app_icons.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'package:fluxora/views/traffic_insights/traffic_chart.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_app_icon.dart';
import 'package:fluxora/views/traffic_insights/traffic_reminder_editor.dart';
import 'package:fluxora/views/dashboard/widgets/traffic_usage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../support/phase_acceptance.dart';
import '../support/render_capture.dart';
import '../support/traffic_fixture.dart';
import '../support/test_localizations.dart';

class _HeldRepository extends FixtureTrafficRepository {
  Completer<TrafficSnapshot>? held;
  @override
  Future<TrafficSnapshot> read() => held?.future ?? super.read();
}

class _IconRepository extends FixtureTrafficRepository
    implements TrafficAppIconSource {
  int iconReads = 0;
  Map<String, String> paths = {};
  @override
  Future<Map<String, String>> iconPaths(Set<String> keys) async {
    iconReads++;
    return Map.fromEntries(
      paths.entries.where((entry) => keys.contains(entry.key)),
    );
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  Finder scroll() => find
      .descendant(
        of: find.byKey(const ValueKey('traffic-scroll')),
        matching: find.byType(Scrollable),
      )
      .first;
  Future<void> tap(
    WidgetTester tester,
    Finder finder, {
    double delta = 220,
  }) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, delta, scrollable: scroll());
    }
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Widget page(FixtureTrafficRepository repo) => Column(
    children: [
      const Material(child: Text('DEMO_DATA · Flutter render')),
      Expanded(child: TrafficInsightsView(repository: repo)),
    ],
  );

  testWidgets(
    'U01 compact dashboard entry renders total, upload and download',
    (tester) async {
      trafficSessionCounter.value = const TrafficBytes(1048576, 4194304);
      addTearDown(() => trafficSessionCounter.value = null);
      for (final brightness in Brightness.values) {
        await pumpPhasePage(
          tester,
          const Column(
            children: [
              Material(child: Text('DEMO_DATA · Flutter render')),
              SizedBox(width: 320, child: TrafficUsage()),
            ],
          ),
          size: const Size(390, 360),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(find.text('5.00 MiB'), findsOneWidget);
        expect(find.text('1.00 MiB'), findsOneWidget);
        expect(find.text('4.00 MiB'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('phase-capture')),
          'build/traffic_insights_v3/home_${brightness.name}.png',
        );
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  test('U09 bounded chart conserves bytes and partial gaps', () {
    final original = [
      for (var i = 0; i < 240; i++)
        TrafficPoint(
          '$i',
          i == 1 ? null : TrafficBytes(i, i * 2),
          partial: i == 10,
        ),
    ];
    final grouped = trafficChartPoints(original);
    expect(grouped.length, 60);
    expect(grouped.first.partial, true);
    expect(grouped[2].partial, true);
    expect(
      grouped.fold(0, (sum, p) => sum + (p.bytes?.total ?? 0)),
      original.fold(0, (sum, p) => sum + (p.bytes?.total ?? 0)),
    );
  });

  for (final width in [320, 360, 390, 430, 600, 840, 1280, 1920]) {
    testWidgets('U02 U03 U04 U07 width $width, five periods and safe areas', (
      tester,
    ) async {
      final repo = FixtureTrafficRepository();
      await pumpPhasePage(
        tester,
        page(repo),
        size: Size(width.toDouble(), 900),
        platform: width < 600 ? TargetPlatform.android : TargetPlatform.windows,
        safePadding: const EdgeInsets.only(top: 26, bottom: 34),
      );
      await tester.pumpAndSettle();
      for (final period in TrafficPeriod.values) {
        await tap(tester, find.byKey(ValueKey('period-${period.name}')));
        expect(
          tester
                  .widget<CommonTabBar<TrafficPeriod>>(
                    find.byType(CommonTabBar<TrafficPeriod>),
                  )
                  .groupValue ==
              period,
          true,
        );
        expect(tester.takeException(), isNull);
      }
      expect(repo.reads, 1);
      expect(repo.actions, isEmpty);
      expect(
        tester.getTopLeft(find.byTooltip('关闭')).dy,
        greaterThanOrEqualTo(26),
      );
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/width_$width.png',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'U10 lazy 256-app ranking search, sorting, filtering and paging',
    (tester) async {
      final repo = FixtureTrafficRepository();
      final template = (repo.data['apps'] as Map)['demo-browser'] as Map;
      repo.data['apps'] = {
        for (var i = 0; i < 255; i++)
          'demo-$i': {
            ...template,
            'key': 'demo-$i',
            'name': 'DEMO $i',
            'session': {'up': i + 1, 'down': 255 - i},
          },
        'unknown': {
          ...template,
          'key': 'unknown',
          'name': 'unknown',
          'status': 'unattributed',
        },
      };
      await pumpPhasePage(tester, page(repo), size: const Size(1280, 900));
      await tester.pumpAndSettle();
      await tap(tester, find.text(appLocalizations.allApps));
      expect(find.byKey(const ValueKey('traffic-app-demo-254')), findsNothing);
      expect(find.byType(InkWell).evaluate().length, lessThan(40));
      await tap(
        tester,
        find.widgetWithText(ChoiceChip, appLocalizations.upload),
      );
      expect(
        find.byKey(const ValueKey('traffic-app-demo-254')),
        findsOneWidget,
      );
      await tap(tester, find.text('仅可识别'));
      expect(find.byKey(const ValueKey('traffic-app-unknown')), findsNothing);
      await tap(tester, find.byTooltip('下一页'));
      await tester.scrollUntilVisible(
        find.text('2 / 13 · 255'),
        220,
        scrollable: scroll(),
      );
      expect(find.text('2 / 13 · 255'), findsOneWidget);
      await tap(
        tester,
        find.byKey(const ValueKey('traffic-search')),
        delta: -250,
      );
      await tester.enterText(
        find.byKey(const ValueKey('traffic-search')),
        'DEMO 254',
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 1 · 1'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('traffic-app-demo-254')));
      await tap(tester, find.text('应用信息'));
      expect(find.textContaining('当前安装状态未核实'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('traffic-search')), findsOneWidget);
      expect(repo.actions, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'U11 U12 shared UID and unknown detail never claim installed identity',
    (tester) async {
      final repo = FixtureTrafficRepository();
      final shared = ((repo.data['apps'] as Map)['demo-browser'] as Map);
      shared['status'] = 'shared';
      shared['name'] = 'UID 10042 (2)';
      await pumpPhasePage(tester, page(repo), size: const Size(1040, 900));
      await tester.pumpAndSettle();
      await tap(tester, find.text(appLocalizations.allApps));
      await tap(tester, find.text('共享 UID 10042 (2)'));
      await tap(tester, find.text('应用信息'));
      expect(find.textContaining('共享 UID 合并记录'), findsOneWidget);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/shared_uid.png',
      );
      await tap(tester, find.byTooltip('返回排行榜'));
      await tap(tester, find.byKey(const ValueKey('traffic-app-unknown')));
      await tap(tester, find.text('应用信息'));
      expect(find.textContaining('未分摊给其他应用'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'U12 Android icon changes discard old identity and late native replies',
    (tester) async {
      final bytes = (await rootBundle.load(
        'assets/images/tray_white_stopped.png',
      )).buffer.asUint8List();
      System.platformOverride = 'android';
      addTearDown(() => System.platformOverride = null);
      const channel = MethodChannel('app');
      final requests = <String, Completer<Uint8List?>>{};
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) {
        expect(call.method, 'getPackageIcon');
        expect((call.arguments as Map)['defaultIfMissing'], false);
        final name = (call.arguments as Map)['packageName'] as String;
        return (requests[name] = Completer<Uint8List?>()).future;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      Future<void> show(String name, String status) => tester.pumpWidget(
        MaterialApp(
          locale: testLocale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          home: TrafficAppIcon(
            app: TrafficApp.fromJson({
              ...((trafficFixture()['apps'] as Map)['demo-browser']
                  as Map<String, dynamic>),
              'key': 'same-key',
              'name': name,
              'status': status,
              'since': DateTime(2026, 12, 1).toIso8601String(),
            }),
          ),
        ),
      );
      await show('example.one', 'package');
      requests['example.one']!.complete(bytes);
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      await show('example.one', 'shared');
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.workspaces_rounded), findsOneWidget);
      await show('example.two', 'package');
      await show('example.three', 'package');
      requests['example.two']!.complete(bytes);
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      requests['example.three']!.complete(bytes);
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      await show('example.slow', 'package');
      expect(find.byType(Image), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(const SizedBox());
      requests['example.slow']!.complete(bytes);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(requests.length, 4);
    },
  );

  testWidgets(
    'U12 desktop icon reads are batched and Windows uses the real executable icon',
    (tester) async {
      final repo = _IconRepository();
      const path = r'C:\Windows\System32\cmd.exe';
      Uint8List? realIcon;
      if (Platform.isWindows) {
        final bytes = await tester.runAsync(() => processIcon.get(path));
        expect(bytes, isNotNull);
        realIcon = bytes;
        repo.paths['demo-browser'] = path;
        ((repo.data['apps'] as Map)['demo-browser'] as Map)['name'] =
            'DEMO cmd.exe';
      }
      await pumpPhasePage(tester, page(repo), size: const Size(1040, 1000));
      await tester.pumpAndSettle();
      await tap(tester, find.text(appLocalizations.allApps));
      expect(repo.iconReads, 1);
      if (Platform.isWindows) {
        expect(find.byType(Image), findsOneWidget);
        await tester.runAsync(() async {
          await precacheImage(
            ResizeImage(MemoryImage(realIcon!), width: 96, height: 96),
            tester.element(find.byType(Image)),
          );
          await File(
            'build/traffic_insights_v3/windows_executable_icon.png',
          ).writeAsBytes(realIcon!);
        });
        await tester.pump();
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('phase-capture')),
          'build/traffic_insights_v3/windows_real_icon.png',
        );
      }
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(repo.iconReads, 1);
      await tap(tester, find.byTooltip('刷新'));
      expect(repo.iconReads, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'D12 A09 foreground polling pauses, late reply after dispose is ignored',
    (tester) async {
      final repo = _HeldRepository();
      await pumpPhasePage(tester, page(repo));
      await tester.pumpAndSettle();
      final reads = repo.reads;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 40));
      expect(repo.reads, reads);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(repo.reads, reads + 1);
      repo.held = Completer<TrafficSnapshot>();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(const SizedBox());
      repo.held!.complete(
        TrafficSnapshot(
          ledger: TrafficLedger.fromJson(repo.data),
          online: true,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(repo.actions, isEmpty);
    },
  );

  testWidgets(
    'Unavailable system statistics entry is absent on every platform',
    (tester) async {
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.iOS,
      ]) {
        final repo = FixtureTrafficRepository();
        await pumpPhasePage(
          tester,
          page(repo),
          size: const Size(900, 1200),
          platform: platform,
        );
        await tester.pumpAndSettle();
        await tap(tester, find.byTooltip('统计选项'));
        final source = find.text('设备网络用量（系统统计）');
        expect(source, findsNothing);
        expect(find.text('流量设置'), findsOneWidget);
        expect(repo.actions, isEmpty);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'A01 A02 A07 reminder editor validates and persists without OS permissions',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(TrafficReminderStore.storageKey);
      final store = TrafficReminderStore(loadPreferences: () async => prefs);
      await pumpPhasePage(
        tester,
        TrafficInsightsView(
          repository: FixtureTrafficRepository(),
          reminderStore: store,
        ),
        size: const Size(390, 844),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('统计选项'));
      await tap(tester, find.text('代理用量提醒'));
      expect(find.byType(TrafficReminderEditor), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile).last);
      await tap(tester, find.text('保存'));
      expect(find.textContaining('请输入正数额度'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('reminder-quota')),
        '0.5',
      );
      await tester.enterText(find.byKey(const ValueKey('reminder-day')), '31');
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/reminder_editor.png',
      );
      await tap(tester, find.text('保存'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(TrafficReminderEditor), findsNothing);
      expect((await store.load()).limitBytes, 536870912);
      expect((await store.load()).startDay, 31);
      expect((await store.load()).enabled, true);
      expect(find.text('统计不完整，暂停额度告警。'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await prefs.remove(TrafficReminderStore.storageKey);
    },
  );

  testWidgets(
    'A04 A06 month rollover clears prior alert and follows the current period',
    (tester) async {
      var now = DateTime(2026, 12, 1, 12);
      final repo = FixtureTrafficRepository(empty: true);
      void update(int bytes) {
        repo.data['since'] = DateTime(2026, 12, 1).toIso8601String();
        repo.data['updated'] = now.toIso8601String();
        repo.data['global'] = {
          'partial': false,
          'total': {'up': 0, 'down': bytes},
          'unassigned': {'up': 0, 'down': 0},
          'days': {
            trafficDayKey(now): {
              'up': 0,
              'down': bytes,
              'partial': false,
              'first': DateTime(now.year, now.month, now.day).toIso8601String(),
              'last': now.toIso8601String(),
            },
          },
        };
      }

      update(800);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(TrafficReminderStore.storageKey);
      final store = TrafficReminderStore(loadPreferences: () async => prefs);
      await store.save(
        const TrafficReminderSettings(enabled: true, limitBytes: 1000),
      );
      await pumpPhasePage(
        tester,
        TrafficInsightsView(
          repository: repo,
          reminderStore: store,
          now: () => now,
        ),
        size: const Size(900, 1200),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('period-month')));
      await tap(tester, find.byTooltip('统计选项'));
      expect(find.text('本周期已提醒: 80%'), findsOneWidget);
      now = DateTime(2027, 1, 1, 12);
      update(100);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.textContaining('本周期已提醒'), findsNothing);
      expect(find.textContaining('2027'), findsWidgets);
      await tap(tester, find.byTooltip('返回'));
      expect(find.text('100 B'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await prefs.remove(TrafficReminderStore.storageKey);
    },
  );

  testWidgets(
    'U14 RTL English chart selection exposes exact bytes and partial state',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: testSupportedLocales,
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...testLocalizationsDelegates,
          ],
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: TrafficChart(
                points: const [
                  TrafficPoint(
                    'First',
                    TrafficBytes(12345, 100),
                    partial: true,
                  ),
                  TrafficPoint('Second', TrafficBytes(99, 200)),
                ],
                upload: true,
                download: true,
                upColor: Colors.teal,
                downColor: Colors.purple,
                emptyLabel: 'No samples',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final chart = find.byType(CustomPaint).last;
      final rect = tester.getRect(chart);
      await tester.tapAt(Offset(rect.right - 10, rect.center.dy));
      await tester.pumpAndSettle();
      expect(find.byTooltip(RegExp('12345 B')), findsOneWidget);
      expect(find.textContaining('Partial'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await pumpPhasePage(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: page(FixtureTrafficRepository()),
        ),
        size: const Size(430, 900),
        scale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('phase-capture')),
        'build/traffic_insights_v3/rtl_200.png',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
}
