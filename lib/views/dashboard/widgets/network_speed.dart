import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'speed_test_card.dart';

class NetworkSpeed extends ConsumerWidget {
  const NetworkSpeed({super.key, this.compact = false});

  final bool compact;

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

  static Traffic _getLastTraffic(List<Traffic> traffics) {
    if (traffics.isEmpty) return Traffic();
    return traffics.last;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: getWidgetHeight(compact ? 1 : 1.5),
      child: FluxoraCard(
        tint: context.colorScheme.secondary,
        onTap: () {
          showDialog(context: context, builder: (_) => const SpeedTestCard());
        },
        info: Info(
          label: appLocalizations.networkSpeed,
          iconData: Icons.speed_sharp,
        ),
        child: RepaintBoundary(
          child: ValueListenableBuilder<int>(
            valueListenable: TickerMode.valuesOf(context).enabled
                ? dashboardRefreshManager.tick1s
                : dashboardRefreshManager.paused,
            builder: (_, _, _) {
              final traffics = ref.read(trafficsProvider).list;
              final points = _getPoints(traffics);
              final last = _getLastTraffic(traffics);
              return LayoutBuilder(
                builder: (context, box) {
                  final horizontal = box.maxWidth >= 260;
                  final dense = compact || box.maxHeight < 100;
                  final rateHeight = MediaQuery.textScalerOf(
                    context,
                  ).scale(dense ? 16 : 20);
                  final ratesHeight = rateHeight * (horizontal ? 1 : 2);
                  final showChart =
                      traffics.isNotEmpty && box.maxHeight >= ratesHeight + 32;
                  Widget rate(FluxoraSpeedGaugeMode mode) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: FluxoraSpeedGauge(
                      mode: mode,
                      compact: dense,
                      download: traffics.isEmpty ? null : last.down.value,
                      upload: traffics.isEmpty ? null : last.up.value,
                      state: traffics.isEmpty
                          ? FluxoraSpeedGaugeState.zero
                          : null,
                    ),
                  );
                  final down = rate(FluxoraSpeedGaugeMode.download);
                  final up = rate(FluxoraSpeedGaugeMode.upload);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        flex: 0,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: SizedBox(
                            height: ratesHeight.clamp(
                              0,
                              (box.maxHeight - 8).clamp(0, double.infinity),
                            ),
                            child: horizontal
                                ? Row(
                                    children: [
                                      Expanded(child: down),
                                      const SizedBox(width: 12),
                                      Expanded(child: up),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: down),
                                      Expanded(child: up),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      if (showChart)
                        Expanded(
                          child: LineChart(
                            gradient: true,
                            color: primaryColor,
                            points: points,
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
