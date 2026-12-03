import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/views/profiles/config_review.dart';
import 'package:fluxora/widgets/chip.dart';

import '../support/phase_acceptance.dart';

class _Queries extends DnsQueryService {
  @override
  DnsQuerySource get preferredSource => DnsQuerySource.core;
  final replies = <Completer<DnsQueryResult>>[];
  final tokens = <CancelToken?>[];
  final types = <DnsRecordType>[];
  @override
  Future<DnsQueryResult> query(
    String input, {
    DnsRecordType type = DnsRecordType.a,
    DnsQuerySource source = DnsQuerySource.core,
    String? server,
    CancelToken? cancelToken,
  }) {
    types.add(type);
    tokens.add(cancelToken);
    final reply = Completer<DnsQueryResult>();
    replies.add(reply);
    return reply.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  tearDown(() => System.platformOverride = null);

  for (final width in [280.0, 320.0, 390.0]) {
    testWidgets('capsule Android keyboard and route back at $width', (
      tester,
    ) async {
      System.platformOverride = 'android';
      final service = _Queries();
      await pumpPhasePage(
        tester,
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('DNS')),
                  body: DnsQueriesView(
                    initialName: 'example.test',
                    service: service,
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
        size: Size(width, 844),
        scale: 1.4,
        platform: TargetPlatform.android,
        viewInsets: const EdgeInsets.only(bottom: 280),
        safePadding: const EdgeInsets.only(bottom: 24),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dns-name')));
      await tester.enterText(
        find.byKey(const ValueKey('dns-name')),
        'example.test',
      );
      final query = find.byKey(const ValueKey('dns-query'));
      await tester.ensureVisible(query);
      await tester.pumpAndSettle();
      expect(query.hitTestable(), findsOneWidget);
      await capturePhasePage(tester, 'android-keyboard-${width.toInt()}');
      await tester.tap(query);
      await tester.pump();
      expect(service.replies, hasLength(1));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(service.tokens.single!.isCancelled, isTrue);
      service.replies.single.completeError(
        const DnsQueryException(DnsQueryFailure.timeout),
      );
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('查询失败'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('capsule DNS and preflight $platform $brightness', (
        tester,
      ) async {
        System.platformOverride = platform.name.toLowerCase();
        final mobile = platform == TargetPlatform.android;
        final size = Size(
          mobile
              ? (brightness == Brightness.dark ? 280 : 390)
              : (brightness == Brightness.dark ? 800 : 1100),
          844,
        );
        final service = _Queries();
        final query = find.byKey(const ValueKey('dns-query'));
        final prefix =
            'capsule-${platform.name.toLowerCase()}-${brightness.name}';
        await pumpPhasePage(
          tester,
          DnsQueriesView(initialName: 'example.test', service: service),
          size: size,
          brightness: brightness,
          platform: platform,
          scale: mobile ? 1.4 : 1.2,
          safePadding: mobile
              ? const EdgeInsets.only(bottom: 24)
              : EdgeInsets.zero,
        );
        await tester.pumpAndSettle();
        expect(service.replies, isEmpty);
        await capturePhasePage(tester, '$prefix-dns-types');
        final txt = find.byKey(const ValueKey('dns-type-txt'));
        await tester.ensureVisible(txt);
        await tester.tap(txt);
        await tester.pumpAndSettle();
        expect(service.replies, isEmpty);
        expect(
          tester
              .widgetList<ChoiceChip>(
                find.descendant(
                  of: find.byKey(const ValueKey('dns-type')),
                  matching: find.byType(ChoiceChip),
                ),
              )
              .where((chip) => chip.selected)
              .length,
          1,
        );
        await tester.ensureVisible(query);
        await tester.tap(query);
        await tester.pump();
        expect(service.types.single, DnsRecordType.txt);
        await tester.tap(query);
        expect(service.replies.length, 1);
        service.replies.single.completeError(
          const DnsQueryException(DnsQueryFailure.forbidden, httpStatus: 403),
        );
        await tester.pumpAndSettle();
        final failure = find.widgetWithText(StatusCapsule, '查询失败');
        await tester.ensureVisible(failure);
        await tester.pumpAndSettle();
        expect(find.textContaining('403'), findsOneWidget);
        await capturePhasePage(tester, '$prefix-dns-failure');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        final report = preflightConfig(
          'proxies: [{name: Alpha, type: direct}]\nproxy-groups: [{name: Proxy, type: select, proxies: [Missing]}]\nrules: ["MATCH,Proxy"]',
          scriptPending: true,
          effectiveConfigIncomplete: true,
        );
        await pumpPhasePage(
          tester,
          ConfigReviewContent(
            data: ConfigReviewData(
              current: report,
              candidate: report,
              diff: null,
              isDraft: false,
              sourceIsAggregate: true,
            ),
          ),
          size: size,
          platform: platform,
          brightness: brightness,
          scale: mobile ? 1.4 : 1.2,
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('完整聚合结果未知'), findsOneWidget);
        expect(find.widgetWithText(StatusCapsule, '未知'), findsWidgets);
        await capturePhasePage(tester, '$prefix-config-review');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'DNS type selection cancels pending result and keeps new selection on return',
    (tester) async {
      final service = _Queries();
      await pumpPhasePage(
        tester,
        DnsQueriesView(initialName: 'example.test', service: service),
      );
      final query = find.byKey(const ValueKey('dns-query'));
      await tester.ensureVisible(query);
      await tester.tap(query);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('dns-type-aaaa')));
      await tester.pumpAndSettle();
      expect(service.tokens.first!.isCancelled, isTrue);
      expect(service.replies.length, 1);
      service.replies.first.complete(
        const DnsQueryResult(
          name: 'stale.example',
          type: DnsRecordType.a,
          rcode: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('stale.example'), findsNothing);
      await tester.ensureVisible(query);
      await tester.tap(query);
      await tester.pump();
      expect(service.types.last, DnsRecordType.aaaa);
      await tester.pumpWidget(const SizedBox());
      expect(service.tokens.last!.isCancelled, isTrue);
      service.replies.last.completeError(
        const DnsQueryException(DnsQueryFailure.timeout),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
