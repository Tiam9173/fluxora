import 'package:fluxora/common/localized_format.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

enum TrafficPeriod { session, today, week, month, all }

/// Byte totals remain integers; only the formatted value uses division.
@immutable
class TrafficBytes {
  final int up;
  final int down;
  const TrafficBytes([this.up = 0, this.down = 0]);
  int get total => up + down;
  TrafficBytes operator +(TrafficBytes other) =>
      TrafficBytes(up + other.up, down + other.down);
  factory TrafficBytes.fromJson(Map<String, dynamic> json) {
    final up = json['up'];
    final down = json['down'];
    if (up is! int || down is! int || up < 0 || down < 0) {
      throw const FormatException('Invalid traffic byte counters');
    }
    return TrafficBytes(up, down);
  }
  @override
  bool operator ==(Object other) =>
      other is TrafficBytes && up == other.up && down == other.down;
  @override
  int get hashCode => Object.hash(up, down);
}

final trafficSessionCounter = ValueNotifier<TrafficBytes?>(null);

String formatTrafficBytes(int bytes) {
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB', 'EiB'];
  var index = 0;
  var divisor = 1;
  while (bytes >= divisor * 1024 && index < units.length - 1) {
    divisor *= 1024;
    index++;
  }
  return index == 0
      ? '${localizedDecimal(bytes)} B'
      : '${localizedDecimal(bytes / divisor, decimals: 2)} ${units[index]}';
}

Map<String, dynamic> _map(dynamic value) =>
    Map<String, dynamic>.from(value as Map);
DateTime _date(dynamic value) => DateTime.parse(value as String);
String trafficDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class TrafficBucket {
  final TrafficBytes bytes;
  final DateTime first;
  final DateTime last;
  final bool partial;
  TrafficBucket.fromJson(Map<String, dynamic> json)
    : bytes = TrafficBytes.fromJson(json),
      first = _date(json['first']),
      last = _date(json['last']),
      partial = json['partial'] == true;
}

class TrafficHistory {
  final TrafficBytes total;
  final TrafficBytes unassigned;
  final Map<String, TrafficBucket> days;
  final Map<String, TrafficBucket> hours;
  final Map<String, TrafficBucket> months;
  final bool partial;
  TrafficHistory.fromJson(Map<String, dynamic> json)
    : total = TrafficBytes.fromJson(_map(json['total'])),
      unassigned = TrafficBytes.fromJson(_map(json['unassigned'])),
      days = _buckets(json['days']),
      hours = _buckets(json['hours']),
      months = _buckets(json['months']),
      partial = json['partial'] == true;
  static Map<String, TrafficBucket> _buckets(dynamic data) => data == null
      ? {}
      : _map(data).map(
          (key, value) => MapEntry(key, TrafficBucket.fromJson(_map(value))),
        );
}

class TrafficApp {
  final String key;
  final String name;
  final String status;
  final DateTime since;
  final TrafficHistory history;
  final TrafficBytes session;
  TrafficApp.fromJson(Map<String, dynamic> json)
    : key = json['key'] as String,
      name = json['name'] as String,
      status = json['status'] as String,
      since = _date(json['since']),
      history = TrafficHistory.fromJson(_map(json['history'])),
      session = TrafficBytes.fromJson(_map(json['session']));
}

class TrafficPoint {
  final String label;
  final TrafficBytes? bytes;
  final bool partial;
  const TrafficPoint(this.label, this.bytes, {this.partial = false});
}

class TrafficReport {
  final TrafficBytes? bytes;
  final List<TrafficPoint> points;
  final bool partial;
  final TrafficBytes unassigned;
  const TrafficReport(this.bytes, this.points, this.partial, this.unassigned);
}

/// Calendar arithmetic intentionally uses DateTime constructors (not 24h adds).
class TrafficRange {
  final TrafficPeriod period;
  final DateTime anchor;
  const TrafficRange(this.period, this.anchor);
  DateTime get start => switch (period) {
    TrafficPeriod.week => DateTime(
      anchor.year,
      anchor.month,
      anchor.day - anchor.weekday + 1,
    ),
    TrafficPeriod.month => DateTime(anchor.year, anchor.month),
    _ => DateTime(anchor.year, anchor.month, anchor.day),
  };
  DateTime get end => switch (period) {
    TrafficPeriod.week => DateTime(start.year, start.month, start.day + 7),
    TrafficPeriod.month => DateTime(start.year, start.month + 1),
    _ => DateTime(start.year, start.month, start.day + 1),
  };
  TrafficRange shift(int delta) => TrafficRange(period, switch (period) {
    TrafficPeriod.month => DateTime(start.year, start.month + delta),
    TrafficPeriod.week => DateTime(
      start.year,
      start.month,
      start.day + delta * 7,
    ),
    _ => DateTime(start.year, start.month, start.day + delta),
  });
  List<DateTime> get dates {
    final values = <DateTime>[];
    final boundary = end;
    for (
      var d = start;
      d.isBefore(boundary);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      values.add(d);
    }
    return values;
  }
}

class TrafficLedger {
  final bool enabled;
  final DateTime since;
  final DateTime updated;
  final DateTime sessionSince;
  final DateTime appsSince;
  final TrafficBytes session;
  final TrafficHistory history;
  final List<TrafficPoint> sessionPoints;
  final List<TrafficApp> apps;
  final bool appsEnabled;
  final bool appsPartial;
  final String? warning;
  final String? retainedFrom;
  TrafficLedger.fromJson(Map<String, dynamic> json)
    : enabled = json['enabled'] == true,
      since = _date(json['since']),
      updated = _date(json['updated']),
      sessionSince = _date(json['sessionSince']),
      appsSince = _date(json['appsSince']),
      session = TrafficBytes.fromJson(_map(json['session'])),
      history = TrafficHistory.fromJson(_map(json['global'])),
      apps = _map(
        json['apps'],
      ).values.map((a) => TrafficApp.fromJson(_map(a))).toList(growable: false),
      appsEnabled = json['appsEnabled'] == true,
      appsPartial = json['appsPartial'] == true,
      warning = json['warning'] as String?,
      retainedFrom = json['retainedFrom'] as String?,
      sessionPoints = (json['sessionPoints'] as List? ?? [])
          .map((p) {
            final date = _date(p['at']).toLocal();
            return TrafficPoint(
              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}',
              TrafficBytes.fromJson(_map(p)),
            );
          })
          .toList(growable: false) {
    if (json['version'] != 1) {
      throw const FormatException('Unsupported statistics version');
    }
  }

  TrafficReport report(
    TrafficRange range, {
    TrafficApp? app,
    bool includeTrend = true,
  }) => _report(
    range,
    app: app,
    includeTrend: includeTrend,
    dates:
        range.period == TrafficPeriod.session ||
            range.period == TrafficPeriod.all
        ? const []
        : range.dates,
    now: DateTime.now(),
  );

  /// Ranking shares one calendar expansion across all apps; it needs no trend.
  List<({TrafficApp app, TrafficReport report})> appReports(
    TrafficRange range,
  ) {
    final dates =
        range.period == TrafficPeriod.session ||
            range.period == TrafficPeriod.all
        ? <DateTime>[]
        : range.dates;
    final now = DateTime.now();
    return [
      for (final app in apps)
        (
          app: app,
          report: _report(
            range,
            app: app,
            includeTrend: false,
            dates: dates,
            now: now,
          ),
        ),
    ];
  }

  TrafficReport _report(
    TrafficRange range, {
    TrafficApp? app,
    required bool includeTrend,
    required List<DateTime> dates,
    required DateTime now,
  }) {
    final h = app?.history ?? history;
    final from = app?.since ?? since;
    if (range.period == TrafficPeriod.session) {
      return TrafficReport(
        app?.session ?? session,
        app == null && includeTrend ? sessionPoints : const [],
        app != null ? appsPartial : history.partial,
        const TrafficBytes(),
      );
    }
    if (range.period == TrafficPeriod.all) {
      final keys = includeTrend ? (h.months.keys.toList()..sort()) : <String>[];
      final points = keys
          .skip(math.max(0, keys.length - 12))
          .map(
            (key) => TrafficPoint(
              key,
              h.months[key]!.bytes,
              partial: h.months[key]!.partial,
            ),
          )
          .toList();
      return TrafficReport(
        h.days.isEmpty && h.total.total == 0 ? null : h.total,
        points,
        h.partial || (app != null && appsPartial),
        h.unassigned,
      );
    }
    TrafficBytes? sum;
    var partial =
        h.partial ||
        from.toLocal().isAfter(range.start) ||
        (app != null && appsPartial);
    for (final day in dates) {
      final b = h.days[trafficDayKey(day)];
      if (b != null) {
        sum = (sum ?? const TrafficBytes()) + b.bytes;
        partial |= b.partial;
      } else if (!day.isAfter(now)) {
        partial = true;
      }
    }
    final points = !includeTrend
        ? <TrafficPoint>[]
        : range.period == TrafficPeriod.today && app == null
        ? List.generate(24, (hour) {
            final key =
                '${trafficDayKey(range.start)}T${hour.toString().padLeft(2, '0')}';
            final b = h.hours[key];
            return TrafficPoint(
              '${hour.toString().padLeft(2, '0')}:00',
              b?.bytes,
              partial: b?.partial ?? false,
            );
          })
        : dates.map((d) {
            final b = h.days[trafficDayKey(d)];
            return TrafficPoint(
              trafficDayKey(d),
              b?.bytes,
              partial: b?.partial ?? false,
            );
          }).toList();
    return TrafficReport(sum, points, partial, h.unassigned);
  }

  bool hasPeriod(TrafficRange range) => history.days.keys.any(
    (key) =>
        key.compareTo(trafficDayKey(range.start)) >= 0 &&
        key.compareTo(trafficDayKey(range.end)) < 0,
  );
  TrafficRange? adjacent(
    TrafficRange range,
    int direction, {
    bool includeApps = false,
  }) {
    // App history is independently clearable and may outlive global history.
    final keys = {
      ...history.days.keys,
      if (includeApps) ...apps.expand((app) => app.history.days.keys),
    }.toList()..sort();
    if (keys.isEmpty) return null;
    var next = range.shift(direction);
    final today = trafficDayKey(DateTime.now());
    for (var i = 0; i < 420; i++) {
      if (trafficDayKey(next.start).compareTo(today) > 0 ||
          trafficDayKey(next.end).compareTo(keys.first) < 0) {
        return null;
      }
      if (keys.any(
        (key) =>
            key.compareTo(trafficDayKey(next.start)) >= 0 &&
            key.compareTo(trafficDayKey(next.end)) < 0,
      )) {
        return next;
      }
      next = next.shift(direction);
    }
    return null;
  }
}
