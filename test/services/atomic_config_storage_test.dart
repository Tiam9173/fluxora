import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/services/atomic_config_storage.dart';

void main() {
  group('Phase 5.0-D Atomic Config Storage', () {
    late Directory tempDir;
    late String filePath;
    late AtomicConfigStorage storage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('atomic_config_test');
      filePath = '${tempDir.path}/chain_proxies.json';
      storage = AtomicConfigStorage(filePath);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('1. Normal save & atomic replace', () async {
      final data = {'hello': 'world'};
      await storage.save(data);

      final file = File(filePath);
      expect(await file.exists(), isTrue);

      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['hello'], equals('world'));
    });

    test('2. Backup creation & recovery', () async {
      final data1 = {'version': 1};
      await storage.save(data1);

      final data2 = {'version': 2};
      await storage.save(data2);

      // Verify backup exists
      final backup = File('$filePath.bak');
      expect(await backup.exists(), isTrue);

      // Destroy original file
      final file = File(filePath);
      await file.delete();

      // Load should recover from backup (which contains version 1)
      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['version'], equals(1));
    });

    test('3. Corrupted json recovery', () async {
      await storage.save({'version': 0});
      await storage.save({'version': 1});

      // Save a corrupt JSON directly to the target file
      final file = File(filePath);
      await file.writeAsString('invalid { json', flush: true);

      // Load should fallback to backup which has version 0
      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['version'], equals(0));
    });

    test('4. Tmp recovery (Crash Simulation)', () async {
      // Create a fake tmp file as if a crash happened before rename
      final tmpFile = File('$filePath.123456.123.tmp');
      await tmpFile.writeAsString('{"tmpVersion": 99}', flush: true);

      // Load should pick up the tmp file when main is missing
      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['tmpVersion'], equals(99));
    });

    test('5. Concurrent save protection (isolated files)', () async {
      final futures = <Future>[];
      for (int i = 0; i < 50; i++) {
        futures.add(AtomicConfigStorage(filePath).save({'id': i}));
      }
      await Future.wait(futures);

      // Verify the file contains one of the valid ids and is not corrupted
      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['id'], 49);
    });

    test('6. Empty file recovery', () async {
      await storage.save({'version': 0});
      await storage.save({'version': 1});

      // Empty the main file
      final file = File(filePath);
      await file.writeAsString('', flush: true);

      final loaded = await storage.load();
      expect(loaded, isNotNull);
      expect(loaded!['version'], equals(0));
    });

    test(
      'recovery cannot overwrite a concurrently saved configuration',
      () async {
        await storage.save({'version': 1});
        await storage.save({'version': 2});
        await File(filePath).delete();

        final restoring = Completer<void>();
        final resumeRecovery = Completer<void>();
        final parentZone = Zone.current;
        await IOOverrides.runZoned(
          () async {
            final loading = storage.load();
            await restoring.future;
            var saved = false;
            final saving = AtomicConfigStorage(filePath)
                .save({'version': 3})
                .then((_) {
                  saved = true;
                });
            // A stalled recovery must not block unrelated configurations.
            final independent = AtomicConfigStorage(
              '${tempDir.path}/other.json',
            );
            await independent.save({'version': 4});
            expect((await independent.load())!['version'], 4);
            // The controlled I/O completes in microtasks; this event turn drains
            // everything except the deliberately paused backup promotion.
            await Future<void>.delayed(Duration.zero);
            final savedDuringRecovery = saved;
            resumeRecovery.complete();
            await Future.wait([loading, saving]);

            expect(
              jsonDecode(await File(filePath).readAsString())['version'],
              3,
            );
            expect(savedDuringRecovery, isFalse);
            expect((await loading)!['version'], 1);
          },
          createFile: (path) => _ImmediateFile(
            parentZone.run(() => File(path)),
            beforeCopy: path == '$filePath.bak'
                ? () async {
                    restoring.complete();
                    await resumeRecovery.future;
                  }
                : null,
          ),
        );
      },
    );

    test(
      'a load follows an already queued save across storage instances',
      () async {
        await storage.save({'version': 1});
        final parentZone = Zone.current;
        await IOOverrides.runZoned(
          () async {
            final saving = storage.save({'version': 2});
            final loading = AtomicConfigStorage(filePath).load();
            await saving;
            expect((await loading)!['version'], 2);
          },
          createFile: (path) =>
              _ImmediateFile(parentZone.run(() => File(path))),
        );
      },
    );

    test(
      'failed saves propagate without poisoning subsequent reads and writes',
      () async {
        await storage.save({'version': 1});
        final failedSave = storage.save({'invalid': double.nan});
        final loading = AtomicConfigStorage(filePath).load();
        await expectLater(
          failedSave,
          throwsA(isA<JsonUnsupportedObjectError>()),
        );
        expect((await loading)!['version'], 1);
        await storage.save({'version': 2});
        expect((await storage.load())!['version'], 2);
      },
    );
  });
}

// Real temporary files with deterministic asynchronous completion. Only the
// backup promotion is gated, so the race does not depend on disk speed/sleeps.
class _ImmediateFile extends Fake implements File {
  _ImmediateFile(this.file, {this.beforeCopy});

  final File file;
  final Future<void> Function()? beforeCopy;

  @override
  String get path => file.path;

  @override
  Directory get parent => _ImmediateDirectory(file.parent);

  @override
  Future<bool> exists() async => file.existsSync();

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      file.readAsStringSync(encoding: encoding);

  @override
  Future<File> writeAsString(
    String contents, {
    Encoding encoding = utf8,
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    file.writeAsStringSync(
      contents,
      encoding: encoding,
      mode: mode,
      flush: flush,
    );
    return this;
  }

  @override
  Future<File> copy(String newPath) async {
    await beforeCopy?.call();
    return file.copySync(newPath);
  }

  @override
  Future<File> rename(String newPath) async => file.renameSync(newPath);
}

class _ImmediateDirectory extends Fake implements Directory {
  _ImmediateDirectory(this.directory);

  final Directory directory;

  @override
  Future<bool> exists() async => directory.existsSync();
}
