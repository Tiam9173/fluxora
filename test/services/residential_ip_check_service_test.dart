import 'package:dio/dio.dart';
import 'package:fluxora/models/chain_proxy.dart';
import '../support/residential_proxy_fixture.dart';
import 'package:fluxora/services/residential_ip_check_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('real loopback proxy authentication and HTTPS', () {
    late ResidentialProxyFixture fixture;
    setUp(() async {
      fixture = ResidentialProxyFixture();
      await fixture.start();
    });
    tearDown(() => fixture.close());

    test(
      'SOCKS credentials, fragmented replies, chunked HTTPS and exit',
      () async {
        fixture.fragmented = true;
        final result = await fixture.service().check(fixture.proxy);
        expect(
          result.verdict,
          ResidentialIpVerdict.usable,
          reason: result.message,
        );
        expect(result.authentication, ProxyAuthentication.verified);
        expect(result.tunnelEstablished, isTrue);
        expect(result.exitIp, '198.51.100.42');
        expect(
          result.looksHosted,
          isNull,
          reason: 'no residential classification was supplied',
        );
        expect(fixture.credentials.single, (fixture.user, fixture.password));
        expect(fixture.targets.single, ('localhost', fixture.echo.port));
        expect(fixture.echoRequests, 1);
      },
    );
    test('wrong SOCKS password is rejected before any exit request', () async {
      final result = await fixture.service().check(
        fixture.proxy.copyWith(password: 'wrong-secret'),
      );
      expect(result.verdict, ResidentialIpVerdict.authFailed);
      expect(result.authentication, ProxyAuthentication.rejected);
      expect(result.exitIp, isNull);
      expect(fixture.echoRequests, 0);
      expect(result.message, isNot(contains('wrong-secret')));
    });
    test(
      'no-auth server does not claim to have verified the password',
      () async {
        fixture.method = 0;
        fixture.ipv6Reply = true;
        final result = await fixture.service().check(
          fixture.proxy.copyWith(password: 'ignored'),
        );
        expect(result.isUsable, isTrue);
        expect(result.authentication, ProxyAuthentication.notRequired);
        expect(fixture.credentials, isEmpty);
      },
    );
    test('target denial retains accepted authentication', () async {
      fixture.connectReply = 5;
      final result = await fixture.service().check(fixture.proxy);
      expect(result.verdict, ResidentialIpVerdict.targetFailed);
      expect(result.authentication, ProxyAuthentication.verified);
      expect(result.tunnelEstablished, isFalse);
    });
    test('unsupported method is not labelled incorrect password', () async {
      fixture.method = 255;
      final result = await fixture.service().check(fixture.proxy);
      expect(result.verdict, ResidentialIpVerdict.unsupported);
      expect(result.authentication, ProxyAuthentication.notChecked);
    });
    test('invalid protocol version fails without querying exit', () async {
      fixture.malformed = true;
      expect(
        (await fixture.service().check(fixture.proxy)).verdict,
        ResidentialIpVerdict.protocolError,
      );
      expect(fixture.echoRequests, 0);
    });
    test('premature EOF is not proof of a bad password', () async {
      fixture.eof = true;
      final result = await fixture.service().check(fixture.proxy);
      expect(result.verdict, ResidentialIpVerdict.unreachable);
      expect(result.authentication, ProxyAuthentication.notChecked);
    });
    test('silent handshake has a total deadline', () async {
      fixture.silent = true;
      final result = await fixture
          .service(timeout: const Duration(milliseconds: 150))
          .check(fixture.proxy)
          .timeout(const Duration(seconds: 2));
      expect(result.verdict, ResidentialIpVerdict.timedOut);
    });
    test('cancelling a pending handshake closes it promptly', () async {
      fixture.silent = true;
      final cancel = CancelToken();
      final pending = fixture.service().check(
        fixture.proxy,
        cancelToken: cancel,
      );
      await fixture.connected.future;
      cancel.cancel();
      final result = await pending.timeout(const Duration(seconds: 1));
      expect(result.verdict, ResidentialIpVerdict.cancelled);
    });
    test(
      'credentials are validated in UTF-8 bytes before connecting',
      () async {
        final result = await fixture.service().check(
          fixture.proxy.copyWith(username: '汉' * 100),
        );
        expect(result.verdict, ResidentialIpVerdict.invalidInput);
        expect(fixture.connected.isCompleted, isFalse);
      },
    );
    test('unsupported encrypted protocols never succeed on just TCP', () async {
      final result = await fixture.service().check(
        fixture.proxy.copyWith(protocol: ChainProxyProtocol.vless),
      );
      expect(result.verdict, ResidentialIpVerdict.unsupported);
      expect(fixture.connected.isCompleted, isFalse);
    });
    test('HTTP retries only the same target after a Basic challenge', () async {
      fixture.protocol = ChainProxyProtocol.http;
      final result = await fixture.service().check(fixture.proxy);
      expect(
        result.verdict,
        ResidentialIpVerdict.usable,
        reason: result.message,
      );
      expect(result.authentication, ProxyAuthentication.verified);
      expect(fixture.requests.length, 2);
      expect(fixture.requests.first, isNot(contains('Proxy-Authorization')));
      expect(fixture.requests.last, contains('Proxy-Authorization: Basic'));
    });
    test('HTTP 407 after credentials is an authentication failure', () async {
      fixture.protocol = ChainProxyProtocol.http;
      final result = await fixture.service().check(
        fixture.proxy.copyWith(password: 'wrong'),
      );
      expect(result.verdict, ResidentialIpVerdict.authFailed);
      expect(fixture.echoRequests, 0);
    });
    test('HTTP without a challenge reports no authentication', () async {
      fixture.protocol = ChainProxyProtocol.http;
      fixture.method = 0;
      final result = await fixture.service().check(fixture.proxy);
      expect(result.isUsable, isTrue);
      expect(result.authentication, ProxyAuthentication.notRequired);
      expect(fixture.requests.length, 1);
    });
    test(
      'HTTP target failure is distinct from authentication failure',
      () async {
        fixture.protocol = ChainProxyProtocol.http;
        fixture.httpStatus = 502;
        expect(
          (await fixture.service().check(fixture.proxy)).verdict,
          ResidentialIpVerdict.targetFailed,
        );
      },
    );
    test('unsupported HTTP challenge is not sent Basic credentials', () async {
      fixture.protocol = ChainProxyProtocol.http;
      fixture.challenge = 'Digest realm="test"';
      expect(
        (await fixture.service().check(fixture.proxy)).verdict,
        ResidentialIpVerdict.unsupported,
      );
      expect(fixture.requests.length, 1);
    });
    test('untrusted HTTPS certificate is rejected', () async {
      final result = await fixture.service(trusted: false).check(fixture.proxy);
      expect(result.verdict, ResidentialIpVerdict.certificateError);
      expect(result.authentication, ProxyAuthentication.verified);
      expect(result.exitIp, isNull);
    });
    for (final payload in <Object>[
      'not json',
      {'ip': 'not-an-ip'},
      {'ip': 42},
      'x' * 70000,
    ]) {
      test(
        'invalid or oversized echo cannot produce a successful result ${payload.toString().length}',
        () async {
          fixture.payload = payload;
          final result = await fixture.service().check(fixture.proxy);
          expect(result.verdict, ResidentialIpVerdict.invalidResponse);
          expect(result.authentication, ProxyAuthentication.verified);
        },
      );
    }
    test('HTTP error page is not interpreted as an exit', () async {
      fixture.echoStatus = 503;
      expect(
        (await fixture.service().check(fixture.proxy)).verdict,
        ResidentialIpVerdict.invalidResponse,
      );
    });
    test('fixed content length and IPv6 exit are parsed', () async {
      fixture.chunked = false;
      fixture.payload = {'ip': '2001:db8::42'};
      final result = await fixture.service().check(fixture.proxy);
      expect(result.exitIp, '2001:db8::42');
      expect(result.isUsable, isTrue);
    });
    test(
      'mixed route still authenticates the chosen residential proxy',
      () async {
        final mixed = ResidentialProxyFixture()
          ..method = 0
          ..forward = true;
        await mixed.start();
        try {
          final result = await fixture.service().check(
            fixture.proxy,
            mixedPort: mixed.server.port,
          );
          expect(result.isUsable, isTrue, reason: result.message);
          expect(mixed.targets.single, ('127.0.0.1', fixture.server.port));
          expect(fixture.credentials.single, (fixture.user, fixture.password));
          expect(result.authentication, ProxyAuthentication.verified);
          final bad = await fixture.service().check(
            fixture.proxy.copyWith(password: 'wrong'),
            mixedPort: mixed.server.port,
          );
          expect(bad.verdict, ResidentialIpVerdict.authFailed);
        } finally {
          await mixed.close();
        }
      },
    );
    test(
      'TLS residential proxy retains certificate validation and nested HTTPS',
      () async {
        fixture.tlsProxy = true;
        final result = await fixture.service().check(fixture.proxy);
        expect(result.isUsable, isTrue, reason: result.message);
        expect(result.authentication, ProxyAuthentication.verified);
      },
    );
  });

  group('decideVerdict', () {
    test('a matching exit that is not hosted is usable', () {
      expect(
        ResidentialIpCheckService.decideVerdict(
          exitIp: '38.154.185.97',
          expectedIp: '38.154.185.97',
        ),
        ResidentialIpVerdict.usable,
      );
    });

    test('no exit ip means the proxy could not be reached', () {
      expect(
        ResidentialIpCheckService.decideVerdict(exitIp: null),
        ResidentialIpVerdict.unreachable,
      );
      expect(
        ResidentialIpCheckService.decideVerdict(exitIp: ''),
        ResidentialIpVerdict.unreachable,
      );
    });

    test('a different exit ip is reported as a mismatch', () {
      expect(
        ResidentialIpCheckService.decideVerdict(
          exitIp: '1.2.3.4',
          expectedIp: '38.154.185.97',
        ),
        ResidentialIpVerdict.mismatch,
      );
    });

    test('a hosting/proxy flag downgrades the result', () {
      // 出口对了，但 IP 库认为它是机房：不能用"可用"去骗用户。
      expect(
        ResidentialIpCheckService.decideVerdict(
          exitIp: '38.154.185.97',
          expectedIp: '38.154.185.97',
          looksHosted: true,
        ),
        ResidentialIpVerdict.hosted,
      );
    });

    test('a mismatch outranks the hosting flag', () {
      expect(
        ResidentialIpCheckService.decideVerdict(
          exitIp: '1.2.3.4',
          expectedIp: '38.154.185.97',
          looksHosted: true,
        ),
        ResidentialIpVerdict.mismatch,
      );
    });

    test('without an expectation, the hosting flag is the only filter', () {
      expect(
        ResidentialIpCheckService.decideVerdict(exitIp: '1.2.3.4'),
        ResidentialIpVerdict.usable,
      );
      expect(
        ResidentialIpCheckService.decideVerdict(
          exitIp: '1.2.3.4',
          looksHosted: true,
        ),
        ResidentialIpVerdict.hosted,
      );
    });
  });

  group('describeVerdict', () {
    test('every verdict has a message', () {
      for (final verdict in ResidentialIpVerdict.values) {
        expect(
          ResidentialIpCheckService.describeVerdict(verdict),
          isNotEmpty,
          reason: '$verdict',
        );
      }
    });
  });
}
