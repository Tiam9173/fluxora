import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

import 'path.dart';
import 'request.dart';

enum OptionalResource { mrs, dashboard }

/// The same bytes previously shipped in assets/data. A commit URL and digest
/// keep first-use downloads reproducible without a mutable release lookup.
class OptionalResourceAsset {
  const OptionalResourceAsset(this.name, this.size, this.sha256);
  final String name;
  final int size;
  final String sha256;

  Uri get uri => Uri.parse(
    'https://raw.githubusercontent.com/Tiam9173/fluxora/'
    '6b2f9ac4770ebee7c203f3b89662f10ac58e35e5/assets/data/$name',
  );

  static const mrs = OptionalResourceAsset(
    'BundleMRS.7z',
    4237752,
    '7e743f84756a67071f44ddfcdf5b3d269339f8a1461e2e2cdeb4a269ba9788f3',
  );
  static const dashboard = OptionalResourceAsset(
    'zash.zip',
    2735226,
    '4f80f0b8d22433cff40901bccb65a58b14cea19ec4c8a0c9615040e52e96f181',
  );
}

class OptionalResourceStatus {
  const OptionalResourceStatus({
    this.available = false,
    this.working = false,
    this.received = 0,
    this.total = 0,
    this.error,
  });
  final bool available;
  final bool working;
  final int received;
  final int total;
  final Object? error;
}

typedef ResourceDownloader =
    Future<File> Function({
      required Uri uri,
      required File target,
      required int expectedSize,
      required String expectedDigest,
      CancelToken? cancelToken,
      void Function(int received, int total)? onProgress,
    });

class OptionalResources extends ChangeNotifier {
  OptionalResources({
    required this.homePath,
    required this.download,
    this.timeout = const Duration(seconds: 90),
  });

  final Future<String> Function() homePath;
  final ResourceDownloader download;
  final Duration timeout;
  final _pending = <OptionalResource, Future<void>>{};
  final _tokens = <OptionalResource, CancelToken>{};
  final _states = <OptionalResource, OptionalResourceStatus>{};
  final _dashboardFiles = Lock();

  OptionalResourceStatus status(OptionalResource resource) =>
      _states[resource] ?? const OptionalResourceStatus();

  void _set(OptionalResource resource, OptionalResourceStatus state) {
    _states[resource] = state;
    notifyListeners();
  }

  Future<bool> isAvailable(OptionalResource resource) async {
    final home = await homePath();
    if (resource == OptionalResource.dashboard) {
      return _hasIndex(Directory(p.join(home, 'ui')));
    }
    final file = File(p.join(home, OptionalResourceAsset.mrs.name));
    if (!await file.exists() || await file.length() < 32) return false;
    final header = await file.open();
    try {
      // Existing user-updated bundles need not match our pinned download.
      return listEquals(await header.read(6), [
        0x37,
        0x7a,
        0xbc,
        0xaf,
        0x27,
        0x1c,
      ]);
    } finally {
      await header.close();
    }
  }

  Future<void> refresh(OptionalResource resource) async {
    try {
      final available = await isAvailable(resource);
      if (status(resource).working) return;
      _set(
        resource,
        OptionalResourceStatus(
          available: available,
          error: status(resource).error,
        ),
      );
    } catch (error) {
      if (!status(resource).working) {
        _set(resource, OptionalResourceStatus(error: error));
      }
    }
  }

  /// Reserve the path before Core starts. Mihomo skips its automatic UI
  /// download for nonempty directories; the marker is not a usable dashboard.
  /// Its HTTP file server can serve a later installation without a Core reload.
  Future<String> prepareDashboardPath() => _withDashboardFiles(() async {
    final ui = Directory(p.join(await homePath(), 'ui'));
    final previous = Directory('${ui.path}.previous');
    if (await previous.exists()) {
      if (!await _hasIndex(ui)) {
        if (await ui.exists()) await ui.delete(recursive: true);
        await previous.rename(ui.path);
      } else {
        await previous.delete(recursive: true);
      }
    }
    await ui.create(recursive: true);
    if (await ui.list().isEmpty) {
      await File(p.join(ui.path, '.fluxora-on-demand')).writeAsString(
        'Managed by Fluxora. Open the web dashboard to download its files.\n',
        flush: true,
      );
    }
    return ui.path;
  });

  Future<T> _withDashboardFiles<T>(Future<T> Function() operation) =>
      _dashboardFiles.synchronized(() async {
        final home = Directory(await homePath());
        await home.create(recursive: true);
        final lock = await File(
          p.join(home.path, '.ui-install.lock'),
        ).open(mode: FileMode.append);
        try {
          // The service and foreground engines may prepare the same path.
          await lock.lock(FileLock.blockingExclusive);
          return await operation();
        } finally {
          await lock.close();
        }
      });

  Future<void> ensure(OptionalResource resource, {bool force = false}) {
    return _pending[resource] ??= _install(resource, force: force).whenComplete(
      () {
        _pending.remove(resource);
      },
    );
  }

  void cancel(OptionalResource resource) => _tokens[resource]?.cancel();

  Future<void> _install(
    OptionalResource resource, {
    required bool force,
  }) async {
    var available = false;
    try {
      available = await isAvailable(resource);
    } catch (error) {
      _set(resource, OptionalResourceStatus(error: error));
      rethrow;
    }
    if (available && !force) {
      _set(resource, const OptionalResourceStatus(available: true));
      return;
    }
    final token = CancelToken();
    _tokens[resource] = token;
    final timer = Timer(
      timeout,
      () => token.cancel('Resource download timed out'),
    );
    _set(resource, OptionalResourceStatus(available: available, working: true));
    Directory? temporary;
    try {
      final home = Directory(await homePath());
      await home.create(recursive: true);
      final asset = resource == OptionalResource.mrs
          ? OptionalResourceAsset.mrs
          : OptionalResourceAsset.dashboard;
      if (resource == OptionalResource.dashboard) {
        temporary = await home.createTemp('.dashboard-download-');
      }
      final clock = Stopwatch()..start();
      final downloaded = await download(
        uri: asset.uri,
        target: File(p.join(temporary?.path ?? home.path, asset.name)),
        expectedSize: asset.size,
        expectedDigest: asset.sha256,
        cancelToken: token,
        onProgress: (received, total) {
          if (clock.elapsedMilliseconds < 100 && received != total) return;
          clock.reset();
          _set(
            resource,
            OptionalResourceStatus(
              available: available,
              working: true,
              received: received,
              total: total,
            ),
          );
        },
      );
      if (token.isCancelled) throw token.cancelError!;
      if (resource == OptionalResource.dashboard) {
        final staging = Directory(p.join(temporary!.path, 'extracted'));
        final archivePath = downloaded.path;
        final stagingPath = staging.path;
        await _extractDashboard(archivePath, stagingPath);
        if (token.isCancelled) throw token.cancelError!;
        await _withDashboardFiles(() async {
          if (token.isCancelled) throw token.cancelError!;
          await _replaceDashboard(staging, Directory(p.join(home.path, 'ui')));
        });
      }
      _set(resource, const OptionalResourceStatus(available: true));
    } catch (error) {
      _set(
        resource,
        OptionalResourceStatus(available: available, error: error),
      );
      rethrow;
    } finally {
      timer.cancel();
      _tokens.remove(resource);
      if (temporary != null && await temporary.exists()) {
        await temporary.delete(recursive: true);
      }
    }
  }

  /// Bundle-backed providers need their seed before applying rules. Even an
  /// HTTP provider may need those rules to reach its own download URL, so do
  /// not rely on Core's remote fallback for an uncached bundle-backed provider.
  /// Runs on the final post-script/merge configuration in both isolates.
  Future<void> prepareForConfig(Map<String, dynamic> config) async {
    final providers = config['rule-providers'];
    if (providers is! Map) return;
    for (final provider in providers.values.whereType<Map>()) {
      final bundlePath = provider['path-in-bundle'];
      if (!const ['file', 'http'].contains(provider['type']) ||
          bundlePath is! String ||
          bundlePath.isEmpty) {
        continue;
      }
      final local = provider['path'];
      if (local is String && local.isNotEmpty) {
        final file = File(
          p.isAbsolute(local) ? local : p.join(await homePath(), local),
        );
        if (await file.exists() && await file.length() > 0) continue;
      }
      try {
        await ensure(OptionalResource.mrs);
      } catch (_) {
        throw const FormatException(
          'MRS rules are not cached. Connect to the Internet and download MRS '
          'in Settings > Resources, then retry.',
        );
      }
      return;
    }
  }
}

Future<bool> _hasIndex(Directory directory) async {
  final index = File(p.join(directory.path, 'index.html'));
  return await index.exists() && await index.length() > 0;
}

// Isolate entry creation must not capture the install scope's CancelToken.
Future<void> _extractDashboard(String archivePath, String destination) =>
    Isolate.run(() => extractDashboardArchive(archivePath, destination));

Future<void> _replaceDashboard(Directory staged, Directory target) async {
  final previous = Directory('${target.path}.previous');
  if (await previous.exists()) {
    throw const FileSystemException('Dashboard recovery is pending');
  }
  if (await target.exists()) await target.rename(previous.path);
  try {
    await staged.rename(target.path);
  } catch (_) {
    if (await previous.exists()) await previous.rename(target.path);
    rethrow;
  }
  if (await previous.exists()) await previous.delete(recursive: true);
}

/// Bounds are checked before decompression. Reject paths that change meaning
/// on Windows as well as Unix, links, encrypted entries and duplicate names.
@visibleForTesting
void extractDashboardArchive(String archivePath, String destination) {
  final bytes = File(archivePath).readAsBytesSync();
  final zip = ZipDirectory()..read(InputMemoryStream(bytes));
  if (zip.fileHeaders.isEmpty || zip.fileHeaders.length > 4096) {
    throw const FormatException('Invalid dashboard archive');
  }
  final names = <String>{};
  var total = 0;
  for (final header in zip.fileHeaders) {
    final file = header.file;
    final name = header.filename;
    final parts = name.replaceAll(RegExp(r'/$'), '').split('/');
    total += header.uncompressedSize;
    if (file == null ||
        file.filename != name ||
        name.contains('\\') ||
        name.contains(':') ||
        name.contains('\x00') ||
        parts.any(
          (part) =>
              part.isEmpty ||
              part == '.' ||
              part == '..' ||
              part.endsWith(' ') ||
              part.endsWith('.') ||
              RegExp(
                r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])(?:\.|$)',
                caseSensitive: false,
              ).hasMatch(part),
        ) ||
        !names.add(name.toLowerCase()) ||
        ((header.externalFileAttributes >> 16) & 0xf000) == 0xa000 ||
        (file.flags & 1) != 0 ||
        header.uncompressedSize < 0 ||
        total > 64 * 1024 * 1024) {
      throw const FormatException('Unsafe dashboard archive');
    }
  }
  final rootIndexes = names
      .where(
        (name) =>
            name == 'index.html' ||
            (name.endsWith('/index.html') && name.split('/').length == 2),
      )
      .toList();
  if (rootIndexes.length != 1) {
    throw const FormatException('Missing dashboard index');
  }
  final prefix = rootIndexes.single == 'index.html'
      ? ''
      : '${rootIndexes.single.split('/').first}/';
  Directory(destination).createSync(recursive: true);
  for (final header in zip.fileHeaders) {
    final name = header.filename;
    if (name.endsWith('/')) continue;
    if (prefix.isNotEmpty && !name.toLowerCase().startsWith(prefix)) {
      throw const FormatException('Unexpected dashboard archive root');
    }
    final output = _BoundedDashboardOutput(header.uncompressedSize);
    header.file!.decompress(output);
    final content = output.getBytes();
    if (content.length != header.uncompressedSize ||
        getCrc32(content) != header.crc32) {
      throw const FormatException('Dashboard checksum mismatch');
    }
    final file = File(p.join(destination, name.substring(prefix.length)));
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(content, flush: true);
  }
  if (File(p.join(destination, 'index.html')).lengthSync() == 0) {
    throw const FormatException('Empty dashboard index');
  }
  File(
    p.join(destination, '.ui_version'),
  ).writeAsStringSync(OptionalResourceAsset.dashboard.sha256);
}

class _BoundedDashboardOutput extends OutputMemoryStream {
  _BoundedDashboardOutput(this.limit);
  final int limit;
  void _check(int count) {
    if (count < 0 || length + count > limit) {
      throw const FormatException('Dashboard entry exceeds its declared size');
    }
  }

  @override
  void writeByte(int value) {
    _check(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _check(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _check(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _check(count);
    super.writeBackReference(distance, count);
  }
}

final optionalResources = OptionalResources(
  homePath: () => appPath.homeDirPath,
  download: request.downloadOptionalResource,
);
