import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/request.dart';
import 'package:path/path.dart' as p;

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body, {this.status = 200});
  final List<int> body;
  final int status;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(body, status);
  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory home;
  setUp(() async {
    home = await Directory.systemTemp.createTemp('fluxora_download_test_');
  });
  tearDown(() async {
    await home.delete(recursive: true);
  });

  for (final scenario in [
    'valid',
    'truncated',
    'oversized',
    'checksum',
    'cancelled',
    'http error',
  ]) {
    test(
      'verified file: $scenario preserves the previous file on failure',
      () async {
        final expected = List.generate(128, (i) => i);
        final bytes = switch (scenario) {
          'truncated' => expected.sublist(0, 64),
          'oversized' => [...expected, 0],
          'checksum' => List.filled(128, 1),
          _ => expected,
        };
        final dio = Dio()
          ..httpClientAdapter = _Adapter(
            bytes,
            status: scenario == 'http error' ? 503 : 200,
          );
        final request = Request(dio: dio);
        final target = File(p.join(home.path, 'resource'));
        await target.writeAsString('existing');
        final token = CancelToken();
        final future = request.downloadVerifiedFile(
          uri: Uri.parse('https://raw.githubusercontent.com/test/resource'),
          target: target,
          expectedSize: expected.length,
          expectedDigest: sha256.convert(expected).toString(),
          cancelToken: token,
          onProgress: (_, _) {
            if (scenario == 'cancelled') token.cancel();
          },
        );
        if (scenario == 'valid') {
          await future;
          expect(await target.readAsBytes(), expected);
        } else {
          await expectLater(future, throwsA(anything));
          expect(await target.readAsString(), 'existing');
        }
        expect(await home.list().map((e) => p.basename(e.path)).toList(), [
          'resource',
        ]);
        dio.close(force: true);
      },
    );
  }
}
