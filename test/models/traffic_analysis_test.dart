import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_analysis.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_reminder.dart';

Map<String, dynamic> _bucket(
  DateTime day, {
  int up = 0,
  int down = 0,
  bool partial = false,
}) => {
  'up': up,
  'down': down,
  'first': DateTime(day.year, day.month, day.day).toIso8601String(),
  'last': DateTime(day.year, day.month, day.day, 23, 59, 55).toIso8601String(),
  'partial': partial,
};

Map<String, dynamic> _history(
  Map<String, dynamic> days, {
  Map<String, dynamic> hours = const {},
  bool partial = false,
}) => {
  'total': {'up': 0, 'down': 0},
  'unassigned': {'up': 0, 'down': 0},
  'days': days,
  'hours': hours,
  'months': <String, dynamic>{},
  'partial': partial,
};

TrafficLedger _ledger({
  required DateTime now,
  Map<String, dynamic> globalDays = const {},
  Map<String, dynamic> globalHours = const {},
  bool globalPartial = false,
  Map<String, dynamic> appDays = const {},
  Map<String, dynamic>? unknownDays,
  String appName = 'Test app',
  DateTime? appSince,
  bool appsPartial = false,
  bool enabled = true,
  int unassigned = 0,
}) {
  final zero = {'up': 0, 'down': 0};
  final since = DateTime(2024, 12, 1);
  return TrafficLedger.fromJson({
    'version': 1,
    'enabled': enabled,
    'since': since.toIso8601String(),
    'updated': now.toIso8601String(),
    'sessionSince': since.toIso8601String(),
    'appsSince': since.toIso8601String(),
    'session': zero,
    'global': {
      ..._history(globalDays, hours: globalHours, partial: globalPartial),
      'unassigned': {'up': unassigned, 'down': 0},
    },
    'appsEnabled': true,
    'appsPartial': appsPartial,
    'warning': null,
    'retainedFrom': null,
    'sessionPoints': const [],
    'apps': {
      'app-stable-key': {
        'key': 'app-stable-key',
        'name': appName,
        'status': 'process',
        'since': (appSince ?? since).toIso8601String(),
        'history': _history(appDays),
        'session': zero,
      },
      if (unknownDays != null)
        'unknown': {
          'key': 'unknown',
          'name': 'unknown',
          'status': 'unattributed',
          'since': since.toIso8601String(),
          'history': _history(unknownDays),
          'session': zero,
        },
    },
  });
}

Map<String, dynamic> _days(
  Iterable<DateTime> dates, {
  required int up,
  required int down,
  bool partial = false,
}) => {
  for (final day in dates)
    trafficDayKey(day): _bucket(day, up: up, down: down, partial: partial),
};

void main() {
  group('TrafficUsageAnalysis', () {
    final now = DateTime(2025, 1, 20, 12);
    final range = TrafficRange(TrafficPeriod.week, DateTime(2025, 1, 6));

    test('compares matching complete week buckets and stable app identity', () {
      final previous = range.shift(-1);
      final globalDays = <String, dynamic>{
        ..._days(previous.dates, up: 10, down: 20),
        ..._days(range.dates, up: 20, down: 30),
      };
      final ledger = _ledger(
        now: now,
        globalDays: globalDays,
        appDays: globalDays,
      );

      final result = TrafficUsageAnalysis.compare(ledger, range, now: now);
      expect(result.status, TrafficComparisonStatus.exact);
      expect(result.current, const TrafficBytes(140, 210));
      expect(result.previous, const TrafficBytes(70, 140));
      expect(result.totalDelta, 140);
      expect(result.totalPercentChange, 2 / 3);
      expect(result.uploadPercentChange, 1);
      expect(result.downloadPercentChange, 0.5);

      final app = TrafficUsageAnalysis.compareApps(
        ledger,
        range,
        now: now,
      ).single;
      expect(app.key, 'app-stable-key');
      expect(app.change, TrafficAppChangeKind.increased);
      expect(app.totalDelta, 140);
      expect(app.totalPercentChange, 2 / 3);
    });

    test('a missing paired day stays partial and is never treated as zero', () {
      final previous = range.shift(-1);
      final currentDays = _days(range.dates, up: 20, down: 30);
      final previousDays = _days(previous.dates, up: 10, down: 20)
        ..remove(trafficDayKey(previous.dates.last));
      final ledger = _ledger(
        now: now,
        globalDays: {...currentDays, ...previousDays},
      );

      final result = TrafficUsageAnalysis.compare(ledger, range, now: now);
      expect(result.status, TrafficComparisonStatus.partial);
      expect(result.pairedBuckets, 6);
      expect(result.current, const TrafficBytes(120, 180));
      expect(result.previous, const TrafficBytes(60, 120));
      expect(result.totalPercentChange, isNull);
    });

    test(
      'present partial buckets retain their known bytes but never claim exact',
      () {
        final previous = range.shift(-1);
        final currentDays = _days(range.dates, up: 20, down: 30, partial: true);
        final previousDays = _days(previous.dates, up: 10, down: 20);
        final ledger = _ledger(
          now: now,
          globalDays: {...currentDays, ...previousDays},
        );

        final result = TrafficUsageAnalysis.compare(ledger, range, now: now);
        expect(result.status, TrafficComparisonStatus.partial);
        expect(result.pairedBuckets, 7);
        expect(result.current, const TrafficBytes(140, 210));
        expect(result.previous, const TrafficBytes(70, 140));
        expect(result.totalPercentChange, isNull);
      },
    );

    test('no paired day is unavailable rather than a zero baseline', () {
      final ledger = _ledger(
        now: now,
        globalDays: _days(range.dates, up: 20, down: 30),
      );
      final result = TrafficUsageAnalysis.compare(ledger, range, now: now);
      expect(result.status, TrafficComparisonStatus.unavailable);
      expect(result.current, isNull);
      expect(result.previous, isNull);
      expect(result.totalDelta, isNull);
    });

    test('zero previous totals do not produce a percentage', () {
      final previous = range.shift(-1);
      final ledger = _ledger(
        now: now,
        globalDays: {
          ..._days(previous.dates, up: 0, down: 0),
          ..._days(range.dates, up: 10, down: 20),
        },
      );
      final result = TrafficUsageAnalysis.compare(ledger, range, now: now);
      expect(result.status, TrafficComparisonStatus.exact);
      expect(result.previous, const TrafficBytes());
      expect(result.totalDelta, 210);
      expect(result.totalPercentChange, isNull);
    });

    test('full unequal-length months are incomparable', () {
      final march = TrafficRange(TrafficPeriod.month, DateTime(2025, 3, 15));
      final ledger = _ledger(now: DateTime(2025, 5, 1));
      final result = TrafficUsageAnalysis.compare(
        ledger,
        march,
        now: DateTime(2025, 5, 1),
      );
      expect(result.status, TrafficComparisonStatus.incomparable);
      expect(result.current, isNull);
    });

    test('app comparison keeps unequal-length months incomparable', () {
      final march = TrafficRange(TrafficPeriod.month, DateTime(2025, 3, 15));
      final ledger = _ledger(now: DateTime(2025, 5, 1));
      final result = TrafficUsageAnalysis.compareApps(
        ledger,
        march,
        now: DateTime(2025, 5, 1),
      ).single;
      expect(result.status, TrafficComparisonStatus.incomparable);
      expect(result.current, isNull);
      expect(result.previous, isNull);
      expect(result.change, TrafficAppChangeKind.unavailable);
    });

    test('current month is incomparable when aligned dates do not exist', () {
      final march = TrafficRange(TrafficPeriod.month, DateTime(2025, 3, 1));
      final ledger = _ledger(now: DateTime(2025, 3, 31, 12));
      final result = TrafficUsageAnalysis.compare(
        ledger,
        march,
        now: DateTime(2025, 3, 31, 12),
      );
      expect(result.status, TrafficComparisonStatus.incomparable);
    });

    test('newly observed app is reported without inventing prior traffic', () {
      final appSince = DateTime(2025, 1, 8, 12);
      final observedDays = [DateTime(2025, 1, 8), DateTime(2025, 1, 9)];
      final ledger = _ledger(
        now: now,
        globalDays: _days(range.dates, up: 1, down: 1),
        appDays: _days(observedDays, up: 30, down: 40),
        appSince: appSince,
      );

      final app = TrafficUsageAnalysis.compareApps(
        ledger,
        range,
        now: now,
      ).single;
      expect(app.newlyObserved, isTrue);
      expect(app.change, TrafficAppChangeKind.newlyObserved);
      expect(app.status, TrafficComparisonStatus.partial);
      expect(app.current, const TrafficBytes(60, 80));
      expect(app.previous, const TrafficBytes());
      expect(app.totalDelta, 140);
      expect(app.totalPercentChange, isNull);
    });

    test('single-app CSV keeps app identity private and scopes the row', () {
      final previous = range.shift(-1);
      final globalDays = <String, dynamic>{
        ..._days(previous.dates, up: 1, down: 2),
        ..._days(range.dates, up: 3, down: 4),
      };
      final appDays = <String, dynamic>{
        ..._days(previous.dates, up: 5, down: 6),
        ..._days(range.dates, up: 7, down: 8),
      };
      final ledger = _ledger(
        now: now,
        globalDays: globalDays,
        appDays: appDays,
        appName: 'Private display name',
      );

      final csv = TrafficUsageExport.csv(
        ledger,
        range,
        now,
        selectedApp: ledger.apps.single,
      );

      expect(csv, contains('Selected application'));
      expect(
        csv,
        contains(
          'Selected application,exact,49,56,105,49,56,105,35,42,77,14,14,28,7',
        ),
      );
      expect(csv, isNot(contains('Private display name')));
    });

    test('today CSV preserves app usage when comparison is unavailable', () {
      final today = DateTime(2025, 1, 20, 12);
      final selected = TrafficRange(TrafficPeriod.today, today);
      final ledger = _ledger(
        now: today,
        appDays: _days([today], up: 7, down: 9),
      );
      final csv = TrafficUsageExport.csv(
        ledger,
        selected,
        today,
        selectedApp: ledger.apps.single,
      );

      final row = csv.trim().split('\n').last.split(',');
      expect(row.take(5).toList(), [
        'Selected application',
        'unavailable',
        '7',
        '9',
        '16',
      ]);
      expect(row.length, 15);
      expect(row.skip(5).take(9), everyElement(isEmpty));
      expect(row.last, '0');
    });

    test(
      'today uses only paired completed hours and exposes partial coverage',
      () {
        final today = DateTime(2025, 1, 20, 12);
        final yesterday = DateTime(2025, 1, 19);
        final currentHours = <String, dynamic>{
          for (var hour = 0; hour < 12; hour++)
            '${trafficDayKey(today)}T${hour.toString().padLeft(2, '0')}':
                _bucket(today, up: 10, down: 20),
        };
        final previousHours = <String, dynamic>{
          for (var hour = 0; hour < 12; hour++)
            '${trafficDayKey(yesterday)}T${hour.toString().padLeft(2, '0')}':
                _bucket(yesterday, up: 5, down: 10),
        };
        previousHours['${trafficDayKey(yesterday)}T04'] = _bucket(
          yesterday,
          up: 5,
          down: 10,
          partial: true,
        );
        previousHours.remove('${trafficDayKey(yesterday)}T05');
        final ledger = _ledger(
          now: today,
          globalHours: {...currentHours, ...previousHours},
        );

        final result = TrafficUsageAnalysis.compare(
          ledger,
          TrafficRange(TrafficPeriod.today, today),
          now: today,
        );
        expect(result.status, TrafficComparisonStatus.partial);
        expect(result.pairedBuckets, 11);
        expect(result.current, const TrafficBytes(110, 220));
        expect(result.previous, const TrafficBytes(55, 110));
      },
    );

    test(
      'today marks DST windows with different elapsed durations incomparable',
      () {
        final day = DateTime(2025, 3, 10, 4);
        final priorDay = DateTime(2025, 3, 9);
        final hours = <String, dynamic>{
          for (final date in [day, priorDay])
            for (var hour = 0; hour < 4; hour++)
              '${trafficDayKey(date)}T${hour.toString().padLeft(2, '0')}':
                  _bucket(date, up: 1, down: 1),
        };
        final ledger = _ledger(now: day, globalHours: hours);
        final result = TrafficUsageAnalysis.compare(
          ledger,
          TrafficRange(TrafficPeriod.today, day),
          now: day,
        );
        final currentElapsed = DateTime(
          day.year,
          day.month,
          day.day,
          day.hour,
        ).difference(DateTime(day.year, day.month, day.day));
        final previousElapsed = DateTime(
          priorDay.year,
          priorDay.month,
          priorDay.day,
          day.hour,
        ).difference(priorDay);
        expect(
          result.status == TrafficComparisonStatus.incomparable,
          currentElapsed != previousElapsed,
        );
      },
    );

    test('selected completed day compares paired global and app buckets', () {
      final selectedDay = DateTime(2025, 1, 12);
      final previousDay = DateTime(2025, 1, 11);
      final dayBuckets = {
        trafficDayKey(selectedDay): _bucket(selectedDay, up: 20, down: 30),
        trafficDayKey(previousDay): _bucket(previousDay, up: 10, down: 15),
      };
      final ledger = _ledger(
        now: now,
        globalDays: dayBuckets,
        appDays: dayBuckets,
      );
      final selected = TrafficRange(TrafficPeriod.today, selectedDay);

      final global = TrafficUsageAnalysis.compare(ledger, selected, now: now);
      final app = TrafficUsageAnalysis.compare(
        ledger,
        selected,
        app: ledger.apps.single,
        now: now,
      );
      expect(global.status, TrafficComparisonStatus.exact);
      expect(global.current, const TrafficBytes(20, 30));
      expect(global.previous, const TrafficBytes(10, 15));
      expect(app.status, TrafficComparisonStatus.exact);
      expect(app.current, const TrafficBytes(20, 30));
      expect(app.previous, const TrafficBytes(10, 15));

      final future = TrafficUsageAnalysis.compare(
        ledger,
        TrafficRange(TrafficPeriod.today, DateTime(2025, 1, 21)),
        now: now,
      );
      expect(future.status, TrafficComparisonStatus.unavailable);
    });

    test('unknown identity stays a separate unrecognized traffic delta', () {
      final previous = range.shift(-1);
      final unknownDays = {
        ..._days(previous.dates, up: 12, down: 8),
        ..._days(range.dates, up: 20, down: 15),
      };
      final ledger = _ledger(
        now: now,
        globalDays: unknownDays,
        unknownDays: unknownDays,
      );
      final unknown = TrafficUsageAnalysis.compareApps(
        ledger,
        range,
        now: now,
      ).singleWhere((delta) => delta.isUnrecognized);
      expect(unknown.change, TrafficAppChangeKind.unrecognized);
      expect(unknown.status, TrafficComparisonStatus.exact);
      expect(unknown.current, const TrafficBytes(140, 105));
      expect(unknown.previous, const TrafficBytes(84, 56));
      expect(unknown.totalDelta, 105);
    });
  });

  group('TrafficBudgetForecast', () {
    test(
      'uses full historical days, not the current partial day, for average',
      () {
        final now = DateTime(2025, 1, 10, 12);
        final days = <String, dynamic>{
          for (var day = 1; day <= 9; day++)
            trafficDayKey(DateTime(2025, 1, day)): _bucket(
              DateTime(2025, 1, day),
              up: 100,
              down: 0,
            ),
          trafficDayKey(now): _bucket(now, up: 1000, down: 0),
        };
        final ledger = _ledger(now: now, globalDays: days);
        final forecast = TrafficBudgetForecast.evaluate(
          ledger,
          const TrafficReminderSettings(
            enabled: true,
            limitBytes: 5000,
            startDay: 1,
          ),
          now,
        );
        expect(forecast, isNotNull);
        expect(forecast!.usedBytes, 1900);
        expect(forecast.averageBytesPerDay, 100);
        expect(forecast.remainingBytes, 3100);
        expect(forecast.elapsedFullDays, 9);
      },
    );

    test('does not forecast with partial history or too few complete days', () {
      final now = DateTime(2025, 1, 3, 12);
      final days = {
        for (var day = 1; day <= 3; day++)
          trafficDayKey(DateTime(2025, 1, day)): _bucket(
            DateTime(2025, 1, day),
            up: 100,
          ),
      };
      final settings = const TrafficReminderSettings(
        enabled: true,
        limitBytes: 5000,
        startDay: 1,
      );
      expect(
        TrafficBudgetForecast.evaluate(
          _ledger(now: now, globalDays: days),
          settings,
          now,
        ),
        isNull,
      );

      final moreDays = {
        ...days,
        for (var day = 4; day <= 8; day++)
          trafficDayKey(DateTime(2025, 1, day)): _bucket(
            DateTime(2025, 1, day),
            up: 100,
          ),
      };
      expect(
        TrafficBudgetForecast.evaluate(
          _ledger(now: now, globalDays: moreDays, globalPartial: true),
          settings,
          now,
        ),
        isNull,
      );
    });
  });

  group('TrafficUsageExport', () {
    test('text explains partial and lifetime unassigned scope', () {
      final now = DateTime.now();
      final ledger = _ledger(
        now: now,
        globalDays: {trafficDayKey(now): _bucket(now, up: 12, down: 34)},
        globalPartial: true,
        unassigned: 99,
      );
      final report = TrafficUsageExport.text(
        ledger,
        TrafficRange(TrafficPeriod.today, now),
        now,
      );
      expect(report, contains('Current data: partial'));
      expect(report, contains('Unassigned (ledger total): 99 bytes'));
      expect(report, isNot(contains('complete or unavailable')));
    });

    test(
      'text keeps selected range totals separate from comparison window',
      () {
        final today = DateTime(2025, 1, 20, 12);
        final yesterday = DateTime(2025, 1, 19);
        final hours = <String, dynamic>{
          for (var hour = 0; hour < 12; hour++)
            '${trafficDayKey(today)}T${hour.toString().padLeft(2, '0')}':
                _bucket(today, up: 10, down: 20),
          for (var hour = 0; hour < 12; hour++)
            '${trafficDayKey(yesterday)}T${hour.toString().padLeft(2, '0')}':
                _bucket(yesterday, up: 5, down: 10),
        };
        final ledger = _ledger(
          now: today,
          globalDays: {
            trafficDayKey(today): _bucket(
              today,
              up: 100,
              down: 200,
              partial: true,
            ),
          },
          globalHours: hours,
        );

        final report = TrafficUsageExport.text(
          ledger,
          TrafficRange(TrafficPeriod.today, today),
          today,
        );

        expect(report, contains('Selected range total: 300 bytes'));
        expect(report, contains('Comparison current window: 360 bytes'));
        expect(report, contains('Previous total: 180 bytes'));
        expect(report, contains('Change total: 180 bytes'));
      },
    );

    test('CSV is anonymous by default and protects explicit display labels', () {
      final now = DateTime(2025, 1, 20, 12);
      final range = TrafficRange(TrafficPeriod.week, DateTime(2025, 1, 6));
      final allDays = {
        ..._days(range.shift(-1).dates, up: 1, down: 2),
        ..._days(range.dates, up: 3, down: 4),
      };
      const privateLabel =
          '=1+1, com.example.private, C:\\Users\\Alice\\app.exe, 203.0.113.4, 2001:db8::1';
      final ledger = _ledger(
        now: now,
        globalDays: allDays,
        appDays: allDays,
        appName: privateLabel,
      );

      final anonymous = TrafficUsageExport.csv(ledger, range, now);
      expect(anonymous, contains('Application 1'));
      expect(anonymous, isNot(contains('app-stable-key')));
      expect(anonymous, isNot(contains('com.example.private')));

      final named = TrafficUsageExport.csv(
        ledger,
        range,
        now,
        includeDisplayNames: true,
      );
      expect(named, contains("'=1+1"));
      expect(named, contains('[REDACTED PACKAGE]'));
      expect(named, contains('[REDACTED PATH]'));
      expect(named, contains('[REDACTED ADDRESS]'));
      expect(named, isNot(contains('C:\\Users\\Alice')));
      expect(named, isNot(contains('203.0.113.4')));
      expect(named, isNot(contains('2001:db8::1')));
    });
  });
}
