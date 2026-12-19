import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Lazily retains visited pages and pauses hidden tickers, focus and semantics.
/// Horizontal mode transitions directly to any tab and supports touch scrubbing.
/// Other callers retain their existing fade and offset transitions.
class KeptPageView extends StatefulWidget {
  const KeptPageView({
    super.key,
    required this.index,
    required this.pageBuilder,
    required this.duration,
    required this.inCurve,
    required this.outCurve,
    required this.enterOffset,
    this.horizontal = false,
    this.animateIndexChanges = true,
    this.depth = false,
    this.intensity = .5,
    this.pageCount,
    this.onIndexChanged,
    this.pageKeys,
  });

  /// The page that should be visible.
  final int index;

  final Widget Function(BuildContext context, int index) pageBuilder;

  /// Cross-fade duration. `Duration.zero` makes the switch a single frame.
  final Duration duration;

  final Curve inCurve;
  final Curve outCurve;

  /// The §10.2 lift applied to the entering page; [Offset.zero] under reduced
  /// motion.
  final Offset enterOffset;
  final bool horizontal;
  final bool animateIndexChanges;
  final bool depth;
  final double intensity;
  final int? pageCount;
  final ValueChanged<int>? onIndexChanged;
  final List<Object>? pageKeys;

  @override
  State<KeptPageView> createState() => _KeptPageViewState();
}

class _KeptPageViewState extends State<KeptPageView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  /// Pages that have ever been shown, in first-visit order.
  final Set<int> _built = <int>{};
  final Map<Object, Widget> _pageWidgets = <Object, Widget>{};

  late int _current;
  int? _leaving;
  double _direction = 1;
  bool _dragging = false;
  bool _memoryPressurePending = false;
  int? _dragOrigin;

  double get _readingDirection =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  late CurvedAnimation _in;
  late CurvedAnimation _out;
  late Animation<Offset> _slide;

  /// The leaving page's opacity. `AnimatedSwitcher` — what this replaced — hands
  /// the outgoing child a *reversed* animation, so it starts at 1 and fades to
  /// 0. Driving it with [_out] directly would invert that: the old page would
  /// vanish on the first frame and fade back in behind the new one.
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();
    _current = widget.index;
    _built.add(_current);
    _resolveAnimations();
    _controller.addStatusListener(_onStatus);
    WidgetsBinding.instance.addObserver(this);
  }

  void _resolveAnimations() {
    _in = CurvedAnimation(parent: _controller, curve: widget.inCurve);
    _out = CurvedAnimation(parent: _controller, curve: widget.outCurve);
    _fadeOut = ReverseAnimation(_out);
    _slide = Tween<Offset>(
      begin: widget.enterOffset,
      end: Offset.zero,
    ).animate(_in);
  }

  void _onStatus(AnimationStatus status) {
    // Once the cross-fade has finished the outgoing page can go off-stage: it
    // stays mounted (state kept) but stops costing a paint.
    if (status == AnimationStatus.completed && _leaving != null && !_dragging) {
      setState(() {
        _leaving = null;
        _evictInactivePages();
      });
    }
  }

  @override
  void didHaveMemoryPressure() {
    _memoryPressurePending = true;
    if (_controller.isAnimating || _dragging || _leaving != null) {
      return;
    }
    setState(_evictInactivePages);
  }

  void _evictInactivePages() {
    if (!_memoryPressurePending) return;
    _built.retainWhere((index) => index == _current || index == _leaving);
    final retainedKeys = _built.map(_pageIdentity).toSet();
    _pageWidgets.removeWhere((key, _) => !retainedKeys.contains(key));
    _memoryPressurePending = false;
  }

  Object _pageIdentity(int index) => widget.pageKeys?[index] ?? index;

  @override
  void didUpdateWidget(covariant KeptPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.pageKeys, after = widget.pageKeys;
    final keysChanged =
        (before == null) != (after == null) ||
        (before != null &&
            after != null &&
            (before.length != after.length ||
                before.asMap().entries.any((e) => e.value != after[e.key])));
    if (before != null && after != null && keysChanged) {
      final kept = <int>{
        for (final index in _built)
          if (index < before.length && after.contains(before[index]))
            after.indexOf(before[index]),
      };
      _built
        ..clear()
        ..addAll(kept)
        ..add(widget.index);
      _current = widget.index;
      _leaving = null;
      _dragging = false;
      _controller.value = 1;
    }
    // A keyed caller can recreate its builder closure while keeping the same
    // page identities (the home shell does this when inherited state changes).
    // The key list is the explicit cache contract in that case. For unkeyed
    // callers, a new builder remains a content change and invalidates the
    // cached widgets.
    if (keysChanged ||
        (widget.pageKeys == null &&
            !identical(oldWidget.pageBuilder, widget.pageBuilder))) {
      _pageWidgets.clear();
    }

    if (oldWidget.enterOffset != widget.enterOffset ||
        oldWidget.inCurve != widget.inCurve ||
        oldWidget.outCurve != widget.outCurve) {
      _in.dispose();
      _out.dispose();
      _resolveAnimations();
    }
    if (_controller.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    if (widget.duration == Duration.zero) {
      _controller.value = 1;
      _leaving = null;
    }
    if (_dragging &&
        oldWidget.index != widget.index &&
        widget.index == _current) {
      // The navigation tap commits the page being previewed. Retire the
      // cancelled drag before its return animation can restore the old page.
      _dragging = false;
      _dragOrigin = null;
      if (widget.duration == Duration.zero || !widget.animateIndexChanges) {
        _controller.value = 1;
        _leaving = null;
      } else {
        _controller.animateTo(1, curve: widget.inCurve);
      }
    }
    if (widget.index != _current &&
        (!_dragging || oldWidget.index != widget.index)) {
      _dragging = false;
      _direction = (widget.index > _current ? 1 : -1) * _readingDirection;
      _leaving = _current;
      _current = widget.index;
      _built.add(_current);

      if (widget.duration == Duration.zero || !widget.animateIndexChanges) {
        _controller.stop();
        _controller.value = 1;
        _leaving = null;
      } else {
        _controller.value = 0;
        if (widget.horizontal) {
          _controller.animateTo(1, curve: widget.inCurve);
        } else {
          _controller.forward();
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeStatusListener(_onStatus);
    _in.dispose();
    _out.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// A constant slide for pages that are not entering, so every slot keeps the
  /// same wrapper chain.
  static const _noSlide = AlwaysStoppedAnimation<Offset>(Offset.zero);

  Widget _pageWidget(BuildContext context, int index) {
    return _pageWidgets.putIfAbsent(
      _pageIdentity(index),
      () => widget.pageBuilder(context, index),
    );
  }

  /// One page slot.
  ///
  /// **The wrapper chain is identical for every page and never changes** — only
  /// its properties do. That matters: if a page were wrapped in
  /// `Offstage > TickerMode > FadeTransition` while hidden and in
  /// `FadeTransition > SlideTransition` while current, the widget type in those
  /// slots would change on every switch and Flutter would remount the page,
  /// which is exactly the state loss this widget exists to prevent.
  Widget _slot(BuildContext context, int index) {
    final isCurrent = index == _current;
    final isLeaving = index == _leaving;
    final visible = isCurrent || isLeaving;
    final transitioning = visible && _leaving != null;
    final fade = transitioning && (!widget.horizontal || widget.depth);

    return KeyedSubtree(
      key: ValueKey<Object>(widget.pageKeys?[index] ?? index),
      child: Offstage(
        // Hidden pages retain state without painting or receiving input.
        offstage: !visible,
        child: _DeferredLayout(
          deferred: !visible,
          child: TickerMode(
            // A hidden page must not keep animating behind the visible one.
            enabled: isCurrent,
            child: IgnorePointer(
              ignoring: !isCurrent,
              child: ExcludeFocus(
                excluding: !isCurrent,
                child: ExcludeSemantics(
                  excluding: !isCurrent,
                  child: FadeTransition(
                    opacity: fade
                        ? (isCurrent ? _in : _fadeOut)
                        : kAlwaysCompleteAnimation,
                    child: SlideTransition(
                      position: isCurrent && transitioning && !widget.horizontal
                          ? _slide
                          : _noSlide,
                      child: AnimatedBuilder(
                        animation: widget.horizontal && transitioning
                            ? _controller
                            : kAlwaysCompleteAnimation,
                        child: RepaintBoundary(
                          child: _pageWidget(context, index),
                        ),
                        builder: (context, child) {
                          final progress = _controller.value;
                          final horizontal = widget.horizontal && transitioning;
                          final dx = horizontal
                              ? _direction *
                                    (isCurrent ? 1 - progress : -progress)
                              : 0.0;
                          final scale = widget.depth && horizontal
                              ? 1 -
                                    (isCurrent ? 1 - progress : progress) *
                                        .035 *
                                        widget.intensity
                              : 1.0;
                          return FractionalTranslation(
                            translation: Offset(dx, 0),
                            child: Transform.scale(scale: scale, child: child),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Paint order: hidden pages first, then the one fading out, then the one
    // fading in. The slots are keyed, so re-ordering reuses the elements instead
    // of rebuilding them.
    final leaving = _leaving;
    final children = <Widget>[
      for (final index in _built)
        if (index != _current && index != leaving) _slot(context, index),
      if (leaving != null) _slot(context, leaving),
      _slot(context, _current),
    ];

    return GestureDetector(
      onHorizontalDragStart: widget.onIndexChanged == null
          ? null
          : (_) {
              _dragOrigin = _current;
            },
      onHorizontalDragUpdate: widget.onIndexChanged == null
          ? null
          : (details) {
              final width = context.size?.width ?? 0;
              if (width == 0) return;
              if (!_dragging) {
                if (_controller.isAnimating) return;
                final origin = _dragOrigin ?? _current;
                final step = details.delta.dx * _readingDirection < 0 ? 1 : -1;
                final target = origin + step;
                if (target < 0 || target >= (widget.pageCount ?? 0)) return;
                setState(() {
                  _dragging = true;
                  _leaving = origin;
                  _current = target;
                  _built.add(target);
                  _direction = step * _readingDirection;
                  _controller.value = 0;
                });
              }
              _controller.value =
                  (_controller.value - details.delta.dx * _direction / width)
                      .clamp(0, 1);
            },
      onHorizontalDragEnd: widget.onIndexChanged == null
          ? null
          : (details) {
              _finishDrag(details.primaryVelocity ?? 0);
            },
      onHorizontalDragCancel: widget.onIndexChanged == null
          ? null
          : () => _finishDrag(0, cancel: true),
      child: ClipRect(
        child: Stack(fit: StackFit.expand, children: children),
      ),
    );
  }

  Future<void> _finishDrag(double velocity, {bool cancel = false}) async {
    if (!_dragging) return;
    final origin = _dragOrigin;
    final target = _current;
    final complete =
        !cancel && (_controller.value > .28 || velocity * _direction < -450);
    if (complete) {
      _dragging = false;
      widget.onIndexChanged?.call(target);
      if (mounted) _controller.animateTo(1, curve: widget.inCurve);
    } else {
      await _controller.animateBack(0, curve: widget.outCurve);
      if (!mounted || !_dragging || _current != target) return;
      setState(() {
        _dragging = false;
        _current = origin ?? widget.index;
        _leaving = null;
        _controller.value = 1;
      });
    }
  }
}

/// Keeps an inactive page mounted while skipping its expensive render/layout
/// pass. The surrounding [Offstage] still provides the normal finder and
/// semantics behavior; this render object only defers the descendant layout
/// until the page becomes visible again.
class _DeferredLayout extends SingleChildRenderObjectWidget {
  const _DeferredLayout({required this.deferred, required super.child});

  final bool deferred;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderDeferredLayout(deferred);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderDeferredLayout renderObject,
  ) {
    renderObject.deferred = deferred;
  }
}

class _RenderDeferredLayout extends RenderProxyBox {
  _RenderDeferredLayout(this._deferred);

  bool _deferred;

  bool get deferred => _deferred;

  set deferred(bool value) {
    if (_deferred == value) return;
    _deferred = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (deferred) {
      size = constraints.smallest;
      return;
    }
    super.performLayout();
  }
}
