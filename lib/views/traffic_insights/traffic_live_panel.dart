import 'package:fluxora/common/app_localizations.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_live.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';

/// Subscribes only while visible; it does not poll Core or write history.
class TrafficLivePanel extends ConsumerStatefulWidget {
  final TrafficBytes? session;
  final bool upload, download, active;
  final Color upColor, downColor;
  final Widget legend;
  final VoidCallback? onReset;
  final DateTime Function() now;
  const TrafficLivePanel({
    super.key,
    this.session,
    required this.upload,
    required this.download,
    required this.active,
    required this.upColor,
    required this.downColor,
    required this.legend,
    required this.now,
    this.onReset,
  });

  @override
  ConsumerState<TrafficLivePanel> createState() => _TrafficLivePanelState();
}

class _TrafficLivePanelState extends ConsumerState<TrafficLivePanel> {
  final _window = TrafficLiveWindow();

  @override
  Widget build(BuildContext context) {
    final elapsed = ref.watch(runTimeProvider);
    final source = ref.watch(trafficsProvider).list;
    final total = ref.watch(totalTrafficProvider);
    final now = widget.now();
    final samples = _window.update(source, elapsed, now);
    final current = widget.active
        ? TrafficLiveWindow.current(samples, now)
        : null;
    final stopped = elapsed == null;
    final waiting = !stopped && current == null;
    final status = stopped
        ? context.l10n.connectionDisconnected
        : waiting
        ? context.l10n.uiWaitingForSamples
        : context.l10n.uiLiveSpeed;
    final session =
        widget.session ??
        (stopped ? null : TrafficBytes(total.up.value, total.down.value));
    final seconds = (elapsed ?? 0) ~/ 1000;
    final duration =
        '${(seconds ~/ 3600).toString().padLeft(2, '0')}:'
        '${(seconds ~/ 60 % 60).toString().padLeft(2, '0')}:'
        '${(seconds % 60).toString().padLeft(2, '0')}';
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(
                Icons.circle,
                size: 7,
                color: stopped || waiting ? scheme.outline : widget.upColor,
              ),
              const SizedBox(width: 8),
              Text(status, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final vertical =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 260;
            final rates = [
              _rate(
                context.l10n.upload,
                stopped ? 0 : current?.up.value,
                widget.upColor,
                Icons.north_rounded,
              ),
              _rate(
                context.l10n.download,
                stopped ? 0 : current?.down.value,
                widget.downColor,
                Icons.south_rounded,
              ),
            ];
            return vertical
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [rates[0], const SizedBox(height: 10), rates[1]],
                  )
                : Row(
                    children: [
                      Expanded(child: rates[0]),
                      const SizedBox(width: 10),
                      Expanded(child: rates[1]),
                    ],
                  );
          },
        ),
        const SizedBox(height: 12),
        FluxoraCard(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.uiSpeedTrend,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  widget.legend,
                ],
              ),
              const SizedBox(height: 8),
              TrafficRateChart(
                samples: samples,
                now: now,
                upload: widget.upload,
                download: widget.download,
                upColor: widget.upColor,
                downColor: widget.downColor,
                emptyLabel: stopped ? context.l10n.uiNoLiveTraffic : status,
              ),
              const SizedBox(height: 18),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: .4),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _foot(
                    Icons.swap_vert_rounded,
                    context.l10n.uiSessionTotal2,
                    session == null ? '—' : formatTrafficBytes(session.total),
                  ),
                  _foot(
                    Icons.timer_outlined,
                    context.l10n.connectionDuration,
                    stopped ? '—' : duration,
                  ),
                  if (widget.onReset != null)
                    TextButton(
                      onPressed: widget.onReset,
                      child: Text(context.l10n.uiResetSession),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rate(
    String label,
    int? bytes,
    Color color,
    IconData icon,
  ) => FluxoraCard(
    tint: color,
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            bytes == null ? '—' : '${formatTrafficBytes(bytes)}/s',
            semanticsLabel:
                '$label ${bytes == null ? '—' : '${formatTrafficBytes(bytes)}/s'}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _foot(IconData icon, String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class TrafficRateChart extends StatelessWidget {
  final List<Traffic> samples;
  final DateTime now;
  final bool upload, download;
  final Color upColor, downColor;
  final String emptyLabel;
  const TrafficRateChart({
    super.key,
    required this.samples,
    required this.now,
    required this.upload,
    required this.download,
    required this.upColor,
    required this.downColor,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    var peak = 0;
    for (final s in samples) {
      peak = math.max(
        peak,
        math.max(upload ? s.up.value : 0, download ? s.down.value : 0),
      );
    }
    final current = TrafficLiveWindow.current(samples, now);
    final label = current == null
        ? emptyLabel
        : '↑ ${formatTrafficBytes(current.up.value)}/s · ↓ ${formatTrafficBytes(current.down.value)}/s';
    return Semantics(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${formatTrafficBytes(peak)}/s',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 164,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _Rates(
                  samples,
                  now.millisecondsSinceEpoch,
                  upload,
                  download,
                  upColor,
                  downColor,
                  Theme.of(context).colorScheme.outlineVariant,
                  Directionality.of(context) == TextDirection.rtl,
                  math.max(1, peak),
                ),
                child: samples.isEmpty ? Center(child: Text(emptyLabel)) : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  context.l10n.uiSAgo,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  context.l10n.uiNow,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Rates extends CustomPainter {
  final List<Traffic> samples;
  final int now, peak;
  final bool up, down, rtl;
  final Color upColor, downColor, line;
  _Rates(
    this.samples,
    this.now,
    this.up,
    this.down,
    this.upColor,
    this.downColor,
    this.line,
    this.rtl,
    this.peak,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - 2;
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()..color = line.withValues(alpha: .45),
    );
    void series(bool upload, Color color) {
      var segment = <Offset>[];
      void flush() {
        if (segment.isEmpty) return;
        final path = Path()..moveTo(segment.first.dx, segment.first.dy);
        for (var i = 1; i < segment.length; i++) {
          final a = segment[i - 1], b = segment[i];
          // One measured sample per vertex; interpolation never overshoots it.
          final dx = (b.dx - a.dx) / 3;
          final before = segment[math.max(0, i - 2)];
          final after = segment[math.min(segment.length - 1, i + 1)];
          double slope(Offset from, Offset to) =>
              to.dx == from.dx ? 0 : (to.dy - from.dy) / (to.dx - from.dx);
          final low = math.min(a.dy, b.dy), high = math.max(a.dy, b.dy);
          path.cubicTo(
            a.dx + dx,
            (a.dy + slope(before, b) * dx).clamp(low, high),
            b.dx - dx,
            (b.dy - slope(a, after) * dx).clamp(low, high),
            b.dx,
            b.dy,
          );
        }
        final fill = Path.from(path)
          ..lineTo(segment.last.dx, base)
          ..lineTo(segment.first.dx, base)
          ..close();
        canvas.drawPath(
          fill,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: .28),
                color.withValues(alpha: .02),
              ],
            ).createShader(Offset.zero & size),
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(segment.last, 2.5, Paint()..color = color);
        segment = [];
      }

      for (var i = 0; i < samples.length; i++) {
        if (i > 0 &&
            samples[i].id - samples[i - 1].id > TrafficLiveWindow.staleMs) {
          flush();
        }
        final sample = samples[i];
        var x =
            (1 - (now - sample.id) / TrafficLiveWindow.windowMs) * size.width;
        if (rtl) x = size.width - x;
        segment.add(
          Offset(
            x.clamp(0, size.width),
            base -
                (upload ? sample.up.value : sample.down.value) /
                    peak *
                    (base - 8),
          ),
        );
      }
      flush();
    }

    if (down) series(false, downColor);
    if (up) series(true, upColor);
  }

  @override
  bool shouldRepaint(covariant _Rates old) =>
      old.samples != samples ||
      old.now != now ||
      old.up != up ||
      old.down != down ||
      old.rtl != rtl ||
      old.upColor != upColor ||
      old.downColor != downColor ||
      old.line != line ||
      old.peak != peak;
}
