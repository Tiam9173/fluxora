import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('hero and selected controls retain text contrast $brightness', () {
      final scheme = fluxoraSchemeFromSeed(
        brightness: brightness,
        seed: FluxoraColors.brandSeed,
        variant: DynamicSchemeVariant.tonalSpot,
      );
      const material = FluxoraMaterial(style: FluxoraSurfaceStyle.hybrid);
      final foreground = brightness == Brightness.dark
          ? scheme.onSurface
          : scheme.onSurfaceVariant;
      final surfaces = [
        for (final background
            in material.panelGradient(scheme, accented: true).colors)
          (
            foreground,
            Color.alphaBlend(
              material.panelLight(scheme).colors.first,
              background,
            ),
          ),
        (material.onAction(scheme), material.actionFill(scheme)),
        (
          material.onSelection(scheme),
          Color.alphaBlend(
            material.selectionFill(scheme),
            scheme.surfaceContainer,
          ),
        ),
      ];
      for (final (text, background) in surfaces) {
        final a = text.computeLuminance(), b = background.computeLuminance();
        expect(
          (math.max(a, b) + .05) / (math.min(a, b) + .05),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  }
}
