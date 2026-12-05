import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';

class _History extends DnsQueryService {
  final calls = <({bool? enabled, bool clear, CancelToken? token})>[];
  Completer<DnsEventSnapshot>? pending;
  DnsQueryFailure? failure;
  var recording = false;
  var hasEvents = false;
  List<DnsQueryEvent>? events;
  @override
  Future<DnsEventSnapshot> history({
    bool? enabled,
    bool clear = false,
    CancelToken? cancelToken,
  }) async {
    calls.add((enabled: enabled, clear: clear, token: cancelToken));
    if (failure != null) throw DnsQueryException(failure!);
    if (enabled != null) recording = enabled;
    if (enabled == true) hasEvents = true;
    if (clear) hasEvents = false;
    if (pending != null) return pending!.future;
    return DnsEventSnapshot(
      enabled: recording,
      capacity: 300,
      events: !hasEvents
          ? []
          : events ??
                [
                  DnsQueryEvent(
                    id: 2,
                    time: DateTime(2026, 12, 2, 12),
                    name: 'cached.example.test.',
                    type: 1,
                    mode: 'raw',
                    durationMs: 0.1,
                    rcode: 0,
                    answers: 1,
                    addresses: const ['192.0.2.1'],
                    cacheHit: true,
                  ),
                  DnsQueryEvent(
                    id: 1,
                    time: DateTime(2026, 12, 2, 12),
                    name: 'failed.example.test.',
                    type: 28,
                    mode: 'raw',
                    durationMs: 5000,
                    rcode: 2,
                    answers: 0,
                    addresses: const [],
                    failure: 'timeout',
                  ),
                ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  Future<void> show(
    WidgetTester tester,
    _History service, {
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
  }) async {
    await pumpPhasePage(
      tester,
      DnsQueriesView(service: service),
      size: size,
      brightness: brightness,
      scale: 1.3,
    );
    await tester.tap(find.text('查询记录'));
    await tester.pumpAndSettle();
    expect(service.calls.single.enabled, isNull);
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('transient history failure recovers without changing recording', (
    tester,
  ) async {
    final service = _History()..recording = true;
    await show(tester, service);
    service.failure = DnsQueryFailure.timeout;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('读取超时'), findsOneWidget);
    final failedCalls = service.calls.length;
    service.failure = null;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(service.calls.length, greaterThan(failedCalls));
    expect(find.text('暂停记录'), findsOneWidget);
    expect(service.calls.every((call) => call.enabled == null), isTrue);
    expect(service.recording, isTrue);

    service.failure = DnsQueryFailure.network;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('主动查询'));
    await tester.pumpAndSettle();
    final hiddenCalls = service.calls.length;
    await tester.pump(const Duration(seconds: 20));
    expect(service.calls.length, hiddenCalls);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('freezing the view keeps recording and refresh resumes once', (
    tester,
  ) async {
    final service = _History();
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dns-events-follow')));
    await tester.pumpAndSettle();
    final reads = service.calls.length;
    service.hasEvents = false;
    await tester.pump(const Duration(seconds: 20));
    expect(service.calls.length, reads);
    expect(service.recording, true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(service.calls.length, reads);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(service.calls.where((call) => call.enabled == false), isEmpty);
    await capturePhasePage(tester, 'dns-history-frozen-mobile');
    await tester.tap(find.text('恢复刷新'));
    await tester.pumpAndSettle();
    expect(service.calls.length, reads + 1);
    expect(find.text('0 / 0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(service.calls.length, reads + 2);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in [const Size(280, 640), const Size(1100, 800)]) {
    testWidgets(
      'type source filtering ordering and unknown details at ${size.width}',
      (tester) async {
        final service = _History()..hasEvents = true;
        service.events = [
          DnsQueryEvent(
            id: 1,
            time: DateTime(2026, 12, 2, 11),
            name: 'old.example.test.',
            type: 1,
            mode: 'raw',
            durationMs: 20,
            rcode: 0,
            answers: 1,
            addresses: const ['192.0.2.1'],
            cacheHit: false,
          ),
          DnsQueryEvent(
            id: 2,
            time: DateTime(2026, 12, 2, 12),
            name: 'new.example.test.',
            type: 28,
            mode: 'fakeip',
            durationMs: 0.1,
            rcode: 0,
            answers: 1,
            addresses: const ['2001:db8::1'],
          ),
        ];
        await show(tester, service, size: size);
        await reveal(tester, find.text('new.example.test.'));
        expect(
          find.byKey(const ValueKey('dns-event-table-2')),
          size.width == 1100 ? findsOneWidget : findsNothing,
        );
        await capturePhasePage(
          tester,
          'dns-history-layout-${size.width.toInt()}',
        );
        expect(find.text('上游 DNS：未提供'), findsNothing);
        await tester.tap(find.text('new.example.test.'));
        await tester.pumpAndSettle();
        expect(find.text('上游 DNS：未提供'), findsOneWidget);
        expect(find.text('发起来源：未提供'), findsOneWidget);
        expect(find.text('缓存: 未提供'), findsOneWidget);
        await tester.tap(find.text(appLocalizations.close));
        await tester.pumpAndSettle();
        final type = find.byKey(const ValueKey('dns-events-type'));
        await tester.ensureVisible(type);
        await tester.pumpAndSettle();
        await tester.tap(type);
        await tester.pumpAndSettle();
        await tester.tap(find.text('AAAA').last);
        await tester.pumpAndSettle();
        expect(find.text('1 / 2'), findsOneWidget);
        final source = find.byKey(const ValueKey('dns-events-source'));
        await tester.tap(source);
        await tester.pumpAndSettle();
        await tester.tap(find.text('解析器').last);
        await tester.pumpAndSettle();
        expect(find.text('0 / 2'), findsOneWidget);
        await tester.tap(source);
        await tester.pumpAndSettle();
        await tester.tap(find.text('全部来源').last);
        await tester.pumpAndSettle();
        await tester.tap(type);
        await tester.pumpAndSettle();
        await tester.tap(find.text('全部类型').last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('dns-events-order')));
        await tester.pumpAndSettle();
        await reveal(tester, find.text('old.example.test.'));
        final oldRow = find.ancestor(
          of: find.text('old.example.test.'),
          matching: find.byKey(const ValueKey(1)),
        );
        expect(oldRow, findsOneWidget);
        if (size.width == 1100) {
          expect(
            tester.getTopLeft(find.text('old.example.test.')).dy,
            lessThan(tester.getTopLeft(find.text('new.example.test.')).dy),
          );
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final size in [const Size(280, 640), const Size(1100, 800)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'history records filters pauses clears ${size.width} $brightness',
        (tester) async {
          final service = _History();
          await show(tester, service, size: size, brightness: brightness);
          await capturePhasePage(
            tester,
            'dns-events-empty-${size.width.toInt()}-${brightness.name}',
          );
          await tester.tap(find.byKey(const ValueKey('dns-events-record')));
          await tester.pumpAndSettle();
          expect(service.calls.last.enabled, true);
          await tester.tap(find.text('暂停记录'));
          await tester.pumpAndSettle();
          expect(service.calls.last.enabled, false);
          final stoppedCount = service.calls.length;
          await tester.pump(const Duration(seconds: 4));
          expect(service.calls.length, stoppedCount);
          await tester.ensureVisible(find.widgetWithText(ChoiceChip, '失败'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(ChoiceChip, '失败'));
          await tester.pumpAndSettle();
          await reveal(tester, find.text('failed.example.test.'));
          expect(find.text('failed.example.test.'), findsOneWidget);
          expect(find.text('cached.example.test.'), findsNothing);
          expect(tester.takeException(), isNull);
          await capturePhasePage(
            tester,
            'dns-events-failure-${size.width.toInt()}-${brightness.name}',
          );
          await tester.tap(find.text('failed.example.test.'));
          await tester.pumpAndSettle();
          expect(find.text('解析超时'), findsOneWidget);
          await capturePhasePage(
            tester,
            'dns-event-detail-${size.width.toInt()}-${brightness.name}',
          );
          expect(tester.takeException(), isNull);
          await tester.tap(find.text(appLocalizations.close));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, 700),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(appLocalizations.clear));
          await tester.pumpAndSettle();
          expect(service.calls.last.clear, true);
          expect(find.text('0 / 0'), findsOneWidget);
        },
      );
    }
  }

  testWidgets('leaving history cancels snapshot but keeps core recording', (
    tester,
  ) async {
    final service = _History();
    await show(tester, service);
    service.pending = Completer<DnsEventSnapshot>();
    await tester.tap(find.text('开始记录'));
    await tester.pump();
    final token = service.calls.last.token!;
    await tester.tap(find.text('主动查询'));
    await tester.pumpAndSettle();
    expect(token.isCancelled, true);
    expect(service.recording, true);
    expect(service.calls.where((call) => call.enabled == false), isEmpty);
    service.pending!.complete(
      const DnsEventSnapshot(enabled: true, capacity: 300, events: []),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(2));
    service.pending = null;
    await tester.tap(find.text('查询记录'));
    await tester.pumpAndSettle();
    expect(service.calls.last.enabled, isNull);
    expect(find.text('暂停记录'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported core stops following and exposes retry', (
    tester,
  ) async {
    final service = _History()..failure = DnsQueryFailure.unsupported;
    await show(tester, service);
    expect(find.textContaining('请更新到配套版本'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(1));
  });

  testWidgets('background and covered route pause refresh only', (
    tester,
  ) async {
    final service = _History();
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    final backgroundCount = service.calls.length;
    await tester.pump(const Duration(seconds: 30));
    expect(service.calls.length, backgroundCount);
    expect(service.recording, true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(service.calls.last.enabled, isNull);
    expect(find.text('暂停记录'), findsOneWidget);
    final context = tester.element(find.byType(DnsQueriesView));
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Covered route')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final count = service.calls.length;
    await tester.pump(const Duration(seconds: 30));
    expect(service.calls.length, count);
    expect(service.recording, true);
    Navigator.of(tester.element(find.text('Covered route'))).pop();
    await tester.pumpAndSettle();
    expect(service.calls.length, greaterThan(count));
    expect(service.calls.where((call) => call.enabled == true), hasLength(1));
    expect(service.calls.where((call) => call.enabled == false), isEmpty);
    expect(find.text('暂停记录'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('read failure never sends pause and restart reads actual state', (
    tester,
  ) async {
    final service = _History();
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    service.failure = DnsQueryFailure.timeout;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(service.recording, true);
    expect(find.textContaining('状态暂不可用'), findsOneWidget);
    expect(service.calls.where((call) => call.enabled == false), isEmpty);
    service.failure = null;
    service.recording = false; // A new core session starts with recording off.
    await tester.tap(find.byTooltip(appLocalizations.refresh));
    await tester.pumpAndSettle();
    expect(find.text('开始记录'), findsOneWidget);
    expect(service.calls.where((call) => call.enabled == true), hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
}
