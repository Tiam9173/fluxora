import 'package:intl/intl.dart';
import 'package:fluxora/common/app_localizations.dart';

extension DateTimeExtension on DateTime {
  bool get isBeforeNow {
    return isBefore(DateTime.now());
  }

  bool isBeforeSecure(DateTime? dateTime) {
    if (dateTime == null) {
      return false;
    }
    return true;
  }

  String get lastUpdateTimeDesc {
    final currentDateTime = DateTime.now();
    final difference = currentDateTime.difference(this);
    final days = difference.inDays;
    if (days >= 365) {
      final count = (days / 365).floor();
      return appLocalizations.relativeYearsAgo(count);
    }
    if (days >= 30) {
      final count = (days / 30).floor();
      return appLocalizations.relativeMonthsAgo(count);
    }
    if (days >= 1) {
      return appLocalizations.relativeDaysAgo(days);
    }
    final hours = difference.inHours;
    if (hours >= 1) {
      return appLocalizations.relativeHoursAgo(hours);
    }
    final minutes = difference.inMinutes;
    if (minutes >= 1) {
      return appLocalizations.relativeMinutesAgo(minutes);
    }
    return appLocalizations.just;
  }

  String get displayDate => DateFormat.yMd().format(toLocal());

  String get displayDateTime => DateFormat.yMd().add_Hms().format(toLocal());

  String get displayTime => DateFormat.Hms().format(toLocal());

  // Stable ISO forms remain for log records and export filenames.
  String get show {
    return toLocal().toString().substring(0, 10);
  }

  String get showFull {
    return toLocal().toString().substring(0, 19);
  }

  String get showTime {
    return toLocal().toString().substring(10, 19);
  }
}
