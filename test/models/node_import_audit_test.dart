import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:fluxora/models/node_share_link.dart';

void main() {
  for (final type in [
    'http',
    'socks5',
    'trojan',
    'hysteria2',
    'anytls',
    'tuic',
    'ssh',
    'shadow-tls',
    'ss',
    'ssr',
  ]) {
    test('$type preserves encoded credentials through export and import', () {
      final source = <String, dynamic>{
        'name': '审计节点',
        'type': type,
        'server': '2001:db8::1',
        'port': 8443,
        'username': 'user@example',
        'uuid': 'b83cda07-a309-4783-8026-c0f6dff99485',
        'password': 'p@ss:word/%中文',
        'cipher': 'aes-128-gcm',
      };
      final link = NodeShareLink.fromProxy(source)!;
      final parsed = ManualProxyHelper.parseShareLink(link)!;
      expect(parsed['password'], source['password']);
      expect(parsed['server'], source['server']);
      if (type == 'http' || type == 'socks5' || type == 'ssh') {
        expect(parsed['username'], source['username']);
      }
    });
  }

  test('SOCKS without a port uses the SOCKS default', () {
    expect(
      ManualProxyHelper.parseShareLink('socks5://proxy.example')!['port'],
      1080,
    );
  });

  test('SS accepts plain and legacy base64 credentials without truncation', () {
    const password = 'p@ss:word/%中文';
    final links = [
      'ss://aes-128-gcm:${Uri.encodeComponent(password)}@[2001:db8::1]:8388',
      'ss://${base64Encode(utf8.encode('aes-128-gcm:$password@[2001:db8::1]:8388'))}',
    ];
    for (final link in links) {
      final parsed = ManualProxyHelper.parseShareLink(link);
      expect(parsed?['password'], password);
      expect(parsed?['server'], '2001:db8::1');
      expect(parsed?['port'], 8388);
    }
  });

  test('legacy SS credentials decode with and without Base64 padding', () {
    const legacyCredentials = 'aes-128-gcm:pass@edge.example:8388';
    final padded = base64Encode(utf8.encode(legacyCredentials));
    expect(padded.endsWith('='), isTrue);
    for (final credentials in [padded, padded.replaceAll(RegExp(r'=+$'), '')]) {
      final parsed = ManualProxyHelper.parseShareLink('ss://$credentials');
      expect(parsed?['cipher'], 'aes-128-gcm');
      expect(parsed?['password'], 'pass');
      expect(parsed?['server'], 'edge.example');
      expect(parsed?['port'], 8388);
    }
  });

  test('SS links with unsupported plugin query options are rejected', () {
    expect(
      ManualProxyHelper.parseShareLink(
        'ss://aes-128-gcm:secret@edge.example:8388'
        '?plugin=obfs-local%3Bobfs%3Dhttp#plugin-node',
      ),
      isNull,
    );
  });

  test('WireGuard private keys survive URI encoding', () {
    final key = base64Encode(List.filled(32, 255));
    final source = {
      'name': 'WG',
      'type': 'wireguard',
      'server': '2001:db8::1',
      'port': 51820,
      'private-key': key,
      'public-key': base64Encode(List.filled(32, 1)),
      'ip': '10.0.0.2',
    };
    final parsed = ManualProxyHelper.parseShareLink(
      NodeShareLink.fromProxy(source)!,
    );
    expect(parsed?['private-key'], key);
    expect(parsed?['server'], source['server']);
  });

  test(
    'batch import accepts a complete JSON profile and multiline YAML node',
    () {
      final node = {
        'name': 'Local',
        'type': 'socks5',
        'server': 'localhost',
        'port': 1080,
      };
      expect(
        ManualProxyHelper.parseMultipleLinks(
          jsonEncode({
            'proxies': [node],
          }),
        ),
        [node],
      );
      expect(
        ManualProxyHelper.parseMultipleLinks(
          'name: Local\ntype: socks5\nserver: localhost\nport: 1080',
        ),
        [node],
      );
      expect(
        ManualProxyHelper.parseMultipleLinks(
          '{name: Local, type: socks5, server: localhost, port: 1080}',
        ),
        [node],
      );
    },
  );

  for (final scheme in ['trojan', 'hysteria2', 'tuic', 'vless']) {
    test(
      '$scheme only disables certificate validation when explicitly requested',
      () {
        final base = '$scheme://id:password@edge.example:443?security=tls';
        expect(
          ManualProxyHelper.parseShareLink(base)!['skip-cert-verify'],
          isNot(true),
        );
        expect(
          ManualProxyHelper.parseShareLink(
            '$base&allowInsecure=1',
          )!['skip-cert-verify'],
          true,
        );
      },
    );
  }

  test('unsupported or ambiguous legacy import schemes remain rejected', () {
    for (final scheme in [
      'trojan-go',
      'awg',
      'amnezia',
      'amneziawg',
      'juicity',
      'naive',
      'naive+https',
    ]) {
      expect(
        ManualProxyHelper.parseShareLink('$scheme://test@edge.example:443'),
        isNull,
      );
    }
  });

  test('removed Tor and Psiphon links are no longer imported', () {
    expect(
      ManualProxyHelper.parseShareLink('tor://?bridges=first#Tor'),
      isNull,
    );
    expect(
      ManualProxyHelper.parseShareLink('psiphon://?mode=auto#Psiphon'),
      isNull,
    );
    expect(
      ManualProxyHelper.parseMultipleLinks(
        'tor://?bridges=first#Tor\npsiphon://?mode=auto#Psiphon',
      ),
      isEmpty,
    );
  });
}
