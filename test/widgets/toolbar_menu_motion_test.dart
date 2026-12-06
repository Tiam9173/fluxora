import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';

const _capsuleKey = ValueKey('motion-capsule');
const _surfaceKey = ValueKey('popup-morph-surface');

Widget _toolbar({
  required List<PopupMenuItemData> items,
  ValueChanged<PopupOpen>? captureOpen,
  FocusNode? focusNode,
}) => Align(
  alignment: Alignment.topRight,
  child: Padding(
    padding: const EdgeInsets.only(top: 24, right: 16),
    child: FluxoraActionCapsule(
      key: _capsuleKey,
      children: [
        IconButton(
          tooltip: '搜索',
          onPressed: () {},
          icon: const Icon(Icons.search),
        ),
        IconButton(
          tooltip: '添加',
          onPressed: () {},
          icon: const Icon(Icons.add),
        ),
        CommonPopupBox(
          targetBuilder: (open) {
            captureOpen?.call(open);
            return IconButton(
              focusNode: focusNode,
              tooltip: '菜单',
              onPressed: open,
              icon: const Icon(Icons.more_vert),
            );
          },
          popup: CommonPopupMenu(items: items),
        ),
      ],
    ),
  ),
);

List<PopupMenuItemData> _items([VoidCallback? onPressed]) => [
  for (final label in ['布局', '排序和隐藏', '全部展开', '设置'])
    PopupMenuItemData(label: label, onPressed: onPressed ?? () {}),
];

Rect _revealBounds(WidgetTester tester) {
  final surface = find.byKey(_surfaceKey);
  final clip = tester.widget<ClipRRect>(
    find.descendant(of: surface, matching: find.byType(ClipRRect)).first,
  );
  return clip.clipper!
      .getClip(tester.getSize(surface))
      .outerRect
      .shift(tester.getTopLeft(surface));
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final style in FluxoraSurfaceStyle.values) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'menu morph starts at its capsule and restores it $style $brightness',
        (tester) async {
          late PopupOpen open;
          await pumpPhasePage(
            tester,
            _toolbar(items: _items(), captureOpen: (value) => open = value),
            size: const Size(390, 480),
            platform: TargetPlatform.android,
            safePadding: const EdgeInsets.only(top: 24),
            brightness: brightness,
            surfaceStyle: style,
            reduceMotion: false,
          );
          await tester.pumpAndSettle();
          final source = tester.getRect(find.byKey(_capsuleKey));
          final path = 'menu-${style.name}-${brightness.name}';
          await capturePhasePage(tester, '$path/000');
          await tester.tap(find.byTooltip('菜单'));
          // A second event in the same frame must not create a second route.
          open();
          await tester.pump();
          expect(find.byType(CommonPopupMenu), findsOneWidget);
          expect(find.byKey(_capsuleKey).hitTestable(), findsNothing);
          expect(_revealBounds(tester), source);
          final textSize = tester.getSize(find.text('排序和隐藏'));
          await capturePhasePage(tester, '$path/001');
          for (var frame = 2; frame < 10; frame++) {
            await tester.pump(const Duration(milliseconds: 40));
            expect(tester.getSize(find.text('排序和隐藏')), textSize);
            await capturePhasePage(
              tester,
              '$path/${frame.toString().padLeft(3, '0')}',
            );
          }
          final bounds = _revealBounds(tester);
          expect(bounds.height, greaterThan(source.height));
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(390));
          expect(bounds.bottom, lessThanOrEqualTo(480));
          // The source IconButton's existing ink ripple can outlive the morph.
          await tester.pumpAndSettle();
          expect(tester.binding.hasScheduledFrame, isFalse);
          await tester.tapAt(const Offset(20, 400));
          await tester.pump();
          for (var frame = 10; frame < 16; frame++) {
            await capturePhasePage(
              tester,
              '$path/${frame.toString().padLeft(3, '0')}',
            );
            await tester.pump(const Duration(milliseconds: 40));
          }
          await tester.pumpAndSettle();
          expect(find.byType(CommonPopupMenu), findsNothing);
          expect(find.byKey(_capsuleKey).hitTestable(), findsOneWidget);
          expect(tester.getRect(find.byKey(_capsuleKey)), source);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('menu can close mid-morph and reopen without stale overlays', (
    tester,
  ) async {
    await pumpPhasePage(tester, _toolbar(items: _items()), reduceMotion: false);
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('菜单'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(CommonPopupMenu), findsNothing);
      expect(find.byKey(_capsuleKey).hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('keyboard selection runs once and restores trigger focus', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var selections = 0;
    await pumpPhasePage(
      tester,
      _toolbar(items: _items(() => selections++), focusNode: focus),
      reduceMotion: false,
      platform: TargetPlatform.windows,
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selections, 1);
    expect(focus.hasFocus, isTrue);
    expect(find.byType(CommonPopupMenu), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion opens directly and leaves no animation running', (
    tester,
  ) async {
    await pumpPhasePage(tester, _toolbar(items: _items()), reduceMotion: true);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('菜单'));
    await tester.pump();
    await tester.pump();
    expect(find.text('设置').hitTestable(), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_capsuleKey).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu keyboard activation cannot run twice during closing', (
    tester,
  ) async {
    var selections = 0;
    await pumpPhasePage(
      tester,
      _toolbar(items: _items(() => selections++)),
      reduceMotion: false,
    );
    await tester.tap(find.byTooltip('菜单'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selections, 1);
    expect(find.byKey(_capsuleKey).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('visible menu actions work before opening finishes', (
    tester,
  ) async {
    var selections = 0;
    await pumpPhasePage(
      tester,
      _toolbar(items: _items(() => selections++)),
      reduceMotion: false,
    );
    await tester.tap(find.byTooltip('菜单'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('布局'));
    await tester.pumpAndSettle();
    expect(selections, 1);
    expect(find.byType(CommonPopupMenu), findsNothing);
    expect(find.byKey(_capsuleKey).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the anchor removes its active popup safely', (
    tester,
  ) async {
    late StateSetter update;
    var visible = true;
    await pumpPhasePage(
      tester,
      StatefulBuilder(
        builder: (_, setState) {
          update = setState;
          return visible ? _toolbar(items: _items()) : const SizedBox();
        },
      ),
      reduceMotion: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('菜单'));
    await tester.pump();
    update(() => visible = false);
    await tester.pumpAndSettle();
    expect(find.byType(CommonPopupMenu), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nested desktop navigator keeps the popup inside after resize', (
    tester,
  ) async {
    await pumpPhasePage(
      tester,
      Row(
        children: [
          const SizedBox(width: 200),
          Expanded(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Scaffold(body: _toolbar(items: _items())),
              ),
            ),
          ),
        ],
      ),
      size: const Size(1000, 640),
      platform: TargetPlatform.windows,
      reduceMotion: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('菜单'));
    await tester.pumpAndSettle();
    for (final width in [800.0, 1200.0]) {
      tester.view.physicalSize = Size(width, 640);
      await tester.pumpAndSettle();
      final rect = _revealBounds(tester);
      expect(rect.left, greaterThanOrEqualTo(200));
      expect(rect.right, lessThanOrEqualTo(width));
      expect(find.text('设置').hitTestable(), findsOneWidget);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text menu remains scrollable on a short screen', (
    tester,
  ) async {
    var selected = false;
    await pumpPhasePage(
      tester,
      _toolbar(
        items: [
          for (var i = 0; i < 10; i++)
            PopupMenuItemData(label: '设置项目 $i', onPressed: () {}),
          PopupMenuItemData(label: '最后一项', onPressed: () => selected = true),
        ],
      ),
      size: const Size(320, 400),
      scale: 2,
      reduceMotion: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('菜单'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('最后一项'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('最后一项'));
    await tester.pumpAndSettle();
    expect(selected, isTrue);
    expect(tester.takeException(), isNull);
  });
}
