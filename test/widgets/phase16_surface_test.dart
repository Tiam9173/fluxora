import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/card.dart';
import 'package:fluxora/widgets/text.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool reduced = false,
  FluxoraMotionStyle motion = FluxoraMotionStyle.system,
}) => MaterialApp(
  theme: fluxoraMaterialTheme(
    ThemeData(
      colorScheme: fluxoraSchemeFromSeed(
        brightness: brightness,
        seed: FluxoraColors.brandSeed,
        variant: DynamicSchemeVariant.tonalSpot,
      ),
    ),
    FluxoraSurfaceStyle.hybrid,
    motionStyle: motion,
  ),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('static surface structural measurement', (tester) async {
    await tester.pumpWidget(
      host(
        ListView.builder(
          itemCount: 1000,
          itemExtent: 64,
          itemBuilder: (_, i) => CommonCard(child: Text('Record $i')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final measurement = {
      'scenario': '1000 lazy static cards, 800x600 test viewport',
      'mountedCards': find.byType(CommonCard).evaluate().length,
      'mountedElements': tester.allElements.length,
      'mountedButtons': find.byType(OutlinedButton).evaluate().length,
      'focusWidgets': find.byType(Focus).evaluate().length,
      'backdropFilters': find.byType(BackdropFilter).evaluate().length,
      'frameTiming': 'NOT_MEASURED',
    };
    final path = Platform.environment['FLUXORA_SURFACE_MEASUREMENT'];
    if (path != null) {
      await tester.runAsync(() async {
        final file = File(path);
        await file.parent.create(recursive: true);
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(measurement),
        );
      });
    }
    expect(measurement['mountedCards'] as int, lessThan(25));
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'static content remains readable and is not a disabled button $brightness',
      (tester) async {
        Color? foreground;
        Color? background;
        await tester.pumpWidget(
          host(
            CommonCard(
              child: Builder(
                builder: (context) {
                  foreground = DefaultTextStyle.of(context).style.color;
                  background = Theme.of(context).colorScheme.surfaceContainer;
                  return const Text('Read-only information');
                },
              ),
            ),
            brightness: brightness,
          ),
        );
        expect(find.byType(OutlinedButton), findsNothing);
        final light = foreground!.computeLuminance();
        final dark = background!.computeLuminance();
        final contrast =
            ((light > dark ? light : dark) + .05) /
            ((light > dark ? dark : light) + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      },
    );

    testWidgets('shared card heading keeps a clear icon and type hierarchy '
        '$brightness', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return const InfoHeader(
                info: Info(label: '实时流量', iconData: Icons.speed_rounded),
                padding: EdgeInsets.zero,
              );
            },
          ),
          brightness: brightness,
        ),
      );

      final scheme = Theme.of(
        tester.element(find.byType(InfoHeader)),
      ).colorScheme;
      final icon = tester.widget<Icon>(find.byIcon(Icons.speed_rounded));
      final heading = tester.widget<EmojiText>(
        find.ancestor(of: find.text('实时流量'), matching: find.byType(EmojiText)),
      );
      final iconTheme = IconTheme.of(tester.element(find.byWidget(icon)));
      expect(iconTheme.color, scheme.primary);
      expect(heading.style?.color, scheme.onSurface);
      expect(heading.style?.fontWeight, FontWeight.w600);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'interactive card keeps keyboard activation and nested controls work',
    (tester) async {
      var activations = 0;
      await tester.pumpWidget(
        host(
          Column(
            children: [
              CommonCard(
                onPressed: () => activations++,
                child: const Text('Action'),
              ),
              CommonCard(
                child: TextButton(
                  onPressed: () => activations += 2,
                  child: const Text('Nested action'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(activations, 1);
      await tester.tap(find.text('Nested action'));
      expect(activations, 3);
    },
  );

  for (final motion in FluxoraMotionStyle.values) {
    testWidgets('system reduce motion wins over explicit $motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              expect(FluxoraMotion.ofContext(context).reduceMotion, isTrue);
              expect(FluxoraMotion.ofContext(context).base, Duration.zero);
              return const Text('Reduced');
            },
          ),
          reduced: true,
          motion: motion,
        ),
      );
    });
  }
}
