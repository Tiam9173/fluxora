import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/config_issue_localizations.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:fluxora/models/node_share_link.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import '../support/manual_profile_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('en'));
  });

  test('Aras links round-trip without binding the original listener', () {
    final nodes = ManualProxyHelper.parseMultipleLinks(
      'psiphon://?region=de&mode=cdn&listen=10819#DE%20%23%20%E4%B8%80\n'
      'tor://?bridges=first&relays=off&listen=65535#Tor%20%2B%20BridgeDB',
    );
    expect(nodes, [
      {'name': 'DE # 一', 'type': 'psiphon', 'region': 'DE', 'mode': 'cdn'},
      {
        'name': 'Tor + BridgeDB',
        'type': 'tor',
        'bridges': 'first',
        'relays': 'off',
      },
    ]);
    final links = NodeShareLink.exportAll(nodes);
    expect(links, isNot(contains('listen')));
    expect(ManualProxyHelper.parseMultipleLinks(links), nodes);
    expect(ManualProxyHelper.parseShareLink('TOR://?listen=1'), {
      'name': 'Tor',
      'type': 'tor',
      'bridges': 'auto',
      'relays': 'auto',
    });
    expect(ManualProxyHelper.parseShareLink('psiphon://?mode=direct#P'), {
      'name': 'P',
      'type': 'psiphon',
      'mode': 'direct',
    });
  });

  test('unknown, private or ambiguous options reject the entire import', () {
    for (final link in [
      'tor://?bridges_own=synthetic',
      'tor://?bridges=own',
      'tor://?relays=unknown',
      'tor://?relays=only&relays=auto',
      'tor://?listen=0',
      'tor://?listen=65536',
      'tor://?listen=-1',
      'tor://?type=direct',
      'tor://?udp=true',
      'tor://host:123?bridges=first',
      'tor://?bridges=first#A%0AB',
      'tor://?bridges=first#Bad%0D',
      'psiphon://?mode=unknown',
      'psiphon://?region=A1',
      'psiphon://?region=USA',
    ]) {
      expect(ManualProxyHelper.parseShareLink(link), isNull, reason: link);
      var rejected = false;
      expect(
        ManualProxyHelper.parseMultipleLinks(
          'direct://#Other\n$link',
          onInvalidCarrier: () => rejected = true,
        ),
        isEmpty,
      );
      expect(rejected, isTrue);
    }
    for (final field in [
      'listen',
      'port',
      'server',
      'bridges_own',
      'dialer-proxy',
      'udp',
    ]) {
      final node = {'name': 'Tor', 'type': 'tor', field: 'synthetic'};
      expect(NodeShareLink.fromProxy(node), isNull);
      expect(ManualProxyHelper.parseShareLink(jsonEncode(node)), isNull);
      final yaml = jsonEncode({
        'proxies': [
          {'type': 'direct', 'name': 'D'},
          node,
        ],
      });
      expect(ManualProxyHelper.parseMultipleLinks(yaml), isEmpty);
      expect(preflightConfig(yaml).issueCodes, contains('carrier_invalid'));
    }
  });

  test(
    'preflight accepts serverless nodes and translates invalid settings',
    () async {
      final report = preflightConfig('''
proxies:
  - {name: Tor, type: tor, bridges: never, relays: only}
  - {name: Psiphon, type: psiphon}
rules: ['MATCH,Tor']
''');
      expect(report.hasErrors, isFalse);
      final error = preflightConfig(
        'proxies: [{name: Tor, type: tor, bridges_own: synthetic}]',
      ).issues.firstWhere((issue) => issue.code == 'carrier_invalid');
      final messages = <String>{};
      for (final locale in AppLocalizations.delegate.supportedLocales) {
        final l10n = await AppLocalizations.load(locale);
        final issue = localizedConfigIssue(error, l10n);
        expect(issue.message, isNot(contains('synthetic')));
        expect(issue.suggestion, l10n.carrierAdvice);
        messages.add(issue.message);
      }
      expect(messages, hasLength(7));
    },
  );

  test(
    'duplicate import cannot reroute and deletion retires the override',
    () async {
      final fixture = ManualProfileFixture('carrier-replace');
      await fixture.init();
      addTearDown(fixture.dispose);
      await fixture.seed(0);
      await fixture.configFile.writeAsString('{}');
      const tor = <String, dynamic>{'name': 'T', 'type': 'tor'};
      await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
        tor,
      ]);
      final original = await fixture.configFile.readAsString();
      await expectLater(
        ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          {'name': 'T', 'type': 'direct'},
        ]),
        throwsStateError,
      );
      expect(await fixture.configFile.readAsString(), original);
      final overrides = NodeOverrideStore.instance;
      await overrides.setOverride(fixture.profile.id, 'T', {
        'bridges': 'never',
      });
      await ManualProxyHelper.deleteProxyFromProfile(fixture.profile, 'T');
      expect(overrides.hasOverride(fixture.profile.id, 'T'), isFalse);
      final emptied = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(emptied['proxy-groups'][0]['proxies'], ['REJECT']);
      await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
        tor,
      ]);
      expect(await fixture.readStore(), [tor]);
    },
  );

  test(
    'subscription name collision cannot be replaced by restored carrier',
    () async {
      final fixture = ManualProfileFixture('carrier-refresh-collision');
      await fixture.init();
      addTearDown(fixture.dispose);
      await fixture.seed(0);
      await fixture.configFile.writeAsString('{}');
      const tor = <String, dynamic>{'name': 'Select', 'type': 'tor'};
      await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
        tor,
      ]);

      await fixture.configFile.writeAsString('''
proxies:
  - {name: Select, type: ss, server: node.example, port: 443, cipher: aes-128-gcm, password: fixture}
proxy-groups:
  - {name: Main, type: select, proxies: [Select]}
rules: ['MATCH,Main']
''');

      await expectLater(
        ManualProxyHelper.restoreManualProxies(fixture.profile),
        throwsStateError,
      );
      final refreshed =
          loadYaml(await fixture.configFile.readAsString()) as Map;
      expect((refreshed['proxies'] as List).single['type'], 'ss');
      expect(await fixture.readStore(), [tor]);
    },
  );

  test(
    'manual nodes survive refresh without joining health check groups',
    () async {
      final fixture = ManualProfileFixture('carrier-refresh');
      await fixture.init();
      addTearDown(fixture.dispose);
      await fixture.seed(0);
      final nodes = ManualProxyHelper.parseMultipleLinks(
        'psiphon://?region=NO&mode=auto#P\ntor://?bridges=first&relays=off#T',
      );
      await fixture.configFile.writeAsString('{}');
      await ManualProxyHelper.addOrUpdateProxiesToProfile(
        fixture.profile,
        nodes,
      );
      final first = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(first['proxy-groups'][0]['proxies'], ['P', 'T']);
      expect(await fixture.readStore(), nodes);
      await fixture.configFile.writeAsString('''
proxy-groups:
  - {name: Select, type: select, proxies: [REJECT]}
  - {name: Test, type: url-test, proxies: [REJECT]}
  - {name: Other, type: fallback, proxies: [REJECT]}
  - {name: Wildcard, type: url-test, include-all: true}
rules: ['MATCH,Select']
''');
      await ManualProxyHelper.restoreManualProxies(fixture.profile);
      final restored = loadYaml(await fixture.configFile.readAsString()) as Map;
      expect(restored['proxies'], nodes);
      expect(restored['proxy-groups'][0]['proxies'], ['REJECT', 'P', 'T']);
      expect(restored['proxy-groups'][1]['proxies'], ['REJECT']);
      expect(restored['proxy-groups'][2]['proxies'], ['REJECT']);
      expect(restored['proxy-groups'][3], {
        'name': 'Wildcard',
        'type': 'url-test',
        'include-all': true,
      });
      final original = await fixture.configFile.readAsString();
      await expectLater(
        ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          {'type': 'tor', 'name': 'T', 'bridges': 'own'},
        ]),
        throwsFormatException,
      );
      expect(await fixture.configFile.readAsString(), original);
      expect(await fixture.readStore(), nodes);
    },
  );
}
