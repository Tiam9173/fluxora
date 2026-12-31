import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;
  final key = _key();

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('fluxora-quality-history-');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  Delay result(int value, {bool? timedOut}) =>
      Delay(name: key.name, url: key.url, value: value, timedOut: timedOut);

  test('persists bounded samples and reads them in a new instance', () async {
    final now = DateTime.now().toUtc();
    final path = '${temp.path}${Platform.pathSeparator}quality.json';
    final store = NodeQualityHistory(filePathOverride: path);
    await store.record(
      key,
      result(40),
      now: now.subtract(const Duration(hours: 2)),
    );
    await store.record(
      key,
      result(60),
      now: now.subtract(const Duration(hours: 1)),
    );
    await store.record(key, result(-1, timedOut: true), now: now);

    final restored = NodeQualityHistory(filePathOverride: path);
    final summary = await restored.read(key, now: now);
    expect(summary.samples, hasLength(3));
    expect(summary.successes, 2);
    expect(summary.timeouts, 1);
    expect(summary.median, 50);
  });

  test('does not write raw node names, URLs, or credentials', () async {
    final now = DateTime.now().toUtc();
    final path = '${temp.path}${Platform.pathSeparator}quality.json';
    final store = NodeQualityHistory(filePathOverride: path);
    await store.record(key, result(40), now: now);
    final text = await File(path).readAsString();
    expect(text, isNot(contains(key.name)));
    expect(text, isNot(contains(key.url)));
    expect(text, isNot(contains('token')));
  });

  test(
    'clear removes the persisted identity without affecting another one',
    () async {
      final now = DateTime.now().toUtc();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final other = _key(name: 'other', url: 'https://other.example.test/');
      final store = NodeQualityHistory(filePathOverride: path);
      await store.record(key, result(40), now: now);
      await store.record(
        other,
        Delay(name: other.name, url: other.url, value: 80),
        now: now,
      );
      await store.clear(key);

      final restored = NodeQualityHistory(filePathOverride: path);
      expect((await restored.read(key, now: now)).samples, isEmpty);
      expect((await restored.read(other, now: now)).median, 80);
    },
  );

  test(
    'retains inconclusive results without counting them as timeouts',
    () async {
      final now = DateTime.now().toUtc();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final store = NodeQualityHistory(filePathOverride: path);
      await store.record(
        key,
        result(1),
        now: now.subtract(NodeQualityHistory.window),
      );
      expect(
        (await store.read(key, now: now)).samples,
        hasLength(1),
        reason: 'A sample exactly at the retention boundary remains valid.',
      );
      await store.record(
        key,
        result(2),
        now: now.subtract(
          NodeQualityHistory.window + const Duration(seconds: 1),
        ),
      );
      expect(
        (await store.read(key, now: now)).samples,
        hasLength(1),
        reason: 'Samples older than the retention boundary are removed.',
      );
      await store.record(key, result(0), now: now);
      await store.record(key, result(-1), now: now);
      await store.record(key, result(65535), now: now);
      await store.record(key, result(-1, timedOut: true), now: now);
      await store.record(key, result(-1, timedOut: false), now: now);
      await store.record(
        key,
        Delay(name: key.name, url: key.url),
        now: now,
      );

      final summary = await NodeQualityHistory(
        filePathOverride: path,
      ).read(key, now: now);
      expect(summary.samples, hasLength(4));
      expect(summary.successes, 0);
      expect(summary.timeouts, 1);
      expect(summary.inconclusive, 3);
      expect(summary.samples.map((sample) => sample.ms), everyElement(isNull));
      expect(summary.samples.map((sample) => sample.timedOut), [
        false,
        false,
        true,
        false,
      ]);
    },
  );

  test(
    'runtime and provider refresh changes do not split persisted history',
    () async {
      final now = DateTime.now().toUtc();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final store = NodeQualityHistory(filePathOverride: path);
      await store.record(key, result(42), now: now);

      final afterRestart = _key(generation: key.generation + 10);
      final restored = NodeQualityHistory(filePathOverride: path);
      expect((await restored.read(afterRestart, now: now)).median, 42);
      final afterProviderRefresh = _key(revision: DateTime.utc(2026, 12, 23));
      expect((await restored.read(afterProviderRefresh, now: now)).median, 42);
    },
  );

  test('loaded identities and samples respect their storage limits', () async {
    final now = DateTime.now().toUtc();
    final path = '${temp.path}${Platform.pathSeparator}quality.json';
    final oldestKey = _key(index: 0);
    final identities = <String, Object>{};
    for (var index = 0; index <= NodeQualityHistory.maxKeys; index++) {
      final identity = _key(index: index);
      identities[_digest(identity)] = [
        {
          'at': now
              .subtract(Duration(seconds: NodeQualityHistory.maxKeys - index))
              .toIso8601String(),
          'ms': index + 1,
          'timedOut': false,
        },
      ];
    }

    await File(path).writeAsString(
      jsonEncode({
        'version': NodeQualityHistory.schemaVersion,
        'samples': identities,
      }),
    );
    final identityStore = NodeQualityHistory(filePathOverride: path);
    expect((await identityStore.read(oldestKey, now: now)).samples, isEmpty);
    expect(
      (await identityStore.read(_key(index: 1), now: now)).median,
      2,
      reason: 'Only the oldest identity is evicted when capacity is exceeded.',
    );
    identityStore.dispose();

    final samplePath = '${temp.path}${Platform.pathSeparator}sample-limit.json';
    final cappedKey = _key(name: 'many samples');
    final cappedSamples = [
      for (var index = 0; index < NodeQualityHistory.maxSamples + 3; index++)
        {
          'at': now
              .subtract(
                Duration(minutes: NodeQualityHistory.maxSamples + 3 - index),
              )
              .toIso8601String(),
          'ms': index + 1,
          'timedOut': false,
        },
    ];
    await File(samplePath).writeAsString(
      jsonEncode({
        'version': NodeQualityHistory.schemaVersion,
        'samples': {_digest(cappedKey): cappedSamples},
      }),
    );
    final sampleStore = NodeQualityHistory(filePathOverride: samplePath);
    final capped = await sampleStore.read(cappedKey, now: now);
    expect(capped.samples, hasLength(NodeQualityHistory.maxSamples));
    expect(capped.samples.first.ms, 4);
    expect(capped.samples.last.ms, NodeQualityHistory.maxSamples + 3);
    sampleStore.dispose();
  });

  test('a 1000-result explicit batch writes one bounded snapshot', () async {
    final now = DateTime.now().toUtc();
    final path = '${temp.path}${Platform.pathSeparator}quality.json';
    final store = NodeQualityHistory(filePathOverride: path);
    final results = <({DelayHistoryKey? key, Delay result})>[];
    for (var index = 0; index < 1000; index++) {
      final identity = _key(index: index);
      results.add((
        key: identity,
        result: Delay(name: identity.name, url: identity.url, value: index + 1),
      ));
    }

    final sessionHistory = DelayHistory(capacity: NodeQualityHistory.maxKeys);
    final sessionTimes = <int>[];
    final persistentTimes = <int>[];
    for (var round = 0; round < 6; round++) {
      final sessionWatch = Stopwatch()..start();
      for (final entry in results) {
        sessionHistory.record(entry.key, entry.result, now: now);
      }
      sessionWatch.stop();

      final persistentWatch = Stopwatch()..start();
      await store.recordBatch(results, now: now);
      persistentWatch.stop();
      if (round > 0) {
        sessionTimes.add(sessionWatch.elapsedMicroseconds);
        persistentTimes.add(persistentWatch.elapsedMicroseconds);
      }
    }
    sessionTimes.sort();
    persistentTimes.sort();
    // Keep a warmed synthetic comparison visible without making machine speed
    // a pass/fail condition. This measures test-VM method and local disk cost.
    // ignore: avoid_print
    print(
      'node-quality-1000-session-p50-us=${sessionTimes[sessionTimes.length ~/ 2]} '
      'persistent-batch-p50-us=${persistentTimes[persistentTimes.length ~/ 2]}',
    );

    final retained = <DelayHistoryKey>[];
    for (var index = 0; index < 1000; index++) {
      final identity = _key(index: index);
      if ((await store.read(identity, now: now)).samples.isNotEmpty) {
        retained.add(identity);
      }
    }
    expect(retained, hasLength(NodeQualityHistory.maxKeys));
    final restored = NodeQualityHistory(filePathOverride: path);
    expect((await restored.read(retained.first, now: now)).samples, isNotEmpty);
    restored.dispose();
    store.dispose();
  });

  test(
    'concurrent single results merge before the first save starts',
    () async {
      final now = DateTime.now().toUtc();
      final path = '${temp.path}${Platform.pathSeparator}quality.json';
      final store = NodeQualityHistory(filePathOverride: path);
      final records = <Future<void>>[];
      for (var index = 0; index < 1000; index++) {
        final identity = _key(index: index);
        records.add(
          store.record(
            identity,
            Delay(name: identity.name, url: identity.url, value: index + 1),
            now: now,
          ),
        );
      }

      await Future.wait(records);
      expect(
        store.saveCountForTest,
        1,
        reason: 'single-node callbacks should share one not-yet-started save',
      );
      final restored = NodeQualityHistory(filePathOverride: path);
      var retained = 0;
      for (var index = 0; index < 1000; index++) {
        if ((await restored.read(
          _key(index: index),
          now: now,
        )).samples.isNotEmpty) {
          retained++;
        }
      }
      expect(retained, NodeQualityHistory.maxKeys);
      restored.dispose();
      store.dispose();
    },
  );

  test(
    '200-result burst and completed-save rhythm retain equivalent samples',
    () async {
      final now = DateTime.now().toUtc();
      final path = '${temp.path}${Platform.pathSeparator}quality-200.json';
      final store = NodeQualityHistory(filePathOverride: path);
      ({DelayHistoryKey key, Delay result}) item(int index) {
        final identity = _key(index: index);
        return (
          key: identity,
          result: Delay(
            name: identity.name,
            url: identity.url,
            value: index.isEven ? index + 1 : -1,
            timedOut: index.isOdd,
          ),
        );
      }

      final burst = [for (var index = 0; index < 100; index++) item(index)];
      await Future.wait([
        for (final entry in burst)
          store.record(
            entry.key,
            entry.result,
            now: now,
            network:
                int.parse(
                  entry.key.profileId.substring('profile-'.length),
                ).isEven
                ? NetworkContext.wifi
                : NetworkContext.mobile,
          ),
      ]);
      final burstSaves = store.saveCountForTest;
      expect(burstSaves, 1);

      for (var index = 100; index < 200; index++) {
        final entry = item(index);
        await store.record(
          entry.key,
          entry.result,
          now: now,
          network: index.isEven ? NetworkContext.wifi : NetworkContext.mobile,
        );
      }
      final completedSaveCount = store.saveCountForTest;
      expect(completedSaveCount, burstSaves + 100);

      final restored = NodeQualityHistory(filePathOverride: path);
      for (var index = 0; index < 200; index++) {
        final entry = item(index);
        final summary = await restored.read(entry.key, now: now);
        expect(summary.samples, hasLength(1));
        final sample = summary.samples.single;
        expect(sample.at, now);
        expect(
          sample.network,
          index.isEven ? NetworkContext.wifi : NetworkContext.mobile,
        );
        expect(sample.timedOut, index.isOdd);
        expect(sample.ms, index.isEven ? index + 1 : isNull);
      }
      restored.dispose();
      store.dispose();
    },
  );

  test('interleaved clear and reset do not resurrect an old sample', () async {
    final before = DateTime.now().toUtc();
    final path =
        '${temp.path}${Platform.pathSeparator}quality-clear-reset.json';
    final store = NodeQualityHistory(filePathOverride: path);
    await store.record(key, result(55), now: before);

    await Future.wait([store.clear(key), store.reset()]);

    final restored = NodeQualityHistory(filePathOverride: path);
    expect((await restored.read(key, now: before)).samples, isEmpty);
    restored.dispose();
    store.dispose();
  });

  test(
    'a sample arriving during the first atomic save is persisted in order',
    () async {
      final firstAt = DateTime.now().toUtc().subtract(
        const Duration(minutes: 10),
      );
      final secondAt = firstAt.add(const Duration(minutes: 1));
      final path =
          '${temp.path}${Platform.pathSeparator}quality-write-order.json';
      final store = NodeQualityHistory(filePathOverride: path);
      final gate = _SplitHistoryWriteGate(
        directory: temp.path,
        baseName: p.basename(path),
      );
      var firstDone = false;
      var secondDone = false;

      try {
        // Complete the initial load before installing the write proxy.
        await store.read(key, now: firstAt);
        await gate.run(() async {
          final first = store
              .record(
                key,
                result(41),
                now: firstAt,
                network: NetworkContext.wifi,
              )
              .whenComplete(() => firstDone = true);
          await gate.firstEntered.future.timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TestFailure(
              'first history write did not reach the split-write pause',
            ),
          );

          final second = store
              .record(
                key,
                result(-1, timedOut: true),
                now: secondAt,
                network: NetworkContext.mobile,
              )
              .whenComplete(() => secondDone = true);
          // Let the second record reach the in-memory queue without using a
          // timing-dependent sleep. Its final persistence remains gated.
          await Future<void>.delayed(Duration.zero);
          expect(firstDone, isFalse);
          expect(secondDone, isFalse);

          gate.firstRelease.complete();
          await gate.secondEntered.future.timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TestFailure(
              'second history write did not reach the split-write pause',
            ),
          );
          expect(firstDone, isTrue);
          expect(secondDone, isFalse);

          gate.secondRelease.complete();
          await Future.wait([first, second]).timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TestFailure(
              'history writes did not finish after both releases',
            ),
          );
        });

        expect(store.saveCountForTest, 2);
        final restored = NodeQualityHistory(filePathOverride: path);
        final samples = (await restored.read(key, now: secondAt)).samples;
        expect(samples, hasLength(2));
        expect(samples[0].at, firstAt);
        expect(samples[0].network, NetworkContext.wifi);
        expect(samples[0].timedOut, isFalse);
        expect(samples[0].ms, 41);
        expect(samples[1].at, secondAt);
        expect(samples[1].network, NetworkContext.mobile);
        expect(samples[1].timedOut, isTrue);
        expect(samples[1].ms, isNull);
        restored.dispose();
      } finally {
        if (!gate.firstRelease.isCompleted) gate.firstRelease.complete();
        if (!gate.secondRelease.isCompleted) gate.secondRelease.complete();
        store.dispose();
      }
    },
  );

  test(
    'optional history storage failures do not escape recording callbacks',
    () async {
      final now = DateTime.now().toUtc();
      final blockedPath = Directory(
        '${temp.path}${Platform.pathSeparator}is-a-directory',
      );
      await blockedPath.create();
      final store = NodeQualityHistory(filePathOverride: blockedPath.path);

      await expectLater(store.record(key, result(55), now: now), completes);
      expect((await store.read(key, now: now)).median, 55);
    },
  );

  test(
    'failed clear preserves in-memory history and does not notify',
    () async {
      final blockedPath = Directory(
        '${temp.path}${Platform.pathSeparator}is-a-directory',
      );
      await blockedPath.create();
      final store = NodeQualityHistory(filePathOverride: blockedPath.path);
      await store.record(key, result(55));
      var notified = false;
      final subscription = store.changes.listen((_) => notified = true);
      addTearDown(subscription.cancel);

      await expectLater(store.clear(key), throwsA(anything));
      expect(notified, isFalse);
      expect((await store.read(key)).median, 55);
    },
  );
}

DelayHistoryKey _key({
  int generation = 3,
  int index = -1,
  String name = 'node with a label',
  String url = 'https://secret.example.test/sub?token=hidden',
  DateTime? revision,
}) => (
  profileId: index < 0 ? 'profile-a' : 'profile-$index',
  generation: generation,
  sourceId: null,
  group: 'Proxy',
  provider: 'Provider',
  revision: revision ?? DateTime.utc(2026, 12, 22),
  name: name,
  url: url,
);

String _digest(DelayHistoryKey key) => sha256
    .convert(
      utf8.encode(
        jsonEncode([
          key.profileId,
          key.sourceId,
          key.group,
          key.provider,
          key.name,
          key.url,
        ]),
      ),
    )
    .toString();

class _SplitHistoryWriteGate {
  _SplitHistoryWriteGate({required this.directory, required this.baseName});

  final String directory;
  final String baseName;
  final firstEntered = Completer<void>();
  final firstRelease = Completer<void>();
  final secondEntered = Completer<void>();
  final secondRelease = Completer<void>();
  int writes = 0;

  Future<T> run<T>(Future<T> Function() action) {
    final parent = Zone.current;
    return IOOverrides.runZoned(
      action,
      createFile: (path) {
        final file = parent.run(() => File(path));
        final name = p.basename(path);
        if (p.dirname(path) == directory &&
            name.startsWith('$baseName.') &&
            name.endsWith('.tmp')) {
          return _SplitHistoryFile(file, this);
        }
        return file;
      },
    );
  }
}

class _SplitHistoryFile extends Fake implements File {
  _SplitHistoryFile(this.file, this.gate);

  final File file;
  final _SplitHistoryWriteGate gate;

  @override
  String get path => file.path;

  @override
  Future<bool> exists() => file.exists();

  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      file.readAsString(encoding: encoding);

  @override
  Future<File> writeAsString(
    String contents, {
    Encoding encoding = utf8,
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    final write = ++gate.writes;
    final bytes = encoding.encode(contents);
    final splitAt = bytes.length ~/ 2;
    file.writeAsBytesSync(bytes.sublist(0, splitAt), flush: true);
    final entered = write == 1 ? gate.firstEntered : gate.secondEntered;
    final release = write == 1 ? gate.firstRelease : gate.secondRelease;
    entered.complete();
    await release.future;
    file.writeAsBytesSync(
      bytes.sublist(splitAt),
      mode: FileMode.append,
      flush: flush,
    );
    return file;
  }

  @override
  Future<File> rename(String newPath) => file.rename(newPath);

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      file.delete(recursive: recursive);
}
