import 'dart:ui' show PointerDeviceKind;

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:flutter/material.dart';

import 'text.dart';
import 'fluxora/fluxora_status.dart';

class CategoryFilterBar extends StatefulWidget {
  const CategoryFilterBar({super.key, required this.children});

  final List<Widget> children;

  @override
  State<CategoryFilterBar> createState() => _CategoryFilterBarState();
}

class _CategoryFilterBarState extends State<CategoryFilterBar> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    final desktop = switch (Theme.of(context).platform) {
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScrollConfiguration(
          behavior: behavior.copyWith(
            dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
            scrollbars: false,
          ),
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: desktop,
            child: SingleChildScrollView(
              controller: _scrollController,
              primary: false,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(spacing: 8, children: widget.children),
            ),
          ),
        ),
        Divider(
          height: 1,
          color: context.colorScheme.outlineVariant.withValues(alpha: .45),
        ),
      ],
    );
  }
}

class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.avatar,
    this.tooltip,
    this.showCheckmark = true,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;
  final String? tooltip;
  final bool showCheckmark;

  @override
  Widget build(BuildContext context) {
    final chip = ChipTheme(
      data: _selectionTheme(context, selected),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        child: ChoiceChip(
          avatar: avatar,
          label: Text(label),
          selected: selected,
          onSelected: onSelected,
          showCheckmark: showCheckmark,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          chipAnimationStyle: _chipMotion(context),
        ),
      ),
    );
    return tooltip == null ? chip : Tooltip(message: tooltip!, child: chip);
  }
}

ChipThemeData _selectionTheme(BuildContext context, bool selected) {
  final colors = context.colorScheme;
  return ChipTheme.of(context).copyWith(
    shape: const StadiumBorder(),
    side: WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: colors.primary, width: 2);
      }
      return BorderSide(color: colors.outlineVariant);
    }),
    backgroundColor: colors.surfaceContainerLow,
    selectedColor: colors.secondaryContainer,
    checkmarkColor: colors.onSecondaryContainer,
    labelStyle: context.textTheme.labelLarge?.copyWith(
      color: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    ),
  );
}

ChipAnimationStyle _chipMotion(BuildContext context) {
  final animation = AnimationStyle(
    duration: FluxoraMotion.ofContext(context).fast,
    curve: FluxoraMotion.standard,
  );
  return ChipAnimationStyle(
    enableAnimation: animation,
    selectAnimation: animation,
    avatarDrawerAnimation: animation,
    deleteDrawerAnimation: animation,
  );
}

/// Read-only state. It deliberately has no tap action or button semantics.
class StatusCapsule extends StatelessWidget {
  const StatusCapsule({
    super.key,
    required this.label,
    this.status = FluxoraStatusKind.unknown,
    this.icon,
    this.color,
    this.liveRegion = false,
    this.maxLines = 1,
  });

  final String label;
  final FluxoraStatusKind status;
  final IconData? icon;
  final Color? color;
  final bool liveRegion;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? FluxoraStatus.colorOf(context, status);
    final symbol =
        icon ??
        switch (status) {
          FluxoraStatusKind.connected => Icons.check_circle_outline_rounded,
          FluxoraStatusKind.connecting => Icons.hourglass_top_rounded,
          FluxoraStatusKind.disconnected => Icons.pause_circle_outline_rounded,
          FluxoraStatusKind.error => Icons.error_outline_rounded,
          FluxoraStatusKind.warning => Icons.warning_amber_rounded,
          FluxoraStatusKind.unknown => Icons.info_outline_rounded,
        };
    return Semantics(
      label: label,
      liveRegion: liveRegion,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: Color.alphaBlend(
                foreground.withValues(alpha: .08),
                context.colorScheme.surfaceContainerLow,
              ),
              shape: StadiumBorder(
                side: BorderSide(color: foreground.withValues(alpha: .22)),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(symbol, size: 16, color: foreground),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: maxLines,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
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

class CommonChip extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ChipType type;
  final Widget? avatar;
  final TextStyle? labelStyle;

  const CommonChip({
    super.key,
    required this.label,
    this.labelStyle,
    this.onPressed,
    this.avatar,
    this.type = ChipType.action,
  });

  @override
  Widget build(BuildContext context) {
    final focusedBorder = WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: context.colorScheme.primary, width: 2);
      }
      return null;
    });
    final focusedColor = WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return context.colorScheme.primary.withValues(alpha: 0.2);
      }
      return null;
    });

    if (type == ChipType.delete || onPressed == null) {
      return Chip(
        shape: const StadiumBorder(),
        avatar: avatar,
        side: focusedBorder,
        color: focusedColor,
        labelPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
        clipBehavior: Clip.antiAlias,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onDeleted: type == ChipType.delete ? onPressed : null,
        labelStyle: labelStyle,
        label: EmojiText(label),
      );
    }
    return ActionChip(
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      chipAnimationStyle: _chipMotion(context),
      avatar: avatar,
      side: focusedBorder,
      color: focusedColor,
      clipBehavior: Clip.antiAlias,
      labelPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
      onPressed: onPressed,
      labelStyle: labelStyle,
      label: EmojiText(label),
    );
  }
}
