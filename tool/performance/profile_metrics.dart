import 'dart:math' as math;
import 'dart:collection';

/// A fixed-capacity sample buffer. The newest samples remain available while
/// [dropped] makes any incomplete observation explicit.
class BoundedSamples<T> {
  BoundedSamples(this.capacity) {
    if (capacity < 1) throw ArgumentError.value(capacity, 'capacity');
  }

  final int capacity;
  final Queue<T> _items = Queue<T>();
  int totalAdded = 0;
  int dropped = 0;

  int get length => _items.length;

  void add(T value) {
    totalAdded++;
    if (_items.length == capacity) {
      _items.removeFirst();
      dropped++;
    }
    _items.addLast(value);
  }

  List<T> snapshot() => List<T>.unmodifiable(_items);

  List<T> takeAll() {
    final values = snapshot();
    _items.clear();
    return values;
  }

  ({List<T> values, int totalAdded, int dropped}) drain() {
    final batch = (
      values: snapshot(),
      totalAdded: totalAdded,
      dropped: dropped,
    );
    _items.clear();
    totalAdded = 0;
    dropped = 0;
    return batch;
  }

  void clear() {
    _items.clear();
    totalAdded = 0;
    dropped = 0;
  }
}

/// Exact lifetime counts/maxima with bounded storage. Percentiles use 250 us
/// histogram buckets up to 1 s; the final bucket extends to the observed max.
class OnlineFrameSummary {
  static const bucketUs = 250;
  static const bucketLimitUs = 1000000;
  static const thresholdsUs = [16670, 33330, 50000, 100000];
  static const fields = ['ui_us', 'raster_us', 'total_us'];
  final _histograms = {
    for (final field in fields)
      field: List<int>.filled(bucketLimitUs ~/ bucketUs + 1, 0),
  };
  final _maxima = {for (final field in fields) field: 0};
  final _thresholdCounts = {
    for (final field in fields)
      field: {for (final threshold in thresholdsUs) threshold: 0},
  };
  final _overBudget = {'ui_us': 0, 'raster_us': 0, 'either': 0};
  final _slowest = <Map<String, Object?>>[];
  int count = 0;

  void add(Map<String, num> frame, {String? page}) {
    count++;
    for (final field in fields) {
      final duration = frame[field]!.toInt();
      _maxima[field] = math.max(_maxima[field]!, duration);
      final bucket = (duration ~/ bucketUs).clamp(0, bucketLimitUs ~/ bucketUs);
      _histograms[field]![bucket]++;
      for (final threshold in thresholdsUs) {
        if (duration > threshold) {
          _thresholdCounts[field]![threshold] =
              _thresholdCounts[field]![threshold]! + 1;
        }
      }
    }
    final budget = 1000000 / frame['refresh_hz']!;
    if (frame['ui_us']! > budget) {
      _overBudget['ui_us'] = _overBudget['ui_us']! + 1;
    }
    if (frame['raster_us']! > budget) {
      _overBudget['raster_us'] = _overBudget['raster_us']! + 1;
    }
    if (math.max(frame['ui_us']!, frame['raster_us']!) > budget) {
      _overBudget['either'] = _overBudget['either']! + 1;
    }
    num cost(Map value) => math.max(value['ui_us']!, value['raster_us']!);
    if (_slowest.length < 20 || cost(frame) > cost(_slowest.last)) {
      _slowest.add({...frame, 'page_at_callback': ?page});
      _slowest.sort((a, b) => cost(b).compareTo(cost(a)));
      if (_slowest.length > 20) _slowest.removeLast();
    }
  }

  Map<String, Object?> snapshot() {
    Map<String, int>? percentile(String field, double p) {
      if (count == 0) return null;
      final rank = (count * p).ceil();
      var cumulative = 0;
      final histogram = _histograms[field]!;
      for (var index = 0; index < histogram.length; index++) {
        cumulative += histogram[index];
        if (cumulative >= rank) {
          return {
            'lower_us': index * bucketUs,
            'upper_us': math.min(
              _maxima[field]!,
              index == histogram.length - 1
                  ? _maxima[field]!
                  : (index + 1) * bucketUs - 1,
            ),
          };
        }
      }
      throw StateError('Inconsistent frame histogram');
    }

    return {
      'frames': count,
      'counts_and_maxima': 'exact across all observed timing callbacks',
      'percentile_method': 'nearest-rank histogram bounds; not exact quantiles',
      'histogram_bucket_us': bucketUs,
      'histogram_overflow_from_us': bucketLimitUs,
      for (final field in fields)
        field: {
          'max': count == 0 ? null : _maxima[field],
          'p50_bounds': percentile(field, .50),
          'p95_bounds': percentile(field, .95),
          'p99_bounds': percentile(field, .99),
          'above_us': {
            for (final threshold in thresholdsUs)
              '$threshold': _thresholdCounts[field]![threshold],
          },
        },
      'over_budget_count': _overBudget['either'],
      'ui_over_budget_count': _overBudget['ui_us'],
      'raster_over_budget_count': _overBudget['raster_us'],
      'over_budget_ratio': count == 0 ? null : _overBudget['either']! / count,
      'slowest_by_max_ui_raster': [
        for (final frame in _slowest) Map<String, Object?>.of(frame),
      ],
    };
  }
}

/// Attribute only retained top frames, using build time rather than callback
/// arrival. A frame outside all half-open windows remains explicitly unknown.
Map<String, Object?> attributeSlowFrames(
  Map<String, Object?> summary,
  List<Map<String, Object?>> operations,
) => {
  ...summary,
  'slowest_by_max_ui_raster': [
    for (final frame
        in (summary['slowest_by_max_ui_raster'] as List).cast<Map>())
      {
        ...frame,
        'operation': operations.cast<Map<String, Object?>?>().firstWhere(
          (operation) =>
              frame['build_start_us'] != null &&
              (frame['build_start_us'] as num) >=
                  (operation!['start_timeline_us'] as int) &&
              (frame['build_start_us'] as num) <
                  (operation['end_timeline_us'] as int),
          orElse: () => null,
        ),
      },
  ],
};

/// Nearest-rank percentiles. Empty samples remain unavailable rather than zero.
Map<String, Object?> distribution(Iterable<num> values) {
  final sorted = values.map((v) => v.toDouble()).toList()..sort();
  double? percentile(double p) =>
      sorted.isEmpty ? null : sorted[(sorted.length * p).ceil() - 1];
  return {
    'count': sorted.length,
    'p50': percentile(.50),
    'p95': percentile(.95),
    'p99': percentile(.99),
    'max': sorted.isEmpty ? null : sorted.last,
  };
}

Map<String, Object?> frameSummary(List<Map<String, num>> frames) {
  double overBudget(String field) => frames.isEmpty
      ? 0
      : frames.where((f) => f[field]! > 1000000 / f['refresh_hz']!).length /
            frames.length;
  return {
    'frames': frames.length,
    'ui_us': distribution(frames.map((f) => f['ui_us']!)),
    'raster_us': distribution(frames.map((f) => f['raster_us']!)),
    'total_us': distribution(frames.map((f) => f['total_us']!)),
    'refresh_hz': frames.map((f) => f['refresh_hz']).toSet().toList(),
    // UI/raster are pipelined; total span includes scheduling and is separate.
    'over_budget_ratio': frames.isEmpty
        ? null
        : frames
                  .where(
                    (f) =>
                        math.max(f['ui_us']!, f['raster_us']!) >
                        1000000 / f['refresh_hz']!,
                  )
                  .length /
              frames.length,
    'ui_over_budget_ratio': frames.isEmpty ? null : overBudget('ui_us'),
    'raster_over_budget_ratio': frames.isEmpty ? null : overBudget('raster_us'),
  };
}

/// Attributes UI work by its engine build-start timestamp, not callback arrival.
/// Timing callbacks may batch several operations. Half-open windows avoid
/// double-counting frames at a boundary; gaps remain explicitly unattributed.
List<Map<String, Object?>> operationFrameSummaries(
  List<Map<String, num>> frames,
  List<Map<String, Object?>> operations,
) {
  if (frames.isEmpty || operations.isEmpty) {
    return [
      for (final operation in operations)
        {...operation, 'frame_summary': frameSummary(const [])},
    ];
  }
  final orderedOperations =
      [
        for (var index = 0; index < operations.length; index++)
          (index: index, operation: operations[index]),
      ]..sort(
        (a, b) => (a.operation['start_timeline_us'] as int).compareTo(
          b.operation['start_timeline_us'] as int,
        ),
      );
  final disjoint = [
    for (var index = 1; index < orderedOperations.length; index++)
      (orderedOperations[index - 1].operation['end_timeline_us'] as int) <=
          (orderedOperations[index].operation['start_timeline_us'] as int),
  ].every((value) => value);
  if (!disjoint) {
    // Keep the general overlapping-window behavior; current driver operations
    // are sequential and use the linear sweep below.
    return [
      for (final operation in operations)
        {
          ...operation,
          'frame_summary': frameSummary(
            frames
                .where(
                  (frame) =>
                      frame['build_start_us'] != null &&
                      frame['build_start_us']! >=
                          (operation['start_timeline_us'] as int) &&
                      frame['build_start_us']! <
                          (operation['end_timeline_us'] as int),
                )
                .toList(growable: false),
          ),
        },
    ];
  }

  final orderedFrames =
      frames
          .where((frame) => frame['build_start_us'] != null)
          .toList(growable: false)
        ..sort((a, b) => a['build_start_us']!.compareTo(b['build_start_us']!));
  final result = List<Map<String, Object?>>.filled(
    operations.length,
    const {},
    growable: false,
  );
  var frameIndex = 0;
  for (final entry in orderedOperations) {
    final operation = entry.operation;
    final start = operation['start_timeline_us'] as int;
    final end = operation['end_timeline_us'] as int;
    while (frameIndex < orderedFrames.length &&
        orderedFrames[frameIndex]['build_start_us']! < start) {
      frameIndex++;
    }
    final firstFrame = frameIndex;
    while (frameIndex < orderedFrames.length &&
        orderedFrames[frameIndex]['build_start_us']! < end) {
      frameIndex++;
    }
    result[entry.index] = {
      ...operation,
      'frame_summary': frameSummary(
        orderedFrames.sublist(firstFrame, frameIndex),
      ),
    };
  }
  return result;
}

/// Counts widget build and render-object layout spans in a Flutter VM trace.
///
/// Call only for a separately instrumented run: enabling these timeline spans
/// adds overhead and they must not be mixed with the frame-time sample.
Map<String, Object?> timelineBuildSummary(Iterable<Map> events) {
  final widgets = <String, int>{};
  final layouts = <String, int>{};
  var buildPhases = 0;
  for (final event in events) {
    if (event['cat'] != 'Dart' || event['ph'] != 'B') continue;
    final name = event['name'];
    if (name is! String || name.startsWith('fluxora:')) continue;
    if (name == 'BUILD') {
      buildPhases++;
    } else if (name.startsWith('Render') || name.startsWith('_Render')) {
      layouts.update(name, (count) => count + 1, ifAbsent: () => 1);
    } else if (!name.contains('.') &&
        name != name.toUpperCase() &&
        !name.endsWith(' (root)')) {
      widgets.update(name, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  return {
    'framework_build_phases': buildPhases,
    'widget_rebuild_count': widgets.values.fold<int>(
      0,
      (sum, count) => sum + count,
    ),
    'widget_rebuild_counts_by_type': widgets,
    'render_object_layout_count': layouts.values.fold<int>(
      0,
      (sum, count) => sum + count,
    ),
    'render_object_layout_counts_by_type': layouts,
  };
}

/// Compares matching exported metrics without treating missing data as zero.
Map<String, Object?> compareProfiles(Map before, Map after) {
  Map<String, Object?> change(Object? a, Object? b) => {
    'before': a,
    'after': b,
    'delta': a is num && b is num ? b - a : null,
    'change_percent': a is num && b is num && a != 0 ? (b - a) * 100 / a : null,
  };
  Map<String, Map> scenarios(Map source) => {
    for (final scenario in source['scenarios'] as List? ?? const [])
      if (scenario is Map) scenario['scenario'] as String: scenario,
  };
  final first = scenarios(before);
  final second = scenarios(after);
  return {
    'schema': 1,
    'boundary':
        'Numeric comparison only; verify identical host, data, build and sampling conditions.',
    'startup_us': {
      for (final key in (before['startup_us'] as Map? ?? const {}).keys)
        key: {
          for (final percentile in ['p50', 'p95', 'p99'])
            percentile: change(
              before['startup_us']?[key]?[percentile],
              after['startup_us']?[key]?[percentile],
            ),
        },
    },
    'scenarios': {
      for (final name in {...first.keys, ...second.keys})
        name: {
          for (final metric in ['ui_us', 'raster_us', 'total_us'])
            metric: {
              for (final percentile in ['p50', 'p95', 'p99'])
                percentile: change(
                  first[name]?['fixture']?['frame_summary']?[metric]?[percentile],
                  second[name]?['fixture']?['frame_summary']?[metric]?[percentile],
                ),
            },
          'provider_updates': change(
            first[name]?['fixture']?['provider_updates'],
            second[name]?['fixture']?['provider_updates'],
          ),
          'cpu_ms': change(first[name]?['cpu_ms'], second[name]?['cpu_ms']),
          'post_gc_heap_usage': change(
            first[name]?['live_after_forced_gc_after']?['heapUsage'],
            second[name]?['live_after_forced_gc_after']?['heapUsage'],
          ),
        },
    },
  };
}
