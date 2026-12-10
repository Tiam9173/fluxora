import 'package:fluxora/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

// Generated messages resolve Intl.defaultLocale at call time. A shared accessor
// also works for startup validation before a MaterialApp delegate is loaded.
final _messages = AppLocalizations();
AppLocalizations get appLocalizations => _messages;

/// Keep the stored legacy zh_TC key, but use a real BCP-47 region for Flutter's
/// own Material/Cupertino labels and date pickers.
Locale materialLocale(Locale locale) => locale == const Locale('zh', 'TC')
    ? const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      )
    : locale;

class FluxoraLocalizationDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const FluxoraLocalizationDelegate();

  static final supportedLocales = AppLocalizations.delegate.supportedLocales
      .map(materialLocale)
      .toList(growable: false);

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) {
    final traditional =
        locale.languageCode == 'zh' &&
        locale.scriptCode != 'Hans' &&
        (locale.scriptCode == 'Hant' ||
            ['TW', 'HK', 'MO', 'TC'].contains(locale.countryCode));
    return AppLocalizations.load(
      locale.languageCode == 'zh'
          ? Locale('zh', traditional ? 'TC' : 'CN')
          : Locale(locale.languageCode),
    );
  }

  @override
  bool shouldReload(FluxoraLocalizationDelegate old) => false;
}

extension LocalizedContext on BuildContext {
  /// Registers a dependency so an already open page follows language changes.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
