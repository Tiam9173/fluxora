import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'traffic_detail.dart';

class TrafficUsage extends ConsumerWidget {
  const TrafficUsage({super.key});

  Widget _total(
    BuildContext context,
    String label,
    IconData icon,
    TrafficValue value,
  ) {
    return Expanded(
      child: Tooltip(
        message: '$label · ${value.value} B',
        child: FittedBox(
          alignment: AlignmentDirectional.centerStart,
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: context.colorScheme.primary),
              const SizedBox(width: FluxoraSpacing.xs),
              Text(
                formatTrafficBytes(value.value),
                semanticsLabel: '$label: ${formatTrafficBytes(value.value)}',
                style: FluxoraTypography.numericBody.copyWith(
                  color: context.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = ref.watch(totalTrafficProvider);
    return ValueListenableBuilder<TrafficBytes?>(
      valueListenable: trafficSessionCounter,
      builder: (context, session, _) => _card(
        context,
        session == null
            ? fallback
            : Traffic(up: session.up, down: session.down),
      ),
    );
  }

  Widget _card(BuildContext context, Traffic traffic) {
    return SizedBox(
      height: getWidgetHeight(2),
      child: CommonCard(
        tint: context.colorScheme.tertiary,
        info: Info(
          label: appLocalizations.trafficUsage,
          iconData: Icons.data_usage_rounded,
        ),
        onPressed: showTrafficDetailDialog,
        child: Padding(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: LayoutBuilder(
            builder: (context, box) {
              final compact = box.maxHeight < 115;
              final total = Tooltip(
                message: '${traffic.up.value + traffic.down.value} B',
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    formatTrafficBytes(traffic.up.value + traffic.down.value),
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
              final directions = [
                _total(
                  context,
                  appLocalizations.upload,
                  Icons.arrow_upward_rounded,
                  traffic.up,
                ),
                const SizedBox(width: 12),
                _total(
                  context,
                  appLocalizations.download,
                  Icons.arrow_downward_rounded,
                  traffic.down,
                ),
              ];
              // A one-row dashboard tile cannot fit two vertical metric rows.
              if (box.maxHeight < 72) {
                return Row(
                  children: [
                    Expanded(child: total),
                    const SizedBox(width: 12),
                    ...directions,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!compact)
                          Text(
                            Localizations.localeOf(context).languageCode == 'zh'
                                ? '本次 · 总流量'
                                : 'Session · total',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        Flexible(child: total),
                      ],
                    ),
                  ),
                  Expanded(flex: 4, child: Row(children: directions)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
