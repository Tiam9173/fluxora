import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';

import 'scaffold.dart';
import 'side_sheet.dart';
import 'text.dart';
import 'pop_scope.dart';
import 'glass_surface.dart';

@immutable
class SheetProps {
  final double? maxWidth;
  final double? maxHeight;
  final bool isScrollControlled;
  final bool useSafeArea;
  final bool blur;
  final Color? barrierColor;

  const SheetProps({
    this.maxWidth,
    this.maxHeight,
    this.useSafeArea = true,
    this.isScrollControlled = false,
    this.blur = false,
    this.barrierColor,
  });
}

@immutable
class ExtendProps {
  final double? maxWidth;

  /// Resolves the panel width from the live Navigator viewport on desktop.
  final double Function(double availableWidth)? maxWidthBuilder;
  final bool useSafeArea;
  final bool blur;
  final bool forceFull;

  const ExtendProps({
    this.maxWidth,
    this.maxWidthBuilder,
    this.useSafeArea = true,
    this.blur = false,
    this.forceFull = false,
  });
}

enum SheetType { page, bottomSheet, sideSheet }

typedef SheetBuilder = Widget Function(BuildContext context, SheetType type);

Future<T?> showSheet<T>({
  required BuildContext context,
  required SheetBuilder builder,
  SheetProps props = const SheetProps(),
}) {
  final isMobile = globalState.appState.viewMode == ViewMode.mobile;
  final material = FluxoraMaterial.of(context);
  return switch (isMobile) {
    true => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: props.isScrollControlled,
      constraints: BoxConstraints(
        maxWidth: props.maxWidth ?? 640,
        maxHeight: props.maxHeight ?? double.infinity,
      ),
      barrierColor: props.barrierColor,
      backgroundColor: material.liquid ? Colors.transparent : null,
      builder: (sheetContext) {
        final child = SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: props.isScrollControlled
                  ? MediaQuery.viewInsetsOf(sheetContext).bottom
                  : 0,
            ),
            child: builder(sheetContext, SheetType.bottomSheet),
          ),
        );
        return material.liquid
            ? GlassSurface(
                radius: FluxoraRadius.sheet,
                blur: true,
                floating: true,
                readable: true,
                child: Material(type: MaterialType.transparency, child: child),
              )
            : child;
      },
      sheetAnimationStyle: AnimationStyle(
        duration: FluxoraMotion.ofContext(context).base,
        reverseDuration: FluxoraMotion.ofContext(context).fast,
      ),
      showDragHandle: false,
      useSafeArea: props.useSafeArea,
    ),
    false => showModalSideSheet<T>(
      useSafeArea: props.useSafeArea,
      isScrollControlled: props.isScrollControlled,
      barrierColor: props.barrierColor,
      context: context,
      constraints: BoxConstraints(maxWidth: props.maxWidth ?? 360),
      filter:
          props.blur &&
              !material.liquid &&
              material.style != FluxoraSurfaceStyle.reduced
          ? commonFilter
          : null,
      builder: (_) {
        return builder(context, SheetType.sideSheet);
      },
    ),
  };
}

Future<T?> showExtend<T>(
  BuildContext context, {
  required SheetBuilder builder,
  ExtendProps props = const ExtendProps(),
}) {
  final isMobile = globalState.appState.viewMode == ViewMode.mobile;
  final material = FluxoraMaterial.of(context);
  return switch (isMobile || props.forceFull) {
    true => BaseNavigator.push(context, builder(context, SheetType.page)),
    false => showModalSideSheet<T>(
      useSafeArea: props.useSafeArea,
      context: context,
      constraints: BoxConstraints(maxWidth: props.maxWidth ?? 360),
      maxWidthBuilder: props.maxWidthBuilder,
      filter:
          props.blur &&
              !material.liquid &&
              material.style != FluxoraSurfaceStyle.reduced
          ? commonFilter
          : null,
      builder: (context) {
        return builder(context, SheetType.sideSheet);
      },
    ),
  };
}

class AdaptiveSheetScaffold extends StatelessWidget {
  final SheetType type;
  final Widget body;
  final String title;
  final List<Widget> actions;

  const AdaptiveSheetScaffold({
    super.key,
    required this.type,
    required this.body,
    required this.title,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final material = FluxoraMaterial.of(context);
    final glassOverlay = material.liquid && type != SheetType.page;
    final backgroundColor = glassOverlay
        ? Colors.transparent
        : material.enabled
        ? material.fill(context.colorScheme, floating: true)
        : context.colorScheme.surface;
    final bottomSheet = type == SheetType.bottomSheet;
    final sideSheet = type == SheetType.sideSheet;
    final appBar = AppBar(
      forceMaterialTransparency: bottomSheet || glassOverlay,
      automaticallyImplyLeading: bottomSheet
          ? false
          : actions.isEmpty && sideSheet
          ? false
          : true,
      centerTitle: bottomSheet,
      backgroundColor: backgroundColor,
      title: EmojiText(title),
      actions: genActions([
        if (actions.isEmpty && (sideSheet || bottomSheet)) const CloseButton(),
        ...actions,
      ]),
    );
    final content = bottomSheet
        // B4.1: the sheet background must live on a `Material`, not on a
        // `Container` with a `BoxDecoration`. A decorated box here sits
        // *between* the sheet's `ListTile`s and their nearest `Material`, which
        // hides their ink splashes and trips Flutter's
        // `ListTile background color or ink splashes may be invisible` assertion
        // (`material/list_tile.dart` `_findIntermediateWidget`).
        ? Material(
            color: backgroundColor,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(FluxoraRadius.sheet),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Container(
                    alignment: Alignment.center,
                    height: 4,
                    width: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                appBar,
                Flexible(flex: 1, child: body),
              ],
            ),
          )
        : CommonScaffold(
            appBar: appBar,
            backgroundColor: backgroundColor,
            body: body,
          );

    final isTv = globalState.isAndroidTV;
    return PopScope(
      canPop: !isTv,
      onPopInvokedWithResult: !isTv
          ? null
          : (didPop, result) {
              if (didPop) return;
              if (dismissTvInputFocus()) return;
              if (ModalRoute.of(context)?.isCurrent != true) return;
              Navigator.of(context).pop();
            },
      child: content,
    );
  }
}
