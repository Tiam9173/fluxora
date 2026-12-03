import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/widgets/chip.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final brightness in Brightness.values) {
    testWidgets(
      'capsule selection is interruptible with hover and focus $brightness',
      (tester) async {
        var selected = false;
        await pumpPhasePage(
          tester,
          StatefulBuilder(
            builder: (context, setState) => Center(
              child: CategoryFilterChip(
                label: 'TCP',
                selected: selected,
                onSelected: (value) => setState(() => selected = value),
              ),
            ),
          ),
          size: const Size(390, 150),
          brightness: brightness,
          platform: TargetPlatform.windows,
          reduceMotion: false,
        );
        await tester.pumpAndSettle();
        final chip = find.byType(ChoiceChip);
        final pointer = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await pointer.addPointer(location: Offset.zero);
        await pointer.moveTo(tester.getCenter(chip));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        await capturePhasePage(tester, 'motion-${brightness.name}/000');
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        await capturePhasePage(tester, 'motion-${brightness.name}/001');
        await tester.pump(const Duration(milliseconds: 40));
        await capturePhasePage(tester, 'motion-${brightness.name}/002');
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(selected, isFalse);
        for (var index = 3; index <= 6; index++) {
          await tester.pump(const Duration(milliseconds: 40));
          await capturePhasePage(tester, 'motion-${brightness.name}/00$index');
        }
        expect(tester.widget<ChoiceChip>(chip).selected, isFalse);
        expect(tester.takeException(), isNull);
        await pointer.removePointer();
        await tester.pumpAndSettle();
        await capturePhasePage(tester, 'motion-${brightness.name}/007');
      },
    );
  }
}
