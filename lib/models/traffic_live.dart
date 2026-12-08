import 'common.dart';

/// A view-local window of existing Core rate samples, never a byte ledger.
class TrafficLiveWindow {
  static const windowMs = 60000;
  static const staleMs = 5000;
  final Map<int, Traffic> _samples = {};
  int? _elapsed;

  List<Traffic> update(List<Traffic> source, int? elapsed, DateTime now) {
    if (elapsed == null || (_elapsed != null && elapsed < _elapsed!)) {
      _samples.clear();
    }
    _elapsed = elapsed;
    if (elapsed == null) return const [];
    final end = now.millisecondsSinceEpoch;
    // Exclude samples from a previous run, including a rapid stop/start.
    final start = end - elapsed;
    for (final sample in source) {
      if (sample.id >= start && sample.id <= end) {
        _samples[sample.id] = sample;
      }
    }
    _samples.removeWhere(
      (at, _) => at < end - windowMs || at > end || at < start,
    );
    final keys = _samples.keys.toList()..sort();
    // Bound memory even if a future producer emits more than one sample/s.
    for (final key in keys.take((keys.length - 120).clamp(0, keys.length))) {
      _samples.remove(key);
    }
    return [for (final key in keys.where(_samples.containsKey)) _samples[key]!];
  }

  static Traffic? current(List<Traffic> samples, DateTime now) {
    if (samples.isEmpty) return null;
    final last = samples.last;
    final age = now.millisecondsSinceEpoch - last.id;
    return age >= 0 && age <= staleMs ? last : null;
  }
}
