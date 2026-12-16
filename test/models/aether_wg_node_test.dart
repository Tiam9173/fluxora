import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:fluxora/models/aether_wg_node.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:fluxora/models/node_share_link.dart';
import 'package:fluxora/common/config_preflight.dart';

import '../support/manual_profile_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  test('Aether YAML imports receive a private local identity', () {
    const sourceId = 'e39424a4-45cf-4ef8-a63a-d7f0d73d90a4';
    final imported = ManualProxyHelper.parseMultipleLinks('''
proxies:
  - name: Office WireGuard
    type: aether-wg
    fluxora-id: $sourceId
''');

    expect(imported, hasLength(1));
    final node = imported.single;
    expect(node['name'], 'Office WireGuard');
    expect(node['type'], AetherWgNode.type);
    expect(node[AetherWgNode.idField], isNot(sourceId));
    expect(AetherWgNode.valid(node), isTrue);
    expect(NodeShareLink.fromProxy(node), isNull);
    expect(NodeShareLink.exportAll([node]), isEmpty);

    final copiedConfig = jsonEncode({
      'name': node['name'],
      'type': node['type'],
    });
    final importedAgain = ManualProxyHelper.parseShareLink(copiedConfig)!;
    expect(
      importedAgain[AetherWgNode.idField],
      isNot(node[AetherWgNode.idField]),
    );
  });

  test('unsupported imported fields and duplicate identities are rejected', () {
    var invalidImport = false;
    expect(
      ManualProxyHelper.parseMultipleLinks(
        'name: WG\ntype: aether-wg\ndialer-proxy: Entry',
        onInvalidAether: () => invalidImport = true,
      ),
      isEmpty,
    );
    expect(invalidImport, isTrue);

    const id = 'e39424a4-45cf-4ef8-a63a-d7f0d73d90a4';
    final report = preflightConfig('''
proxies:
  - {name: A, type: aether-wg, fluxora-id: $id}
  - {name: B, type: aether-wg, fluxora-id: $id}
''');
    expect(report.issueCodes, contains('aether_wg_duplicate_identity'));
  });

  test('Aether identity survives manual-store restoration', () async {
    final fixture = ManualProfileFixture('aether-wg-identity');
    await fixture.init();
    addTearDown(fixture.dispose);
    await fixture.seed(0);
    await fixture.configFile.writeAsString('{}');

    final node = AetherWgNode.create('Local WireGuard');
    final id = node[AetherWgNode.idField];
    await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
      node,
    ]);
    expect((await fixture.readStore()).single[AetherWgNode.idField], id);

    await fixture.configFile.writeAsString('''
proxy-groups:
  - {name: Select, type: select, proxies: [REJECT]}
rules: ['MATCH,Select']
''');
    await ManualProxyHelper.restoreManualProxies(fixture.profile);
    final restored = (await fixture.readStore()).single;
    expect(restored[AetherWgNode.idField], id);
    expect(AetherWgNode.valid(restored), isTrue);
  });

  test(
    'identity cleanup is blocked by remaining or uninspectable references',
    () async {
      final fixture = ManualProfileFixture('aether-wg-reference');
      await fixture.init();
      addTearDown(fixture.dispose);
      const id = 'e39424a4-45cf-4ef8-a63a-d7f0d73d90a4';

      await fixture.configFile.writeAsString('''
proxies:
  - {name: WG, type: aether-wg, fluxora-id: $id}
''');
      expect(
        await ManualProxyHelper.mayReferenceAetherIdentity(fixture.profile, id),
        isTrue,
      );

      await fixture.configFile.writeAsString('''
proxies:
  - {name: Direct, type: direct}
''');
      await fixture.storeFile.writeAsString(
        jsonEncode([
          {'name': 'WG', 'type': AetherWgNode.type, AetherWgNode.idField: id},
        ]),
      );
      expect(
        await ManualProxyHelper.mayReferenceAetherIdentity(fixture.profile, id),
        isTrue,
      );

      await fixture.storeFile.writeAsString('[]');
      expect(
        await ManualProxyHelper.mayReferenceAetherIdentity(fixture.profile, id),
        isFalse,
      );
      expect(
        await ManualProxyHelper.mayReferenceAetherIdentity(
          fixture.profile.copyWith(ageSecretKey: 'synthetic-key'),
          id,
        ),
        isTrue,
      );
      await fixture.configFile.writeAsString('''
proxy-providers:
  remote:
    type: file
    path: ./remote.yaml
''');
      expect(
        await ManualProxyHelper.mayReferenceAetherIdentity(fixture.profile, id),
        isTrue,
      );
    },
  );
}
