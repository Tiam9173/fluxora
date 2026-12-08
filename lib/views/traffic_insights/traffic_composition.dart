import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';

/// Monthly composition and lifetime summary use the same integer byte totals.
class TrafficComposition extends StatelessWidget {
  final TrafficBytes? bytes;
  final bool lifetime;
  final Color upColor, downColor;
  const TrafficComposition({
    super.key,
    required this.bytes,
    required this.lifetime,
    required this.upColor,
    required this.downColor,
  });

  @override
  Widget build(BuildContext context) {
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final theme = Theme.of(context);
    final total = bytes?.total ?? 0;
    final ratio = total > 0 ? bytes!.down / total : 0.0;
    final percent = total > 0 ? '${(ratio * 100).toStringAsFixed(1)}%' : '—';
    Widget metric(String title, int? value, IconData icon, Color color) => Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value == null ? '—' : formatTrafficBytes(value),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final directions = Column(
      children: [
        metric(zh ? '上传' : 'Upload', bytes?.up, Icons.north_rounded, upColor),
        const SizedBox(height: 16),
        metric(
          zh ? '下载' : 'Download',
          bytes?.down,
          Icons.south_rounded,
          downColor,
        ),
        if (!lifetime) ...[
          const SizedBox(height: 16),
          metric(
            zh ? '总量' : 'Total',
            bytes?.total,
            Icons.swap_vert_rounded,
            theme.colorScheme.primary,
          ),
        ],
      ],
    );
    Widget ring(double dimension) => Semantics(
      label: '${zh ? '下载占比' : 'Download share'} $percent',
      child: SizedBox.square(
        dimension: dimension,
        child: CustomPaint(
          painter: _Share(
            ratio,
            total > 0,
            upColor,
            downColor,
            theme.colorScheme.outlineVariant.withValues(alpha: .4),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  zh ? '下载占比' : 'Download',
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  percent,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return FluxoraCard(
      tint: lifetime ? downColor : null,
      padding: const EdgeInsets.all(20),
      child: lifetime
          ? LayoutBuilder(
              builder: (context, box) {
                final headline = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zh ? '累计总流量' : 'Lifetime traffic',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        bytes == null ? '—' : formatTrafficBytes(total),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                );
                final wide =
                    box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                    520;
                final strip = ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: total == 0
                          ? [
                              Expanded(
                                child: ColoredBox(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                            ]
                          : [
                              if (bytes!.up > 0)
                                Expanded(
                                  flex: bytes!.up,
                                  child: ColoredBox(color: upColor),
                                ),
                              if (bytes!.down > 0)
                                Expanded(
                                  flex: bytes!.down,
                                  child: ColoredBox(color: downColor),
                                ),
                            ],
                    ),
                  ),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (wide)
                      Row(
                        children: [
                          Expanded(flex: 3, child: headline),
                          const SizedBox(width: 24),
                          Expanded(
                            child: metric(
                              zh ? '上传' : 'Upload',
                              bytes?.up,
                              Icons.north_rounded,
                              upColor,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: metric(
                              zh ? '下载' : 'Download',
                              bytes?.down,
                              Icons.south_rounded,
                              downColor,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      headline,
                      const SizedBox(height: 18),
                      directions,
                    ],
                    const SizedBox(height: 16),
                    strip,
                  ],
                );
              },
            )
          : LayoutBuilder(
              builder: (context, box) {
                final scale = MediaQuery.textScalerOf(context).scale(1);
                final width = box.maxWidth / scale;
                if (width < 260) {
                  return Column(
                    children: [
                      ring(math.min(box.maxWidth, 140 * scale)),
                      const SizedBox(height: 20),
                      directions,
                    ],
                  );
                }
                if (width >= 700) {
                  return Row(
                    children: [
                      Expanded(
                        child: metric(
                          zh ? '上传' : 'Upload',
                          bytes?.up,
                          Icons.north_rounded,
                          upColor,
                        ),
                      ),
                      Expanded(
                        child: metric(
                          zh ? '下载' : 'Download',
                          bytes?.down,
                          Icons.south_rounded,
                          downColor,
                        ),
                      ),
                      Expanded(
                        child: metric(
                          zh ? '总量' : 'Total',
                          bytes?.total,
                          Icons.swap_vert_rounded,
                          theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 20),
                      ring(100 * scale),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: directions),
                    const SizedBox(width: 20),
                    ring(140 * scale),
                  ],
                );
              },
            ),
    );
  }
}

class _Share extends CustomPainter {
  final double ratio;
  final bool hasBytes;
  final Color up, down, track;
  _Share(this.ratio, this.hasBytes, this.up, this.down, this.track);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(9);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawArc(rect, 0, math.pi * 2, false, brush..color = track);
    if (!hasBytes) return;
    final sweep = ratio * math.pi * 2;
    final gap = ratio > 0 && ratio < 1 ? .045 : 0.0;
    if (ratio > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + gap / 2,
        math.max(0, sweep - gap),
        false,
        brush..color = down,
      );
    }
    if (ratio < 1) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + sweep + gap / 2,
        math.max(0, math.pi * 2 - sweep - gap),
        false,
        brush..color = up,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Share old) =>
      old.ratio != ratio ||
      old.hasBytes != hasBytes ||
      old.up != up ||
      old.down != down ||
      old.track != track;
}
