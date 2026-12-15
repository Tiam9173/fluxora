import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/backup_secret_policy.dart';

void main() {
  const profile = 'profiles/test.yml';
  const provider = 'profiles/providers/test/cache.dat';

  test('nested and embedded keys require sealing for every raw copy', () {
    for (final document in [
      'proxies: [{network-secret: a}]',
      'proxies: [{"Auth_Key": b}]',
      r'proxies: [{"identity\u002dsecret": c}]',
      'identitySecret: |\n  synthetic',
      'base: &base {networkSecret: 42}\nproxies: [*base]',
      '# network-secret: "synthetic"\nproxies: []',
      'url: https://host.invalid/synthetic',
      'payload: "https://user:fixture@example.invalid/"',
      'proxies: [{password: 42}]',
      'peer: {login-url: https://test.invalid/}',
      'token: true',
      'proxies: [{uuid: fixture}]',
      'script: "auth-key = test"',
      'opaque',
      'proxies: [',
      'proxies: []\n---\nother: {}',
    ]) {
      for (final name in [profile, provider]) {
        expect(backupRequiresEncryption(name, utf8.encode(document)), isTrue);
      }
    }
    expect(backupRequiresEncryption(provider, [0xff, 0x00, 0xff]), isTrue);
  });

  test('structured settings and scripts must not create a second copy', () {
    for (final item in [
      {'content': 'function main() {}'},
      {'credentialRef': 'synthetic'},
      {'authKey': 'synthetic'},
      {'network-secret': 'synthetic'},
      {'identity_secret': 'synthetic'},
      {'networkDetectionUrl': 'https://host.invalid/?token=stub'},
      {'url': 'https://host.invalid/subscription'},
    ]) {
      final bytes = utf8.encode(
        jsonEncode({
          'nested': [item],
        }),
      );
      expect(backupRequiresEncryption('config.json', bytes), isTrue);
    }
  });

  test('ordinary local rules and empty public fields remain exportable', () {
    expect(
      backupRequiresEncryption(profile, utf8.encode('rules: [MATCH]')),
      isFalse,
    );
    expect(
      backupRequiresEncryption(
        'config.json',
        utf8.encode('{"password":null,"authentication":[],"url":""}'),
      ),
      isFalse,
    );
  });
}
