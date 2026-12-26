import 'package:flutter_test/flutter_test.dart';

import '../../tool/performance/profile_metrics.dart';

void main() {
  Map<String, num> frame(int duration, {int start = 10}) => {
    'ui_us': duration,
    'raster_us': 500,
    'total_us': duration + 1000,
    'refresh_hz': 100,
    'build_start_us': start,
  };
  test(
    'online frame tails survive raw eviction with exact counts and maxima',
    () {
      final raw = BoundedSamples<Map<String, num>>(2);
      final online = OnlineFrameSummary();
      for (final duration in [119394, 100000, 50000, 33330, 16670, 10000, 1]) {
        final sample = frame(duration);
        raw.add(sample);
        online.add(sample);
      }
      final summary = online.snapshot();
      expect(raw.snapshot().map((sample) => sample['ui_us']), [10000, 1]);
      expect(summary['frames'], 7);
      expect((summary['ui_us'] as Map)['max'], 119394);
      expect((summary['ui_us'] as Map)['above_us'], {
        '16670': 4,
        '33330': 3,
        '50000': 2,
        '100000': 1,
      });
      expect(summary['over_budget_count'], 5);
      expect((summary['ui_us'] as Map)['p50_bounds'], {
        'lower_us': 33250,
        'upper_us': 33499,
      });
    },
  );
  test(
    'online histograms keep overflow and empty data explicit and bound top frames',
    () {
      final online = OnlineFrameSummary();
      expect((online.snapshot()['ui_us'] as Map)['p95_bounds'], isNull);
      expect(online.snapshot()['over_budget_ratio'], isNull);
      for (var index = 0; index < 40000; index++) {
        online.add(frame(1000000 + index));
      }
      final summary = online.snapshot();
      expect(summary['frames'], 40000);
      expect((summary['slowest_by_max_ui_raster'] as List).length, 20);
      expect((summary['ui_us'] as Map)['p99_bounds'], {
        'lower_us': 1000000,
        'upper_us': 1039999,
      });
      expect((summary['ui_us'] as Map)['max'], 1039999);
    },
  );
  test(
    'online slow frames use operation timestamps without changing snapshot',
    () {
      final online = OnlineFrameSummary()
        ..add(frame(200000, start: 200), page: 'traffic')
        ..add(frame(100000, start: 199))
        ..add(frame(50000, start: 99));
      final snapshot = online.snapshot();
      final attributed = attributeSlowFrames(snapshot, [
        {
          'page': 'traffic',
          'phase': 'enter',
          'start_timeline_us': 100,
          'end_timeline_us': 200,
        },
        {
          'page': 'traffic',
          'phase': 'scroll',
          'start_timeline_us': 200,
          'end_timeline_us': 300,
        },
      ]);
      final slow = attributed['slowest_by_max_ui_raster'] as List;
      expect(slow[0]['operation']['phase'], 'scroll');
      expect(slow[0]['page_at_callback'], 'traffic');
      expect(slow[1]['operation']['phase'], 'enter');
      expect(slow[2]['operation'], isNull);
      expect(
        (snapshot['slowest_by_max_ui_raster'] as List).first.containsKey(
          'operation',
        ),
        false,
      );
    },
  );
  test('bounded samples retain recent values and report dropped samples', () {
    final samples = BoundedSamples<int>(2);
    samples.add(10);
    samples.add(20);
    samples.add(30);
    expect(samples.snapshot(), [20, 30]);
    expect(samples.totalAdded, 3);
    expect(samples.dropped, 1);
    expect(samples.takeAll(), [20, 30]);
    expect(samples.length, 0);
  });

  test(
    'draining a stage isolates samples added during its asynchronous write',
    () {
      final samples = BoundedSamples<int>(2);
      samples
        ..add(1)
        ..add(2)
        ..add(3);

      final writtenStage = samples.drain();
      samples.add(4);

      expect(writtenStage.values, [2, 3]);
      expect(writtenStage.totalAdded, 3);
      expect(writtenStage.dropped, 1);
      expect(samples.snapshot(), [4]);
      expect(samples.totalAdded, 1);
      expect(samples.dropped, 0);
    },
  );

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
  test('operation attribution preserves input order with unsorted frames', () {
    final rows = operationFrameSummaries(
      [
        {
          'ui_us': 3,
          'raster_us': 1,
          'total_us': 4,
          'refresh_hz': 60,
          'build_start_us': 250,
        },
        {
          'ui_us': 1,
          'raster_us': 1,
          'total_us': 2,
          'refresh_hz': 60,
          'build_start_us': 50,
        },
      ],
      [
        {'start_timeline_us': 200, 'end_timeline_us': 300, 'phase': 'second'},
        {'start_timeline_us': 0, 'end_timeline_us': 100, 'phase': 'first'},
      ],
    );
    expect(rows.map((row) => row['phase']), ['second', 'first']);
    expect((rows[0]['frame_summary'] as Map)['frames'], 1);
    expect((rows[1]['frame_summary'] as Map)['frames'], 1);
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
