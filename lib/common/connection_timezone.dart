import 'package:fluxora/models/models.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;

bool _zonesLoaded = false;

/// Loads the IANA database before a connection details panel needs it.
///
/// The database is intentionally initialized lazily, but doing the one-time
/// synchronous load while an IP probe is already being processed keeps the
/// first details open from paying that cost on its animation frame.
void ensureConnectionTimeZones() {
  if (_zonesLoaded) return;
  data.initializeTimeZones();
  _zonesLoaded = true;
}

/// Use the service's explicit IANA zone, never a country-to-city guess.
({Duration offset, bool estimated})? connectionExitTimezone(
  IpInfo? info,
  DateTime instant,
) {
  if (info == null) return null;
  final id = info.timezone;
  if (id != null && (id.contains('/') || id == 'UTC' || id == 'Etc/UTC')) {
    ensureConnectionTimeZones();
    try {
      return (
        offset: tz.TZDateTime.from(instant, tz.getLocation(id)).timeZoneOffset,
        estimated: false,
      );
    } on tz.LocationNotFoundException {
      // Some providers return only an offset or an unknown abbreviation.
    }
  }
  final minutes = info.utcOffsetMinutes;
  if (minutes == null || minutes.abs() > 14 * 60) return null;
  return (offset: Duration(minutes: minutes), estimated: true);
}

String connectionUtcOffset(Duration offset) {
  final minutes = offset.inMinutes.abs();
  return 'UTC${offset.isNegative ? '-' : '+'}${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
}

/// One timestamp on the sample lets the UI suppress a disconnected stream.
String connectionRate(int? bytes) {
  if (bytes == null || bytes < 0) return '—';
  const units = ['B/s', 'KB/s', 'MB/s', 'GB/s', 'TB/s'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0
      ? 0
      : value >= 100
      ? 0
      : value >= 10
      ? 1
      : 2)} ${units[unit]}';
}
