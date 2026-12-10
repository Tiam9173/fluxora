import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'phase_acceptance.dart';

final _loadedFonts = <String, String>{};
bool _initialized = false;

/// Widget tests do not use the host's normal font fallback. Load installed
/// fonts only for acceptance rendering; no font is copied into the app.
/// Other hosts can provide these filenames through FLUXORA_L10N_FONT_DIR.
Future<void> initializeL10nAcceptanceFonts() async {
  if (_initialized) return;
  _initialized = true;
  final fontDir =
      Platform.environment['FLUXORA_L10N_FONT_DIR'] ??
      (Platform.isWindows
          ? '${Platform.environment['WINDIR'] ?? r'C:\Windows'}/Fonts'
          : null);
  for (final (language, names) in [
    ('ja', ['YuGothR.ttc', 'meiryo.ttc', 'NotoSansJP-Regular.ttf']),
    ('zh_Hant', ['msjh.ttc', 'NotoSansTC-Regular.ttf']),
    ('ko', ['malgun.ttf', 'NotoSansKR-Regular.ttf']),
    ('fa', ['tahoma.ttf', 'segoeui.ttf', 'NotoSansArabic-Regular.ttf']),
  ]) {
    if (fontDir != null) {
      for (final name in names) {
        final file = File('$fontDir/$name');
        if (!await file.exists()) continue;
        final family = 'L10nAcceptance_$language';
        await (FontLoader(
          family,
        )..addFont(file.readAsBytes().then(ByteData.sublistView))).load();
        _loadedFonts[language] = family;
        // This reports evidence provenance, not a production font dependency.
        debugPrint('L10n acceptance font $language: ${file.path}');
        break;
      }
    }
    if (!_loadedFonts.containsKey(language)) {
      debugPrint(
        'L10n acceptance: $language font unavailable; widget assertions still '
        'run, but screenshots for this locale are not captured. Set '
        'FLUXORA_L10N_FONT_DIR to a directory containing ${names.join(' or ')}.',
      );
    }
  }
}

String _fontKey(Locale locale) =>
    locale.languageCode == 'zh' &&
        (locale.scriptCode == 'Hant' ||
            const {'TC', 'TW', 'HK', 'MO'}.contains(locale.countryCode))
    ? 'zh_Hant'
    : locale.languageCode;

String l10nAcceptanceFontFamily(Locale locale) =>
    _loadedFonts[_fontKey(locale)] ?? 'HarmonyOS_Sans';

List<String> get l10nAcceptanceFontFallback => [
  'HarmonyOS_Sans',
  ..._loadedFonts.values,
];

bool canCaptureL10nLocale(Locale locale) =>
    !const {'ja', 'zh_Hant', 'fa', 'ko'}.contains(_fontKey(locale)) ||
    _loadedFonts.containsKey(_fontKey(locale));

Future<void> captureL10nPhasePage(
  WidgetTester tester,
  Locale locale,
  String name,
) async {
  if (canCaptureL10nLocale(locale)) {
    await capturePhasePage(tester, name);
  }
}
