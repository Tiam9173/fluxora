import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_reminder.dart';

enum TrafficComparisonStatus { exact, partial, unavailable, incomparable }

enum TrafficAppChangeKind {
  increased,
  decreased,
  unchanged,
  newlyObserved,
  unrecognized,
  unavailable,
}

class TrafficPeriodComparison {
  const TrafficPeriodComparison({
    required this.status,
    required this.current,
    required this.previous,
    required this.pairedBuckets,
  });

  final TrafficComparisonStatus status;
  final TrafficBytes? current;
  final TrafficBytes? previous;
  final int pairedBuckets;

  int? get totalDelta => current == null || previous == null
      ? null
      : current!.total - previous!.total;

  int? get uploadDelta =>
      current == null || previous == null ? null : current!.up - previous!.up;

  int? get downloadDelta => current == null || previous == null
      ? null
      : current!.down - previous!.down;

  /// A percentage is meaningful only when both windows have full coverage and
  /// the previous value is nonzero.
  double? get totalPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.total == 0) {
      return null;
    }
    return (current!.total - previous!.total) / previous!.total;
  }

  double? get uploadPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.up == 0) {
      return null;
    }
    return (current!.up - previous!.up) / previous!.up;
  }

  double? get downloadPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.down == 0) {
      return null;
    }
    return (current!.down - previous!.down) / previous!.down;
  }
}

class TrafficAppDelta {
  const TrafficAppDelta({
    required this.key,
    required this.status,
    required this.current,
    required this.previous,
    required this.pairedBuckets,
    required this.change,
    this.newlyObserved = false,
    this.isUnrecognized = false,
  });

  /// Used only in memory to match the same Core-provided identity.
  final String key;
  final TrafficComparisonStatus status;
  final TrafficBytes? current;
  final TrafficBytes? previous;
  final int pairedBuckets;
  final TrafficAppChangeKind change;
  final bool newlyObserved;
  final bool isUnrecognized;

  int? get totalDelta => current == null || previous == null
      ? null
      : current!.total - previous!.total;

  double? get uploadPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.up == 0) {
      return null;
    }
    return (current!.up - previous!.up) / previous!.up;
  }

  double? get downloadPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.down == 0) {
      return null;
    }
    return (current!.down - previous!.down) / previous!.down;
  }

  double? get totalPercentChange {
    if (status != TrafficComparisonStatus.exact ||
        current == null ||
        previous == null ||
        previous!.total == 0) {
      return null;
    }
    return (current!.total - previous!.total) / previous!.total;
  }
}

class TrafficBudgetForecast {
  const TrafficBudgetForecast({
    required this.usedBytes,
    required this.limitBytes,
    required this.remainingBytes,
    required this.averageBytesPerDay,
    required this.estimatedAt,
    required this.elapsedFullDays,
  });

  final int usedBytes;
  final int limitBytes;
  final int remainingBytes;
  final double averageBytesPerDay;
  final DateTime estimatedAt;
  final int elapsedFullDays;

  static TrafficBudgetForecast? evaluate(
    TrafficLedger ledger,
    TrafficReminderSettings settings,
    DateTime now,
  ) {
    final limit = settings.limitBytes;
    if (!settings.valid || !settings.enabled || limit == null) return null;
    final usage = TrafficReminderUsage.evaluate(ledger, settings, now);
    if (!usage.complete || usage.bytes == null) return null;

    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    var fullDayBytes = 0;
    var fullDays = 0;
    for (
      var day = usage.cycle.start;
      day.isBefore(today);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final bucket = ledger.history.days[trafficDayKey(day)];
      if (bucket == null || bucket.partial) return null;
      fullDays++;
      fullDayBytes += bucket.bytes.total;
    }
    if (fullDays < 3) return null;

    final used = usage.bytes!.total;
    // The current day is included in used bytes, but is not a complete day and
    // must not dilute the historical full-day average.
    final average = fullDayBytes / fullDays;
    if (average <= 0) return null;
    final remaining = (limit - used).clamp(0, limit);
    final eta = remaining == 0
        ? localNow
        : localNow.add(
            Duration(microseconds: (remaining / average * 86400000000).round()),
          );
    return TrafficBudgetForecast(
      usedBytes: used,
      limitBytes: limit,
      remainingBytes: remaining,
      averageBytesPerDay: average,
      estimatedAt: eta,
      elapsedFullDays: fullDays,
    );
  }
}

/// Deterministic analysis over the existing ledger. It never treats a missing
/// bucket as zero and never reconciles the independent global and app ledgers.
class TrafficUsageAnalysis {
  const TrafficUsageAnalysis._();

  static TrafficPeriodComparison compare(
    TrafficLedger ledger,
    TrafficRange range, {
    TrafficApp? app,
    required DateTime now,
  }) {
    if (range.period == TrafficPeriod.session ||
        range.period == TrafficPeriod.all) {
      return const TrafficPeriodComparison(
        status: TrafficComparisonStatus.unavailable,
        current: null,
        previous: null,
        pairedBuckets: 0,
      );
    }
    if (range.period == TrafficPeriod.today) {
      final localNow = now.toLocal();
      final today = DateTime(localNow.year, localNow.month, localNow.day);
      final selectedDay = range.start;
      if (selectedDay.isAfter(today)) return _unavailable();
      if (selectedDay.isBefore(today)) {
        final previousDay = DateTime(
          selectedDay.year,
          selectedDay.month,
          selectedDay.day - 1,
        );
        return _compareDays(
          app?.history ?? ledger.history,
          [selectedDay],
          [previousDay],
          partialData: app != null && ledger.appsPartial,
        );
      }
      if (app != null) return _unavailable();
      return _compareTodayHours(ledger, now);
    }

    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final currentEnd = range.end;
    final completePeriod = !currentEnd.isAfter(today);
    final currentDates = range.dates;
    final previousRange = range.shift(-1);
    final previousDates = previousRange.dates;

    if (completePeriod) {
      if (currentDates.length != previousDates.length) {
        return const TrafficPeriodComparison(
          status: TrafficComparisonStatus.incomparable,
          current: null,
          previous: null,
          pairedBuckets: 0,
        );
      }
      return _compareDays(
        app?.history ?? ledger.history,
        currentDates,
        previousDates,
        partialData: (app != null && ledger.appsPartial),
      );
    }

    // Compare only complete current-period days, aligned by day index. The
    // in-progress local day has no full daily bucket and is never extrapolated.
    final completedDays = currentDates
        .where((day) => day.isBefore(today))
        .length;
    if (completedDays == 0) return _unavailable();
    if (completedDays > previousDates.length) {
      return const TrafficPeriodComparison(
        status: TrafficComparisonStatus.incomparable,
        current: null,
        previous: null,
        pairedBuckets: 0,
      );
    }
    return _compareDays(
      app?.history ?? ledger.history,
      currentDates.take(completedDays).toList(growable: false),
      previousDates.take(completedDays).toList(growable: false),
      partialData: (app != null && ledger.appsPartial),
    );
  }

  static List<TrafficAppDelta> compareApps(
    TrafficLedger ledger,
    TrafficRange range, {
    required DateTime now,
  }) {
    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final currentPeriodEnd = range.end;
    final previousPeriodEnd = range.shift(-1).end;
    final observedDates =
        range.period == TrafficPeriod.session ||
            range.period == TrafficPeriod.all
        ? const <DateTime>[]
        : range.dates;
    List<DateTime>? currentDates;
    List<DateTime>? previousDates;
    var incomparable = false;

    if (range.period == TrafficPeriod.today) {
      if (range.start.isBefore(today)) {
        currentDates = [range.start];
        previousDates = [range.shift(-1).start];
      }
    } else if (range.period == TrafficPeriod.week ||
        range.period == TrafficPeriod.month) {
      final completePeriod = !currentPeriodEnd.isAfter(today);
      final priorDates = range.shift(-1).dates;
      if (completePeriod) {
        if (observedDates.length != priorDates.length) {
          incomparable = true;
        } else {
          currentDates = observedDates;
          previousDates = priorDates;
        }
      } else {
        final completedDays = observedDates
            .where((day) => day.isBefore(today))
            .length;
        if (completedDays == 0) {
          currentDates = null;
        } else if (completedDays > priorDates.length) {
          incomparable = true;
        } else {
          currentDates = observedDates
              .take(completedDays)
              .toList(growable: false);
          previousDates = priorDates
              .take(completedDays)
              .toList(growable: false);
        }
      }
    }

    return [
      for (final app in ledger.apps)
        () {
          final comparison = currentDates == null || previousDates == null
              ? _unavailable(
                  status: incomparable
                      ? TrafficComparisonStatus.incomparable
                      : TrafficComparisonStatus.unavailable,
                )
              : _compareDays(
                  app.history,
                  currentDates,
                  previousDates,
                  partialData: ledger.appsPartial,
                );
          if (app.key == 'unknown') {
            return TrafficAppDelta(
              key: app.key,
              status: comparison.status,
              current: comparison.current,
              previous: comparison.previous,
              pairedBuckets: comparison.pairedBuckets,
              change: TrafficAppChangeKind.unrecognized,
              isUnrecognized: true,
            );
          }
          final newlyObserved =
              range.period != TrafficPeriod.today &&
              !app.since.toLocal().isBefore(previousPeriodEnd) &&
              app.since.toLocal().isBefore(currentPeriodEnd);
          if (newlyObserved &&
              comparison.status == TrafficComparisonStatus.unavailable) {
            final observed = _sumObservedCurrentDays(
              app,
              range,
              dates: observedDates,
            );
            if (observed != null) {
              return TrafficAppDelta(
                key: app.key,
                status: TrafficComparisonStatus.partial,
                current: observed.bytes,
                previous: const TrafficBytes(),
                pairedBuckets: observed.buckets,
                change: TrafficAppChangeKind.newlyObserved,
                newlyObserved: true,
              );
            }
          }
          return TrafficAppDelta(
            key: app.key,
            status: comparison.status,
            current: comparison.current,
            previous: comparison.previous,
            pairedBuckets: comparison.pairedBuckets,
            change: comparison.totalDelta == null
                ? TrafficAppChangeKind.unavailable
                : comparison.totalDelta! > 0
                ? TrafficAppChangeKind.increased
                : comparison.totalDelta! < 0
                ? TrafficAppChangeKind.decreased
                : TrafficAppChangeKind.unchanged,
          );
        }(),
    ]..sort((a, b) {
      if (a.isUnrecognized != b.isUnrecognized) {
        return a.isUnrecognized ? 1 : -1;
      }
      final aDelta = a.totalDelta;
      final bDelta = b.totalDelta;
      if (aDelta == null) return bDelta == null ? 0 : 1;
      if (bDelta == null) return -1;
      return bDelta.compareTo(aDelta);
    });
  }

  static TrafficPeriodComparison _compareTodayHours(
    TrafficLedger ledger,
    DateTime now,
  ) {
    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final previousDay = DateTime(today.year, today.month, today.day - 1);
    final completedHours = localNow.hour;
    if (completedHours == 0) return _unavailable();
    // Wall-clock hour keys repeat or disappear at DST transitions. Compare
    // elapsed durations as well as bucket counts before calling them equal.
    final todayElapsed = DateTime(
      today.year,
      today.month,
      today.day,
      completedHours,
    ).difference(today);
    final previousElapsed = DateTime(
      previousDay.year,
      previousDay.month,
      previousDay.day,
      completedHours,
    ).difference(previousDay);
    if (todayElapsed != previousElapsed) {
      return const TrafficPeriodComparison(
        status: TrafficComparisonStatus.incomparable,
        current: null,
        previous: null,
        pairedBuckets: 0,
      );
    }
    final current = <TrafficBucket>[];
    final previous = <TrafficBucket>[];
    for (var hour = 0; hour < completedHours; hour++) {
      final suffix = 'T${hour.toString().padLeft(2, '0')}';
      final currentBucket =
          ledger.history.hours['${trafficDayKey(today)}$suffix'];
      final previousBucket =
          ledger.history.hours['${trafficDayKey(previousDay)}$suffix'];
      if (currentBucket != null && previousBucket != null) {
        current.add(currentBucket);
        previous.add(previousBucket);
      }
    }
    if (current.isEmpty) return _unavailable();
    final status =
        current.length == completedHours &&
            !ledger.history.partial &&
            !current.any((bucket) => bucket.partial) &&
            !previous.any((bucket) => bucket.partial)
        ? TrafficComparisonStatus.exact
        : TrafficComparisonStatus.partial;
    return TrafficPeriodComparison(
      status: status,
      current: _sum(current),
      previous: _sum(previous),
      pairedBuckets: current.length,
    );
  }

  static TrafficPeriodComparison _compareDays(
    TrafficHistory history,
    List<DateTime> currentDates,
    List<DateTime> previousDates, {
    required bool partialData,
  }) {
    final current = <TrafficBucket>[];
    final previous = <TrafficBucket>[];
    for (var i = 0; i < currentDates.length; i++) {
      final a = history.days[trafficDayKey(currentDates[i])];
      final b = history.days[trafficDayKey(previousDates[i])];
      if (a != null && b != null) {
        current.add(a);
        previous.add(b);
      }
    }
    if (current.isEmpty) return _unavailable();
    final exact =
        current.length == currentDates.length &&
        !partialData &&
        !history.partial &&
        !current.any((bucket) => bucket.partial) &&
        !previous.any((bucket) => bucket.partial);
    return TrafficPeriodComparison(
      status: exact
          ? TrafficComparisonStatus.exact
          : TrafficComparisonStatus.partial,
      current: _sum(current),
      previous: _sum(previous),
      pairedBuckets: current.length,
    );
  }

  static TrafficBytes _sum(Iterable<TrafficBucket> buckets) => buckets.fold(
    const TrafficBytes(),
    (total, bucket) => total + bucket.bytes,
  );

  static ({TrafficBytes bytes, int buckets})? _sumObservedCurrentDays(
    TrafficApp app,
    TrafficRange range, {
    List<DateTime>? dates,
  }) {
    final appSince = app.since.toLocal();
    final days = (dates ?? range.dates).where(
      (day) => !DateTime(
        day.year,
        day.month,
        day.day,
      ).isBefore(DateTime(appSince.year, appSince.month, appSince.day)),
    );
    final buckets = <TrafficBucket>[];
    for (final day in days) {
      final bucket = app.history.days[trafficDayKey(day)];
      if (bucket != null) buckets.add(bucket);
    }
    if (buckets.isEmpty) return null;
    return (bytes: _sum(buckets), buckets: buckets.length);
  }

  static TrafficPeriodComparison _unavailable({
    TrafficComparisonStatus status = TrafficComparisonStatus.unavailable,
  }) => TrafficPeriodComparison(
    status: status,
    current: null,
    previous: null,
    pairedBuckets: 0,
  );
}

class TrafficUsageExport {
  const TrafficUsageExport._();

  static String text(TrafficLedger ledger, TrafficRange range, DateTime now) {
    final current = ledger.report(range);
    final comparison = TrafficUsageAnalysis.compare(ledger, range, now: now);
    final lines = <String>[
      'Fluxora local network usage report',
      'Range: ${trafficDayKey(range.start)} to ${trafficDayKey(range.end)}',
      'Selected range total: ${current.bytes?.total ?? 'not recorded'} bytes',
      'Upload: ${current.bytes?.up ?? 'not recorded'} bytes',
      'Download: ${current.bytes?.down ?? 'not recorded'} bytes',
      'Unassigned (ledger total): ${current.unassigned.total} bytes',
      'Current data: ${current.bytes == null
          ? 'unavailable'
          : current.partial
          ? 'partial'
          : 'complete'}',
      'Comparison current window: ${comparison.current?.total ?? 'not comparable'} bytes',
      'Comparison current upload: ${comparison.current?.up ?? 'not comparable'} bytes',
      'Comparison current download: ${comparison.current?.down ?? 'not comparable'} bytes',
      'Previous total: ${comparison.previous?.total ?? 'not comparable'} bytes',
      'Previous upload: ${comparison.previous?.up ?? 'not comparable'} bytes',
      'Previous download: ${comparison.previous?.down ?? 'not comparable'} bytes',
      'Change total: ${comparison.totalDelta ?? 'not comparable'} bytes',
      'Change upload: ${comparison.uploadDelta ?? 'not comparable'} bytes',
      'Change download: ${comparison.downloadDelta ?? 'not comparable'} bytes',
      'Change status: ${comparison.status.name}',
      'Paired buckets: ${comparison.pairedBuckets}',
      'Application totals are an independent observation scope.',
    ];
    return '${lines.join('\n')}\n';
  }

  /// Names are excluded by default; app keys, package names, paths and network
  /// endpoints are never exported. The opt-in label is redacted and CSV-safe.
  static String csv(
    TrafficLedger ledger,
    TrafficRange range,
    DateTime now, {
    bool includeDisplayNames = false,
    TrafficApp? selectedApp,
  }) {
    final appDeltas = TrafficUsageAnalysis.compareApps(ledger, range, now: now);
    final deltas = selectedApp == null
        ? appDeltas
        : appDeltas.where((delta) => delta.key == selectedApp.key).toList();
    final apps = {for (final app in ledger.apps) app.key: app};
    final rows = <String>[
      'application,change_status,range_upload_bytes,range_download_bytes,range_total_bytes,comparison_current_upload_bytes,comparison_current_download_bytes,comparison_current_total_bytes,previous_upload_bytes,previous_download_bytes,previous_total_bytes,upload_delta_bytes,download_delta_bytes,delta_bytes,paired_buckets',
    ];
    for (var i = 0; i < deltas.length; i++) {
      final delta = deltas[i];
      final app = apps[delta.key]!;
      final current = ledger.report(range, app: app).bytes;
      final label = delta.isUnrecognized
          ? 'Unrecognized traffic'
          : app.key == selectedApp?.key
          ? 'Selected application'
          : includeDisplayNames
          ? _safeCsvField(_safeDisplayName(app.name))
          : 'Application ${i + 1}';
      rows.add(
        [
          label,
          delta.status.name,
          current?.up ?? '',
          current?.down ?? '',
          current?.total ?? '',
          delta.current?.up ?? '',
          delta.current?.down ?? '',
          delta.current?.total ?? '',
          delta.previous?.up ?? '',
          delta.previous?.down ?? '',
          delta.previous?.total ?? '',
          delta.current == null || delta.previous == null
              ? ''
              : delta.current!.up - delta.previous!.up,
          delta.current == null || delta.previous == null
              ? ''
              : delta.current!.down - delta.previous!.down,
          delta.totalDelta ?? '',
          delta.pairedBuckets,
        ].join(','),
      );
    }
    return '${rows.join('\n')}\n';
  }

  static String _safeCsvField(String value) {
    var safe = value.replaceAll(RegExp(r'[\r\n\x00-\x1f]'), ' ').trim();
    if (RegExp(r'^[=+\-@]').hasMatch(safe)) safe = "'$safe";
    return '"${safe.replaceAll('"', '""')}"';
  }

  static String _safeDisplayName(String value) {
    var safe = redactDiagnosticText(value);
    safe = safe.replaceAll(
      RegExp(r'\b[A-Za-z]:[\\/][^\r\n,;]+|\\\\[^\r\n,;]+'),
      '[REDACTED PATH]',
    );
    safe = safe.replaceAll(
      RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b'),
      '[REDACTED ADDRESS]',
    );
    safe = safe.replaceAll(
      RegExp(r'(?<![\w:])(?:[A-Fa-f0-9]{0,4}:){2,7}[A-Fa-f0-9]{0,4}(?![\w:])'),
      '[REDACTED ADDRESS]',
    );
    safe = safe.replaceAll(
      RegExp(r'\b[a-zA-Z][a-zA-Z0-9_]*(?:\.[a-zA-Z0-9_]+){2,}\b'),
      '[REDACTED PACKAGE]',
    );
    return safe;
  }
}
