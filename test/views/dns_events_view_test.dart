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
  @override
  Future<DnsEventSnapshot> history({
    bool? enabled,
    bool clear = false,
    CancelToken? cancelToken,
  }) async {
    calls.add((enabled: enabled, clear: clear, token: cancelToken));
    if (enabled == false) {
      return const DnsEventSnapshot(enabled: false, capacity: 300, events: []);
    }
    if (failure != null) throw DnsQueryException(failure!);
    if (pending != null) return pending!.future;
    return DnsEventSnapshot(
      enabled: enabled ?? false,
      capacity: 300,
      events: clear
          ? []
          : [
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
    expect(service.calls, isEmpty);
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
          expect(service.calls.single.enabled, true);
          await tester.tap(find.text('暂停记录'));
          await tester.pumpAndSettle();
          expect(service.calls.last.enabled, false);
          final stoppedCount = service.calls.length;
          await tester.pump(const Duration(seconds: 4));
          expect(service.calls.length, stoppedCount);
          await tester.tap(find.widgetWithText(ChoiceChip, '失败'));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -200),
          );
          await tester.pumpAndSettle();
          expect(find.text('failed.example.test.'), findsOneWidget);
          expect(find.text('cached.example.test.'), findsNothing);
          expect(tester.takeException(), isNull);
          await capturePhasePage(
            tester,
            'dns-events-failure-${size.width.toInt()}-${brightness.name}',
          );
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

  testWidgets('leaving history cancels pending snapshot and stops capture', (
    tester,
  ) async {
    final service = _History()..pending = Completer<DnsEventSnapshot>();
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pump();
    final token = service.calls.single.token!;
    await tester.tap(find.text('主动查询'));
    await tester.pumpAndSettle();
    expect(token.isCancelled, true);
    expect(service.calls.last.enabled, false);
    service.pending!.complete(
      const DnsEventSnapshot(enabled: true, capacity: 300, events: []),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported core stops following and exposes retry', (
    tester,
  ) async {
    final service = _History()..failure = DnsQueryFailure.unsupported;
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    expect(find.textContaining('请更新到配套版本'), findsOneWidget);
    expect(find.text('开始记录'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(2));
  });

  testWidgets('background and covered route pause without automatic restart', (
    tester,
  ) async {
    final service = _History();
    await show(tester, service);
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(service.calls.last.enabled, false);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(2));
    await tester.tap(find.text('开始记录'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(DnsQueriesView));
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Covered route')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(service.calls.last.enabled, false);
    final count = service.calls.length;
    Navigator.of(tester.element(find.text('Covered route'))).pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(service.calls, hasLength(count));
    expect(find.text('开始记录'), findsOneWidget);
  });
}
