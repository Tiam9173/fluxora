import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_insights.dart';
import '../support/traffic_fixture.dart';

void main() {
  test('legacy history defaults recording off and retains recorded bytes', () {
    final json = trafficFixture()..remove('enabled');
    final ledger = TrafficLedger.fromJson(json);
    expect(ledger.enabled, isFalse);
    expect(ledger.history.total.total, greaterThan(0));
    expect(ledger.apps, isNotEmpty);
    json['enabled'] = true;
    expect(TrafficLedger.fromJson(json).enabled, isTrue);
  });
  test(
    'V3 ranking shares calendar without changing any byte or coverage result',
    () {
      for (final empty in [false, true]) {
        final ledger = TrafficLedger.fromJson(trafficFixture(empty: empty));
        for (final period in TrafficPeriod.values) {
          for (final offset in [0, -1, -400]) {
            final range = TrafficRange(
              period,
              DateTime.now().add(Duration(days: offset)),
            );
            for (final row in ledger.appReports(range)) {
              final full = ledger.report(range, app: row.app);
              expect(row.report.bytes, full.bytes);
              expect(row.report.partial, full.partial);
              expect(row.report.unassigned, full.unassigned);
              expect(row.report.points, isEmpty);
            }
          }
        }
      }
    },
  );
  test('T08 calendar months and Monday weeks', () {
    for (final year in [2024, 2025, 2026]) {
      for (var month = 1; month <= 12; month++) {
        final range = TrafficRange(
          TrafficPeriod.month,
          DateTime(year, month, 15),
        );
        expect(range.dates.length, DateTime(year, month + 1, 0).day);
        expect(range.dates.first.day, 1);
        expect(range.dates.last.month, month);
      }
    }
    expect(
      TrafficRange(TrafficPeriod.week, DateTime(2027, 1, 1)).start,
      DateTime(2026, 12, 28),
    );
  });
  test('T15 totals sum the same daily ledger, A21 app inherits range', () {
    final l = TrafficLedger.fromJson(trafficFixture());
    for (final period in [
      TrafficPeriod.today,
      TrafficPeriod.week,
      TrafficPeriod.month,
    ]) {
      final range = TrafficRange(period, DateTime.now());
      final expected = range.dates.fold(
        const TrafficBytes(),
        (sum, d) =>
            sum +
            (l.history.days[trafficDayKey(d)]?.bytes ?? const TrafficBytes()),
      );
      expect(l.report(range).bytes, expected);
      for (final app in l.apps) {
        final sum = range.dates.fold(
          const TrafficBytes(),
          (sum, d) =>
              sum +
              (app.history.days[trafficDayKey(d)]?.bytes ??
                  const TrafficBytes()),
        );
        expect(l.report(range, app: app).bytes, sum);
      }
    }
  });
  test('T20 missing is unavailable, known monitored zero is zero', () {
    final raw = trafficFixture(empty: true);
    final l = TrafficLedger.fromJson(raw);
    expect(
      l.report(TrafficRange(TrafficPeriod.today, DateTime.now())).bytes,
      isNull,
    );
    final recorded = trafficFixture();
    final days = (recorded['global'] as Map)['days'] as Map;
    days[trafficDayKey(DateTime.now())]['up'] = 0;
    days[trafficDayKey(DateTime.now())]['down'] = 0;
    expect(
      TrafficLedger.fromJson(
        recorded,
      ).report(TrafficRange(TrafficPeriod.today, DateTime.now())).bytes,
      const TrafficBytes(),
    );
  });
  test('T21 binary units and integer precision', () {
    expect(formatTrafficBytes(0), '0 B');
    expect(formatTrafficBytes(1024), '1.00 KiB');
    expect(formatTrafficBytes(1048576), '1.00 MiB');
    const value = 9007199254740993;
    expect(TrafficBytes.fromJson({'up': value, 'down': 7}).total, value + 7);
    expect(
      () => TrafficBytes.fromJson({'up': -1, 'down': 0}),
      throwsFormatException,
    );
  });
  test('T20 navigation skips unrecorded periods and never selects future', () {
    final l = TrafficLedger.fromJson(trafficFixture());
    final range = TrafficRange(TrafficPeriod.month, DateTime.now());
    expect(l.adjacent(range, 1), isNull);
    expect(l.adjacent(range, -1), isNotNull);
  });
  test('A24 clearing global history preserves app period navigation', () {
    final raw = trafficFixture();
    raw['global'] = trafficFixture(empty: true)['global'];
    final l = TrafficLedger.fromJson(raw);
    final range = TrafficRange(TrafficPeriod.month, DateTime.now());
    expect(l.adjacent(range, -1), isNull);
    expect(l.adjacent(range, -1, includeApps: true), isNotNull);
    expect(l.adjacent(range, 1, includeApps: true), isNull);
  });
}
