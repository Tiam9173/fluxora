import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/views/backup_and_recovery.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/views/connection/item.dart';
import 'package:fluxora/views/connection/requests.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/views/profiles/config_review.dart';

import '../support/phase_acceptance.dart';

class _Queries extends DnsQueryService {
  @override
  DnsQuerySource get preferredSource => DnsQuerySource.core;
  final pending = <Completer<DnsQueryResult>>[];
  final tokens = <CancelToken?>[];

  @override
  Future<DnsQueryResult> query(
    String input, {
    DnsRecordType type = DnsRecordType.a,
    DnsQuerySource source = DnsQuerySource.core,
    String? server,
    CancelToken? cancelToken,
  }) {
    final completer = Completer<DnsQueryResult>();
    pending.add(completer);
    tokens.add(cancelToken);
    return completer.future;
  }
}

class _Connections extends Fake implements ClashHandlerInterface {
  String reply = '{"connections":[]}';
  int reads = 0;

  @override
  bool get hasLiveProcess => true;

  @override
  Future<String> getConnections() async {
    reads++;
    return reply;
  }
}

ConfigReviewData _partialReview() {
  const saved =
      'proxies: [{name: first, type: direct}]\n'
      'proxy-groups: [{name: Select, type: select, proxies: [first]}]\n'
      'rules: ["MATCH,Select"]\n';
  final current = preflightConfig(saved);
  final invalidEndpoint = saved.replaceFirst(
    'type: direct',
    'type: socks5, server: node.example.test, port: 70000',
  );
  final candidate = preflightConfig(
    '${invalidEndpoint}mixed-port: 70000\nallow-lan: true\n',
    scope: ConfigReviewScope.effectiveCandidate,
    scriptPending: true,
    effectiveConfigIncomplete: true,
  );
  return ConfigReviewData(
    current: current,
    candidate: candidate,
    diff: diffConfigs(current.config!, candidate.config!),
    isDraft: false,
    sourceIsAggregate: true,
  );
}

BackupRestorePreview _blockedPreview() {
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
    ..addFile(
      ArchiveFile.bytes(
        'config.json',
        utf8.encode(
          jsonEncode({
            'profiles': [],
            'scriptProps': {
              'scripts': [
                {'id': 'missing', 'label': 'Synthetic script'},
              ],
            },
          }),
        ),
      ),
    );
  sealBackupArchive(archive, appVersion: 'Phase16 fixture');
  final bytes = ZipEncoder().encode(archive);
  return BackupRestorePreview(
    bytes: bytes,
    inspection: inspectBackup(bytes),
    option: RecoveryOption.all,
    strategy: RecoveryStrategy.compatible,
    currentFingerprint: '',
    settingsDiff: diffConfigs(
      {'password': 'old-synthetic-secret'},
      {'password': 'new-synthetic-secret'},
    ),
    profileDiffs: [],
  );
}

TrackerInfo _connection(int index) => TrackerInfo(
  id: 'phase16-connection-$index',
  start: DateTime.utc(2026, 12, 1),
  metadata: Metadata(
    host: '${'long-domain-' * 4}node.example.test',
    network: index.isEven ? 'tcp' : 'udp',
    process: 'Long application name for diagnostic layout $index',
    processPath: '/synthetic/application/path/$index',
    sourceIP: '2001:db8:1234:5678:90ab:cdef:1234:5678',
    sourcePort: '50400',
    destinationIP: '2001:db8:ffff:ffff:ffff:ffff:ffff:ffff',
    destinationPort: '65535',
  ),
  chains: ['Long synthetic endpoint $index', 'Proxy group'],
  rule: 'DomainSuffix',
  rulePayload: 'example.test',
);

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    160,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface originalCore;
  late _Connections core;
  setUpAll(() async {
    await initializePhaseAcceptance();
    originalCore = clashCore.clashInterface;
  });
  setUp(() {
    resetPhaseAcceptance();
    System.platformOverride = 'android';
    core = _Connections();
    clashCore.clashInterface = core;
  });
  tearDown(() {
    clashCore.clashInterface = originalCore;
    System.platformOverride = null;
  });

  for (final (name, size, scale) in [
    ('280', const Size(280, 640), 1.4),
    ('320', const Size(320, 720), 1.3),
    ('390', const Size(390, 844), 1.4),
    ('landscape', const Size(640, 280), 1.4),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('partial config review $name $brightness', (tester) async {
        await pumpPhasePage(
          tester,
          ConfigReviewContent(data: _partialReview()),
          size: size,
          scale: scale,
          brightness: brightness,
          safePadding: const EdgeInsets.only(bottom: 24),
        );
        await tester.pumpAndSettle();
        expect(find.text('仅预览，尚未应用'), findsOneWidget);
        expect(find.text('覆写候选（部分）'), findsOneWidget);
        // The acceptance harness pins zh-CN; assert the localized issue
        // labels instead of their English source strings.
        expect(find.textContaining('未知'), findsWidgets);
        expect(find.textContaining('错误'), findsWidgets);
        expect(tester.takeException(), isNull);
        await capturePhasePage(
          tester,
          'phase16-review-$name-${brightness.name}',
        );
        await _reveal(tester, find.text('差异'));
        await tester.tap(find.text('差异'));
        await tester.pumpAndSettle();
        await _reveal(tester, find.textContaining('mixed-port'));
        expect(find.textContaining('mixed-port'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capturePhasePage(
          tester,
          'phase16-review-diff-$name-${brightness.name}',
        );
      });
    }
  }

  for (final (name, size) in [
    ('280', const Size(280, 640)),
    ('390', const Size(390, 844)),
    ('landscape', const Size(640, 360)),
  ]) {
    testWidgets('DNS keyboard loading failure and retry $name', (tester) async {
      final service = _Queries();
      final domain = '${'network-' * 6}node.example.test';
      await pumpPhasePage(
        tester,
        DnsQueriesView(initialName: domain, service: service),
        size: size,
        scale: 1.4,
        brightness: Brightness.dark,
        viewInsets: EdgeInsets.only(bottom: size.height > 400 ? 240 : 120),
        safePadding: const EdgeInsets.only(bottom: 24),
      );
      expect(service.pending, isEmpty);
      await tester.tap(find.byKey(const ValueKey('dns-name')));
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(service.pending, hasLength(1));
      expect(find.text('正在查询…'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'phase16-dns-keyboard-$name');
      service.pending.single.completeError(
        const DnsQueryException(DnsQueryFailure.timeout),
      );
      await tester.pumpAndSettle();
      await _reveal(tester, find.text('查询失败'));
      expect(find.textContaining('查询超时'), findsOneWidget);
      await capturePhasePage(tester, 'phase16-dns-timeout-$name');
      await _reveal(tester, find.text('重试'));
      await tester.tap(find.text('重试'));
      await tester.pump();
      expect(service.pending, hasLength(2));
      service.pending.last.complete(
        DnsQueryResult(name: domain, type: DnsRecordType.a, rcode: 0),
      );
      await tester.pumpAndSettle();
      await _reveal(tester, find.byKey(const ValueKey('dns-result-status')));
      expect(find.textContaining('DNS 已响应，但没有此类型的记录'), findsOneWidget);
      expect(find.textContaining('Fake-IP 回答请查看查询记录'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(core.reads, 0);
    });
  }

  for (final width in [280.0, 390.0]) {
    testWidgets('connection list remains lazy and touchable $width', (
      tester,
    ) async {
      core.reply = jsonEncode({'connections': List.generate(200, _connection)});
      await pumpPhasePage(
        tester,
        const ConnectionsView(respectCurrentPage: false),
        size: Size(width, 640),
        scale: 1.4,
        brightness: Brightness.dark,
      );
      await tester.pump();
      await tester.pump();
      expect(core.reads, 1);
      expect(find.byType(TrackerInfoItem).evaluate().length, lessThan(30));
      final close = find.byTooltip('关闭此连接').first;
      expect(tester.getSize(close).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(close).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'phase16-connections-${width.toInt()}');
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pump();
      expect(find.byType(TrackerInfoItem).evaluate().length, lessThan(30));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(core.reads, 1);
    });
  }

  testWidgets('closed history scrolls with safe bottom space', (tester) async {
    await pumpPhasePage(
      tester,
      const RequestsView(),
      size: const Size(320, 640),
      scale: 1.4,
      safePadding: const EdgeInsets.only(bottom: 24),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RequestsView)),
    );
    for (var index = 0; index < 35; index++) {
      container.read(requestsProvider.notifier).addRequest(_connection(index));
    }
    await tester.pumpAndSettle();
    expect(find.byType(TrackerInfoItem), findsWidgets);
    expect(find.byTooltip('关闭此连接'), findsNothing);
    await capturePhasePage(tester, 'phase16-closed-history-320');
    expect(tester.takeException(), isNull);
    expect(core.reads, 0);
  });

  testWidgets('connection detail keeps full IPv6 and unknown state', (
    tester,
  ) async {
    await pumpPhasePage(
      tester,
      TrackerInfoDetailView(trackerInfo: _connection(1), detailTitle: '详情'),
      size: const Size(280, 640),
      scale: 1.4,
      brightness: Brightness.dark,
    );
    await tester.pumpAndSettle();
    expect(find.text('状态未知'), findsOneWidget);
    final address = find.text('[2001:db8:1234:5678:90ab:cdef:1234:5678]:50400');
    await _reveal(tester, address);
    expect(address, findsOneWidget);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'phase16-connection-detail-ipv6-280');
    expect(core.reads, 0);
  });

  testWidgets('backup entry stays readable without an account at 280', (
    tester,
  ) async {
    await pumpPhasePage(
      tester,
      const BackupAndRecovery(),
      size: const Size(280, 640),
      scale: 1.4,
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    await _reveal(tester, find.text('预览恢复'));
    expect(find.text('预览恢复'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'phase16-backup-entry-280');
    expect(core.reads, 0);
  });

  for (final (name, size, brightness) in [
    ('280-light', const Size(280, 640), Brightness.light),
    ('280-dark', const Size(280, 640), Brightness.dark),
    ('landscape', const Size(640, 280), Brightness.dark),
  ]) {
    testWidgets('restore preview blockers and cancel $name', (tester) async {
      bool? accepted;
      await pumpPhasePage(
        tester,
        Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                accepted = await showDialog<bool>(
                  context: context,
                  builder: (_) =>
                      BackupRestorePreviewDialog(preview: _blockedPreview()),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
        size: size,
        scale: 1.4,
        brightness: brightness,
        safePadding: const EdgeInsets.only(bottom: 24),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('仅预览，尚未应用'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '确认恢复'))
            .onPressed,
        isNull,
      );
      expect(find.textContaining('old-synthetic-secret'), findsNothing);
      expect(find.textContaining('new-synthetic-secret'), findsNothing);
      expect(tester.takeException(), isNull);
      if (name == 'landscape') {
        final viewport = find.descendant(
          of: find.byType(BackupRestorePreviewDialog),
          matching: find.byType(SingleChildScrollView),
        );
        expect(viewport, findsOneWidget);
        expect(tester.getSize(viewport).height, greaterThanOrEqualTo(96));
        final blocker = find.text('内容缺失或无效，无法恢复。');
        await _reveal(tester, blocker);
        final visibleArea = tester.getRect(viewport);
        final messageArea = tester.getRect(blocker);
        expect(visibleArea.overlaps(messageArea), isTrue);
        expect(visibleArea.contains(messageArea.center), isTrue);
      }
      await capturePhasePage(tester, 'phase16-restore-blocked-$name');
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(accepted, isNull);
      expect(find.text('Open'), findsOneWidget);
      expect(core.reads, 0);
    });
  }
}
