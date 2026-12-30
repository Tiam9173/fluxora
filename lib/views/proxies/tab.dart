import 'dart:math';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../models/common.dart';
import 'card.dart';
import 'common.dart';
import 'notification_switch_card.dart';

typedef ProxyGroupViewKeyMap =
    Map<String, GlobalObjectKey<_ProxyGroupViewState>>;

class ProxiesTabView extends ConsumerStatefulWidget {
  const ProxiesTabView({super.key});

  static Map<String, PageStorageKey> pageListStoreMap = {};

  @override
  ConsumerState<ProxiesTabView> createState() => ProxiesTabViewState();
}

class ProxiesTabViewState extends ConsumerState<ProxiesTabView>
    with TickerProviderStateMixin {
  TabController? _tabController;
  final _hasMoreButtonNotifier = ValueNotifier<bool>(false);
  ProxyGroupViewKeyMap _keyMap = {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(proxiesTabControllerStateProvider, (prev, next) {
      if (prev == next) {
        return;
      }
      if (!stringListEquality.equals(prev?.a, next.a)) {
        _destroyTabController();
        final index = next.a.indexWhere((item) => item == next.b);
        if (mounted) {
          setState(() {
            _updateTabController(next.a.length, index);
          });
        }
      }
    }, fireImmediately: true);
    // Listen for groups change (addition or removal of proxy groups)
    ref.listenManual(groupsProvider, (prev, next) {
      if (prev?.length != next.length ||
          (prev?.isEmpty == true && next.isNotEmpty)) {
        if (mounted) {
          setState(() {});
        }
      }
    });
  }

  @override
  void dispose() {
    _destroyTabController();
    _hasMoreButtonNotifier.dispose();
    super.dispose();
  }

  void scrollToGroupSelected() {
    _keyMap[_visibleGroup?.name]?.currentState?.scrollToSelected();
  }

  // Filtering can remove entire groups. Tab indices belong to the filtered
  // list, even before the selected name is persisted on the next frame.
  Group? get _visibleGroup {
    final index = _tabController?.index;
    if (index == null) return null;
    return ref.read(proxiesTabStateProvider).groups.elementAtOrNull(index);
  }

  Future<void> delayTestCurrentGroup() async {
    final group = _visibleGroup;
    if (group == null) return;
    await delayTest(
      group.all,
      testUrl: group.testUrl,
      groupName: group.name,
      visibleOnly: ref.read(queryProvider).isNotEmpty,
    );
  }

  Widget _buildMoreButton() {
    return Consumer(
      builder: (_, ref, _) {
        final isMobileView = ref.watch(isMobileViewProvider);
        return IconButton(
          key: const ValueKey('proxy-group-picker'),
          tooltip: appLocalizations.proxyGroup,
          onPressed: _showMoreMenu,
          icon: isMobileView
              ? const Icon(Icons.expand_more)
              : const Icon(Icons.chevron_right),
        );
      },
    );
  }

  void _showMoreMenu() {
    showSheet(
      context: context,
      props: SheetProps(isScrollControlled: false),
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(FluxoraSpacing.lg),
            child: Consumer(
              builder: (_, ref, _) {
                final state = ref.watch(proxiesTabControllerStateProvider);
                final groupNames = state.a;
                final currentGroupName = state.b;
                return SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    runSpacing: 8,
                    spacing: 8,
                    children: [
                      for (final groupName in groupNames)
                        CategoryFilterChip(
                          label: groupName,
                          tooltip: groupName,
                          onSelected: (_) {
                            final index = groupNames.indexWhere(
                              (item) => item == groupName,
                            );
                            if (index == -1) return;
                            _tabController?.animateTo(index);
                            _snapPageIfTheControllerCannotFollow();
                            globalState.appController.updateCurrentGroupName(
                              groupName,
                            );
                            Navigator.of(context).pop();
                          },
                          selected: groupName == currentGroupName,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          title: appLocalizations.proxyGroup,
        );
      },
    );
  }

  Widget _buildDelayTestButton() {
    return AnimatedBuilder(
      animation: delayTestCoordinator,
      builder: (_, _) {
        final isTesting = delayTestCoordinator.isTesting;
        return IconButton(
          onPressed: isTesting ? null : delayTestCurrentGroup,
          icon: Icon(Icons.network_ping),
          tooltip: appLocalizations.startTest,
        );
      },
    );
  }

  void _tabControllerListener([int? index]) {
    int? groupIndex = index;
    if (groupIndex == -1) {
      return;
    }
    final appController = globalState.appController;
    if (groupIndex == null) {
      final controller = _tabController;
      if (controller == null) return;
      final anim = controller.animation;
      if (anim != null && anim.value != controller.index.toDouble()) {
        return;
      }
      groupIndex = controller.index;
    }
    final currentGroups = ref.read(proxiesTabStateProvider).groups;
    if (groupIndex < 0 || groupIndex >= currentGroups.length) {
      return;
    }
    final currentGroup = currentGroups[groupIndex];
    if (appController.getCurrentGroupName() == currentGroup.name) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _visibleGroup?.name == currentGroup.name) {
        appController.updateCurrentGroupName(currentGroup.name);
      }
    });
  }

  bool get _reduceMotion => FluxoraMotion.ofContext(context).reduceMotion;

  /// The duration the strip and the page slide use for one group switch.
  ///
  /// Zero under reduced motion. Shortening the animation is not enough: the
  /// framework's 5 % scaling (`animation_controller.dart:651`) only shortens how
  /// long the animation **value** takes to reach its target, while the
  /// simulation itself still runs for the full 300 ms and `TabController` calls
  /// `notifyListeners()` only in `whenCompleteOrCancel`. Measured: the indicator
  /// was on the new group at ~15 ms while `TabBarView` — which reacts to the
  /// index change, not to the animation value — kept painting the previous group
  /// for another ~285 ms (340 ms until the group name committed). A zero
  /// duration takes `_changeIndex`'s immediate branch and makes `TabBarView`
  /// `_jumpToPage`, so strip and grid change together.
  Duration _switchDuration = kTabScrollDuration;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cached for `_updateTabController`, which also runs from an `initState`
    // listener where reading `MediaQuery` is not allowed.
    _switchDuration = _reduceMotion ? Duration.zero : kTabScrollDuration;
  }

  void _destroyTabController() {
    _tabController?.removeListener(_tabControllerListener);
    _tabController?.dispose();
    _tabController = null;
  }

  void _updateTabController(int length, int index) {
    if (length == 0) {
      _destroyTabController();
      return;
    }
    final realIndex = index == -1 ? 0 : index;
    _tabController ??= TabController(
      length: length,
      initialIndex: realIndex,
      animationDuration: _switchDuration,
      vsync: this,
    );
    _tabControllerListener(realIndex);
    _tabController?.addListener(_tabControllerListener);
  }

  /// Rebuilds the controller resting on [index].
  ///
  /// This is the only public lever that makes `TabBarView` re-read the index: on
  /// a controller swap its `didUpdateWidget` does `_currentIndex =
  /// _controller.index` followed by `_jumpToPage`. Pages keep their state — they
  /// are keyed by `GlobalObjectKey` inside `KeepScope`, so nothing remounts.
  void _rebuildTabController(int index) {
    final length = _tabController?.length ?? 0;
    if (length == 0) return;
    _destroyTabController();
    _updateTabController(length, index.clamp(0, length - 1));
  }

  /// Re-syncs the page when the framework cannot follow the index on its own.
  ///
  /// `TabBarView` learns about an index change **only** from a tick of
  /// `controller.animation` that happens while `indexIsChanging`
  /// (`_handleTabControllerAnimationTick`). `AnimationController._animateToInternal`
  /// short-circuits when `target == value`: it returns `TickerFuture.complete()`
  /// and never ticks, and the `whenCompleteOrCancel` that clears
  /// `indexIsChanging` runs in a microtask — so by the next frame the controller
  /// looks settled while `TabBarView` still holds the *previous* target and the
  /// page warp it already started lands there.
  ///
  /// Measured before this guard: `index == 0`, `page == 1.000`, the strip on G1
  /// and G2's nodes on screen — permanently, because nothing re-checks later.
  /// Reproduced by tapping G2 → G1 → G2 → G1 without letting a frame advance.
  ///
  /// The discriminator is `animation.value == index`, which is *exactly* the
  /// condition under which `_animateToInternal` degenerates. Interrupts that
  /// arrive after the slide has moved (1 / 40 / 80 / 150 / 200 ms were measured)
  /// take a real animation, keep ticking and re-warp correctly, so they are left
  /// alone and the normal animation is untouched.
  ///
  /// Reduced motion needs no guard: with `animationDuration == Duration.zero`
  /// `_changeIndex` notifies while `indexIsChanging` is still true and
  /// `TabBarView` jumps in the same frame, so no stale warp can survive.
  void _snapPageIfTheControllerCannotFollow() {
    final controller = _tabController;
    if (controller == null) return;
    if (_switchDuration == Duration.zero) return;
    final value = controller.animation?.value;
    final cannotFollow =
        // A tap on the already selected group is a no-op, not a desync.
        controller.index != controller.previousIndex &&
        value != null &&
        value == controller.index.toDouble();
    if (!cannotFollow) return;
    setState(() => _rebuildTabController(controller.index));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeSettingProvider.select((state) => state.textScale));
    final groups = ref.watch(
      proxiesTabStateProvider.select((state) => state.groups),
    );
    final columns = ref.watch(
      proxiesTabStateProvider.select((state) => state.columns),
    );
    final cardType = ref.watch(
      proxiesTabStateProvider.select((state) => state.proxyCardType),
    );
    final sortType = ref.watch(
      proxiesTabStateProvider.select((state) => state.proxiesSortType),
    );
    final sortNum = ref.watch(
      proxiesTabStateProvider.select((state) => state.sortNum),
    );
    // RC.7: the delay sort's direction. A standalone provider so the Freezed
    // `ProxiesTabState` did not have to change.
    final delayDescending =
        sortType == ProxiesSortType.delay &&
        ref.watch(delaySortDescendingProvider);

    if (groups.isEmpty) {
      return FluxoraEmptyState(
        title: context.l10n.nullTip(context.l10n.proxies),
      );
    }
    // Keep the controller in step with the group count *and* with the switch
    // duration: `TabController` fixes its `animationDuration` at construction,
    // so a change in the OS "reduce motion" setting has to rebuild it.
    if (_tabController != null &&
        (_tabController!.length != groups.length ||
            _tabController!.animationDuration != _switchDuration)) {
      // Read the index **before** destroying: `_destroyTabController` nulls the
      // field, so `_tabController?.index ?? 0` always evaluated to 0 and every
      // group-count change silently jumped the strip back to the first group.
      final previousIndex = _tabController!.index;
      _destroyTabController();
      _updateTabController(
        groups.length,
        previousIndex.clamp(0, groups.length - 1),
      );
    }
    // Also handle case where controller is null but we have groups
    if (_tabController == null && groups.isNotEmpty) {
      _updateTabController(groups.length, 0);
    }

    final ProxyGroupViewKeyMap keyMap = {};
    final children = groups.map((group) {
      final key = GlobalObjectKey<_ProxyGroupViewState>(group.name);
      keyMap[group.name] = key;
      return KeepScope(
        keep: true,
        child: ProxyGroupView(
          key: key,
          group: group,
          columns: columns,
          cardType: cardType,
          sortType: sortType,
          sortNum: sortNum,
          delayDescending: delayDescending,
        ),
      );
    }).toList();
    _keyMap = keyMap;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (scrollNotification) {
            final reserved = _hasMoreButtonNotifier.value ? 48.0 : 0.0;
            _hasMoreButtonNotifier.value =
                scrollNotification.metrics.maxScrollExtent > reserved + .5;
            return false;
          },
          child: ValueListenableBuilder(
            valueListenable: _hasMoreButtonNotifier,
            builder: (_, value, child) {
              return Row(
                children: [
                  Expanded(
                    child: TabBar(
                      controller: _tabController,
                      // `TabBar` calls `animateTo` before `onTap`, so the index has
                      // already moved by the time this runs; the guard only covers
                      // the case where the page cannot follow — see
                      // `_snapPageIfTheControllerCannotFollow`.
                      onTap: (_) => _snapPageIfTheControllerCannotFollow(),
                      // The switch duration comes from the controller
                      // (`_switchDuration`), so reduced motion is handled there and
                      // both the strip and the page move together.
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      dividerColor: Colors.transparent,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      indicator: ShapeDecoration(
                        color: context.colorScheme.secondaryContainer,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: context.colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                      splashBorderRadius: BorderRadius.circular(28),
                      overlayColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.focused)) {
                          return context.colorScheme.primary.withValues(
                            alpha: .16,
                          );
                        }
                        if (states.contains(WidgetState.pressed) ||
                            states.contains(WidgetState.hovered)) {
                          return context.colorScheme.primary.withValues(
                            alpha: .08,
                          );
                        }
                        return Colors.transparent;
                      }),
                      labelColor: context.colorScheme.onSecondaryContainer,
                      unselectedLabelColor:
                          context.colorScheme.onSurfaceVariant,
                      tabs: [
                        for (final group in groups)
                          Tab(
                            height: 56,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onLongPress: () => showNotificationSwitchCard(
                                context,
                                initialGroupName: group.name,
                              ),
                              child: SizedBox(
                                height: 56,
                                child: Padding(
                                  padding: globalState.isAndroidTV
                                      ? const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        )
                                      : EdgeInsets.zero,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      EmojiText(group.name),
                                      if (group.type.isComputedSelected)
                                        GroupSelectionControl(group: group),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (globalState.isAndroidTV) _buildDelayTestButton(),
                  if (value) child!,
                ],
              );
            },
            child: SizedBox(width: 48, child: _buildMoreButton()),
          ),
        ),
        Expanded(
          child: TabBarView(controller: _tabController, children: children),
        ),
      ],
    );
  }
}

class ProxyGroupView extends ConsumerStatefulWidget {
  final Group group;
  final int columns;
  final ProxyCardType cardType;
  final ProxiesSortType sortType;
  final num sortNum;
  final bool delayDescending;

  const ProxyGroupView({
    super.key,
    required this.group,
    required this.columns,
    required this.cardType,
    required this.sortType,
    required this.sortNum,
    this.delayDescending = false,
  });

  @override
  ConsumerState<ProxyGroupView> createState() => _ProxyGroupViewState();
}

class _ProxyGroupViewState extends ConsumerState<ProxyGroupView> {
  late final ScrollController _controller;

  List<Proxy> proxies = [];
  List<Proxy>? _cachedSortedProxies;
  ProxiesSortType? _lastSortType;
  List<Proxy>? _lastProxies;
  String? _lastTestUrl;
  String? _lastEffectiveTestUrl;
  num? _lastSortNum;
  bool? _lastDelayDescending;

  List<Proxy> _getSortedProxies(String? effectiveTestUrl) {
    final group = widget.group;
    final sortType = widget.sortType;
    final proxies = group.all;
    final testUrl = group.testUrl;
    final sortNum = sortType == ProxiesSortType.delay ? widget.sortNum : 0;
    final delayDescending =
        sortType == ProxiesSortType.delay && widget.delayDescending;
    if (_cachedSortedProxies != null &&
        _lastSortType == sortType &&
        _lastTestUrl == testUrl &&
        _lastEffectiveTestUrl == effectiveTestUrl &&
        _lastProxies == proxies &&
        _lastSortNum == sortNum &&
        // RC.7: the direction is part of the cache identity — without it a
        // toggle would keep serving the previous order.
        _lastDelayDescending == delayDescending) {
      return _cachedSortedProxies!;
    }
    _lastSortType = sortType;
    _lastDelayDescending = delayDescending;
    _lastTestUrl = testUrl;
    _lastEffectiveTestUrl = effectiveTestUrl;
    _lastProxies = proxies;
    _lastSortNum = sortNum;
    _cachedSortedProxies = globalState.appController.getSortProxies(
      proxies: proxies,
      sortType: sortType,
      testUrl: testUrl,
      delayDescending: delayDescending,
    );
    return _cachedSortedProxies!;
  }

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  PageStorageKey _getPageStorageKey() {
    final profile = globalState.config.currentProfile;
    final key =
        '${profile?.id}_${ScrollPositionCacheKeys.proxiesTabList.name}_${widget.group.name}';
    return ProxiesTabView.pageListStoreMap.updateCacheValue(
      key,
      () => PageStorageKey(key),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void scrollToSelected() {
    final selectedName = globalState.appController.getSelectedProxyName(
      widget.group.name,
    );
    final sourceProxies =
        ref.read(groupsProvider).getGroup(widget.group.name)?.all ??
        const <Proxy>[];
    final notice = getSelectedNodeLocateNotice(
      selectedName: selectedName,
      sourceProxies: sourceProxies,
      visibleProxies: proxies,
    );
    if (notice != null) {
      context.showSnackBar(notice);
      return;
    }
    if (!_controller.hasClients || _controller.position.maxScrollExtent == 0) {
      return;
    }
    final offset = getScrollToSelectedOffset(
      groupName: widget.group.name,
      proxies: proxies,
    );
    if (offset == null) return;
    final target = min(16 + offset, _controller.position.maxScrollExtent);
    // A 300 ms glide across the group strip is pure motion — under reduced
    // motion the strip simply arrives at the selected group. The *result* is
    // identical, so nothing is lost by jumping.
    final reduce = FluxoraMotion.ofContext(context).reduceMotion;
    if (reduce) {
      _controller.jumpTo(target);
      return;
    }
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeSettingProvider.select((state) => state.textScale));
    final isMobileView = ref.watch(isMobileViewProvider);
    final effectiveTestUrl = widget.sortType == ProxiesSortType.delay
        ? ref.watch(getRealTestUrlProvider(widget.group.testUrl))
        : null;
    final sortedProxies = _getSortedProxies(effectiveTestUrl);
    proxies = sortedProxies;
    // The delay-test FAB floats over the grid's bottom-right corner: `Scaffold`
    // puts it 16 px above the bottom edge and it is 56 px tall, so it covers the
    // bottom 72 px of the viewport. Reserve 88 px (72 + a 16 px gap) of scroll
    // padding so the last row can always be scrolled clear of it.
    //
    // This used to be conditional on `length % columns == 0` — i.e. only when
    // the last row happened to be full — so in every other case the final row's
    // cards (and their delay/status line) ended up underneath the button. The
    // FAB is hidden on Android TV, where the reserve is not needed.
    final baseBottom = sortedProxies.isEmpty
        ? 16.0
        : (globalState.isAndroidTV ? 16.0 : 88.0);
    final extra = isMobileView
        ? getFloatingBottomBarReserveHeight(context)
        : 0.0;

    return Align(
      alignment: Alignment.topCenter,
      child: CommonScrollBar(
        controller: _controller,
        child: GridView.builder(
          key: _getPageStorageKey(),
          controller: _controller,
          scrollCacheExtent: const ScrollCacheExtent.viewport(1.0),
          padding: EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: baseBottom + extra,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: getItemHeight(widget.cardType),
          ),
          itemCount: sortedProxies.length,
          itemBuilder: (_, index) {
            final proxy = sortedProxies[index];
            return ProxyCard(
              key: ValueKey((widget.group.name, proxy.name)),
              testUrl: widget.group.testUrl,
              groupType: widget.group.type,
              type: widget.cardType,
              proxy: proxy,
              groupName: widget.group.name,
            );
          },
        ),
      ),
    );
  }
}

class DelayTestButton extends ConsumerStatefulWidget {
  final String groupName;
  final Future Function() onClick;

  const DelayTestButton({
    super.key,
    required this.groupName,
    required this.onClick,
  });

  @override
  ConsumerState<DelayTestButton> createState() => _DelayTestButtonState();
}

class _DelayTestButtonState extends ConsumerState<DelayTestButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  bool get _isTesting => delayTestCoordinator.isTestingGroup(widget.groupName);

  Future<void> _healthcheck() async {
    if (delayTestCoordinator.isTesting) {
      return;
    }
    await widget.onClick();
  }

  void _handleTestingChanged() {
    if (!mounted) return;
    if (_isTesting) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 1)),
    );
    delayTestCoordinator.addListener(_handleTestingChanged);
    _handleTestingChanged();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Collapsing the duration keeps the *state* (loading vs. idle) and only
    // removes the cross-fade, so `showLoading` still flips — the indicator
    // remains visible, it just appears in one frame.
    final reduce = FluxoraMotion.ofContext(context).reduceMotion;
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 200);
    if (_controller.duration != duration) {
      _controller.duration = duration;
    }
  }

  @override
  void didUpdateWidget(covariant DelayTestButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groupName != widget.groupName) {
      _handleTestingChanged();
    }
  }

  @override
  void dispose() {
    delayTestCoordinator.removeListener(_handleTestingChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appSettingProvider.select((state) => state.locale));
    return AnimatedBuilder(
      animation: _controller.view,
      builder: (_, child) {
        final showLoading = _isTesting && _controller.isCompleted;
        final contentScale = showLoading ? 0.0 : _scale.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            FloatingActionButton.extended(
              heroTag: null,
              onPressed:
                  delayTestCoordinator.isTesting || widget.groupName.isEmpty
                  ? null
                  : _healthcheck,
              icon: Transform.scale(
                scale: contentScale,
                child: const Icon(Icons.network_ping),
              ),
              label: Transform.scale(
                scale: contentScale,
                child: Text(context.l10n.startTest),
              ),
            ),
            if (showLoading)
              IgnorePointer(
                child: SizedBox(
                  width: 30,
                  height: 16,
                  child: OverflowBox(
                    maxWidth: 30,
                    maxHeight: 16,
                    child: FluxoraMotion.ofContext(context).reduceMotion
                        ? Icon(
                            Icons.hourglass_top_rounded,
                            color: context.colorScheme.onPrimaryContainer,
                            size: 16,
                          )
                        : SpinKitThreeBounce(
                            color: context.colorScheme.onPrimaryContainer,
                            size: 16,
                          ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
