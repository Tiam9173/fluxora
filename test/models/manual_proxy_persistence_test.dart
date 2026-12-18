import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:yaml/yaml.dart';

import '../support/manual_profile_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ManualProfileFixture fixture;
  setUp(() async {
    fixture = ManualProfileFixture('manual-batch-regression');
    await fixture.init();
    await fixture.seed(6);
  });
  tearDown(() => fixture.dispose());

  test(
    'batch deletion writes once and cannot resurrect removed manual nodes',
    () async {
      final io = CountedStoreFile(fixture.storeFile);
      final result = await io.track(
        () => ManualProxyHelper.deleteProxiesFromProfile(fixture.profile, {
          'node-1',
          'node-3',
          'node-5',
          'missing',
        }),
      );
      expect(result.removed, 3);
      expect(io.reads, 1);
      expect(io.writes, 1);
      expect(fixture.core.validations, 1);
      final store = await fixture.readStore();
      expect(store.map((n) => n['name']), ['node-0', 'node-2', 'node-4']);
      final raw = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(raw['proxies'], store);
      expect((raw['proxy-groups'] as List).single['proxies'], [
        'DIRECT',
        'node-0',
        'node-2',
        'node-4',
      ]);
      expect(raw['rules'], ['MATCH,Select']);

      // A subsequent subscription refresh must only restore the survivors.
      await fixture.configFile.writeAsString(
        jsonEncode({
          'proxies': [],
          'proxy-groups': [
            {
              'name': 'Select',
              'type': 'select',
              'proxies': ['DIRECT'],
            },
          ],
          'rules': ['MATCH,Select'],
        }),
      );
      await ManualProxyHelper.restoreManualProxies(fixture.profile);
      final restored = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(restored['proxies'], store);
    },
  );

  test(
    'absent names do not rewrite either file or validate the core',
    () async {
      final original = await fixture.configFile.readAsString();
      final io = CountedStoreFile(fixture.storeFile);
      final result = await io.track(
        () => ManualProxyHelper.deleteProxiesFromProfile(fixture.profile, {
          'missing-a',
          'missing-b',
        }),
      );
      expect(result.removed, 0);
      expect(result.profile, same(fixture.profile));
      expect(io.reads, 1);
      expect(io.writes, 0);
      expect(fixture.core.validations, 0);
      expect(await fixture.configFile.readAsString(), original);
    },
  );

  test('empty selection leaves storage untouched', () async {
    final io = CountedStoreFile(fixture.storeFile);
    final result = await io.track(
      () => ManualProxyHelper.deleteProxiesFromProfile(fixture.profile, {}),
    );
    expect(result.removed, 0);
    expect(io.reads, 0);
    expect(io.writes, 0);
    expect(fixture.core.validations, 0);
  });

  for (final missing in [false, true]) {
    test(
      'deletes profile nodes when manual store is ${missing ? 'missing' : 'malformed'}',
      () async {
        if (missing) {
          await fixture.storeFile.delete();
        } else {
          await fixture.storeFile.writeAsString('not-json');
        }
        final result = await ManualProxyHelper.deleteProxiesFromProfile(
          fixture.profile,
          {'node-1', 'node-3'},
        );
        expect(result.removed, 2);
        expect(fixture.core.validations, 1);
        expect(await fixture.storeFile.exists(), !missing);
        if (!missing) {
          expect(await fixture.storeFile.readAsString(), 'not-json');
        }
      },
    );
  }

  test(
    'single delete shares persistence behavior and preserves custom fields',
    () async {
      final store = await fixture.readStore();
      (store.first as Map)['custom-options'] = {
        'udp': false,
        'tags': ['retained'],
      };
      store.add(store.last);
      await fixture.storeFile.writeAsString(jsonEncode(store));
      await ManualProxyHelper.deleteProxyFromProfile(fixture.profile, 'node-5');
      expect(await fixture.readStore(), store.take(5).toList());
    },
  );

  test(
    'each partial legacy deletion validates all remaining supported nodes',
    () async {
      final nodes = [
        {'name': 'old-tor', 'type': 'tor'},
        {'name': 'old-psiphon', 'type': 'psiphon'},
        {'name': 'old-aether', 'type': 'aether-wg'},
      ];
      await fixture.storeFile.writeAsString(jsonEncode(nodes));
      await fixture.configFile.writeAsString(
        jsonEncode({
          'proxies': nodes,
          'proxy-groups': [
            {
              'name': 'Select',
              'type': 'select',
              'proxies': ['DIRECT', ...nodes.map((node) => node['name'])],
            },
          ],
          'rules': ['MATCH,Select'],
        }),
      );
      fixture.core.rejectRemovedProxyTypes = true;
      fixture.core.validations = 0;

      for (final name in ['old-tor', 'old-psiphon', 'old-aether']) {
        final result = await ManualProxyHelper.deleteProxyFromProfile(
          fixture.profile,
          name,
        );
        expect(result.id, fixture.profile.id);
        expect(
          (loadYaml(await fixture.configFile.readAsString()) as Map)['proxies'],
          hasLength(2 - ['old-tor', 'old-psiphon', 'old-aether'].indexOf(name)),
        );
      }

      expect(fixture.core.validations, 3);
      expect(await fixture.readStore(), isEmpty);
      final config = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(config['proxies'], isEmpty);
      expect((config['proxy-groups'] as List).single['proxies'], ['DIRECT']);
    },
  );

  test('a legacy node cannot mask unrelated validation failures', () async {
    final nodes = [
      {'name': 'old-tor', 'type': 'tor'},
      {'name': 'old-psiphon', 'type': 'psiphon'},
      {'name': 'ordinary', 'type': 'socks5'},
    ];
    final raw = jsonEncode({
      'proxies': nodes,
      'proxy-groups': [
        {
          'name': 'Select',
          'type': 'select',
          'proxies': ['old-tor', 'old-psiphon', 'ordinary', 'missing'],
        },
      ],
      'rules': ['MATCH,Select'],
    });
    await fixture.storeFile.writeAsString(jsonEncode(nodes));
    await fixture.configFile.writeAsString(raw);
    fixture.core.rejectRemovedProxyTypes = true;
    for (final name in ['ordinary', 'old-tor']) {
      await expectLater(
        ManualProxyHelper.deleteProxyFromProfile(fixture.profile, name),
        throwsA(anything),
      );
      expect(await fixture.configFile.readAsString(), raw);
      expect(await fixture.readStore(), nodes);
    }
  });

  test(
    'refresh keeps retired nodes in the store but restores WireGuard',
    () async {
      final nodes = [
        {'name': 'old-tor', 'type': 'tor'},
        {'name': 'old-psiphon', 'type': 'psiphon'},
        {'name': 'old-aether', 'type': 'aether-wg', 'fluxora-id': 'fixture'},
        {'name': 'ordinary', 'type': 'wireguard'},
      ];
      await fixture.storeFile.writeAsString(jsonEncode(nodes));
      fixture.core.rejectRemovedProxyTypes = true;
      await ManualProxyHelper.restoreManualProxies(fixture.profile);
      final raw = loadYaml(await fixture.configFile.readAsString()) as Map;
      final restored = raw['proxies'] as List;
      expect(restored.last, nodes.last);
      expect(restored, hasLength(7));
      expect(
        (raw['proxy-groups'] as List).single['proxies'],
        isNot(contains('old-tor')),
      );
      expect(await fixture.readStore(), nodes);
      final visible = await ManualProxyHelper.getProfileNodes(fixture.profile);
      expect(
        visible.map((n) => n.name),
        containsAll(nodes.map((n) => n['name'])),
      );
      final storedOnly = visible.where((n) => n.storedOnly).toList();
      expect(storedOnly, hasLength(3));
      expect(storedOnly.last.config.keys, unorderedEquals(['name', 'type']));
      expect(
        await ManualProxyHelper.deleteStoredLegacyNode(
          fixture.profile,
          storedOnly.last,
        ),
        1,
      );
      expect(await fixture.readStore(), [nodes[0], nodes[1], nodes[3]]);
      expect(
        await ManualProxyHelper.deleteStoredLegacyNode(
          fixture.profile,
          storedOnly.last,
        ),
        0,
      );
    },
  );

  test(
    'the same name in the refreshed subscription and old store stays isolated',
    () async {
      final raw = await fixture.configFile.readAsString();
      const legacy = {'name': 'node-0', 'type': 'tor'};
      await fixture.storeFile.writeAsString(jsonEncode([legacy]));
      await ManualProxyHelper.restoreManualProxies(fixture.profile);
      expect(await fixture.configFile.readAsString(), raw);
      final stale = await ManualProxyHelper.deleteProxiesFromProfile(
        fixture.profile,
        {'node-0'},
        expectedType: 'tor',
      );
      expect(stale.removed, 0);
      expect(await fixture.configFile.readAsString(), raw);
      expect(await fixture.readStore(), [legacy]);
      final nodes = await ManualProxyHelper.getProfileNodes(fixture.profile);
      expect(nodes.where((n) => n.name == 'node-0'), hasLength(2));
      final retired = nodes.singleWhere((n) => n.storedOnly);
      expect(
        await ManualProxyHelper.deleteStoredLegacyNode(
          fixture.profile,
          retired,
        ),
        1,
      );
      expect(await fixture.configFile.readAsString(), raw);
      expect(await fixture.readStore(), isEmpty);
    },
  );

  test(
    'deleting an inline legacy node preserves a different retired type',
    () async {
      const tor = {'name': 'old', 'type': 'tor'};
      const psiphon = {'name': 'old', 'type': 'psiphon'};
      await fixture.storeFile.writeAsString(jsonEncode([tor, psiphon]));
      await fixture.configFile.writeAsString(
        jsonEncode({
          'proxies': [tor],
          'rules': ['MATCH,REJECT'],
        }),
      );
      final result = await ManualProxyHelper.deleteProxiesFromProfile(
        fixture.profile,
        {'old'},
        expectedType: 'tor',
      );
      expect(result.removed, 1);
      expect(await fixture.readStore(), [psiphon]);
    },
  );

  test(
    'deleting a same-name legacy node preserves supported node and group reference',
    () async {
      const legacy = {'name': 'same-name', 'type': 'tor'};
      const supported = {
        'name': 'same-name',
        'type': 'ss',
        'server': 'node.example.invalid',
        'port': 443,
        'cipher': 'aes-128-gcm',
        'password': 'synthetic-secret',
      };
      await fixture.storeFile.writeAsString(jsonEncode([legacy, supported]));
      await fixture.configFile.writeAsString(
        jsonEncode({
          'proxies': [legacy, supported],
          'proxy-groups': [
            {
              'name': 'Select',
              'type': 'select',
              'proxies': ['same-name'],
            },
          ],
          'rules': ['MATCH,Select'],
        }),
      );

      final result = await ManualProxyHelper.deleteProxiesFromProfile(
        fixture.profile,
        {'same-name'},
        expectedType: 'tor',
      );

      expect(result.removed, 1);
      final config = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(config['proxies'], [supported]);
      expect((config['proxy-groups'] as List).single['proxies'], ['same-name']);
      expect(await fixture.readStore(), [supported]);
    },
  );
}
