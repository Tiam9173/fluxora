import 'package:flutter/material.dart';

/// Persisted visual material only; never controls application behaviour.
enum FluxoraSurfaceStyle { classic, hybrid, liquid, reduced }

enum FluxoraMotionStyle { system, fluid, depth, off }

/// Material policy added to the existing Fluxora token layer.
@immutable
class FluxoraMaterial extends ThemeExtension<FluxoraMaterial> {
  const FluxoraMaterial({
    this.style = FluxoraSurfaceStyle.classic,
    this.motionStyle = FluxoraMotionStyle.system,
    this.glassIntensity = .55,
    this.glassClarity = .5,
    this.motionIntensity = .5,
    this.backgroundImage = '',
    this.backgroundBlur = .25,
    this.backgroundShade = .35,
    this.backgroundCardOpacity = .82,
  });

  final String backgroundImage;
  final double backgroundBlur, backgroundShade, backgroundCardOpacity;
  bool get hasCustomBackground => backgroundImage.isNotEmpty;
  double get imageBlur =>
      backgroundBlur.isFinite ? backgroundBlur.clamp(0, 1) : .25;
  double get imageShade =>
      backgroundShade.isFinite ? backgroundShade.clamp(0, 1) : .35;
  double get cardOpacity =>
      backgroundCardOpacity.isFinite ? backgroundCardOpacity.clamp(.4, 1) : .82;

  final FluxoraSurfaceStyle style;
  final FluxoraMotionStyle motionStyle;
  final double glassIntensity;
  final double glassClarity;
  double get clarity => glassClarity.isFinite ? glassClarity.clamp(0, 1) : .5;
  final double motionIntensity;
  double get motionAmount =>
      motionIntensity.isFinite ? motionIntensity.clamp(0, 1) : .5;
  double get strength =>
      glassIntensity.isFinite ? glassIntensity.clamp(0, 1) : .55;
  double get sigma => 4 + 12 * strength;
  static const blurSigma = 10.0;
  bool get enabled => style != FluxoraSurfaceStyle.classic;
  bool get liquid => style == FluxoraSurfaceStyle.liquid;
  bool get blurEnabled => style == FluxoraSurfaceStyle.hybrid || liquid;

  Color actionFill(ColorScheme scheme) => scheme.primary;

  Color onAction(ColorScheme scheme) => scheme.onPrimary;

  Color selectionFill(ColorScheme scheme) =>
      enabled && scheme.brightness == Brightness.light
      ? scheme.primary
      : enabled && scheme.brightness == Brightness.dark
      ? scheme.primary.withValues(alpha: .20)
      : scheme.onSurface.withValues(alpha: enabled ? .15 : .09);

  Color onSelection(ColorScheme scheme) =>
      enabled && scheme.brightness == Brightness.light
      ? scheme.onPrimary
      : scheme.onSurface;

  LinearGradient selectionSheen(ColorScheme scheme) {
    final fill = selectionFill(scheme);
    if (scheme.brightness == Brightness.dark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.alphaBlend(scheme.secondary.withValues(alpha: .22), fill),
          fill,
        ],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(Colors.white.withValues(alpha: .10), fill),
        fill,
      ],
    );
  }

  static FluxoraMaterial of(BuildContext context) {
    final material =
        Theme.of(context).extension<FluxoraMaterial>() ??
        const FluxoraMaterial();
    final media = MediaQuery.maybeOf(context);
    if (media?.highContrast == true || media?.accessibleNavigation == true) {
      return material.copyWith(
        style: FluxoraSurfaceStyle.reduced,
        backgroundImage: '',
      );
    }
    return material;
  }

  Color fill(ColorScheme scheme, {bool floating = false}) =>
      (scheme.brightness == Brightness.light && !floating
              ? scheme.surfaceContainerLow
              : scheme.surfaceContainer)
          .withValues(
            alpha:
                hasCustomBackground &&
                    !floating &&
                    style != FluxoraSurfaceStyle.reduced
                ? cardOpacity
                : !blurEnabled
                ? 1
                : floating
                ? .98 - .04 * strength
                : liquid
                ? scheme.brightness == Brightness.dark
                      ? .92 - .62 * clarity - .04 * strength
                      : .98 - .60 * clarity - .04 * strength
                : scheme.brightness == Brightness.dark
                ? .92 - .14 * strength
                : .97 - .08 * strength,
          );

  Color border(ColorScheme scheme) {
    if (scheme.brightness == Brightness.dark) {
      return scheme.primary.withValues(alpha: .04 + .035 * strength);
    }
    return scheme.onSurface.withValues(alpha: .045 + .035 * strength);
  }

  /// Colour and depth for content panels; optical filters belong to overlays.
  LinearGradient panelGradient(
    ColorScheme scheme, {
    bool accented = false,
    Color? tint,
  }) {
    final dark = scheme.brightness == Brightness.dark;
    if (accented) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          dark
              ? Color.alphaBlend(
                  scheme.primary.withValues(alpha: .08),
                  scheme.primaryContainer,
                )
              : Color.alphaBlend(
                  scheme.primaryContainer.withValues(alpha: .92),
                  scheme.surfaceContainerLow,
                ),
          Color.alphaBlend(
            (dark ? scheme.primaryContainer : scheme.secondaryContainer)
                .withValues(alpha: dark ? .65 : .72),
            scheme.surfaceContainerLow,
          ),
          Color.alphaBlend(
            (dark ? scheme.primary : scheme.tertiaryContainer).withValues(
              alpha: dark ? .08 : .40,
            ),
            scheme.surfaceContainerLow,
          ),
        ],
        stops: const [0, .56, 1],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          (tint ?? (dark ? scheme.secondary : Colors.white)).withValues(
            alpha: tint != null
                ? (dark ? .09 : .10)
                : dark
                ? .045
                : .42,
          ),
          scheme.surfaceContainer,
        ),
        Color.alphaBlend(
          (tint ?? scheme.primaryContainer).withValues(
            alpha: tint == null ? 0 : .035,
          ),
          scheme.surfaceContainerLow,
        ),
        Color.alphaBlend(
          (dark ? scheme.tertiary : scheme.primary).withValues(
            alpha: dark ? .035 : .015,
          ),
          scheme.surfaceContainerLow,
        ),
      ],
      stops: const [0, .62, 1],
    );
  }

  LinearGradient accentSheen(ColorScheme scheme) {
    final colors = panelGradient(scheme, accented: true).colors;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        colors.first.withValues(alpha: .98 - .12 * clarity),
        colors[1].withValues(alpha: .65 - .25 * clarity),
        colors.last.withValues(alpha: .35 - .20 * clarity),
      ],
      stops: const [0, .56, 1],
    );
  }

  RadialGradient panelLight(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    return RadialGradient(
      center: const Alignment(.4, -1.1),
      radius: 1.5,
      colors: [
        (dark ? scheme.primary : Colors.white).withValues(
          alpha: dark ? .14 : .28,
        ),
        Colors.transparent,
      ],
      stops: const [0, 1],
    );
  }

  LinearGradient sheen(ColorScheme scheme) {
    if (scheme.brightness == Brightness.dark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.primary.withValues(
            alpha: liquid ? .025 + .12 * strength : .045 + .035 * strength,
          ),
          Colors.transparent,
          scheme.tertiary.withValues(
            alpha: liquid ? .01 + .07 * strength : .02,
          ),
        ],
        stops: const [0, .42, 1],
      );
    }
    if (liquid) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: .02 + .10 * strength),
          Colors.transparent,
          scheme.primary.withValues(alpha: .015 + .045 * strength),
        ],
        stops: const [0, .38, 1],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: .24 + .28 * strength),
        scheme.primary.withValues(alpha: .025),
        Colors.transparent,
      ],
      stops: const [0, .42, 1],
    );
  }

  @override
  FluxoraMaterial copyWith({
    FluxoraSurfaceStyle? style,
    FluxoraMotionStyle? motionStyle,
    double? glassIntensity,
    double? glassClarity,
    double? motionIntensity,
    String? backgroundImage,
    double? backgroundBlur,
    double? backgroundShade,
    double? backgroundCardOpacity,
  }) => FluxoraMaterial(
    style: style ?? this.style,
    motionStyle: motionStyle ?? this.motionStyle,
    glassIntensity: glassIntensity ?? this.glassIntensity,
    glassClarity: glassClarity ?? this.glassClarity,
    motionIntensity: motionIntensity ?? this.motionIntensity,
    backgroundImage: backgroundImage ?? this.backgroundImage,
    backgroundBlur: backgroundBlur ?? this.backgroundBlur,
    backgroundShade: backgroundShade ?? this.backgroundShade,
    backgroundCardOpacity: backgroundCardOpacity ?? this.backgroundCardOpacity,
  );

  @override
  FluxoraMaterial lerp(covariant FluxoraMaterial? other, double t) =>
      t < .5 || other == null ? this : other;
}
