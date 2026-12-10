import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';

/// `utils.getSystemLocale()` decides the UI language when the user has not
/// picked one. It used to fall back to Chinese, which made the AppImage start
/// in Chinese under the POSIX `C` locale and failed the AppImageHub catalog
/// test:
/// https://github.com/AppImage/appimage.github.io/pull/5901
void main() {
  group('utils.getSystemLocale', () {
    /// Overrides the platform locale for the duration of one test.
    void usePlatformLocale(WidgetTester tester, Locale locale) {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    }

    testWidgets('the POSIX `C` locale falls back to English', (tester) async {
      // This is the exact case AppImageHub runs the AppImage under.
      usePlatformLocale(tester, const Locale('C'));

      expect(utils.getSystemLocale().languageCode, 'en');
    });

    testWidgets('an unsupported language falls back to English', (
      tester,
    ) async {
      usePlatformLocale(tester, const Locale('de'));

      expect(utils.getSystemLocale().languageCode, 'en');
    });

    testWidgets('English stays English', (tester) async {
      usePlatformLocale(tester, const Locale('en', 'US'));

      expect(utils.getSystemLocale().languageCode, 'en');
    });

    testWidgets('Chinese resolves Simplified vs Traditional', (tester) async {
      usePlatformLocale(tester, const Locale('zh', 'CN'));
      expect(utils.getSystemLocale(), const Locale('zh', 'CN'));

      tester.platformDispatcher.localesTestValue = const [Locale('zh', 'TW')];
      expect(utils.getSystemLocale(), const Locale('zh', 'TC'));

      tester.platformDispatcher.localesTestValue = const [Locale('zh', 'HK')];
      expect(utils.getSystemLocale(), const Locale('zh', 'TC'));

      tester.platformDispatcher.localesTestValue = const [Locale('zh', 'MO')];
      expect(utils.getSystemLocale(), const Locale('zh', 'TC'));

      tester.platformDispatcher.localesTestValue = const [
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ];
      expect(utils.getSystemLocale(), const Locale('zh', 'TC'));

      // Plain `zh` without a region stays Simplified.
      tester.platformDispatcher.localesTestValue = const [Locale('zh')];
      expect(utils.getSystemLocale(), const Locale('zh', 'CN'));
    });

    testWidgets('every other supported language is preserved', (tester) async {
      for (final code in ['ja', 'ko', 'ru', 'fa']) {
        usePlatformLocale(tester, Locale(code));

        expect(
          utils.getSystemLocale().languageCode,
          code,
          reason: '$code must not be redirected to another language',
        );
      }
    });
  });

  /// The language list gained a "Default" option that stores
  /// [systemLocaleValue] in `AppSettingProps.locale`. It must resolve to *no*
  /// locale so every caller falls back to `getSystemLocale()`; parsing it as a
  /// real language would try to load a locale literally named "system".
  group('utils.getLocaleForString — "follow system" sentinel', () {
    testWidgets('BCP47 aliases preserve legacy storage and supported locales', (
      tester,
    ) async {
      for (final tag in [
        'zh_TC',
        'zh_TW',
        'zh-HK',
        'zh_MO',
        'zh-Hant',
        'zh-Hant-TW',
      ]) {
        expect(
          utils.getLocaleForString(tag),
          const Locale('zh', 'TC'),
          reason: tag,
        );
      }
      expect(utils.getLocaleForString('zh-Hans-HK'), const Locale('zh', 'CN'));
      for (final tag in ['en_US', 'en-GB']) {
        expect(utils.getLocaleForString(tag), const Locale('en'));
      }
      expect(utils.getLocaleForString('fa-IR'), const Locale('fa'));
      expect(utils.getLocaleForString('not-a-locale'), const Locale('en'));
      expect(utils.getLocaleForString(''), isNull);
    });

    testWidgets('follow system chooses first supported system language', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [
        Locale('de'),
        Locale('ja'),
        Locale('en'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      expect(utils.getSystemLocale(), const Locale('ja'));
    });

    testWidgets('null (never chosen) yields no locale', (tester) async {
      expect(utils.getLocaleForString(null), isNull);
    });

    testWidgets('the sentinel yields no locale so the system one wins', (
      tester,
    ) async {
      expect(utils.getLocaleForString(systemLocaleValue), isNull);
    });

    testWidgets('a real locale string still parses', (tester) async {
      expect(utils.getLocaleForString('zh_CN'), const Locale('zh', 'CN'));
      expect(utils.getLocaleForString('en'), const Locale('en'));
    });
  });
}
