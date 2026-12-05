import 'dart:async';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/optional_resources.dart';
import 'package:fluxora/widgets/optional_resource.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;
  late OptionalResources resources;
  var downloads = 0;
  Object? failure;
  Completer<void>? gate;
  final started = <OptionalResource>[];

  setUp(() async {
    home = await Directory.systemTemp.createTemp('fluxora_optional_test_');
    downloads = 0;
    failure = null;
    gate = null;
    started.clear();
    resources = OptionalResources(
      homePath: () async => home.path,
      download:
          ({
            required uri,
            required target,
            required expectedSize,
            required expectedDigest,
            cancelToken,
            onProgress,
          }) async {
            downloads++;
            final resource = uri.path.endsWith('zash.zip')
                ? OptionalResource.dashboard
                : OptionalResource.mrs;
            started.add(resource);
            if (gate != null) await gate!.future;
            if (cancelToken?.isCancelled == true) {
              throw cancelToken!.cancelError!;
            }
            if (failure != null) throw failure!;
            final source = File('assets/data/${p.basename(uri.path)}');
            expect(await source.length(), expectedSize);
            expect(
              (await sha256.bind(source.openRead()).first).toString(),
              expectedDigest,
            );
            onProgress?.call(expectedSize, expectedSize);
            return source.copy(target.path);
          },
    );
  });
  tearDown(() async {
    resources.dispose();
    await home.delete(recursive: true);
  });

  test(
    'asset bundle retains base data but excludes optional archives',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets();
      expect(
        assets,
        containsAll([
          'assets/data/GeoSite.dat',
          'assets/data/geoip.metadb',
          'assets/data/ASN.mmdb',
          'assets/data/qure_icon_set.json',
        ]),
      );
      expect(assets, isNot(contains('assets/data/BundleMRS.7z')));
      expect(assets, isNot(contains('assets/data/zash.zip')));
    },
  );

  test('startup reserves a nonempty UI path without downloading', () async {
    final path = await resources.prepareDashboardPath();
    expect(await Directory(path).list().isEmpty, isFalse);
    expect(await resources.isAvailable(OptionalResource.dashboard), isFalse);
    await resources.prepareForConfig({
      'rule-providers': {
        'http': {'type': 'http'},
        'inline': {'type': 'inline'},
      },
    });
    expect(downloads, 0);
  });

  test(
    'concurrent first-use requests share one verified installation',
    () async {
      gate = Completer<void>();
      final first = resources.ensure(OptionalResource.mrs);
      final second = resources.ensure(OptionalResource.mrs);
      expect(first, same(second));
      gate!.complete();
      await Future.wait([first, second]);
      expect(downloads, 1);
      expect(await resources.isAvailable(OptionalResource.mrs), isTrue);
      failure = const SocketException('offline');
      await resources.ensure(OptionalResource.mrs);
      expect(downloads, 1);
    },
  );

  test('failed download remains retryable and never reports success', () async {
    failure = const SocketException('offline');
    await expectLater(
      resources.ensure(OptionalResource.mrs),
      throwsA(isA<SocketException>()),
    );
    expect(resources.status(OptionalResource.mrs).working, isFalse);
    expect(resources.status(OptionalResource.mrs).available, isFalse);
    failure = null;
    await resources.ensure(OptionalResource.mrs);
    expect(downloads, 2);
    expect(resources.status(OptionalResource.mrs).available, isTrue);
  });

  test('cancelled download does not install and can be retried', () async {
    gate = Completer<void>();
    final pending = resources.ensure(OptionalResource.mrs);
    while (downloads == 0) {
      await Future<void>.delayed(Duration.zero);
    }
    resources.cancel(OptionalResource.mrs);
    gate!.complete();
    await expectLater(pending, throwsA(isA<DioException>()));
    expect(await resources.isAvailable(OptionalResource.mrs), isFalse);
    await resources.ensure(OptionalResource.mrs);
    expect(downloads, 2);
  });

  test(
    'bundle-backed file rules download only when their cache is missing',
    () async {
      final local = File(p.join(home.path, 'rules', 'cn.mrs'));
      await local.parent.create();
      await local.writeAsBytes([1]);
      final config = <String, dynamic>{
        'rule-providers': {
          'cn': {
            'type': 'file',
            'path': 'rules/cn.mrs',
            'path-in-bundle': 'geo/geosite/cn.mrs',
          },
        },
      };
      await resources.prepareForConfig(config);
      expect(downloads, 0);
      await local.delete();
      await resources.prepareForConfig(config);
      expect(started, [OptionalResource.mrs]);
      failure = const SocketException('offline');
      await resources.prepareForConfig(config);
      expect(downloads, 1);
    },
  );

  test('missing required offline rules give an actionable error', () async {
    failure = const SocketException('offline');
    await expectLater(
      resources.prepareForConfig({
        'rule-providers': {
          'cn': {'type': 'file', 'path-in-bundle': 'geo/geosite/cn.mrs'},
        },
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Settings > Resources'),
        ),
      ),
    );
  });

  test(
    'HTTP bundle rules are seeded before they can route their own download',
    () async {
      final config = <String, dynamic>{
        'rule-providers': {
          'cn': {
            'type': 'http',
            'url': 'https://example.test/rules.mrs',
            'path': 'rules/cn.mrs',
            'path-in-bundle': 'geo/geosite/cn.mrs',
          },
        },
      };
      await resources.prepareForConfig(config);
      expect(downloads, 1);
      failure = const SocketException('offline');
      await resources.prepareForConfig(config);
      expect(downloads, 1);
    },
  );

  test(
    'web dashboard installs actual pinned archive and reuses it offline',
    () async {
      await resources.prepareDashboardPath();
      await resources.ensure(OptionalResource.dashboard);
      final index = File(p.join(home.path, 'ui', 'index.html'));
      expect(await index.length(), greaterThan(100));
      expect(await resources.isAvailable(OptionalResource.dashboard), isTrue);
      expect(
        await Directory(home.path)
            .list()
            .where(
              (entry) =>
                  p.basename(entry.path).startsWith('.dashboard-download-'),
            )
            .isEmpty,
        isTrue,
      );
      failure = const SocketException('offline');
      await resources.ensure(OptionalResource.dashboard);
      expect(downloads, 1);
      await expectLater(
        resources.ensure(OptionalResource.dashboard, force: true),
        throwsA(isA<SocketException>()),
      );
      expect(await index.exists(), isTrue);
    },
  );

  test(
    'old or custom dashboard is retained without an app-version refresh',
    () async {
      final index = File(p.join(home.path, 'ui', 'index.html'));
      await index.parent.create();
      await index.writeAsString('custom dashboard');
      await File(p.join(home.path, '.ui_app_version')).writeAsString('old app');
      await resources.prepareDashboardPath();
      await resources.ensure(OptionalResource.dashboard);
      expect(await index.readAsString(), 'custom dashboard');
      expect(downloads, 0);
    },
  );

  test(
    'interrupted directory replacement restores the previous dashboard',
    () async {
      final old = File(p.join(home.path, 'ui.previous', 'index.html'));
      await old.parent.create();
      await old.writeAsString('recoverable');
      await resources.prepareDashboardPath();
      expect(
        await File(p.join(home.path, 'ui', 'index.html')).readAsString(),
        'recoverable',
      );
      expect(downloads, 0);
    },
  );

  test('malformed cache headers are not considered available', () async {
    await File(
      p.join(home.path, 'BundleMRS.7z'),
    ).writeAsString('not a 7z archive' * 4);
    expect(await resources.isAvailable(OptionalResource.mrs), isFalse);
    await resources.ensure(OptionalResource.mrs);
    expect(await resources.isAvailable(OptionalResource.mrs), isTrue);
  });

  test('ZIP traversal and platform-dependent paths never escape staging', () {
    for (final name in [
      '../outside',
      '/outside',
      'C:/outside',
      'dist/../outside',
      r'dist\outside',
      'dist/CON.txt',
      'dist/trailing.',
    ]) {
      final archive = Archive()
        ..addFile(ArchiveFile.string('dist/index.html', 'valid'))
        ..addFile(ArchiveFile.string(name, 'bad'));
      final bytes = ZipEncoder().encode(archive);
      // The encoder normalizes backslashes; mutate both ZIP names so this
      // fixture actually exercises a non-normalized downloaded archive.
      if (name.contains(r'\')) {
        for (var i = 0; i + 12 <= bytes.length; i++) {
          if (String.fromCharCodes(bytes.sublist(i, i + 12)) ==
              'dist/outside') {
            bytes[i + 4] = 92;
          }
        }
      }
      final zip = File(p.join(home.path, 'unsafe.zip'))
        ..writeAsBytesSync(bytes);
      expect(
        () => extractDashboardArchive(zip.path, p.join(home.path, 'staging')),
        throwsFormatException,
        reason: name,
      );
    }
  });

  test('ZIP missing index and duplicate names are rejected', () {
    for (final names in [
      ['dist/not-index.html'],
      ['dist/index.html', 'dist/INDEX.html'],
    ]) {
      final archive = Archive();
      for (final name in names) {
        archive.addFile(ArchiveFile.string(name, 'test'));
      }
      final zip = File(p.join(home.path, 'invalid.zip'))
        ..writeAsBytesSync(ZipEncoder().encode(archive));
      expect(
        () => extractDashboardArchive(zip.path, p.join(home.path, 'staging')),
        throwsFormatException,
      );
    }
  });

  test('dashboard uses session port and encodes secret in fragment only', () {
    final uri = webDashboardUri('127.0.0.1:19090', 'a&b# /?');
    expect(uri.port, 19090);
    expect(uri.path, '/ui/');
    expect(uri.hasQuery, isFalse);
    expect(
      Uri.splitQueryString(uri.fragment.split('?').last)['secret'],
      'a&b# /?',
    );
    expect(
      () => webDashboardUri('example.com:9090', 'secret'),
      throwsFormatException,
    );
    expect(
      () => webDashboardUri('127.0.0.1:9090@evil.test', 'secret'),
      throwsFormatException,
    );
  });
}
