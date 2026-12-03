import 'dart:async';
import 'dart:math';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/activate_box.dart';
import 'package:fluxora/widgets/card.dart';
import 'package:fluxora/widgets/grid.dart';
import 'package:defer_pointer/defer_pointer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

typedef VoidCallback = void Function();

class SuperGrid extends StatefulWidget {
  final List<GridItem> children;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double? mainAxisExtent;
  final int crossAxisCount;
  final VoidCallback? onUpdate;
  final bool reorderEnabled;
  final bool longPressToDrag;

  /// item 6 — when set, each item gets a drag handle at its top-right corner and
  /// the card itself no longer starts a drag.
  ///
  /// Needed when the host's cards are interactive. Without it the whole card is
  /// a drag source (immediate on desktop, long-press on mobile) and sits inside
  /// an [AbsorbPointer], so a card that has its own tap or long-press would lose
  /// it. The profiles grid is exactly that case: long-press there opens the
  /// subscription editor.
  ///
  /// Null (the default) keeps the original behaviour, which is what the
  /// dashboard relies on — its cards have no gestures of their own.
  final Widget Function(int index)? dragHandleBuilder;

  /// Editor controls outside the absorbed card, without changing its identity.
  final Widget Function(int index)? itemActionsBuilder;

  const SuperGrid({
    super.key,
    required this.children,
    this.crossAxisCount = 1,
    this.mainAxisSpacing = 0,
    this.crossAxisSpacing = 0,
    this.mainAxisExtent,
    this.onUpdate,
    this.reorderEnabled = true,
    this.longPressToDrag = false,
    this.dragHandleBuilder,
    this.itemActionsBuilder,
  });

  @override
  State<SuperGrid> createState() => SuperGridState();
}

class SuperGridState extends State<SuperGrid> with TickerProviderStateMixin {
  final ValueNotifier<List<GridItem>> _childrenNotifier = ValueNotifier([]);

  /// The last `widget.children` applied to [_childrenNotifier]. Used to tell a
  /// genuine parent-side change from a rebuild that re-sends the same list.
  List<GridItem>? _lastWidgetChildren;

  /// True while [_childrenNotifier] is being updated from the parent, so the
  /// listener does not treat it as a user reorder.
  bool _isSyncingChildren = false;
  List<GridItem> children = [];

  void moveItem(int index, int delta) {
    final target = index + delta;
    if (_animating.value ||
        _dragIndexNotifier.value != -1 ||
        index < 0 ||
        index >= length ||
        target < 0 ||
        target >= length) {
      return;
    }
    final next = List<GridItem>.of(_childrenNotifier.value);
    next.insert(target, next.removeAt(index));
    _childrenNotifier.value = next;
    _initState();
  }

  Future<void> removeItem(int index) async {
    if (_animating.value ||
        _dragIndexNotifier.value != -1 ||
        index < 0 ||
        index >= length ||
        !_childrenNotifier.value[index].isDeletable) {
      return;
    }
    await _handleDelete(index);
  }

  int get length => _childrenNotifier.value.length;
  List<int> _tempIndexList = [];
  List<BuildContext?> _itemContexts = [];
  Size _containerSize = Size.zero;
  int _targetIndex = -1;
  Offset _targetOffset = Offset.zero;
  List<Size> _sizes = [];
  List<Offset> _offsets = [];
  Offset _parentOffset = Offset.zero;
  EdgeDraggingAutoScroller? _edgeDraggingAutoScroller;
  Map<int, Tween<Offset>> _transformTweenMap = {};

  final ValueNotifier<bool> _animating = ValueNotifier(false);

  final _dragWidgetSizeNotifier = ValueNotifier(Size.zero);

  final _dragIndexNotifier = ValueNotifier(-1);

  late AnimationController _transformController;

  Completer? _transformCompleter;

  Map<int, Animation<Offset>> _transformAnimationMap = {};

  late AnimationController _fakeDragWidgetController;
  Animation<Offset>? _fakeDragWidgetAnimation;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  /// OS-level "reduce motion", refreshed in [didChangeDependencies] so toggling
  /// it mid-session takes effect without restarting the app.
  bool _reduceMotion = false;
  Rect _dragRect = Rect.zero;
  Scrollable? _scrollable;

  int get crossCount => widget.crossAxisCount;

  void _onChildrenChange() {
    _tempIndexList = List.generate(length, (index) => index);
    _itemContexts = List.filled(length, null);
  }

  void _preTransformState() {
    _sizes = _itemContexts.map((item) => item!.size!).toList();
    _parentOffset = (context.findRenderObject() as RenderBox).localToGlobal(
      Offset.zero,
    );
    _offsets = _itemContexts
        .map(
          (item) =>
              (item!.findRenderObject() as RenderBox).localToGlobal(
                Offset.zero,
              ) -
              _parentOffset,
        )
        .toList();
    _containerSize = context.size!;
  }

  void _initState() {
    _transformController.value = 0;
    _sizes = List.generate(length, (index) => Size.zero);
    _offsets = [];
    _transformTweenMap.clear();
    _transformAnimationMap.clear();
    _containerSize = Size.zero;
    _dragIndexNotifier.value = -1;
    _dragWidgetSizeNotifier.value = Size.zero;
    _targetOffset = Offset.zero;
    _parentOffset = Offset.zero;
    _dragRect = Rect.zero;
    _targetIndex = -1;
  }

  @override
  void didUpdateWidget(SuperGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.reorderEnabled) _shakeController.stop();
    // The grid owns an internal copy of the children (it mutates it while
    // dragging). Without this sync a new list from the parent — an added,
    // edited or deleted subscription — was ignored until the whole State was
    // recreated, which is why such edits only appeared after switching pages.
    if (identical(widget.children, _lastWidgetChildren)) return;
    _lastWidgetChildren = widget.children;
    _isSyncingChildren = true;
    try {
      _childrenNotifier.value = widget.children;
    } finally {
      _isSyncingChildren = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _childrenNotifier.addListener(() {
      children = _childrenNotifier.value;
      // Programmatic syncs (a new list from the parent) are not user reorders,
      // so they must not call back into the host's persistence handler.
      if (!_isSyncingChildren && widget.onUpdate != null) {
        widget.onUpdate!();
      }
    });

    _lastWidgetChildren = widget.children;
    _childrenNotifier.value = widget.children;

    _fakeDragWidgetController = AnimationController.unbounded(
      vsync: this,
      duration: commonDuration,
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 125),
    );

    _shakeAnimation = Tween<double>(begin: -0.012, end: 0.012).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );

    _transformController = AnimationController(
      vsync: this,
      duration: commonDuration,
    );

    _initState();
  }

  void handleAdd(GridItem gridItem) {
    _childrenNotifier.value = List.from(_childrenNotifier.value)..add(gridItem);
  }

  void updateItem(int index, GridItem gridItem) {
    if (index < 0 || index >= length || _dragIndexNotifier.value != -1) return;
    final next = List<GridItem>.of(_childrenNotifier.value);
    next[index] = gridItem;
    _childrenNotifier.value = next;
    _initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Read the accessibility preference here rather than in `build`: this is the
    // callback Flutter runs when `MediaQuery` changes, so flipping the OS switch
    // rebuilds the grid and stops the wobble immediately. Must stay above the
    // early return below, which bails out when there is no enclosing scrollable.
    _reduceMotion = FluxoraMotion.ofContext(context).reduceMotion;
    if (_reduceMotion) {
      _shakeController.stop();
    }

    // The reorder glide and the fake dragged card were the two paths this file
    // still animated under reduced motion. Collapsing their durations makes the
    // grid re-lay-out in one frame; positions are still applied, so the final
    // layout is identical.
    final motionDuration = _reduceMotion ? Duration.zero : commonDuration;
    if (_transformController.duration != motionDuration) {
      _transformController.duration = motionDuration;
    }
    if (_fakeDragWidgetController.duration != motionDuration) {
      _fakeDragWidgetController.duration = motionDuration;
    }

    final scrollable = context.findAncestorWidgetOfExactType<Scrollable>();
    if (scrollable == null) {
      return;
    }
    if (_scrollable != scrollable) {
      _edgeDraggingAutoScroller = EdgeDraggingAutoScroller(
        Scrollable.of(context),
        onScrollViewScrolled: () {
          _edgeDraggingAutoScroller?.startAutoScrollIfNecessary(_dragRect);
        },
        velocityScalar: 40,
      );
    }
  }

  Future _transform() async {
    List<Offset> layoutOffsets = [Offset(_containerSize.width, 0)];
    final List<Offset> nextOffsets = [];

    for (final index in _tempIndexList) {
      final size = _sizes[index];
      final offset = _getNextOffset(layoutOffsets, size);
      final layoutOffset = Offset(
        min(
          offset.dx + size.width + widget.crossAxisSpacing,
          _containerSize.width,
        ),
        min(
          offset.dy + size.height + widget.mainAxisSpacing,
          _containerSize.height,
        ),
      );
      final startLayoutOffsetX = offset.dx;
      final endLayoutOffsetX = layoutOffset.dx;
      nextOffsets.add(offset);

      final startIndex = layoutOffsets.indexWhere(
        (i) => i.dx >= startLayoutOffsetX,
      );
      final endIndex = layoutOffsets.indexWhere(
        (i) => i.dx >= endLayoutOffsetX,
      );
      final endOffset = layoutOffsets[endIndex];

      if (startIndex != endIndex) {
        final startOffset = layoutOffsets[startIndex];
        if (startOffset.dx != startLayoutOffsetX) {
          layoutOffsets[startIndex] = Offset(
            startLayoutOffsetX,
            startOffset.dy,
          );
        }
      }
      if (endOffset.dx == endLayoutOffsetX) {
        layoutOffsets[endIndex] = layoutOffset;
      } else {
        layoutOffsets.insert(endIndex, layoutOffset);
      }
      layoutOffsets.removeRange(min(startIndex + 1, endIndex), endIndex);
    }

    final Map<int, Tween<Offset>> transformTweenMap = {};

    for (final index in _tempIndexList) {
      final nextIndex = _tempIndexList.indexWhere((i) => i == index);
      transformTweenMap[index] = Tween(
        begin: _transformTweenMap[index]?.begin ?? Offset.zero,
        end: nextOffsets[nextIndex] - _offsets[index],
      );
    }

    _transformTweenMap = transformTweenMap;

    _transformAnimationMap = transformTweenMap.map((key, value) {
      final preAnimationValue = _transformAnimationMap[key]?.value;
      return MapEntry(
        key,
        Tween(
          begin: preAnimationValue ?? Offset.zero,
          end: value.end,
        ).animate(_transformController),
      );
    });

    if (_targetIndex != -1) {
      _targetOffset = nextOffsets[_targetIndex];
    }
    return _transformController.forward(from: 0);
  }

  void _handleDragStarted(int index) {
    _initState();
    _preTransformState();
    _dragIndexNotifier.value = index;
    _dragWidgetSizeNotifier.value = _sizes[index];
    _targetIndex = index;
    _targetOffset = _offsets[index];
    _dragRect = Rect.fromLTWH(
      _targetOffset.dx + _parentOffset.dx,
      _targetOffset.dy + _parentOffset.dy,
      _sizes[index].width,
      _sizes[index].height,
    );
  }

  Future<void> _handleDragEnd(DraggableDetails details) async {
    final children = List<GridItem>.from(_childrenNotifier.value);
    children.insert(_targetIndex, children.removeAt(_dragIndexNotifier.value));
    this.children = children;
    debouncer.cancel(FunctionTag.handleWill);
    if (_targetIndex == -1) {
      return;
    }
    const spring = SpringDescription(mass: 1, stiffness: 100, damping: 10);
    final simulation = SpringSimulation(spring, 0, 1, 0);
    _fakeDragWidgetAnimation = Tween(
      begin: details.offset - _parentOffset,
      end: _targetOffset,
    ).animate(_fakeDragWidgetController);
    _animating.value = true;

    _transformCompleter = Completer();
    final animateWith = _fakeDragWidgetController.animateWith(simulation);
    _transformCompleter?.complete(animateWith);
    await animateWith;
    _animating.value = false;
    _fakeDragWidgetAnimation = null;
    _transformTweenMap.clear();
    _transformAnimationMap.clear();
    _childrenNotifier.value = children;
    _initState();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _dragRect = _dragRect.translate(0, details.delta.dy);
    _edgeDraggingAutoScroller?.startAutoScrollIfNecessary(_dragRect);
  }

  Future<void> _handleWill(int index) async {
    final dragIndex = _dragIndexNotifier.value;
    if (dragIndex < 0 || dragIndex > _offsets.length - 1) {
      return;
    }
    final targetIndex = _tempIndexList.indexWhere((i) => i == index);
    if (_targetIndex == targetIndex) {
      return;
    }
    _tempIndexList = List.generate(length, (i) {
      if (i == targetIndex) return _dragIndexNotifier.value;
      if (_targetIndex > targetIndex && i > targetIndex && i <= _targetIndex) {
        return _tempIndexList[i - 1];
      } else if (_targetIndex < targetIndex &&
          i >= _targetIndex &&
          i < targetIndex) {
        return _tempIndexList[i + 1];
      }
      return _tempIndexList[i];
    }).toList();

    _targetIndex = targetIndex;

    await _transform();
  }

  Future<void> _handleDelete(int index) async {
    _preTransformState();
    final indexWhere = _tempIndexList.indexWhere((i) => i == index);
    _tempIndexList.removeAt(indexWhere);
    await _transform();
    final children = List<GridItem>.from(_childrenNotifier.value);
    children.removeAt(index);
    _childrenNotifier.value = children;
    _initState();
  }

  Widget _buildTransform(Widget rawChild, int index) {
    return ValueListenableBuilder(
      valueListenable: _animating,
      builder: (_, animating, child) {
        if (animating && _dragIndexNotifier.value == index) {
          return _buildSizeBox(Container(), index);
        }
        return child!;
      },
      child: AnimatedBuilder(
        builder: (_, child) {
          return Transform.translate(
            offset: _transformAnimationMap[index]?.value ?? Offset.zero,
            child: child,
          );
        },
        animation: _transformController.view,
        child: rawChild,
      ),
    );
  }

  Offset _getNextOffset(List<Offset> offsets, Size size) {
    final length = offsets.length;
    Offset nextOffset = Offset(0, double.infinity);
    for (int i = 0; i < length; i++) {
      final offset = offsets[i];
      if (offset.dy.moreOrEqual(nextOffset.dy)) {
        continue;
      }
      double offsetX = 0;
      double span = 0;
      for (
        int j = 0;
        span < size.width &&
            j < length &&
            _containerSize.width.moreOrEqual(offsetX + size.width);
        j++
      ) {
        final tempOffset = offsets[j];
        if (offset.dy.moreOrEqual(tempOffset.dy)) {
          span = tempOffset.dx - offsetX;
          if (span.moreOrEqual(size.width)) {
            nextOffset = Offset(offsetX, offset.dy);
          }
        } else {
          offsetX = tempOffset.dx;
          span = 0;
        }
      }
    }
    return nextOffset;
  }

  Widget _buildSizeBox(Widget child, int index) {
    return ValueListenableBuilder(
      valueListenable: _dragWidgetSizeNotifier,
      builder: (_, size, child) {
        return SizedBox.fromSize(size: size, child: child!);
      },
      child: child,
    );
  }

  Widget _buildInactivate(Widget child) {
    return ValueListenableBuilder(
      valueListenable: _animating,
      builder: (_, animating, child) {
        if (animating) {
          return ActivateBox(child: child!);
        } else {
          return child!;
        }
      },
      child: child,
    );
  }

  Widget _buildShake(Widget child) {
    // §10.5: the wobble is continuous rotation, so under reduced motion it stops
    // entirely rather than being shortened — `.repeat()` never goes through the
    // framework's 5 %-duration path. The card stays draggable; only the
    // "this can be moved" hint goes away (the handle mode has its own affordance).
    if (!FluxoraMotionSet.of(reduceMotion: _reduceMotion).loopEnabled) {
      _shakeController.stop();
      return child;
    }
    final random = 0.7 + Random().nextDouble() * 0.3;
    _shakeController.stop();
    _shakeController.repeat(reverse: true);
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (_, child) {
        return Transform.rotate(
          angle: _shakeAnimation.value * random,
          child: child!,
        );
      },
      child: child,
    );
  }

  Widget _buildDraggable({
    required Widget childWhenDragging,
    required Widget feedback,
    required Widget item,
    required int index,
    bool isDeletable = true,
  }) {
    if (!widget.reorderEnabled) return item;
    final target = DragTarget<int>(
      builder: (_, _, _) {
        // With a handle the card stays live: the handle is the only drag
        // source, so nothing needs to be absorbed to avoid a gesture fight.
        // Without one the original behaviour stands.
        return widget.dragHandleBuilder == null
            ? AbsorbPointer(child: item)
            : item;
      },
      onWillAcceptWithDetails: (_) {
        debouncer.call(FunctionTag.handleWill, _handleWill, args: [index]);
        return false;
      },
    );
    final shakeTarget = ValueListenableBuilder(
      valueListenable: _animating,
      builder: (_, animating, child) {
        if (animating) {
          return target;
        } else {
          return child!;
        }
      },
      child: ValueListenableBuilder(
        valueListenable: _dragIndexNotifier,
        builder: (_, dragIndex, child) {
          if (dragIndex == index) {
            return child!;
          }
          final content = isDeletable
              ? _DeletableContainer(
                  onDelete: () {
                    _handleDelete(index);
                  },
                  child: child!,
                )
              : child!;
          // Handle mode is an explicit affordance: the wobble exists to say
          // "these cards can be moved", which the visible handle already says.
          // Keeping it would leave the profiles grid jiggling forever.
          if (widget.dragHandleBuilder != null) {
            return content;
          }
          return _buildShake(content);
        },
        child: target,
      ),
    );
    if (widget.dragHandleBuilder == null) {
      final draggable = _draggableSource(
        index: index,
        child: shakeTarget,
        feedback: feedback,
        childWhenDragging: childWhenDragging,
      );
      if (widget.itemActionsBuilder == null) return draggable;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          draggable,
          Positioned(top: 0, left: 0, child: widget.itemActionsBuilder!(index)),
        ],
      );
    }

    // Handle mode: only the handle starts a drag, so the card keeps its own tap
    // and long-press. The card dims while its handle is being dragged, matching
    // what a whole-card drag does.
    return Stack(
      children: [
        ValueListenableBuilder<int>(
          valueListenable: _dragIndexNotifier,
          builder: (_, dragIndex, child) {
            return Opacity(opacity: dragIndex == index ? 0.6 : 1, child: child);
          },
          child: shakeTarget,
        ),
        Positioned(
          top: 0,
          right: 0,
          child: _draggableSource(
            index: index,
            child: widget.dragHandleBuilder!(index),
            feedback: feedback,
            childWhenDragging: const SizedBox.shrink(),
            // A handle is an explicit affordance, so drag starts immediately —
            // making the user hold it first would be a surprise. This is also
            // why the handle needs no long-press arbitration with the card.
            immediate: true,
          ),
        ),
      ],
    );
  }

  Widget _draggableSource({
    required int index,
    required Widget child,
    required Widget feedback,
    required Widget childWhenDragging,
    bool immediate = false,
  }) {
    if (immediate || (system.isDesktop && !widget.longPressToDrag)) {
      return Draggable(
        childWhenDragging: childWhenDragging,
        data: index,
        feedback: feedback,
        onDragStarted: () {
          _handleDragStarted(index);
        },
        onDragUpdate: (details) {
          _handleDragUpdate(details);
        },
        onDragEnd: (details) {
          _handleDragEnd(details);
        },
        child: child,
      );
    }
    return LongPressDraggable(
      childWhenDragging: childWhenDragging,
      data: index,
      feedback: feedback,
      onDragStarted: () {
        _handleDragStarted(index);
      },
      onDragUpdate: (details) {
        _handleDragUpdate(details);
      },
      onDragEnd: (details) {
        _handleDragEnd(details);
      },
      child: child,
    );
  }

  Widget _builderItem(int index) {
    final gridItem = _childrenNotifier.value[index];
    final child = gridItem.child;
    return GridItem(
      // Carry the host's key through so a reorder can be mapped back to the
      // model: `onUpdate` reads `SuperGridState.children` and matches on these.
      // The dashboard passes no key, so this stays a no-op there.
      key: gridItem.key,
      mainAxisCellCount: gridItem.mainAxisCellCount,
      crossAxisCellCount: gridItem.crossAxisCellCount,
      isDeletable: gridItem.isDeletable,
      child: Builder(
        builder: (context) {
          _itemContexts[index] = context;
          final childWhenDragging = ActivateBox(
            child: Opacity(
              opacity: 0.6,
              child: _buildSizeBox(CommonCard(child: child), index),
            ),
          );
          final feedback = ActivateBox(
            child: _buildSizeBox(
              CommonCard(child: Material(elevation: 6, child: child)),
              index,
            ),
          );
          return _buildTransform(
            _buildDraggable(
              childWhenDragging: childWhenDragging,
              feedback: feedback,
              item: child,
              index: index,
              isDeletable: gridItem.isDeletable,
            ),
            index,
          );
        },
      ),
    );
  }

  Widget _buildFakeTransformWidget() {
    return ValueListenableBuilder<bool>(
      valueListenable: _animating,
      builder: (_, animating, _) {
        final index = _dragIndexNotifier.value;
        if (!animating || _fakeDragWidgetAnimation == null || index == -1) {
          return Container();
        }
        return _buildSizeBox(
          AnimatedBuilder(
            animation: _fakeDragWidgetAnimation!,
            builder: (_, child) {
              return Transform.translate(
                offset: _fakeDragWidgetAnimation!.value,
                child: child!,
              );
            },
            child: ActivateBox(child: _childrenNotifier.value[index].child),
          ),
          index,
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollable = null;
    _fakeDragWidgetController.dispose();
    _shakeController.dispose();
    _transformController.dispose();
    _dragIndexNotifier.dispose();
    _animating.dispose();
    _childrenNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DeferredPointerHandler(
      child: Stack(
        children: [
          _buildInactivate(
            ValueListenableBuilder(
              valueListenable: _childrenNotifier,
              builder: (_, children, _) {
                _onChildrenChange();
                return Grid(
                  axisDirection: AxisDirection.down,
                  crossAxisCount: crossCount,
                  crossAxisSpacing: widget.crossAxisSpacing,
                  mainAxisSpacing: widget.mainAxisSpacing,
                  mainAxisExtent: widget.mainAxisExtent,
                  children: [
                    for (int i = 0; i < children.length; i++) _builderItem(i),
                  ],
                );
              },
            ),
          ),
          _buildFakeTransformWidget(),
        ],
      ),
    );
  }
}

class _DeletableContainer extends StatefulWidget {
  final Widget child;
  final VoidCallback onDelete;

  const _DeletableContainer({required this.child, required this.onDelete});

  @override
  State<_DeletableContainer> createState() => _DeletableContainerState();
}

class _DeletableContainerState extends State<_DeletableContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _deleteButtonVisible = true;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: commonDuration);
    _scaleAnimation = Tween(
      begin: 1.0,
      end: 0.4,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _fadeAnimation = Tween(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Shrink + fade before the item is removed. Under reduced motion the two
    // tweens collapse to zero, but `_handleDel` still awaits `forward()` and
    // therefore still calls `widget.onDelete()` — the business action is not
    // tied to the animation's duration.
    final reduce = FluxoraMotion.ofContext(context).reduceMotion;
    final duration = reduce ? Duration.zero : commonDuration;
    if (_controller.duration != duration) {
      _controller.duration = duration;
    }
  }

  @override
  void didUpdateWidget(_DeletableContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child != widget.child) {
      setState(() {
        _controller.value = 0;
        _deleteButtonVisible = true;
      });
    }
  }

  Future<void> _handleDel() async {
    setState(() {
      _deleteButtonVisible = false;
    });
    await _controller.forward(from: 0);
    widget.onDelete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;
    if (globalState.isAndroidTV) {
      content = InkWell(
        borderRadius: BorderRadius.circular(FluxoraRadius.lg),
        onTap: _handleDel,
        onFocusChange: (focused) {
          setState(() {
            _isFocused = focused;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FluxoraRadius.lg),
            border: _isFocused
                ? Border.all(color: context.colorScheme.error, width: 2.5)
                : Border.all(color: Colors.transparent, width: 2.5),
          ),
          child: ExcludeFocus(child: AbsorbPointer(child: widget.child)),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _controller.view,
          builder: (_, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(opacity: _fadeAnimation.value, child: child!),
            );
          },
          child: content,
        ),
        if (_deleteButtonVisible)
          Positioned(
            top: -8,
            right: -8,
            child: DeferPointer(
              child: SizedBox(
                width: 48,
                height: 48,
                child: IconButton.filled(
                  iconSize: globalState.isAndroidTV ? 18 : 20,
                  padding: const EdgeInsets.all(2),
                  style: globalState.isAndroidTV
                      ? IconButton.styleFrom(
                          backgroundColor: context.colorScheme.error,
                          foregroundColor: context.colorScheme.onError,
                        )
                      : null,
                  onPressed: _handleDel,
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
