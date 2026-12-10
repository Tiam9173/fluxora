import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/common/datetime.dart';
import 'package:fluxora/common/localized_format.dart';
import 'package:fluxora/common/native_localizations.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/views/profiles/tv_qr_import_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('formatters follow locale while protocol dates stay stable', () async {
    final date = DateTime(2026, 12, 9, 12, 34, 56);
    for (final locale in [
      const Locale('en'),
      const Locale('ru'),
      const Locale('fa'),
    ]) {
      await AppLocalizations.load(locale);
      expect(
        formatTrafficBytes(1536),
        '${NumberFormat('0.00').format(1.5)} KiB',
      );
      expect(
        localizedDecimal(123.5, decimals: 1),
        NumberFormat('0.0').format(123.5),
      );
      expect(date.show, '2026-12-09');
      expect(date.showFull, '2026-12-09 12:34:56');
    }
    await AppLocalizations.load(const Locale('ru'));
    expect(appLocalizations.relativeDaysAgo(1), '1 день назад');
    expect(appLocalizations.relativeDaysAgo(2), '2 дня назад');
    expect(appLocalizations.relativeDaysAgo(5), '5 дней назад');
    await AppLocalizations.load(const Locale('fa'));
    expect(appLocalizations.relativeDaysAgo(2), contains('پیش'));
  });

  test(
    'traditional Material locale retains the legacy generated catalog',
    () async {
      final locale = materialLocale(const Locale('zh', 'TC'));
      expect(locale.countryCode, 'TW');
      await const FluxoraLocalizationDelegate().load(locale);
      expect(Intl.getCurrentLocale(), 'zh_TC');
      expect(appLocalizations.cancel, '取消');
      expect(nativeMenuLabels(appLocalizations).length, 53);
      expect(
        nativeMenuLabels(appLocalizations)['fluxora.4sb-4s-VLi'],
        '結束 Fluxora',
      );
    },
  );

  test('explicit Hans takes precedence over a traditional region', () async {
    await const FluxoraLocalizationDelegate().load(
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'HK',
      ),
    );
    expect(Intl.getCurrentLocale(), 'zh_CN');
  });

  test(
    'TV HTML carries seven real catalogs and never changes app locale',
    () async {
      for (final locale in [
        const Locale('ja'),
        const Locale('fa'),
        const Locale('zh', 'TC'),
      ]) {
        await AppLocalizations.load(locale);
        final before = Intl.getCurrentLocale();
        final html = await buildTvImportHtml();
        expect(Intl.getCurrentLocale(), before);
        expect(html, isNot(contains('appLocalizations.')));
        final payload = RegExp(
          r'const I18N = (.*);',
        ).firstMatch(html)!.group(1)!;
        final translations = jsonDecode(payload) as Map;
        expect(
          translations.keys,
          unorderedEquals(['en', 'zh_CN', 'zh_TC', 'ja', 'ko', 'ru', 'fa']),
        );
        for (final tag in ['zh_CN', 'zh_TC', 'ja', 'ko', 'ru', 'fa']) {
          expect(
            translations[tag]['title'],
            isNot(translations['en']['title']),
          );
          expect(translations[tag]['errCannotConnect'], isNotEmpty);
          expect(
            translations[tag]['errInvalidRequest'],
            isNot(translations['en']['errInvalidRequest']),
          );
        }
        expect(
          html,
          contains(locale.languageCode == 'fa' ? 'dir="rtl"' : 'dir="ltr"'),
        );
        final output = Platform.environment['FLUXORA_L10N_OUTPUT'];
        if (output != null) {
          File('$output/tv-$before.html').writeAsStringSync(html);
        }
      }
    },
  );
}
