import 'package:fluxora/common/common.dart';
import 'package:flutter/material.dart';

/// A shared surface for related icon actions, with individual focus and hit areas.
class FluxoraActionCapsule extends StatefulWidget {
  const FluxoraActionCapsule({super.key, required this.children});

  final List<Widget> children;

  static Rect? globalBoundsOf(BuildContext context) {
    final state = context.findAncestorStateOfType<_FluxoraActionCapsuleState>();
    final box = state?.context.findRenderObject() as RenderBox?;
    return box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  /// Keep the original hit areas in layout while its surface becomes a menu.
  static VoidCallback coverForPopup(BuildContext context) {
    final state = context.findAncestorStateOfType<_FluxoraActionCapsuleState>();
    state?._setCovered(true);
    return () => state?._setCovered(false);
  }

  @override
  State<FluxoraActionCapsule> createState() => _FluxoraActionCapsuleState();
}

class _FluxoraActionCapsuleState extends State<FluxoraActionCapsule> {
  bool _covered = false;

  void _setCovered(bool value) {
    if (mounted && _covered != value) setState(() => _covered = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final material = FluxoraMaterial.of(context);
    final motion = FluxoraMotion.ofContext(context);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      visualDensity: VisualDensity.standard,
      padding: const WidgetStatePropertyAll(EdgeInsets.all(12)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      side: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.focused)
            ? BorderSide(color: colors.primary, width: 2)
            : BorderSide.none;
      }),
      animationDuration: motion.fast,
    );
    return ExcludeFocus(
      excluding: _covered,
      child: ExcludeSemantics(
        excluding: _covered,
        child: IgnorePointer(
          ignoring: _covered,
          child: Opacity(
            opacity: _covered ? 0 : 1,
            child: Material(
              color: material.fill(colors),
              shape: StadiumBorder(
                side: BorderSide(color: material.border(colors)),
              ),
              child: IconButtonTheme(
                data: IconButtonThemeData(
                  style:
                      (IconButtonTheme.of(context).style ?? const ButtonStyle())
                          .merge(style),
                ),
                child: FocusTraversalGroup(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: widget.children,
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
