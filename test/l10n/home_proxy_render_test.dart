import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/views/dashboard/widgets/start_button.dart';
import 'package:fluxora/widgets/fluxora/fluxora.dart';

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

  for (final locale in acceptanceLocales) {
    for (final brightness in Brightness.values) {
      testWidgets('home and proxy cards $locale $brightness', (tester) async {
        await pumpL10nPage(
          tester,
          ProviderScope(
            overrides: [
              startButtonSelectorStateProvider.overrideWith((ref) =>
                  const StartButtonSelectorState(isInit: true, hasProfile: true)),
              isRestartingCoreProvider.overrideWith((ref) => false),
            ],
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const StartButton(),
                const SizedBox(height: 16),
                Builder(builder: (context) => FluxoraProxyTile(
                  name: 'Fixture · Tokyo',
                  protocol: 'VLESS',
                  delay: -1,
                  status: FluxoraStatusKind.unknown,
                  selected: true,
                  description: Text(context.l10n.proxies),
                )),
                const SizedBox(height: 12),
                const FluxoraProxyTile(name: 'Fixture · Frankfurt', protocol: 'TUIC', delay: 42),
              ]),
            ),
          ),
          locale: locale,
          width: 390,
          scale: 1.6,
          brightness: brightness,
        );
        expect(find.byType(StartButton), findsOneWidget);
        expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
        expect(find.text('42 ms'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureL10nPage(tester, 'home-proxies-${locale.toLanguageTag()}-${brightness.name}');
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
