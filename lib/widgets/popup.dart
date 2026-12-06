import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass_surface.dart';
import 'fluxora/fluxora_action_capsule.dart';

class CommonPopupRoute<T> extends PopupRoute<T> {
  final WidgetBuilder builder;
  ValueNotifier<Offset> offsetNotifier;
  final ValueNotifier<Rect>? anchorRect;
  final FluxoraMotionSet motion;

  /// OS-level "reduce motion" when the popup was opened.
  ///
  /// The popup is a route transition; under reduced motion it appears in place
  /// with no fade, no scale and no travel.
  final bool reduceMotion;

  CommonPopupRoute({
    required this.barrierLabel,
    required this.builder,
    required this.offsetNotifier,
    this.reduceMotion = false,
    this.anchorRect,
    this.motion = FluxoraMotionSet.full,
  });

  @override
  String? barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const align = Alignment.topRight;
    // The field carries the preference for `transitionDuration`, which has no
    // context; reading it here as well means a route constructed directly (as
    // the tests and any future caller may do) still lands in its final state.
    final reduce =
        reduceMotion || FluxoraMotion.ofContext(context).reduceMotion;
    final anchor = anchorRect;
    if (anchor != null) {
      final padding = MediaQuery.paddingOf(context);
      final safeOrigin = Offset(padding.left, padding.top);
      return SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => AnimatedBuilder(
            animation: Listenable.merge([animation, offsetNotifier, anchor]),
            child: _PopupRevealScope(child: child),
            builder: (context, child) {
              final progress = reduce
                  ? 1.0
                  : motion.enter.transform(animation.value);
              final layout = OverflowAwareLayoutDelegate(
                offset: offsetNotifier.value.translate(48, -8) - safeOrigin,
              );
              final clipper = _PopupMorphClipper(
                source: anchor.value.shift(-safeOrigin),
                viewport: constraints.biggest,
                layout: layout,
                progress: progress,
              );
              // Let the shell grow before revealing all rows together. Their
              // layout and font sizes remain constant throughout the morph.
              final opacity = reduce
                  ? 1.0
                  : ((progress - .55) / .45).clamp(0.0, 1.0);
              return CustomSingleChildLayout(
                delegate: layout,
                child: IgnorePointer(
                  ignoring:
                      opacity == 0 ||
                      animation.status == AnimationStatus.reverse,
                  child: CustomPaint(
                    key: const ValueKey('popup-morph-surface'),
                    painter: _PopupMorphPainter(
                      clipper: clipper,
                      colors: context.colorScheme,
                      material: FluxoraMaterial.of(context),
                      opacity: 1 - opacity,
                    ),
                    child: ClipRRect(
                      clipper: clipper,
                      clipBehavior: progress == 1 ? Clip.none : Clip.antiAlias,
                      child: Opacity(opacity: opacity, child: child),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: offsetNotifier,
        builder: (_, value, child) {
          return Align(
            alignment: align,
            child: CustomSingleChildLayout(
              delegate: OverflowAwareLayoutDelegate(
                offset: value.translate(48, -8),
              ),
              child: child,
            ),
          );
        },
        child: AnimatedBuilder(
          animation: animation,
          // `Curve.transform` rather than a `CurvedAnimation`: this builder runs
          // on every tick, and `CurvedAnimation`'s constructor adds a status
          // listener to its parent that only `dispose()` removes — one leaked
          // listener per frame for the life of the route.
          builder: (_, Widget? child) {
            final value = reduce
                ? 1.0
                : FluxoraMotion.enter.transform(animation.value);
            return Opacity(
              // Starts at 0. The old `0.1 + 0.9 * value` painted the popup at
              // 10 % opacity on its first frame — a visible flash on open.
              opacity: value,
              child: Transform.scale(
                alignment: align,
                // §10.4 caps scaling at 1.1×; the old 0.7 → 1.0 was a 1.43×
                // change, the largest scale animation in the app.
                scale: 0.98 + 0.02 * value,
                child: Transform.translate(
                  offset: Offset(0, -10) * (1 - value),
                  child: child!,
                ),
              ),
            );
          },
          child: child,
        ),
      ),
    );
  }

  @override
  Duration get transitionDuration => reduceMotion ? Duration.zero : motion.base;

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : motion.fast;
}

class _PopupMorphClipper extends CustomClipper<RRect> {
  const _PopupMorphClipper({
    required this.source,
    required this.viewport,
    required this.layout,
    required this.progress,
  });

  final Rect source;
  final Size viewport;
  final OverflowAwareLayoutDelegate layout;
  final double progress;

  @override
  RRect getClip(Size size) {
    final position = layout.getPositionForChild(viewport, size);
    return RRect.lerp(
      RRect.fromRectAndRadius(
        source.shift(-position),
        Radius.circular(source.height / 2),
      ),
      // CommonPopupMenu's Card has the standard 4 dp outer margin.
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(4),
        const Radius.circular(FluxoraRadius.menu),
      ),
      progress,
    )!;
  }

  @override
  bool shouldReclip(_PopupMorphClipper oldClipper) =>
      source != oldClipper.source ||
      viewport != oldClipper.viewport ||
      layout.offset != oldClipper.layout.offset ||
      progress != oldClipper.progress;
}

class _PopupRevealScope extends InheritedWidget {
  const _PopupRevealScope({required super.child});

  @override
  bool updateShouldNotify(_PopupRevealScope oldWidget) => false;
}

class _PopupMorphPainter extends CustomPainter {
  const _PopupMorphPainter({
    required this.clipper,
    required this.colors,
    required this.material,
    required this.opacity,
  });
  final _PopupMorphClipper clipper;
  final ColorScheme colors;
  final FluxoraMaterial material;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = clipper.getClip(size);
    final path = Path()..addRRect(shape);
    canvas.drawShadow(
      path,
      colors.shadow.withValues(alpha: .16 * clipper.progress),
      FluxoraElevation.menu * clipper.progress,
      false,
    );
    final fill = Color.lerp(
      material.fill(colors),
      material.fill(colors, floating: true),
      clipper.progress,
    )!;
    canvas.drawRRect(
      shape,
      Paint()..color = fill.withValues(alpha: fill.a * opacity),
    );
    final border = material.border(colors);
    canvas.drawRRect(
      shape.deflate(.5),
      Paint()
        ..color = border.withValues(alpha: border.a * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_PopupMorphPainter oldDelegate) =>
      clipper.shouldReclip(oldDelegate.clipper) ||
      colors != oldDelegate.colors ||
      material != oldDelegate.material ||
      opacity != oldDelegate.opacity;
}

typedef PopupOpen = Function({Offset offset});

class CommonPopupBox extends StatefulWidget {
  final Widget Function(PopupOpen open) targetBuilder;
  final Widget popup;

  const CommonPopupBox({
    super.key,
    required this.targetBuilder,
    required this.popup,
  });

  @override
  State<CommonPopupBox> createState() => _CommonPopupBoxState();
}

class _CommonPopupBoxState extends State<CommonPopupBox> {
  CommonPopupRoute<void>? _route;
  Offset _offset = Offset.zero;

  void _open({Offset offset = Offset.zero}) {
    if (_route != null) return;
    _offset = offset;
    final bounds = _measureAnchor();
    if (bounds == null) return;
    final navigator = Navigator.of(context);
    final parentRoute = ModalRoute.of(context);
    final previousFocus = FocusManager.instance.primaryFocus;
    final popup = widget.popup;
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final route = CommonPopupRoute<void>(
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      reduceMotion: FluxoraMotion.ofContext(context).reduceMotion,
      motion: FluxoraMotion.ofContext(context),
      builder: (_) => themes.wrap(popup),
      offsetNotifier: ValueNotifier(bounds.offset),
      anchorRect: ValueNotifier(bounds.source),
    );
    _route = route;
    final restore = FluxoraActionCapsule.coverForPopup(context);
    unawaited(navigator.push(route));
    // push() completes when pop begins. Keep the source hidden and the anchor
    // alive until the reverse animation has actually released the overlay.
    unawaited(
      route.completed.then((_) {
        route.offsetNotifier.dispose();
        route.anchorRect!.dispose();
        restore();
        if (!mounted) return;
        if (identical(_route, route)) _route = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              parentRoute?.isCurrent == true &&
              previousFocus?.context != null &&
              previousFocus!.canRequestFocus) {
            previousFocus.requestFocus();
          }
        });
      }),
    );
  }

  ({Rect source, Offset offset})? _measureAnchor() {
    final renderBox = context.findRenderObject() as RenderBox?;
    final overlay =
        Navigator.of(context).overlay?.context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlay == null || !renderBox.hasSize) {
      return null;
    }
    final target = renderBox.localToGlobal(Offset.zero) & renderBox.size;
    final source = FluxoraActionCapsule.globalBoundsOf(context) ?? target;
    return (
      source: overlay.globalToLocal(source.topLeft) & source.size,
      offset:
          overlay.globalToLocal(target.topRight).translate(-48, 0) + _offset,
    );
  }

  void _updateOffset() {
    if (!mounted || _route == null) return;
    final bounds = _measureAnchor();
    if (bounds == null) return;
    _route!.offsetNotifier.value = bounds.offset;
    _route!.anchorRect!.value = bounds.source;
  }

  @override
  void dispose() {
    final route = _route;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _route != null) {
            _updateOffset();
          }
        });
        return widget.targetBuilder(_open);
      },
    );
  }
}

class OverflowAwareLayoutDelegate extends SingleChildLayoutDelegate {
  final Offset offset;

  OverflowAwareLayoutDelegate({required this.offset});

  @override
  Size getSize(BoxConstraints constraints) {
    return Size(constraints.maxWidth, constraints.maxHeight);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: (constraints.maxWidth - 32).clamp(0, constraints.maxWidth),
        maxHeight: (constraints.maxHeight - 32).clamp(0, constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final safeOffset = Offset(16, 16);
    double x = (offset.dx - childSize.width).clamp(
      0,
      (size.width - safeOffset.dx - childSize.width).clamp(0, size.width),
    );
    double y = (offset.dy).clamp(
      0,
      (size.height - safeOffset.dy - childSize.height).clamp(0, size.height),
    );
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(covariant OverflowAwareLayoutDelegate oldDelegate) {
    return oldDelegate.offset != offset;
  }
}

class CommonPopupMenu extends StatefulWidget {
  final List<PopupMenuItemData> items;
  final double minWidth;
  final double minItemVerticalPadding;
  final double fontSize;

  const CommonPopupMenu({
    super.key,
    required this.items,
    this.minWidth = 200,
    this.minItemVerticalPadding = 16,
    this.fontSize = 15,
  });

  @override
  State<CommonPopupMenu> createState() => _CommonPopupMenuState();
}

/// A menu is a keyboard surface, not just a list of tappable rows.
///
/// Phase 05.4 added the missing half: real `FocusNode`s with the WAI-ARIA
/// "roving tabindex" pattern (one Tab stop for the whole menu, arrows move
/// inside it), Enter/Space activation, and `button` / disabled semantics. The
/// pointer paths are untouched — the same `InkWell` still handles hover, splash
/// and tap, and a disabled row still has no `onTap`.
class _CommonPopupMenuState extends State<CommonPopupMenu> {
  final List<FocusNode> _nodes = <FocusNode>[];
  int? _focused;

  @override
  void initState() {
    super.initState();
    _syncNodes();
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
    // The menu is opened by a pointer or a key; either way the keyboard has to
    // land on the first row the user can actually act on.
    final first = _firstEnabled();
    if (first != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nodes[first].requestFocus();
      });
    }
  }

  void _highlightChanged(FocusHighlightMode mode) {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant CommonPopupMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _syncNodes();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncNodes() {
    while (_nodes.length < widget.items.length) {
      _nodes.add(FocusNode(debugLabel: 'CommonPopupMenu[${_nodes.length}]'));
    }
    while (_nodes.length > widget.items.length) {
      _nodes.removeLast().dispose();
    }
  }

  int? _firstEnabled() {
    for (var i = 0; i < widget.items.length; i++) {
      if (widget.items[i].onPressed != null) return i;
    }
    return null;
  }

  /// The single Tab stop: the focused row, else the first enabled one.
  int? get _tabStop => _focused ?? _firstEnabled();

  /// Moves the focus by [delta] rows, skipping disabled ones and wrapping.
  ///
  /// Wrapping is deliberate: a menu is short and the user's hand is on the
  /// arrow keys, so stopping at the end would feel like a dead control.
  void _moveFocus(int delta) {
    final count = widget.items.length;
    if (count == 0) return;
    final start = _focused ?? (delta > 0 ? -1 : 0);
    for (var step = 1; step <= count; step++) {
      final index = ((start + delta * step) % count + count) % count;
      if (widget.items[index].onPressed != null) {
        _nodes[index].requestFocus();
        final target = _nodes[index].context;
        if (target != null) {
          Scrollable.ensureVisible(
            target,
            duration: FluxoraMotion.ofContext(context).fast,
          );
        }
        return;
      }
    }
  }

  void _activate(int index) {
    final item = widget.items[index];
    final onPressed = item.onPressed;
    if (onPressed == null) return;
    Navigator.of(context).pop();
    onPressed();
  }

  KeyEventResult _handleKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveFocus(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveFocus(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _activate(index);
      return KeyEventResult.handled;
    }
    // Escape is deliberately *not* handled here: `ModalRoute` maps it to
    // `DismissIntent` and pops the route for us.
    return KeyEventResult.ignored;
  }

  Widget _item(BuildContext context, int index) {
    final item = widget.items[index];
    final onPressed = item.onPressed;
    final disabled = onPressed == null;
    final color = disabled
        ? context.colorScheme.onSurface.opacity30
        : item.type == PopupMenuItemType.danger
        ? context.colorScheme.error
        : context.colorScheme.onSurface;
    final focused =
        _focused == index &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final scheme = Theme.of(context).colorScheme;

    return Focus(
      focusNode: _nodes[index],
      canRequestFocus: !disabled,
      skipTraversal: index != _tabStop,
      onFocusChange: (hasFocus) {
        if (!mounted) return;
        setState(() {
          if (hasFocus) {
            _focused = index;
          } else if (_focused == index) {
            _focused = null;
          }
        });
      },
      onKeyEvent: (_, event) => _handleKey(index, event),
      child: Semantics(
        button: true,
        enabled: !disabled,
        child: DecoratedBox(
          // Always-present border so gaining focus never shifts the row; the
          // same 2 px `primary` ring the segmented control uses.
          decoration: BoxDecoration(
            borderRadius: FluxoraRadius.listItemAll,
            border: Border.all(
              color: focused ? scheme.primary : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: InkWell(
            borderRadius: FluxoraRadius.listItemAll,
            onTap: disabled
                ? null
                : () {
                    Navigator.of(context).pop();
                    onPressed();
                  },
            child: Container(
              constraints: BoxConstraints(minWidth: widget.minWidth),
              padding: EdgeInsets.only(
                left: 12,
                right: 16,
                top: widget.minItemVerticalPadding,
                bottom: widget.minItemVerticalPadding,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  if (item.icon != null) ...[
                    // The row already announces its label; the glyph must not
                    // repeat it.
                    ExcludeSemantics(
                      child: Icon(
                        item.icon,
                        size: widget.fontSize + 4,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Flexible(
                    child: Text(
                      item.label,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontSize: widget.fontSize,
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

  @override
  Widget build(BuildContext context) {
    final material = FluxoraMaterial.of(context);
    final reveal = context
        .dependOnInheritedWidgetOfExactType<_PopupRevealScope>();
    return IntrinsicWidth(
      child: Card(
        elevation: reveal != null
            ? 0
            : material.enabled
            ? FluxoraElevation.menu
            : FluxoraElevation.overlay,
        shadowColor:
            material.enabled &&
                context.colorScheme.brightness == Brightness.light
            ? context.colorScheme.primary.withValues(alpha: .18)
            : null,
        color: material.enabled
            ? Colors.transparent
            : context.colorScheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: FluxoraRadius.menuAll),
        child: GlassSurface(
          radius: FluxoraRadius.menu,
          floating: true,
          blur: true,
          readable: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < widget.items.length; index++) ...[
                  if (widget.items[index].section case final section?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Semantics(
                        header: true,
                        child: Text(
                          section,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  _item(context, index),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
