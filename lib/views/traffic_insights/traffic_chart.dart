import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:intl/intl.dart' as intl;

List<TrafficPoint> trafficChartPoints(List<TrafficPoint> source) {
  if (source.length <= 60) return source;
  final step = (source.length / 60).ceil();
  return [
    for (var start = 0; start < source.length; start += step)
      TrafficPoint(
        '${source[start].label} – ${source[math.min(start + step, source.length) - 1].label}',
        source
            .skip(start)
            .take(step)
            .fold<TrafficBytes?>(
              null,
              (sum, p) => p.bytes == null
                  ? sum
                  : (sum ?? const TrafficBytes()) + p.bytes!,
            ),
        partial: source
            .skip(start)
            .take(step)
            .any((p) => p.partial || p.bytes == null),
      ),
  ];
}

/// Bounded byte chart; no interpolation, generated values or rate integration.
class TrafficChart extends StatefulWidget {
  final List<TrafficPoint> points;
  final bool upload, download, stacked;
  final Color upColor, downColor;
  final String emptyLabel;
  final double plotHeight;
  const TrafficChart({
    super.key,
    required this.points,
    required this.upload,
    required this.download,
    required this.upColor,
    required this.downColor,
    required this.emptyLabel,
    this.stacked = false,
    this.plotHeight = 154,
  });
  @override
  State<TrafficChart> createState() => _TrafficChartState();
}

class _TrafficChartState extends State<TrafficChart> {
  int? _selected;
  bool _focused = false;
  late List<TrafficPoint> points = trafficChartPoints(widget.points);

  @override
  void didUpdateWidget(covariant TrafficChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      points = trafficChartPoints(widget.points);
      _selected = null;
    }
  }

  void _choose(double x, double width) {
    if (points.isEmpty || width <= 0) return;
    if (Directionality.of(context) == TextDirection.rtl) x = width - x;
    final next = (x / width * points.length).floor().clamp(
      0,
      points.length - 1,
    );
    if (_selected != next) setState(() => _selected = next);
  }

  @override
  Widget build(BuildContext context) {
    final data = points;
    final chosen = _selected == null || _selected! >= data.length
        ? null
        : data[_selected!];
    final label = chosen == null
        ? ''
        : '${chosen.label}  ↑ ${chosen.bytes == null ? '—' : '${formatTrafficBytes(chosen.bytes!.up)} (${chosen.bytes!.up} B)'}  ↓ ${chosen.bytes == null ? '—' : '${formatTrafficBytes(chosen.bytes!.down)} (${chosen.bytes!.down} B)'}${chosen.partial ? (Localizations.localeOf(context).languageCode == 'zh' ? ' · 部分记录' : ' · Partial') : ''}';
    final visibleLabel = chosen == null
        ? ''
        : '${chosen.label}  ↑ ${chosen.bytes == null ? '—' : formatTrafficBytes(chosen.bytes!.up)}  ↓ ${chosen.bytes == null ? '—' : formatTrafficBytes(chosen.bytes!.down)}${chosen.partial ? (Localizations.localeOf(context).languageCode == 'zh' ? ' · 部分记录' : ' · Partial') : ''}';
    var maximum = 0;
    for (final p in data) {
      maximum = math.max(
        maximum,
        widget.stacked
            ? (widget.upload ? p.bytes?.up ?? 0 : 0) +
                  (widget.download ? p.bytes?.down ?? 0 : 0)
            : math.max(
                widget.upload ? p.bytes?.up ?? 0 : 0,
                widget.download ? p.bytes?.down ?? 0 : 0,
              ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          formatTrafficBytes(maximum),
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 8),
        Focus(
          onFocusChange: (v) => setState(() => _focused = v),
          onKeyEvent: (_, event) {
            if (event is! KeyDownEvent || data.isEmpty) {
              return KeyEventResult.ignored;
            }
            var d = event.logicalKey == LogicalKeyboardKey.arrowRight
                ? 1
                : event.logicalKey == LogicalKeyboardKey.arrowLeft
                ? -1
                : 0;
            if (d == 0) return KeyEventResult.ignored;
            if (Directionality.of(context) == TextDirection.rtl) d = -d;
            setState(
              () =>
                  _selected = ((_selected ?? -1) + d).clamp(0, data.length - 1),
            );
            return KeyEventResult.handled;
          },
          child: Semantics(
            label: label.isEmpty
                ? (data.any((p) => p.bytes != null)
                      ? (Localizations.localeOf(context).languageCode == 'zh'
                            ? '流量趋势，可用左右方向键选择'
                            : 'Traffic trend. Use left and right arrows to select.')
                      : widget.emptyLabel)
                : label,
            liveRegion: chosen != null,
            child: SizedBox(
              height: widget.plotHeight,
              child: LayoutBuilder(
                builder: (context, box) => MouseRegion(
                  onHover: (e) => _choose(e.localPosition.dx, box.maxWidth),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (e) => _choose(e.localPosition.dx, box.maxWidth),
                    onHorizontalDragUpdate: (e) =>
                        _choose(e.localPosition.dx, box.maxWidth),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _Bars(
                          data,
                          widget.upload,
                          widget.download,
                          widget.upColor,
                          widget.downColor,
                          Theme.of(context).colorScheme.outlineVariant,
                          _selected,
                          _focused,
                          Directionality.of(context) == TextDirection.rtl,
                          widget.stacked,
                        ),
                        child: data.any((p) => p.bytes != null)
                            ? null
                            : Center(child: Text(widget.emptyLabel)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (chosen != null)
          Tooltip(
            message: label,
            child: Text(
              visibleLabel,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              final week =
                  data.length == 7 &&
                  data.every((p) => DateTime.tryParse(p.label) != null);
              final fullWeek =
                  week &&
                  box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                      240;
              final indices = fullWeek
                  ? List.generate(7, (i) => i)
                  : data.length <= 1
                  ? [0]
                  : [0, data.length - 1];
              return Row(
                children: [
                  for (final (position, index) in indices.indexed)
                    Expanded(
                      child: Text(
                        data.isEmpty
                            ? '—'
                            : fullWeek
                            ? intl.DateFormat.E(
                                Localizations.localeOf(context).toString(),
                              ).format(DateTime.parse(data[index].label))
                            : data[index].label,
                        textAlign: fullWeek
                            ? TextAlign.center
                            : position == 0
                            ? TextAlign.start
                            : TextAlign.end,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Bars extends CustomPainter {
  final List<TrafficPoint> data;
  final bool up, down, focused, rtl, stacked;
  final Color upColor, downColor, lineColor;
  final int? selected;
  _Bars(
    this.data,
    this.up,
    this.down,
    this.upColor,
    this.downColor,
    this.lineColor,
    this.selected,
    this.focused,
    this.rtl,
    this.stacked,
  );
  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height - 2;
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = lineColor
        ..strokeWidth = 1,
    );
    if (focused) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
        Paint()
          ..color = upColor
          ..style = PaintingStyle.stroke,
      );
    }
    if (data.isEmpty) return;
    var peak = 1;
    for (final p in data) {
      peak = math.max(
        peak,
        stacked
            ? (up ? p.bytes?.up ?? 0 : 0) + (down ? p.bytes?.down ?? 0 : 0)
            : math.max(
                up ? p.bytes?.up ?? 0 : 0,
                down ? p.bytes?.down ?? 0 : 0,
              ),
      );
    }
    final step = size.width / data.length,
        width = math.min(12.0, size.width / data.length * .28);
    for (var i = 0; i < data.length; i++) {
      final position = rtl ? data.length - i - 1 : i;
      final b = data[i].bytes, x = step * (position + .5);
      if (selected == i) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(position * step, 0, step, baseline),
            const Radius.circular(6),
          ),
          Paint()..color = lineColor.withValues(alpha: .25),
        );
      }
      if (b == null) {
        canvas.drawCircle(
          Offset(x, baseline - 3),
          1.5,
          Paint()..color = lineColor,
        );
        continue;
      }
      if (stacked) {
        final barWidth = math.min(28.0, step * .56);
        final upHeight = (up ? b.up : 0) / peak * (baseline - 12);
        final downHeight = (down ? b.down : 0) / peak * (baseline - 12);
        if (upHeight + downHeight > 0) {
          canvas.save();
          canvas.clipRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                x - barWidth / 2,
                baseline - upHeight - downHeight,
                barWidth,
                upHeight + downHeight,
              ),
              const Radius.circular(4),
            ),
          );
          if (upHeight > 0) {
            canvas.drawRect(
              Rect.fromLTWH(
                x - barWidth / 2,
                baseline - upHeight,
                barWidth,
                upHeight,
              ),
              Paint()..color = upColor,
            );
          }
          if (downHeight > 0) {
            canvas.drawRect(
              Rect.fromLTWH(
                x - barWidth / 2,
                baseline - upHeight - downHeight,
                barWidth,
                downHeight,
              ),
              Paint()..color = downColor,
            );
          }
          canvas.restore();
        }
        continue;
      }
      void bar(int bytes, Color color, double left, bool outlined) {
        if (bytes == 0) return;
        final height = math.max(2.0, bytes / peak * (baseline - 12));
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, baseline - height, width, height),
          const Radius.circular(3),
        );
        canvas.drawRRect(
          rect,
          Paint()..color = color.withValues(alpha: outlined ? .32 : .9),
        );
        if (outlined) {
          canvas.drawRRect(
            rect,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.1,
          );
        }
      }

      if (up) bar(b.up, upColor, x - width - 1, false);
      if (down) bar(b.down, downColor, x + 1, true);
    }
  }

  @override
  bool shouldRepaint(covariant _Bars old) =>
      old.data != data ||
      old.selected != selected ||
      old.up != up ||
      old.down != down ||
      old.focused != focused ||
      old.rtl != rtl ||
      old.stacked != stacked ||
      old.upColor != upColor ||
      old.downColor != downColor ||
      old.lineColor != lineColor;
}
