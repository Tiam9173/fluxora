import 'dart:convert';

import 'package:fluxora/common/dns_config_document.dart';
import 'package:fluxora/common/task.dart';
import 'package:fluxora/common/preferences.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const document = '''
dns:
  enable: true
  listen: 127.0.0.1:1053
  nameserver: [1.1.1.1]
  default-nameserver: [114.114.114.114]
  ipv6-timeout: 230
  listen-routing-mark: 42
  cache-max-size: 4096
  fake-ip-filter: ['*']
  fake-ip-filter-bypass: ['+.internal']
  fake-ip-disable-mapping: true
  nameserver-policy:
    '+.example.test': [1.1.1.1, 'https://dns.example/dns-query#h3=true']
    '+.comma.test': 'https://dns.example/dns-query?arg=a,b'
  proxy-server-nameserver-policy:
    '+.node.test': [9.9.9.9, 8.8.8.8]
  fallback-filter:
    geosite: [private]
''';

  test(
    'full YAML preserves fields, policy arrays and resolver URI commas',
    () async {
      final dns = parseDnsConfigDocument(document);
      expect(dns.ipv6Timeout, 230);
      expect(dns.listenRoutingMark, 42);
      expect(dns.cacheMaxSize, 4096);
      expect(dns.fakeIpFilterBypass, ['+.internal']);
      expect(dns.fakeIpDisableMapping, isTrue);
      expect(dns.toCoreJson()['fake-ip-disable-mapping'], isTrue);
      expect(dns.fallbackFilter.geosite, ['private']);
      expect(dns.nameserverPolicy['+.example.test'], hasLength(2));
      expect(
        dns.toCoreJson()['nameserver-policy']['+.comma.test'],
        'https://dns.example/dns-query?arg=a,b',
      );
      final yaml = await encodeYamlTask({'dns': dns.toCoreJson()});
      expect(yaml, isNot(contains('x-fluxora')));
      expect(parseDnsConfigDocument(yaml), dns);
      expect(Dns.safeDnsFromJson(jsonDecode(jsonEncode(dns))), dns);
    },
  );

  test(
    'edited values survive preferences reload and legacy-default migration',
    () async {
      SharedPreferences.setMockInitialValues({});
      final dns = parseDnsConfigDocument(document);
      final settings = Config(
        themeProps: defaultThemeProps,
      ).copyWith.patchClashConfig(dns: dns);
      expect(await preferences.saveConfig(settings), isTrue);
      final restored = await preferences.getConfig();
      expect(restored!.patchClashConfig.dns, dns);
    },
  );

  test('form edits preserve untouched list and URI values', () {
    final dns = parseDnsConfigDocument(document);
    final values = dnsPolicyFormValues(dns)
      ..['+.new.test'] = '8.8.8.8; 9.9.9.9';
    final updated = updateDnsPolicyFromForm(dns, values);
    expect(updated['+.example.test'], dns.nameserverPolicy['+.example.test']);
    expect(updated['+.comma.test'], dns.nameserverPolicy['+.comma.test']);
    expect(updated['+.new.test'], ['8.8.8.8', '9.9.9.9']);
  });

  test('legacy DNS documents retain real IP mapping by default', () {
    final dns = parseDnsConfigDocument('enhanced-mode: fake-ip');
    expect(dns.fakeIpDisableMapping, isFalse);
    expect(Dns.safeDnsFromJson({}).fakeIpDisableMapping, isFalse);
  });

  test('legacy form resolvers still expand into Core lists', () {
    const dns = Dns(nameserverPolicy: {'+.test': '1.1.1.1, 9.9.9.9'});
    expect(dns.toCoreJson()['nameserver-policy']['+.test'], [
      '1.1.1.1',
      '9.9.9.9',
    ]);
  });

  test('policy reordering is observable and survives serialization', () async {
    final first = parseDnsConfigDocument(
      'nameserver-policy: {"+.test": 1.1.1.1, "*.test": 9.9.9.9}',
    );
    final second = parseDnsConfigDocument(
      'nameserver-policy: {"*.test": 9.9.9.9, "+.test": 1.1.1.1}',
    );
    expect(first, isNot(second));
    expect(
      parseDnsConfigDocument(await encodeYamlTask(second.toCoreJson())),
      second,
    );
  });

  for (final invalid in [
    '',
    '[]',
    'dns: []',
    'dns: {}\nrules: []',
    'namesrever: [1.1.1.1]',
    'nameserver: 1.1.1.1',
    'ipv6-timeout: -1',
    'ipv6-timeout: 1.2',
    'enable: yes',
    'fake-ip-disable-mapping: 1',
    'fallback-filter: {unknown: true}',
    'cache-algorithm: unknown',
    'nameserver-policy: {test: []}',
    'nameserver-policy: {test: 3}',
    'nameserver: null',
    'x-fluxora-dns-version: 0',
  ]) {
    test('rejects invalid DNS document: $invalid', () {
      expect(() => parseDnsConfigDocument(invalid), throwsA(anything));
    });
  }
}
