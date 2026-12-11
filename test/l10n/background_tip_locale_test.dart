import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:intl/intl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'headless tips resolve current native language without changing UI locale',
    () async {
      const channel = MethodChannel('app');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final shown = <String>[];
      var nativeTag = 'en';
      System.platformOverride = 'android';
      addTearDown(() => System.platformOverride = null);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getAppLocale') return nativeTag;
        if (call.method == 'tip') {
          shown.add((call.arguments as Map)['message'] as String);
          return true;
        }
        throw MissingPluginException(call.method);
      });
      for (final (tag, locale) in const [
        ('en', Locale('en')),
        ('zh-CN', Locale('zh', 'CN')),
        ('zh-TW', Locale('zh', 'TC')),
        ('ja', Locale('ja')),
        ('ko', Locale('ko')),
        ('ru', Locale('ru')),
        ('fa', Locale('fa')),
      ]) {
        await AppLocalizations.load(locale);
        final expected = appLocalizations.uiQuickStartFailed(
          appLocalizations.uiAndroidServiceUnavailable,
        );
        final dnsMessage = appLocalizations.uiPrivateDnsRefreshFailed;
        await AppLocalizations.load(const Locale('en'));
        final defaultLocale = Intl.defaultLocale;
        nativeTag = tag;
        await app.tipLocalized(
          (l10n) => l10n.uiQuickStartFailed(
            StateError('Android service is unavailable').formatError,
          ),
        );
        expect(shown.last, expected, reason: tag);
        await app.tipLocalized((l10n) => l10n.uiPrivateDnsRefreshFailed);
        expect(shown.last, dnsMessage, reason: tag);
        expect(Intl.defaultLocale, defaultLocale);
      }
    },
  );
}
