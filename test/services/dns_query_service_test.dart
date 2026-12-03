import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/request.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';

Matcher failsWith(DnsQueryFailure failure) => throwsA(
  isA<DnsQueryException>().having((error) => error.failure, 'failure', failure),
);

void main() {
  final access = DnsControllerAccess(
    Uri.parse('http://127.0.0.1:19090'),
    'fake-secret',
  );
  Response<dynamic> response(Object? data, [int status = 200]) => Response(
    requestOptions: RequestOptions(path: '/dns/query'),
    data: data,
    statusCode: status,
  );

  test(
    'system addresses work without a core and do not invent TTL or RCODE',
    () async {
      var controllerReads = 0;
      final service = DnsQueryService(
        controllerLoader: () async {
          controllerReads++;
          return null;
        },
        systemLookup: (name, type) async {
          expect(name, 'example.test');
          expect(type, InternetAddressType.IPv6);
          return [
            InternetAddress('2001:db8::2'),
            InternetAddress('2001:db8::2'),
          ];
        },
      );
      final result = await service.query(
        'example.test',
        type: DnsRecordType.aaaa,
        source: DnsQuerySource.system,
      );
      expect(controllerReads, 0);
      expect(result.answers.single.data, '2001:db8::2');
      expect(result.answers.single.ttl, isNull);
      expect(result.rcode, isNull);
      expect(result.durationMs, isNotNull);
      expect(result.source, DnsQuerySource.system);
    },
  );

  test('system lookup cancellation timeout and errors stay bounded', () async {
    final pending = Completer<List<InternetAddress>>();
    var calls = 0;
    final service = DnsQueryService(
      timeout: const Duration(milliseconds: 40),
      systemLookup: (_, _) {
        calls++;
        return pending.future;
      },
    );
    final token = CancelToken();
    final query = service.query(
      'example.test',
      source: DnsQuerySource.system,
      cancelToken: token,
    );
    token.cancel();
    await expectLater(query, failsWith(DnsQueryFailure.cancelled));
    await expectLater(
      service.query('example.test', source: DnsQuerySource.system),
      failsWith(DnsQueryFailure.timeout),
    );
    pending.complete([InternetAddress('192.0.2.1')]);
    expect(calls, 2);
    final failed = DnsQueryService(
      systemLookup: (_, _) async =>
          throw const SocketException('private resolver information'),
    );
    await expectLater(
      failed.query('example.test', source: DnsQuerySource.system),
      failsWith(DnsQueryFailure.systemLookup),
    );
  });
  test(
    'custom and system source metadata survive the controller boundary',
    () async {
      final calls = <String>[];
      final service = DnsQueryService(
        controllerLoader: () async => access,
        queryRequest:
            ({
              required controller,
              required secret,
              required name,
              required type,
              required source,
              String? server,
              required cancelToken,
              required timeout,
            }) async {
              calls.add(source);
              expect(server, source == 'custom' ? 'udp://1.1.1.1' : null);
              return response({
                'Status': 0,
                'Source': source,
                'DurationMs': 12.5,
              });
            },
      );
      final result = await service.query(
        'example.test',
        type: DnsRecordType.https,
        source: DnsQuerySource.custom,
        server: '1.1.1.1',
      );
      expect(result.source, DnsQuerySource.custom);
      expect(result.durationMs, 12.5);
      expect(result.copyText, contains('12.5 ms'));
      await service.query(
        'example.test',
        source: DnsQuerySource.system,
        type: DnsRecordType.txt,
      );
      await expectLater(
        service.query(
          'example.test',
          source: DnsQuerySource.custom,
          server: 'https://user:secret@example.test/dns-query',
        ),
        failsWith(DnsQueryFailure.invalidServer),
      );
      expect(calls, ['custom', 'system']);
    },
  );

  test(
    'older core cannot silently substitute configured DNS for custom',
    () async {
      final service = DnsQueryService(
        controllerLoader: () async => access,
        queryRequest:
            ({
              required controller,
              required secret,
              required name,
              required type,
              required source,
              String? server,
              required cancelToken,
              required timeout,
            }) async => response({'Status': 0}),
      );
      await expectLater(
        service.query(
          'example.test',
          source: DnsQuerySource.custom,
          server: '1.1.1.1',
        ),
        failsWith(DnsQueryFailure.unsupported),
      );
    },
  );

  test(
    'controller requests use the actual port and Bearer secret without redirects',
    () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));
      var calls = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls++;
            expect(options.uri.host, '127.0.0.1');
            expect(options.uri.port, 19090);
            expect(options.uri.path, '/dns/query');
            expect(options.queryParameters, {
              'name': 'xn--bcher-kva.example.',
              'type': 'AAAA',
              'source': 'core',
            });
            expect(options.headers['Authorization'], 'Bearer fake-secret');
            expect(options.followRedirects, false);
            handler.resolve(
              response({
                'Status': 0,
                'Answer': [
                  {
                    'name': 'xn--bcher-kva.example.',
                    'type': 28,
                    'TTL': 60,
                    'data': '2001:db8::1',
                  },
                ],
              }),
            );
          },
        ),
      );
      final client = Request(controllerDio: dio);
      final service = DnsQueryService(
        controllerLoader: () async => access,
        queryRequest: client.queryDns,
      );
      final result = await service.query(
        'bücher.example.',
        type: DnsRecordType.aaaa,
      );
      expect(result.answers.single.data, '2001:db8::1');
      expect(calls, 1);
    },
  );

  test(
    'all supported record types are sent unchanged and never query a third party',
    () async {
      final types = <String>[];
      final service = DnsQueryService(
        controllerLoader: () async => access,
        queryRequest:
            ({
              required controller,
              required secret,
              required name,
              required type,
              required source,
              String? server,
              required cancelToken,
              required timeout,
            }) async {
              expect(controller, access.uri);
              types.add(type);
              return response({'Status': 0});
            },
      );
      for (final type in DnsRecordType.values) {
        await service.query('example.test', type: type);
      }
      expect(types, [
        'A',
        'AAAA',
        'CNAME',
        'MX',
        'TXT',
        'NS',
        'HTTPS',
        'SRV',
        'SOA',
      ]);
    },
  );

  test('unready core and invalid names never send a request', () async {
    var calls = 0;
    final service = DnsQueryService(
      controllerLoader: () async => null,
      queryRequest:
          ({
            required controller,
            required secret,
            required name,
            required type,
            required source,
            String? server,
            required cancelToken,
            required timeout,
          }) async {
            calls++;
            return response({'Status': 0});
          },
    );
    await expectLater(
      service.query('example.test'),
      failsWith(DnsQueryFailure.coreNotReady),
    );
    await expectLater(
      service.query('https://example.test'),
      failsWith(DnsQueryFailure.invalidName),
    );
    expect(calls, 0);
  });

  test(
    'HTTP and core errors retain distinct categories without exposing body secrets',
    () {
      for (final entry in [
        (401, '', DnsQueryFailure.unauthorized),
        (403, '', DnsQueryFailure.forbidden),
        (404, '', DnsQueryFailure.unsupported),
        (501, '', DnsQueryFailure.unsupported),
        (400, 'invalid query type', DnsQueryFailure.unsupportedType),
        (500, 'DNS section is disabled', DnsQueryFailure.dnsDisabled),
        (500, 'context deadline exceeded', DnsQueryFailure.timeout),
        (504, '', DnsQueryFailure.timeout),
        (
          500,
          'failed upstream https://user:secret@dns.example',
          DnsQueryFailure.serverError,
        ),
        (302, '', DnsQueryFailure.serverError),
      ]) {
        expect(
          () => DnsQueryService.parseResponse(
            response({'message': entry.$2}, entry.$1),
            name: 'example.test',
            type: DnsRecordType.a,
          ),
          failsWith(entry.$3),
        );
      }
      expect(
        () => DnsQueryService.parseResponse(
          response('<html>'),
          name: 'example.test',
          type: DnsRecordType.a,
        ),
        failsWith(DnsQueryFailure.invalidResponse),
      );
    },
  );

  test('timeout cancels the underlying request', () async {
    CancelToken? requestToken;
    final pending = Completer<Response<dynamic>>();
    final service = DnsQueryService(
      controllerLoader: () async => access,
      timeout: const Duration(milliseconds: 5),
      queryRequest:
          ({
            required controller,
            required secret,
            required name,
            required type,
            required source,
            String? server,
            required cancelToken,
            required timeout,
          }) {
            requestToken = cancelToken;
            return pending.future;
          },
    );
    await expectLater(
      service.query('example.test'),
      failsWith(DnsQueryFailure.timeout),
    );
    expect(requestToken!.isCancelled, true);
    pending.complete(response({'Status': 0}));
  });

  test('cancellation is prompt even while loading controller state', () async {
    final loading = Completer<DnsControllerAccess?>();
    final token = CancelToken();
    var calls = 0;
    final service = DnsQueryService(
      controllerLoader: () => loading.future,
      queryRequest:
          ({
            required controller,
            required secret,
            required name,
            required type,
            required source,
            String? server,
            required cancelToken,
            required timeout,
          }) async {
            calls++;
            return response({'Status': 0});
          },
    );
    final outcome = service.query('example.test', cancelToken: token);
    final assertion = expectLater(
      outcome,
      failsWith(DnsQueryFailure.cancelled),
    );
    token.cancel();
    await assertion;
    loading.complete(access);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 0);
  });

  test(
    'controller credentials cannot be sent to non-loopback or malformed endpoints',
    () async {
      for (final endpoint in [
        'dns.example:9090',
        '192.168.0.1:9090',
        '127.0.0.1:9090/path',
        'user@127.0.0.1:9090',
        '127.0.0.1:0',
        '127.0.0.1:9090?name=x',
      ]) {
        expect(
          () => DnsControllerAccess.fromEndpoint(endpoint, 'fake-secret'),
          failsWith(DnsQueryFailure.controllerUnavailable),
        );
      }
      expect(
        DnsControllerAccess.fromEndpoint('[::1]:9090', '').uri.host,
        '::1',
      );
      final client = Request(controllerDio: Dio());
      await expectLater(
        client.queryDns(
          controller: Uri.parse('http://example.com:9090'),
          secret: 'fake-secret',
          name: 'example.test',
          type: 'A',
          cancelToken: CancelToken(),
          timeout: const Duration(seconds: 1),
        ),
        throwsFormatException,
      );
    },
  );
}
