import 'package:fluxora/common/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

const testLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  FluxoraLocalizationDelegate(),
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

final testSupportedLocales = FluxoraLocalizationDelegate.supportedLocales;

/// Retain the language loaded by the fixture when creating its widget tree.
Locale get testLocale {
  final parts = Intl.getCurrentLocale().replaceAll('-', '_').split('_');
  if (parts.first == 'zh') {
    final traditional = parts.any(
      (part) => const ['Hant', 'TW', 'HK', 'MO', 'TC'].contains(part),
    );
    return materialLocale(Locale('zh', traditional ? 'TC' : 'CN'));
  }
  return Locale(parts.first);
}
