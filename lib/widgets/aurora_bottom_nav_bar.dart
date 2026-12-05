import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'glass_surface.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;

import '../common/common.dart';
import '../models/common.dart';
import '../providers/config.dart';

/// Stable, labelled destinations in a restrained floating capsule.
/// Selection uses a neutral glass highlight; keyboard focus keeps its own ring.
class AuroraBottomNavBar extends ConsumerStatefulWidget {
  const AuroraBottomNavBar({
    super.key,
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
  });

  static const double itemHeight = 48;

  final List<NavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;

  @override
  ConsumerState<AuroraBottomNavBar> createState() => _AuroraBottomNavBarState();
}

class _AuroraBottomNavBarState extends ConsumerState<AuroraBottomNavBar>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: _selected.toDouble(),
  );
  bool _dragging = false;
  int? _pressedPointer;
  int? _destination;

  int get _last => widget.navigationItems.length - 1;
  int get _selected => _last < 0 ? 0 : widget.selectedIndex.clamp(0, _last);

  @override
  void didUpdateWidget(covariant AuroraBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationItems.length != widget.navigationItems.length) {
      _dragging = false;
      _pressedPointer = null;
      _destination = null;
      _position.value = _selected.toDouble();
    } else if (oldWidget.selectedIndex != widget.selectedIndex && !_dragging) {
      if (_destination != _selected) _settle(_selected);
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _settle(int index, {double? velocity}) {
    _destination = index;
    final motion = FluxoraMotion.ofContext(context);
    final target = index.toDouble();
    if (motion.reduceMotion || target == _position.value) {
      _position.value = target;
    } else {
      _position.animateWith(
        SpringSimulation(
          SpringDescription(
            mass: 1,
            stiffness: 340 + 100 * motion.intensity,
            damping: 34 - 5 * motion.intensity,
          ),
          _position.value,
          target,
          (velocity ?? _position.velocity).clamp(-8, 8),
          snapToEnd: true,
          tolerance: const Tolerance(distance: .003, velocity: .03),
        ),
      );
    }
  }

  IconData _iconOf(Widget iconWidget) {
    if (iconWidget is Icon) return iconWidget.icon ?? Icons.home;
    return Icons.home;
  }

  @override
  Widget build(BuildContext context) {
    final navigationItems = widget.navigationItems;
    final selectedIndex = widget.selectedIndex;
    if (navigationItems.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final motion = FluxoraMotion.ofContext(context);
    final material = FluxoraMaterial.of(context);
    final enableHapticFeedback = ref.watch(
      appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
    );

    void handleTabChange(int index) {
      if (system.isAndroid && enableHapticFeedback) {
        HapticFeedback.selectionClick();
      }
      widget.onTabChange(index);
    }

    final lensMaterial = material.liquid
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: .12),
              borderRadius: FluxoraRadius.navigationItemAll,
              border: Border.all(color: scheme.primary.withValues(alpha: .12)),
            ),
          )
        : material.enabled
        ? DecoratedBox(
            // The dock already samples the background. A second filter here
            // bends the first lens and makes its edges visible twice.
            decoration: BoxDecoration(
              borderRadius: FluxoraRadius.navigationItemAll,
              gradient: material.selectionSheen(scheme),
              border: Border.fromBorderSide(
                BorderSide(
                  color: material.onSelection(scheme).withValues(alpha: .16),
                ),
              ),
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.onSurface.withValues(
                alpha: scheme.brightness == Brightness.dark ? .09 : .06,
              ),
              borderRadius: FluxoraRadius.navigationItemAll,
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: .16),
              ),
            ),
          );

    Widget buildTabs(BuildContext context, BoxConstraints constraints) {
      final count = navigationItems.length;
      final width = constraints.maxWidth;
      final itemWidth = width / count;
      final canDrag = count > 1 && itemWidth > 0;
      final rtl = Directionality.of(context) == TextDirection.rtl;

      void drag(Offset position) {
        if (!_dragging) setState(() => _dragging = true);
        final x = rtl ? width - position.dx : position.dx;
        final track = x / itemWidth - .5;
        final inside = track.clamp(0.0, count - 1.0);
        final excess = track - inside;
        _position.value = motion.reduceMotion
            ? inside
            : inside + excess * .18 / (1 + excess.abs());
      }

      void finishDrag({double? pixelsPerSecond}) {
        if (!_dragging) return;
        final velocity = pixelsPerSecond == null
            ? 0.0
            : pixelsPerSecond / itemWidth * (rtl ? -1 : 1);
        final lead = motion.reduceMotion
            ? 0.0
            : (velocity * .10).clamp(-.40, .40);
        final destination = pixelsPerSecond == null
            ? _selected
            : (_position.value + lead).round().clamp(0, count - 1);
        setState(() => _dragging = false);
        _settle(destination, velocity: velocity);
        if (destination != selectedIndex) {
          handleTabChange(destination);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                !_dragging &&
                _destination == destination &&
                _selected != destination) {
              _settle(_selected);
            }
          });
        }
      }

      void releasePress(PointerEvent event, {bool canceled = false}) {
        if (_pressedPointer != event.pointer) return;
        setState(() => _pressedPointer = null);
        if (canceled) {
          finishDrag();
          _settle(_selected);
        } else if (!_dragging) {
          // InkWell commits the tap after the pointer listener. Reconcile only
          // after that frame so a refused navigation cannot leave a false tab.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                !_dragging &&
                _pressedPointer == null &&
                _destination != _selected) {
              _settle(_selected);
            }
          });
        }
      }

      return Listener(
        onPointerDown: material.liquid
            ? (event) {
                if (_pressedPointer != null ||
                    event.buttons != kPrimaryButton) {
                  return;
                }
                setState(() => _pressedPointer = event.pointer);
                final x = rtl
                    ? width - event.localPosition.dx
                    : event.localPosition.dx;
                _settle((x / itemWidth).floor().clamp(0, count - 1));
              }
            : null,
        onPointerUp: releasePress,
        onPointerCancel: (event) {
          releasePress(event, canceled: true);
          finishDrag();
        },
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPressStart: canDrag
              ? (details) => drag(details.localPosition)
              : null,
          onLongPressMoveUpdate: canDrag
              ? (details) => drag(details.localPosition)
              : null,
          onLongPressCancel: canDrag ? finishDrag : null,
          onLongPressEnd: canDrag
              ? (details) => finishDrag(
                  pixelsPerSecond: details.velocity.pixelsPerSecond.dx,
                )
              : null,
          onHorizontalDragStart: canDrag
              ? (details) => drag(details.localPosition)
              : null,
          onHorizontalDragUpdate: canDrag
              ? (details) => drag(details.localPosition)
              : null,
          onHorizontalDragCancel: canDrag ? finishDrag : null,
          onHorizontalDragEnd: canDrag
              ? (details) =>
                    finishDrag(pixelsPerSecond: details.primaryVelocity ?? 0)
              : null,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      end:
                          (_dragging || _pressedPointer != null) &&
                              !motion.reduceMotion
                          ? 1
                          : 0,
                    ),
                    duration: motion.fast,
                    curve: Curves.easeOutCubic,
                    child: lensMaterial,
                    builder: (context, lift, lens) => AnimatedBuilder(
                      animation: _position,
                      child: lens,
                      builder: (context, lens) {
                        final position = motion.reduceMotion && !_dragging
                            ? _selected.toDouble()
                            : _position.value;
                        final liftAmount = lift * (.5 + .5 * motion.intensity);
                        final stretch = liftAmount * .27;
                        final lensWidth = (itemWidth * (.9 + stretch)).clamp(
                          0.0,
                          width,
                        );
                        final restPosition = position.clamp(0.0, count - 1.0);
                        final center = ((restPosition + .5) * itemWidth).clamp(
                          lensWidth / 2,
                          width - lensWidth / 2,
                        );
                        final travel = width - lensWidth;
                        return Align(
                          alignment: AlignmentDirectional(
                            travel <= 0
                                ? 0
                                : 2 * (center - lensWidth / 2) / travel - 1,
                            0,
                          ),
                          child: Transform.translate(
                            offset: Offset(
                              (position - restPosition) *
                                  itemWidth *
                                  (rtl ? -1 : 1),
                              0,
                            ),
                            child: Transform.scale(
                              scaleY: 1 + .24 * liftAmount,
                              child: SizedBox(
                                key: const ValueKey('aurora-dock-lens'),
                                width: lensWidth,
                                height: double.infinity,
                                child: Opacity(
                                  opacity: material.liquid ? 1 - liftAmount : 1,
                                  child: lens,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _position,
                builder: (context, _) => Row(
                  children: [
                    for (var index = 0; index < count; index++)
                      Expanded(
                        child: _AuroraDockItem(
                          icon: _iconOf(navigationItems[index].icon),
                          label: Intl.message(
                            navigationItems[index].label.name,
                          ),
                          selected: index == selectedIndex,
                          emphasized:
                              index ==
                              _position.value.round().clamp(0, count - 1),
                          onTap: () => handleTabChange(index),
                        ),
                      ),
                  ],
                ),
              ),
              if (material.liquid)
                Positioned.fill(
                  child: IgnorePointer(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        end:
                            (_dragging || _pressedPointer != null) &&
                                !motion.reduceMotion
                            ? 1
                            : 0,
                      ),
                      duration: motion.fast,
                      curve: Curves.easeOutCubic,
                      builder: (context, pressure, _) => pressure == 0
                          ? const SizedBox.shrink()
                          : AnimatedBuilder(
                              animation: _position,
                              builder: (context, _) => _DockMagnifier(
                                position: _position.value,
                                count: count,
                                lift: pressure * (.5 + .5 * motion.intensity),
                                rtl: rtl,
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.only(
            left: FluxoraSpacing.lg,
            right: FluxoraSpacing.lg,
            top: FluxoraSpacing.sm,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: GlassSurface(
                    radius: FluxoraRadius.navigation,
                    floating: true,
                    blur: true,
                    readable: !material.liquid,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: material.enabled
                            ? null
                            : scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(
                          FluxoraRadius.navigation,
                        ),
                        border: material.enabled
                            ? null
                            : Border.all(
                                color: scheme.outlineVariant.withValues(
                                  alpha: scheme.brightness == Brightness.light
                                      ? .45
                                      : .3,
                                ),
                              ),
                        boxShadow: material.enabled
                            ? null
                            : FluxoraElevation.of(scheme.brightness).menu,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(FluxoraSpacing.xs),
                child: LayoutBuilder(builder: buildTabs),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The compositor samples the live dock once. No screenshots, duplicate text
/// widgets, or partially transparent magnified image are needed.
class _DockMagnifier extends StatelessWidget {
  const _DockMagnifier({
    required this.position,
    required this.count,
    required this.lift,
    required this.rtl,
  });
  final double position, lift;
  final int count;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = width / count;
        final lensWidth = (itemWidth * (.9 + .27 * lift)).clamp(0.0, width);
        final height = constraints.maxHeight * (1 + .36 * lift);
        final restPosition = position.clamp(0.0, count - 1.0);
        final center = ((restPosition + .5) * itemWidth).clamp(
          lensWidth / 2,
          width - lensWidth / 2,
        );
        final x = center + (position - restPosition) * itemWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (rtl ? width - x : x) - lensWidth / 2,
              top: (constraints.maxHeight - height) / 2,
              child: RawMagnifier(
                size: Size(lensWidth, height),
                magnificationScale: 1 + .30 * lift,
                decoration: MagnifierDecoration(
                  shape: const StadiumBorder(),
                  shadows: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: .18 * lift),
                      blurRadius: 12 * lift,
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _DockLensRim(scheme.brightness, lift),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DockLensRim extends CustomPainter {
  const _DockLensRim(this.brightness, this.pressure);
  final Brightness brightness;
  final double pressure;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(.8);
    final shape = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(size.height / 2),
    );
    final dark = brightness == Brightness.dark;
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..shader = SweepGradient(
          colors: [
            Colors.white.withValues(alpha: .52 * pressure),
            const Color(0xFF90C6FF).withValues(alpha: .32 * pressure),
            Colors.white.withValues(alpha: .07 * pressure),
            const Color(0xFFE5AFF2).withValues(alpha: .35 * pressure),
            Colors.white.withValues(alpha: .70 * pressure),
            Colors.white.withValues(alpha: .52 * pressure),
          ],
          stops: const [0, .2, .45, .65, .83, 1],
        ).createShader(bounds),
    );
    canvas.drawRRect(
      shape.deflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6
        ..color = (dark ? Colors.white : Colors.black).withValues(
          alpha: .08 * pressure,
        ),
    );
  }

  @override
  bool shouldRepaint(_DockLensRim old) =>
      brightness != old.brightness || pressure != old.pressure;
}

class _AuroraDockItem extends StatefulWidget {
  const _AuroraDockItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.emphasized,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool emphasized;
  final VoidCallback onTap;

  @override
  State<_AuroraDockItem> createState() => _AuroraDockItemState();
}

class _AuroraDockItemState extends State<_AuroraDockItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = scheme.brightness;
    final selected = widget.selected;

    final hoverWash = scheme.onSurface.withValues(
      alpha: brightness == Brightness.dark ? 0.06 : 0.05,
    );
    final material = FluxoraMaterial.of(context);
    final foreground = widget.emphasized
        ? material.liquid
              ? scheme.primary
              : material.onSelection(scheme)
        : scheme.onSurfaceVariant;
    final radius = FluxoraRadius.navigationItemAll;
    final motion = FluxoraMotion.ofContext(context);
    final liquid = FluxoraMaterial.of(context).liquid;

    return Semantics(
      button: true,
      selected: selected,
      label: widget.label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AuroraBottomNavBar.itemHeight,
        ),
        child: Material(
          animationDuration: motion.base,
          color: _hovered ? hoverWash : Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: _focused
                ? BorderSide(color: scheme.primary, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: widget.onTap,
            onHover: (value) {
              if (_hovered != value) setState(() => _hovered = value);
            },
            onFocusChange: (value) {
              if (_focused != value) setState(() => _focused = value);
            },
            // Feedback is not tied to the haptics preference: turning off
            // vibration should not turn off the touch response.
            splashFactory: liquid ? NoSplash.splashFactory : null,
            highlightColor: liquid ? hoverWash : null,
            splashColor: scheme.primary.withValues(alpha: 0.10),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FluxoraSpacing.xxs,
                vertical: FluxoraSpacing.xxs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: AnimatedScale(
                      scale: widget.emphasized && !motion.reduceMotion
                          ? 1 + .1 * motion.intensity
                          : 1,
                      duration: motion.fast,
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        widget.icon,
                        key: selected
                            ? const ValueKey('aurora-dock-selection')
                            : null,
                        size: 22,
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.xs),
                  // P8-2B F-3 — the `Semantics(label:)` above is the
                  // authoritative name. Left in the tree, this `Text` merges
                  // its own label into the same node and the screen reader
                  // announces "dashboard dashboard".
                  ExcludeSemantics(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (Theme.of(context).textTheme.labelLarge ??
                                  const TextStyle())
                              .copyWith(
                                fontSize: FluxoraFontSize.compact,
                                height: 1.1,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: foreground,
                                letterSpacing: 0,
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
