import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';
import 'common.dart';
import 'icon_library.dart';
import 'notification_switch_card.dart';

bool _stackGroupActions(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ||
    MediaQuery.textScalerOf(context).scale(1) > 1.4;

/// The inputs that must invalidate a cached group sliver.
///
/// Extracted so the invalidation contract is unit-testable — the cache's whole
/// value is that a stale entry can never be served, and the easy mistake is
/// forgetting one of these.
///
/// Only delay sorting depends on the current delay snapshot.
Object groupSliverCacheKey({
  required bool isExpand,
  required ProxiesSortType sortType,
  required int columns,
  required double itemHeight,
  required Object? delayMap,
  required String? effectiveTestUrl,
}) => (
  isExpand,
  sortType,
  columns,
  itemHeight,
  isExpand && sortType == ProxiesSortType.delay ? delayMap : null,
  isExpand && sortType == ProxiesSortType.delay ? effectiveTestUrl : null,
);

class ProxiesListView extends ConsumerWidget {
  const ProxiesListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(proxiesListStateProvider);

    if (state.groups.isEmpty) {
      return FluxoraEmptyState(
        icon: Icons.dns_outlined,
        title: context.l10n.nullTip(context.l10n.proxies),
      );
    }

    return _ProxyGroupsList(
      groups: state.groups,
      columns: state.columns,
      cardType: state.proxyCardType,
      sortType: state.proxiesSortType,
      currentUnfoldSet: state.currentUnfoldSet,
    );
  }
}

class _ProxyGroupsList extends ConsumerStatefulWidget {
  final List<Group> groups;
  final int columns;
  final ProxyCardType cardType;
  final ProxiesSortType sortType;
  final Set<String> currentUnfoldSet;

  const _ProxyGroupsList({
    required this.groups,
    required this.columns,
    required this.cardType,
    required this.sortType,
    required this.currentUnfoldSet,
  });

  @override
  ConsumerState<_ProxyGroupsList> createState() => _ProxyGroupsListState();
}

abstract class _FlatItem {
  double getHeight(double headerHeight, double itemHeight);
}

class _HeaderItem extends _FlatItem {
  final Group group;
  _HeaderItem(this.group);

  @override
  double getHeight(double headerHeight, double itemHeight) => headerHeight;
}

class _SpacingItem extends _FlatItem {
  final double height;
  _SpacingItem(this.height);

  @override
  double getHeight(double headerHeight, double itemHeight) => height;
}

class _RowItem extends _FlatItem {
  final Group group;
  final List<Proxy> proxies;
  _RowItem(this.group, this.proxies);

  @override
  double getHeight(double headerHeight, double itemHeight) => itemHeight + 8.0;
}

class _ProxyGroupsListState extends ConsumerState<_ProxyGroupsList> {
  final ScrollController _scrollController = ScrollController();

  /// item 6 (Bettbox 1.19.4 alignment) — per-group build cache.
  ///
  /// `_buildRowsSliver` re-ran `getSortProxies` for **every expanded group** on
  /// every build, so an unrelated rebuild (the 1 s tick, a delay update, a
  /// selection change) repeated an O(n log n) sort per group. The entry stores
  /// the group instance and every input that shapes the sliver, so a stale entry
  /// can never be served.
  final Map<String, (Group, Object, Widget)> _sliverCache = {};

  /// Everything the cached sliver depends on besides the group itself.
  ///
  /// `delayMap` is in the key because the delay sort reads it through
  /// `getDelayProvider` while the `Group` instance stays the same across a delay
  /// update — without it the sort order would go stale the moment a probe
  /// returned. See [groupSliverCacheKey].
  (Object,) _cacheKeyFor(Group group, double itemHeight) {
    final isExpand = widget.currentUnfoldSet.contains(group.name);
    final effectiveTestUrl =
        isExpand && widget.sortType == ProxiesSortType.delay
        ? ref.watch(getRealTestUrlProvider(group.testUrl))
        : null;
    return (
      groupSliverCacheKey(
        isExpand: isExpand,
        sortType: widget.sortType,
        columns: widget.columns,
        itemHeight: itemHeight,
        delayMap: globalState.appState.delayMap,
        effectiveTestUrl: effectiveTestUrl,
      ),
    );
  }

  void _invalidateCache() => _sliverCache.clear();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Measure / text-scale changes reshape every row.
    _invalidateCache();
  }

  @override
  void didUpdateWidget(_ProxyGroupsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columns != widget.columns ||
        oldWidget.cardType != widget.cardType) {
      _invalidateCache();
    } else if (!identical(oldWidget.groups, widget.groups)) {
      final names = {for (final group in widget.groups) group.name};
      _sliverCache.removeWhere((name, _) => !names.contains(name));
    }
  }

  void _handleToggle(String groupName) {
    final tempUnfoldSet = Set<String>.from(widget.currentUnfoldSet);
    if (tempUnfoldSet.contains(groupName)) {
      tempUnfoldSet.remove(groupName);
    } else {
      tempUnfoldSet.add(groupName);
    }
    globalState.appController.updateCurrentUnfoldSet(tempUnfoldSet);
  }

  double _getHeaderHeight([Group? group]) {
    final measure = globalState.measure;
    final contentRowHeight = [
      52.0,
      measure.titleMediumHeight + 4 + measure.labelMediumHeight,
    ].reduce((a, b) => a > b ? a : b);
    return 28.0 +
        contentRowHeight +
        (group != null &&
                widget.currentUnfoldSet.contains(group.name) &&
                _stackGroupActions(context)
            ? 48
            : 0);
  }

  void _scrollToSelected(String groupName) {
    if (!_scrollController.hasClients) return;
    final selectedName = ref
        .read(getSelectedProxyNameProvider(groupName))
        .getSafeValue('');
    final group = widget.groups.getGroup(groupName);
    final sourceProxies =
        ref.read(groupsProvider).getGroup(groupName)?.all ?? const <Proxy>[];
    final notice = getSelectedNodeLocateNotice(
      selectedName: selectedName,
      sourceProxies: sourceProxies,
      visibleProxies: group?.all ?? const <Proxy>[],
    );
    if (notice != null) {
      context.showSnackBar(notice);
      return;
    }
    if (group == null) return;

    final headerHeight = _getHeaderHeight();
    final itemHeight = getItemHeight(widget.cardType);

    final tempFlatItems = _buildFlatItems();
    var targetIndex = -1;
    for (var i = 0; i < tempFlatItems.length; i++) {
      final item = tempFlatItems[i];
      if (item is _HeaderItem && item.group.name == groupName) {
        targetIndex = i;
        break;
      }
    }
    if (targetIndex < 0) return;

    var targetOffset = 0.0;
    for (var i = 0; i < targetIndex; i++) {
      final item = tempFlatItems[i];
      targetOffset += item.getHeight(
        item is _HeaderItem ? _getHeaderHeight(item.group) : headerHeight,
        itemHeight,
      );
    }

    final sortedProxies = globalState.appController.getSortProxies(
      proxies: group.all,
      sortType: widget.sortType,
      testUrl: group.testUrl,
    );
    final proxyIndex = sortedProxies.indexWhere((p) => p.name == selectedName);
    if (proxyIndex < 0) return;
    final rowIndex = proxyIndex ~/ widget.columns;
    targetOffset += _getHeaderHeight(group) + 8.0;
    targetOffset += rowIndex * (itemHeight + 8.0);

    final offset = targetOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    final motion = FluxoraMotion.ofContext(context);
    if (motion.reduceMotion) {
      _scrollController.jumpTo(offset);
    } else {
      _scrollController.animateTo(
        offset,
        duration: motion.slow,
        curve: FluxoraMotion.standard,
      );
    }
  }

  List<_FlatItem> _buildFlatItems() {
    final flatItems = <_FlatItem>[];
    for (final group in widget.groups) {
      flatItems.add(_HeaderItem(group));
      flatItems.add(_SpacingItem(8.0));

      final isExpand = widget.currentUnfoldSet.contains(group.name);
      if (isExpand) {
        final sortedProxies = globalState.appController.getSortProxies(
          proxies: group.all,
          sortType: widget.sortType,
          testUrl: group.testUrl,
        );

        for (var i = 0; i < sortedProxies.length; i += widget.columns) {
          final end = (i + widget.columns < sortedProxies.length)
              ? i + widget.columns
              : sortedProxies.length;
          final chunk = sortedProxies.sublist(i, end);
          flatItems.add(_RowItem(group, chunk));
        }
      }
    }
    return flatItems;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// One row of proxy cards for [group] — the same `Row` of `Expanded` cards the
  /// flat-item builder used to produce.
  Widget _buildRow(Group group, List<Proxy> proxies, double itemHeight) {
    final cardWidgets = <Widget>[];
    for (var i = 0; i < widget.columns; i++) {
      if (i < proxies.length) {
        final proxy = proxies[i];
        cardWidgets.add(
          Expanded(
            child: ProxyCard(
              key: ValueKey('${group.name}.${proxy.name}'),
              proxy: proxy,
              groupName: group.name,
              type: widget.cardType,
              groupType: group.type,
              testUrl: group.testUrl,
            ),
          ),
        );
      } else {
        cardWidgets.add(const Expanded(child: SizedBox()));
      }
    }

    final rowChildren = <Widget>[];
    for (var i = 0; i < cardWidgets.length; i++) {
      rowChildren.add(cardWidgets[i]);
      if (i < cardWidgets.length - 1) {
        rowChildren.add(const SizedBox(width: 8));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: itemHeight,
        child: Row(children: rowChildren),
      ),
    );
  }

  /// The group's proxy rows, or an empty sliver when the group is collapsed.
  Widget _buildRowsSliver(Group group, double itemHeight) {
    final cacheKey = _cacheKeyFor(group, itemHeight);
    final cached = _sliverCache[group.name];
    if (cached != null &&
        identical(cached.$1, group) &&
        cached.$2 == cacheKey) {
      return cached.$3;
    }

    final sliver = _buildRowsSliverUncached(group, itemHeight);
    _sliverCache[group.name] = (group, cacheKey, sliver);
    return sliver;
  }

  Widget _buildRowsSliverUncached(Group group, double itemHeight) {
    if (!widget.currentUnfoldSet.contains(group.name)) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final sortedProxies = globalState.appController.getSortProxies(
      proxies: group.all,
      sortType: widget.sortType,
      testUrl: group.testUrl,
    );
    final rowCount =
        (sortedProxies.length + widget.columns - 1) ~/ widget.columns;

    return SliverVariedExtentList.builder(
      itemCount: rowCount,
      itemExtentBuilder: (index, _) => itemHeight + 8.0,
      itemBuilder: (context, index) {
        final start = index * widget.columns;
        final end = (start + widget.columns < sortedProxies.length)
            ? start + widget.columns
            : sortedProxies.length;
        return _buildRow(group, sortedProxies.sublist(start, end), itemHeight);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobileView = ref.watch(isMobileViewProvider);
    final itemHeight = getItemHeight(widget.cardType);
    const horizontal = EdgeInsets.symmetric(horizontal: 16);

    // item 6 (Bettbox 1.19.3 alignment) — group headers are pinned. The previous
    // `ListView.builder` + flat-item model kept them scrolling away; the sliver
    // conversion preserves the same per-item extents, so `_scrollToSelected`'s
    // offset arithmetic is unchanged.
    return CommonScrollBar(
      controller: _scrollController,
      child: CustomScrollView(
        key: const PageStorageKey<String>('proxies_list'),
        controller: _scrollController,
        slivers: [
          const SliverPadding(padding: EdgeInsets.only(top: 16)),
          for (final group in widget.groups)
            SliverMainAxisGroup(
              key: ValueKey(group.name),
              slivers: [
                SliverPadding(
                  padding: horizontal,
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    delegate: _GroupHeaderDelegate(
                      extent: _getHeaderHeight(group),
                      builder: () {
                        final isExpand = widget.currentUnfoldSet.contains(
                          group.name,
                        );
                        return _GroupHeader(
                          key: ValueKey('header_${group.name}'),
                          group: group,
                          isExpand: isExpand,
                          onToggle: () => _handleToggle(group.name),
                          cardType: widget.cardType,
                          columns: widget.columns,
                          onLongPress: () => showNotificationSwitchCard(
                            context,
                            initialGroupName: group.name,
                          ),
                          onScrollToSelected: () =>
                              _scrollToSelected(group.name),
                        );
                      },
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverPadding(
                  padding: horizontal,
                  sliver: _buildRowsSliver(group, itemHeight),
                ),
              ],
            ),
          SliverPadding(
            padding: EdgeInsets.only(
              bottom:
                  (globalState.isAndroidTV ? 48.0 : 24.0) +
                  (isMobileView
                      ? getFloatingBottomBarReserveHeight(context)
                      : 0),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pins a `_GroupHeader` at the top of the viewport while its group scrolls.
class _GroupHeaderDelegate extends SliverPersistentHeaderDelegate {
  _GroupHeaderDelegate({required this.extent, required this.builder});

  final double extent;
  final Widget Function() builder;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: builder());
  }

  // The parent only rebuilds this delegate when its own state (unfold set,
  // filters, card type) changes, so an unconditional rebuild is correct here and
  // avoids comparing closures.
  @override
  bool shouldRebuild(covariant _GroupHeaderDelegate oldDelegate) => true;
}

class _GroupHeader extends ConsumerWidget {
  final Group group;
  final bool isExpand;
  final VoidCallback onToggle;
  final ProxyCardType cardType;
  final int columns;
  final VoidCallback? onLongPress;
  final VoidCallback? onScrollToSelected;

  const _GroupHeader({
    super.key,
    required this.group,
    required this.isExpand,
    required this.onToggle,
    required this.cardType,
    required this.columns,
    this.onLongPress,
    this.onScrollToSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconStyle = ref.watch(
      proxiesStyleSettingProvider.select((s) => s.iconStyle),
    );
    final icon = ref.watch(proxyIconProvider(group.name));
    final selectedProxyName = ref
        .watch(getSelectedProxyNameProvider(group.name))
        .getSafeValue('');

    return GestureDetector(
      onLongPress: onLongPress,
      child: FluxoraCard(
        filled: true,
        onTap: onToggle,
        // Zero padding keeps the explicit 16/12 inset below, so the list's fixed
        // item extent is unchanged.
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _buildIcon(context, ref, iconStyle, icon),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        EmojiText(
                          group.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        EmojiText(
                          '${group.type.name}${selectedProxyName.isEmpty ? '' : ' · $selectedProxyName'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelMedium?.toLight,
                        ),
                      ],
                    ),
                  ),
                  if (group.type.isComputedSelected)
                    GroupSelectionControl(group: group),
                  if (isExpand && !_stackGroupActions(context)) ...[
                    _buildActions(ref),
                    const SizedBox(width: 6),
                  ],
                  IconButton.filledTonal(
                    key: ValueKey('toggle-group-${group.name}'),
                    visualDensity: VisualDensity.compact,
                    icon: CommonExpandIcon(expand: isExpand),
                    onPressed: onToggle,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.focused)) {
                          return context.colorScheme.primary.withValues(
                            alpha: 0.2,
                          );
                        }
                        return null;
                      }),
                    ),
                  ),
                ],
              ),
              if (isExpand && _stackGroupActions(context))
                SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [_buildActions(ref)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(WidgetRef ref) => FluxoraActionCapsule(
    key: ValueKey('group-actions-${group.name}'),
    children: [
      IconButton(
        icon: const Icon(Icons.adjust),
        onPressed: onScrollToSelected,
        tooltip: appLocalizations.locate,
      ),
      AnimatedBuilder(
        animation: delayTestCoordinator,
        builder: (_, _) => IconButton(
          icon: delayTestCoordinator.isTestingGroup(group.name)
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.network_ping),
          onPressed: delayTestCoordinator.isTesting
              ? null
              : () => _delayTest(ref),
          tooltip: appLocalizations.startTest,
        ),
      ),
    ],
  );

  String _groupIconTooltip(BuildContext context) =>
      context.l10n.uiChangeGroupIcon;

  Future<void> _chooseGroupIcon(BuildContext context, WidgetRef ref) async {
    final selectedIcon = await showProxyIconLibrary(
      context,
      groupName: group.name,
      selected: ref.read(proxyIconProvider(group.name)),
    );
    if (selectedIcon == null || !context.mounted) return;
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.withGroupIcon(group.name, selectedIcon));
  }

  Widget _buildIcon(
    BuildContext context,
    WidgetRef ref,
    ProxiesIconStyle style,
    String icon,
  ) {
    final hasCustomIcon = icon.isNotEmpty;
    if (style == ProxiesIconStyle.none && !hasCustomIcon) {
      return const SizedBox();
    }
    const iconSize = 40.0;
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Tooltip(
        message: _groupIconTooltip(context),
        child: InkWell(
          key: ValueKey('change-group-icon-${group.name}'),
          borderRadius: BorderRadius.circular(FluxoraRadius.md),
          onTap: () => _chooseGroupIcon(context, ref),
          child: Container(
            width: iconSize,
            height: iconSize,
            alignment: Alignment.center,
            padding: style == ProxiesIconStyle.standard
                ? const EdgeInsets.all(6)
                : EdgeInsets.zero,
            decoration: style == ProxiesIconStyle.standard
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(FluxoraRadius.md),
                    color: context.colorScheme.secondaryContainer,
                  )
                : BoxDecoration(
                    borderRadius: BorderRadius.circular(FluxoraRadius.md),
                  ),
            clipBehavior: Clip.antiAlias,
            child: IconTheme.merge(
              data: IconThemeData(color: context.colorScheme.primary),
              child: CommonTargetIcon(
                src: icon,
                size: iconSize - (style == ProxiesIconStyle.standard ? 12 : 8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delayTest(WidgetRef ref) async {
    await delayTest(
      group.all,
      testUrl: group.testUrl,
      groupName: group.name,
      visibleOnly: ref.read(queryProvider).isNotEmpty,
    );
  }
}
