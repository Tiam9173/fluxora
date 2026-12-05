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
  @override
  DnsQuerySource get preferredSource => DnsQuerySource.core;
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

  for (final (width, brightness) in [
    (390.0, Brightness.light),
    (280.0, Brightness.dark),
    (1100.0, Brightness.light),
    (1100.0, Brightness.dark),
  ]) {
    testWidgets(
      'large EDNS padding stays behind protocol details and addresses lead $width $brightness',
      (tester) async {
        final service = _Queries();
        await pumpPhasePage(
          tester,
          DnsQueriesView(initialName: 'telegram.com', service: service),
          size: Size(width, 844),
          brightness: brightness,
          scale: width == 280 ? 1.3 : 1,
        );
        await tester.ensureVisible(query);
        await tester.pumpAndSettle();
        await tester.tap(query);
        await tester.pump();
        service.calls.single.reply.complete(
          DnsQueryResult(
            name: 'telegram.com',
            type: DnsRecordType.a,
            rcode: 0,
            durationMs: 35,
            answers: const [
              DnsResourceRecord(
                name: 'telegram.com.',
                type: 1,
                ttl: 3600,
                data: '140.248.166.62',
              ),
            ],
            additional: [
              DnsResourceRecord(
                name: '.',
                type: 41,
                ttl: 0,
                data:
                    '; EDNS: version 0; flags:; udp: 512\n; PADDING: ${'0' * 16000}',
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('140.248.166.62'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('PADDING'), findsNothing);
        expect(find.text('缓存 1 小时'), findsOneWidget);
        expect(find.text('IP 信息'), findsOneWidget);
        await tester.pumpAndSettle();
        await capturePhasePage(
          tester,
          'dns-readable-ip-${width.toInt()}-${brightness.name}',
        );
        await tester.scrollUntilVisible(
          find.text('协议详情'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('协议详情'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('协议详情'));
        await tester.pumpAndSettle();
        expect(find.textContaining('PADDING'), findsOneWidget);
        expect(find.textContaining('填充 8000 字节'), findsOneWidget);
        expect(find.textContaining('0' * 200), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.textContaining('PADDING'));
        await tester.pumpAndSettle();
        await capturePhasePage(
          tester,
          'dns-protocol-details-${width.toInt()}-${brightness.name}',
        );
      },
    );
  }

  testWidgets(
    'core not ready offers a system address query without starting service',
    (tester) async {
      final service = _Queries();
      final results = <DnsQueryResult>[];
      var failures = 0;
      await pumpPhasePage(
        tester,
        DnsQueriesView(
          initialName: 'example.test',
          service: service,
          onResult: results.add,
          onFailure: () => failures++,
        ),
      );
      await tester.tap(query);
      await tester.pump();
      service.calls.single.reply.completeError(
        const DnsQueryException(DnsQueryFailure.coreNotReady),
      );
      await tester.pumpAndSettle();
      expect(failures, 1);
      expect(results, isEmpty);
      await tester.scrollUntilVisible(
        find.text('用系统查询地址'),
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('用系统查询地址'));
      await tester.pump();
      expect(service.calls.last.source, DnsQuerySource.system);
      service.calls.last.reply.complete(
        const DnsQueryResult(
          name: 'example.test',
          type: DnsRecordType.a,
          rcode: null,
          source: DnsQuerySource.system,
          answers: [
            DnsResourceRecord(name: 'example.test', type: 1, data: '192.0.2.1'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('查询完成'), findsOneWidget);
      expect(results.single.source, DnsQuerySource.system);
      expect(find.textContaining('NOERROR'), findsNothing);
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'dns-system-address-result');
    },
  );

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
          await tester.ensureVisible(
            find.byKey(const ValueKey('dns-type-https')),
          );
          await tester.tap(find.byKey(const ValueKey('dns-type-https')));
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
      expect(find.textContaining('DNS 已响应，但没有此类型的记录'), findsOneWidget);
    },
  );

  testWidgets(
    'cancel, retry and stale result cannot overwrite the new response',
    (tester) async {
      final service = _Queries();
      final results = <DnsQueryResult>[];
      await pumpPhasePage(
        tester,
        DnsQueriesView(
          initialName: 'example.test',
          service: service,
          onResult: results.add,
        ),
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
      expect(results, hasLength(1));
      expect(results.single.rcode, 3);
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
          await tester.ensureVisible(copy);
          await tester.pumpAndSettle();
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
