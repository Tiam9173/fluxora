import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/views/connection/item.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

import '../support/phase_acceptance.dart';

// Only the IPC boundary is replaced. JSON decoding, refresh, filtering,
// sorting and lazy row rendering all run their production implementations.
class _SnapshotCore implements ClashHandlerInterface {
  String reply = '{"connections":[]}';
  int reads = 0;
  Future<String>? pending;

  @override
  bool get hasLiveProcess => true;

  @override
  Future<String> getConnections() async {
    reads++;
    return pending ?? reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected Core call: ${invocation.memberName}');
}

List<TrackerInfo> _records(int count, {int tick = 0}) => [
  for (var i = 0; i < count; i++)
    TrackerInfo(
      id: 'connection-$i',
      start: DateTime.utc(2026, 12, 1).add(Duration(seconds: i)),
      upload: 1000 + i + tick * (i % 17),
      download: 2000 + i * 2 + tick * (i % 31),
      metadata: Metadata(
        host: 'host-$i.example.test',
        network: i.isEven ? 'tcp' : 'udp',
        process: 'Example App',
        destinationIP: '192.0.2.1',
        destinationPort: '443',
      ),
      chains: const ['Example Node', 'Proxy'],
      rule: 'DomainSuffix',
      rulePayload: 'example.test',
    ),
];

void main() {
  PhaseAcceptanceBinding();
  late ClashHandlerInterface original;
  late _SnapshotCore core;
  setUpAll(() async {
    await initializePhaseAcceptance();
    original = clashCore.clashInterface;
  });
  tearDownAll(() => clashCore.clashInterface = original);
  setUp(() {
    resetPhaseAcceptance();
    globalState.backgroundMode.value = false;
    core = _SnapshotCore();
    clashCore.clashInterface = core;
  });
  tearDown(() {
    System.platformOverride = null;
    globalState.backgroundMode.value = false;
  });

  Future<ProviderContainer> show(
    WidgetTester tester, {
    bool history = false,
    String platform = 'android',
    Brightness brightness = Brightness.light,
    List<TrackerInfo> live = const [],
  }) async {
    System.platformOverride = platform;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async => call.method == 'isVisible' ? true : null,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(connectionsProvider.notifier).state = live;
    core.reply = jsonEncode({'connections': live});
    await pumpPhasePage(
      tester,
      UncontrolledProviderScope(
        container: container,
        child: ConnectionsView(
          respectCurrentPage: false,
          startWithHistory: history,
        ),
      ),
      size: platform == 'android'
          ? const Size(390, 844)
          : const Size(1100, 800),
      brightness: brightness,
      platform: platform == 'android'
          ? TargetPlatform.android
          : switch (platform) {
              'macos' => TargetPlatform.macOS,
              'linux' => TargetPlatform.linux,
              _ => TargetPlatform.windows,
            },
    );
    await tester.pump();
    return ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('connection-category-strip'))),
      listen: false,
    );
  }

  testWidgets('nested connections share history but not search or chips', (
    tester,
  ) async {
    final live = _records(3);
    live[2] = live[2].copyWith(rule: 'LocalOnly');
    final primary = await show(tester, live: live);
    final context = tester.element(find.byType(ConnectionsView));
    final root = ProviderScope.containerOf(context, listen: false);
    final navigator = Navigator.of(context);
    final rows = find.byType(TrackerInfoItem);
    await tester.tap(find.text('LocalOnly'));
    await tester.pump();
    await tester.pump();
    expect(tester.widget<TrackerInfoItem>(rows).trackerInfo.id, 'connection-2');
    await tester.tap(find.byTooltip(appLocalizations.search));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'host-2');
    primary.read(requestsProvider.notifier).addRequest(live.first);
    await tester.pump();

    unawaited(
      navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => UncontrolledProviderScope(
            container: root,
            child: const ConnectionsView(
              respectCurrentPage: false,
              startWithHistory: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TrackerInfoItem>(rows).trackerInfo.id, 'connection-0');
    await tester.tap(find.byTooltip(appLocalizations.search));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'unmatched');
    await tester.pump();
    expect(rows, findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(primary.read(connectionsSearchProvider), 'host-2');
    expect(primary.read(connectionsKeywordsProvider), ['LocalOnly']);
    expect(tester.widget<TrackerInfoItem>(rows).trackerInfo.id, 'connection-2');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('closed history does not poll or sort live connections', (
    tester,
  ) async {
    final container = await show(tester, history: true, live: _records(1000));
    await tester.pump(const Duration(seconds: 3));
    expect(core.reads, 0);
    expect(container.exists(filteredConnectionsProvider), isFalse);
    container.read(requestsProvider.notifier).addRequest(_records(1).single);
    await tester.pump();
    await tester.pump();
    expect(find.text('host-0.example.test:443'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('switching scope pauses polling and resumes fresh sorted data', (
    tester,
  ) async {
    final container = await show(tester, live: _records(3));
    container.read(connectionsSortProvider.notifier).state =
        ConnectionsSortType.totalTraffic;
    await tester.pump();
    expect(
      tester
          .widgetList<TrackerInfoItem>(find.byType(TrackerInfoItem))
          .first
          .trackerInfo
          .id,
      'connection-2',
    );
    await tester.tap(find.text(appLocalizations.connectionDisabled));
    await tester.pump();
    final reads = core.reads;
    core.reply = jsonEncode({'connections': _records(4, tick: 1)});
    await tester.pump(const Duration(seconds: 3));
    expect(core.reads, reads);
    await tester.tap(find.text(appLocalizations.connection));
    await tester.pump();
    await tester.pump();
    expect(core.reads, reads + 1);
    expect(container.read(connectionsProvider), hasLength(4));
    expect(
      container
          .read(connectionsProvider)
          .every((item) => item.uploadSpeed == 0 && item.downloadSpeed == 0),
      isTrue,
      reason:
          'bytes accumulated while viewing history are not a one-second rate',
    );
    expect(
      tester
          .widgetList<TrackerInfoItem>(find.byType(TrackerInfoItem))
          .first
          .trackerInfo
          .id,
      'connection-3',
    );
    core.reply = jsonEncode({'connections': _records(4, tick: 2)});
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(container.read(connectionsProvider)[3].uploadSpeed, 3);
    expect(container.read(connectionsProvider)[3].downloadSpeed, 3);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reselecting the active scope preserves scroll and requests', (
    tester,
  ) async {
    final live = _records(40);
    await show(tester, live: live);
    final listScroll = find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    final position = tester.state<ScrollableState>(listScroll).position;
    await tester.drag(listScroll, const Offset(0, -500));
    await tester.pump();
    final offset = position.pixels;
    expect(offset, greaterThan(0));

    final reads = core.reads;
    await tester.tap(find.text(appLocalizations.connection));
    await tester.pump();
    expect(position.pixels, offset);
    expect(core.reads, reads);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reselecting history preserves the auto-scroll preference', (
    tester,
  ) async {
    await show(tester, history: true);
    final autoScroll = find.byTooltip(appLocalizations.autoScroll);
    await tester.tap(autoScroll);
    await tester.pump();
    IconButton autoScrollButton() => tester
        .widgetList<IconButton>(find.byType(IconButton))
        .singleWhere((button) => button.tooltip == appLocalizations.autoScroll);
    expect(autoScrollButton().isSelected, isTrue);

    await tester.tap(find.text(appLocalizations.connectionDisabled));
    await tester.pump();
    expect(autoScrollButton().isSelected, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('rapidly opening one connection creates only one detail page', (
    tester,
  ) async {
    final container = await show(tester, history: true);
    for (final record in _records(4)) {
      container.read(requestsProvider.notifier).addRequest(record);
    }
    await tester.pump();
    await tester.pump();
    final row = find.text('host-0.example.test:443');
    await tester.tap(row);
    await tester.tap(row, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(TrackerInfoDetailView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'returning from connection detail and DNS preserves the filtered row position',
    (tester) async {
      final container = await show(tester, history: true);
      for (final record in _records(40)) {
        container.read(requestsProvider.notifier).addRequest(record);
      }
      await tester.pump();
      await tester.tap(find.byTooltip(appLocalizations.search));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'host-');
      await tester.pump();
      await tester.tap(find.text('Example Node').first);
      await tester.pump();
      await tester.ensureVisible(find.text('UDP'));
      await tester.tap(find.text('UDP'));
      await tester.pump();

      final list = find.descendant(
        of: find.byType(ConnectionsView),
        matching: find.byType(ListView),
      );
      final scrollable = find.descendant(
        of: list,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      final target = find.text('host-39.example.test:443');
      await tester.scrollUntilVisible(target, 240, scrollable: scrollable);
      final position = tester.state<ScrollableState>(scrollable).position;
      final offset = position.pixels;
      expect(offset, greaterThan(0));
      expect(container.read(connectionsSearchProvider), 'host-');
      expect(container.read(connectionsKeywordsProvider), ['Example Node']);

      final readsBeforeDns = core.reads;
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.byType(TrackerInfoDetailView), findsOneWidget);
      await tester.tap(find.text(appLocalizations.safeReport));
      await tester.pumpAndSettle();
      expect(find.byType(GlassAlertDialog), findsWidgets);
      Navigator.of(tester.element(find.byType(GlassAlertDialog).last)).pop();
      await tester.pumpAndSettle();

      final dnsAction = find.byKey(const ValueKey('connection-dns-query'));
      await tester.scrollUntilVisible(dnsAction, 180);
      await tester.tap(dnsAction);
      await tester.pumpAndSettle();
      final dnsPage = find.byType(DnsQueriesView).last;
      expect(dnsPage, findsOneWidget);
      expect(
        tester.widget<DnsQueriesView>(dnsPage).initialName,
        'host-39.example.test',
      );
      expect(core.reads, readsBeforeDns);

      Navigator.of(tester.element(dnsPage)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(TrackerInfoDetailView), findsOneWidget);
      Navigator.of(tester.element(find.byType(TrackerInfoDetailView))).pop();
      await tester.pumpAndSettle();
      expect(position.pixels, offset);
      expect(container.read(connectionsSearchProvider), 'host-');
      expect(container.read(connectionsKeywordsProvider), ['Example Node']);
      expect(target, findsOneWidget);
      expect(core.reads, readsBeforeDns);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'active and all scopes preserve every sorting and protocol mode',
    (tester) async {
      final live = _records(4);
      final container = await show(tester, live: live);
      expect(container.exists(filteredConnectionHistoryProvider), isFalse);
      container.read(requestsProvider.notifier).addRequest(live.first);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text(appLocalizations.filterAll));
      await tester.pump();
      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.childrenDelegate.estimatedChildCount, 4);
      expect(
        tester
            .widgetList<TrackerInfoItem>(find.byType(TrackerInfoItem))
            .where((item) => item.trackerInfo.id == 'connection-0')
            .single
            .active,
        isFalse,
      );
      await tester.ensureVisible(find.text('UDP'));
      await tester.tap(find.text('UDP'));
      await tester.pump();
      expect(
        tester
            .widget<ListView>(find.byType(ListView))
            .childrenDelegate
            .estimatedChildCount,
        2,
      );
      var tick = 1;
      for (final (sort, expected) in [
        (ConnectionsSortType.defaultSort, ['connection-1', 'connection-3']),
        (ConnectionsSortType.creationTime, ['connection-3', 'connection-1']),
        (ConnectionsSortType.totalTraffic, ['connection-3', 'connection-1']),
        (ConnectionsSortType.realTimeSpeed, ['connection-3', 'connection-1']),
      ]) {
        core.reply = jsonEncode({'connections': _records(4, tick: tick++)});
        await tester.pump(const Duration(seconds: 1));
        container.read(connectionsSortProvider.notifier).state = sort;
        await tester.pump();
        expect(
          tester
              .widgetList<TrackerInfoItem>(find.byType(TrackerInfoItem))
              .map((item) => item.trackerInfo.id),
          expected,
        );
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a late active snapshot cannot publish after switching to history',
    (tester) async {
      final container = await show(tester, live: _records(2));
      final previous = container.read(connectionsProvider);
      final pending = Completer<String>();
      core.pending = pending.future;
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(appLocalizations.connectionDisabled));
      await tester.pump();
      pending.complete(jsonEncode({'connections': _records(3)}));
      await tester.pump();
      expect(container.read(connectionsProvider), same(previous));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a failed live request does not report a history refresh failure',
    (tester) async {
      await show(tester, live: _records(2));
      final pending = Completer<String>();
      core.pending = pending.future;
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(appLocalizations.connectionDisabled));
      await tester.pump();
      pending.completeError(StateError('synthetic IPC failure'));
      await tester.pump();
      expect(
        find.text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot),
        findsNothing,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a stale invisible result cannot cancel polling after window restore',
    (tester) async {
      final container = await show(
        tester,
        platform: 'windows',
        live: _records(2),
      );
      final initialReads = core.reads;
      final invisible = Completer<bool>();
      var visibilityCalls = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async {
          if (call.method == 'isVisible') {
            visibilityCalls++;
            if (visibilityCalls == 1) return invisible.future;
            return true;
          }
          return null;
        },
      );

      final listener = windowManager.listeners.single;
      listener.onWindowMinimize();
      await tester.pump();
      listener.onWindowRestore();
      await tester.pump();
      await tester.pump();
      expect(visibilityCalls, greaterThanOrEqualTo(2));

      invisible.complete(false);
      await tester.pump();
      core.reply = jsonEncode({'connections': _records(2, tick: 1)});
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(
        core.reads,
        greaterThan(initialReads + 1),
        reason: 'restoring the window must restart the periodic refresh',
      );
      expect(container.read(connectionsProvider), hasLength(2));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a stale visible result cannot restart polling after background entry',
    (tester) async {
      await show(tester, platform: 'windows', live: _records(2));
      final initialReads = core.reads;
      final visible = Completer<bool>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async {
          if (call.method == 'isVisible') return visible.future;
          return null;
        },
      );

      windowManager.listeners.single.onWindowMinimize();
      await tester.pump();
      globalState.backgroundMode.value = true;
      await tester.pump();

      visible.complete(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(
        core.reads,
        initialReads,
        reason:
            'a superseded visible result must not restart background polling',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a late active response after background restore cannot publish stale data',
    (tester) async {
      final container = await show(tester, live: _records(2));
      final previous = container.read(connectionsProvider);
      final pending = Completer<String>();
      core.pending = pending.future;
      await tester.pump(const Duration(seconds: 1));
      expect(core.reads, greaterThan(1));

      globalState.backgroundMode.value = true;
      await tester.pump();
      final next = Completer<String>();
      core.pending = next.future;
      globalState.backgroundMode.value = false;
      await tester.pump();
      await tester.pump();

      pending.complete(jsonEncode({'connections': _records(99)}));
      for (var i = 0; i < 10 && core.reads < 3; i++) {
        await tester.pump();
      }
      expect(core.reads, greaterThanOrEqualTo(3));
      expect(container.read(connectionsProvider), hasLength(2));

      next.complete(jsonEncode({'connections': _records(3)}));
      for (
        var i = 0;
        i < 20 && container.read(connectionsProvider).length != 3;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(container.read(connectionsProvider), hasLength(3));
      expect(container.read(connectionsProvider), isNot(same(previous)));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('twenty rapid background restore cycles keep one refresh chain', (
    tester,
  ) async {
    final container = await show(tester, live: _records(2));
    for (var cycle = 0; cycle < 20; cycle++) {
      globalState.backgroundMode.value = true;
      await tester.pump();
      final hiddenReads = core.reads;
      await tester.pump(const Duration(seconds: 2));
      expect(core.reads, hiddenReads);

      globalState.backgroundMode.value = false;
      await tester.pump();
      await tester.pump();
      expect(core.reads, hiddenReads + 1);
      expect(
        container
            .read(connectionsProvider)
            .every((item) => item.uploadSpeed == 0 && item.downloadSpeed == 0),
        isTrue,
      );
    }
    globalState.backgroundMode.value = true;
    await tester.pump();
    final stoppedReads = core.reads;
    await tester.pump(const Duration(seconds: 2));
    expect(core.reads, stoppedReads);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a late active error after background restore cannot report stale failure',
    (tester) async {
      final container = await show(tester, live: _records(2));
      final pending = Completer<String>();
      core.pending = pending.future;
      await tester.pump(const Duration(seconds: 1));
      expect(core.reads, greaterThan(1));

      globalState.backgroundMode.value = true;
      await tester.pump();
      final next = Completer<String>();
      core.pending = next.future;
      globalState.backgroundMode.value = false;
      await tester.pump();
      await tester.pump();

      pending.completeError(StateError('stale IPC failure'));
      for (var i = 0; i < 10 && core.reads < 3; i++) {
        await tester.pump();
      }
      expect(core.reads, greaterThanOrEqualTo(3));
      expect(container.read(connectionsProvider), hasLength(2));

      next.complete(jsonEncode({'connections': _records(3)}));
      for (
        var i = 0;
        i < 20 && container.read(connectionsProvider).length != 3;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(container.read(connectionsProvider), hasLength(3));
      expect(
        find.text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot),
        findsNothing,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'the current queued refresh reports its failure and can be retried',
    (tester) async {
      final container = await show(tester, live: _records(2));
      final previous = container.read(connectionsProvider);
      final requestA = Completer<String>();
      core.pending = requestA.future;
      await tester.pump(const Duration(seconds: 1));

      globalState.backgroundMode.value = true;
      await tester.pump();
      final requestB = Completer<String>();
      core.pending = requestB.future;
      globalState.backgroundMode.value = false;
      await tester.pump();
      await tester.pump();

      requestA.complete(jsonEncode({'connections': _records(99)}));
      await tester.pump();
      for (var i = 0; i < 20 && core.reads < 3; i++) {
        await tester.pump();
      }
      expect(core.reads, greaterThanOrEqualTo(3));
      requestB.completeError(StateError('current IPC failure'));
      for (
        var i = 0;
        i < 20 &&
            find
                .text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot)
                .evaluate()
                .isEmpty;
        i++
      ) {
        await tester.pump();
      }

      expect(container.read(connectionsProvider), same(previous));
      expect(
        find.text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);

      core.pending = null;
      core.reply = jsonEncode({'connections': _records(3)});
      await tester.tap(find.text(appLocalizations.retry));
      await tester.pump();
      await tester.pump();
      expect(container.read(connectionsProvider), hasLength(3));
      expect(
        find.text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot),
        findsNothing,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'an empty snapshot clears loading for queued success and failure',
    (tester) async {
      for (final fail in [false, true]) {
        core.pending = null;
        core.reply = '{"connections":[]}';
        globalState.backgroundMode.value = false;
        await tester.pumpWidget(const SizedBox());
        await tester.pump();

        await show(tester);
        final expectedReads = core.reads + 2;
        final requestA = Completer<String>();
        core.pending = requestA.future;
        await tester.pump(const Duration(seconds: 1));

        globalState.backgroundMode.value = true;
        await tester.pump();
        final requestB = Completer<String>();
        core.pending = requestB.future;
        globalState.backgroundMode.value = false;
        await tester.pump();
        await tester.pump();
        requestA.complete('{"connections":[]}');
        await tester.pump();
        for (var i = 0; i < 20 && core.reads < expectedReads; i++) {
          await tester.pump();
        }
        expect(core.reads, greaterThanOrEqualTo(expectedReads));
        if (fail) {
          requestB.completeError(StateError('empty current IPC failure'));
        } else {
          requestB.complete('{"connections":[]}');
        }
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(
          find.text(appLocalizations.uiRefreshFailedShowingTheLastSnapshot),
          fail ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final platform in ['windows', 'android', 'macos', 'linux']) {
    testWidgets(
      'background and history transitions preserve polling on $platform',
      (tester) async {
        final container = await show(
          tester,
          live: _records(2),
          platform: platform,
          brightness: platform == 'android' || platform == 'linux'
              ? Brightness.dark
              : Brightness.light,
        );
        final reads = core.reads;
        globalState.backgroundMode.value = true;
        await tester.pump();
        core.reply = jsonEncode({'connections': _records(2, tick: 100)});
        await tester.pump(const Duration(seconds: 3));
        expect(core.reads, reads);
        globalState.backgroundMode.value = false;
        await tester.pump();
        await tester.pump();
        expect(core.reads, reads + 1);
        expect(container.read(connectionsProvider)[1].uploadSpeed, 0);
        await tester.tap(find.text(appLocalizations.connectionDisabled));
        await tester.pump();
        globalState.backgroundMode.value = true;
        await tester.pump();
        globalState.backgroundMode.value = false;
        await tester.pump(const Duration(seconds: 3));
        expect(core.reads, reads + 1);
        container
            .read(requestsProvider.notifier)
            .addRequest(_records(1).single);
        container.read(connectionsSearchProvider.notifier).state = 'HOST-0';
        await tester.pump();
        await tester.pump();
        expect(find.text('host-0.example.test:443'), findsOneWidget);
        await capturePhasePage(tester, 'connections-$platform-history');
        await tester.tap(find.byTooltip(appLocalizations.clear));
        await tester.pump();
        expect(find.byType(TrackerInfoItem), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        expect(core.reads, reads + 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  if (Platform.environment['FLUXORA_CONNECTION_BENCH'] == '1') {
    for (final platform in ['windows', 'android']) {
      for (final count in [1000, 10000]) {
        for (final history in [false, true]) {
          testWidgets('benchmark $platform $count history=$history', (
            tester,
          ) async {
            final snapshots = [
              for (var tick = 0; tick < 24; tick++)
                jsonEncode({'connections': _records(count, tick: tick)}),
            ];
            globalState.appState = globalState.appState.copyWith(
              requests: FixedList(256, list: _records(256)),
            );
            final container = await show(
              tester,
              platform: platform,
              history: history,
              live: _records(count),
            );
            container.read(connectionsSortProvider.notifier).state =
                ConnectionsSortType.totalTraffic;
            await tester.pump();
            final samples = <int>[];
            for (var i = 0; i < snapshots.length; i++) {
              core.reply = snapshots[i];
              final clock = Stopwatch()..start();
              await tester.pump(const Duration(seconds: 1));
              await tester.pump();
              clock.stop();
              if (i >= 4) samples.add(clock.elapsedMicroseconds);
            }
            final scrollSamples = <int>[];
            // The page also has horizontal chip scrollers. Target the vertical
            // connection list and assert movement so a no-op cannot look fast.
            final scrollable = find.descendant(
              of: find.byType(ListView),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              ),
            );
            final position = tester.state<ScrollableState>(scrollable).position;
            final initialOffset = position.pixels;
            for (var i = 0; i < 20; i++) {
              final clock = Stopwatch()..start();
              await tester.drag(scrollable, const Offset(0, -150));
              await tester.pump();
              clock.stop();
              scrollSamples.add(clock.elapsedMicroseconds);
            }
            expect(position.pixels, greaterThan(initialOffset + 1000));
            expect(
              find.byType(TrackerInfoItem).evaluate().length,
              lessThan(25),
            );
            expect(tester.takeException(), isNull);
            await capturePhasePage(
              tester,
              'connections-$platform-$count-${history ? 'history' : 'active'}',
            );
            Map<String, Object> stats(List<int> values) {
              final sorted = values.toList()..sort();
              return {
                'median_us': sorted[sorted.length ~/ 2],
                'p95_us': sorted[(sorted.length * .95).ceil() - 1],
                'samples_us': values,
              };
            }

            final row = {
              'mode': 'Windows Flutter test JIT; synthetic IPC; not device FPS',
              'layout': platform,
              'records': count,
              'history': history,
              'refresh': stats(samples),
              'scroll': stats(scrollSamples),
              'ipc_reads': core.reads,
              'scroll_offset': position.pixels,
            };
            final output =
                Platform.environment['FLUXORA_CONNECTION_BENCH_OUTPUT'];
            if (output != null) {
              File(output).writeAsStringSync(
                '${jsonEncode(row)}\n',
                mode: FileMode.append,
              );
            }
            // ignore: avoid_print
            print(jsonEncode(row));
            await tester.pumpWidget(const SizedBox());
          });
        }
      }
    }
  }
}
