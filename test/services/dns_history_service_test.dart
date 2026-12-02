import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fluxora/common/request.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final access = DnsControllerAccess.fromEndpoint(
    '127.0.0.1:19090',
    'test-secret',
  );
  Response<dynamic> response({int status = 200, Object? data}) => Response(
    requestOptions: RequestOptions(path: '/dns/events'),
    statusCode: status,
    data: data ?? {'enabled': false, 'capacity': 300, 'events': []},
  );
  Matcher failure(DnsQueryFailure value) => throwsA(
    isA<DnsQueryException>().having((e) => e.failure, 'failure', value),
  );

  test(
    'history uses authenticated local GET POST DELETE without redirects',
    () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));
      final calls = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls.add(options);
            expect(options.uri, Uri.parse('http://127.0.0.1:19090/dns/events'));
            expect(options.headers['Authorization'], 'Bearer test-secret');
            expect(options.followRedirects, false);
            handler.resolve(response());
          },
        ),
      );
      final client = Request(controllerDio: dio);
      final service = DnsQueryService(
        controllerLoader: () async => access,
        historyRequest: client.dnsHistory,
      );
      await service.history();
      await service.history(enabled: true);
      await service.history(enabled: false);
      await service.history(clear: true);
      expect(calls.map((c) => c.method), ['GET', 'POST', 'POST', 'DELETE']);
      expect(calls[1].data, {'enabled': true});
      expect(calls[2].data, {'enabled': false});
      expect(calls.last.data, isNull);
      await expectLater(
        client.dnsHistory(
          controller: Uri.parse('http://example.com:9090'),
          secret: 'test-secret',
          cancelToken: CancelToken(),
          timeout: const Duration(seconds: 1),
        ),
        throwsFormatException,
      );
      expect(calls, hasLength(4));
    },
  );

  test('cancelled renewal finishes before pause and next page start', () async {
    final pending = Completer<Response<dynamic>>();
    final began = Completer<void>();
    final commands = <bool?>[];
    final service = DnsQueryService(
      controllerLoader: () async => access,
      historyRequest:
          ({
            required controller,
            required secret,
            required cancelToken,
            required timeout,
            bool? enabled,
            bool clear = false,
          }) {
            commands.add(enabled);
            if (commands.length == 1) {
              began.complete();
              return pending.future;
            }
            return Future.value(response());
          },
    );
    final token = CancelToken();
    final first = service.history(enabled: true, cancelToken: token);
    final cancelled = expectLater(first, failure(DnsQueryFailure.cancelled));
    await began.future;
    token.cancel();
    await cancelled;
    final pause = service.history(enabled: false);
    final resume = service.history(enabled: true);
    await Future<void>.delayed(Duration.zero);
    expect(commands, [true]);
    pending.complete(response());
    await Future.wait([pause, resume]);
    expect(commands, [true, false, true]);
  });

  test(
    'history reports missing core unsupported auth and malformed data',
    () async {
      await expectLater(
        DnsQueryService(controllerLoader: () async => null).history(),
        failure(DnsQueryFailure.coreNotReady),
      );
      for (final entry in [
        (404, null, DnsQueryFailure.unsupported),
        (401, null, DnsQueryFailure.unauthorized),
        (200, {'invalid': true}, DnsQueryFailure.invalidResponse),
      ]) {
        final service = DnsQueryService(
          controllerLoader: () async => access,
          historyRequest:
              ({
                required controller,
                required secret,
                required cancelToken,
                required timeout,
                bool? enabled,
                bool clear = false,
              }) async => response(status: entry.$1, data: entry.$2),
        );
        await expectLater(service.history(), failure(entry.$3));
      }
    },
  );
}
