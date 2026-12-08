import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';

import '../support/manual_profile_fixture.dart';

class _RejectingCore extends Fake implements ClashHandlerInterface {
  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async =>
      'Rejected synthetic config';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ManualProfileFixture fixture;
  setUp(() async {
    fixture = ManualProfileFixture('node-chain-audit');
    await fixture.init();
    await fixture.seed(3);
  });
  tearDown(() => fixture.dispose());

  test(
    'adding the first node to an empty configuration map succeeds',
    () async {
      await fixture.configFile.writeAsString('{}');
      await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
        {
          'name': 'first-node',
          'type': 'socks5',
          'server': 'localhost',
          'port': 1080,
        },
      ]);
      final nodes = await ManualProxyHelper.getProfileProxies(fixture.profile);
      expect(nodes.single['name'], 'first-node');
    },
  );

  for (final deleting in [false, true]) {
    test(
      'rejected ${deleting ? 'deletion' : 'addition'} preserves manual nodes and profile',
      () async {
        final profile = await fixture.configFile.readAsString();
        final store = await fixture.storeFile.readAsString();
        clashCore.clashInterface = _RejectingCore();
        await expectLater(
          deleting
              ? ManualProxyHelper.deleteProxyFromProfile(
                  fixture.profile,
                  'node-0',
                )
              : ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
                  {
                    'name': 'new-node',
                    'type': 'socks5',
                    'server': 'localhost',
                    'port': 1080,
                  },
                ]),
          throwsA(anything),
        );
        expect(await fixture.configFile.readAsString(), profile);
        expect(await fixture.storeFile.readAsString(), store);
      },
    );
  }

  test(
    'adding to malformed YAML cannot overwrite the original configuration',
    () async {
      const original = 'proxies: [broken';
      await fixture.configFile.writeAsString(original);
      final store = await fixture.storeFile.readAsString();
      await expectLater(
        ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          {
            'name': 'new-node',
            'type': 'socks5',
            'server': 'localhost',
            'port': 1080,
          },
        ]),
        throwsFormatException,
      );
      expect(await fixture.configFile.readAsString(), original);
      expect(await fixture.storeFile.readAsString(), store);
    },
  );
}
