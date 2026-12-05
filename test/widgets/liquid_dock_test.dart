import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/widgets/aurora_bottom_nav_bar.dart';

import '../support/phase_acceptance.dart';

Widget _unusedPage(BuildContext context) => const SizedBox();

const _items = [
  NavigationItem(
    icon: Icon(Icons.home_rounded),
    label: PageLabel.dashboard,
    builder: _unusedPage,
  ),
  NavigationItem(
    icon: Icon(Icons.public_rounded),
    label: PageLabel.proxies,
    builder: _unusedPage,
  ),
  NavigationItem(
    icon: Icon(Icons.layers_rounded),
    label: PageLabel.profiles,
    builder: _unusedPage,
  ),
  NavigationItem(
    icon: Icon(Icons.tune_rounded),
    label: PageLabel.tools,
    builder: _unusedPage,
  ),
];

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final brightness in Brightness.values) {
    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    ]) {
      testWidgets(
        'liquid dock magnifies on press, commits once on release $platform $brightness',
        (tester) async {
          var selected = 0;
          var commits = 0;
          await pumpPhasePage(
            tester,
            StatefulBuilder(
              builder: (context, setState) => Stack(
                children: [
                  Positioned.fill(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (var i = 0; i < 6; i++)
                          Container(
                            height: 70,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(16),
                            child: Text('Fluxora · ${i + 1}'),
                          ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AuroraBottomNavBar(
                      navigationItems: _items,
                      selectedIndex: selected,
                      onTabChange: (value) => setState(() {
                        selected = value;
                        commits++;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            size: const Size(390, 320),
            brightness: brightness,
            platform: platform,
            reduceMotion: false,
            surfaceStyle: FluxoraSurfaceStyle.liquid,
          );
          await tester.pumpAndSettle();
          final lens = find.byKey(const ValueKey('aurora-dock-lens'));
          final rest = tester.getRect(lens);
          expect(tester.binding.hasScheduledFrame, isFalse);
          await capturePhasePage(
            tester,
            'dock-${platform.name}-${brightness.name}-rest',
          );
          var frame = 0;
          Future<void> sample() async {
            await tester.pump(const Duration(milliseconds: 33));
            if (platform == TargetPlatform.android) {
              await capturePhasePage(
                tester,
                'motion-${brightness.name}/${(frame++).toString().padLeft(3, '0')}',
              );
            }
          }

          await sample();
          final gesture = await tester.startGesture(rest.center);
          await tester.pump();
          for (var i = 0; i < 6; i++) {
            await sample();
          }
          expect(selected, 0);
          expect(commits, 0);
          expect(find.byType(RawMagnifier), findsOneWidget);
          expect(
            tester
                .widget<RawMagnifier>(find.byType(RawMagnifier))
                .magnificationScale,
            greaterThan(1.15),
          );
          expect(
            tester.getRect(find.byType(RawMagnifier)).top,
            lessThan(rest.top),
          );
          await capturePhasePage(
            tester,
            'dock-${platform.name}-${brightness.name}-press',
          );
          await gesture.moveBy(const Offset(25, 0));
          await sample();
          for (var i = 0; i < 5; i++) {
            await gesture.moveBy(const Offset(26, 0));
            await sample();
          }
          expect(selected, 0);
          await capturePhasePage(
            tester,
            'dock-${platform.name}-${brightness.name}-drag',
          );
          await gesture.up();
          for (var i = 0; i < 18; i++) {
            await sample();
          }
          await tester.pumpAndSettle();
          expect(selected, 2);
          expect(commits, 1);
          expect(find.byType(RawMagnifier), findsNothing);
          expect(tester.takeException(), isNull);
          expect(tester.binding.hasScheduledFrame, isFalse);
        },
      );
    }
  }

  testWidgets(
    'canceled liquid drag restores selection, reduced motion avoids optical zoom',
    (tester) async {
      var commits = 0;
      Future<void> show(bool reduce) => pumpPhasePage(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AuroraBottomNavBar(
              navigationItems: _items,
              selectedIndex: 1,
              onTabChange: (_) => commits++,
            ),
          ),
        ),
        size: const Size(320, 240),
        scale: 1.6,
        reduceMotion: reduce,
        surfaceStyle: FluxoraSurfaceStyle.liquid,
      );
      await show(false);
      await tester.pumpAndSettle();
      final lens = find.byKey(const ValueKey('aurora-dock-lens'));
      final rest = tester.getRect(lens);
      final gesture = await tester.startGesture(rest.center);
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump(const Duration(milliseconds: 180));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(commits, 0);
      expect(tester.getRect(lens), rest);
      await show(true);
      await tester.pumpAndSettle();
      final reduced = await tester.startGesture(tester.getCenter(lens));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(RawMagnifier), findsNothing);
      await reduced.cancel();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
