import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/subscription_changes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const before = '''
proxies:
  - name: Alpha
    type: ss
    server: 192.0.2.1
    port: 443
    cipher: aes-128-gcm
    password: old-private-password
proxy-groups:
  - name: Main
    type: select
    proxies: [Alpha, DIRECT]
rules: [MATCH,Main]
''';

  test('same configuration and formatting/key-order changes compare equal', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: before,
        afterYaml: '''
rules: ["MATCH,Main"]
proxy-groups:
  - proxies: ["Alpha", "DIRECT"]
    type: select
    name: Main
proxies:
  - password: old-private-password
    cipher: aes-128-gcm
    port: 443
    server: 192.0.2.1
    type: ss
    name: Alpha
''',
      ),
    );

    expect(result.status, SubscriptionChangeStatus.compared);
    expect(result.beforeCount, 1);
    expect(result.afterCount, 1);
    expect(result.unchanged, 1);
    expect(result.hasChanges, isFalse);
  });

  test('only inline node order changes preserve node configuration counts', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: '''
proxies:
  - {name: Alpha, type: ss, server: host-a, port: 443}
  - {name: Beta, type: ss, server: host-b, port: 8443}
''',
        afterYaml: '''
proxies:
  - {name: Beta, type: ss, server: host-b, port: 8443}
  - {name: Alpha, type: ss, server: host-a, port: 443}
''',
      ),
    );

    expect(result.status, SubscriptionChangeStatus.compared);
    expect(result.beforeCount, 2);
    expect(result.afterCount, 2);
    expect(result.unchanged, 2);
    expect(result.added, 0);
    expect(result.removed, 0);
    expect(result.modified, 0);
    expect(result.renamed, 0);
    expect(result.groupChanges, 0);
    expect(result.orderOnly, isTrue);
    expect(result.hasChanges, isTrue);
    expect(result.changes, isEmpty);
  });

  test('group member ordering is a group change rather than a node edit', () {
    const nodes = '''
proxies:
  - {name: Alpha, type: ss, server: host-a, port: 443}
  - {name: Beta, type: ss, server: host-b, port: 8443}
''';
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml:
            '''
$nodes
proxy-groups:
  - {name: Main, type: select, proxies: [Alpha, Beta, DIRECT]}
''',
        afterYaml:
            '''
$nodes
proxy-groups:
  - {name: Main, type: select, proxies: [Beta, Alpha, DIRECT]}
''',
      ),
    );

    expect(result.beforeCount, 2);
    expect(result.afterCount, 2);
    expect(result.unchanged, 2);
    expect(result.added, 0);
    expect(result.removed, 0);
    expect(result.modified, 0);
    expect(result.renamed, 0);
    expect(result.groupChanges, 1);
    expect(result.orderOnly, isFalse);
    expect(result.hasChanges, isTrue);
    expect(result.changes, isEmpty);
  });

  test('top-level policy group reordering is reported as order only', () {
    const nodes = '''
proxies:
  - {name: Alpha, type: ss, server: host-a, port: 443}
proxy-groups:
  - {name: Main, type: select, proxies: [Alpha, DIRECT]}
  - {name: Backup, type: select, proxies: [DIRECT]}
''';
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: nodes,
        afterYaml: '''
proxies:
  - {name: Alpha, type: ss, server: host-a, port: 443}
proxy-groups:
  - {name: Backup, type: select, proxies: [DIRECT]}
  - {name: Main, type: select, proxies: [Alpha, DIRECT]}
''',
      ),
    );

    expect(result.status, SubscriptionChangeStatus.compared);
    expect(result.groupChanges, 0);
    expect(result.groupOrderChanged, isTrue);
    expect(result.orderOnly, isTrue);
    expect(result.hasChanges, isTrue);
  });

  test('adding a policy group is not mislabeled as a reorder', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml:
            'proxy-groups: [{name: Main, type: select, proxies: [DIRECT]}]',
        afterYaml: '''
proxy-groups:
  - {name: Backup, type: select, proxies: [DIRECT]}
  - {name: Main, type: select, proxies: [DIRECT]}
''',
      ),
    );

    expect(result.groupChanges, 1);
    expect(result.groupOrderChanged, isFalse);
    expect(result.orderOnly, isFalse);
    expect(result.hasChanges, isTrue);
  });

  test(
    'semantic list order, scalar type and explicit fields remain changes',
    () {
      const cases = [
        (
          before: 'alpn: [h2, http/1.1]',
          after: 'alpn: [http/1.1, h2]',
          category: SubscriptionChangeCategory.alpn,
        ),
        (
          before: 'port: 443',
          after: 'port: "443"',
          category: SubscriptionChangeCategory.port,
        ),
        (
          before: 'port: 443',
          after: 'port: 443.0',
          category: SubscriptionChangeCategory.port,
        ),
        (
          before: '',
          after: 'udp: false',
          category: SubscriptionChangeCategory.udp,
        ),
      ];
      for (final entry in cases) {
        final result = compareSubscriptionChanges(
          SubscriptionChangeInput(
            beforeYaml:
                '''
proxies:
  - name: Alpha
    type: ss
    server: host-a
    ${entry.before}
''',
            afterYaml:
                '''
proxies:
  - name: Alpha
    type: ss
    server: host-a
    ${entry.after}
''',
          ),
        );

        expect(result.beforeCount, 1, reason: entry.toString());
        expect(result.afterCount, 1, reason: entry.toString());
        expect(result.modified, 1, reason: entry.toString());
        expect(result.unchanged, 0, reason: entry.toString());
        expect(result.added, 0, reason: entry.toString());
        expect(result.removed, 0, reason: entry.toString());
        expect(result.renamed, 0, reason: entry.toString());
        expect(result.orderOnly, isFalse, reason: entry.toString());
        expect(result.hasChanges, isTrue, reason: entry.toString());
        expect(
          result.changes.single.categories,
          contains(entry.category),
          reason: entry.toString(),
        );
      }
    },
  );

  test(
    'detects configuration and auth changes without retaining source values',
    () {
      final result = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: before,
          afterYaml: '''
proxies:
  - name: Alpha
    type: ss
    server: 198.51.100.8
    port: 8443
    cipher: aes-128-gcm
    password: new-private-password
''',
        ),
      );

      expect(result.modified, 1);
      expect(
        result.changes.single.categories,
        containsAll({
          SubscriptionChangeCategory.server,
          SubscriptionChangeCategory.port,
          SubscriptionChangeCategory.authentication,
        }),
      );
      final serialized = result.changes.single.toString();
      expect(serialized, isNot(contains('192.0.2.1')));
      expect(serialized, isNot(contains('private-password')));
    },
  );

  group('static node references', () {
    String config(int port, {String extra = '', String groups = ''}) =>
        '''
proxies:
  - {name: A, type: ss, server: host-a, port: $port}
$extra
$groups
''';
    const dialer = '  - {name: B, type: ss, server: host-b, dialer-proxy: A}';

    test('a dialer target is affected when only its configuration changes', () {
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(
          beforeYaml: config(443, extra: dialer),
          afterYaml: config(8443, extra: dialer),
        ),
      );
      expect(result.modified, 1);
      expect(result.affectedReferences, 1);
    });

    for (final fromOld in [true, false]) {
      test(
        'recognizes a dialer reference only on the ${fromOld ? 'old' : 'new'} side',
        () {
          final result = compareSubscriptionChanges(
            SubscriptionChangeInput(
              beforeYaml: config(443, extra: fromOld ? dialer : ''),
              afterYaml: config(8443, extra: fromOld ? '' : dialer),
            ),
          );
          expect(result.affectedReferences, 1);
        },
      );
    }

    test('deduplicates a target across nodes, groups and versions', () {
      const extra =
          '''
$dialer
  - {name: C, type: ss, server: host-c, dialer-proxy: A}
''';
      const groups = '''
proxy-groups:
  - {name: Group, type: select, proxies: [A, B]}
''';
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(
          beforeYaml: config(443, extra: extra, groups: groups),
          afterYaml: config(8443, extra: extra, groups: groups),
        ),
      );
      expect(result.affectedReferences, 1);
    });

    test('node definitions and unrelated values are not references', () {
      const unrelated = '  - {name: B, type: ss, server: A}';
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(
          beforeYaml: config(443, extra: unrelated),
          afterYaml: config(8443, extra: unrelated),
        ),
      );
      expect(result.modified, 1);
      expect(result.affectedReferences, 0);
    });

    test('a malformed inline scalar is not a group member reference', () {
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(
          beforeYaml: config(443, extra: '  - A'),
          afterYaml: config(8443, extra: '  - A'),
        ),
      );
      expect(result.status, SubscriptionChangeStatus.partial);
      expect(result.affectedReferences, 0);
    });

    test('reference impact remains unknown without a reliable baseline', () {
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(afterYaml: config(443, extra: dialer)),
      );
      expect(result.status, SubscriptionChangeStatus.missingBaseline);
      expect(result.affectedReferences, isNull);
    });
  });

  test('unrecognized proxy types can still be compared as raw fields', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: [{name: A, type: future-protocol, port: 443}]',
        afterYaml: 'proxies: [{name: A, type: future-protocol, port: 8443}]',
      ),
    );
    expect(result.status, SubscriptionChangeStatus.compared);
    expect(result.modified, 1);
    expect(result.changes.single.categories, {SubscriptionChangeCategory.port});
  });

  test('a missing proxy type cannot establish a comparable node', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: [{name: A, type: ss, port: 443}]',
        afterYaml: 'proxies: [{name: A, port: 443}]',
      ),
    );
    expect(result.status, SubscriptionChangeStatus.partial);
    expect(result.modified, isNull);
    expect(result.confirmedNodeChanges, 0);
    expect(result.uncompared, 1);
    expect(result.changes, isEmpty);
  });

  test('a missing proxy type does not hide changes in comparable nodes', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: '''
proxies:
  - {name: Known, type: ss, port: 443}
  - {name: Unknown, port: 443}
''',
        afterYaml: '''
proxies:
  - {name: Known, type: ss, port: 8443}
  - {name: Unknown, port: 443}
''',
      ),
    );
    expect(result.status, SubscriptionChangeStatus.partial);
    expect(result.confirmedNodeChanges, 1);
    expect(result.uncompared, 2);
    expect(result.hasChanges, isTrue);
    expect(result.changes, isEmpty);
  });

  test('counts a unique rename separately from add and remove', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: [{name: Old, type: ss, server: host-a, port: 1}]',
        afterYaml: 'proxies: [{name: New, type: ss, server: host-a, port: 1}]',
      ),
    );

    expect(result.renamed, 1);
    expect(result.added, 0);
    expect(result.removed, 0);
    expect(result.changes.single.kind, SubscriptionChangeKind.renamed);
    expect(result.changes.single.previousLabel, 'Old');
  });

  test('does not infer rename where exact configuration is not unique', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: '''
proxies:
  - {name: Old1, type: ss, server: host-a, port: 1}
  - {name: Old2, type: ss, server: host-a, port: 1}
''',
        afterYaml: '''
proxies:
  - {name: New, type: ss, server: host-a, port: 1}
''',
      ),
    );

    expect(result.renamed, 0);
    expect(result.removed, 2);
    expect(result.added, 1);
  });

  test('repeated names are excluded from identity claims', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: [{name: Same, type: ss, server: a, port: 1}]',
        afterYaml: '''
proxies:
  - {name: Same, type: ss, server: a, port: 1}
  - {name: Same, type: ss, server: b, port: 2}
''',
        savedSelections: {'Main': 'Same'},
      ),
    );

    expect(result.status, SubscriptionChangeStatus.partial);
    expect(result.duplicateNames, isTrue);
    expect(result.beforeCount, 1);
    expect(result.afterCount, 2);
    expect(result.added, isNull);
    expect(result.removed, isNull);
    expect(result.selectedRemoved, isNull);
    expect(result.selectedChanged, isNull);
    expect(result.uncompared, 3);
    expect(result.hasChanges, isFalse);
  });

  test(
    'unknown nodes do not hide confirmed changes when details are disabled',
    () {
      final result = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: '''
proxies:
  - {name: Repeated, type: ss, server: a, port: 1}
  - {name: Repeated, type: ss, server: b, port: 2}
''',
          afterYaml: '''
proxies:
  - {name: Repeated, type: ss, server: a, port: 1}
  - {name: Repeated, type: ss, server: b, port: 2}
  - {name: Added, type: ss, server: c, port: 3}
''',
          maxDetails: 0,
        ),
      );

      expect(result.status, SubscriptionChangeStatus.partial);
      expect(result.added, isNull);
      expect(result.uncompared, 4);
      expect(result.confirmedNodeChanges, 1);
      expect(result.changes, isEmpty);
      expect(result.hasChanges, isTrue);
      expect(result.detailsTruncated, isTrue);
    },
  );

  test(
    'manual node copies are excluded conservatively and counted separately',
    () {
      final result = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: '''
proxies:
  - {name: Remote, type: ss, server: shared-host, port: 1}
  - {name: Local, type: ss, server: local-host, port: 2}
''',
          afterYaml: '''
proxies:
  - {name: Remote, type: ss, server: shared-host, port: 1}
  - {name: Local, type: ss, server: local-host, port: 2}
  - {name: Added, type: ss, server: new-host, port: 3}
''',
          manualStoreJson:
              '[{"name":"Local","type":"ss","server":"local-host","port":2}]',
          manualPreserved: 1,
          savedSelections: {'Main': 'Local'},
        ),
      );

      expect(result.status, SubscriptionChangeStatus.partial);
      expect(result.manualExcluded, 2);
      expect(result.manualPreserved, 1);
      expect(result.beforeCount, isNull);
      expect(result.afterCount, isNull);
      expect(result.added, isNull);
      expect(result.confirmedNodeChanges, isNull);
      expect(result.changes, isEmpty);
      expect(result.uncompared, 2);
      expect(result.selectedRemoved, isNull);
      expect(result.selectedChanged, isNull);
    },
  );

  test('manual config collision does not report false remote additions', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: '''
proxies:
  - {name: Remote node, type: ss, server: shared-host, port: 1}
''',
        afterYaml: '''
proxies:
  - {name: Remote node, type: ss, server: shared-host, port: 2}
''',
        manualStoreJson:
            '[{"name":"Manual node","type":"ss","server":"shared-host","port":1}]',
      ),
    );

    expect(result.status, SubscriptionChangeStatus.partial);
    expect(result.manualExcluded, 1);
    expect(result.beforeCount, isNull);
    expect(result.afterCount, 1);
    expect(result.added, isNull);
    expect(result.removed, isNull);
    expect(result.modified, isNull);
    expect(result.confirmedNodeChanges, isNull);
    expect(result.changes, isEmpty);
  });

  test(
    'provider definitions are partial and never expanded as inline nodes',
    () {
      final result = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: '''
proxies: []
proxy-providers:
  p: {type: http, url: https://example.invalid/sub}
''',
          afterYaml: '''
proxies: []
proxy-providers:
  p: {type: http, url: https://example.invalid/changed}
''',
        ),
      );

      expect(result.status, SubscriptionChangeStatus.partial);
      expect(result.beforeCount, 0);
      expect(result.afterCount, 0);
      expect(result.providerDefinitionsChanged, isTrue);
    },
  );

  test('detail cap does not affect exact aggregate counts', () {
    final nodes = List.generate(
      20,
      (index) => '{name: Node$index, type: ss, server: host-$index, port: 1}',
    ).join(',\n');
    final result = compareSubscriptionChanges(
      SubscriptionChangeInput(
        beforeYaml: 'proxies: [$nodes]',
        afterYaml: 'proxies: []',
        maxDetails: 3,
      ),
    );

    expect(result.removed, 20);
    expect(result.changes, hasLength(3));
    expect(result.detailsTruncated, isTrue);
  });

  test(
    'mixed changes keep exact totals when one category is outside details',
    () {
      final removed = List.generate(
        100,
        (index) =>
            '{name: Removed$index, type: ss, server: removed-$index, port: 1}',
      );
      final oldModified = List.generate(
        300,
        (index) =>
            '{name: Modified$index, type: ss, server: before-$index, port: 1}',
      );
      final newModified = List.generate(
        300,
        (index) =>
            '{name: Modified$index, type: ss, server: after-$index, port: 1}',
      );
      final added = List.generate(
        200,
        (index) =>
            '{name: Added$index, type: ss, server: added-$index, port: 1}',
      );
      String yaml(List<String> nodes) =>
          'proxies:\n${nodes.map((node) => '  - $node').join('\n')}';

      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(
          beforeYaml: yaml([...removed, ...oldModified]),
          afterYaml: yaml([...newModified, ...added]),
        ),
      );

      expect(result.status, SubscriptionChangeStatus.compared);
      expect(result.added, 200);
      expect(result.removed, 100);
      expect(result.modified, 300);
      expect(result.changes, hasLength(300));
      expect(
        result.changes.map((change) => change.kind),
        isNot(contains(SubscriptionChangeKind.added)),
      );
      expect(result.detailsTruncated, isTrue);
    },
  );

  test(
    'does not turn absent, invalid or encrypted baselines into zero changes',
    () {
      final first = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          firstImport: true,
          afterYaml: 'proxies: []',
        ),
      );
      final invalid = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: 'invalid: [',
          afterYaml: 'proxies: []',
        ),
      );
      final encrypted = compareSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: 'ciphertext',
          afterYaml: 'proxies: []',
          encrypted: true,
        ),
      );

      expect(first.status, SubscriptionChangeStatus.firstImport);
      expect(invalid.status, SubscriptionChangeStatus.invalidBaseline);
      expect(encrypted.status, SubscriptionChangeStatus.encrypted);
      expect(first.added, isNull);
      expect(invalid.removed, isNull);
      expect(encrypted.beforeCount, isNull);
    },
  );

  test('unavailable store and resource limits fail closed', () {
    final unavailable = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: []',
        afterYaml: 'proxies: []',
        manualStoreUncertain: true,
      ),
    );
    final tooLarge = compareSubscriptionChanges(
      SubscriptionChangeInput(
        beforeYaml: 'proxies: []',
        afterYaml: 'proxies: []\n# ${'x' * subscriptionChangeMaxDocumentBytes}',
      ),
    );

    expect(unavailable.status, SubscriptionChangeStatus.unavailable);
    expect(unavailable.unchanged, isNull);
    expect(tooLarge.status, SubscriptionChangeStatus.resourceLimit);
  });

  test('semantic error maps and unrelated maps are invalid baselines', () {
    for (final baseline in [
      'error: Service unavailable',
      'success: false\nproxies: []',
      'status: 503\nproxies: []',
      'unrelated: value',
      'proxy-providers: [malformed]',
    ]) {
      final result = compareSubscriptionChanges(
        SubscriptionChangeInput(beforeYaml: baseline, afterYaml: 'proxies: []'),
      );
      expect(result.status, SubscriptionChangeStatus.invalidBaseline);
      expect(result.added, isNull);
      expect(result.hasChanges, isFalse);
    }
  });

  test('manual JSON uses the same bounded depth as configuration input', () {
    Object nested = 'synthetic-only';
    for (var depth = 0; depth < 60; depth++) {
      nested = {'options': nested};
    }
    final result = compareSubscriptionChanges(
      SubscriptionChangeInput(
        beforeYaml: 'proxies: []',
        afterYaml: 'proxies: []',
        manualStoreJson: jsonEncode([
          {'name': 'Local', 'type': 'ss', 'nested': nested},
        ]),
      ),
    );

    expect(result.status, SubscriptionChangeStatus.resourceLimit);
    expect(result.beforeCount, isNull);
    expect(result.changes, isEmpty);
  });

  test(
    'comparison runs in an isolate and returns the same safe result',
    () async {
      final result = await analyzeSubscriptionChanges(
        const SubscriptionChangeInput(
          beforeYaml: 'proxies: []',
          afterYaml:
              'proxies: [{name: Added, type: ss, server: host, port: 1}]',
        ),
      );

      expect(result.status, SubscriptionChangeStatus.compared);
      expect(result.added, 1);
    },
  );

  test('sensitive labels and server-like labels are hidden', () {
    final result = compareSubscriptionChanges(
      const SubscriptionChangeInput(
        beforeYaml: 'proxies: []',
        afterYaml: '''
proxies:
  - {name: 192.0.2.6, type: ss, server: host-a, port: 1}
  - {name: 12345678-1234-1234-1234-123456789012, type: ss, server: host-b, port: 2}
  - {name: Normal, type: ss, server: name-secret.invalid, port: 3, password: Normal}
''',
      ),
    );

    expect(result.changes.map((change) => change.label), everyElement(''));
  });

  test('R39 synthetic diff performance benchmark', () async {
    final rows = <Map<String, Object?>>[];
    for (final count in [50, 200, 1000, 5000, 10000]) {
      for (final scenario in [
        'unchanged',
        'few_changes',
        'many_add_remove',
        'all_modified',
        'duplicate_names',
      ]) {
        final input = _benchmarkInput(count, scenario);
        final rssBefore = ProcessInfo.currentRss;
        var rssPeak = rssBefore;
        var heartbeatGapMs = 0.0;
        var isolateHeartbeatGapMs = 0.0;
        var isIsolatePhase = false;
        final tick = Stopwatch()..start();
        final heartbeat = Timer.periodic(const Duration(milliseconds: 1), (_) {
          final elapsed = tick.elapsedMicroseconds / 1000;
          if (isIsolatePhase) {
            if (elapsed > isolateHeartbeatGapMs) {
              isolateHeartbeatGapMs = elapsed;
            }
          } else if (elapsed > heartbeatGapMs) {
            heartbeatGapMs = elapsed;
          }
          tick
            ..reset()
            ..start();
          final rss = ProcessInfo.currentRss;
          if (rss > rssPeak) rssPeak = rss;
        });
        final syncTimer = Stopwatch()..start();
        final sync = compareSubscriptionChanges(input);
        final syncMicros = syncTimer.elapsedMicroseconds;
        await Future<void>.delayed(const Duration(milliseconds: 3));
        isIsolatePhase = true;
        tick
          ..reset()
          ..start();
        final isolateTimer = Stopwatch()..start();
        final isolated = await analyzeSubscriptionChanges(input);
        final isolateMicros = isolateTimer.elapsedMicroseconds;
        await Future<void>.delayed(const Duration(milliseconds: 3));
        heartbeat.cancel();
        tick.stop();
        final rssAfter = ProcessInfo.currentRss;
        expect(isolated.status, sync.status, reason: '$count/$scenario');
        expect(isolated.added, sync.added, reason: '$count/$scenario');
        expect(isolated.removed, sync.removed, reason: '$count/$scenario');
        expect(isolated.modified, sync.modified, reason: '$count/$scenario');
        expect(isolated.renamed, sync.renamed, reason: '$count/$scenario');
        rows.add({
          'nodes': count,
          'scenario': scenario,
          'syncMs': syncMicros / 1000,
          'isolateWallMs': isolateMicros / 1000,
          'syncMainIsolateHeartbeatMaxGapMs': heartbeatGapMs,
          'asyncMainIsolateHeartbeatMaxGapMs': isolateHeartbeatGapMs,
          'processRssBeforeMiB': rssBefore / 1024 / 1024,
          'processRssObservedPeakMiB': rssPeak / 1024 / 1024,
          'processRssAfterMiB': rssAfter / 1024 / 1024,
          'status': sync.status.name,
          'added': sync.added,
          'removed': sync.removed,
          'modified': sync.modified,
          'renamed': sync.renamed,
          'uncompared': sync.uncompared,
          'retainedDetails': sync.changes.length,
          'detailsTruncated': sync.detailsTruncated,
          'yamlParses': 2,
          'manualJsonParses': 0,
        });
      }
    }
    final output = jsonEncode({
      'description':
          'Synthetic-only; sync timing is the main-isolate blocking '
          'interval, isolate timing includes spawn/transfer/parse/compare. '
          'Process RSS is sampled process-wide, not Dart-heap peak; no '
          'forced GC or device extrapolation.',
      'generatedAt': DateTime.now().toIso8601String(),
      'results': rows,
    });
    // The parent process selects an external report path without changing
    // persistent environment or writing benchmark output into the repo.
    final outputPath = Platform.environment['R39_BENCHMARK_OUTPUT'];
    if (outputPath != null && outputPath.isNotEmpty) {
      await File(outputPath).writeAsString('$output\n');
    }
    // ignore: avoid_print
    print(output);
  }, skip: Platform.environment['R39_BENCHMARK'] != '1');
}

SubscriptionChangeInput _benchmarkInput(int count, String scenario) {
  final before = <String>[];
  final after = <String>[];
  for (var index = 0; index < count; index++) {
    final name = scenario == 'duplicate_names' ? 'Repeated' : 'Node$index';
    before.add(
      '{name: "$name", type: ss, server: "host-$index.invalid", '
      'port: 443, password: "synthetic-secret-$index"}',
    );
    if (scenario == 'many_add_remove' && index < count ~/ 2) continue;
    final afterName = name;
    final server = switch (scenario) {
      'few_changes' when index < (count / 100).ceil() =>
        'changed-$index.invalid',
      'all_modified' => 'changed-$index.invalid',
      _ => 'host-$index.invalid',
    };
    after.add(
      '{name: "$afterName", type: ss, server: "$server", port: 443, '
      'password: "synthetic-secret-$index"}',
    );
  }
  if (scenario == 'many_add_remove') {
    for (var index = count; index < count + count ~/ 2; index++) {
      after.add(
        '{name: "Added$index", type: ss, server: "new-$index.invalid", '
        'port: 443, password: "synthetic-secret-new-$index"}',
      );
    }
  }
  return SubscriptionChangeInput(
    beforeYaml: 'proxies:\n${before.map((node) => '  - $node').join('\n')}\n',
    afterYaml: 'proxies:\n${after.map((node) => '  - $node').join('\n')}\n',
  );
}
