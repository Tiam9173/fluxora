import 'dart:async';
import 'dart:math';

import 'package:fluxora/state.dart';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:fluxora/widgets/preview_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'widget_preview.dart';
import 'widget_layout_menu.dart';

final customDashboardTitleProvider =
    StateNotifierProvider<CustomDashboardTitleNotifier, String?>((ref) {
      return CustomDashboardTitleNotifier();
    });

/// Colour of the customised home title. `null` means "follow the theme", which
/// is also what the reset option stores — a colour chosen once should not
/// outlive the title it was chosen for.
final customDashboardTitleColorProvider =
    StateNotifierProvider<CustomDashboardTitleColorNotifier, int?>((ref) {
      return CustomDashboardTitleColorNotifier();
    });

const customDashboardTitleColorKey = 'custom_dashboard_title_color';

class CustomDashboardTitleColorNotifier extends StateNotifier<int?> {
  CustomDashboardTitleColorNotifier() : super(null) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    state = prefs?.getInt(customDashboardTitleColorKey);
  }

  Future<void> updateColor(int? color) async {
    state = color;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (color == null) {
      prefs?.remove(customDashboardTitleColorKey);
    } else {
      prefs?.setInt(customDashboardTitleColorKey, color);
    }
  }
}

class CustomDashboardTitleNotifier extends StateNotifier<String?> {
  CustomDashboardTitleNotifier() : super(null) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    state = prefs?.getString(customDashboardTitleKey);
  }

  Future<void> updateTitle(String? title) async {
    state = title;
    final prefs = await preferences.sharedPreferencesCompleter.future;
    if (title == null) {
      prefs?.remove(customDashboardTitleKey);
    } else {
      prefs?.setString(customDashboardTitleKey, title);
    }
  }
}

/// Total grid columns for a dashboard [viewWidth] logical pixels wide.
///
/// Grows in steps of four so a 4-cell card keeps its proportion. The floor of 8
/// is what makes an 8-cell card a full row on a narrow window.
int dashboardColumnCount(double viewWidth) =>
    max(4 * ((viewWidth / 320).ceil()), 8);

/// The grid span a dashboard item actually takes.
///
/// Keep the connection card full-width on phones and compact on desktop.
GridItem dashboardGridItemFor(
  GridItem item,
  int columns, {
  DashboardWidgetLayout layout = DashboardWidgetLayout.original,
}) {
  final type = DashboardWidget.getDashboardWidget(item);
  if (type != null) layout = type.resolveLayout(layout);
  if (layout == DashboardWidgetLayout.original && type != null) {
    item = type.widget;
  }
  if (layout != DashboardWidgetLayout.original &&
      !identical(item.child, DashboardWidget.startButton.widget.child)) {
    return GridItem(
      key: type == null ? item.key : ValueKey(type),
      crossAxisCellCount: layout.crossAxisCellCount(columns),
      mainAxisCellCount: layout.heightRows,
      isDeletable: item.isDeletable,
      child: type?.variantFor(layout).widget.child ?? item.child,
    );
  }
  if (!identical(item, DashboardWidget.startButton.widget)) return item;
  return GridItem(
    crossAxisCellCount: min(columns, 8),
    mainAxisCellCount: item.mainAxisCellCount,
    isDeletable: item.isDeletable,
    child: item.child,
  );
}

typedef _IsEditWidgetBuilder = Widget Function(bool isEdit);

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  final key = GlobalKey<SuperGridState>();
  final GlobalKey<_DashboardStartSwitchState> _startSwitchKey = GlobalKey();
  final _isEditNotifier = ValueNotifier<bool>(false);
  final _addedWidgetsNotifier = ValueNotifier<List<GridItem>>([]);

  @override
  void initState() {
    super.initState();
    if (globalState.isAndroidTV) {
      globalState.focusDashboardStartSwitch = _requestStartSwitchFocus;
    }
  }

  void _requestStartSwitchFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSwitchKey.currentState?.requestFocus();
    });
  }

  @override
  void dispose() {
    if (globalState.focusDashboardStartSwitch == _requestStartSwitchFocus) {
      globalState.focusDashboardStartSwitch = null;
    }
    _isEditNotifier.dispose();
    _addedWidgetsNotifier.dispose();
    super.dispose();
  }

  Widget _buildIsEdit(_IsEditWidgetBuilder builder) {
    return ValueListenableBuilder(
      valueListenable: _isEditNotifier,
      builder: (_, isEdit, _) {
        return builder(isEdit);
      },
    );
  }

  List<Widget> _buildActions() {
    final showStartSwitch = ref.watch(
      appSettingProvider.select((state) => state.showStartSwitch),
    );
    return [
      _buildIsEdit((isEdit) {
        return isEdit
            ? ValueListenableBuilder(
                valueListenable: _addedWidgetsNotifier,
                builder: (_, addedChildren, child) {
                  if (addedChildren.isEmpty) {
                    return Container();
                  }
                  return child!;
                },
                child: IconButton(
                  onPressed: () {
                    _showAddWidgetsModal();
                  },
                  key: const ValueKey('dashboard-add-components'),
                  tooltip: appLocalizations.add,
                  icon: const Icon(Icons.add_rounded),
                ),
              )
            : SizedBox();
      }),
      _buildIsEdit(
        (isEdit) => isEdit
            ? IconButton(
                key: const ValueKey('dashboard-organize'),
                tooltip: appLocalizations.sort,
                icon: const Icon(Icons.reorder_rounded),
                onPressed: _showOrganize,
              )
            : const SizedBox.shrink(),
      ),
      Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('dashboard-edit-toggle'),
          onTap: _handleUpdateIsEdit,
          onLongPress: () {
            if (!_isEditNotifier.value) {
              _showEditTitleDialog();
            }
          },
          child: _buildIsEdit(
            (isEdit) => Tooltip(
              message: isEdit ? appLocalizations.save : appLocalizations.edit,
              child: Semantics(
                button: true,
                label: isEdit ? appLocalizations.save : appLocalizations.edit,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    isEdit ? Icons.check_rounded : Icons.edit_outlined,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      if (showStartSwitch) _DashboardStartSwitch(key: _startSwitchKey),
    ];
  }

  void _showAddWidgetsModal() {
    showSheet(
      builder: (_, type) {
        return ValueListenableBuilder(
          valueListenable: _addedWidgetsNotifier,
          builder: (_, value, _) {
            return AdaptiveSheetScaffold(
              type: type,
              body: _AddDashboardWidgetModal(
                items: value,
                currentLayouts: ref
                    .read(appSettingProvider)
                    .dashboardWidgetLayouts,
                onAdd: _handleAddWidget,
              ),
              title: appLocalizations.add,
            );
          },
        );
      },
      context: context,
    );
  }

  void _handleAddWidget(GridItem item, DashboardWidgetLayout layout) {
    final type = DashboardWidget.getDashboardWidget(item);
    if (type == null || type == DashboardWidget.startButton) return;
    final grid = key.currentState;
    if (grid == null ||
        grid.children.any(
          (item) =>
              DashboardWidget.getDashboardWidget(item)?.family == type.family,
        )) {
      return;
    }
    layout = type.resolveLayout(layout);

    final layouts = Map<String, String>.of(
      ref.read(appSettingProvider).dashboardWidgetLayouts,
    );
    if (layout == DashboardWidgetLayout.original) {
      layouts.remove(type.name);
    } else {
      layouts[type.name] = layout.name;
    }
    ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(dashboardWidgetLayouts: layouts),
        );

    final columns = dashboardColumnCount(
      ref.read(dashboardStateProvider).viewWidth,
    );
    grid.handleAdd(dashboardGridItemFor(item, columns, layout: layout));
    _addedWidgetsNotifier.value = _addedWidgetsNotifier.value
        .where(
          (item) =>
              DashboardWidget.getDashboardWidget(item)?.family != type.family,
        )
        .toList();
  }

  void _resizeWidget(DashboardWidget entry, DashboardWidgetLayout layout) {
    final grid = key.currentState;
    if (grid == null) return;
    final index = grid.children.indexWhere(
      (item) => DashboardWidget.getDashboardWidget(item) == entry,
    );
    if (index < 0) return;
    grid.updateItem(
      index,
      dashboardGridItemFor(
        grid.children[index],
        dashboardColumnCount(ref.read(dashboardStateProvider).viewWidth),
        layout: layout,
      ),
    );
  }

  void _showOrganize() {
    final grid = key.currentState;
    if (grid == null) return;
    showSheet(
      context: context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.sort,
        body: Consumer(
          builder: (context, ref, _) {
            ref.watch(
              dashboardStateProvider.select((state) => state.dashboardWidgets),
            );
            final items = grid.children;
            return ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final entry = DashboardWidget.getDashboardWidget(items[index])!;
                return ListTile(
                  title: Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: ValueKey('move-up-${entry.name}'),
                        tooltip:
                            '${entry.title} · ${WidgetsLocalizations.of(context).reorderItemUp}',
                        onPressed: index == 0
                            ? null
                            : () => grid.moveItem(index, -1),
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                      IconButton(
                        key: ValueKey('move-down-${entry.name}'),
                        tooltip:
                            '${entry.title} · ${WidgetsLocalizations.of(context).reorderItemDown}',
                        onPressed: index == items.length - 1
                            ? null
                            : () => grid.moveItem(index, 1),
                        icon: const Icon(Icons.arrow_downward_rounded),
                      ),
                      if (entry != DashboardWidget.startButton)
                        DashboardWidgetLayoutMenu(
                          key: ValueKey('layout-${entry.name}'),
                          widgetType: entry,
                          onChanged: (layout) => _resizeWidget(entry, layout),
                        ),
                      IconButton(
                        key: ValueKey('remove-${entry.name}'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).deleteButtonTooltip,
                        onPressed: items[index].isDeletable
                            ? () => grid.removeItem(index)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// The app-bar title, tappable to edit. Rendered through [EmojiText] so a
  /// custom title keeps the same typography (and emoji support) as the default.
  Widget _buildCustomTitle(BuildContext context) {
    final title =
        ref.watch(customDashboardTitleProvider) ?? appLocalizations.dashboard;
    final colorValue = ref.watch(customDashboardTitleColorProvider);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showEditTitleDialog,
      child: EmojiText(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: colorValue == null ? null : TextStyle(color: Color(colorValue)),
      ),
    );
  }

  void _showEditTitleDialog() async {
    final currentTitle = ref.read(customDashboardTitleProvider) ?? '';
    final currentColor = ref.read(customDashboardTitleColorProvider);
    final result = await globalState.showCommonDialog<_DashboardTitleResult>(
      child: _DashboardTitleDialog(
        initialValue: currentTitle,
        initialColor: currentColor,
      ),
    );
    if (result == null) return;
    ref
        .read(customDashboardTitleProvider.notifier)
        .updateTitle(result.title.isEmpty ? null : result.title);
    // A title reset also resets the colour: keeping a colour with no title
    // would silently repaint the default "首页" label later.
    await ref
        .read(customDashboardTitleColorProvider.notifier)
        .updateColor(result.title.isEmpty ? null : result.color);
  }

  void _handleUpdateIsEdit() {
    if (_isEditNotifier.value == true) {
      _handleSave();
    }
    _isEditNotifier.value = !_isEditNotifier.value;
  }

  void _handleSave() {
    final children = key.currentState?.children;
    if (children == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Unknown items are dropped rather than crashing the save: the grid can
      // hand back a re-wrapped `GridItem` (the Hero is widened to the full
      // column count), and one unmappable tile must not cost the whole edit.
      final dashboardWidgets = DashboardWidget.unique(
        children
            .map(DashboardWidget.getDashboardWidget)
            .whereType<DashboardWidget>(),
      );
      // An empty result means the mapping failed wholesale; writing it would
      // wipe the dashboard instead of saving an edit.
      if (dashboardWidgets.isEmpty) return;
      ref
          .read(appSettingProvider.notifier)
          .updateState(
            (state) => system.isAndroid
                ? state.copyWith(
                    mobileDashboardWidgets: dashboardWidgets,
                    dashboardWidgets: dashboardWidgets,
                  )
                : state.copyWith(
                    desktopDashboardWidgets: dashboardWidgets,
                    dashboardWidgets: dashboardWidgets,
                  ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardStateProvider);
    final widgetLayouts = ref.watch(
      appSettingProvider.select((state) => state.dashboardWidgetLayouts),
    );
    final columns = dashboardColumnCount(dashboardState.viewWidth);
    final spacing = 16.ap;
    final isMobileView = ref.watch(isMobileViewProvider);
    final visibleItems = DashboardWidget.unique(dashboardState.dashboardWidgets)
        .where(
          (item) => item.platforms.contains(SupportPlatform.currentPlatform),
        )
        .toList();
    final children = [
      for (final item in visibleItems)
        dashboardGridItemFor(
          item.widget,
          columns,
          layout: DashboardWidgetLayout.fromName(widgetLayouts[item.name]),
        ),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _addedWidgetsNotifier.value = DashboardWidget.values
          .where(
            (item) =>
                item == item.family &&
                !visibleItems.any((v) => v.family == item.family) &&
                item.platforms.contains(SupportPlatform.currentPlatform),
          )
          .map((item) => item.widget)
          .toList();
    });
    return CommonScaffold(
      // The title is the edit entry point: tapping it opens the text + colour
      // editor, so customising does not require entering dashboard edit mode.
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _buildCustomTitle(context)),
          if (globalState.isPre && isMobileView) ...[
            const SizedBox(width: 8),
            const PreviewBadge(compact: true),
          ],
        ],
      ),
      actions: _buildActions(),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(FluxoraSpacing.lg).copyWith(
            bottom:
                16 +
                (isMobileView ? getFloatingBottomBarReserveHeight(context) : 0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIsEdit((isEdit) {
                if (isEdit) {
                  return SystemBackBlock(
                    child: CommonPopScope(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SuperGrid(
                            key: key,
                            crossAxisCount: columns,
                            crossAxisSpacing: spacing,
                            mainAxisSpacing: spacing,
                            mainAxisExtent: 100.ap,
                            children: [
                              for (final item in visibleItems)
                                dashboardGridItemFor(
                                  item.widget,
                                  columns,
                                  layout: DashboardWidgetLayout.fromName(
                                    widgetLayouts[item.name],
                                  ),
                                ),
                            ],
                            itemActionsBuilder: (index) {
                              final items =
                                  key.currentState?.children ?? children;
                              final entry = DashboardWidget.getDashboardWidget(
                                items[index],
                              );
                              if (entry == null ||
                                  entry == DashboardWidget.startButton) {
                                return const SizedBox.shrink();
                              }
                              return Material(
                                color: context.colorScheme.surfaceContainerHigh,
                                shape: const CircleBorder(),
                                child: DashboardWidgetLayoutMenu(
                                  key: ValueKey('quick-layout-${entry.name}'),
                                  widgetType: entry,
                                  onChanged: (layout) =>
                                      _resizeWidget(entry, layout),
                                ),
                              );
                            },
                            onUpdate: () {
                              _handleSave();
                            },
                          ),
                        ],
                      ),
                      onPop: () {
                        _handleUpdateIsEdit();
                        return false;
                      },
                    ),
                  );
                } else {
                  return Grid(
                    crossAxisCount: columns,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    mainAxisExtent: 100.ap,
                    children: [...children],
                  );
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddDashboardWidgetModal extends StatefulWidget {
  final List<GridItem> items;
  final Map<String, String> currentLayouts;
  final void Function(GridItem item, DashboardWidgetLayout layout) onAdd;

  const _AddDashboardWidgetModal({
    required this.items,
    required this.currentLayouts,
    required this.onAdd,
  });

  @override
  State<_AddDashboardWidgetModal> createState() =>
      _AddDashboardWidgetModalState();
}

class _AddDashboardWidgetModalState extends State<_AddDashboardWidgetModal> {
  late final Map<String, DashboardWidgetLayout> _layouts;

  @override
  void initState() {
    super.initState();
    _layouts = {};
    for (final item in widget.items) {
      final type = DashboardWidget.getDashboardWidget(item);
      if (type == null) continue;
      _layouts[type.name] = type.resolveLayout(
        DashboardWidgetLayout.fromName(widget.currentLayouts[type.name]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.all(FluxoraSpacing.lg),
        itemCount: widget.items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: max(1, (constraints.maxWidth / 300).floor()),
          mainAxisExtent: MediaQuery.textScalerOf(context).scale(16) > 22
              ? 360
              : 312,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          final item = widget.items[index];
          final type = DashboardWidget.getDashboardWidget(item)!;
          final layout = _layouts[type.name] ?? DashboardWidgetLayout.original;
          final layoutOptions = <Widget>[
            for (final option in type.supportedLayouts)
              ChoiceChip(
                key: ValueKey('layout-option-${type.name}-${option.name}'),
                label: Text(
                  option == DashboardWidgetLayout.original
                      ? (chinese ? '默认' : 'Default')
                      : option.label,
                ),
                selected: option == layout,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected: (_) => setState(() {
                  _layouts[type.name] = option;
                }),
              ),
          ];
          return CommonCard(
            key: ValueKey('catalog-${type.name}'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        type.icon,
                        size: 20,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          type.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Center(
                      child: DashboardWidgetPreview(type: type, layout: layout),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (MediaQuery.textScalerOf(context).scale(16) > 22)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final option in layoutOptions)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: option,
                            ),
                        ],
                      ),
                    )
                  else
                    Wrap(spacing: 4, runSpacing: 2, children: layoutOptions),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FilledButton.tonalIcon(
                        key: ValueKey('add-${type.name}'),
                        onPressed: () => widget.onAdd(item, layout),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(chinese ? '添加' : 'Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DashboardTitleResult {
  final String title;
  final int? color;

  const _DashboardTitleResult({required this.title, this.color});
}

class _DashboardTitleDialog extends StatefulWidget {
  final String initialValue;
  final int? initialColor;

  const _DashboardTitleDialog({required this.initialValue, this.initialColor});

  @override
  State<_DashboardTitleDialog> createState() => _DashboardTitleDialogState();
}

class _DashboardTitleDialogState extends State<_DashboardTitleDialog> {
  /// Palette for the title. The first swatch is "follow the theme" (null),
  /// which is why the list is `int?` rather than a list of colours.
  static final List<int?> _palette = [
    null,
    FluxoraColors.auroraBlue.toARGB32(),
    FluxoraColors.flowViolet.toARGB32(),
    0xFFB77AE8,
    0xFFFF6B9D,
    0xFFFFB020,
    0xFFFF5252,
    0xFF4CAF50,
  ];

  late final TextEditingController _controller;
  late int? _color;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _color = widget.initialColor;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate(String value) {
    int len = 0;
    for (int i = 0; i < value.length; i++) {
      len += value.codeUnitAt(i) > 127 ? 2 : 1;
    }
    setState(() {
      if (len > 20) {
        _errorText = appLocalizations.titleTooLong;
      } else {
        _errorText = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.customDashboardTitle,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(appLocalizations.cancel),
        ),
        TextButton(
          onPressed: _errorText == null
              ? () {
                  Navigator.of(context).pop(
                    _DashboardTitleResult(
                      title: _controller.text,
                      color: _color,
                    ),
                  );
                }
              : null,
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Have fun with Fluxora',
                errorText: _errorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: _validate,
            ),
            const SizedBox(height: 14),
            Text(
              appLocalizations.titleColor,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final swatch in _palette) _buildSwatch(context, swatch),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwatch(BuildContext context, int? value) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = value == _color;
    final fill = value == null
        ? colorScheme.surfaceContainerHighest
        : Color(value);
    return InkWell(
      onTap: () => setState(() => _color = value),
      borderRadius: BorderRadius.circular(FluxoraRadius.full),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
            width: isSelected ? 2.5 : 1,
          ),
        ),
        child: value == null
            ? Icon(
                Icons.palette_outlined,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              )
            : (isSelected
                  // The tick sits on a user-chosen swatch, so a fixed white
                  // vanishes on pale fills. `readableForeground` picks black or
                  // white by luminance — the same rule the colour page's confirm
                  // button uses.
                  ? Icon(Icons.check, size: 16, color: fill.readableForeground)
                  : null),
      ),
    );
  }
}

class _DashboardStartSwitch extends ConsumerStatefulWidget {
  const _DashboardStartSwitch({super.key});

  @override
  ConsumerState<_DashboardStartSwitch> createState() =>
      _DashboardStartSwitchState();
}

class _DashboardStartSwitchState extends ConsumerState<_DashboardStartSwitch> {
  bool _isDisabled = false;
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    if (globalState.isAndroidTV) {
      _focusNode = FocusNode()..addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode?.removeListener(_onFocusChange);
    _focusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    globalState.isDashboardStartSwitchFocused = _focusNode?.hasFocus ?? false;
  }

  void requestFocus() {
    _focusNode?.requestFocus();
  }

  void _handleStart() async {
    if (_isDisabled) return;
    final isStart = ref.read(runTimeProvider) != null;
    final newState = !isStart;
    setState(() {
      _isDisabled = true;
    });

    try {
      await globalState.appController.updateStatus(newState);
    } catch (e) {
      commonPrint.log('updateStatus failed: $e');
      if (mounted) context.showSnackBar(e.formatError);
    } finally {
      if (mounted) {
        setState(() {
          _isDisabled = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(startButtonSelectorStateProvider);
    final isRestarting = ref.watch(isRestartingCoreProvider);
    final target = ref.watch(connectionTargetProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final runTime = ref.watch(runTimeProvider);
    final isStart = runTime != null;
    final displayStart = !isSmartStopped && isStart;

    final canPress =
        state.isInit &&
        state.hasProfile &&
        target == null &&
        !_isDisabled &&
        !isRestarting &&
        !isSmartStopped;

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Switch(
        focusNode: _focusNode,
        value: displayStart,
        onChanged: canPress ? (_) => _handleStart() : null,
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected) &&
              !states.contains(WidgetState.disabled)) {
            return theme.colorScheme.primary;
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected) &&
              !states.contains(WidgetState.disabled)) {
            return theme.colorScheme.primary.withValues(alpha: 0.2);
          }
          return null;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected) &&
              !states.contains(WidgetState.disabled)) {
            return Colors.transparent;
          }
          return null;
        }),
      ),
    );
  }
}
