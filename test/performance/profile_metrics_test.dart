import 'package:flutter_test/flutter_test.dart';

import '../../tool/performance/profile_metrics.dart';

void main() {
  test('nearest rank and empty data retain measurement boundaries', () {
    expect(distribution([])['p95'], isNull);
    expect(distribution([1, 2, 3, 4, 5])['p50'], 3);
    expect(distribution([1, 2, 3, 4, 5])['p99'], 5);
    expect(frameSummary([])['over_budget_ratio'], isNull);
  });
  test('frame budget follows measured display refresh rate', () {
    final summary = frameSummary([
      {'ui_us': 10000, 'raster_us': 1000, 'total_us': 18000, 'refresh_hz': 60},
      {'ui_us': 10000, 'raster_us': 1000, 'total_us': 18000, 'refresh_hz': 120},
    ]);
    expect(summary['over_budget_ratio'], .5);
    expect(summary['raster_over_budget_ratio'], 0);
  });
  test('operation attribution uses build time and half-open boundaries', () {
    Map<String, num> frame(int start) => {
      'ui_us': 8000, 'raster_us': 500, 'total_us': 9000,
      'refresh_hz': 165, 'build_start_us': start,
      // Arrival can occur after both operations.
      'timing_callback_timeline_us': 100000,
    };
    final rows = operationFrameSummaries(
      [frame(99), frame(100), frame(199), frame(200), frame(300)],
      [
        {'start_timeline_us': 100, 'end_timeline_us': 200, 'phase': 'enter'},
        {'start_timeline_us': 200, 'end_timeline_us': 300, 'phase': 'exit'},
      ],
    );
    expect((rows[0]['frame_summary'] as Map)['frames'], 2);
    expect((rows[1]['frame_summary'] as Map)['frames'], 1);
    expect((rows[0]['frame_summary'] as Map)['over_budget_ratio'], 1);
  });
  test('instrumented trace separates widget builds and render layouts', () {
    final summary = timelineBuildSummary([
      {'cat': 'Dart', 'name': 'BUILD', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'BUILD', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'Text', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'Text', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'RenderFlex', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'RenderFlex', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'Semantics.updateChildren', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'Semantics.updateChildren', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'PAINT', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'PAINT', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'LAYOUT (root)', 'ph': 'B'},
      {'cat': 'Dart', 'name': 'LAYOUT (root)', 'ph': 'E'},
      {'cat': 'Dart', 'name': 'fluxora:navigation', 'ph': 'B'},
      {'cat': 'GC', 'name': 'Scavenge', 'ph': 'B'},
    ]);
    expect(summary['framework_build_phases'], 1);
    expect(summary['widget_rebuild_count'], 1);
    expect(summary['render_object_layout_count'], 1);
    expect(summary['widget_rebuild_counts_by_type'], {'Text': 1});
    expect(summary['render_object_layout_counts_by_type'], {'RenderFlex': 1});
  });
  test('comparison keeps absent and zero-baseline metrics unavailable', () {
    final compared = compareProfiles(
      {
        'startup_us': {
          'first_framework_frame': {'p50': 100, 'p95': 0},
        },
      },
      {
        'startup_us': {
          'first_framework_frame': {'p50': 80, 'p95': 50},
        },
      },
    );
    final startup = compared['startup_us'] as Map;
    final first = startup['first_framework_frame'] as Map;
    expect(first['p50']['delta'], -20);
    expect(first['p50']['change_percent'], -20);
    expect(first['p95']['change_percent'], isNull);
    expect(first['p99']['delta'], isNull);
  });
}
