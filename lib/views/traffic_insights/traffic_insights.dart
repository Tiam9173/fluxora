import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'traffic_reminder_editor.dart';
import 'traffic_app_icon.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/views/config/general.dart';
import 'package:fluxora/views/connection/item.dart';
import 'package:fluxora/views/access.dart';
import 'package:fluxora/views/connection/rule_actions.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_analysis.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/services/traffic_app_icons.dart';
import 'package:fluxora/services/traffic_application.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:fluxora/widgets/list.dart';
import 'package:fluxora/widgets/tab.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'traffic_chart.dart';
import 'traffic_live_panel.dart';
import 'traffic_composition.dart';

typedef _AppRow = ({TrafficApp app, TrafficReport report});

// A page holds only its current snapshot and period. Detail and settings views
// need no ranking until a user opens a section that uses the app reports.
class _AppRanking {
  _AppRanking(this.ledger, this.range);

  final TrafficLedger? ledger;
  final TrafficRange range;

  bool matches(TrafficLedger? source, TrafficRange period) =>
      identical(source, ledger) &&
      period.period == range.period &&
      period.start == range.start;

  late final List<_AppRow> rows =
      ledger
          ?.appReports(range)
          .where((r) => r.report.bytes != null)
          .toList(growable: false) ??
      const [];
  late final int observed = rows.fold(
    0,
    (sum, r) => sum + r.report.bytes!.total,
  );

  // The overview ignores the list filters and keeps its original tie ordering.
  late final List<_AppRow> overview =
      (rows.toList()..sort(
            (a, b) => b.report.bytes!.total.compareTo(a.report.bytes!.total),
          ))
          .take(5)
          .toList(growable: false);

  (String, bool, int, Locale)? _sortKey;
  List<_AppRow> _sorted = const [];

  List<_AppRow> sorted(
    String query,
    bool knownOnly,
    int sort,
    Locale locale,
    String Function(TrafficApp) nameOf,
  ) {
    final search = query.toLowerCase();
    // The unknown and shared labels participate in search.
    final key = (search, knownOnly, sort, locale);
    if (_sortKey == key) return _sorted;
    final sorted = rows
        .where(
          (r) =>
              (!knownOnly || r.app.key != 'unknown') &&
              (search.isEmpty ||
                  '${nameOf(r.app)} ${r.app.key}'.toLowerCase().contains(
                    search,
                  )),
        )
        .toList();
    int rank(TrafficBytes b) => switch (sort) {
      1 => b.up,
      2 => b.down,
      _ => b.total,
    };
    sorted.sort((a, b) {
      final value = rank(b.report.bytes!).compareTo(rank(a.report.bytes!));
      return value == 0 ? a.app.key.compareTo(b.app.key) : value;
    });
    _sortKey = key;
    return _sorted = sorted;
  }
}

class TrafficInsightsView extends ConsumerStatefulWidget {
  final TrafficRepository? repository;
  final TrafficReminderStore? reminderStore;
  final DateTime Function()? now;
  const TrafficInsightsView({
    super.key,
    this.repository,
    this.reminderStore,
    this.now,
  });
  @override
  ConsumerState<TrafficInsightsView> createState() =>
      _TrafficInsightsViewState();
}

class _TrafficInsightsViewState extends ConsumerState<TrafficInsightsView>
    with WidgetsBindingObserver {
  late final TrafficRepository _repository =
      widget.repository ?? CoreTrafficRepository();
  TrafficSnapshot? _snapshot;
  bool _busy = false,
      _reading = false,
      _foreground = true,
      _visible = false,
      _followCurrent = true,
      _apps = false,
      _upload = true,
      _download = true;
  String? _failure, _appKey;
  Timer? _timer;
  Completer<void>? _readDone;
  DateTime _now() => widget.now?.call() ?? DateTime.now();
  late TrafficRange _range = TrafficRange(TrafficPeriod.session, _now());
  String _search = '';
  int _sort = 0, _page = 0;
  bool _knownOnly = false, _settings = false;
  bool _visibilityInitialized = false;
  bool _refreshAfterRead = false;
  bool _refreshConnectionsWhenActive = false;
  int _activityGeneration = 0;
  final _scroll = ScrollController();
  late final _reminderStore = widget.reminderStore ?? TrafficReminderStore();
  TrafficReminderSettings _reminder = const TrafficReminderSettings();
  String? _reminderError;
  TrafficReminderUsage? _reminderUsage;
  int? _reminderThreshold;
  _AppRanking? _ranking;
  final Map<String, String> _iconPaths = {};
  final Set<String> _iconAttempts = {};
  final Set<String> _closingConnections = {};
  List<TrackerInfo>? _connectionSource;
  TrafficApplicationIndex? _applicationIndex;
  bool? _applicationIndexAvailable;
  int? _applicationIndexGeneration;
  bool _loadingIcons = false;
  bool _applicationConnectionsRefreshing = false;
  bool _applicationConnectionsRefreshFailed = false;
  DateTime? _applicationConnectionsObservedAt;
  int? _applicationConnectionsGeneration;

  bool get _active => mounted && _foreground && _visible;

  void _startTimerIfActive() {
    if (!_active || _timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_active &&
          !_busy &&
          (_snapshot?.ledger?.enabled != false ||
              _snapshot?.online != true ||
              _failure != null)) {
        unawaited(_read());
      }
    });
  }

  void _becameActive() {
    _startTimerIfActive();
    if (_reading) {
      _refreshAfterRead = true;
    } else {
      unawaited(_read());
    }
    if (_appKey != null) {
      if (_applicationConnectionsRefreshing) {
        _refreshConnectionsWhenActive = true;
      } else {
        unawaited(_refreshApplicationConnections());
      }
    }
  }

  void _updateActivity({bool? visible, bool? foreground}) {
    final wasActive = _foreground && _visible;
    if (visible != null) _visible = visible;
    if (foreground != null) _foreground = foreground;
    final isActive = _foreground && _visible;
    if (wasActive == isActive) {
      if (isActive) _startTimerIfActive();
      return;
    }

    // Ignore replies from a previously visible/foreground period.
    _activityGeneration++;
    if (isActive) {
      _becameActive();
    } else {
      _timer?.cancel();
      _timer = null;
      _refreshAfterRead = false;
      _refreshConnectionsWhenActive = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (!_visibilityInitialized) {
      _visibilityInitialized = true;
      _updateActivity(visible: visible);
    } else if (_visible != visible) {
      _updateActivity(visible: visible);
    }
  }

  Future<void> _loadIconPaths() async {
    final source = _repository is TrafficAppIconSource
        ? _repository as TrafficAppIconSource
        : null;
    final ledger = _snapshot?.ledger;
    if (source == null ||
        _loadingIcons ||
        !_active ||
        _snapshot?.online != true ||
        ledger == null) {
      return;
    }
    final activityGeneration = _activityGeneration;
    final keys = ledger.apps
        .where(
          (app) => app.status == 'process' && !_iconAttempts.contains(app.key),
        )
        .map((app) => app.key)
        .toSet();
    if (keys.isEmpty) return;
    _loadingIcons = true;
    _iconAttempts.addAll(keys);
    var staleGeneration = false;
    try {
      final paths = await source.iconPaths(keys);
      staleGeneration = !_active || activityGeneration != _activityGeneration;
      if (!staleGeneration && paths.isNotEmpty) {
        final current =
            _snapshot?.ledger?.apps.map((app) => app.key).toSet() ?? <String>{};
        setState(
          () => _iconPaths.addAll(
            Map.fromEntries(
              paths.entries.where((entry) => current.contains(entry.key)),
            ),
          ),
        );
      }
    } catch (_) {
      staleGeneration = !_active || activityGeneration != _activityGeneration;
      // Missing live identities affect decoration only. Manual refresh retries.
    } finally {
      _loadingIcons = false;
      if (staleGeneration) {
        _iconAttempts.removeWhere(
          (key) => keys.contains(key) && !_iconPaths.containsKey(key),
        );
        if (_active) scheduleMicrotask(() => unawaited(_loadIconPaths()));
      }
    }
  }

  Future<void> _refresh() {
    _iconAttempts.removeWhere((key) => !_iconPaths.containsKey(key));
    return _read();
  }

  TrafficApplicationSnapshot? _applicationSnapshot(
    TrafficApp app,
    List<TrackerInfo> connections,
  ) {
    final available =
        _applicationConnectionsObservedAt != null &&
        _applicationConnectionsGeneration ==
            globalState.appController.delayConfigGeneration &&
        system.isDesktop &&
        _hasApplicationConnectionTransport;
    if (!available) {
      return TrafficApplicationSnapshot.unavailable(app.key);
    }
    if (!identical(_connectionSource, connections) ||
        _applicationIndexAvailable != available ||
        _applicationIndexGeneration !=
            globalState.appController.delayConfigGeneration) {
      _connectionSource = connections;
      _applicationIndexAvailable = available;
      _applicationIndexGeneration =
          globalState.appController.delayConfigGeneration;
      _applicationIndex = TrafficApplicationIndex(
        connections,
        os: Platform.operatingSystem,
        available: available,
      );
    }
    return _applicationIndex?.forKey(app.key);
  }

  Future<void> _refreshApplicationConnections() async {
    if (!mounted ||
        !_foreground ||
        !_visible ||
        !system.isDesktop ||
        _applicationConnectionsRefreshing) {
      return;
    }
    setState(() {
      _applicationConnectionsRefreshing = true;
      _applicationConnectionsRefreshFailed = false;
    });
    final generation = globalState.appController.delayConfigGeneration;
    final activityGeneration = _activityGeneration;
    try {
      if (!_hasApplicationConnectionTransport) {
        throw StateError('connections_unavailable');
      }
      final connections = await clashCore
          .getConnections(throwOnError: true)
          .timeout(const Duration(seconds: 3));
      if (!_connectionRequestIsCurrent(generation) ||
          activityGeneration != _activityGeneration) {
        return;
      }
      ref.read(connectionsProvider.notifier).state = connections;
      setState(() {
        _applicationConnectionsObservedAt = DateTime.now();
        _applicationConnectionsGeneration = generation;
        _applicationConnectionsRefreshFailed = false;
      });
    } catch (_) {
      if (_connectionRequestIsCurrent(generation) &&
          activityGeneration == _activityGeneration) {
        setState(() => _applicationConnectionsRefreshFailed = true);
      }
    } finally {
      if (mounted) {
        _applicationConnectionsRefreshing = false;
        if (_active) setState(() {});
        if (_refreshConnectionsWhenActive && _active && _appKey != null) {
          _refreshConnectionsWhenActive = false;
          unawaited(_refreshApplicationConnections());
        }
      }
    }
  }

  bool _connectionRequestIsCurrent(int generation) =>
      mounted &&
      _foreground &&
      _visible &&
      system.isDesktop &&
      globalState.appController.delayConfigGeneration == generation &&
      _hasApplicationConnectionTransport;

  bool get _hasApplicationConnectionTransport {
    if (!system.isDesktop || !clashCore.hasLiveProcess) return false;
    final bridge = clashCore.clashInterface;
    return bridge is! ClashService || bridge.hasReadyTransport;
  }

  Future<void> _closeApplicationConnection(
    TrafficApp app,
    TrackerInfo candidate,
  ) async {
    if (_closingConnections.contains(candidate.id)) return;
    final generation = globalState.appController.delayConfigGeneration;
    final l = context.l10n;
    final os = Platform.operatingSystem;
    TrafficApplicationIndex index(List<TrackerInfo> connections) =>
        TrafficApplicationIndex(
          connections,
          os: os,
          available: system.isDesktop,
        );
    bool matches(List<TrackerInfo> connections) =>
        index(
          connections,
        ).revalidateCloseTargets(app.key, [candidate]).length ==
        1;

    try {
      if (!_hasApplicationConnectionTransport) {
        throw StateError('connections_unavailable');
      }
      final beforeConfirm = await clashCore
          .getConnections(throwOnError: true)
          .timeout(const Duration(seconds: 3));
      if (!_connectionRequestIsCurrent(generation) || !matches(beforeConfirm)) {
        if (mounted) globalState.showNotifier(l.connectionStale);
        return;
      }
    } catch (_) {
      if (mounted) globalState.showNotifier(l.uiConnectionsUnavailable);
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(context.l10n.uiCloseConnection),
        content: Text(
          '${candidate.metadata.host.isNotEmpty ? candidate.metadata.host : candidate.metadata.destinationIP}\n${context.l10n.uiMatchedRule}: ${candidate.rule.isEmpty ? context.l10n.uiNotProvided : candidate.rule}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.l10n.nodeDetailCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(context.l10n.uiCloseConnection),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (!_connectionRequestIsCurrent(generation)) {
      globalState.showNotifier(l.connectionStale);
      return;
    }

    setState(() => _closingConnections.add(candidate.id));
    try {
      final beforeClose = await clashCore
          .getConnections(throwOnError: true)
          .timeout(const Duration(seconds: 3));
      if (!_connectionRequestIsCurrent(generation)) return;
      if (!matches(beforeClose)) {
        globalState.showNotifier(l.connectionStale);
        return;
      }
      final closed = await clashCore.clashInterface.closeConnection(
        candidate.id,
      );
      if (closed != true) throw StateError('connection_close_failed');
      if (mounted) globalState.showNotifier(l.uiConnectionClosed);
      try {
        final latest = await clashCore
            .getConnections(throwOnError: true)
            .timeout(const Duration(seconds: 3));
        if (_connectionRequestIsCurrent(generation)) {
          ref.read(connectionsProvider.notifier).state = latest;
          setState(() {
            _applicationConnectionsObservedAt = DateTime.now();
            _applicationConnectionsGeneration = generation;
            _applicationConnectionsRefreshFailed = false;
          });
        }
      } catch (_) {
        if (_connectionRequestIsCurrent(generation)) {
          setState(() => _applicationConnectionsRefreshFailed = true);
          globalState.showNotifier(l.uiRefreshFailedShowingTheLastSnapshot);
        }
      }
    } catch (_) {
      if (mounted) globalState.showNotifier(l.uiError);
    } finally {
      if (mounted) setState(() => _closingConnections.remove(candidate.id));
    }
  }

  void _navigate(VoidCallback update) {
    final previousApp = _appKey;
    setState(update);
    if (previousApp != _appKey && _appKey != null) {
      _applicationConnectionsObservedAt = null;
      _applicationConnectionsGeneration = null;
      _applicationConnectionsRefreshFailed = false;
      unawaited(_refreshApplicationConnections());
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool get _nested => _apps || _appKey != null || _settings;
  void _back() {
    if (_settings) {
      _navigate(() => _settings = false);
    } else if (_appKey != null) {
      _navigate(() => _appKey = null);
    } else if (_apps) {
      _navigate(() => _apps = false);
    } else {
      Navigator.maybePop(context);
    }
  }

  Future<void> _loadReminder() async {
    try {
      final settings = await _reminderStore.load();
      if (!mounted) return;
      setState(() {
        _reminder = settings;
        _reminderError = null;
      });
      await _evaluateReminder();
    } catch (_) {
      if (mounted) setState(() => _reminderError = 'load');
    }
  }

  Future<void> _evaluateReminder() async {
    final snapshot = _snapshot;
    final ledger = snapshot?.ledger;
    if (!mounted || !_foreground || !_visible || _busy || ledger == null) {
      return;
    }
    final activityGeneration = _activityGeneration;
    final settings = _reminder;
    final usage = TrafficReminderUsage.evaluate(
      ledger,
      settings,
      _now(),
      healthy: _snapshot?.online == true && _failure == null,
    );
    setState(() {
      if (_reminderUsage?.cycle.key != usage.cycle.key) {
        _reminderThreshold = null;
      }
      _reminderUsage = usage;
    });
    try {
      final reached = await _reminderStore.claim(usage, settings);
      if (!mounted ||
          !_foreground ||
          !_visible ||
          activityGeneration != _activityGeneration ||
          _busy ||
          !identical(_snapshot, snapshot) ||
          !identical(_reminder, settings) ||
          !identical(_reminderUsage, usage) ||
          TrafficReminderCycle.at(_now(), settings.startDay).key !=
              usage.cycle.key ||
          reached.isEmpty) {
        return;
      }
      setState(() => _reminderThreshold = reached.last);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.uiFluxoraProxyUsageOnThisDeviceReachedOf(reached.last),
          ),
        ),
      );
    } catch (_) {
      if (_active && activityGeneration == _activityGeneration) {
        setState(() => _reminderError = 'save');
      }
    }
  }

  Future<void> _editReminder() async {
    final value = await showDialog<TrafficReminderSettings>(
      context: context,
      builder: (_) =>
          TrafficReminderEditor(initial: _reminder, store: _reminderStore),
    );
    if (!mounted || value == null) return;
    setState(() {
      _reminder = value;
      _reminderError = null;
      _reminderThreshold = null;
    });
    await _evaluateReminder();
  }

  Future<void> _resetReminder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.uiResetLocalReminder),
        content: Text(
          c.l10n.uiClearsReminderSettingsAndDeliveryMarkersAndTurns,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.l10n.nodeDetailCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _reminderStore.reset();
      if (!mounted) return;
      setState(() {
        _reminderThreshold = null;
        _reminderError = null;
        _reminder = const TrafficReminderSettings();
      });
    } catch (_) {
      if (mounted) setState(() => _reminderError = 'save');
    }
  }

  @override
  void initState() {
    super.initState();
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _foreground =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadReminder());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _updateActivity(foreground: state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    _activityGeneration++;
    _timer?.cancel();
    _scroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _read() async {
    if (!mounted || !_foreground || !_visible || _reading || _busy) return;
    _reading = true;
    final activityGeneration = _activityGeneration;
    _readDone = Completer<void>();
    try {
      final result = await _repository.read();
      if (_active && activityGeneration == _activityGeneration) {
        setState(() {
          _snapshot = result;
          _failure = result.error;
          final keys =
              result.ledger?.apps.map((app) => app.key).toSet() ?? <String>{};
          _iconPaths.removeWhere((key, _) => !keys.contains(key));
          _iconAttempts.removeWhere((key) => !keys.contains(key));
          if (_followCurrent) {
            _range = TrafficRange(_range.period, _now());
          }
        });
      }
    } catch (_) {
      if (_active && activityGeneration == _activityGeneration) {
        setState(() => _failure = 'read_failed');
      }
    } finally {
      _reading = false;
      final readDone = _readDone;
      if (readDone != null && !readDone.isCompleted) readDone.complete();
      if (identical(_readDone, readDone)) _readDone = null;
      if (_refreshAfterRead && _active) {
        _refreshAfterRead = false;
        scheduleMicrotask(() => unawaited(_read()));
      }
    }
    if (_active && activityGeneration == _activityGeneration) {
      unawaited(_loadIconPaths());
      await _evaluateReminder();
    }
  }

  Future<void> _change(String action, {bool? enabled, String? key}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _readDone?.future;
      if (!mounted) return;
      final result = await _repository.change(
        action,
        enabled: enabled,
        key: key,
      );
      if (mounted) {
        setState(() {
          _snapshot = result;
          _failure = result.error;
          if (action == 'clearApps') _appKey = null;
          _reminderThreshold = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failure = 'write_failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) await _evaluateReminder();
  }

  Future<void> _confirm(
    String action,
    String title,
    String message, {
    String? key,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.l10n.nodeDetailCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _change(action, key: key);
  }

  String _period(TrafficPeriod p) => switch (p) {
    // Per-app counters are session bytes, not independently sampled rates.
    TrafficPeriod.session =>
      _nested ? context.l10n.uiSession : context.l10n.uiLive,
    TrafficPeriod.today => context.l10n.uiDay,
    TrafficPeriod.week => context.l10n.uiWeek,
    TrafficPeriod.month => context.l10n.uiMonth,
    TrafficPeriod.all => context.l10n.filterAll,
  };
  String _date(DateTime v) => DateFormat.yMMMd(
    Localizations.localeOf(context).toString(),
  ).format(v.toLocal());
  DateTime _historyStart(TrafficLedger ledger, TrafficApp? app) {
    if (app != null) return app.since;
    if (!_apps) return ledger.since;
    return ledger.apps.fold(
      ledger.appsSince,
      (first, app) => app.since.isBefore(first) ? app.since : first,
    );
  }

  String _rangeLabel(
    TrafficLedger? l,
    TrafficApp? app,
  ) => switch (_range.period) {
    TrafficPeriod.session =>
      l == null
          ? context.l10n.uiNoRecordsYet
          : '${_date(l.sessionSince)} · ${DateFormat.Hm().format(l.sessionSince.toLocal())}',
    TrafficPeriod.all =>
      l == null
          ? context.l10n.uiNoRecordsYet
          : '${context.l10n.uiSince} ${_date(_historyStart(l, app))}',
    TrafficPeriod.month => DateFormat.yMMMM(
      Localizations.localeOf(context).toString(),
    ).format(_range.start),
    TrafficPeriod.week =>
      '${_shortDate(_range.start)} — ${_shortDate(DateTime(_range.end.year, _range.end.month, _range.end.day - 1))}',
    _ => _date(_range.start),
  };
  Color get _up => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff67dfd7)
      : const Color(0xff007c83);
  String _shortDate(DateTime date) =>
      (date.year == _now().year
              ? DateFormat.MMMd(Localizations.localeOf(context).toString())
              : DateFormat.yMMMd(Localizations.localeOf(context).toString()))
          .format(date);
  Color get _down => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffbfadff)
      : const Color(0xff7151c6);

  @override
  Widget build(BuildContext context) {
    final ledger = _snapshot?.ledger;
    final app = _appKey == null
        ? null
        : ledger?.apps.where((a) => a.key == _appKey).firstOrNull;
    final applicationSnapshot = app == null || _settings
        ? null
        : _applicationSnapshot(app, ref.watch(connectionsProvider));
    final report = ledger?.report(_range, app: app);
    final canChange = _snapshot?.online == true && !_busy;
    final previous = _ranking;
    final data = previous != null && previous.matches(ledger, _range)
        ? previous
        : (_ranking = _AppRanking(ledger, _range));
    late final rows = data.rows;
    late final observed = data.observed;
    late final sorted = data.sorted(
      _search,
      _knownOnly,
      _sort,
      Localizations.localeOf(context),
      _appName,
    );
    late final pageCount = math.max(1, (sorted.length / 20).ceil());
    late final page = _page.clamp(0, pageCount - 1);
    late final visible = _apps
        ? sorted.skip(page * 20).take(20).toList()
        : data.overview;
    final title = _settings
        ? context.l10n.uiTrafficSettings
        : app != null
        ? _appName(app)
        : _apps
        ? context.l10n.uiAppUsage
        : context.l10n.trafficUsage;
    Widget section(Widget child) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
    );
    late final ranking = _rankingCard(ledger, visible, observed, canChange);
    return PopScope(
      canPop: !_nested,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _back},
        child: Focus(
          autofocus: true,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 4),
                    child: _header(title, app),
                  ),
                  Expanded(
                    child: Scrollbar(
                      controller: _scroll,
                      child: CustomScrollView(
                        controller: _scroll,
                        key: const ValueKey('traffic-scroll'),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            sliver: SliverMainAxisGroup(
                              slivers: [
                                if (_settings) ...[
                                  section(_settingsContent(ledger, canChange)),
                                  section(_coverage(ledger, report, data)),
                                  if (report?.points.isNotEmpty == true)
                                    section(_byteDetails(report!)),
                                ] else ...[
                                  if (ledger != null && !ledger.enabled)
                                    section(
                                      _recordingSwitch(ledger, canChange),
                                    ),
                                  section(_periodControl()),
                                  if (_nested ||
                                      _range.period != TrafficPeriod.session)
                                    section(_periodNavigation(ledger, app)),
                                  if (_failure != null ||
                                      ledger?.warning != null)
                                    section(
                                      _notice(
                                        _failure == 'write_failed'
                                            ? context
                                                  .l10n
                                                  .uiCouldNotSavePleaseRetry
                                            : context
                                                  .l10n
                                                  .uiStatisticsUnavailableShowingSavedRecords,
                                        retry: true,
                                      ),
                                    ),
                                  if (_snapshot == null &&
                                      _failure == null &&
                                      (_nested ||
                                          _range.period !=
                                              TrafficPeriod.session))
                                    section(
                                      const Padding(
                                        padding: EdgeInsets.all(32),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                    )
                                  else if (app != null) ...[
                                    section(_summary(report)),
                                    if (ledger != null && !_settings)
                                      section(
                                        _applicationNetworkActivity(
                                          app,
                                          applicationSnapshot,
                                        ),
                                      ),
                                    section(_trend(report)),
                                    section(
                                      ExpansionTile(
                                        leading: TrafficAppIcon(
                                          app: app,
                                          processPath: _iconPaths[app.key],
                                        ),
                                        title: Text(
                                          context.l10n.uiAppInformation,
                                        ),
                                        children: [
                                          ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            title: SelectableText(
                                              _appName(app),
                                            ),
                                            subtitle: Text(
                                              '${context.l10n.uiRecordingSince} ${_date(app.since)}\n${_identityDescription(app)}',
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: canChange
                                                ? () => _confirm(
                                                    'clearApps',
                                                    context.l10n.uiClearThisApp,
                                                    context
                                                        .l10n
                                                        .uiOnlyThisAppSHistoryAndSessionCounters,
                                                    key: app.key,
                                                  )
                                                : null,
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                            ),
                                            label: Text(
                                              context.l10n.uiClearThisApp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ] else if (_apps) ...[
                                    if (ledger != null &&
                                        (ledger.appsEnabled ||
                                            ledger.apps.isNotEmpty))
                                      section(_appFilters(ledger)),
                                    if (ledger != null && rows.isNotEmpty)
                                      section(
                                        _identityCoverage(
                                          ledger,
                                          rows,
                                          observed,
                                        ),
                                      ),
                                    section(ranking),
                                    if (visible.isNotEmpty)
                                      section(
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              tooltip:
                                                  context.l10n.uiPreviousPage,
                                              onPressed: page == 0
                                                  ? null
                                                  : () => _navigate(
                                                      () => _page = page - 1,
                                                    ),
                                              icon: const Icon(
                                                Icons.chevron_left_rounded,
                                              ),
                                            ),
                                            Text(
                                              '${page + 1} / $pageCount · ${sorted.length}',
                                            ),
                                            IconButton(
                                              tooltip: context.l10n.uiNextPage,
                                              onPressed: page + 1 >= pageCount
                                                  ? null
                                                  : () => _navigate(
                                                      () => _page = page + 1,
                                                    ),
                                              icon: const Icon(
                                                Icons.chevron_right_rounded,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ] else ...[
                                    if (_range.period != TrafficPeriod.session)
                                      section(
                                        _range.period == TrafficPeriod.month ||
                                                _range.period ==
                                                    TrafficPeriod.all
                                            ? TrafficComposition(
                                                bytes: report?.bytes,
                                                lifetime:
                                                    _range.period ==
                                                    TrafficPeriod.all,
                                                upColor: _up,
                                                downColor: _down,
                                              )
                                            : _summary(report),
                                      ),
                                    if (ledger != null &&
                                        _range.period !=
                                            TrafficPeriod.session &&
                                        _range.period != TrafficPeriod.all)
                                      section(_usageComparison(ledger)),
                                    section(
                                      LayoutBuilder(
                                        builder: (context, box) {
                                          final trend =
                                              _range.period ==
                                                  TrafficPeriod.session
                                              ? TrafficLivePanel(
                                                  session:
                                                      ledger?.enabled == true
                                                      ? ledger?.session
                                                      : null,
                                                  upload: _upload,
                                                  download: _download,
                                                  active: _foreground,
                                                  upColor: _up,
                                                  downColor: _down,
                                                  now: _now,
                                                  legend: _directionControls(),
                                                  onReset:
                                                      canChange &&
                                                          ledger?.enabled ==
                                                              true
                                                      ? _resetSession
                                                      : null,
                                                )
                                              : _trend(report);
                                          if (box.maxWidth /
                                                  MediaQuery.textScalerOf(
                                                    context,
                                                  ).scale(1) >=
                                              760) {
                                            return Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(flex: 3, child: trend),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  flex: 2,
                                                  child: ranking,
                                                ),
                                              ],
                                            );
                                          }
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              trend,
                                              const SizedBox(height: 12),
                                              ranking,
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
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

  Widget _header(String title, TrafficApp? app) => LayoutBuilder(
    builder: (context, constraints) {
      final heading = Row(
        children: [
          if (_nested)
            IconButton(
              tooltip: app != null
                  ? context.l10n.uiBackToRanking
                  : context.l10n.back,
              onPressed: _back,
              icon: const BackButtonIcon(),
            )
          else
            const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.bar_chart_rounded),
            ),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
      final actions = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.refresh,
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          if ((!_nested || app != null) && !_settings)
            IconButton(
              key: const ValueKey('traffic-usage-report'),
              tooltip: context.l10n.uiUsageAnalysis,
              onPressed: _snapshot?.ledger == null
                  ? null
                  : () => _showUsageReport(_snapshot!.ledger!),
              icon: const Icon(Icons.description_outlined),
            ),
          if (!_settings)
            IconButton(
              tooltip: context.l10n.uiStatisticsOptions,
              onPressed: () => _navigate(() => _settings = true),
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          if (!_nested)
            IconButton(
              tooltip: context.l10n.nodeDetailClose,
              onPressed: _back,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      );
      if (constraints.maxWidth < 420 &&
          (constraints.maxWidth < 360 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.2)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            Align(alignment: AlignmentDirectional.centerEnd, child: actions),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: heading),
          actions,
        ],
      );
    },
  );

  Widget _periodControl() => LayoutBuilder(
    builder: (context, box) {
      final scheme = Theme.of(context).colorScheme;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final style = Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700);
      var contentWidth = 8.0;
      for (final period in TrafficPeriod.values) {
        final painter = TextPainter(
          text: TextSpan(text: _period(period), style: style),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
          maxLines: 1,
        )..layout();
        contentWidth += painter.width + 32;
        painter.dispose();
      }
      final width = math.max(box.maxWidth, contentWidth);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: CommonTabBar<TrafficPeriod>(
            proportionalWidth: true,
            groupValue: _range.period,
            onValueChanged: (period) {
              if (period == null) return;
              setState(() {
                _range = TrafficRange(period, _now());
                _followCurrent = true;
                _page = 0;
              });
            },
            cornerRadius: const Radius.circular(FluxoraRadius.full),
            thumbRadius: const Radius.circular(FluxoraRadius.full),
            padding: const EdgeInsets.all(4),
            backgroundColor: scheme.onSurface.withValues(alpha: .05),
            thumbColor: scheme.primaryContainer,
            children: {
              for (final period in TrafficPeriod.values)
                period: SizedBox(
                  key: ValueKey('period-${period.name}'),
                  height: 40 * scale,
                  child: Center(
                    child: Text(
                      _period(period),
                      softWrap: false,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: period == _range.period
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: period == _range.period
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            },
          ),
        ),
      );
    },
  );

  Widget _periodNavigation(TrafficLedger? ledger, TrafficApp? app) {
    final previous = ledger?.adjacent(_range, -1, includeApps: _apps);
    final next = ledger?.adjacent(_range, 1, includeApps: _apps);
    final calendar =
        _range.period == TrafficPeriod.today ||
        _range.period == TrafficPeriod.week ||
        _range.period == TrafficPeriod.month;
    final offline = _snapshot != null && !_snapshot!.online;
    final partial = _apps && app == null
        ? ledger?.appsPartial == true
        : ledger?.report(_range, app: app).partial == true;
    return Row(
      children: [
        if (calendar)
          IconButton(
            tooltip: context.l10n.uiPreviousPeriod,
            onPressed: previous == null
                ? null
                : () => setState(() {
                    _range = previous;
                    _followCurrent = false;
                    _page = 0;
                  }),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
        Expanded(
          child: Text(
            _rangeLabel(ledger, app),
            textAlign: calendar ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (offline)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Text(
              context.l10n.uiOfflineHistory,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        if (partial)
          Tooltip(
            message: context.l10n.uiPartialRecordsObservedTrafficOnly,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (calendar)
          IconButton(
            tooltip: context.l10n.uiNextPeriod,
            onPressed: next == null
                ? null
                : () => setState(() {
                    _range = next;
                    _followCurrent =
                        next.start == TrafficRange(next.period, _now()).start;
                    _page = 0;
                  }),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
      ],
    );
  }

  Widget _rankingCard(
    TrafficLedger? ledger,
    List<({TrafficApp app, TrafficReport report})> rows,
    int observed,
    bool canChange,
  ) => FluxoraCard(
    key: const ValueKey('traffic-ranking'),
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final title = Row(
              children: [
                const Icon(Icons.apps_rounded, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _range.period == TrafficPeriod.session
                        ? context.l10n.uiSessionAppUsage
                        : context.l10n.uiAppRanking,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            );
            final action = TextButton(
              onPressed: () => _navigate(() => _apps = true),
              child: Text(context.l10n.allApps),
            );
            if (_apps) return title;
            if (constraints.maxWidth < 400) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  title,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: action,
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: title),
                action,
              ],
            );
          },
        ),
        if (ledger == null || (!ledger.appsEnabled && ledger.apps.isEmpty))
          _appOptIn(canChange && ledger?.enabled == true)
        else if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              context.l10n.uiNoAppRecords,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final row in rows) _appRow(row, observed),
      ],
    ),
  );
  Widget _notice(String text, {bool retry = false}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info_outline_rounded, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      if (retry)
        IconButton(
          tooltip: context.l10n.retry,
          onPressed: _refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
    ],
  );
  Widget _summary(TrafficReport? report) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final values = [
        (context.l10n.upload, report?.bytes?.up, Icons.north_rounded, _up),
        (
          context.l10n.download,
          report?.bytes?.down,
          Icons.south_rounded,
          _down,
        ),
        (
          context.l10n.uiTotal,
          report?.bytes?.total,
          Icons.swap_vert_rounded,
          Theme.of(context).colorScheme.primary,
        ),
      ];
      final columns = box.maxWidth / scale < 250 ? 1 : 3;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (title, bytes, icon, color) in values)
            SizedBox(
              width: (box.maxWidth - (columns - 1) * 8) / columns,
              child: FluxoraCard(
                tint: color,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Tooltip(
                  message: bytes == null
                      ? context.l10n.uiNotRecorded
                      : '$title · $bytes B',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, size: 17, color: color),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          bytes == null ? '—' : formatTrafficBytes(bytes),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _trend(TrafficReport? report) => FluxoraCard(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final title = Text(
              _nested
                  ? context.l10n.uiTrafficTrend
                  : switch (_range.period) {
                      TrafficPeriod.today => context.l10n.uiHourlyUsage,
                      TrafficPeriod.week => context.l10n.uiDailyUsage,
                      TrafficPeriod.month => context.l10n.uiDaysThisMonth,
                      TrafficPeriod.all => context.l10n.uiMonthlyHistory,
                      _ => context.l10n.uiTrafficTrend,
                    },
              style: Theme.of(context).textTheme.titleSmall,
            );
            final legend = _directionControls();
            if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
                260) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, legend],
              );
            }
            return Row(
              children: [
                Expanded(child: title),
                legend,
              ],
            );
          },
        ),
        const SizedBox(height: 6),
        TrafficChart(
          points: report?.points ?? const [],
          plotHeight: _range.period == TrafficPeriod.month ? 128 : 154,
          stacked:
              _range.period == TrafficPeriod.week ||
              _range.period == TrafficPeriod.all,
          upload: _upload,
          download: _download,
          upColor: _up,
          downColor: _down,
          emptyLabel: context.l10n.uiNoTrendRecorded,
        ),
        if (!_nested && report != null) _periodHighlights(report),
      ],
    ),
  );

  Widget _directionControls() => Wrap(
    spacing: 2,
    children: [
      _legend(
        context.l10n.upload,
        _up,
        _upload,
        (v) => setState(() => _upload = v),
      ),
      _legend(
        context.l10n.download,
        _down,
        _download,
        (v) => setState(() => _download = v),
      ),
    ],
  );

  Widget _periodHighlights(TrafficReport report) {
    final observed = report.points.where((p) => p.bytes != null).toList();
    if (observed.isEmpty) return const SizedBox.shrink();
    final peak = observed.reduce(
      (a, b) => a.bytes!.total >= b.bytes!.total ? a : b,
    );
    String label(TrafficPoint p) {
      final date = DateTime.tryParse(p.label);
      return date == null ? p.label : _shortDate(date);
    }

    final average =
        observed.fold(0, (sum, p) => sum + p.bytes!.total) ~/ observed.length;
    final peakLabel = _range.period == TrafficPeriod.today
        ? context.l10n.uiPeakHour
        : _range.period == TrafficPeriod.all
        ? context.l10n.uiPeakMonth
        : context.l10n.uiPeakDay;
    final averageLabel = _range.period == TrafficPeriod.today
        ? context.l10n.uiPerRecordedHour
        : _range.period == TrafficPeriod.all
        ? context.l10n.uiPerRecordedMonth
        : context.l10n.uiPerRecordedDay;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(
            height: 1,
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: .4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              for (final (title, value) in [
                (peakLabel, label(peak)),
                (averageLabel, formatTrafficBytes(average)),
              ])
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(value, style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _usageComparison(TrafficLedger ledger) {
    final comparison = TrafficUsageAnalysis.compare(
      ledger,
      _range,
      now: _now(),
    );
    String signed(int? value) => value == null
        ? context.l10n.uiComparisonUnavailable
        : '${value >= 0 ? '+' : '−'}${formatTrafficBytes(value.abs())}';
    final appComparisons = ledger.appsEnabled
        ? TrafficUsageAnalysis.compareApps(
            ledger,
            _range,
            now: _now(),
          ).where((delta) => delta.key != 'unknown')
        : const <TrafficAppDelta>[];
    final deltas = appComparisons
        .where(
          (delta) =>
              delta.status == TrafficComparisonStatus.exact &&
              delta.totalDelta != null &&
              delta.totalDelta != 0,
        )
        .toList();
    final partialApps = appComparisons
        .where(
          (delta) =>
              delta.status == TrafficComparisonStatus.partial &&
              delta.current != null &&
              delta.current!.total > 0,
        )
        .toList();
    final appsByKey = {for (final app in ledger.apps) app.key: app};
    final increases = deltas
        .where((delta) => delta.totalDelta! > 0)
        .take(3)
        .toList();
    final decreases = deltas
        .where((delta) => delta.totalDelta! < 0)
        .toList()
        .reversed
        .take(3);
    return FluxoraCard(
      key: const ValueKey('traffic-usage-analysis'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows_rounded, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.uiUsageAnalysis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (comparison.current != null && comparison.previous != null) ...[
            Text(
              '${context.l10n.uiCurrentPeriod}: ${formatTrafficBytes(comparison.current!.total)}',
            ),
            Text(
              '${context.l10n.uiPreviousPeriod}: ${formatTrafficBytes(comparison.previous!.total)}',
            ),
            const SizedBox(height: 4),
            Text(
              '${context.l10n.uiPeriodChange}: ${comparison.totalDelta! >= 0 ? '+' : '−'}${formatTrafficBytes(comparison.totalDelta!.abs())}'
              '${comparison.totalPercentChange == null ? '' : ' · ${NumberFormat.percentPattern(Localizations.localeOf(context).toString()).format(comparison.totalPercentChange)}'}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              '${context.l10n.connectionUpload}: ${signed(comparison.uploadDelta)} · '
              '${context.l10n.connectionDownload}: ${signed(comparison.downloadDelta)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (comparison.status == TrafficComparisonStatus.partial)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${context.l10n.uiPartialRecordsObservedTrafficOnly} · ${comparison.pairedBuckets}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ] else
            Text(
              context.l10n.uiComparisonUnavailable,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (increases.isNotEmpty || decreases.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              context.l10n.uiAppRanking,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final delta in [...increases, ...decreases])
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Icon(
                      delta.totalDelta! > 0
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _appName(appsByKey[delta.key]!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${delta.totalDelta! > 0 ? '+' : '−'}${formatTrafficBytes(delta.totalDelta!.abs())}',
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
              ),
          ],
          if (partialApps.isNotEmpty) ...[
            if (increases.isNotEmpty || decreases.isNotEmpty)
              const Divider(height: 24),
            if (comparison.status != TrafficComparisonStatus.partial)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  context.l10n.uiPartialRecordsObservedTrafficOnly,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            for (final delta in partialApps.take(5))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _appName(appsByKey[delta.key]!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${context.l10n.uiCurrentPeriod}: ${formatTrafficBytes(delta.current!.total)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context
                  .l10n
                  .uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _applicationNetworkActivity(
    TrafficApp app,
    TrafficApplicationSnapshot? snapshot,
  ) {
    final l = context.l10n;
    final available =
        snapshot?.observation == TrafficApplicationObservation.observed;
    final singlePath =
        available &&
            snapshot!.connections
                    .map((connection) => connection.metadata.processPath)
                    .where((path) => path.isNotEmpty)
                    .toSet()
                    .length ==
                1
        ? snapshot.connections
              .map((connection) => connection.metadata.processPath)
              .firstWhere((path) => path.isNotEmpty)
        : null;
    final connections = available
        ? snapshot!.connections
        : const <TrackerInfo>[];
    final profile = ref.watch(currentProfileProvider);
    final receipt = globalState.lastAppliedConfig;
    final canCreateRule =
        singlePath != null &&
        exactProcessPathRule(singlePath, 'DIRECT') != null &&
        canCreateRuleDraft(ref, profile, receipt);
    final undo = globalState.hasAppController
        ? globalState.appController.pendingRuleUndo
        : null;
    final undoFields = undo?.rule.value.split(',') ?? const <String>[];
    final canUndoRule =
        profile != null &&
        receipt != null &&
        globalState.hasAppController &&
        globalState.isStart &&
        undo != null &&
        undo.receipt == receipt &&
        undo.after == profile.overrideData &&
        undoFields.length >= 3 &&
        undoFields[0] == 'PROCESS-PATH' &&
        undoFields[1] == singlePath &&
        receipt.id == profile.id &&
        receipt.generation == globalState.appController.delayConfigGeneration &&
        !receipt.warnings;
    return FluxoraCard(
      key: ValueKey('traffic-app-network-${app.key}'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.hub_outlined, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.uiApplicationNetworkActivity,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (available) Text('${connections.length}'),
              if (system.isDesktop)
                IconButton(
                  tooltip: l.refresh,
                  onPressed: _applicationConnectionsRefreshing
                      ? null
                      : _refreshApplicationConnections,
                  icon: _applicationConnectionsRefreshing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          if (_applicationConnectionsObservedAt != null)
            Text(
              l.aggregateLastUpdated(
                DateFormat.Hm(
                  Localizations.localeOf(context).toString(),
                ).format(_applicationConnectionsObservedAt!),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (_applicationConnectionsRefreshFailed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.uiRefreshFailedShowingTheLastSnapshot,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 8),
          if (_applicationConnectionsRefreshing &&
              _applicationConnectionsObservedAt == null)
            Row(
              children: [
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(l.uiLoadingConnections),
              ],
            )
          else if (_applicationConnectionsRefreshFailed &&
              _applicationConnectionsObservedAt == null)
            Text(
              l.uiConnectionsUnavailable,
              style: Theme.of(context).textTheme.bodySmall,
            )
          else if (snapshot?.observation ==
              TrafficApplicationObservation.unavailable)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.uiApplicationIdentityUnavailable,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (system.isAndroid)
                  ListItem.next(
                    leading: const Icon(Icons.shield_outlined),
                    title: Text(
                      l.appAccessControl,
                      key: const ValueKey('traffic-app-access-control-label'),
                    ),
                    subtitle: Text(l.uiAndroidVpnScopeUnknown),
                    delegate: NextDelegate(
                      title: l.appAccessControl,
                      builder: (_) => const AccessView(),
                    ),
                  ),
              ],
            )
          else if (snapshot?.observation ==
              TrafficApplicationObservation.noConnections)
            Text(
              l.uiNoMatchingObservedConnections,
              style: Theme.of(context).textTheme.bodySmall,
            )
          else ...[
            if (singlePath != null)
              SelectableText(
                singlePath,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (canCreateRule)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: ValueKey('traffic-app-create-rule-${app.key}'),
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l.uiCreateApplicationRule),
                  onPressed: () async {
                    try {
                      await showRuleDraftFromCurrentProfile(
                        context,
                        ref,
                        receipt: receipt!,
                        targets: const [],
                        processPath: singlePath,
                        title: l.uiCreateApplicationRule,
                      );
                      if (mounted) setState(() {});
                    } catch (_) {
                      if (mounted) context.showNotifier(l.ruleContextChanged);
                    }
                  },
                ),
              ),
            if (canUndoRule)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: ValueKey('traffic-app-undo-rule-${app.key}'),
                  icon: const Icon(Icons.undo),
                  label: Text(l.undo),
                  onPressed: () async {
                    try {
                      await globalState.appController.saveConnectionRule(
                        undo.edit(profile),
                      );
                      if (mounted) setState(() {});
                    } catch (_) {
                      if (mounted) context.showNotifier(l.ruleContextChanged);
                    }
                  },
                ),
              ),
            if (undo != null &&
                singlePath != null &&
                connections.any(undo.observed))
              Text(
                l.ruleObservedExact,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  '${l.connectionUpload}: ${snapshot!.hasCompleteRates ? '${formatTrafficBytes(snapshot.uploadBytesPerSecond!)} ${l.uiPerSecond}' : l.uiNotProvided}',
                ),
                Text(
                  '${l.connectionDownload}: ${snapshot.hasCompleteRates ? '${formatTrafficBytes(snapshot.downloadBytesPerSecond!)} ${l.uiPerSecond}' : l.uiNotProvided}',
                ),
              ],
            ),
            for (final (label, values) in [
              (l.uiObservedPath, snapshot.chains),
              (l.uiMatchedRule, snapshot.rules),
              (l.uiAnyProtocol, snapshot.protocols),
            ])
              if (values.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      for (final entry in values.entries)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${entry.key} · ${entry.value}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
            if (connections.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: math
                    .min(
                      360.0,
                      math.max(TrackerInfoItem.height, 1.0) *
                          connections.length,
                    )
                    .toDouble(),
                child: ListView.builder(
                  itemCount: connections.length,
                  itemBuilder: (context, index) {
                    final connection = connections[index];
                    return TrackerInfoItem(
                      key: ValueKey(
                        'traffic-app-connection-${app.key}-${connection.id}',
                      ),
                      index: index,
                      count: connections.length,
                      trackerInfo: connection,
                      active: true,
                      detailTitle: l.details,
                      trailing: IconButton(
                        tooltip: l.uiCloseConnection,
                        onPressed: _closingConnections.contains(connection.id)
                            ? null
                            : () =>
                                  _closeApplicationConnection(app, connection),
                        icon: _closingConnections.contains(connection.id)
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.block_rounded),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _usageReport(TrafficLedger ledger, {TrafficApp? app}) {
    final now = _now();
    final report = ledger.report(_range, app: app);
    final comparison = TrafficUsageAnalysis.compare(
      ledger,
      _range,
      app: app,
      now: now,
    );
    final appComparisons = app == null && ledger.appsEnabled
        ? TrafficUsageAnalysis.compareApps(
            ledger,
            _range,
            now: now,
          ).where((delta) => delta.key != 'unknown')
        : const <TrafficAppDelta>[];
    final deltas = appComparisons
        .where(
          (delta) =>
              delta.status == TrafficComparisonStatus.exact &&
              delta.totalDelta != null,
        )
        .toList();
    final partialApps = appComparisons
        .where(
          (delta) =>
              delta.status == TrafficComparisonStatus.partial &&
              delta.current != null &&
              delta.current!.total > 0,
        )
        .toList();
    final forecast = app == null
        ? TrafficBudgetForecast.evaluate(ledger, _reminder, now)
        : null;
    final peakPoints = report.points.where((point) => point.bytes != null);
    final peak = peakPoints.isEmpty
        ? null
        : peakPoints.reduce(
            (first, next) =>
                first.bytes!.total >= next.bytes!.total ? first : next,
          );
    final lines = <String>[
      context.l10n.trafficUsage,
      '${_period(_range.period)} · ${_rangeLabel(ledger, null)}',
      '${context.l10n.trafficUsage}: ${report.bytes == null ? context.l10n.noUsageData : formatTrafficBytes(report.bytes!.total)}',
      '${context.l10n.connectionUpload}: ${report.bytes == null ? context.l10n.uiNotProvided : formatTrafficBytes(report.bytes!.up)}',
      '${context.l10n.connectionDownload}: ${report.bytes == null ? context.l10n.uiNotProvided : formatTrafficBytes(report.bytes!.down)}',
      if (app == null)
        '${context.l10n.trafficUnknownBytes}: ${formatTrafficBytes(report.unassigned.total)}',
      '${context.l10n.uiCurrentPeriod}: ${comparison.current == null ? context.l10n.uiComparisonUnavailable : formatTrafficBytes(comparison.current!.total)}',
      '${context.l10n.uiPreviousPeriod}: ${comparison.previous == null ? context.l10n.uiComparisonUnavailable : formatTrafficBytes(comparison.previous!.total)}',
      '${context.l10n.uiPeriodChange}: ${comparison.totalDelta == null ? context.l10n.uiComparisonUnavailable : '${comparison.totalDelta! >= 0 ? '+' : '−'}${formatTrafficBytes(comparison.totalDelta!.abs())}'} · ${context.l10n.connectionUpload} ${comparison.uploadDelta == null ? context.l10n.uiComparisonUnavailable : '${comparison.uploadDelta! >= 0 ? '+' : '−'}${formatTrafficBytes(comparison.uploadDelta!.abs())}'} · ${context.l10n.connectionDownload} ${comparison.downloadDelta == null ? context.l10n.uiComparisonUnavailable : '${comparison.downloadDelta! >= 0 ? '+' : '−'}${formatTrafficBytes(comparison.downloadDelta!.abs())}'}',
      report.partial || partialApps.isNotEmpty
          ? context.l10n.uiPartialRecordsObservedTrafficOnly
          : context.l10n.uiCompleteRecordsObservedTrafficOnly,
      if (app != null) context.l10n.uiAppUsage,
      if (app == null) '${context.l10n.uiAppRanking}: ${deltas.length}',
      if (deltas.isNotEmpty)
        for (var i = 0; i < deltas.length && i < 5; i++)
          '${context.l10n.uiApplicationNumber(i + 1)}: ${deltas[i].totalDelta! >= 0 ? '+' : '−'}${formatTrafficBytes(deltas[i].totalDelta!.abs())}',
      if (partialApps.isNotEmpty)
        for (var i = 0; i < partialApps.length && i < 5; i++)
          '${context.l10n.uiApplicationNumber(i + 1)} · ${context.l10n.uiCurrentPeriod}: ${formatTrafficBytes(partialApps[i].current!.total)}',
      if (app == null && peak != null && _range.period != TrafficPeriod.session)
        '${switch (_range.period) {
          TrafficPeriod.today => context.l10n.uiPeakHour,
          TrafficPeriod.week || TrafficPeriod.month => context.l10n.uiPeakDay,
          TrafficPeriod.all => context.l10n.uiPeakMonth,
          TrafficPeriod.session => context.l10n.uiPeakHour,
        }}: ${peak.label} · ${formatTrafficBytes(peak.bytes!.total)}',
      if (app == null && _reminder.enabled && _reminderUsage?.bytes != null)
        '${context.l10n.uiProxyUsageReminder}: ${formatTrafficBytes(_reminderUsage!.bytes!.total)} / ${_reminder.limitBytes == null ? context.l10n.uiNotProvided : formatTrafficBytes(_reminder.limitBytes!)}',
      if (forecast != null) ...[
        '${context.l10n.uiBudgetRemaining}: ${formatTrafficBytes(forecast.remainingBytes)}',
        '${context.l10n.uiEstimatedDailyAverage}: ${formatTrafficBytes(forecast.averageBytesPerDay.round())}',
        if (forecast.estimatedAt.isAfter(
          TrafficReminderCycle.at(now, _reminder.startDay).end,
        ))
          context.l10n.uiBudgetMayNotReachThisCycle
        else
          '${context.l10n.uiEstimatedBudgetReached}: ${_date(forecast.estimatedAt)}',
      ],
      context.l10n.uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis,
    ];
    return lines.join('\n');
  }

  Future<void> _showUsageReport(TrafficLedger ledger) async {
    final app = ledger.apps.where((item) => item.key == _appKey).firstOrNull;
    final report = _usageReport(ledger, app: app);
    final csv = TrafficUsageExport.csv(
      ledger,
      _range,
      _now(),
      selectedApp: app,
    );
    var busy = false;
    var failed = false;
    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialog, update) => GlassAlertDialog(
          title: Text(context.l10n.trafficUsage),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(report),
                  if (failed)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        context.l10n.uiError,
                        style: TextStyle(color: dialog.colorScheme.error),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialog),
              child: Text(context.l10n.close),
            ),
            TextButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      update(() {
                        busy = true;
                        failed = false;
                      });
                      try {
                        final path = await picker.saveFile(
                          'Fluxora-traffic-report.csv',
                          Uint8List.fromList(utf8.encode(csv)),
                          allowedExtensions: const ['csv'],
                        );
                        if (dialog.mounted && path != null) {
                          Navigator.pop(dialog);
                        }
                      } catch (_) {
                        failed = true;
                      } finally {
                        if (dialog.mounted) update(() => busy = false);
                      }
                    },
              icon: const Icon(Icons.table_chart_outlined),
              label: Text(context.l10n.uiCsv),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      update(() {
                        busy = true;
                        failed = false;
                      });
                      try {
                        final path = await picker.saveFile(
                          'Fluxora-traffic-report.txt',
                          Uint8List.fromList(utf8.encode(report)),
                          allowedExtensions: const ['txt'],
                        );
                        if (dialog.mounted && path != null) {
                          Navigator.pop(dialog);
                        }
                      } catch (_) {
                        failed = true;
                      } finally {
                        if (dialog.mounted) update(() => busy = false);
                      }
                    },
              child: Text(failed ? context.l10n.retry : context.l10n.export),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(
    String title,
    Color color,
    bool selected,
    ValueChanged<bool> onChanged,
  ) => Semantics(
    toggled: selected,
    child: TextButton.icon(
      onPressed: () => onChanged(!selected),
      style: TextButton.styleFrom(
        foregroundColor: selected
            ? color
            : Theme.of(context).colorScheme.onSurfaceVariant,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      icon: Icon(selected ? Icons.circle : Icons.circle_outlined, size: 9),
      label: Text(title),
    ),
  );
  Widget _identityCoverage(
    TrafficLedger ledger,
    List<({TrafficApp app, TrafficReport report})> rows,
    int total,
  ) {
    final l = context.l10n;
    final missing = rows
        .where((r) => r.app.key == 'unknown')
        .fold(0, (sum, r) => sum + r.report.bytes!.total);
    final shared = rows.any((r) => r.app.status == 'shared');
    final settings = globalState.config;
    final enabled =
        settings.patchClashConfig.findProcessMode == FindProcessMode.always;
    final ratio = total == 0
        ? '—'
        : NumberFormat.percentPattern(
            Localizations.localeOf(context).toString(),
          ).format(missing / total);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text('${l.trafficUnknownBytes} · $ratio'),
      subtitle: Text(
        '${l.trafficKnownBytes} ${formatTrafficBytes(total - missing)} · ${l.trafficUnknownBytes} ${formatTrafficBytes(missing)}',
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${_period(_range.period)} · ${_rangeLabel(ledger, null)}'),
        Text(l.trafficScopeLedger),
        if (ledger.appsPartial) Text(l.uiPartialRecordsObservedTrafficOnly),
        if (shared) Text(l.uiSharedUIDRecordedAsAGroupIndividualApps),
        if (system.isDesktop)
          Text(
            '${l.findProcessMode} · ${enabled ? l.connectionEnabled : l.connectionDisabled}',
          ),
        Text(l.trafficIdentityHint),
        if (missing > 0) Text(l.uiUnidentifiedTrafficIsNotAssignedToOtherApps),
        if (system.isDesktop && globalState.hasAppController)
          TextButton.icon(
            icon: const Icon(Icons.manage_search),
            label: Text(l.findProcessMode),
            onPressed: () async {
              await showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => const SafeArea(
                  child: SingleChildScrollView(child: FindProcessItem()),
                ),
              );
              if (mounted) setState(() {});
            },
          ),
      ],
    );
  }

  String _appName(TrafficApp app) => app.key == 'unknown'
      ? context.l10n.uiUnknownSource
      : app.status == 'shared'
      ? '${context.l10n.uiShared} ${app.name}'
      : app.name;
  String _identityDescription(TrafficApp app) => app.key == 'unknown'
      ? context.l10n.uiUnidentifiedTrafficIsNotAssignedToOtherApps
      : app.status == 'shared'
      ? context.l10n.uiSharedUIDRecordedAsAGroupIndividualApps
      : context.l10n.uiAppIdentitySuppliedByCoreCurrentInstallationIs;

  Widget _appOptIn(bool enabled) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.uiEnableToSeeUsageByApp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        FilledButton.tonal(
          onPressed: enabled ? () => _change('apps', enabled: true) : null,
          child: Text(context.l10n.uiEnableAppRecording),
        ),
      ],
    ),
  );
  Widget _appFilters(TrafficLedger ledger) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${ledger.enabled && ledger.appsEnabled ? context.l10n.uiRecording : context.l10n.uiRecordingPaused} · ${_date(ledger.appsSince)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 12),
      TextFormField(
        initialValue: _search,
        key: const ValueKey('traffic-search'),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded),
          labelText: context.l10n.uiSearchAppNameOrID,
        ),
        onChanged: (v) => setState(() {
          _search = v;
          _page = 0;
        }),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < 3; i++)
            ChoiceChip(
              shape: const StadiumBorder(),
              label: Text(
                i == 0
                    ? context.l10n.uiTotal
                    : i == 1
                    ? context.l10n.upload
                    : context.l10n.download,
              ),
              selected: _sort == i,
              onSelected: (_) => setState(() {
                _sort = i;
                _page = 0;
              }),
            ),
          FilterChip(
            shape: const StadiumBorder(),
            label: Text(context.l10n.uiIdentifiedOnly),
            selected: _knownOnly,
            onSelected: (v) => setState(() {
              _knownOnly = v;
              _page = 0;
            }),
          ),
        ],
      ),
    ],
  );

  Widget _appRow(({TrafficApp app, TrafficReport report}) row, int observed) {
    final bytes = row.report.bytes!;
    final share = observed > 0 ? bytes.total / observed : null;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      key: ValueKey('traffic-app-${row.app.key}'),
      borderRadius: BorderRadius.circular(FluxoraRadius.listItem),
      onTap: () => _navigate(() {
        _apps = true;
        _appKey = row.app.key;
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Row(
          children: [
            TrafficAppIcon(app: row.app, processPath: _iconPaths[row.app.key]),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _appName(row.app),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 6,
                    runSpacing: 2,
                    children: [
                      Text(
                        formatTrafficBytes(bytes.total),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (share != null)
                        Text(
                          '${(share * 100).toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Tooltip(
                    message:
                        '↑ ${formatTrafficBytes(bytes.up)}  ↓ ${formatTrafficBytes(bytes.down)}',
                    child: Semantics(
                      label: context.l10n.uiShareOfObservedAppTraffic,
                      value: share == null
                          ? '—'
                          : '${(share * 100).toStringAsFixed(1)}%',
                      child: SizedBox(
                        height: 5,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: ColoredBox(
                            color: scheme.onSurface.withValues(alpha: .06),
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: share?.clamp(0, 1) ?? 0,
                              child: Row(
                                children: [
                                  if (bytes.up > 0)
                                    Expanded(
                                      flex: bytes.up,
                                      child: ColoredBox(
                                        color: _up,
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                  if (bytes.down > 0)
                                    Expanded(
                                      flex: bytes.down,
                                      child: ColoredBox(
                                        color: _down,
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetSession() => _confirm(
    'resetSession',
    context.l10n.uiResetSession,
    context.l10n.uiStartsANewSessionDisplayBaselineHistoryAnd,
  );

  Widget _reminderCard() {
    final usage = _reminderUsage;
    final limit = _reminder.limitBytes;
    return FluxoraCard(
      tint: _down,
      onTap: _editReminder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_none_rounded, color: _down),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.uiProxyUsageReminder,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            !_reminder.enabled
                ? context.l10n.uiOffThisDeviceOnly
                : '${usage?.bytes == null ? '—' : formatTrafficBytes(usage!.bytes!.total)} / ${limit == null ? '—' : formatTrafficBytes(limit)}',
          ),
          if (_reminder.enabled && usage != null) ...[
            const SizedBox(height: 8),
            Text(
              '${_date(usage.cycle.start)} — ${_date(DateTime(usage.cycle.end.year, usage.cycle.end.month, usage.cycle.end.day - 1))}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (!usage.complete)
              Text(
                context.l10n.uiIncompleteRecordsQuotaAlertsAreSuppressed,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (usage.firstRecorded != null)
              Text(
                '${context.l10n.uiAvailableRecords}: ${_date(usage.firstRecorded!)} — ${_date(usage.lastRecorded!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (_reminderThreshold != null)
              Text('${context.l10n.uiNotifiedThisCycle}: $_reminderThreshold%'),
          ],
          if (_reminderError != null)
            Text(
              context.l10n.uiReminderSettingsCouldNotBeReadOrSaved,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }

  Widget _recordingSwitch(TrafficLedger? ledger, bool canChange) => FluxoraCard(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: SwitchListTile.adaptive(
      key: const ValueKey('traffic-recording-switch'),
      title: Text(context.l10n.uiEnableTrafficStatistics),
      subtitle: Text(
        ledger?.enabled == true
            ? context.l10n.uiSavedLocallyHistoryIsKeptWhenOff
            : context.l10n.uiOffLiveSpeedIsUnaffected,
      ),
      value: ledger?.enabled == true,
      onChanged: canChange && ledger != null
          ? (value) => _change('recording', enabled: value)
          : null,
    ),
  );

  Widget _settingsContent(TrafficLedger? ledger, bool enabled) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _recordingSwitch(ledger, enabled),
      if (_failure != null)
        _notice(
          _failure == 'write_failed'
              ? context.l10n.uiSettingsCouldNotBeSavedPleaseRetry
              : context
                    .l10n
                    .uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease,
          retry: true,
        ),
      const SizedBox(height: 16),
      _reminderCard(),
      if (_reminderError != null)
        TextButton.icon(
          onPressed: _resetReminder,
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(context.l10n.uiResetLocalReminder),
        ),
      const SizedBox(height: 20),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(context.l10n.uiRecordAppTraffic),
        subtitle: Text(context.l10n.uiNoDestinationsSavedHistoryIsKeptWhenOff),
        value: ledger?.appsEnabled == true,
        onChanged: enabled && ledger?.enabled == true
            ? (v) => _change('apps', enabled: v)
            : null,
      ),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.restart_alt_rounded),
        title: Text(context.l10n.uiResetSession),
        enabled: enabled,
        onTap: enabled ? _resetSession : null,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.history_rounded),
        title: Text(context.l10n.uiClearTrafficHistory),
        subtitle: Text(context.l10n.uiKeepsSessionCountersAndAppRecords),
        enabled: enabled,
        onTap: enabled
            ? () => _confirm(
                'clearGlobal',
                context.l10n.uiClearTrafficHistory,
                context.l10n.uiClearsDayWeekMonthAndAllTimeHistory,
              )
            : null,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.delete_outline_rounded),
        title: Text(context.l10n.uiClearAppRecords),
        subtitle: Text(context.l10n.uiKeepsGlobalHistory),
        enabled: enabled,
        onTap: enabled
            ? () => _confirm(
                'clearApps',
                context.l10n.uiClearAppRecords,
                context.l10n.uiOnlyAppAttributionIsClearedGlobalHistoryIs,
              )
            : null,
      ),
      if (_snapshot?.online != true)
        _notice(context.l10n.uiHistoryIsReadOnlyOfflineConnectTheService),
    ],
  );

  Widget _coverage(
    TrafficLedger? ledger,
    TrafficReport? report,
    _AppRanking data,
  ) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    leading: const Icon(Icons.shield_outlined),
    title: Text(context.l10n.uiCoverageAccuracy),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context
              .l10n
              .uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      const SizedBox(height: 12),
      if (ledger != null)
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${context.l10n.uiUnassignedDateAllTime}: ${formatTrafficBytes(report?.unassigned.total ?? ledger.history.unassigned.total)}\n${context.l10n.uiLastObservation}: ${_date(ledger.updated)} ${DateFormat.Hms().format(ledger.updated.toLocal())}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      if (ledger != null && ledger.apps.isNotEmpty)
        Builder(
          builder: (context) {
            final rows = data.rows;
            final observed = data.observed;
            final known = rows
                .where((r) => r.app.key != 'unknown')
                .fold(0, (sum, r) => sum + r.report.bytes!.total);
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${context.l10n.uiAppAttributionThisPeriod}: ${observed == 0 ? '—' : '${(known / observed * 100).toStringAsFixed(1)}%'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          },
        ),
    ],
  );

  Widget _byteDetails(TrafficReport report) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    leading: const Icon(Icons.table_rows_rounded),
    title: Text(context.l10n.uiExactByteDetails),
    children: [
      for (final point in report.points)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(point.label),
          subtitle: Text(
            point.bytes == null
                ? '—'
                : '↑ ${point.bytes!.up} B   ↓ ${point.bytes!.down} B',
          ),
        ),
    ],
  );
}
