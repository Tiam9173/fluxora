import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/dns_query.dart';

void main() {
  test(
    'diagnostic server accepts protocols and rejects configuration or credentials',
    () {
      for (final input in [
        '1.1.1.1',
        '[::1]:5353',
        '2001:db8::1',
        'tcp://dns.example:53',
        'tls://dns.example',
        'https://dns.example/dns-query',
        'quic://dns.example',
      ]) {
        expect(
          () => normalizeDnsQueryServer(input),
          returnsNormally,
          reason: input,
        );
      }
      for (final input in [
        '',
        'https://user:secret@dns.example',
        'https://dns.example?token=secret',
        'https://dns.example#DIRECT',
        'http://dns.example',
        'file:///tmp/dns',
        'udp://1.1.1.1:0',
        'udp://1.1.1.1:65536',
        'udp://1.1.1.1/path',
        'bad\nserver',
      ]) {
        expect(
          () => normalizeDnsQueryServer(input),
          throwsFormatException,
          reason: input,
        );
      }
    },
  );

  test('response source and duration must be authentic and finite', () {
    for (final metadata in [
      {'Source': 'system', 'DurationMs': 2},
      {'Source': 'core', 'DurationMs': -1},
      {'Source': 'core', 'DurationMs': double.infinity},
    ]) {
      expect(
        () => DnsQueryResult.fromJson(
          {'Status': 0, ...metadata},
          name: 'example.test',
          type: DnsRecordType.a,
        ),
        throwsFormatException,
      );
    }
  });
  test(
    'normalizes case, IDNs and root dots without losing DNS owner labels',
    () {
      expect(normalizeDnsQueryName(' Example.COM. '), 'example.com.');
      expect(normalizeDnsQueryName('例子。测试'), 'xn--fsqu00a.xn--0zwm56d');
      expect(normalizeDnsQueryName('bücher.example'), 'xn--bcher-kva.example');
      expect(
        normalizeDnsQueryName('XN--BCHER-KVA.example'),
        'xn--bcher-kva.example',
      );
      expect(
        normalizeDnsQueryName('_dmarc.3com.example'),
        '_dmarc.3com.example',
      );
      expect(normalizeDnsQueryName('a.b'), 'a.b');
      expect(normalizeDnsQueryName('localhost'), 'localhost');
    },
  );

  test(
    'rejects URLs, IPs, malformed labels, hidden controls and oversized names',
    () {
      for (final input in [
        '',
        ' ',
        '.',
        'example..com',
        'example.com..',
        '-bad.example',
        'bad-.example',
        'https://example.com',
        'example.com/path',
        'user@example.com',
        '127.0.0.1',
        '[::1]',
        '::1',
        'example.com:53',
        'exa mple.com',
        'example.com\n',
        'exa\u200bmple.com',
        'example.com?type=A',
        '*.example.com',
        'xn--.example',
        '${'a' * 64}.example',
        List.filled(5, 'a' * 63).join('.'),
      ]) {
        expect(isDnsQueryName(input), false, reason: input);
        expect(
          () => normalizeDnsQueryName(input),
          throwsFormatException,
          reason: input,
        );
      }
    },
  );

  test(
    'parses local Mihomo questions and preserves RR sections and long TXT',
    () {
      final txt = '"v=spf1 ${'include:example.test ' * 60}" "second chunk"';
      final result = DnsQueryResult.fromJson(
        {
          'Status': 0,
          'Question': [
            {'Name': 'example.test.', 'Qtype': 16, 'Qclass': 1},
          ],
          'Answer': [
            {'name': 'example.test.', 'type': 16, 'TTL': 120, 'data': txt},
            {
              'name': 'example.test.',
              'type': 5,
              'TTL': 0,
              'data': 'alias.test.',
            },
          ],
          'Authority': [
            {
              'name': 'test.',
              'type': 6,
              'TTL': 60,
              'data': 'ns.test. host.test. 1 2 3 4 5',
            },
          ],
          'Additional': [
            {'name': 'ns.test.', 'type': 28, 'TTL': 10, 'data': '2001:db8::1'},
          ],
          'TC': true,
        },
        name: 'example.test',
        type: DnsRecordType.txt,
      );
      expect(result.status, 'NOERROR');
      expect(result.answers, hasLength(2));
      expect(result.answers.first.data, txt);
      expect(result.answers.last.ttl, 0);
      expect(result.authority.single.type, 6);
      expect(result.additional.single.data, '2001:db8::1');
      expect(result.truncated, true);
      expect(result.copyText, contains(txt));
      expect(result.copyText, contains('[Authority]'));
      expect(result.copyText, contains('[Additional]'));
    },
  );

  test('keeps NOERROR empty, NXDOMAIN, SERVFAIL and REFUSED distinct', () {
    for (final entry in {
      0: 'NOERROR',
      2: 'SERVFAIL',
      3: 'NXDOMAIN',
      5: 'REFUSED',
      42: 'RCODE 42',
    }.entries) {
      final result = DnsQueryResult.fromJson(
        {'Status': entry.key},
        name: 'example.test',
        type: DnsRecordType.a,
      );
      expect(result.status, entry.value);
      expect(result.answers, isEmpty);
    }
  });

  test(
    'missing RR fields remain unknown and malformed responses are rejected',
    () {
      final record = DnsResourceRecord.fromJson({});
      expect(record.name, isNull);
      expect(record.type, isNull);
      expect(record.ttl, isNull);
      expect(record.data, isNull);
      for (final body in [
        null,
        {},
        {'Status': '0'},
        {'Status': -1},
        {'Status': 0, 'Answer': 'bad'},
        {
          'Status': 0,
          'Answer': [1],
        },
        {
          'Status': 0,
          'Answer': [
            {'TTL': -1},
          ],
        },
        {
          'Status': 0,
          'Question': [
            {'Name': 'other.test.', 'Qtype': 1},
          ],
        },
        {
          'Status': 0,
          'Question': [
            {'Name': 'example.test.', 'Qtype': 28},
          ],
        },
      ]) {
        expect(
          () => DnsQueryResult.fromJson(
            body,
            name: 'example.test',
            type: DnsRecordType.a,
          ),
          throwsFormatException,
        );
      }
    },
  );
}
