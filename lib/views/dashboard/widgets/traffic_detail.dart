import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';

Future<void> showTrafficDetailDialog() async {
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.dialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040, maxHeight: 880),
        child: const TrafficInsightsView(),
      ),
    ),
  );
}
