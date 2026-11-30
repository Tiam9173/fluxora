import 'speed_test_card.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sparkline-only variant of the network speed card.
///
/// The 1-row card has roughly 32px of body height once the header is drawn, so
/// there is no room for a numeric read-out here — the full-width
/// [NetworkSpeed] card carries [FluxoraSpeedGauge]. This card only adopts the
/// Fluxora surface.
class NetworkSpeedSmall extends ConsumerWidget {
  const NetworkSpeedSmall({super.key});

  // Cache as const
  static const _initPoints = [Point(0, 0), Point(1, 0)];

  static List<Point> _getPoints(List<Traffic> traffics) {
    if (traffics.isEmpty) return _initPoints;

    // Pre-allocate array capacity
    final totalLength = traffics.length + _initPoints.length;
    final result = List<Point>.filled(totalLength, Point(0, 0));

    // Assign init points
    result[0] = _initPoints[0];
    result[1] = _initPoints[1];

    // Assign traffic points
    for (int i = 0; i < traffics.length; i++) {
      result[i + 2] = Point((i + 2).toDouble(), traffics[i].speed.toDouble());
    }

    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return RepaintBoundary(
      child: SizedBox(
        height: getWidgetHeight(1),
        child: FluxoraCard(
          tint: context.colorScheme.secondary,
          onTap: () {
            showDialog(context: context, builder: (_) => const SpeedTestCard());
          },
          info: Info(
            label: appLocalizations.networkSpeed,
            iconData: Icons.speed_sharp,
          ),
          child: ValueListenableBuilder<int>(
            valueListenable: TickerMode.valuesOf(context).enabled
                ? dashboardRefreshManager.tick1s
                : dashboardRefreshManager.paused,
            builder: (_, _, _) {
              final traffics = ref.read(trafficsProvider).list;
              final points = _getPoints(traffics);
              return Padding(
                padding: const EdgeInsets.only(
                  top: 16,
                  left: 0,
                  right: 0,
                  bottom: 0,
                ),
                child: LineChart(
                  gradient: true,
                  color: primaryColor,
                  points: points,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
