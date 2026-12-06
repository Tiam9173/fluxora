import 'dart:ui' as ui;

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/widgets/scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final surfaceStyle in FluxoraSurfaceStyle.values) {
    testWidgets('single toolbar action keeps its target $surfaceStyle', (
      tester,
    ) async {
      await pumpPhasePage(
        tester,
        CommonScaffold(
          title: '设置',
          actionsInCapsule: true,
          searchState: AppBarSearchState(onSearch: (_) {}),
          body: const SizedBox.expand(),
        ),
        size: const Size(280, 300),
        scale: 2,
        surfaceStyle: surfaceStyle,
      );
      await tester.pumpAndSettle();
      final capsule = find.byKey(const ValueKey('toolbar-action-capsule'));
      expect(tester.getSize(capsule), const Size(48, 48));
      await tester.tap(find.byTooltip(appLocalizations.search));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(capsule, findsNothing);
      await tester.tap(find.byTooltip(appLocalizations.back));
      await tester.pumpAndSettle();
      expect(capsule, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('toolbar capsule actions and search $platform $brightness', (
        tester,
      ) async {
        var located = 0;
        var opened = 0;
        final queries = <String>[];
        final semantics = tester.ensureSemantics();
        await pumpPhasePage(
          tester,
          CommonScaffold(
            title: '代理',
            actionsInCapsule: true,
            searchState: AppBarSearchState(onSearch: queries.add),
            actions: [
              IconButton(
                tooltip: '定位',
                icon: const Icon(Icons.adjust_rounded),
                onPressed: () => located++,
              ),
              const IconButton(
                tooltip: '自定义',
                icon: Icon(Icons.tune_rounded),
                onPressed: null,
              ),
              IconButton(
                tooltip: '更多',
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => opened++,
              ),
            ],
            body: const SizedBox.expand(),
          ),
          platform: platform,
          brightness: brightness,
          size: const Size(280, 300),
          scale: 1.4,
        );
        await tester.pumpAndSettle();
        final capsule = find.byKey(const ValueKey('toolbar-action-capsule'));
        expect(capsule, findsOneWidget);
        expect(tester.getRect(capsule).right, lessThanOrEqualTo(280));
        final title = find.text('代理');
        final titleContext = tester.element(title);
        final titlePainter = TextPainter(
          text: TextSpan(
            text: '代理',
            style: DefaultTextStyle.of(titleContext).style,
          ),
          textScaler: MediaQuery.textScalerOf(titleContext),
          textDirection: TextDirection.ltr,
        )..layout();
        expect(
          tester.getSize(title).width,
          greaterThanOrEqualTo(titlePainter.width),
        );
        titlePainter.dispose();
        final buttons = find.descendant(
          of: capsule,
          matching: find.byType(IconButton),
        );
        expect(buttons, findsNWidgets(4));
        for (final button in buttons.evaluate()) {
          final finder = find.byWidget(button.widget);
          final size = tester.getSize(finder);
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }
        final more = tester.getSemantics(find.byTooltip('更多'));
        expect(more.flagsCollection.isButton, isTrue);
        expect(
          more.getSemanticsData().hasAction(ui.SemanticsAction.tap),
          isTrue,
        );
        await capturePhasePage(
          tester,
          'toolbar-${platform.name}-${brightness.name}-280',
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        expect(located, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        expect(opened, 1);
        await tester.pumpAndSettle();
        await capturePhasePage(
          tester,
          'toolbar-${platform.name}-${brightness.name}-focus',
        );

        await tester.tap(find.byTooltip(appLocalizations.search));
        await tester.pumpAndSettle();
        expect(capsule, findsNothing);
        expect(find.byType(TextField), findsOneWidget);
        await tester.enterText(find.byType(TextField), '东京');
        expect(queries.last, '东京');
        await tester.tap(find.byTooltip(appLocalizations.back));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);
        expect(capsule, findsOneWidget);
        expect(queries.last, isEmpty);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }
  }
}
