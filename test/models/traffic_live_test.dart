import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/traffic_live.dart';

void main() {
  final now = DateTime(2026, 12, 8, 12);
  Traffic sample(int age, int rate) =>
      Traffic(up: rate, down: rate * 2)..id = now.millisecondsSinceEpoch - age;

  test(
    'real rate samples are bounded, ordered and deduplicated without integration',
    () {
      final window = TrafficLiveWindow();
      final values = window.update(
        [
          sample(0, 100),
          sample(1000, 200),
          sample(61000, 900),
          sample(-1000, 900),
          sample(1000, 300),
        ],
        120000,
        now,
      );
      expect(values.map((v) => v.up.value), [300, 100]);
      expect(TrafficLiveWindow.current(values, now)?.up.value, 100);
      expect(
        TrafficLiveWindow.current(values, now.add(const Duration(seconds: 6))),
        isNull,
      );
      expect(
        window.update([], 181000, now.add(const Duration(seconds: 61))),
        isEmpty,
      );
    },
  );

  test(
    'window retains earlier observations when the shared buffer rolls over',
    () {
      final window = TrafficLiveWindow();
      window.update([sample(40000, 1), sample(1000, 2)], 120000, now);
      final values = window.update([sample(0, 3)], 120000, now);
      expect(values.map((v) => v.up.value), [1, 2, 3]);
      expect(
        window
            .update(List.generate(500, (i) => sample(i, i)), 120000, now)
            .length,
        120,
      );
    },
  );

  test(
    'stop and new run cannot expose rates from the preceding connection',
    () {
      final window = TrafficLiveWindow();
      window.update([sample(30000, 1)], 120000, now);
      expect(window.update([sample(30000, 1)], null, now), isEmpty);
      expect(
        window
            .update([sample(30000, 1), sample(0, 2)], 1000, now)
            .single
            .up
            .value,
        2,
      );
      expect(window.update([sample(1000, 3)], 0, now), isEmpty);
    },
  );
}
