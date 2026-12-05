import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/widgets/fade_box.dart';
import 'package:flutter/material.dart';

import 'text.dart';
import 'glass_surface.dart';
import 'section_icon.dart';

class Info {
  final String label;
  final IconData? iconData;

  const Info({required this.label, this.iconData});
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    List<Widget>? actions,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding ?? baseInfoEdgeInsets,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (info.iconData != null) ...[
                  SectionIcon(info.iconData, size: 24),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  flex: 1,
                  child: TooltipText(
                    text: EmojiText(
                      info.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [...actions],
          ),
        ],
      ),
    );
  }
}

class SmoothRoundedRectangleBorder extends RoundedRectangleBorder {
  const SmoothRoundedRectangleBorder({
    super.side,
    super.borderRadius = BorderRadius.zero,
  });

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    switch (side.style) {
      case BorderStyle.none:
        break;
      case BorderStyle.solid:
        final borderRect = borderRadius.resolve(textDirection).toRRect(rect);
        if (side.width <= 0.0) {
          canvas.drawRRect(borderRect, side.toPaint());
        } else {
          final strokeRect = borderRect.deflate(side.width / 2.0);
          final paint = side.toPaint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = side.width
            ..isAntiAlias = true;
          canvas.drawRRect(strokeRect, paint);
        }
    }
  }

  @override
  SmoothRoundedRectangleBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) {
    return SmoothRoundedRectangleBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }
}

class CommonCard extends StatelessWidget {
  const CommonCard({
    super.key,
    bool? isSelected,
    this.type = CommonCardType.plain,
    this.onPressed,
    this.onLongPress,
    this.selectWidget,
    this.radius,
    required this.child,
    this.padding,
    this.enterAnimated = false,
    this.info,
    this.tint,
  }) : isSelected = isSelected ?? false;

  final bool enterAnimated;
  final bool isSelected;
  final void Function()? onPressed;
  final void Function()? onLongPress;
  final Widget? selectWidget;
  final Widget child;
  final EdgeInsets? padding;
  final Info? info;
  final Color? tint;
  final CommonCardType type;
  final double? radius;

  // final WidgetStateProperty<Color?>? backgroundColor;
  // final WidgetStateProperty<BorderSide?>? borderSide;

  BorderSide getBorderSide(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    if (type == CommonCardType.filled &&
        !isSelected &&
        !states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.hovered) &&
        !states.contains(WidgetState.pressed)) {
      return BorderSide.none;
    }
    final hoverColor = isSelected
        ? colorScheme.primary.opacity80
        : colorScheme.primary.opacity60;
    if (states.contains(WidgetState.focused)) {
      return BorderSide(color: colorScheme.primary, width: 2);
    }
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed)) {
      return BorderSide(color: hoverColor);
    }
    final isLight = colorScheme.brightness == Brightness.light;
    final material = FluxoraMaterial.of(context);
    return BorderSide(
      color: isSelected
          ? colorScheme.primary
          : material.enabled
          ? material.border(colorScheme)
          : colorScheme.outlineVariant.withValues(alpha: isLight ? 0.45 : 0.25),
    );
  }

  Color? getBackgroundColor(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final material = FluxoraMaterial.of(context);
    if (material.hasCustomBackground &&
        material.style != FluxoraSurfaceStyle.reduced) {
      if (isSelected) {
        return colorScheme.secondaryContainer.withValues(alpha: .94);
      }
      if (material.enabled && type != CommonCardType.filled) {
        return Colors.transparent;
      }
      return colorScheme.surfaceContainer.withValues(
        alpha: material.cardOpacity,
      );
    }
    if (type == CommonCardType.filled) {
      if (isSelected) {
        return FluxoraMaterial.of(context).enabled
            ? colorScheme.secondaryContainer
            : colorScheme.secondaryContainer.opacity80;
      }
      return colorScheme.surfaceContainer;
    }
    if (material.liquid && material.blurEnabled) {
      return isSelected
          ? colorScheme.primary.withValues(alpha: .12)
          : Colors.transparent;
    }
    if (isSelected) {
      return colorScheme.secondaryContainer;
    }
    return FluxoraMaterial.of(context).enabled
        ? Colors.transparent
        : colorScheme.surfaceContainerLow;
  }

  @override
  Widget build(BuildContext context) {
    // Align the default with the design-system card radius (D4.6: card = lg = 16)
    // instead of the legacy 20, so CommonCard and FluxoraCard share one corner
    // language. Call sites that pass an explicit radius keep their own value.
    final material = FluxoraMaterial.of(context);
    final actualRadius = radius ?? FluxoraRadius.card;
    var childWidget = child;

    if (info != null) {
      childWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoHeader(
            padding: baseInfoEdgeInsets.copyWith(bottom: 0),
            info: info!,
          ),
          Flexible(flex: 1, child: child),
        ],
      );
    }

    if (selectWidget != null && isSelected) {
      final List<Widget> children = [];
      children.add(childWidget);
      children.add(Positioned.fill(child: selectWidget!));
      childWidget = Stack(children: children);
    }

    final isInteractive = onPressed != null || onLongPress != null;
    // Content cards scroll and update together. Their transparent surface and
    // rim share the material; live backdrop lenses belong to floating controls.
    final shape = SmoothRoundedRectangleBorder(
      borderRadius: BorderRadius.circular(actualRadius),
    );
    Widget card = isInteractive
        ? OutlinedButton(
            onLongPress: onLongPress,
            clipBehavior: Clip.antiAlias,
            style: ButtonStyle(
              animationDuration: FluxoraMotion.ofContext(context).fast,
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              shape: WidgetStatePropertyAll(shape),
              foregroundColor: WidgetStatePropertyAll(
                context.colorScheme.onSurface,
              ),
              iconColor: WidgetStatePropertyAll(context.colorScheme.primary),
              iconSize: WidgetStateProperty.all(20),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => getBackgroundColor(context, states),
              ),
              side: WidgetStateProperty.resolveWith(
                (states) => getBorderSide(context, states),
              ),
              minimumSize: WidgetStatePropertyAll(
                isInteractive ? null : Size.zero,
              ),
              tapTargetSize: isInteractive
                  ? null
                  : MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onPressed,
            child: childWidget,
          )
        : Material(
            color: getBackgroundColor(context, const {}),
            shape: shape.copyWith(side: getBorderSide(context, const {})),
            clipBehavior: Clip.antiAlias,
            animationDuration: FluxoraMotion.ofContext(context).fast,
            child: DefaultTextStyle(
              style: context.textTheme.bodyMedium!.copyWith(
                color: context.colorScheme.onSurface,
              ),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: context.colorScheme.primary,
                  size: 20,
                ),
                child: childWidget,
              ),
            ),
          );
    if (material.enabled && type != CommonCardType.filled) {
      card = GlassSurface(
        tint: tint,
        radius: actualRadius,
        border: false,
        child: card,
      );
    }

    return switch (enterAnimated) {
      true => FadeScaleEnterBox(child: card),
      false => card,
    };
  }
}

class SelectIcon extends StatelessWidget {
  const SelectIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.inversePrimary,
      shape: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(FluxoraSpacing.xs),
        child: const Icon(Icons.check, size: 16),
      ),
    );
  }
}
