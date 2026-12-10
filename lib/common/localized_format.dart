import 'package:intl/intl.dart';

String? _formatLocale;
final _decimalFormats = <int, NumberFormat>{};

/// Display only: protocol numbers, filenames and stored timestamps stay ASCII.
String localizedDecimal(num value, {int decimals = 0}) {
  final locale = Intl.getCurrentLocale();
  if (_formatLocale != locale) {
    _formatLocale = locale;
    _decimalFormats.clear();
  }
  final format = _decimalFormats.putIfAbsent(
    decimals,
    () => NumberFormat(decimals == 0 ? '0' : '0.${'0' * decimals}', locale),
  );
  return format.format(value);
}
