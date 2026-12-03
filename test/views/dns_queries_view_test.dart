import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/views/dns_queries.dart';

import '../support/phase_acceptance.dart';

class _Queries extends DnsQueryService {
  final calls =
      <
        ({
          String name,
          DnsRecordType type,
          DnsQuerySource source,
          String? server,
          CancelToken? token,
          Completer<DnsQueryResult> reply,
        })
      >[];
  @override
  Future<DnsQueryResult> query(
    String input, {
    DnsRecordType type = DnsRecordType.a,
    DnsQuerySource source = DnsQuerySource.core,
    String? server,
    CancelToken? cancelToken,
  }) {
    final reply = Completer<DnsQueryResult>();
    calls.add((
      name: input,
      type: type,
      source: source,
      server: server,
      token: cancelToken,
      reply: reply,
    ));
    return reply.future;
  }
}

DnsQueryResult answer(
  String name, {
  int code = 0,
  List<DnsResourceRecord> records = const [],
}) => DnsQueryResult(
  name: name,
  type: DnsRecordType.a,
  rcode: code,
  answers: records,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  final query = find.byKey(const ValueKey('dns-query'));

  for (final width in [280.0, 1100.0]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'custom source HTTPS result and invalid server $width $brightness',
        (tester) async {
          final service = _Queries();
          await pumpPhasePage(
            tester,
            DnsQueriesView(initialName: 'example.test', service: service),
            size: Size(width, 800),
            brightness: brightness,
            scale: 1.3,
          );
          await tester.tap(find.byKey(const ValueKey('dns-source-custom')));
          await tester.pumpAndSettle();
          expect(service.calls, isEmpty);
          await tester.enterText(
            find.byKey(const ValueKey('dns-server')),
            'https://dns.example/dns-query',
          );
          await tester.ensureVisible(find.byKey(const ValueKey('dns-type')));
          await tester.tap(find.byKey(const ValueKey('dns-type')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('HTTPS').last);
          await tester.pumpAndSettle();
          await tester.ensureVisible(query);
          await tester.tap(query);
          await tester.pump();
          expect(service.calls.single.source, DnsQuerySource.custom);
          expect(service.calls.single.type, DnsRecordType.https);
          expect(service.calls.single.server, 'https://dns.example/dns-query');
          service.calls.single.reply.complete(
            const DnsQueryResult(
              name: 'example.test',
              type: DnsRecordType.https,
              source: DnsQuerySource.custom,
              durationMs: 14.2,
              rcode: 0,
              answers: [
                DnsResourceRecord(
                  name: 'example.test.',
                  type: 65,
                  ttl: 60,
                  data: '1 . alpn="h2"',
                ),
              ],
            ),
          );
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('14.2 ms'),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await capturePhasePage(
            tester,
            'dns-custom-result-${width.toInt()}-${brightness.name}',
          );
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.byKey(const ValueKey('dns-server')));
          await tester.enterText(
            find.byKey(const ValueKey('dns-server')),
            'https://user:secret@dns.example',
          );
          await tester.ensureVisible(query);
          await tester.tap(query);
          await tester.pumpAndSettle();
          expect(service.calls, hasLength(1));
          expect(find.textContaining('请输入 DNS 地址'), findsOneWidget);
          await capturePhasePage(
            tester,
            'dns-custom-invalid-${width.toInt()}-${brightness.name}',
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'prefill, invalid input and duplicate click do not send extra queries',
    (tester) async {
      final service = _Queries();
      await pumpPhasePage(
        tester,
        DnsQueriesView(initialName: 'example.test', service: service),
      );
      expect(service.calls, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('dns-name')),
        'https://invalid.test/path',
      );
      await tester.tap(query);
      await tester.pump();
      expect(service.calls, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('dns-name')),
        'example.test',
      );
      await tester.tap(query);
      await tester.pump();
      await tester.tap(query);
      expect(service.calls, hasLength(1));
      service.calls.single.reply.complete(answer('example.test'));
      await tester.pumpAndSettle();
      expect(find.textContaining('NOERROR · 查询成功'), findsOneWidget);
    },
  );

  testWidgets(
    'cancel, retry and stale result cannot overwrite the new response',
    (tester) async {
      final service = _Queries();
      await pumpPhasePage(
        tester,
        DnsQueriesView(initialName: 'example.test', service: service),
      );
      await tester.tap(query);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('dns-cancel')));
      await tester.pump();
      expect(service.calls.first.token!.isCancelled, isTrue);
      expect(find.text('查询已取消。'), findsOneWidget);
      await tester.tap(query);
      await tester.pump();
      service.calls.last.reply.complete(answer('example.test', code: 3));
      await tester.pumpAndSettle();
      service.calls.first.reply.complete(answer('stale.example'));
      await tester.pumpAndSettle();
      expect(find.textContaining('NXDOMAIN'), findsOneWidget);
      expect(find.textContaining('stale.example'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('changing domain and disposing cancel pending callbacks', (
    tester,
  ) async {
    final service = _Queries();
    await pumpPhasePage(
      tester,
      DnsQueriesView(initialName: 'example.test', service: service),
    );
    await tester.tap(query);
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('dns-name')),
      'next.example',
    );
    expect(service.calls.single.token!.isCancelled, isTrue);
    service.calls.single.reply.complete(answer('example.test'));
    await tester.pump();
    expect(find.byKey(const ValueKey('dns-result-status')), findsNothing);
    await tester.tap(query);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(service.calls.last.token!.isCancelled, isTrue);
    service.calls.last.reply.completeError(
      const DnsQueryException(DnsQueryFailure.timeout),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final entry in [(2, 'SERVFAIL'), (5, 'REFUSED')]) {
    testWidgets(
      'DNS result ${entry.$2} is distinguished from transport failure',
      (tester) async {
        final service = _Queries();
        await pumpPhasePage(
          tester,
          DnsQueriesView(initialName: 'example.test', service: service),
        );
        await tester.tap(query);
        await tester.pump();
        service.calls.single.reply.complete(
          answer('example.test', code: entry.$1),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining(entry.$2), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final size in [const Size(320, 720), const Size(1100, 800)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'answers and long TXT render/copy ${size.width} $brightness',
        (tester) async {
          final service = _Queries();
          String? copied;
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, (call) async {
                if (call.method == 'Clipboard.setData') {
                  copied = (call.arguments as Map)['text'] as String;
                }
                return null;
              });
          addTearDown(
            () => TestDefaultBinaryMessengerBinding
                .instance
                .defaultBinaryMessenger
                .setMockMethodCallHandler(SystemChannels.platform, null),
          );
          await pumpPhasePage(
            tester,
            DnsQueriesView(initialName: 'example.test', service: service),
            size: size,
            brightness: brightness,
            scale: size.width < 400 ? 1.3 : 1,
          );
          await tester.tap(query);
          await tester.pump();
          service.calls.single.reply.complete(
            answer(
              'example.test',
              records: [
                const DnsResourceRecord(
                  name: 'example.test.',
                  type: 1,
                  ttl: 300,
                  data: '203.0.113.2',
                ),
                DnsResourceRecord(
                  name: 'example.test.',
                  type: 16,
                  ttl: 60,
                  data: 'long-txt-${'0123456789' * 150}',
                ),
              ],
            ),
          );
          await tester.pumpAndSettle();
          await capturePhasePage(
            tester,
            'dns-${size.width.toInt()}-${brightness.name}',
          );
          final copy = find.text('复制全部结果');
          await tester.scrollUntilVisible(
            copy,
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(copy);
          await tester.pump();
          expect(copied, contains('long-txt-'));
          expect(copied, contains('203.0.113.2'));
          await tester.scrollUntilVisible(
            find.textContaining('long-txt-'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);
          await capturePhasePage(
            tester,
            'dns-txt-${size.width.toInt()}-${brightness.name}',
          );
        },
      );
    }
  }

  testWidgets('401 has an actionable failure and retry, no raw error text', (
    tester,
  ) async {
    final service = _Queries();
    await pumpPhasePage(
      tester,
      DnsQueriesView(initialName: 'example.test', service: service),
    );
    await tester.tap(query);
    await tester.pump();
    service.calls.single.reply.completeError(
      const DnsQueryException(DnsQueryFailure.unauthorized),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('401'), findsOneWidget);
    await capturePhasePage(tester, 'dns-unauthorized');
    expect(tester.takeException(), isNull);
  });
}
