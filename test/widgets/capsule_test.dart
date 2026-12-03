import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/widgets/chip.dart';
import 'package:fluxora/widgets/fluxora/fluxora_status.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  testWidgets(
    'read-only capsules expose their complete label without a tap action',
    (tester) async {
      final semantics = tester.ensureSemantics();

      const label = '配置检查未知：尚未执行脚本与运行期校验';
      await pumpPhasePage(
        tester,
        const Column(
          children: [
            StatusCapsule(key: ValueKey('status'), label: label),
            CommonChip(label: '规则未提供'),
          ],
        ),
        size: const Size(280, 640),
        scale: 1.4,
      );
      final status = tester.getSemantics(find.byKey(const ValueKey('status')));
      expect(status.label, label);
      expect(status.flagsCollection.isButton, isFalse);
      expect(
        status.getSemanticsData().hasAction(ui.SemanticsAction.tap),
        isFalse,
      );
      expect(find.byType(ActionChip), findsNothing);
      expect(tester.widget<Chip>(find.byType(Chip)).onDeleted, isNull);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
  ]) {
    testWidgets('capsule selection keyboard and disabled contract $platform', (
      tester,
    ) async {
      var selection = 'A';
      var changes = 0;
      final semantics = tester.ensureSemantics();

      await pumpPhasePage(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Wrap(
            children: [
              for (final label in ['A', 'AAAA'])
                CategoryFilterChip(
                  label: label,
                  selected: selection == label,
                  onSelected: (_) => setState(() {
                    selection = label;
                    changes++;
                  }),
                ),
              CategoryFilterChip(
                label: 'TXT',
                selected: false,
                onSelected: null,
              ),
            ],
          ),
        ),
        platform: platform,
      );
      await tester.tap(find.text('TXT'));
      expect(changes, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(selection, 'AAAA');
      expect(changes, 1);
      expect(
        tester
            .getSemantics(find.widgetWithText(ChoiceChip, 'AAAA'))
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      expect(
        tester
            .getSemantics(find.widgetWithText(ChoiceChip, 'A'))
            .flagsCollection
            .isSelected,
        ui.Tristate.isFalse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selection, 'AAAA');
      expect(
        tester.getSize(find.widgetWithText(ChoiceChip, 'AAAA')).height,
        greaterThanOrEqualTo(48),
      );
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'AAAA'),
      );
      expect(chip.chipAnimationStyle!.selectAnimation!.duration, Duration.zero);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('capsule status contrast and long labels $brightness', (
      tester,
    ) async {
      await pumpPhasePage(
        tester,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in FluxoraStatusKind.values)
              StatusCapsule(label: '${status.name} · 状态完整说明', status: status),
            CategoryFilterChip(
              label: '很长的单选选项与英文 Long option',
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        size: const Size(280, 640),
        brightness: brightness,
        scale: 1.4,
      );
      for (final finder in find.byType(StatusCapsule).evaluate()) {
        final capsule = finder.widget as StatusCapsule;
        final color = FluxoraStatus.colorOf(finder, capsule.status);
        final background = Color.alphaBlend(
          color.withValues(alpha: .08),
          Theme.of(finder).colorScheme.surfaceContainerLow,
        );
        final high = color.computeLuminance();
        final low = background.computeLuminance();
        final contrast = high > low
            ? (high + .05) / (low + .05)
            : (low + .05) / (high + .05);
        expect(
          contrast,
          greaterThanOrEqualTo(4.5),
          reason: capsule.status.name,
        );
      }
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'capsules-long-label-${brightness.name}');
    });
  }
}
