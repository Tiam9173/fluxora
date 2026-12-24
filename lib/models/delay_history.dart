import 'dart:async';

import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/network_environment.dart';

/// Session only. The URL is part of the lookup, never a display or export field.
typedef DelayHistoryKey = ({
  String profileId,
  int generation,
  String? sourceId,
  String? group,
  String? provider,
  DateTime? revision,
  String name,
  String url,
});

typedef DelaySample = ({
  DateTime at,
  int? ms,
  bool timedOut,
  NetworkContext network,
});

class DelaySummary {
  DelaySummary(this.samples);
  final List<DelaySample> samples;

  int get successes => samples.where((s) => s.ms != null).length;
  int get timeouts => samples.where((s) => s.timedOut).length;
  int get inconclusive => samples.length - successes - timeouts;

  DelaySummary forNetwork(NetworkContext network) =>
      DelaySummary(samples.where((sample) => sample.network == network).toList());

  num? get median {
    final values = samples.map((s) => s.ms).nonNulls.toList()..sort();
    if (values.isEmpty) return null;
    final mid = values.length ~/ 2;
    if (values.length.isOdd) return values[mid];
    return (values[mid - 1] + values[mid]) / 2;
  }
}

class DelayHistory {
  DelayHistory({this.capacity = 8192}) : assert(capacity > 0);
  final int capacity;
  static const window = Duration(minutes: 30);
  static const maxSamples = 12;
  final _samples = <DelayHistoryKey, List<DelaySample>>{};
  final _changes = StreamController<DelayHistoryKey?>.broadcast();
  Stream<DelayHistoryKey?> changes(DelayHistoryKey key) =>
      _changes.stream.where((value) => value == null || value == key);

  void record(
    DelayHistoryKey? key,
    Delay result, {
    DateTime? now,
    NetworkContext network = NetworkContext.unknown,
  }) {
    if (key == null ||
        key.name != result.name ||
        key.url != result.url ||
        result.value == 0 ||
        result.value == null) {
      return;
    }
    final at = now ?? DateTime.now();
    final list = _samples.remove(key) ?? [];
    list.removeWhere((s) => at.difference(s.at) > window || s.at.isAfter(at));
    // Only Core's explicit flag proves timeout. A negative value alone also
    // covers resolution errors or work that never reached URLTest.
    final timedOut = result.timedOut == true;
    list.add((
      at: at,
      ms: !timedOut && result.value! > 0 && result.value != 65535
          ? result.value
          : null,
      timedOut: timedOut,
      network: network,
    ));
    if (list.length > maxSamples) list.removeAt(0);
    if (_samples.length >= capacity) _samples.remove(_samples.keys.first);
    _samples[key] = list;
    if (_changes.hasListener) _changes.add(key);
  }

  DelaySummary read(DelayHistoryKey key, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final list = _samples[key];
    if (list == null) return DelaySummary(const []);
    list.removeWhere((s) => at.difference(s.at) > window || s.at.isAfter(at));
    if (list.isEmpty) _samples.remove(key);
    return DelaySummary(List.unmodifiable(list));
  }

  void clear(DelayHistoryKey key) {
    _samples.remove(key);
    if (_changes.hasListener) _changes.add(key);
  }

  void reset() {
    _samples.clear();
    if (_changes.hasListener) _changes.add(null);
  }
}

final delayHistory = DelayHistory();

/// Build one index per batch. A provider collision is not a node identity.
class DelaySources {
  final _providers = <String, ExternalProvider>{};
  final _ambiguous = <String>{};
  bool _incomplete = false;

  DelaySources(List<ExternalProvider> providers) {
    for (final provider in providers) {
      if (provider.type == 'Rule') continue;
      final proxies = provider.proxies;
      if (proxies == null) {
        if (provider.count != 0) _incomplete = true;
        continue;
      }
      if (proxies.length < provider.count) _incomplete = true;
      for (final proxy in proxies) {
        if (proxy is! Map || proxy['name'] is! String) {
          _incomplete = true;
          continue;
        }
        final name = proxy['name'] as String;
        if (provider.isUpdating || _providers.containsKey(name)) {
          _ambiguous.add(name);
        }
        _providers[name] = provider;
      }
    }
  }

  DelayHistoryKey? key({
    required String? profileId,
    required int generation,
    required String name,
    required String url,
    required String? group,
  }) {
    if (profileId == null ||
        profileId.isEmpty ||
        name.isEmpty ||
        url.isEmpty ||
        _incomplete ||
        _ambiguous.contains(name)) {
      return null;
    }
    final provider = _providers[name];
    return (
      profileId: profileId,
      generation: generation,
      sourceId: null,
      group: group,
      provider: provider?.name,
      revision: provider?.updateAt,
      name: name,
      url: url,
    );
  }
}
