import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluxora/common/request.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'Fluxora',
      packageName: 'io.fluxora.app',
      version: 'test',
      buildNumber: '0',
    );
  });

  test(
    'stalled subscriptions time out and the same client can download again',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final listener = server.listen((incoming) async {
        if (incoming.uri.path == '/headers') return;
        if (incoming.uri.path == '/body') {
          incoming.response.write('proxies:');
          await incoming.response.flush();
          return;
        }
        incoming.response.write('proxies: []');
        await incoming.response.close();
      });
      addTearDown(() async {
        await listener.cancel();
        await server.close(force: true);
      });
      final client = Request();
      final base = 'http://127.0.0.1:${server.port}';
      final cancellation = CancelToken();
      addTearDown(cancellation.cancel);
      await Future.wait([
        for (final path in ['headers', 'body'])
          expectLater(
            client
                .getFileResponseForUrl('$base/$path', cancelToken: cancellation)
                .timeout(const Duration(seconds: 35)),
            throwsA(
              isA<DioException>().having(
                (e) => e.type,
                'stalled response fails with a receive timeout',
                DioExceptionType.receiveTimeout,
              ),
            ),
          ),
      ]);
      final response = await client.getFileResponseForUrl('$base/ok');
      expect(utf8.decode(response.data as List<int>), 'proxies: []');
    },
    timeout: const Timeout(Duration(seconds: 50)),
  );

  test(
    'legacy profiles verify certificates and preserve download options on restore',
    () {
      final legacy = Profile.fromJson({'id': 'old', 'autoUpdateDuration': 0});
      expect(legacy.skipCertVerify, isFalse);
      expect(legacy.userAgent, isNull);
      final changed = legacy.copyWith(
        skipCertVerify: true,
        userAgent: 'mihomo',
      );
      final restored = Profile.fromJson(
        jsonDecode(jsonEncode(changed.toJson())),
      );
      expect(restored, changed);
      expect(restored.copyWith(label: 'renamed').userAgent, 'mihomo');
    },
  );

  test(
    'custom UA is scoped to one download and retains decompression',
    () async {
      final seen = <String?>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final listener = server.listen((incoming) async {
        seen.add(incoming.headers.value(HttpHeaders.userAgentHeader));
        incoming.response.headers.set(
          HttpHeaders.contentEncodingHeader,
          'gzip',
        );
        incoming.response.add(gzip.encode(utf8.encode('proxies: []')));
        await incoming.response.close();
      });
      addTearDown(() async {
        await listener.cancel();
        await server.close(force: true);
      });
      final client = Request();
      final url = 'http://127.0.0.1:${server.port}/subscription';
      final results = await Future.wait([
        client.getFileResponseForUrl(url, userAgent: 'MyClash/1.0'),
        client.getFileResponseForUrl(url),
      ]);
      expect(seen, unorderedEquals(['MyClash/1.0', globalState.ua]));
      for (final result in results) {
        expect(utf8.decode(result.data as List<int>), 'proxies: []');
      }
      await expectLater(
        client.getFileResponseForUrl(url, userAgent: 'x\r\nInjected: true'),
        throwsA(isA<FormatException>()),
      );
      expect(seen.length, 2);
    },
  );

  test(
    'certificate exception never leaks to concurrent or later downloads',
    () async {
      final security = SecurityContext()
        ..useCertificateChain('test/fixtures/subscription_tls/localhost.pem')
        ..usePrivateKey('test/fixtures/subscription_tls/localhost-key.pem');
      final server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        security,
      );
      var received = 0;
      final listener = server.listen(
        (incoming) async {
          received++;
          incoming.response.write('proxies: []');
          await incoming.response.close();
        },
        onError: (Object _) {
          // Expected client-side rejection of the deliberately untrusted certificate.
        },
      );
      addTearDown(() async {
        await listener.cancel();
        await server.close(force: true);
      });
      final client = Request();
      final url = 'https://127.0.0.1:${server.port}/subscription';
      final rejection = throwsA(isA<DioException>());
      await expectLater(client.getFileResponseForUrl(url), rejection);
      await Future.wait([
        client.getFileResponseForUrl(url, skipCertVerify: true).then((
          response,
        ) {
          expect(utf8.decode(response.data as List<int>), 'proxies: []');
        }),
        expectLater(client.getFileResponseForUrl(url), rejection),
      ]);
      await expectLater(client.getFileResponseForUrl(url), rejection);
      expect(received, 1);
    },
  );
}
