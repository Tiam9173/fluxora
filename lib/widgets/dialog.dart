import 'dart:math';

import 'package:fluxora/providers/app.dart';
import 'package:fluxora/widgets/pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fluxora/state.dart';
import '../common/tokens/tokens.dart';
import 'glass_surface.dart';
import 'text.dart';

class DialogSectionTitle extends StatelessWidget {
  const DialogSectionTitle(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.only(top: 14, bottom: 8),
  });

  final String title;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      label: title,
      excludeSemantics: true,
      child: DefaultTextStyle(
        style:
            Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: .5,
            ) ??
            const TextStyle(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('[ '),
            Flexible(child: Text(title)),
            const Text(' ]'),
          ],
        ),
      ),
    ),
  );
}

class GlassAlertDialog extends AlertDialog {
  const GlassAlertDialog({
    super.key,
    super.title,
    super.content,
    super.actions,
    super.titlePadding,
    super.contentPadding,
    super.actionsPadding,
    super.insetPadding,
    super.backgroundColor,
    super.scrollable,
  });

  @override
  Widget build(BuildContext context) {
    final dialog = super.build(context);
    // Reuse the SDK's title, focus, scrolling and action layout.
    if (!FluxoraMaterial.of(context).liquid ||
        backgroundColor != null ||
        dialog is! Dialog ||
        dialog.child == null) {
      return dialog;
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: FluxoraElevation.menu,
      insetPadding: dialog.insetPadding,
      insetAnimationDuration: FluxoraMotion.ofContext(context).fast,
      alignment: dialog.alignment,
      constraints: dialog.constraints,
      semanticsRole: dialog.semanticsRole,
      shape: const RoundedRectangleBorder(
        borderRadius: FluxoraRadius.dialogAll,
      ),
      child: GlassSurface(
        radius: FluxoraRadius.dialog,
        floating: true,
        blur: true,
        readable: true,
        child: Material(type: MaterialType.transparency, child: dialog.child),
      ),
    );
  }
}

class CommonDialog extends ConsumerWidget {
  final String title;
  final Widget? titleTrailing;
  final Widget? child;
  final List<Widget>? actions;
  final EdgeInsets? padding;
  final bool overrideScroll;
  final Color? backgroundColor;
  final double maxWidth;
  final bool embedded;

  const CommonDialog({
    super.key,
    required this.title,
    this.titleTrailing,
    this.actions,
    this.child,
    this.padding,
    this.overrideScroll = false,
    this.backgroundColor,
    this.maxWidth = 300,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context, ref) {
    final size = ref.watch(viewSizeProvider);
    final media = MediaQuery.of(context);
    final availableHeight = max(
      0.0,
      min(size.height, media.size.height) -
          media.viewInsets.vertical -
          media.padding.vertical,
    );
    final compactHeight = availableHeight < 400;
    if (embedded) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: GlassSurface(
          floating: true,
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: EmojiText(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      ?titleTrailing,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: overrideScroll
                        ? child ?? const SizedBox()
                        : SingleChildScrollView(child: child),
                  ),
                  if (actions?.isNotEmpty ?? false)
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      children: actions!,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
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
      child: GlassAlertDialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: size.width < 360 ? 16 : 40,
          vertical: compactHeight ? 8 : 24,
        ),
        titlePadding: compactHeight
            ? const EdgeInsets.fromLTRB(16, 12, 16, 8)
            : null,
        actionsPadding: compactHeight
            ? const EdgeInsets.fromLTRB(12, 4, 12, 8)
            : null,
        title: titleTrailing == null
            ? EmojiText(title)
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: EmojiText(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  titleTrailing!,
                ],
              ),
        actions: actions,
        contentPadding:
            padding ??
            (compactHeight
                ? const EdgeInsets.symmetric(horizontal: 16, vertical: 4)
                : null),
        backgroundColor: backgroundColor,
        content: Container(
          constraints: BoxConstraints(
            maxHeight: min(max(0.0, availableHeight - 40), 500),
            maxWidth: maxWidth,
          ),
          width: size.width - 40,
          child: !overrideScroll ? SingleChildScrollView(child: child) : child,
        ),
      ),
    );
  }
}
