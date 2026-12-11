import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/intranet_ip.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/l10n_page_harness.dart';
import '../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);

  testWidgets(
    'LAN details localize network type without changing native data',
    (tester) async {
      const channel = MethodChannel('service');
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      for (final (locale, ethernet, cellular) in const [
        (Locale('en'), 'Ethernet', 'Cellular'),
        (Locale('zh', 'CN'), '有线网络', '移动网络'),
        (Locale('zh', 'TC'), '有線網路', '行動網路'),
        (Locale('ja'), '有線ネットワーク', 'モバイルネットワーク'),
        (Locale('ko'), '유선 네트워크', '모바일 네트워크'),
        (Locale('ru'), 'Проводная сеть', 'Мобильная сеть'),
        (Locale('fa'), 'شبکهٔ سیمی', 'شبکهٔ همراه'),
      ]) {
        for (final (raw, label) in [
          ('Ethernet', ethernet),
          ('Cellular', cellular),
        ]) {
          final info = NetworkInfo(type: raw, ip: '192.0.2.10');
          messenger.setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'getNetworkInfo') return info.toJson();
            return null;
          });
          globalState.appState = globalState.appState.copyWith(
            localNetwork: info,
          );
          await pumpL10nPage(
            tester,
            const IntranetIP(),
            locale: locale,
            navigatorKey: globalState.navigatorKey,
          );
          await tester.tap(find.byType(IntranetIP));
          await tester.pumpAndSettle();
          expect(find.text(label), findsOneWidget, reason: '$locale / $raw');
          expect(globalState.appState.localNetwork?.type, raw);
          expect(tester.takeException(), isNull);
          await captureL10nPage(tester, 'lan-${locale.toLanguageTag()}-$raw');
          await tester.pumpWidget(const SizedBox());
        }
      }
    },
  );
}
