import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:fluxora/common/tokens/fluxora_motion.dart';

Widget animatedSizeForMotion(BuildContext context, Widget child) {
  final motion = FluxoraMotion.ofContext(context);
  return motion.reduceMotion
      ? child
      : AnimatedSize(
          duration: motion.base,
          curve: motion.standard,
          alignment: Alignment.topCenter,
          child: child,
        );
}

class EffectGestureDetector extends StatefulWidget {
  final Widget child;
  final GestureLongPressCallback? onLongPress;
  final GestureTapCallback? onTap;

  const EffectGestureDetector({
    super.key,
    required this.child,
    this.onLongPress,
    this.onTap,
  });

  @override
  State<EffectGestureDetector> createState() => _EffectGestureDetectorState();
}

class _EffectGestureDetectorState extends State<EffectGestureDetector> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    // The press-shrink is a scale change, so reduced motion keeps the state
    // (0.95 while held) but drops the tween — the finger already provides the
    // feedback, the 200 ms ramp is what §10.5 asks to remove.
    final reduce = FluxoraMotion.ofContext(context).reduceMotion;
    return AnimatedScale(
      scale: _scale,
      duration: reduce ? Duration.zero : FluxoraMotion.base,
      curve: Curves.easeOut,
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        onLongPressStart: (_) {
          setState(() {
            _scale = 0.95;
          });
        },
        onTap: widget.onTap,
        onLongPressEnd: (_) {
          setState(() {
            _scale = 1;
          });
        },
        child: widget.child,
      ),
    );
  }
}

class CommonExpandIcon extends StatefulWidget {
  final bool expand;

  const CommonExpandIcon({super.key, this.expand = false});

  @override
  State<CommonExpandIcon> createState() => _CommonExpandIconState();
}

class _CommonExpandIconState extends State<CommonExpandIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _iconTurns;

  static final Animatable<double> _iconTurnTween = Tween<double>(
    begin: 0.0,
    end: 0.5,
  ).chain(CurveTween(curve: Curves.fastOutSlowIn));

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _iconTurns = _animationController.drive(_iconTurnTween);
    if (widget.expand) {
      _animationController.value = pi;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `initState` cannot read `MediaQuery`. Setting the duration here also
    // covers flipping the OS switch mid-session: the next forward/reverse
    // completes in one frame instead of ramping.
    final motion = FluxoraMotion.ofContext(context);
    final duration = motion.base;
    if (_animationController.duration != duration) {
      _animationController.duration = duration;
    }
    if (motion.reduceMotion) {
      _animationController.value = widget.expand ? 1 : 0;
    }
  }

  @override
  void didUpdateWidget(covariant CommonExpandIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expand != widget.expand) {
      if (widget.expand) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController.view,
      builder: (_, child) {
        return RotationTransition(turns: _iconTurns, child: child!);
      },
      child: const Icon(Icons.expand_more),
    );
  }
}

Widget proxyDecorator(Widget child, int index, Animation<double> animation) {
  return AnimatedBuilder(
    animation: animation,
    builder: (_, Widget? child) {
      final double animValue = Curves.easeInOut.transform(animation.value);
      final double scale = lerpDouble(1, 1.02, animValue)!;
      return Transform.scale(scale: scale, child: child);
    },
    child: child,
  );
}
