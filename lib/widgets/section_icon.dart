import 'package:fluxora/common/tokens/fluxora_radius.dart';
import 'package:flutter/material.dart';

/// A decorative entry icon. Its row supplies the label and the touch target.
class SectionIcon extends StatelessWidget {
  const SectionIcon(this.icon, {super.key, this.color, this.size = 36})
    : child = null;

  const SectionIcon.child(this.child, {super.key, this.color, this.size = 36})
    : icon = null;

  final IconData? icon;
  final Widget? child;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final accent = color ?? scheme.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(FluxoraRadius.md * size / 36),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: dark ? .20 : .14),
              accent.withValues(alpha: dark ? .08 : .05),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: .16), width: .7),
        ),
        child: IconTheme(
          data: IconThemeData(size: 21 * size / 36, color: accent),
          child: child ?? Icon(icon),
        ),
      ),
    );
  }
}
