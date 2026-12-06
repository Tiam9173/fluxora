import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/views/profiles/override_profile.dart';

import '../../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('process rule editor $platform $brightness', (tester) async {
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        await pumpPhasePage(
          tester,
          AddRuleDialog(
            snippet: const ClashConfigSnippet(),
            rule: Rule.value('PROCESS-NAME,org.telegram.messenger,DIRECT'),
          ),
          platform: platform,
          size: Size(mobile ? 320 : 1100, 844),
          brightness: brightness,
          scale: mobile ? 1.4 : 1.2,
        );
        await tester.enterText(
          find.byType(TextFormField).first,
          'org.telegram.messenger\norg.example.application.long.name\nchrome.exe',
        );
        await tester.pumpAndSettle();
        await capturePhasePage(
          tester,
          'process-rules-${platform.name}-${brightness.name}',
        );
        expect(tester.takeException(), isNull);
        await tester.enterText(
          find.byType(TextFormField).first,
          'invalid,rule',
        );
        final confirm = find.text(appLocalizations.confirm);
        await tester.ensureVisible(confirm);
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.processNamesInvalid), findsOneWidget);
        await capturePhasePage(
          tester,
          'process-rules-error-${platform.name}-${brightness.name}',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
