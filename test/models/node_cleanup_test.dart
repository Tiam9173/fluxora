import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:fluxora/models/node_cleanup.dart';
import 'package:fluxora/models/profile.dart';
import 'package:path/path.dart' as p;

import '../support/manual_profile_fixture.dart';

ProfileNode _node(
  String name, {
  Map<String, dynamic> extra = const {},
  String? provider,
  bool storedOnly = false,
}) => ProfileNode(
  {
    'name': name,
    'type': 'wireguard',
    'server': 'same.invalid',
    'port': 443,
    'private-key': 'synthetic-a',
    'public-key': 'synthetic-b',
    'reserved': [1, 2, 3],
    'options': {'one': 1, 'two': 2},
    ...extra,
  },
  provider: provider,
  storedOnly: storedOnly,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('only map key order and display name can be ignored', () {
    final nodes = [
      _node('first'),
      _node('different private key', extra: {'private-key': 'other'}),
      _node('different public key', extra: {'public-key': 'other'}),
      _node('different dialer', extra: {'dialer-proxy': 'other'}),
      _node('different transport', extra: {'network': 'grpc'}),
      _node('different extension', extra: {'extension': true}),
      _node('different type', extra: {'port': 443.0}),
      _node(
        'different list',
        extra: {
          'reserved': [1, 3, 2],
        },
      ),
      _node(
        'second',
        extra: {
          'options': {'two': 2, 'one': 1},
        },
      ),
      _node('third'),
    ];
    final plan = NodeCleanupPlan(nodes, references: {});
    expect(plan.keep, ['first']);
    expect(plan.remove, ['second', 'third']);
    expect(
      plan.different,
      containsAll([
        'different private key',
        'different dialer',
        'different extension',
      ]),
    );
    expect(nodes.first.name, 'first');
  });

  test(
    'references, providers, retired, ambiguous and stored-only nodes survive both cleanup modes',
    () {
      final references = nodeReferences({
        'proxy-groups': [
          {
            'proxies': ['group member'],
          },
        ],
        'proxies': [
          {'dialer-proxy': 'chain'},
        ],
        'proxy-providers': {
          'provider': {'proxy': 'fetch'},
        },
        'rule-providers': {
          'rules': {'proxy': 'rule fetch'},
        },
        'dns': {
          'nameserver': [
            'https://dns.invalid/query#B&h3=true',
            'https://dns.invalid/query#节点%20A',
          ],
          'nameserver-policy': {
            '+.invalid': ['tls://dns.invalid#h3=false&dns%20node'],
          },
        },
        'rules': ['IP-CIDR,192.0.2.0/24,policy,no-resolve'],
        'sub-rules': {
          'section': ['MATCH,nested'],
        },
      });
      expect(
        references,
        containsAll([
          'group member',
          'chain',
          'fetch',
          'rule fetch',
          'B',
          'dns node',
          '节点 A',
          'policy',
          'nested',
        ]),
      );
      expect(references, isNot(contains('h3=true')));
      final nodes = [
        for (final name in references) _node(name),
        _node('provider only', provider: 'external'),
        _node('ambiguous', provider: 'external'),
        _node('ambiguous'),
        _node('stored only', storedOnly: true),
        _node('retired', extra: {'type': 'tor'}),
        _node('keep'),
        _node('remove'),
      ];
      final duplicates = NodeCleanupPlan(nodes, references: references);
      expect(duplicates.keep, ['keep']);
      expect(duplicates.protected, containsAll([...references, 'ambiguous']));
      expect(duplicates.remove, ['remove']);
      final unavailable = NodeCleanupPlan(
        nodes,
        references: references,
        failed: {for (final node in nodes) node.name}..remove('keep'),
      );
      expect(unavailable.remove, ['remove']);
      expect(unavailable.protected, containsAll([...references, 'ambiguous']));
      expect(sameNodeSnapshot(nodes, [...nodes]), isTrue);
      for (final replacement in [
        _node('keep'),
        _node('remove', provider: 'external'),
        _node('remove', extra: {'private-key': 'other'}),
      ]) {
        expect(
          sameNodeSnapshot(nodes, [
            ...nodes.take(nodes.length - 1),
            replacement,
          ]),
          isFalse,
        );
      }
    },
  );

  group('cleanup persistence', () {
    late ManualProfileFixture fixture;
    setUp(() async {
      fixture = ManualProfileFixture('node-cleanup-regression');
      await fixture.init();
      await fixture.seed(3);
      await fixture.configFile.writeAsString(
        jsonEncode({'proxies': await fixture.readStore()}),
      );
    });
    tearDown(() => fixture.dispose());
    Future<int> delete(Future<bool> Function() guard) async =>
        (await ManualProxyHelper.deleteProxiesFromProfile(fixture.profile, {
          'node-1',
        }, stillCurrent: guard)).removed;

    test(
      'confirmed manual removal is not undone by restoring after refresh',
      () async {
        expect(await delete(() async => true), 1);
        await fixture.configFile.writeAsString('proxies: []');
        await ManualProxyHelper.restoreManualProxies(fixture.profile);
        expect(
          (await ManualProxyHelper.getProfileNodes(
            fixture.profile,
          )).map((n) => n.name),
          ['node-0', 'node-2'],
        );
      },
    );

    test(
      'subscription publication waits for the cleanup transaction',
      () async {
        final guardEntered = Completer<void>();
        final release = Completer<void>();
        final cleanup = delete(() async {
          guardEntered.complete();
          await release.future;
          return true;
        });
        await guardEntered.future;

        // Start publishing the downloaded file while cleanup holds its final
        // version check. Wait for both writers to reach the very same file.
        final ready = Completer<void>();
        final parent = Zone.current;
        final update = IOOverrides.runZoned(
          () => fixture.profile.saveFileWithString(
            'proxies: []',
            beforeWrite: () async {
              expect(release.isCompleted, isTrue);
              expect((await fixture.readStore()).length, 2);
            },
          ),
          createFile: (path) {
            if (p.equals(path, fixture.configFile.path) && !ready.isCompleted) {
              ready.complete();
            }
            return parent.run(() => File(path));
          },
        );
        await ready.future;
        release.complete();
        expect(await cleanup, 1);
        await update;
        expect(
          await ManualProxyHelper.getProfileNodes(fixture.profile),
          isEmpty,
        );
        await ManualProxyHelper.restoreManualProxies(fixture.profile);
        expect(
          (await ManualProxyHelper.getProfileNodes(
            fixture.profile,
          )).map((n) => n.name),
          ['node-0', 'node-2'],
        );
      },
    );

    for (final change in ['references', 'config', 'store', 'identity']) {
      test('an intervening $change change prevents publication', () async {
        var config = await fixture.configFile.readAsString();
        var store = await fixture.storeFile.readAsString();
        if (change == 'identity') {
          final rows = await fixture.readStore();
          rows[1]['server'] = 'different.invalid';
          store = jsonEncode(rows);
          await fixture.storeFile.writeAsString(store);
        }
        await expectLater(
          delete(() async {
            if (change == 'store') {
              store += ' ';
              await fixture.storeFile.writeAsString(store);
            }
            if (change == 'config') {
              config += ' ';
              await fixture.configFile.writeAsString(config);
            }
            return change != 'references';
          }),
          throwsStateError,
        );
        expect(await fixture.configFile.readAsString() == config, isTrue);
        expect(await fixture.storeFile.readAsString() == store, isTrue);
      });
    }

    test(
      'failed profile publication restores the previous manual store',
      () async {
        final config = await fixture.configFile.readAsString();
        final store = await fixture.storeFile.readAsString();
        final parent = Zone.current;
        var failed = false;
        var wasStaged = false;
        final task = IOOverrides.runZoned(
          () => delete(() async => true),
          createFile: (path) {
            if (!failed &&
                p.basename(path) == 'data' &&
                p.basename(p.dirname(path)).startsWith('.fluxora-write-') &&
                p.equals(
                  p.dirname(p.dirname(path)),
                  fixture.configFile.parent.path,
                )) {
              failed = true;
              wasStaged = fixture.storeFile.readAsStringSync() != store;
              throw const FileSystemException(
                'Simulated profile write failure',
              );
            }
            return parent.run(() => File(path));
          },
        );
        await expectLater(task, throwsA(isA<FileSystemException>()));
        expect(wasStaged, isTrue);
        expect(await fixture.configFile.readAsString() == config, isTrue);
        expect(await fixture.storeFile.readAsString() == store, isTrue);
      },
    );
  });
}
