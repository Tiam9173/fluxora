import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// A distinct render target for ViewAnchor, with no second native rasterizer.
class QuickControlTestView extends TestFlutterView {
  QuickControlTestView(TestFlutterView main)
    : super(
        view: main,
        platformDispatcher: main.platformDispatcher,
        display: main.display,
      );

  @override
  int get viewId => 17;

  @override
  void render(Scene scene, {Size? size}) {}

  @override
  void updateSemantics(SemanticsUpdate update) {}
}

const quickControlPlacement = <double>[
  1,
  1800,
  1042,
  1824,
  1066,
  0,
  0,
  1920,
  1040,
];
