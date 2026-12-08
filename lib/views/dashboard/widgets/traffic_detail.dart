import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';

Route<void>? _trafficPageRoute;

/// One dismissible card over the dashboard, with nested views kept inside it.
Future<void> showTrafficDetailDialog({
  BuildContext? context,
  TrafficRepository? repository,
}) async {
  context ??= globalState.navigatorKey.currentContext;
  if (context == null ||
      !context.mounted ||
      _trafficPageRoute?.isActive == true) {
    return;
  }
  final motion = FluxoraMotion.ofContext(context);
  final route = RawDialogRoute<void>(
    settings: const RouteSettings(name: '/traffic-usage'),
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: .32),
    transitionDuration: motion.base,
    pageBuilder: (context, _, _) => TrafficInsightsCard(repository: repository),
    transitionBuilder: (context, animation, _, child) => motion.reduceMotion
        ? child
        : FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: .97, end: 1).animate(
                CurvedAnimation(parent: animation, curve: FluxoraMotion.enter),
              ),
              child: child,
            ),
          ),
  );
  _trafficPageRoute = route;
  try {
    await Navigator.of(context).push<void>(route);
  } finally {
    if (identical(_trafficPageRoute, route)) _trafficPageRoute = null;
  }
}

class TrafficInsightsCard extends StatelessWidget {
  final TrafficRepository? repository;
  const TrafficInsightsCard({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final compact = media.size.width < 600;
    return SafeArea(
      child: Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 32,
          vertical: compact ? 20 : 32,
        ),
        constraints: const BoxConstraints(maxWidth: 1040),
        child: SizedBox(
          key: const ValueKey('traffic-insights-card'),
          width: 1040,
          height: (media.size.height * .88).clamp(0, compact ? 820 : 640),
          child: FluxoraCard(
            padding: EdgeInsets.zero,
            radius: FluxoraRadius.dialog,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(FluxoraRadius.dialog),
              child: TrafficInsightsView(repository: repository),
            ),
          ),
        ),
      ),
    );
  }
}
