import 'package:flutter/material.dart';
import 'package:fluxora/common/tokens/fluxora_motion.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';

Route<void>? _trafficPageRoute;

/// Retains the dashboard's public entry point while opening a full page.
Future<void> showTrafficDetailDialog() async {
  final context = globalState.navigatorKey.currentContext;
  if (context == null ||
      !context.mounted ||
      _trafficPageRoute?.isActive == true) {
    return;
  }
  final route = _TrafficUsageRoute(FluxoraMotion.ofContext(context));
  _trafficPageRoute = route;
  try {
    await Navigator.of(context).push<void>(route);
  } finally {
    if (identical(_trafficPageRoute, route)) _trafficPageRoute = null;
  }
}

class _TrafficUsageRoute extends MaterialPageRoute<void> {
  final FluxoraMotionSet motion;
  _TrafficUsageRoute(this.motion)
    : super(
        settings: const RouteSettings(name: '/traffic-usage'),
        builder: (_) => const TrafficInsightsView(),
      );
  @override
  Duration get transitionDuration => motion.base;
  @override
  Duration get reverseTransitionDuration => motion.fast;
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => motion.reduceMotion
      ? child
      : super.buildTransitions(context, animation, secondaryAnimation, child);
}
