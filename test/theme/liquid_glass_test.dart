import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/widgets/glass_surface.dart';
import 'package:fluxora/widgets/liquid_backdrop.dart';
import 'package:fluxora/widgets/card.dart';
import '../support/render_capture.dart';

Future<ui.Image> renderBackdropShader({
  required Size textureSize,
  required Size lensSize,
  required void Function(Canvas canvas) paintBackground,
  double strength = .55,
  double clarity = .5,
  bool dark = true,
}) async {
  final program = await ui.FragmentProgram.fromAsset(
    'shaders/liquid_glass.frag',
  );
  final recorder = ui.PictureRecorder();
  paintBackground(Canvas(recorder));
  final picture = recorder.endRecording();
  final input = await picture.toImage(
    textureSize.width.toInt(),
    textureSize.height.toInt(),
  );
  picture.dispose();
  final shader = program.fragmentShader()
    ..setFloat(0, textureSize.width)
    ..setFloat(1, textureSize.height)
    ..setFloat(2, lensSize.width)
    ..setFloat(3, lensSize.height)
    ..setFloat(4, 28)
    ..setFloat(5, strength)
    ..setFloat(6, dark ? 1 : 0)
    ..setFloat(7, .1)
    ..setFloat(8, .1)
    ..setFloat(9, .15)
    ..setFloat(10, clarity)
    ..setImageSampler(0, input);
  final outputRecorder = ui.PictureRecorder();
  Canvas(
    outputRecorder,
  ).drawRect(Offset.zero & textureSize, Paint()..shader = shader);
  final outputPicture = outputRecorder.endRecording();
  final output = await outputPicture.toImage(input.width, input.height);
  outputPicture.dispose();
  shader.dispose();
  input.dispose();
  if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
    const prefix = String.fromEnvironment('GLASS_CAPTURE_PREFIX');
    final file = File(
      'build/liquid_glass/captures/$prefix-${lensSize.height.toInt()}-$dark-$clarity.png',
    );
    await file.parent.create(recursive: true);
    final png = (await output.toByteData(format: ui.ImageByteFormat.png))!;
    await file.writeAsBytes(png.buffer.asUint8List());
  }
  return output;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'scrolling content keeps one live lens for the floating control',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              FluxoraMaterial(style: FluxoraSurfaceStyle.liquid),
            ],
          ),
          home: Scaffold(
            body: Stack(
              children: [
                ListView(
                  children: [
                    for (var i = 0; i < 8; i++)
                      SizedBox(
                        height: 100,
                        child: CommonCard(child: Text('Card $i')),
                      ),
                  ],
                ),
                const Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: GlassSurface(
                    floating: true,
                    blur: true,
                    child: SizedBox(height: 56),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(LiquidBackdrop), findsOneWidget);
      expect(
        tester.allRenderObjects.whereType<RenderBackdropFilter>(),
        hasLength(1),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();
      expect(
        tester.allRenderObjects.whereType<RenderBackdropFilter>(),
        hasLength(1),
      );
    },
  );
  for (final dark in [true, false]) {
    testWidgets('maximum clarity retains fine backdrop detail, dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(240, 160);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final contrast = <double>[];
      for (final clarity in [0.0, 1.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            home: RepaintBoundary(
              key: const ValueKey('fine-detail'),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (var i = 0; i < 20; i++)
                    Positioned(
                      left: i * 12,
                      top: 0,
                      bottom: 0,
                      width: 12,
                      child: ColoredBox(
                        color: i.isEven
                            ? const Color(0xFF223050)
                            : const Color(0xFF536CAD),
                      ),
                    ),
                  Center(
                    child: LiquidBackdrop(
                      radius: 20,
                      strength: .55,
                      clarity: clarity,
                      child: const SizedBox(width: 220, height: 140),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('fine-detail')),
        );
        contrast.add(
          (await tester.runAsync(() async {
            final image = await boundary.toImage();
            try {
              final bytes = (await image.toByteData())!;
              return (bytes.getUint8((80 * 240 + 114) * 4 + 2) -
                      bytes.getUint8((80 * 240 + 126) * 4 + 2))
                  .abs()
                  .toDouble();
            } finally {
              image.dispose();
            }
          }))!,
        );
      }
      expect(
        contrast.last,
        greaterThan(20),
        reason: 'Fine detail must remain visible at full clarity',
      );
      expect(contrast.last, greaterThan(contrast.first * 3));
    });
  }
  for (final dark in [true, false]) {
    for (final kind in ['clear', 'readable', 'panel']) {
      for (final control in ['clarity', 'strength']) {
        testWidgets(
          '$kind glass $control changes across its full range, dark=$dark',
          (tester) async {
            tester.view.physicalSize = const Size(320, 200);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            List<int>? previous;
            for (final value in [0.0, .5, 1.0]) {
              await tester.pumpWidget(
                MaterialApp(
                  theme: ThemeData(
                    brightness: dark ? Brightness.dark : Brightness.light,
                    extensions: [
                      FluxoraMaterial(
                        style: FluxoraSurfaceStyle.liquid,
                        glassClarity: control == 'clarity' ? value : .5,
                        glassIntensity: control == 'strength' ? value : .5,
                      ),
                    ],
                  ),
                  home: RepaintBoundary(
                    key: const ValueKey('adjustable-glass'),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (var i = 0; i < 8; i++)
                          Positioned(
                            left: i * 40,
                            top: 0,
                            bottom: 0,
                            width: 40,
                            child: ColoredBox(
                              color: i.isEven
                                  ? const Color(0xFF4571BD)
                                  : const Color(0xFF9F557A),
                            ),
                          ),
                        Center(
                          child: GlassSurface(
                            floating: kind != 'panel',
                            readable: kind == 'readable',
                            child: SizedBox(
                              width: 280,
                              height: 140,
                              child: Center(
                                child: DefaultTextStyle(
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'HarmonyOS_Sans',
                                    color: dark ? Colors.white : Colors.black,
                                  ),
                                  child: const Text('Fluxora'),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final boundary = tester.renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('adjustable-glass')),
              );
              final pixels = (await tester.runAsync(() async {
                final image = await boundary.toImage();
                try {
                  return (await image.toByteData())!.buffer
                      .asUint8List()
                      .toList();
                } finally {
                  image.dispose();
                }
              }))!;
              if (previous != null) {
                var difference = 0.0;
                var samples = 0;
                for (var y = 45; y < 155; y++) {
                  for (var x = 35; x < 285; x++) {
                    for (var c = 0; c < 3; c++) {
                      final offset = (y * 320 + x) * 4 + c;
                      difference += (pixels[offset] - previous[offset]).abs();
                      samples++;
                    }
                  }
                }
                expect(
                  difference / samples,
                  greaterThan(1.5),
                  reason:
                      '$control must visibly change the material up to $value',
                );
              }
              previous = pixels;
              if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
                await captureFlutterFrame(
                  tester,
                  find.byKey(const ValueKey('adjustable-glass')),
                  'build/liquid_glass/captures/adjust-$kind-$control-$dark-$value.png',
                );
              }
            }
          },
        );
      }
    }
  }
  for (final dark in [true, false]) {
    testWidgets('expanded backdrop has no interior rim bands, dark=$dark', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final image = await renderBackdropShader(
          textureSize: const Size(360, 240),
          lensSize: const Size(360, 64),
          dark: dark,
          paintBackground: (canvas) =>
              canvas.drawPaint(Paint()..color = const Color(0xFF253452)),
        );
        try {
          final bytes = (await image.toByteData())!;
          final reference = (120 * image.width + 180) * 4;
          for (var y = 24; y < 216; y++) {
            for (var channel = 0; channel < 3; channel++) {
              expect(
                (bytes.getUint8((y * image.width + 180) * 4 + channel) -
                        bytes.getUint8(reference + channel))
                    .abs(),
                lessThanOrEqualTo(1),
                reason: 'A uniform backdrop must not gain a band at row $y',
              );
            }
          }
        } finally {
          image.dispose();
        }
      });
    });
  }
  for (final clarity in [0.0, .5, 1.0]) {
    testWidgets(
      'background strokes have no displaced copies, clarity=$clarity',
      (tester) async {
        await tester.runAsync(() async {
          final image = await renderBackdropShader(
            textureSize: const Size(240, 160),
            lensSize: const Size(240, 160),
            strength: 0,
            clarity: clarity,
            paintBackground: (canvas) {
              canvas.drawPaint(Paint()..color = const Color(0xFF101018));
              canvas.drawRect(
                const Rect.fromLTWH(30, 79, 180, 2),
                Paint()..color = Colors.white,
              );
            },
          );
          try {
            final bytes = (await image.toByteData())!;
            int red(int y) => bytes.getUint8((y * image.width + 120) * 4);
            expect(red(79), greaterThan(red(40)));
            for (var y = 40; y < 79; y++) {
              expect(
                red(y),
                lessThanOrEqualTo(red(y + 1) + 1),
                reason: 'The upper halo must not contain a second stroke at $y',
              );
            }
            for (var y = 81; y < 120; y++) {
              expect(
                red(y),
                lessThanOrEqualTo(red(y - 1) + 1),
                reason: 'The lower halo must not contain a second stroke at $y',
              );
            }
          } finally {
            image.dispose();
          }
        });
      },
    );
  }
  for (final dark in [true, false]) {
    testWidgets('readable glass separates text from busy content, dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Future<double> contrast(bool readable) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
              extensions: const [
                FluxoraMaterial(
                  style: FluxoraSurfaceStyle.liquid,
                  glassClarity: 1,
                ),
              ],
            ),
            home: RepaintBoundary(
              key: const ValueKey('readable-glass'),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: ColoredBox(color: Colors.white)),
                      Expanded(child: ColoredBox(color: Colors.black)),
                    ],
                  ),
                  Center(
                    child: GlassSurface(
                      floating: true,
                      readable: readable,
                      child: const SizedBox(width: 280, height: 140),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('readable-glass')),
        );
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            final bytes = (await image.toByteData())!;
            return (bytes.getUint8((100 * 320 + 80) * 4) -
                    bytes.getUint8((100 * 320 + 240) * 4))
                .abs()
                .toDouble();
          } finally {
            image.dispose();
          }
        }))!;
      }

      final clearContrast = await contrast(false);
      final readableContrast = await contrast(true);
      expect(clearContrast, greaterThan(12));
      expect(
        readableContrast,
        lessThan(clearContrast * .75),
        reason:
            'Text surfaces must suppress background contrast at high clarity',
      );
    });
  }
  testWidgets(
    'liquid touch light follows press and clears after cancellation',
    (tester) async {
      tester.view.physicalSize = const Size(320, 180);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Future<void> scene({bool reduce = false}) => tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [
              FluxoraMaterial(style: FluxoraSurfaceStyle.liquid),
            ],
          ),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: const RepaintBoundary(
              key: ValueKey('touch-light'),
              child: ColoredBox(
                color: Color(0xFF151520),
                child: Center(
                  child: GlassSurface(
                    floating: true,
                    child: SizedBox(width: 280, height: 120),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<int> centreRed() async => (await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('touch-light')),
        );
        final image = await boundary.toImage();
        try {
          return (await image.toByteData())!.getUint8((90 * 320 + 160) * 4);
        } finally {
          image.dispose();
        }
      }))!;
      await scene();
      await tester.pumpAndSettle();
      final resting = await centreRed();
      final frames = <String>[];
      Future<void> frame(String label) async {
        if (!const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) return;
        final path = 'build/liquid_glass/captures/touch-$label.png';
        frames.add(path);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('touch-light')),
          path,
        );
      }

      await frame('rest');
      final press = await tester.startGesture(const Offset(160, 90));
      await tester.pump();
      for (var tick = 0; tick < 8; tick++) {
        await tester.pump(const Duration(milliseconds: 16));
        await frame('press-$tick');
      }
      await tester.pumpAndSettle();
      expect(await centreRed(), greaterThan(resting + 3));
      await press.moveTo(const Offset(230, 90));
      await tester.pump();
      await frame('move');
      await press.cancel();
      await tester.pump();
      for (var tick = 0; tick < 8; tick++) {
        await tester.pump(const Duration(milliseconds: 16));
        await frame('cancel-$tick');
      }
      await tester.pumpAndSettle();
      expect(await centreRed(), resting);
      expect(tester.hasRunningAnimations, isFalse);
      await scene(reduce: true);
      await tester.pumpAndSettle();
      final reduced = await centreRed();
      final reducedPress = await tester.startGesture(const Offset(160, 90));
      await tester.pumpAndSettle();
      expect(await centreRed(), reduced);
      expect(tester.hasRunningAnimations, isFalse);
      await reducedPress.up();
      if (frames.isNotEmpty) {
        await tester.runAsync(
          () => File(
            'build/liquid_glass/captures/touch-frames.json',
          ).writeAsString(jsonEncode(frames)),
        );
      }
    },
  );
  testWidgets('light floating glass keeps a white canvas clear', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: const [
            FluxoraMaterial(style: FluxoraSurfaceStyle.liquid),
          ],
        ),
        home: const RepaintBoundary(
          key: ValueKey('white-lens'),
          child: ColoredBox(
            color: Colors.white,
            child: Center(
              child: GlassSurface(
                floating: true,
                blur: true,
                child: SizedBox(width: 280, height: 74),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('white-lens')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData())!;
        final centre =
            (image.width * (image.height ~/ 2) + image.width ~/ 2) * 4;
        for (var channel = 0; channel < 3; channel++) {
          expect(
            pixels.getUint8(centre + channel),
            greaterThanOrEqualTo(235),
            reason: 'The floating shadow must not dirty the transparent centre',
          );
        }
      } finally {
        image.dispose();
      }
    });
  });
  testWidgets(
    'floating surfaces use the liquid lens without a call-site flag',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              FluxoraMaterial(style: FluxoraSurfaceStyle.liquid),
            ],
          ),
          home: const Center(
            child: GlassSurface(
              floating: true,
              child: SizedBox(width: 180, height: 56),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LiquidBackdrop), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('clarity persists independently and older settings remain readable', () {
    const props = ThemeProps(
      surfaceStyle: FluxoraSurfaceStyle.liquid,
      glassIntensity: .4,
      glassClarity: .9,
    );
    expect(ThemeProps.fromJson(jsonDecode(jsonEncode(props))), props);
    expect(ThemeProps.fromJson({}).glassClarity, .5);
    expect(const FluxoraMaterial(glassClarity: double.nan).clarity, .5);
    expect(props.copyWith(glassClarity: .7).glassIntensity, .4);
  });
  for (final dark in [false, true]) {
    testWidgets('live glass stays bounded, interactive and reversible, dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 220);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var taps = 0;
      Widget scene(double strength, {bool reduced = false}) => MaterialApp(
        theme: ThemeData(
          brightness: dark ? Brightness.dark : Brightness.light,
          extensions: [
            FluxoraMaterial(
              style: reduced
                  ? FluxoraSurfaceStyle.reduced
                  : FluxoraSurfaceStyle.liquid,
              glassIntensity: strength,
            ),
          ],
        ),
        home: Center(
          child: RepaintBoundary(
            key: const ValueKey('scene'),
            child: SizedBox(
              width: 360,
              height: 220,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (var index = 0; index < 30; index++)
                    Positioned(
                      left: index * 12,
                      top: 0,
                      bottom: 0,
                      width: 12,
                      child: ColoredBox(
                        color: index.isEven
                            ? const Color(0xFF4771B8)
                            : const Color(0xFF794BB8),
                      ),
                    ),
                  Center(
                    child: GlassSurface(
                      radius: 30,
                      floating: true,
                      blur: true,
                      child: SizedBox(
                        width: 280,
                        height: 74,
                        child: TextButton(
                          onPressed: () => taps++,
                          child: const Text('Select'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(scene(0));
      await tester.pumpAndSettle();
      expect(find.byType(LiquidBackdrop), findsOneWidget);
      final filter = tester.allRenderObjects
          .whereType<RenderBackdropFilter>()
          .single;
      expect(filter.size, const Size(280, 74));
      final initialFilter = filter.filterConfig.filter;
      final backend = LiquidBackdrop.supportsRefraction
          ? 'impeller'
          : 'compatible';
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('scene')),
        'build/liquid_glass/captures/strength-0-${dark ? 'dark' : 'light'}-$backend.png',
      );
      await tester.pumpWidget(scene(1));
      await tester.pumpAndSettle();
      expect(filter.filterConfig.filter, isNot(initialFilter));
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('scene')),
        'build/liquid_glass/captures/strength-1-${dark ? 'dark' : 'light'}-$backend.png',
      );
      await tester.pumpWidget(scene(.5));
      await tester.pumpAndSettle();
      final resting = filter.filterConfig.filter;
      final lens = find.descendant(
        of: find.byType(LiquidBackdrop),
        matching: find.byWidgetPredicate(
          (widget) => widget is TweenAnimationBuilder<double>,
        ),
      );
      final lensAnimation = tester.widget(lens);
      final mouse = await tester.createGesture(
        kind: ui.PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: const Offset(5, 5));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Select')));
      await tester.pump();
      expect(tester.widget(lens), same(lensAnimation));
      expect(filter.filterConfig.filter, same(resting));
      final press = await tester.startGesture(
        tester.getCenter(find.text('Select')),
      );
      await tester.pump(const Duration(milliseconds: 90));
      await tester.pump(const Duration(milliseconds: 90));
      expect(
        filter.filterConfig.filter,
        isNot(resting),
        reason: 'pressing changes the lens, not only its opacity',
      );
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('scene')),
        'build/liquid_glass/captures/pressed-${dark ? 'dark' : 'light'}-$backend.png',
      );
      await press.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(
        tester.hasRunningAnimations,
        isFalse,
        reason: 'glass is idle after interaction',
      );
      await tester.pumpWidget(scene(1, reduced: true));
      await tester.pumpAndSettle();
      expect(find.byType(LiquidBackdrop), findsNothing);
      expect(
        tester.allRenderObjects.whereType<RenderBackdropFilter>(),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shader bends actual image samples at its curved rim', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final program = await ui.FragmentProgram.fromAsset(
        'shaders/liquid_glass.frag',
      );
      final inputRecorder = ui.PictureRecorder();
      final canvas = Canvas(inputRecorder);
      for (var x = 0; x < 240; x++) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), 0, 1, 200),
          Paint()
            ..color = x % 16 < 8
                ? const Color(0xFF133979)
                : const Color(0xFF391B73),
        );
      }
      final inputPicture = inputRecorder.endRecording();
      final input = await inputPicture.toImage(240, 200);
      inputPicture.dispose();
      Future<ui.Image> render(
        double strength, {
        bool dark = true,
        double lensHeight = 200,
      }) async {
        final shader = program.fragmentShader()
          ..setFloat(0, 240)
          ..setFloat(1, 200)
          ..setFloat(2, 240)
          ..setFloat(3, lensHeight)
          ..setFloat(4, 40)
          ..setFloat(5, strength)
          ..setFloat(6, dark ? 1 : 0)
          ..setFloat(7, .1)
          ..setFloat(8, .1)
          ..setFloat(9, .15)
          ..setFloat(10, .5)
          ..setImageSampler(0, input);
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 240, 200),
          Paint()..shader = shader,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(240, 200);
        picture.dispose();
        shader.dispose();
        return image;
      }

      final before = await render(0),
          after = await render(1),
          light = await render(1, dark: false);
      final captureDir = Directory('build/liquid_glass/captures');
      await captureDir.create(recursive: true);
      for (final (image, name) in [
        (after, 'shader-rim-dark.png'),
        (light, 'shader-rim-light.png'),
      ]) {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '${captureDir.path}/$name',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      }
      final a = (await before.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      final b = (await after.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      var changed = 0;
      for (var y = 60; y < 140; y++) {
        for (var x = 10; x < 230; x++) {
          final offset = (y * 240 + x) * 4;
          if ((a.getUint8(offset) - b.getUint8(offset)).abs() > 5) changed++;
        }
      }
      expect(
        changed,
        greaterThan(450),
        reason:
            'strength changes sampled background, not just a decorative border',
      );
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 8; x++) {
          final offset = (y * 240 + x) * 4;
          expect(
            b.getUint32(offset),
            a.getUint32(offset),
            reason: 'outside the silhouette the bevel must not displace pixels',
          );
        }
      }
      final lightData = (await light.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      final center = (100 * 240 + 120) * 4;
      expect(lightData.getUint8(center), greaterThan(200));
      final clippedBefore = await render(0, lensHeight: 300);
      final clippedAfter = await render(1, lensHeight: 300);
      final clippedBase = (await clippedBefore.toByteData())!;
      final clippedLens = (await clippedAfter.toByteData())!;
      expect(
        clippedLens.buffer.asUint8List(),
        orderedEquals(clippedBase.buffer.asUint8List()),
        reason: 'A clipped lens should not draw a new rim at the cut',
      );
      clippedBefore.dispose();
      clippedAfter.dispose();
      before.dispose();
      after.dispose();
      light.dispose();
      input.dispose();
    });
  });
}
