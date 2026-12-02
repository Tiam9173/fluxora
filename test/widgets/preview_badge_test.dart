import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/preview_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  for (final brightness in Brightness.values) {
    testWidgets('preview badge follows theme without banner $brightness', (
      tester,
    ) async {
      final previous = globalState.isPre;
      addTearDown(() => globalState.isPre = previous);
      globalState.isPre = true;
      await pumpPhasePage(
        tester,
        const Center(child: PreviewBadge()),
        brightness: brightness,
        size: const Size(280, 200),
        scale: 1.6,
      );
      expect(find.byType(Banner), findsNothing);
      expect(find.text('PRE · 预览'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'preview-badge-${brightness.name}');
      globalState.isPre = false;
      await tester.pumpWidget(const SizedBox());
      await pumpPhasePage(tester, const PreviewBadge());
      expect(find.text('PRE · 预览'), findsNothing);
    });
  }
}
