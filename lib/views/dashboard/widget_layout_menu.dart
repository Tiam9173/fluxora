import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/providers/providers.dart';

/// Shared by the card and the dashboard editor; changes retain the widget order.
class DashboardWidgetLayoutMenu extends ConsumerWidget {
  const DashboardWidgetLayoutMenu({
    super.key,
    required this.widgetType,
    this.onChanged,
  });

  final DashboardWidget widgetType;
  final ValueChanged<DashboardWidgetLayout>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      appSettingProvider.select(
        (state) => state.dashboardWidgetLayouts[widgetType.name],
      ),
    );
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    return PopupMenuButton<DashboardWidgetLayout>(
      tooltip: chinese ? '组件尺寸' : 'Widget size',
      icon: const Icon(Icons.aspect_ratio_rounded, size: 19),
      constraints: const BoxConstraints(minWidth: 160),
      onSelected: (layout) {
        final settings = ref.read(appSettingProvider.notifier);
        settings.updateState((state) {
          final layouts = Map<String, String>.of(state.dashboardWidgetLayouts);
          if (layout == DashboardWidgetLayout.original) {
            layouts.remove(widgetType.name);
          } else {
            layouts[widgetType.name] = layout.name;
          }
          return state.copyWith(dashboardWidgetLayouts: layouts);
        });
        onChanged?.call(layout);
      },
      itemBuilder: (_) => [
        for (final layout in widgetType.supportedLayouts)
          CheckedPopupMenuItem(
            key: ValueKey('size-${widgetType.name}-${layout.name}'),
            value: layout,
            checked:
                layout ==
                widgetType.resolveLayout(
                  DashboardWidgetLayout.fromName(current),
                ),
            child: Text(
              layout == DashboardWidgetLayout.original
                  ? (chinese ? '默认尺寸' : 'Default size')
                  : layout.label,
            ),
          ),
      ],
    );
  }
}
