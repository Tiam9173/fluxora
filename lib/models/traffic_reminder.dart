import 'dart:math' as math;
import 'traffic_insights.dart';

/// Local UI preferences only. This does not change Core's calendar buckets.
class TrafficReminderSettings {
  final bool enabled;
  final int? limitBytes;
  final int startDay;
  final bool nearLimit, atLimit;
  const TrafficReminderSettings({
    this.enabled = false,
    this.limitBytes,
    this.startDay = 1,
    this.nearLimit = true,
    this.atLimit = true,
  });

  factory TrafficReminderSettings.fromJson(Map<String, dynamic> json) {
    final limit = json['limitBytes'];
    final day = json['startDay'];
    if ((limit != null && (limit is! int || limit <= 0)) ||
        day is! int ||
        day < 1 ||
        day > 31) {
      throw const FormatException('Invalid reminder settings');
    }
    return TrafficReminderSettings(
      enabled: json['enabled'] == true,
      limitBytes: limit as int?,
      startDay: day,
      nearLimit: json['nearLimit'] != false,
      atLimit: json['atLimit'] != false,
    );
  }
  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'limitBytes': limitBytes,
    'startDay': startDay,
    'nearLimit': nearLimit,
    'atLimit': atLimit,
  };
  bool get valid =>
      startDay >= 1 &&
      startDay <= 31 &&
      (limitBytes == null || limitBytes! > 0) &&
      (!enabled || (limitBytes != null && (nearLimit || atLimit)));
}

/// Decimal GiB is converted with integer arithmetic, never binary rounding.
int? parseTrafficLimitGiB(String input) {
  if (!RegExp(r'^\d+(\.\d{1,9})?$').hasMatch(input.trim())) return null;
  final parts = input.trim().split('.');
  final fraction = parts.length == 2 ? parts[1] : '';
  final numerator =
      BigInt.parse('${parts.first}$fraction') * BigInt.from(1073741824);
  final bytes = numerator ~/ BigInt.from(10).pow(fraction.length);
  if (bytes <= BigInt.zero || bytes > BigInt.from(0x7fffffffffffffff)) {
    return null;
  }
  return bytes.toInt();
}

class TrafficReminderCycle {
  final DateTime start, end;
  const TrafficReminderCycle(this.start, this.end);
  factory TrafficReminderCycle.at(DateTime now, int day) {
    assert(day >= 1 && day <= 31);
    final local = now.toLocal();
    DateTime boundary(int year, int month) {
      final last = DateTime(year, month + 1, 0);
      return DateTime(last.year, last.month, math.min(day, last.day));
    }

    final current = boundary(local.year, local.month);
    return local.isBefore(current)
        ? TrafficReminderCycle(boundary(local.year, local.month - 1), current)
        : TrafficReminderCycle(current, boundary(local.year, local.month + 1));
  }
  String get key => '${trafficDayKey(start)}/${trafficDayKey(end)}';
}

class TrafficReminderUsage {
  final TrafficReminderCycle cycle;
  final TrafficBytes? bytes;
  final bool complete;
  final DateTime? firstRecorded, lastRecorded;
  const TrafficReminderUsage(
    this.cycle,
    this.bytes,
    this.complete,
    this.firstRecorded,
    this.lastRecorded,
  );

  factory TrafficReminderUsage.evaluate(
    TrafficLedger ledger,
    TrafficReminderSettings settings,
    DateTime now, {
    bool healthy = true,
  }) {
    final cycle = TrafficReminderCycle.at(now, settings.startDay);
    final local = now.toLocal();
    final today = DateTime(local.year, local.month, local.day);
    var complete =
        healthy &&
        ledger.enabled &&
        ledger.warning == null &&
        !ledger.history.partial &&
        ledger.history.unassigned.total == 0 &&
        !ledger.since.toLocal().isAfter(cycle.start) &&
        !now.isBefore(ledger.updated) &&
        now.difference(ledger.updated) <= const Duration(seconds: 30) &&
        (ledger.retainedFrom == null ||
            ledger.retainedFrom!.isEmpty ||
            ledger.retainedFrom!.compareTo(trafficDayKey(cycle.start)) <= 0);
    TrafficBytes? sum;
    DateTime? first, last;
    for (
      var d = cycle.start;
      !d.isAfter(today);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final bucket = ledger.history.days[trafficDayKey(d)];
      if (bucket == null) {
        complete = false;
        continue;
      }
      sum = (sum ?? const TrafficBytes()) + bucket.bytes;
      first ??= d;
      last = d;
      complete = complete && !bucket.partial;
    }
    return TrafficReminderUsage(cycle, sum, complete, first, last);
  }

  List<int> reached(TrafficReminderSettings settings) {
    if (!settings.enabled || !settings.valid || !complete || bytes == null) {
      return [];
    }
    final limit = settings.limitBytes!;
    return [
      for (final threshold in [
        if (settings.nearLimit) 80,
        if (settings.atLimit) 100,
      ])
        if (bytes!.total >=
            limit ~/ 100 * threshold + ((limit % 100 * threshold + 99) ~/ 100))
          threshold,
    ];
  }
}
