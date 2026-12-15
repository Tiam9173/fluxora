import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/widgets/glass_surface.dart';
import 'package:fluxora/widgets/text.dart';

Future<List<String>?> pickPolicyGroups(
  BuildContext context, {
  required String title,
  required Iterable<String> groups,
  required Iterable<String> selected,
  Map<String, String> labels = const {},
  bool allowAutomatic = false,
  bool automatic = false,
  VoidCallback? onAutomatic,
}) {
  final available = groups.toSet();
  return showChoicePicker<String>(
    context,
    title: title,
    multiple: true,
    selected: selected.toSet(),
    options: [
      for (final name in {...selected, ...available})
        ChoiceOption(
          name,
          labels[name] ?? name,
          Icons.account_tree_outlined,
          missing: !available.contains(name),
        ),
    ],
    header: allowAutomatic
        ? (context, edited) => ListTile(
            shape: const RoundedRectangleBorder(
              borderRadius: FluxoraRadius.listItemAll,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: const Icon(Icons.auto_awesome_outlined, size: 20),
            selected: automatic && !edited,
            title: Text(context.l10n.injectionAuto),
            subtitle: Text(context.l10n.injectionGroupsHint),
            trailing: automatic && !edited
                ? const Icon(Icons.check_rounded)
                : null,
            onTap: () {
              onAutomatic?.call();
              Navigator.pop(context);
            },
          )
        : null,
    keepDefault: allowAutomatic && automatic,
  );
}

class ChoiceOption<T> {
  const ChoiceOption(
    this.value,
    this.name,
    this.icon, {
    this.detail,
    this.missing = false,
    this.trailing,
    this.onLongPress,
  });
  final T value;
  final String name;
  final IconData icon;
  final String? detail;
  final bool missing;
  final Widget? trailing;
  final VoidCallback? onLongPress;
}

Future<List<T>?> showChoicePicker<T>(
  BuildContext context, {
  required String title,
  required List<ChoiceOption<T>> options,
  required Set<T> selected,
  bool multiple = false,
  Widget Function(BuildContext, bool edited)? header,
  bool keepDefault = false,
  Widget Function(List<ChoiceOption<T>> visible)? action,
}) {
  final mobile = MediaQuery.sizeOf(context).width < 600;
  final panel = _Picker<T>(
    title: title,
    options: options,
    selected: selected,
    multiple: multiple,
    header: header,
    keepDefault: keepDefault,
    action: action,
  );
  if (mobile) {
    return showModalBottomSheet<List<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .72,
            ),
            child: panel,
          ),
        ),
      ),
    );
  }
  return showDialog<List<T>>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: GlassSurface(
        floating: true,
        readable: true,
        radius: FluxoraRadius.dialog,
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox(
            width: 480,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 560),
              child: panel,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Picker<T> extends StatefulWidget {
  const _Picker({
    required this.title,
    required this.options,
    required this.selected,
    required this.multiple,
    required this.header,
    required this.keepDefault,
    required this.action,
  });
  final String title;
  final List<ChoiceOption<T>> options;
  final Set<T> selected;
  final bool multiple;
  final Widget Function(BuildContext, bool edited)? header;
  final bool keepDefault;
  final Widget Function(List<ChoiceOption<T>> visible)? action;

  @override
  State<_Picker<T>> createState() => _PickerState<T>();
}

class _PickerState<T> extends State<_Picker<T>> {
  final search = TextEditingController();
  bool edited = false;
  late final selected = widget.selected.toSet();
  late List<ChoiceOption<T>> visible = widget.options;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void _filter(String value) {
    final text = value.trim().toLowerCase();
    setState(() {
      visible = text.isEmpty
          ? widget.options
          : widget.options
                .where(
                  (option) =>
                      option.name.toLowerCase().contains(text) ||
                      (option.detail?.toLowerCase().contains(text) ?? false),
                )
                .toList();
    });
  }

  void _select(T value) {
    if (!widget.multiple) {
      Navigator.pop(context, [value]);
      return;
    }
    setState(() {
      edited = true;
      if (!selected.remove(value)) selected.add(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.colorScheme;
    final multi = widget.multiple;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, mobile ? 0 : 12, 16, 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxHeight < 280;
          final header = search.text.isEmpty
              ? widget.header?.call(context, edited)
              : null;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact)
                Row(
                  children: [
                    const SizedBox(width: 4),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.title,
                          style: context.textTheme.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (widget.action != null) widget.action!(visible),
                    const CloseButton(),
                  ],
                ),
              if (widget.options.length > 1)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: compact ? 0 : 10),
                  child: TextField(
                    key: const ValueKey('choice-picker-search'),
                    controller: search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l.search,
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                      suffixIcon: search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l.uiClearSearch,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                search.clear();
                                _filter('');
                              },
                            ),
                    ),
                    onChanged: _filter,
                  ),
                ),
              Flexible(
                child: visible.isEmpty && header == null
                    ? SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(child: Text(l.noData)),
                        ),
                      )
                    : ListView.separated(
                        key: ValueKey(search.text),
                        shrinkWrap: true,
                        itemCount: visible.length + (header == null ? 0 : 1),
                        separatorBuilder: (_, _) => const SizedBox(height: 4),
                        padding: EdgeInsets.zero,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemBuilder: (context, index) {
                          if (header != null && index == 0) return header;
                          final option =
                              visible[header == null ? index : index - 1];
                          final checked = selected.contains(option.value);
                          final detail = [
                            if (option.detail != null) option.detail!,
                            if (option.missing) l.domainUnavailable,
                          ].join(' · ');
                          final color = option.missing
                              ? colors.error
                              : checked
                              ? colors.primary
                              : colors.onSurfaceVariant;
                          return Semantics(
                            checked: multi ? checked : null,
                            selected: multi ? null : checked,
                            child: ListTile(
                              shape: const RoundedRectangleBorder(
                                borderRadius: FluxoraRadius.listItemAll,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              horizontalTitleGap: 10,
                              minLeadingWidth: 20,
                              minTileHeight: 50,
                              selected: checked,
                              selectedTileColor: colors.primary.withValues(
                                alpha: .10,
                              ),
                              leading: multi
                                  ? null
                                  : Icon(option.icon, color: color, size: 20),
                              title: TooltipText(
                                text: Text(
                                  option.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.bodyLarge?.copyWith(
                                    fontWeight: checked
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              subtitle: detail.isEmpty
                                  ? null
                                  : TooltipText(
                                      text: Text(
                                        detail,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: option.missing
                                                  ? colors.error
                                                  : colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                              trailing:
                                  option.trailing ??
                                  Icon(
                                    multi
                                        ? checked
                                              ? Icons.check_box_rounded
                                              : Icons
                                                    .check_box_outline_blank_rounded
                                        : checked
                                        ? Icons.check_circle_rounded
                                        : Icons.circle_outlined,
                                    color: color,
                                    size: 21,
                                  ),
                              onLongPress: option.onLongPress,
                              onTap: option.missing && (!multi || !checked)
                                  ? null
                                  : () => _select(option.value),
                            ),
                          );
                        },
                      ),
              ),
              if (multi)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6, top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.keepDefault && !edited
                              ? l.defaultText
                              : l.selectedCountTitle(selected.length),
                          style: context.textTheme.labelLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.header != null &&
                          (selected.isNotEmpty ||
                              widget.keepDefault && !edited))
                        IconButton(
                          tooltip: l.clear,
                          icon: const Icon(Icons.remove_done_rounded),
                          onPressed: () => setState(() {
                            selected.clear();
                            edited = true;
                          }),
                        ),
                      FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          widget.keepDefault && !edited
                              ? null
                              : selected.toList(),
                        ),
                        child: Text(l.confirm),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
