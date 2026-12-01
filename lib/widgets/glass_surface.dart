import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../common/tokens/tokens.dart';
import 'liquid_backdrop.dart';

/// A static sheen by default. Only bounded floating surfaces request blur.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = FluxoraRadius.card,
    this.floating = false,
    this.blur = false,
    this.allowNestedBlur = false,
    this.border = true,
    this.readable = false,
    this.tint,
  });

  final Widget child;
  final double radius;
  final bool floating;
  final bool blur;
  final bool allowNestedBlur;
  final bool border;
  final bool readable;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final material = FluxoraMaterial.of(context);
    if (!material.enabled) return child;
    final scheme = Theme.of(context).colorScheme;
    final rounded = BorderRadius.circular(radius);
    final hasBlur = _GlassBlurScope.maybeOf(context);
    final useBlur =
        (blur || (material.liquid && floating)) &&
        material.blurEnabled &&
        (!hasBlur || allowNestedBlur);
    final baseFill = material.fill(scheme, floating: floating);
    final fill = tint == null
        ? baseFill
        : Color.alphaBlend(tint!.withValues(alpha: .08), baseFill);
    final panel = material.blurEnabled && !useBlur;
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: material.liquid && useBlur
            ? Colors.transparent
            : useBlur
            ? fill.withValues(alpha: .83 - .12 * material.strength)
            : fill,
        borderRadius: rounded,
        // A shadow inside the lens darkens its transparent centre into grey.
        boxShadow: floating && material.blurEnabled && !useBlur
            ? FluxoraElevation.of(scheme.brightness).menu
            : null,
      ),
      // BoxDecoration's gradient replaces its color; paint the fill separately.
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: panel
              ? material.liquid
                    ? material.sheen(scheme)
                    : material.panelGradient(scheme, tint: tint)
              : material.blurEnabled
              ? material.sheen(scheme)
              : null,
          borderRadius: rounded,
          border: border && !(material.liquid && useBlur)
              ? Border.all(color: material.border(scheme))
              : null,
        ),
        child: _GlassBlurScope(
          hasBlur: hasBlur || useBlur,
          child: tint != null && useBlur
              ? ColoredBox(color: tint!.withValues(alpha: .055), child: child)
              : child,
        ),
      ),
    );
    if (panel && (floating || material.isObsidian || material.liquid)) {
      surface = CustomPaint(
        foregroundPainter: _PanelRim(radius, scheme, material.visualStyle),
        child: surface,
      );
    }
    if (useBlur) {
      surface = ClipRRect(
        borderRadius: rounded,
        child: material.liquid
            ? LiquidBackdrop(
                radius: radius,
                strength: material.strength,
                readable: readable,
                clarity: material.clarity,
                child: surface,
              )
            : BackdropFilter(
                filter: _blurFilter(material.sigma),
                child: surface,
              ),
      );
    }
    if (material.blurEnabled &&
        !floating &&
        scheme.brightness == Brightness.light) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: rounded,
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: .07),
              blurRadius: 16,
              offset: const Offset(0, 5),
              spreadRadius: -6,
            ),
          ],
        ),
        child: surface,
      );
    }
    return surface;
  }

  static double? _cachedSigma;
  static ui.ImageFilter? _cachedFilter;

  static ui.ImageFilter _blurFilter(double sigma) {
    if (_cachedSigma != sigma) {
      _cachedSigma = sigma;
      _cachedFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
    }
    return _cachedFilter!;
  }
}

class _PanelRim extends CustomPainter {
  const _PanelRim(this.radius, this.scheme, this.visualStyle);
  final double radius;
  final ColorScheme scheme;
  final FluxoraVisualStyle visualStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final dark = scheme.brightness == Brightness.dark;
    final isObsidian = visualStyle == FluxoraVisualStyle.obsidian;
    final darkFluxora = dark && !isObsidian;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds.deflate(.6), Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: darkFluxora
              ? [
                  scheme.primary.withValues(alpha: .16),
                  scheme.primary.withValues(alpha: .025),
                  scheme.tertiary.withValues(alpha: .12),
                ]
              : [
                  Colors.white.withValues(
                    alpha: isObsidian ? (dark ? .15 : .85) : (dark ? .12 : .8),
                  ),
                  Colors.white.withValues(alpha: dark ? .025 : .2),
                  const Color(0xFF8492DA).withValues(
                    alpha: isObsidian ? (dark ? .10 : .16) : (dark ? .09 : .14),
                  ),
                ],
          stops: const [0, .46, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_PanelRim old) =>
      radius != old.radius ||
      scheme != old.scheme ||
      visualStyle != old.visualStyle;
}

class _GlassBlurScope extends InheritedWidget {
  const _GlassBlurScope({required this.hasBlur, required super.child});
  final bool hasBlur;
  static bool maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GlassBlurScope>()?.hasBlur ??
      false;
  @override
  bool updateShouldNotify(_GlassBlurScope oldWidget) =>
      hasBlur != oldWidget.hasBlur;
}

/// The canvas has no blur, animation or image decode.
class GlassCanvas extends StatelessWidget {
  const GlassCanvas({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final material = FluxoraMaterial.of(context);
    if (!material.enabled) return child;
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: material.blurEnabled && scheme.surface != Colors.black
            ? material.isObsidian
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.alphaBlend(
                          scheme.primary.withValues(alpha: .095),
                          scheme.surface,
                        ),
                        scheme.surface,
                        scheme.surface,
                      ],
                      stops: const [0, .48, 1],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.alphaBlend(
                          scheme.secondary.withValues(
                            alpha: material.liquid ? .085 : .055,
                          ),
                          scheme.surface,
                        ),
                        scheme.surface,
                        Color.alphaBlend(
                          scheme.primary.withValues(
                            alpha: material.liquid ? .06 : .035,
                          ),
                          scheme.surface,
                        ),
                      ],
                    )
            : null,
        color: scheme.surface,
      ),
      child: CustomPaint(
        painter:
            material.blurEnabled &&
                !material.isObsidian &&
                scheme.surface != Colors.black
            ? _NebulaPainter(scheme, liquid: material.liquid)
            : null,
        child: child,
      ),
    );
  }
}

class _NebulaPainter extends CustomPainter {
  const _NebulaPainter(this.scheme, {required this.liquid});
  final ColorScheme scheme;
  final bool liquid;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final dark = scheme.brightness == Brightness.dark;
    canvas.save();
    canvas.clipRect(bounds);
    for (final (center, color) in [
      (Offset(size.width * .9, 0), scheme.primary),
      (Offset(0, size.height * .4), scheme.secondary),
      (Offset(size.width, size.height * .8), scheme.tertiary),
    ]) {
      final radius = size.shortestSide.clamp(280.0, 600.0) * .8;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(
                alpha: liquid ? (dark ? .16 : .10) : (dark ? .11 : .06),
              ),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NebulaPainter old) =>
      old.scheme != scheme || old.liquid != liquid;
}
