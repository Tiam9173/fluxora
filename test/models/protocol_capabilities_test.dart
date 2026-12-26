import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';

import '../support/manual_profile_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('legacy standalone decoding survives but creation is blocked', () async {
    expect(ManualProtocol.shadowTls.kernelSupported, isFalse);
    expect(ManualProtocol.juicity.kernelSupported, isFalse);
    expect(ManualProtocol.wireguard.kernelSupported, isTrue);
    expect(ManualProtocol.naive.kernelSupported, isTrue);
    expect(ManualProtocol.naive.typeKey, 'naive');
    for (final type in ['shadow-tls', 'shadowtls', 'juicity']) {
      final link = '$type://example@example.invalid:443';
      expect(
        ManualProxyHelper.containsUnsupportedLinks('direct://#one\n$link'),
        isTrue,
      );
      if (type != 'juicity') {
        expect(ManualProxyHelper.parseShareLink(link)?['type'], 'shadow-tls');
      }
    }
    final fixture = ManualProfileFixture('standalone-guard');
    await fixture.init();
    addTearDown(fixture.dispose);
    await fixture.seed(1);
    final original = await fixture.configFile.readAsString();
    final store = await fixture.storeFile.readAsString();
    for (final type in ['shadow-tls', 'shadowtls', 'juicity']) {
      final nodes = ManualProxyHelper.parseMultipleLinks(
        'proxies: [{name: Good, type: direct}, {name: Legacy, type: $type}]',
      );
      expect(nodes, hasLength(2));
      await expectLater(
        ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, nodes),
        throwsFormatException,
      );
      expect(await fixture.configFile.readAsString(), original);
      expect(await fixture.storeFile.readAsString(), store);
    }
    expect(fixture.core.validations, 0);
  });

  test(
    'renewal never replays rejected standalone adapters and preserves them for removal',
    () async {
      final fixture = ManualProfileFixture('standalone-renew');
      await fixture.init();
      addTearDown(fixture.dispose);
      await fixture.seed(1);
      final historical = [
        {'name': 'node-0', 'type': 'shadow-tls', 'server': 'synthetic.invalid'},
        {'name': 'old', 'type': 'juicity'},
      ];
      await fixture.storeFile.writeAsString(jsonEncode(historical));
      final yaml = await fixture.configFile.readAsString();
      await ManualProxyHelper.restoreManualProxies(fixture.profile);
      expect(await fixture.configFile.readAsString(), yaml);
      final nodes = await ManualProxyHelper.getProfileNodes(fixture.profile);
      expect(nodes.where((n) => n.storedOnly).length, 2);
      final old = nodes.singleWhere((n) => n.storedOnly && n.name == 'node-0');
      expect(old.config['server'], 'synthetic.invalid');
      expect(
        await ManualProxyHelper.deleteStoredLegacyNode(fixture.profile, old),
        1,
      );
      expect(await fixture.readStore(), [historical.last]);
      expect(await fixture.configFile.readAsString(), yaml);
    },
  );

  test('the creation guard does not scan plugin fields or node names', () {
    for (final config in [
      {'type': 'ss', 'plugin': 'shadow-tls'},
      {
        'type': 'anytls',
        'shadow-tls': {'version': 3},
      },
      {'type': 'wireguard', 'name': 'juicity'},
    ]) {
      expect(ManualProxyHelper.unsupportedStandalone(config), isFalse);
    }
  });

  test('Naive YAML keeps UDP forwarding separate from UDP-over-TCP', () {
    final proxy = ManualProxyHelper.parseMultipleLinks('''
name: Naive test
type: naive
server: edge.example.invalid
port: 443
username: user
password: pass
udp: true
udp-over-tcp: true
''').single;
    expect(proxy['type'], 'naive');
    expect(proxy['udp'], isTrue);
    expect(proxy['udp-over-tcp'], isTrue);
  });
}
