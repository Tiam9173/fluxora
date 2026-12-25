import 'dart:math' as math;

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
) => [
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
