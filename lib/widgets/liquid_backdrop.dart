import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../common/tokens/tokens.dart';

/// One bounded live backdrop; never captures the widget tree to a bitmap.
class LiquidBackdrop extends StatefulWidget {
  const LiquidBackdrop({
    super.key,
    required this.radius,
    required this.strength,
    this.clarity = .5,
    this.readable = false,
    required this.child,
  });
  final double radius;
  final double strength;
  final double clarity;
  final bool readable;
  final Widget child;
  static bool get supportsRefraction => ui.ImageFilter.isShaderFilterSupported;
  @override
  State<LiquidBackdrop> createState() => _LiquidBackdropState();
}

class _LiquidBackdropState extends State<LiquidBackdrop> {
  static Future<ui.FragmentProgram>? _program;
  ui.FragmentShader? _shader;
  final _light = ValueNotifier<Offset?>(null);
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    if (LiquidBackdrop.supportsRefraction) unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final program = await (_program ??= ui.FragmentProgram.fromAsset(
        'shaders/liquid_glass.frag',
      ));
      if (mounted) setState(() => _shader = program.fragmentShader());
    } catch (error) {
      debugPrint('Liquid glass uses compatible lens: $error');
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = FluxoraMotion.ofContext(context);
    final dark = scheme.brightness == Brightness.dark;
    final tint = (dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest)
        .withValues(
          // Text surfaces retain a regular material even at maximum clarity.
          alpha: widget.readable
              ? (dark ? .80 : .88) -
                    .24 * widget.clarity +
                    .10 * widget.strength
              : (dark ? .08 : .10) +
                    (.40 + .18 * widget.strength) * (1 - widget.clarity),
        );
    return MouseRegion(
      onExit: (_) {
        if (!_pressed) _light.value = null;
      },
      child: Listener(
        onPointerDown: (event) => setState(() {
          _pressed = true;
          _light.value = motion.reduceMotion ? null : event.localPosition;
        }),
        onPointerMove: (event) {
          if (_pressed && !motion.reduceMotion) {
            _light.value = event.localPosition;
          }
        },
        onPointerHover: motion.reduceMotion
            ? null
            : (event) => _light.value = event.localPosition,
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _pressed ? 1 : 0),
          duration: motion.fast,
          curve: Curves.easeOutCubic,
          onEnd: () {
            if (!_pressed) _light.value = null;
          },
          child: widget.child,
          builder: (context, pressure, child) => CustomPaint(
            foregroundPainter: _GlassRim(
              widget.radius,
              widget.strength,
              _light,
              motion.reduceMotion ? 0 : pressure,
              dark,
            ),
            child: RepaintBoundary(
              child: _LensFilter(
                radius: widget.radius,
                strength:
                    (widget.strength +
                            (motion.reduceMotion
                                ? 0
                                : pressure * .22 * motion.intensity))
                        .clamp(0, 1),
                // Scale the whole slider range while keeping background text blurred.
                clarity: widget.clarity * (widget.readable ? .55 : 1),
                shader: _shader,
                scheme: scheme,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: tint),
                  child: CustomPaint(
                    painter: _GlassTouchLight(
                      widget.radius,
                      _light,
                      motion.reduceMotion ? 0 : pressure * motion.intensity,
                      dark,
                    ),
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LensFilter extends SingleChildRenderObjectWidget {
  const _LensFilter({
    required this.radius,
    required this.strength,
    required this.clarity,
    required this.shader,
    required this.scheme,
    required super.child,
  });
  final double radius, strength, clarity;
  final ui.FragmentShader? shader;
  final ColorScheme scheme;
  @override
  _RenderLensFilter createRenderObject(BuildContext context) =>
      _RenderLensFilter(radius, strength, clarity, shader, scheme);
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLensFilter renderObject,
  ) => renderObject.configure(radius, strength, clarity, shader, scheme);
}

class _RenderLensFilter extends RenderBackdropFilter {
  _RenderLensFilter(
    this.radius,
    this.strength,
    this.clarity,
    this.shader,
    this.scheme,
  ) : super(filter: ui.ImageFilter.blur());
  double radius, strength, clarity;
  ui.FragmentShader? shader;
  ColorScheme scheme;
  Size? _previousSize;
  void configure(
    double nextRadius,
    double nextStrength,
    double nextClarity,
    ui.FragmentShader? nextShader,
    ColorScheme nextScheme,
  ) {
    if ((radius, strength, clarity, shader, scheme) ==
        (nextRadius, nextStrength, nextClarity, nextShader, nextScheme)) {
      return;
    }
    radius = nextRadius;
    strength = nextStrength;
    clarity = nextClarity;
    shader = nextShader;
    scheme = nextScheme;
    if (hasSize) _updateFilter();
  }

  @override
  void performLayout() {
    super.performLayout();
    if (_previousSize != size) {
      _previousSize = size;
      _updateFilter();
    }
  }

  void _updateFilter() {
    final effect = shader;
    // At full clarity the face stays clear; strength controls the curved rim.
    final frost = 1 - clarity;
    final sigma = .65 + 18 * frost * frost + 4 * strength * frost;
    final blur = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
    if (effect == null || size.isEmpty) {
      filter = blur;
      return;
    }
    effect
      ..setFloat(2, size.width)
      ..setFloat(3, size.height)
      ..setFloat(4, radius)
      ..setFloat(5, strength)
      ..setFloat(6, scheme.brightness == Brightness.dark ? 1 : 0)
      ..setFloat(7, scheme.surface.r)
      ..setFloat(8, scheme.surface.g)
      ..setFloat(9, scheme.surface.b)
      ..setFloat(10, clarity);
    // Blur after refraction so its padding cannot become a new optical rim.
    filter = ui.ImageFilter.compose(
      outer: blur,
      inner: ui.ImageFilter.shader(effect),
    );
  }
}

class _GlassTouchLight extends CustomPainter {
  _GlassTouchLight(this.radius, this.light, this.pressure, this.dark)
    : super(repaint: light);

  final double radius, pressure;
  final ValueListenable<Offset?> light;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || pressure <= 0 || light.value == null) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      Paint()
        ..shader = ui.Gradient.radial(
          light.value!,
          (size.longestSide * (.4 + .2 * pressure)).clamp(24, 220),
          [
            Colors.white.withValues(alpha: (dark ? .12 : .20) * pressure),
            Colors.white.withValues(alpha: 0),
          ],
        ),
    );
  }

  @override
  bool shouldRepaint(_GlassTouchLight old) =>
      (radius, light, pressure, dark) !=
      (old.radius, old.light, old.pressure, old.dark);
}

class _GlassRim extends CustomPainter {
  _GlassRim(this.radius, this.strength, this.light, this.pressure, this.dark)
    : super(repaint: light);
  final double radius, strength, pressure;
  final ValueListenable<Offset?> light;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      bounds.deflate(.6),
      Radius.circular((radius - .6).clamp(0, double.infinity)),
    );
    final focus = light.value ?? Offset(size.width * .18, 0);
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85
        ..shader = ui.Gradient.radial(
          focus,
          size.longestSide * (.82 + .08 * pressure),
          [
            Colors.white.withValues(
              alpha: (dark ? .075 : .50) + .04 * strength + .04 * pressure,
            ),
            (dark ? Colors.white : const Color(0xFF7585A7)).withValues(
              alpha: dark ? .025 : .10,
            ),
            const Color(0xFF94A9E8).withValues(alpha: dark ? .06 : .12),
          ],
          const [0, .58, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_GlassRim old) =>
      (radius, strength, light, pressure, dark) !=
      (old.radius, old.strength, old.light, old.pressure, old.dark);
}
