import 'package:fluxora/widgets/section_icon.dart';
import 'package:flutter/material.dart';

/// Decorative icons share the row's label and never add a second touch target.
class CoreConfigIcon extends StatelessWidget {
  const CoreConfigIcon(this.icon, {super.key, this.alternate = false})
    : child = null;
  const CoreConfigIcon.child(this.child, {super.key, this.alternate = false})
    : icon = null;

  static const general = CoreConfigIcon(Icons.tune_rounded);
  static const network = CoreConfigIcon(Icons.hub_outlined);
  static const dns = CoreConfigIcon(Icons.travel_explore_rounded);
  static const ntp = CoreConfigIcon(Icons.update_rounded, alternate: true);
  static const hosts = CoreConfigIcon(Icons.account_tree_outlined);
  static const sniffer = CoreConfigIcon(Icons.radar_rounded, alternate: true);
  static const tunnel = CoreConfigIcon(Icons.alt_route_rounded);
  static const experimental = CoreConfigIcon(
    Icons.science_outlined,
    alternate: true,
  );

  final IconData? icon;
  final Widget? child;
  final bool alternate;

  @override
  Widget build(BuildContext context) {
    return SectionIcon.child(
      child ?? Icon(icon),
      color: alternate ? Theme.of(context).colorScheme.tertiary : null,
    );
  }
}
