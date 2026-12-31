import 'dart:async';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'item.dart';

enum _ConnectionScope { active, closed, all }

class ConnectionsView extends StatelessWidget {
  final bool respectCurrentPage;
  final bool startWithHistory;

  const ConnectionsView({
    super.key,
    this.respectCurrentPage = true,
    this.startWithHistory = false,
  });

  @override
  Widget build(BuildContext context) => ProviderScope(
    // Each entry point owns its search bar. Snapshots, history and sort stay shared.
    overrides: [connectionsSearchProvider, connectionsKeywordsProvider],
    child: _ConnectionsPanel(
      respectCurrentPage: respectCurrentPage,
      startWithHistory: startWithHistory,
    ),
  );
}

class _ConnectionsPanel extends ConsumerStatefulWidget {
  final bool respectCurrentPage;
  final bool startWithHistory;

  const _ConnectionsPanel({
    required this.respectCurrentPage,
    required this.startWithHistory,
  });

  @override
  ConsumerState<_ConnectionsPanel> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends ConsumerState<_ConnectionsPanel>
    with WidgetsBindingObserver, WindowListener {
  late final ScrollController _scrollController;
  Timer? _timer;
  ProviderSubscription? _pageLabelSubscription;
  final _connectionUpdateGate = SerialTaskGate();
  late var _scope = widget.startWithHistory
      ? _ConnectionScope.closed
      : _ConnectionScope.active;
  var _network = 'all';
  var _autoScrollToEnd = false;
  var _loading = false;
  var _refreshFailed = false;
  var _resetConnectionSpeeds = true;
  var _lifecycleGeneration = 0;

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    globalState.backgroundMode.addListener(_handleBackgroundModeChanged);
    if (system.isDesktop) {
      windowManager.addListener(this);
    }
    _pageLabelSubscription = ref.listenManual(currentPageLabelProvider, (
      prev,
      next,
    ) {
      if (prev != next) {
        _scheduleTimerSync();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleTimerSync();
    });
  }

  void _scheduleTimerSync() {
    final generation = ++_lifecycleGeneration;
    unawaited(_syncUpdateTimer(generation));
  }

  @override
  void dispose() {
    _lifecycleGeneration++;
    _pageLabelSubscription?.close();
    globalState.backgroundMode.removeListener(_handleBackgroundModeChanged);
    if (system.isDesktop) {
      windowManager.removeListener(this);
    }
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _shouldRunTimer() async {
    if (!mounted) return false;
    // Closed records arrive through requestsProvider. Polling live snapshots
    // here would decode and sort every active connection for an unused list.
    if (_scope == _ConnectionScope.closed) return false;
    if (globalState.backgroundMode.value) {
      return false;
    }
    if (widget.respectCurrentPage &&
        ref.read(currentPageLabelProvider) != PageLabel.connections) {
      return false;
    }
    if (!_isForeground) {
      return false;
    }
    if (system.isDesktop && await window?.isVisible == false) {
      return false;
    }
    return mounted && _scope != _ConnectionScope.closed;
  }

  Future<void> _syncUpdateTimer(int generation) async {
    final shouldRun = await _shouldRunTimer();
    if (!mounted || generation != _lifecycleGeneration) return;
    if (!shouldRun) {
      _timer?.cancel();
      _timer = null;
      _resetConnectionSpeeds = true;
      return;
    }
    if (_timer != null) {
      return;
    }
    await _updateConnections(generation: generation);
    if (!mounted || generation != _lifecycleGeneration) return;
    if (!await _shouldRunTimer()) {
      if (!mounted || generation != _lifecycleGeneration) return;
      return;
    }
    if (!mounted || generation != _lifecycleGeneration) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_updateConnections());
    });
  }

  Future<void> _updateConnections({int? generation}) async {
    final requestGeneration = generation ?? _lifecycleGeneration;
    var firstRun = true;
    try {
      await _connectionUpdateGate.run(() async {
        final runGeneration = firstRun
            ? requestGeneration
            : _lifecycleGeneration;
        firstRun = false;
        try {
          await _refreshConnectionsOnce(runGeneration);
        } catch (_) {
          // A superseded request must not abort a queued refresh for the
          // current lifecycle.
          if (runGeneration == _lifecycleGeneration) rethrow;
        }
      });
    } catch (_) {
      if (mounted &&
          requestGeneration == _lifecycleGeneration &&
          _scope != _ConnectionScope.closed) {
        setState(() => _refreshFailed = true);
      }
      commonPrint.log('Connections refresh failed');
    } finally {
      if (mounted && requestGeneration == _lifecycleGeneration && _loading) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refreshConnectionsOnce(int generation) async {
    if (!mounted || generation != _lifecycleGeneration) return;
    if (!await _shouldRunTimer()) {
      if (!mounted || generation != _lifecycleGeneration) return;
      _timer?.cancel();
      _timer = null;
      _resetConnectionSpeeds = true;
      return;
    }
    if (!mounted || generation != _lifecycleGeneration) return;
    if (ref.read(connectionsProvider).isEmpty && !_refreshFailed) {
      setState(() => _loading = true);
    }
    final connections = clashCore.hasLiveProcess
        ? await clashCore.getConnections(throwOnError: true)
        : const <TrackerInfo>[];
    if (!mounted || generation != _lifecycleGeneration) return;
    if (!await _shouldRunTimer()) {
      if (!mounted || generation != _lifecycleGeneration) return;
      _timer?.cancel();
      _timer = null;
      _resetConnectionSpeeds = true;
      return;
    }
    if (!mounted || generation != _lifecycleGeneration) return;
    final oldConnections = ref.read(connectionsProvider);
    if (_refreshFailed) setState(() => _refreshFailed = false);
    final oldMap = {for (final e in oldConnections) e.id: e};
    var hasChanges = oldConnections.length != connections.length;
    final newConnections = connections.map((item) {
      final oldItem = oldMap[item.id];
      if (oldItem != null) {
        // After polling resumes, the accumulated bytes cover the whole pause,
        // not one refresh interval. Take a fresh baseline before showing speed.
        final upSpeed = _resetConnectionSpeeds
            ? 0
            : item.upload - oldItem.upload;
        final downSpeed = _resetConnectionSpeeds
            ? 0
            : item.download - oldItem.download;
        final newItem = item.copyWith(
          uploadSpeed: upSpeed > 0 ? upSpeed : 0,
          downloadSpeed: downSpeed > 0 ? downSpeed : 0,
        );
        if (newItem != oldItem) hasChanges = true;
        return newItem;
      }
      hasChanges = true;
      return item.copyWith(uploadSpeed: 0, downloadSpeed: 0);
    }).toList();
    _resetConnectionSpeeds = false;
    if (hasChanges) {
      ref.read(connectionsProvider.notifier).state = newConnections;
    }
  }

  void _handleBackgroundModeChanged() {
    _scheduleTimerSync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _scheduleTimerSync();
  }

  @override
  void onWindowMinimize() {
    _scheduleTimerSync();
  }

  @override
  void onWindowRestore() {
    _scheduleTimerSync();
  }

  Future<void> _handleBlockConnection(String id) async {
    clashCore.closeConnection(id);
    await _updateConnections();
  }

  void _handleCloseAll() async {
    clashCore.closeConnections();
    await _updateConnections();
  }

  void _onSearch(String value) {
    ref.read(connectionsSearchProvider.notifier).state = value;
  }

  void _onKeywordsUpdate(List<String> keywords) {
    ref.read(connectionsKeywordsProvider.notifier).state = keywords;
  }

  void _changeScope(_ConnectionScope scope) {
    if (_scope == scope) return;
    setState(() {
      _scope = scope;
      _autoScrollToEnd = false;
      if (scope == _ConnectionScope.closed) {
        _loading = false;
        _refreshFailed = false;
      }
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _scheduleTimerSync();
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      actionsInCapsule: true,
      backgroundColor: FluxoraMaterial.of(context).enabled
          ? context.colorScheme.surface
          : null,
      title: context.l10n.connections,
      onKeywordsUpdate: _onKeywordsUpdate,
      searchState: AppBarSearchState(onSearch: _onSearch),
      actions: [
        if (_scope == _ConnectionScope.closed) ...[
          IconButton(
            onPressed: ref.read(requestsProvider.notifier).clearRequests,
            tooltip: context.l10n.clear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            isSelected: _autoScrollToEnd,
            onPressed: () =>
                setState(() => _autoScrollToEnd = !_autoScrollToEnd),
            tooltip: context.l10n.autoScroll,
            icon: const Icon(Icons.vertical_align_top_outlined),
          ),
        ] else ...[
          IconButton(
            onPressed: _handleCloseAll,
            tooltip: context.l10n.closeAll,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: context.l10n.connectionsSort,
            onPressed: () async {
              final currentSortType = ref.read(connectionsSortProvider);
              final selectedSortType = await globalState
                  .showCommonDialog<ConnectionsSortType>(
                    child: OptionsDialog<ConnectionsSortType>(
                      title: context.l10n.connectionsSort,
                      options: ConnectionsSortType.values
                          .where(
                            (sortType) =>
                                sortType != ConnectionsSortType.creationTime,
                          )
                          .toList(),
                      value: currentSortType,
                      textBuilder: (sortType) {
                        return switch (sortType) {
                          ConnectionsSortType.defaultSort =>
                            context.l10n.defaultSort,
                          ConnectionsSortType.realTimeSpeed =>
                            context.l10n.realTimeSpeed,
                          ConnectionsSortType.totalTraffic =>
                            context.l10n.totalTraffic,
                          ConnectionsSortType.creationTime =>
                            context.l10n.creationTime,
                        };
                      },
                    ),
                  );
              if (selectedSortType != null &&
                  selectedSortType != currentSortType) {
                ref.read(connectionsSortProvider.notifier).state =
                    selectedSortType;
              }
            },
            icon: const Icon(Icons.sort),
          ),
        ],
      ],
      body: Consumer(
        builder: (_, ref, _) {
          final live = _scope == _ConnectionScope.closed
              ? const <TrackerInfo>[]
              : ref.watch(filteredConnectionsProvider);
          final history = _scope == _ConnectionScope.active
              ? const <TrackerInfo>[]
              : ref.watch(filteredConnectionHistoryProvider);
          // The close event can arrive a frame before the next live snapshot.
          final closedIds = _scope == _ConnectionScope.closed
              ? const <String>{}
              : ref
                    .watch(requestsProvider.select((state) => state.list))
                    .map((item) => item.id)
                    .toSet();
          bool matchesNetwork(TrackerInfo item) =>
              _network == 'all' ||
              item.metadata.network.toLowerCase() == _network;
          final seen = <String>{};
          final rows = <(TrackerInfo, bool)>[
            if (_scope != _ConnectionScope.closed)
              for (final item in live)
                if (!closedIds.contains(item.id) &&
                    matchesNetwork(item) &&
                    seen.add(item.id))
                  (item, true),
            if (_scope != _ConnectionScope.active)
              for (final item in history)
                if (matchesNetwork(item) && seen.add(item.id)) (item, false),
          ];

          final list = CommonScrollBar(
            controller: _scrollController,
            child: ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              controller: _scrollController,
              padding: EdgeInsets.only(
                bottom: 16 + getFloatingBottomBarReserveHeight(context),
                top: 8,
              ),
              itemBuilder: (context, index) {
                final (trackerInfo, active) = rows[index];
                return TrackerInfoItem(
                  key: ValueKey(trackerInfo.id),
                  index: index,
                  count: rows.length,
                  trackerInfo: trackerInfo,
                  active: active,
                  onClickKeyword: (value) {
                    context.commonScaffoldState?.addKeyword(value);
                  },
                  trailing: active
                      ? IconButton(
                          tooltip: context.l10n.uiCloseConnection,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: const Icon(Icons.block),
                          onPressed: () =>
                              _handleBlockConnection(trackerInfo.id),
                        )
                      : _scope == _ConnectionScope.all
                      ? Tooltip(
                          message: context.l10n.connectionDisabled,
                          child: const Icon(Icons.history, size: 18),
                        )
                      : null,
                  detailTitle: context.l10n.details,
                );
              },
              itemExtentBuilder: (index, _) {
                return TrackerInfoItem.height + 1;
              },
              itemCount: rows.length,
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryFilterBar(
                key: const ValueKey('connection-category-strip'),
                children: [
                  for (final scope in _ConnectionScope.values)
                    CategoryFilterChip(
                      label: switch (scope) {
                        _ConnectionScope.active => context.l10n.connection,
                        _ConnectionScope.closed =>
                          context.l10n.connectionDisabled,
                        _ConnectionScope.all => context.l10n.filterAll,
                      },
                      selected: _scope == scope,
                      onSelected: (_) => _changeScope(scope),
                    ),
                  const SizedBox(height: 20, child: VerticalDivider(width: 8)),
                  for (final network in ['all', 'tcp', 'udp'])
                    CategoryFilterChip(
                      label: network == 'all'
                          ? (context.l10n.uiAnyProtocol)
                          : network.toUpperCase(),
                      selected: _network == network,
                      onSelected: (selected) =>
                          setState(() => _network = selected ? network : 'all'),
                    ),
                ],
              ),
              if (_loading) const LinearProgressIndicator(),
              if (_refreshFailed)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 20,
                          color: context.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.l10n.uiRefreshFailedShowingTheLastSnapshot,
                          ),
                        ),
                        TextButton(
                          onPressed: _updateConnections,
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        key: const ValueKey('connections-empty-state'),
                        child: FluxoraEmptyState(
                          compact: false,
                          illustration: Container(
                            key: const ValueKey('connection-empty-artwork'),
                            width: 76,
                            height: 76,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _refreshFailed
                                  ? context.colorScheme.errorContainer
                                  : context.colorScheme.primaryContainer,
                              border: Border.all(
                                color:
                                    (_refreshFailed
                                            ? context.colorScheme.error
                                            : context.colorScheme.primary)
                                        .withValues(alpha: .16),
                              ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Icon(
                              _refreshFailed
                                  ? Icons.cloud_off_rounded
                                  : _scope == _ConnectionScope.closed
                                  ? Icons.history_rounded
                                  : _loading
                                  ? Icons.sync_rounded
                                  : Icons.swap_calls_rounded,
                              size: 34,
                              color: _refreshFailed
                                  ? context.colorScheme.onErrorContainer
                                  : context.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          title: _loading
                              ? context.l10n.uiLoadingConnections
                              : _refreshFailed
                              ? context.l10n.uiConnectionsUnavailable
                              : context.l10n.nullTip(context.l10n.connections),
                        ),
                      )
                    : ScrollToEndBox(
                        controller: _scrollController,
                        dataSource: rows,
                        enable:
                            _scope == _ConnectionScope.closed &&
                            _autoScrollToEnd,
                        onCancelToEnd: () {
                          if (_autoScrollToEnd) {
                            setState(() => _autoScrollToEnd = false);
                          }
                        },
                        child: list,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
