import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:path/path.dart' as p;

/// A small, privacy-preserving history for explicit node delay measurements.
///
/// The persisted key is a digest of the profile/provider/node/test identity.
/// URLs and raw node names never enter the file. Samples are bounded to one
/// week and 24 observations per identity; this is an evidence aid, not a
/// scheduler or an automatic node selector.
class NodeQualityHistory {
  NodeQualityHistory({this.filePathOverride});

  static const schemaVersion = 1;
  static const maxKeys = 512;
  static const maxSamples = 24;
  static const window = Duration(days: 7);

  final String? filePathOverride;
  final _samples = <String, List<DelaySample>>{};
  final _changes = StreamController<void>.broadcast();
  Future<void>? _loadFuture;
  Future<void> _saveFuture = Future<void>.value();

  Stream<void> get changes => _changes.stream;

  Future<String> _filePath() async =>
      filePathOverride ??
      p.join(await appPath.homeDirPath, 'node_quality_history.json');

  String _keyOf(DelayHistoryKey key) {
    // Provider refresh timestamps change independently of node identity.
    final canonical = jsonEncode([
      key.profileId,
      key.sourceId,
      key.group,
      key.provider,
      key.name,
      key.url,
    ]);
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  Future<void> _ensureLoaded() {
    return _loadFuture ??= _load();
  }

  Future<void> _load() async {
    try {
      final data = await AtomicConfigStorage(
        await _filePath(),
      ).load(accept: (value) => value['version'] == schemaVersion);
      final raw = data?['samples'];
      if (raw is! Map) return;
      final now = DateTime.now();
      for (final entry in raw.entries) {
        final list = entry.value;
        if (list is! List) continue;
        final parsed = <DelaySample>[];
        for (final item in list) {
          if (item is! Map) continue;
          final at = DateTime.tryParse(item['at']?.toString() ?? '');
          if (at == null || now.difference(at) > window || at.isAfter(now)) {
            continue;
          }
          final ms = (item['ms'] as num?)?.toInt();
          final timedOutValue = item['timedOut'];
          if (timedOutValue is! bool) continue;
          final timedOut = timedOutValue;
          parsed.add((at: at, ms: ms, timedOut: timedOut));
        }
        if (parsed.isNotEmpty) {
          parsed.sort((a, b) => a.at.compareTo(b.at));
          _samples[entry.key.toString()] = parsed.length > maxSamples
              ? parsed.sublist(parsed.length - maxSamples)
              : parsed;
        }
      }
      _trimKeys();
    } catch (_) {
      // A corrupt optional history must never block startup or delay tests.
      _samples.clear();
    } finally {
      if (_changes.hasListener) _changes.add(null);
    }
  }

  void _trimKeys() {
    if (_samples.length <= maxKeys) return;
    final keys = _samples.keys.toList()
      ..sort((a, b) {
        final aAt = _samples[a]!.last.at;
        final bAt = _samples[b]!.last.at;
        return aAt.compareTo(bAt);
      });
    for (final key in keys.take(_samples.length - maxKeys)) {
      _samples.remove(key);
    }
  }

  DelaySample? _sampleFor(Delay result, DateTime at) {
    if (result.value == null || result.value == 0) return null;
    final timedOut = result.timedOut == true;
    final ms = !timedOut && result.value! > 0 && result.value != 65535
        ? result.value
        : null;
    return (at: at, ms: ms, timedOut: timedOut);
  }

  Future<void> record(DelayHistoryKey? key, Delay result, {DateTime? now}) =>
      recordBatch([(key: key, result: result)], now: now);

  /// Records one explicit test batch with one atomic snapshot write.
  ///
  /// Large provider tests can contain thousands of results. Applying all of
  /// them in memory first avoids one full-file write per node.
  Future<void> recordBatch(
    Iterable<({DelayHistoryKey? key, Delay result})> results, {
    DateTime? now,
  }) async {
    await _ensureLoaded();
    final at = now ?? DateTime.now();
    var changed = false;
    for (final entry in results) {
      final key = entry.key;
      final result = entry.result;
      if (key == null ||
          key.name != result.name ||
          key.url != result.url ||
          result.value == 0) {
        continue;
      }
      final sample = _sampleFor(result, at);
      if (sample == null) continue;
      final digest = _keyOf(key);
      final list = _samples[digest] ?? <DelaySample>[];
      list.removeWhere((value) => at.difference(value.at) > window);
      list.add(sample);
      if (list.length > maxSamples) {
        list.removeRange(0, list.length - maxSamples);
      }
      _samples[digest] = list;
      changed = true;
    }
    if (!changed) return;
    _trimKeys();
    try {
      await _queueSave();
    } catch (_) {
      // History is optional; never let a local storage failure escape from
      // an unawaited delay-result callback or affect the measurement itself.
    }
    if (_changes.hasListener) _changes.add(null);
  }

  Future<void> _queueSave() {
    final operation = _saveFuture.then((_) async {
      final data = <String, dynamic>{
        'version': schemaVersion,
        'samples': {
          for (final entry in _samples.entries)
            entry.key: [
              for (final sample in entry.value)
                {
                  'at': sample.at.toUtc().toIso8601String(),
                  if (sample.ms != null) 'ms': sample.ms,
                  'timedOut': sample.timedOut,
                },
            ],
        },
      };
      await AtomicConfigStorage(await _filePath()).save(data);
    });
    _saveFuture = operation.catchError((_) {});
    return operation;
  }

  Future<DelaySummary> read(DelayHistoryKey key, {DateTime? now}) async {
    await _ensureLoaded();
    final at = now ?? DateTime.now();
    final digest = _keyOf(key);
    final list = _samples[digest];
    if (list == null) return DelaySummary(const []);
    list.removeWhere(
      (sample) => at.difference(sample.at) > window || sample.at.isAfter(at),
    );
    if (list.isEmpty) {
      _samples.remove(digest);
      return DelaySummary(const []);
    }
    return DelaySummary(List.unmodifiable(list));
  }

  Future<void> clear(DelayHistoryKey key) async {
    await _ensureLoaded();
    final digest = _keyOf(key);
    final previous = _samples.remove(digest);
    try {
      await _queueSave();
    } catch (_) {
      if (previous != null) {
        final restored = [...previous, ...?_samples[digest]]
          ..sort((a, b) => a.at.compareTo(b.at));
        if (restored.length > maxSamples) {
          restored.removeRange(0, restored.length - maxSamples);
        }
        _samples[digest] = restored;
      }
      rethrow;
    }
    if (_changes.hasListener) _changes.add(null);
  }

  Future<void> reset() async {
    await _ensureLoaded();
    _samples.clear();
    await _queueSave();
    if (_changes.hasListener) _changes.add(null);
  }

  void dispose() {
    _changes.close();
  }
}

final nodeQualityHistory = NodeQualityHistory();
