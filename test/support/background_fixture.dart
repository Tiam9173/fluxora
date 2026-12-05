import 'dart:typed_data';
import 'dart:ui' as ui;

/// Synthetic colour fields for decode, layout and contrast checks.
Future<Uint8List> backgroundFixturePng({
  int width = 640,
  int height = 1000,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final size = ui.Size(width.toDouble(), height.toDouble());
  canvas.drawRect(
    ui.Offset.zero & size,
    ui.Paint()
      ..shader = ui.Gradient.linear(
        ui.Offset.zero,
        ui.Offset(size.width, size.height),
        [
          const ui.Color(0xFF3159A3),
          const ui.Color(0xFF604F8D),
          const ui.Color(0xFFDB9880),
        ],
        const [0, .5, 1],
      ),
  );
  for (var i = 0; i < 6; i++) {
    final path = ui.Path()
      ..moveTo(-size.width * .3, size.height * (.08 + i * .18))
      ..cubicTo(
        size.width * .2,
        size.height * (i * .13),
        size.width * .7,
        size.height * (i * .2 + .1),
        size.width * 1.3,
        size.height * (i * .13 + .22),
      );
    canvas.drawPath(
      path,
      ui.Paint()
        ..color = const ui.Color(0x5067B7D9)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = size.width * .08,
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    return (await image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}
