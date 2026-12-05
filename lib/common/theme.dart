import 'package:fluxora/common/common.dart';
import 'package:flutter/material.dart';

class CommonTheme {
  final BuildContext context;
  final Map<String, Color> _colorMap;
  final double textScaleFactor;

  CommonTheme.of(this.context, this.textScaleFactor) : _colorMap = {};

  Color get darkenSecondaryContainer {
    return _colorMap.updateCacheValue(
      'darkenSecondaryContainer',
      () => context.colorScheme.secondaryContainer.blendDarken(
        context,
        factor: 0.1,
      ),
    );
  }

  Color get darkenSecondaryContainerLighter {
    return _colorMap.updateCacheValue(
      'darkenSecondaryContainerLighter',
      () => context.colorScheme.secondaryContainer
          .blendDarken(context, factor: 0.1)
          .opacity60,
    );
  }

  Color get darken2SecondaryContainer {
    return _colorMap.updateCacheValue(
      'darken2SecondaryContainer',
      () => context.colorScheme.secondaryContainer.blendDarken(
        context,
        factor: 0.2,
      ),
    );
  }

  Color get darken3PrimaryContainer {
    return _colorMap.updateCacheValue(
      'darken3PrimaryContainer',
      () => context.colorScheme.primaryContainer.blendDarken(
        context,
        factor: 0.3,
      ),
    );
  }
}

/// Extends the current theme; Classic returns the original theme unchanged.
ThemeData fluxoraMaterialTheme(
  ThemeData base,
  FluxoraSurfaceStyle style, {
  FluxoraMotionStyle motionStyle = FluxoraMotionStyle.system,
  double glassIntensity = .55,
  double glassClarity = .5,
  double motionIntensity = .5,
  String backgroundImage = '',
  double backgroundBlur = .25,
  double backgroundShade = .35,
  double backgroundCardOpacity = .82,
}) {
  if (style == FluxoraSurfaceStyle.classic &&
      motionStyle == FluxoraMotionStyle.system &&
      motionIntensity == .5 &&
      backgroundImage.isEmpty) {
    return base;
  }
  final material = FluxoraMaterial(
    style: style,
    motionStyle: motionStyle,
    glassIntensity: glassIntensity,
    glassClarity: glassClarity,
    motionIntensity: motionIntensity,
    backgroundImage: backgroundImage,
    backgroundBlur: backgroundBlur,
    backgroundShade: backgroundShade,
    backgroundCardOpacity: backgroundCardOpacity,
  );
  if (style == FluxoraSurfaceStyle.classic) {
    return base.copyWith(
      extensions: [
        ...base.extensions.values.where((e) => e is! FluxoraMaterial),
        material,
      ],
    );
  }
  final scheme = base.colorScheme;
  final side = BorderSide(color: material.border(scheme));
  final field = base.inputDecorationTheme.copyWith(
    filled: true,
    fillColor: scheme.surfaceContainerLow,
    border: const OutlineInputBorder(borderRadius: FluxoraRadius.fieldAll),
    enabledBorder: OutlineInputBorder(
      borderRadius: FluxoraRadius.fieldAll,
      borderSide: BorderSide(color: fluxoraFieldBorder(scheme)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: FluxoraRadius.fieldAll,
      borderSide: BorderSide(color: scheme.primary, width: 2),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: FluxoraRadius.fieldAll,
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: FluxoraRadius.fieldAll,
      borderSide: BorderSide(color: scheme.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: FluxoraRadius.fieldAll,
      borderSide: BorderSide(color: scheme.error, width: 2),
    ),
  );
  final menu = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    shadowColor: WidgetStatePropertyAll(scheme.shadow.withValues(alpha: .16)),
    elevation: const WidgetStatePropertyAll(FluxoraElevation.menu),
    padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: FluxoraRadius.menuAll, side: side),
    ),
  );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [
      ...base.extensions.values.where((e) => e is! FluxoraMaterial),
      material,
    ],
    cardTheme: base.cardTheme.copyWith(
      color: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      elevation: FluxoraElevation.resting,
      shape: RoundedRectangleBorder(
        borderRadius: FluxoraRadius.cardAll,
        side: side,
      ),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: FluxoraRadius.dialogAll,
        side: side,
      ),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      menuPadding: const EdgeInsets.all(6),
      shape: RoundedRectangleBorder(
        borderRadius: FluxoraRadius.menuAll,
        side: side,
      ),
    ),
    menuTheme: MenuThemeData(style: menu),
    dropdownMenuTheme: base.dropdownMenuTheme.copyWith(
      menuStyle: menu,
      inputDecorationTheme: field,
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: (base.menuButtonTheme.style ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: FluxoraRadius.listItemAll),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
      ),
    ),
    inputDecorationTheme: field,
    listTileTheme: base.listTileTheme.copyWith(
      shape: const RoundedRectangleBorder(
        borderRadius: FluxoraRadius.listItemAll,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: (base.segmentedButtonTheme.style ?? const ButtonStyle()).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.secondaryContainer
              : scheme.surfaceContainerLow,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurface.withValues(alpha: .38)
              : states.contains(WidgetState.selected)
              ? scheme.onSecondaryContainer
              : scheme.onSurfaceVariant,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.focused)
                ? scheme.primary
                : scheme.outlineVariant,
            width: states.contains(WidgetState.focused) ? 2 : 1,
          ),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: (base.filledButtonTheme.style ?? const ButtonStyle()).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : material.actionFill(scheme),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : material.onAction(scheme),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : BorderSide(color: scheme.onPrimary.withValues(alpha: .18)),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: (base.elevatedButtonTheme.style ?? const ButtonStyle()).copyWith(
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: base.snackBarTheme.copyWith(
      shape: RoundedRectangleBorder(
        borderRadius: FluxoraRadius.compactCardAll,
        side: BorderSide(color: scheme.onInverseSurface.withValues(alpha: .14)),
      ),
    ),
    tooltipTheme: base.tooltipTheme.copyWith(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: FluxoraRadius.tooltipAll,
        border: Border.all(
          color: scheme.onInverseSurface.withValues(alpha: .14),
        ),
      ),
    ),
  );
}

/// Maps the Aurora semantic set onto a Material `ColorScheme`.
///
/// Pure on purpose: the provider in `providers/state.dart` is a thin wrapper, so
/// tests can assert the **mapped** result — what widgets actually paint with —
/// instead of the raw token values.
///
/// Two modes, and the split is the whole point:
///
///  * **Brand** ([followSeed] false) — the canvas, the container ladder and the
///    two line roles are pinned to `FluxoraColorSet`, i.e. exactly the measured
///    Deep Space / Mist palette. `onSurface`, `onSurfaceVariant` and `primary`
///    stay seed-derived, which is why their contrast is measured against the
///    *overridden* surfaces rather than assumed from the seed.
///  * **Follow the seed** ([followSeed] true) — the seed's own scheme is used
///    wholesale, with only the error pair pinned. This is what "complete
///    Material You" means: every neutral carries the seed's hue and every tonal
///    step is the one Material derived, so picking a colour actually re-themes
///    the app instead of recolouring a few buttons.
///
/// The app is ready for the second mode: outside this file there are **zero**
/// reads of `FluxoraColors.dark` / `.light`, and 563 `colorScheme.` reads — the
/// UI is theme-driven, and `FluxoraColorSet` is only used for semantic status
/// colours (success / warning / error / info), which must not follow the theme.
ColorScheme fluxoraSchemeFromSeed({
  required Brightness brightness,
  required Color seed,
  required DynamicSchemeVariant variant,
  bool followSeed = false,
}) {
  final fluxora = FluxoraColorSet.of(brightness);
  final seeded = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: variant,
  );

  // Status. `ColorScheme.fromSeed` derives its own error tone (#BA1A1A in
  // light) which is **not** the semantic red the rest of the app means
  // (#B3261E), so error states driven by `colorScheme.error` and error states
  // driven by `FluxoraColorSet.error` were two different reds. Pin both error
  // roles in *both* modes — a red seed must not turn "failed" into something
  // that reads as the accent colour.
  if (followSeed) {
    return seeded.copyWith(error: fluxora.error, onError: fluxora.onError);
  }

  return seeded.copyWith(
    primary: seed == FluxoraColors.brandSeed ? fluxora.primary : null,
    onPrimary: seed == FluxoraColors.brandSeed ? fluxora.onPrimary : null,
    primaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.primaryContainer
        : null,
    onPrimaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.onPrimaryContainer
        : null,
    secondary: seed == FluxoraColors.brandSeed ? fluxora.secondary : null,
    onSecondary: seed == FluxoraColors.brandSeed ? fluxora.onSecondary : null,
    secondaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.secondaryContainer
        : null,
    onSecondaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.onSecondaryContainer
        : null,
    tertiary: seed == FluxoraColors.brandSeed ? fluxora.tertiary : null,
    onTertiary: seed == FluxoraColors.brandSeed ? fluxora.onTertiary : null,
    tertiaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.tertiaryContainer
        : null,
    onTertiaryContainer: seed == FluxoraColors.brandSeed
        ? fluxora.onTertiaryContainer
        : null,
    // Page canvas. The app shell paints `Material(color: colorScheme.surface)`
    // (`lib/pages/home.dart`), and `scaffoldBackgroundColor` also defaults to
    // `surface`, so the per-brightness Fluxora canvas belongs here.
    surface: fluxora.background,
    // Card / panel surfaces. `CommonCard` reads `surfaceContainerLow` (plain)
    // and `surfaceContainer` (filled), so both brightness ladders land here.
    surfaceContainerLowest: fluxora.surface,
    surfaceContainerLow: fluxora.surface,
    surfaceContainer: fluxora.surfaceContainer,
    surfaceContainerHigh: fluxora.surfaceContainerHigh,
    surfaceContainerHighest: fluxora.surfaceContainerHighest,
    onSurface: fluxora.onSurface,
    // Lines.
    outline: fluxora.outline,
    outlineVariant: fluxora.outlineVariant,
    // `errorContainer` / `onErrorContainer` have no token counterpart yet, so
    // they stay seed-derived (tracked as 01-B2 follow-up).
    error: fluxora.error,
    onError: fluxora.onError,
  );
}

/// Resting border of an outlined field.
///
/// `outline` / `outlineVariant` are frozen **Lines** roles: measured against the
/// canvas they are 1.80:1 (dark) and 1.40:1 (light), and the field border used
/// to be those values at 45–75 % alpha, i.e. 1.13:1 / 1.30:1 composited — an
/// input whose edge you cannot see. WCAG 1.4.11 wants 3:1 for a *necessary*
/// component boundary.
///
/// `onSurfaceVariant` at 60 % composites to 4.62:1 (dark) and 3.12:1 (light)
/// over the canvas, without touching the palette or inventing a new token.
Color fluxoraFieldBorder(ColorScheme scheme) =>
    scheme.onSurfaceVariant.withValues(alpha: 0.6);
