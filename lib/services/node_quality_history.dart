import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// A small, privacy-preserving history for explicit node delay measurements.
///
/// The persisted key is a digest of the profile/provider/node/test identity.
/// URLs and raw node names never enter the file. Samples are bounded to one
/// week and 24 observations per identity; this is an evidence aid, not a
/// scheduler or an automatic node selector.
class NodeQualityHistory {
  NodeQualityHistory({
    this.filePathOverride,
    NetworkEnvironmentHistory? environmentHistory,
  }) : _environmentHistory = environmentHistory ?? networkEnvironment;

  static const schemaVersion = 1;
  static const maxKeys = 512;
  static const maxSamples = 24;
  static const window = Duration(days: 7);

  final String? filePathOverride;
  final NetworkEnvironmentHistory _environmentHistory;
  final _samples = <String, List<DelaySample>>{};
  final _changes = StreamController<void>.broadcast();
  Future<void>? _loadFuture;
  Future<void> _saveFuture = Future<void>.value();
  Completer<void>? _pendingSave;
  bool _saveStartScheduled = false;

  @visibleForTesting
  int saveCountForTest = 0;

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
          final network =
              NetworkContext.values
                  .where((value) => value.name == item['network'])
                  .firstOrNull ??
              NetworkContext.unknown;
          parsed.add((at: at, ms: ms, timedOut: timedOut, network: network));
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

  DelaySample? _sampleFor(Delay result, DateTime at, NetworkContext network) {
    if (result.value == null || result.value == 0) return null;
    final timedOut = result.timedOut == true;
    final ms = !timedOut && result.value! > 0 && result.value != 65535
        ? result.value
        : null;
    return (at: at, ms: ms, timedOut: timedOut, network: network);
  }

  Future<void> record(
    DelayHistoryKey? key,
    Delay result, {
    DateTime? now,
    NetworkContext network = NetworkContext.unknown,
    EnvironmentTicket? environment,
  }) => recordBatch(
    [(key: key, result: result)],
    now: now,
    network: network,
    environment: environment,
  );

  /// Records one explicit test batch with one atomic snapshot write.
  ///
  /// Large provider tests can contain thousands of results. Applying all of
  /// them in memory first avoids one full-file write per node.
  Future<void> recordBatch(
    Iterable<({DelayHistoryKey? key, Delay result})> results, {
    DateTime? now,
    NetworkContext network = NetworkContext.unknown,
    EnvironmentTicket? environment,
  }) async {
    // Attribute at receipt, before a local history load can yield to another
    // network. The original measurement ticket is retired on any change.
    final at = now ?? DateTime.now();
    final actualNetwork = environment == null
        ? network
        : _environmentHistory.contextFor(environment);
    final accepted = [
      for (final entry in results)
        if (entry.key != null &&
            entry.key!.name == entry.result.name &&
            entry.key!.url == entry.result.url &&
            entry.result.value != 0 &&
            entry.result.value != null)
          entry,
    ];
    if (accepted.isEmpty) return;
    if (environment != null && _environmentHistory.accepts(environment)) {
      final samples = [
        for (final entry in accepted)
          _sampleFor(entry.result, at, actualNetwork)!,
      ];
      // One event per Core response, never one timeline event per batch node.
      final only = accepted.length == 1 ? accepted.single : null;
      _environmentHistory.observe(
        EnvironmentField.nodeTest,
        samples.any((sample) => sample.timedOut)
            ? EnvironmentValue.timedOut
            : samples.every((sample) => sample.ms != null)
            ? EnvironmentValue.success
            : EnvironmentValue.inconclusive,
        source: EnvironmentSource.core,
        origin: environment,
        latency: only == null ? null : samples.single.ms,
        measurementIdentity: only == null ? null : _keyOf(only.key!),
      );
    }
    await _ensureLoaded();
    var changed = false;
    for (final entry in accepted) {
      final key = entry.key;
      final result = entry.result;
      if (key == null ||
          key.name != result.name ||
          key.url != result.url ||
          result.value == 0) {
        continue;
      }
      final sample = _sampleFor(result, at, actualNetwork);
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
    final completer = _pendingSave ??= Completer<void>();
    if (!_saveStartScheduled) {
      _saveStartScheduled = true;
      // Let concurrent unawaited record callbacks share one not-yet-started save.
      scheduleMicrotask(() async {
        final pending = _pendingSave!;
        _pendingSave = null;
        _saveStartScheduled = false;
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
                      'network': sample.network.name,
                    },
                ],
            },
          };
          await AtomicConfigStorage(await _filePath()).save(data);
          saveCountForTest++;
        });
        _saveFuture = operation.catchError((_) {});
        try {
          await operation;
          pending.complete();
        } catch (error, stack) {
          pending.completeError(error, stack);
        }
      });
    }
    return completer.future;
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
