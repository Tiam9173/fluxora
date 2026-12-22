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

class _FallbackAdapter implements HttpClientAdapter {
  _FallbackAdapter(this.body, {required this.failuresBeforeSuccess});

  final List<int> body;
  final int failuresBeforeSuccess;
  final List<Uri> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    if (requests.length <= failuresBeforeSuccess) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromBytes(body, 200);
  }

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

  test(
    'release download falls back to mirrors and verifies the package',
    () async {
      final expected = List.generate(128, (i) => i);
      final adapter = _FallbackAdapter(expected, failuresBeforeSuccess: 2);
      final dio = Dio()..httpClientAdapter = adapter;

      try {
        final request = Request(updateDio: dio);
        final name = 'Fluxora-1.2.3-android-arm64.apk';
        final result = await request.downloadVerifiedReleaseAsset({
          'browser_download_url':
              'https://github.com/Tiam9173/fluxora/releases/download/'
              'v1.2.3/$name',
          'name': name,
          'size': expected.length,
          'digest': 'sha256:${sha256.convert(expected)}',
        }, tempDirectory: home);

        expect(await result.readAsBytes(), expected);
        expect(adapter.requests, [
          Uri.parse(
            'https://github.com/Tiam9173/fluxora/releases/download/'
            'v1.2.3/$name',
          ),
          Uri.parse(
            'https://ghproxy.net/https://github.com/Tiam9173/fluxora/'
            'releases/download/v1.2.3/$name',
          ),
          Uri.parse(
            'https://gh-proxy.com/https://github.com/Tiam9173/fluxora/'
            'releases/download/v1.2.3/$name',
          ),
        ]);
      } finally {
        dio.close(force: true);
      }
    },
  );

  test('release mirrors never bypass the official digest check', () async {
    final expected = List.generate(128, (i) => i);
    final adapter = _Adapter(List.filled(expected.length, 0));
    final dio = Dio()..httpClientAdapter = adapter;
    final name = 'Fluxora-1.2.3-android-arm64.apk';
    final target = File(p.join(home.path, 'fluxora-updates', name));
    await target.parent.create(recursive: true);
    await target.writeAsString('previous verified package');

    try {
      final request = Request(updateDio: dio);
      await expectLater(
        request.downloadVerifiedReleaseAsset({
          'browser_download_url':
              'https://github.com/Tiam9173/fluxora/releases/download/'
              'v1.2.3/$name',
          'name': name,
          'size': expected.length,
          'digest': 'sha256:${sha256.convert(expected)}',
        }, tempDirectory: home),
        throwsFormatException,
      );
      expect(await target.readAsString(), 'previous verified package');
      expect(
        (await target.parent
                .list()
                .map((file) => p.basename(file.path))
                .toList())
            .toSet(),
        {name},
      );
    } finally {
      dio.close(force: true);
    }
  });
}
