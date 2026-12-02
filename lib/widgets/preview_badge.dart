import 'package:fluxora/common/common.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';

class PreviewBadge extends StatelessWidget {
  const PreviewBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!globalState.isPre) return const SizedBox.shrink();
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: chinese ? '预览版' : 'Preview build',
      child: Semantics(
        label: chinese ? '开发预览版' : 'Development preview',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(FluxoraRadius.full),
            border: Border.all(color: scheme.primary.withValues(alpha: .18)),
          ),
          child: Text(
            compact ? 'PRE' : (chinese ? 'PRE · 预览' : 'PRE · Preview'),
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
              letterSpacing: .3,
            ),
          ),
        ),
      ),
    );
  }
}
