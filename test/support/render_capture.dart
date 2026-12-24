import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Future<void> captureFlutterFrame(
  WidgetTester tester,
  Finder target,
  String path,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(target);
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final outputRoot = Platform.environment['FLUXORA_PHASE_ACCEPTANCE_DIR'];
      final file = File(
        outputRoot == null || outputRoot.isEmpty
            ? path
            : p.join(outputRoot, path),
      );
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}
