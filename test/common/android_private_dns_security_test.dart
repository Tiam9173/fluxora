import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/dns_override.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const host = 'private.example';
  const strict = ['tls://private.example:853#DIRECT'];

  test(
    'strict DNS never keeps an alternate query path from a subscription',
    () {
      final config = <String, dynamic>{
        'dns': <String, dynamic>{
          'enable': true,
          'enhanced-mode': 'fake-ip',
          'default-nameserver': ['tls://private.example:853'],
          'nameserver': ['192.0.2.53'],
          'fallback': ['https://other.example/dns-query'],
          'fallback-filter': {
            'domain': ['+.example'],
          },
          'nameserver-policy': {
            '+.example': ['192.0.2.54'],
          },
          'proxy-server-nameserver': ['192.0.2.55'],
          'proxy-server-nameserver-policy': {
            '+.example': ['192.0.2.56'],
          },
          'direct-nameserver': ['192.0.2.57'],
          'direct-nameserver-follow-policy': false,
          'respect-rules': true,
        },
        'hosts': {'printer.lan': '192.0.2.2'},
        'rules': ['MATCH,FixedChain'],
      };
      applyAndroidPrivateDnsServer(config, host);
      applyPrivateDnsBypass(config, host);
      final dns = config['dns'] as Map;
      expect(dns['nameserver'], strict);
      expect(dns['fallback'], isEmpty);
      expect(dns['fallback-filter'], isNull);
      expect(dns['proxy-server-nameserver'], strict);
      expect(dns['direct-nameserver'], strict);
      expect(dns['default-nameserver'], ['system']);
      expect(dns['nameserver-policy'], {
        host: ['system'],
      });
      expect(dns['proxy-server-nameserver-policy'], {
        host: ['system'],
      });
      expect(dns['direct-nameserver-follow-policy'], isTrue);
      expect(dns['respect-rules'], isFalse);
      expect(dns['fake-ip-filter-bypass'], [host]);
      expect(config['hosts'], {'printer.lan': '192.0.2.2'});
      expect(config['rules'], ['MATCH,FixedChain']);
    },
  );

  test('strict DNS cannot be disabled by DNS override or script output', () {
    for (final input in [
      null,
      <String, dynamic>{'enable': false},
    ]) {
      final config = <String, dynamic>{'dns': ?input};
      applyAndroidPrivateDnsServer(config, host);
      expect(config['dns']['enable'], isTrue);
      expect(config['dns']['nameserver'], strict);
      expect(config['dns']['fallback'], isEmpty);
    }
  });

  test('no strict provider preserves every subscription DNS setting', () {
    final config = <String, dynamic>{
      'dns': {
        'enable': true,
        'nameserver': ['192.0.2.53'],
        'fallback': ['192.0.2.54'],
      },
      'rules': ['MATCH,Select'],
    };
    final before = jsonEncode(config);
    applyAndroidPrivateDnsServer(config, '');
    applyPrivateDnsBypass(config, null);
    applyAndroidPrivateDnsRules(config, '');
    expect(jsonEncode(config), before);
  });

  test('invalid provider names cannot inject policy, bypass or rules', () {
    for (final invalid in [
      '.',
      '..',
      'bad..example',
      '-bad.example',
      'bad-.example',
      'bad.example..',
      '${'a' * 64}.example',
      '192.0.2.53',
      '[2001:db8::53]',
      'host.example#skip-cert-verify=true',
      'host.example),REJECT',
    ]) {
      final config = <String, dynamic>{
        'dns': {'enable': true, 'enhanced-mode': 'fake-ip'},
        'rules': ['MATCH,Select'],
      };
      final before = jsonEncode(config);
      applyAndroidPrivateDnsServer(config, invalid);
      applyPrivateDnsBypass(config, invalid);
      applyAndroidPrivateDnsRules(config, invalid);
      expect(jsonEncode(config), before, reason: invalid);
    }
  });

  test(
    'canonical provider can be applied repeatedly without config growth',
    () {
      final config = <String, dynamic>{
        'dns': {'enable': true, 'enhanced-mode': 'fake-ip'},
      };
      config['rules'] = ['MATCH,DIRECT'];
      config['fluxora-android-private-dns'] = {
        'server-name': host,
        'dns': Map<String, dynamic>.from(config['dns'] as Map),
        'rules': ['MATCH,DIRECT'],
      };
      void apply(String value) {
        applyAndroidPrivateDnsServer(config, value);
        applyPrivateDnsBypass(config, value);
        applyAndroidPrivateDnsRules(config, value);
      }

      apply('Private.Example.');
      final before = jsonEncode(config);
      for (var i = 0; i < 100; i++) {
        apply(host);
      }
      expect(jsonEncode(config), before);
      const fixtureDir = String.fromEnvironment('PRIVATE_DNS_FIXTURES');
      if (fixtureDir.isNotEmpty) {
        final output = File('$fixtureDir/strict.json');
        output.parent.createSync(recursive: true);
        output.writeAsStringSync(jsonEncode(config));
      }
    },
  );
}
