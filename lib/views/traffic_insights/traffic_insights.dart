import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'traffic_reminder_editor.dart';
import 'traffic_app_icon.dart';
import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/services/traffic_app_icons.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:intl/intl.dart';
import 'traffic_chart.dart';

String _t(BuildContext c, String zh, String en) =>
    Localizations.localeOf(c).languageCode == 'zh' ? zh : en;

class TrafficInsightsView extends StatefulWidget {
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
  State<TrafficInsightsView> createState() => _TrafficInsightsViewState();
}

class _TrafficInsightsViewState extends State<TrafficInsightsView>
    with WidgetsBindingObserver {
  late final TrafficRepository _repository =
      widget.repository ?? CoreTrafficRepository();
  TrafficSnapshot? _snapshot;
  bool _busy = false,
      _reading = false,
      _foreground = true,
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
  bool _knownOnly = false, _settings = false, _systemSource = false;
  final _scroll = ScrollController();
  late final _reminderStore = widget.reminderStore ?? TrafficReminderStore();
  TrafficReminderSettings _reminder = const TrafficReminderSettings();
  String? _reminderError;
  TrafficReminderUsage? _reminderUsage;
  int? _reminderThreshold;
  TrafficLedger? _rankedLedger;
  DateTime? _rankedStart;
  TrafficPeriod? _rankedPeriod;
  List<({TrafficApp app, TrafficReport report})> _ranked = [];
  final Map<String, String> _iconPaths = {};
  final Set<String> _iconAttempts = {};
  bool _loadingIcons = false;

  Future<void> _loadIconPaths() async {
    final source = _repository is TrafficAppIconSource
        ? _repository as TrafficAppIconSource
        : null;
    final ledger = _snapshot?.ledger;
    if (source == null ||
        _loadingIcons ||
        !_foreground ||
        _snapshot?.online != true ||
        ledger == null) {
      return;
    }
    final keys = ledger.apps
        .where(
          (app) => app.status == 'process' && !_iconAttempts.contains(app.key),
        )
        .map((app) => app.key)
        .toSet();
    if (keys.isEmpty) return;
    _loadingIcons = true;
    _iconAttempts.addAll(keys);
    try {
      final paths = await source.iconPaths(keys);
      if (mounted && paths.isNotEmpty) {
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
      // Missing live identities affect decoration only. Manual refresh retries.
    } finally {
      _loadingIcons = false;
    }
  }

  Future<void> _refresh() {
    _iconAttempts.removeWhere((key) => !_iconPaths.containsKey(key));
    return _read();
  }

  List<({TrafficApp app, TrafficReport report})> _rows(TrafficLedger? ledger) {
    if (ledger == null) return [];
    if (!identical(ledger, _rankedLedger) ||
        _rankedStart != _range.start ||
        _rankedPeriod != _range.period) {
      _rankedLedger = ledger;
      _rankedStart = _range.start;
      _rankedPeriod = _range.period;
      _ranked = ledger
          .appReports(_range)
          .where((r) => r.report.bytes != null)
          .toList(growable: false);
    }
    return _ranked;
  }

  void _navigate(VoidCallback update) {
    setState(update);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool get _nested => _apps || _appKey != null || _settings || _systemSource;
  void _back() {
    if (_systemSource) {
      _navigate(() => _systemSource = false);
    } else if (_settings) {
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
    if (!mounted || !_foreground || _busy || ledger == null) return;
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
            _t(
              context,
              '本设备 Fluxora 代理用量已达到提醒额度的 ${reached.last}%。',
              'Fluxora proxy usage on this device reached ${reached.last}% of your reminder quota.',
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _reminderError = 'save');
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
        title: Text(_t(c, '重置本地提醒', 'Reset local reminder')),
        content: Text(
          _t(
            c,
            '仅清除提醒设置与提醒记录，恢复为关闭。流量历史保持不变。',
            'Clears reminder settings and delivery markers, and turns reminders off. Traffic history is kept.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(_t(c, '取消', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(_t(c, '确认', 'Confirm')),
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
    WidgetsBinding.instance.addObserver(this);
    unawaited(_read());
    unawaited(_loadReminder());
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_foreground && !_busy && TickerMode.valuesOf(context).enabled) {
        unawaited(_read());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) unawaited(_read());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _read() async {
    if (!mounted || !_foreground || _reading || _busy) return;
    _reading = true;
    _readDone = Completer<void>();
    try {
      final result = await _repository.read();
      if (mounted) {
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
      if (mounted) setState(() => _failure = 'read_failed');
    } finally {
      _reading = false;
      _readDone?.complete();
      _readDone = null;
    }
    if (mounted) {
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
            child: Text(_t(c, '取消', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(_t(c, '确认', 'Confirm')),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _change(action, key: key);
  }

  String _period(TrafficPeriod p) => switch (p) {
    TrafficPeriod.session => _t(context, '本次', 'Session'),
    TrafficPeriod.today => _t(context, '今日', 'Today'),
    TrafficPeriod.week => _t(context, '本周', 'Week'),
    TrafficPeriod.month => _t(context, '本月', 'Month'),
    TrafficPeriod.all => _t(context, '累计', 'All'),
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
          ? _t(context, '尚未记录', 'No records yet')
          : '${_date(l.sessionSince)} · ${DateFormat.Hm().format(l.sessionSince.toLocal())}',
    TrafficPeriod.all =>
      l == null
          ? _t(context, '尚未记录', 'No records yet')
          : '${_t(context, '开始于', 'Since')} ${_date(_historyStart(l, app))}',
    TrafficPeriod.month => DateFormat.yMMMM(
      Localizations.localeOf(context).toString(),
    ).format(_range.start),
    TrafficPeriod.week =>
      '${_date(_range.start)} — ${_date(DateTime(_range.end.year, _range.end.month, _range.end.day - 1))}',
    _ => _date(_range.start),
  };
  Color get _up => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff67dfd7)
      : const Color(0xff007c83);
  Color get _down => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffbfadff)
      : const Color(0xff7151c6);

  @override
  Widget build(BuildContext context) {
    final ledger = _snapshot?.ledger;
    TrafficApp? app;
    for (final candidate in ledger?.apps ?? <TrafficApp>[]) {
      if (candidate.key == _appKey) app = candidate;
    }
    final report = ledger?.report(_range, app: app);
    final enabled = _snapshot?.online == true && !_busy;
    final rows = _rows(ledger);
    final hasRecords = _apps && app == null
        ? rows.isNotEmpty
        : report?.bytes != null;
    final partial = _apps && app == null
        ? ledger?.appsPartial == true || rows.any((r) => r.report.partial)
        : report?.partial == true;
    final previous = ledger?.adjacent(_range, -1, includeApps: _apps);
    final next = ledger?.adjacent(_range, 1, includeApps: _apps);
    final sorted = rows
        .where(
          (r) =>
              (!_knownOnly || r.app.key != 'unknown') &&
              '${_appName(r.app)} ${r.app.key}'.toLowerCase().contains(
                _search.toLowerCase(),
              ),
        )
        .toList();
    int rank(TrafficBytes b) => _sort == 1
        ? b.up
        : _sort == 2
        ? b.down
        : b.total;
    sorted.sort((a, b) {
      final result = rank(b.report.bytes!).compareTo(rank(a.report.bytes!));
      return result == 0 ? a.app.key.compareTo(b.app.key) : result;
    });
    final pageCount = math.max(1, (sorted.length / 20).ceil());
    final page = _page.clamp(0, pageCount - 1);
    final visible = _apps
        ? sorted.skip(page * 20).take(20).toList()
        : sorted.take(3).toList();
    final known = rows
        .where((r) => r.app.key != 'unknown')
        .fold(0, (sum, r) => sum + r.report.bytes!.total);
    final unknown = rows
        .where((r) => r.app.key == 'unknown')
        .fold(0, (sum, r) => sum + r.report.bytes!.total);
    final title = _systemSource
        ? _t(context, '设备网络用量', 'Device network usage')
        : _settings
        ? _t(context, '流量设置', 'Traffic settings')
        : app != null
        ? _appName(app)
        : _apps
        ? _t(context, '应用流量', 'App usage')
        : _t(context, '流量使用情况', 'Traffic usage');
    Widget section(Widget child) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
    );
    return PopScope(
      canPop: !_nested,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _back},
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 12, 4),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: app != null
                              ? _t(context, '返回排行榜', 'Back to ranking')
                              : _t(context, '返回', 'Back'),
                          onPressed: _back,
                          icon: const BackButtonIcon(),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!_settings && !_systemSource)
                          IconButton(
                            tooltip: _t(context, '统计选项', 'Statistics options'),
                            onPressed: () => _navigate(() => _settings = true),
                            icon: const Icon(Icons.tune_rounded),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _systemSource
                            ? _t(
                                context,
                                'Android 系统统计 · 独立来源 · 未启用',
                                'Android system statistics · separate source · off',
                              )
                            : _t(
                                context,
                                'Fluxora 代理流量 · 本设备',
                                'Fluxora proxy traffic · this device',
                              ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: Scrollbar(
                          controller: _scroll,
                          child: CustomScrollView(
                            controller: _scroll,
                            key: const ValueKey('traffic-scroll'),
                            slivers: [
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  8,
                                  20,
                                  24,
                                ),
                                sliver: SliverMainAxisGroup(
                                  slivers: [
                                    if (_systemSource)
                                      section(_systemInformation())
                                    else if (_settings) ...[
                                      section(
                                        _settingsContent(ledger, enabled),
                                      ),
                                      section(_coverage(ledger, report)),
                                    ] else ...[
                                      section(
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: [
                                              for (final period
                                                  in TrafficPeriod.values)
                                                Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional.only(
                                                        end: 8,
                                                      ),
                                                  child: ChoiceChip(
                                                    shape:
                                                        const StadiumBorder(),
                                                    key: ValueKey(
                                                      'period-${period.name}',
                                                    ),
                                                    label: Text(
                                                      _period(period),
                                                    ),
                                                    selected:
                                                        _range.period == period,
                                                    onSelected: (_) =>
                                                        setState(() {
                                                          _range = TrafficRange(
                                                            period,
                                                            _now(),
                                                          );
                                                          _followCurrent = true;
                                                          _page = 0;
                                                        }),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      section(
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                _rangeLabel(ledger, app),
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodyMedium,
                                              ),
                                            ),
                                            if (_range.period ==
                                                    TrafficPeriod.today ||
                                                _range.period ==
                                                    TrafficPeriod.week ||
                                                _range.period ==
                                                    TrafficPeriod.month) ...[
                                              IconButton(
                                                tooltip: _t(
                                                  context,
                                                  '上一期',
                                                  'Previous period',
                                                ),
                                                onPressed: previous == null
                                                    ? null
                                                    : () => setState(() {
                                                        _range = previous;
                                                        _followCurrent = false;
                                                        _page = 0;
                                                      }),
                                                icon: const Icon(
                                                  Icons.chevron_left_rounded,
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: _t(
                                                  context,
                                                  '下一期',
                                                  'Next period',
                                                ),
                                                onPressed: next == null
                                                    ? null
                                                    : () => setState(() {
                                                        _range = next;
                                                        _followCurrent =
                                                            next.start ==
                                                            TrafficRange(
                                                              next.period,
                                                              _now(),
                                                            ).start;
                                                        _page = 0;
                                                      }),
                                                icon: const Icon(
                                                  Icons.chevron_right_rounded,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      section(
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            _status(
                                              !hasRecords
                                                  ? _t(
                                                      context,
                                                      '尚未记录',
                                                      'No records yet',
                                                    )
                                                  : partial
                                                  ? _t(
                                                      context,
                                                      '部分记录',
                                                      'Partial records',
                                                    )
                                                  : _t(
                                                      context,
                                                      '已记录区间',
                                                      'Observed interval',
                                                    ),
                                              Icons.history_rounded,
                                            ),
                                            if (_snapshot != null &&
                                                !_snapshot!.online)
                                              _status(
                                                _t(
                                                  context,
                                                  '离线历史',
                                                  'Offline history',
                                                ),
                                                Icons.cloud_off_rounded,
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (_failure != null ||
                                          ledger?.warning != null)
                                        section(
                                          _notice(
                                            _failure == 'write_failed'
                                                ? _t(
                                                    context,
                                                    '保存未完成。请重试；当前代理连接不受影响。',
                                                    'Changes could not be saved. Retry; your connection is unaffected.',
                                                  )
                                                : _t(
                                                    context,
                                                    '统计存储或读取有缺口，当前显示可恢复的记录。',
                                                    'Statistics could not be fully read or saved. Available records are shown.',
                                                  ),
                                            retry: true,
                                          ),
                                        ),
                                      if (_snapshot == null && _failure == null)
                                        section(
                                          const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                      else ...[
                                        if (!_apps || app != null)
                                          section(
                                            LayoutBuilder(
                                              builder: (context, box) {
                                                if (box.maxWidth >= 840 &&
                                                    box.maxWidth /
                                                            MediaQuery.textScalerOf(
                                                              context,
                                                            ).scale(1) >=
                                                        760) {
                                                  return Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Expanded(
                                                        flex: 4,
                                                        child: _summary(report),
                                                      ),
                                                      const SizedBox(width: 20),
                                                      Expanded(
                                                        flex: 6,
                                                        child: _trend(report),
                                                      ),
                                                    ],
                                                  );
                                                }
                                                return Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .stretch,
                                                  children: [
                                                    _summary(report),
                                                    const SizedBox(height: 16),
                                                    _trend(report),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                        if (app != null) ...[
                                          section(
                                            ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              leading: TrafficAppIcon(
                                                app: app,
                                                processPath:
                                                    _iconPaths[app.key],
                                              ),
                                              title: SelectableText(
                                                _appName(app),
                                              ),
                                              subtitle: Text(
                                                '${_t(context, '开始记录于', 'Recording since')} ${_date(app.since)}\n${_identityDescription(app)}',
                                              ),
                                            ),
                                          ),
                                          section(
                                            TextButton.icon(
                                              onPressed: enabled
                                                  ? () => _confirm(
                                                      'clearApps',
                                                      _t(
                                                        context,
                                                        '清除此应用记录',
                                                        'Clear this app',
                                                      ),
                                                      _t(
                                                        context,
                                                        '仅清除此应用的历史和本次计数，总量历史保留。',
                                                        'Only this app’s history and session counters are cleared. Global history is kept.',
                                                      ),
                                                      key: app!.key,
                                                    )
                                                  : null,
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                              ),
                                              label: Text(
                                                _t(
                                                  context,
                                                  '清除此应用记录',
                                                  'Clear this app',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ] else ...[
                                          section(
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    _t(
                                                      context,
                                                      '各应用代理流量',
                                                      'Per-app proxy traffic',
                                                    ),
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleMedium,
                                                  ),
                                                ),
                                                if (!_apps)
                                                  TextButton(
                                                    onPressed: () => _navigate(
                                                      () => _apps = true,
                                                    ),
                                                    child: Text(
                                                      _t(context, '应用', 'Apps'),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          if (ledger == null ||
                                              (!ledger.appsEnabled &&
                                                  ledger.apps.isEmpty))
                                            section(_appOptIn(enabled))
                                          else ...[
                                            if (_apps)
                                              section(
                                                _appFilters(ledger, enabled),
                                              ),
                                            section(
                                              _notice(
                                                '${_t(context, '已识别 / 已观察应用流量', 'Identified / observed app bytes')}: ${known + unknown == 0 ? '—' : '${(known / (known + unknown) * 100).toStringAsFixed(1)}%'} · ${_t(context, '未知来源', 'Unknown')}: ${formatTrafficBytes(unknown)}',
                                              ),
                                            ),
                                            if (visible.isEmpty)
                                              section(
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    20,
                                                  ),
                                                  child: Text(
                                                    _t(
                                                      context,
                                                      '本期尚无可展示的应用记录',
                                                      'No app records for this period',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            SliverList.builder(
                                              itemCount: visible.length,
                                              itemBuilder: (context, i) =>
                                                  _appRow(visible[i], known),
                                            ),
                                            if (_apps)
                                              section(
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    IconButton(
                                                      tooltip: _t(
                                                        context,
                                                        '上一页',
                                                        'Previous page',
                                                      ),
                                                      onPressed: page == 0
                                                          ? null
                                                          : () => _navigate(
                                                              () => _page =
                                                                  page - 1,
                                                            ),
                                                      icon: const Icon(
                                                        Icons
                                                            .chevron_left_rounded,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${page + 1} / $pageCount · ${sorted.length}',
                                                    ),
                                                    IconButton(
                                                      tooltip: _t(
                                                        context,
                                                        '下一页',
                                                        'Next page',
                                                      ),
                                                      onPressed:
                                                          page + 1 >= pageCount
                                                          ? null
                                                          : () => _navigate(
                                                              () => _page =
                                                                  page + 1,
                                                            ),
                                                      icon: const Icon(
                                                        Icons
                                                            .chevron_right_rounded,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            else
                                              section(
                                                Align(
                                                  alignment:
                                                      AlignmentDirectional
                                                          .centerEnd,
                                                  child: TextButton.icon(
                                                    onPressed: () => _navigate(
                                                      () => _apps = true,
                                                    ),
                                                    icon: const Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
                                                    ),
                                                    label: Text(
                                                      _t(
                                                        context,
                                                        '查看全部应用',
                                                        'View all apps',
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                          if (!_apps) section(_reminderCard()),
                                        ],
                                        section(_coverage(ledger, report)),
                                        section(
                                          Wrap(
                                            alignment: WrapAlignment.end,
                                            spacing: 8,
                                            children: [
                                              TextButton.icon(
                                                onPressed: enabled
                                                    ? _resetSession
                                                    : null,
                                                icon: const Icon(
                                                  Icons.restart_alt_rounded,
                                                ),
                                                label: Text(
                                                  _t(
                                                    context,
                                                    '重置本次',
                                                    'Reset session',
                                                  ),
                                                ),
                                              ),
                                              OutlinedButton.icon(
                                                onPressed: _busy
                                                    ? null
                                                    : _refresh,
                                                icon: const Icon(
                                                  Icons.refresh_rounded,
                                                ),
                                                label: Text(
                                                  _t(context, '刷新', 'Refresh'),
                                                ),
                                              ),
                                            ],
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

  Widget _status(String text, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: .5),
      borderRadius: BorderRadius.circular(FluxoraRadius.chip),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14),
        const SizedBox(width: 5),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.labelSmall),
        ),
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
          tooltip: _t(context, '重试', 'Retry'),
          onPressed: _refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
    ],
  );
  Widget _summary(TrafficReport? report) => FluxoraCard(
    tint: _up,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(context, '传输总量', 'Total transfer'),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Text(
          report?.bytes == null
              ? '—'
              : formatTrafficBytes(report!.bytes!.total),
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 14),
        if (report?.bytes != null && report!.bytes!.total > 0)
          Semantics(
            label: _t(context, '上传与下载占比', 'Upload and download share'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 6,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (report.bytes!.up > 0)
                      Expanded(
                        flex: math.max(
                          1,
                          (report.bytes!.up / report.bytes!.total * 1000)
                              .round(),
                        ),
                        child: ColoredBox(color: _up),
                      ),
                    if (report.bytes!.down > 0)
                      Expanded(
                        flex: math.max(
                          1,
                          (report.bytes!.down / report.bytes!.total * 1000)
                              .round(),
                        ),
                        child: ColoredBox(color: _down),
                      ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, box) {
            final children = [
              _metric(
                _t(context, '上传', 'Upload'),
                report?.bytes?.up,
                Icons.north_rounded,
                _up,
              ),
              _metric(
                _t(context, '下载', 'Download'),
                report?.bytes?.down,
                Icons.south_rounded,
                _down,
              ),
            ];
            return box.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
                    230
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      children[0],
                      const SizedBox(height: 12),
                      children[1],
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: children[0]),
                      const SizedBox(width: 16),
                      Expanded(child: children[1]),
                    ],
                  );
          },
        ),
      ],
    ),
  );
  Widget _metric(String title, int? bytes, IconData icon, Color color) =>
      LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 180) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bytes == null ? '—' : formatTrafficBytes(bytes),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            );
          }
          return Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelMedium),
                    Text(
                      bytes == null ? '—' : formatTrafficBytes(bytes),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
  Widget _trend(TrafficReport? report) => FluxoraCard(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(context, '流量趋势', 'Traffic trend'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            FilterChip(
              shape: const StadiumBorder(),
              label: Text(_t(context, '↑ 上传', '↑ Upload')),
              selected: _upload,
              selectedColor: _up.withValues(alpha: .16),
              onSelected: (v) => setState(() => _upload = v),
            ),
            FilterChip(
              shape: const StadiumBorder(),
              label: Text(_t(context, '↓ 下载', '↓ Download')),
              selected: _download,
              selectedColor: _down.withValues(alpha: .16),
              onSelected: (v) => setState(() => _download = v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TrafficChart(
          points: report?.points ?? const [],
          upload: _upload,
          download: _download,
          upColor: _up,
          downColor: _down,
          emptyLabel: _t(
            context,
            '尚未记录此期间的趋势',
            'No trend recorded for this period',
          ),
        ),
        if (report?.points.isNotEmpty == true)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              _t(context, '查看原始字节明细', 'Exact byte details'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            children: [
              for (final p in report!.points)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.label,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.bytes == null
                              ? '—'
                              : '↑ ${p.bytes!.up} B\n↓ ${p.bytes!.down} B',
                          textAlign: TextAlign.end,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    ),
  );
  String _appName(TrafficApp app) => app.key == 'unknown'
      ? _t(context, '未知来源', 'Unknown source')
      : app.status == 'shared'
      ? '${_t(context, '共享', 'Shared')} ${app.name}'
      : app.name;
  String _identityDescription(TrafficApp app) => app.key == 'unknown'
      ? _t(
          context,
          '来源无法识别，未分摊给其他应用。',
          'Unidentified traffic is not assigned to other apps.',
        )
      : app.status == 'shared'
      ? _t(
          context,
          '共享 UID 合并记录，无法拆分到单个应用；当前安装状态未核实。',
          'Shared UID recorded as a group; individual apps and current installation are not verified.',
        )
      : _t(
          context,
          '来自 Core 的应用身份；当前安装状态未核实。',
          'App identity supplied by Core; current installation is not verified.',
        );

  Widget _appOptIn(bool enabled) => FluxoraCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.privacy_tip_outlined),
        const SizedBox(height: 12),
        Text(
          _t(
            context,
            '默认不记录应用。开启后仅在本机保存应用标识和字节汇总，不保存访问地址，不回填过去流量。需要内核已有的“查找进程”能力。',
            'Off by default. Stores app identities and byte totals locally, without destinations or backfilling. Requires Core’s existing Find process capability.',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: enabled ? () => _change('apps', enabled: true) : null,
          child: Text(_t(context, '开启按应用记录', 'Enable app recording')),
        ),
      ],
    ),
  );

  Widget _appFilters(TrafficLedger ledger, bool enabled) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${ledger.appsEnabled ? _t(context, '正在记录', 'Recording') : _t(context, '已暂停记录', 'Recording paused')} · ${_date(ledger.appsSince)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 12),
      TextFormField(
        initialValue: _search,
        key: const ValueKey('traffic-search'),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded),
          labelText: _t(context, '搜索应用名称或 ID', 'Search app name or ID'),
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
                    ? _t(context, '总量', 'Total')
                    : i == 1
                    ? _t(context, '上传', 'Upload')
                    : _t(context, '下载', 'Download'),
              ),
              selected: _sort == i,
              onSelected: (_) => setState(() {
                _sort = i;
                _page = 0;
              }),
            ),
          FilterChip(
            shape: const StadiumBorder(),
            label: Text(_t(context, '仅可识别', 'Identified only')),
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

  Widget _appRow(({TrafficApp app, TrafficReport report}) row, int known) {
    final bytes = row.report.bytes!;
    final share = row.app.key != 'unknown' && known > 0
        ? bytes.total / known
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('traffic-app-${row.app.key}'),
          onTap: () => _navigate(() {
            _apps = true;
            _appKey = row.app.key;
          }),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrafficAppIcon(
                  app: row.app,
                  processPath: _iconPaths[row.app.key],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _appName(row.app),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            formatTrafficBytes(bytes.total),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '↑ ${formatTrafficBytes(bytes.up)}',
                            style: TextStyle(color: _up),
                          ),
                          Text(
                            '↓ ${formatTrafficBytes(bytes.down)}',
                            style: TextStyle(color: _down),
                          ),
                          if (share != null)
                            Text(
                              '${(share * 100).toStringAsFixed(1)}%',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                      if (share != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: LinearProgressIndicator(
                            value: share.clamp(0, 1),
                            borderRadius: BorderRadius.circular(4),
                            minHeight: 3,
                            color: _down,
                            backgroundColor: _down.withValues(alpha: .10),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _resetSession() => _confirm(
    'resetSession',
    _t(context, '重置本次', 'Reset session'),
    _t(
      context,
      '仅从当前时刻重新显示本次计数，历史与代理连接保持不变。',
      'Starts a new session display baseline. History and your connection are kept.',
    ),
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
                  _t(context, '代理用量提醒', 'Proxy usage reminder'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            !_reminder.enabled
                ? _t(context, '已关闭 · 仅本设备', 'Off · this device only')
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
                _t(
                  context,
                  '统计不完整，暂停额度告警。',
                  'Incomplete records; quota alerts are suppressed.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (usage.firstRecorded != null)
              Text(
                '${_t(context, '可计算记录', 'Available records')}: ${_date(usage.firstRecorded!)} — ${_date(usage.lastRecorded!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (_reminderThreshold != null)
              Text(
                '${_t(context, '本周期已提醒', 'Notified this cycle')}: $_reminderThreshold%',
              ),
          ],
          if (_reminderError != null)
            Text(
              _t(
                context,
                '提醒设置读取或保存失败，可重试。',
                'Reminder settings could not be read or saved. Retry.',
              ),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }

  Widget _settingsContent(TrafficLedger? ledger, bool enabled) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _reminderCard(),
      if (_reminderError != null)
        TextButton.icon(
          onPressed: _resetReminder,
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(_t(context, '重置本地提醒', 'Reset local reminder')),
        ),
      const SizedBox(height: 20),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(_t(context, '按应用记录', 'Record app traffic')),
        subtitle: Text(
          _t(
            context,
            '关闭后停止记录，已有历史保留；不保存访问地址。',
            'Turning off stops recording and keeps history. Destinations are not stored.',
          ),
        ),
        value: ledger?.appsEnabled == true,
        onChanged: enabled ? (v) => _change('apps', enabled: v) : null,
      ),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.restart_alt_rounded),
        title: Text(_t(context, '重置本次', 'Reset session')),
        enabled: enabled,
        onTap: enabled ? _resetSession : null,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.history_rounded),
        title: Text(_t(context, '清空统计历史', 'Clear traffic history')),
        subtitle: Text(
          _t(context, '保留本次计数与应用记录', 'Keeps session counters and app records'),
        ),
        enabled: enabled,
        onTap: enabled
            ? () => _confirm(
                'clearGlobal',
                _t(context, '清空统计历史', 'Clear traffic history'),
                _t(
                  context,
                  '今日、周、月及累计历史将被清空。本次计数、应用记录和代理连接保持不变。',
                  'Clears day, week, month and all-time history. Session counters, app records and the connection stay unchanged.',
                ),
              )
            : null,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.delete_outline_rounded),
        title: Text(_t(context, '清除应用记录', 'Clear app records')),
        subtitle: Text(_t(context, '保留总量历史', 'Keeps global history')),
        enabled: enabled,
        onTap: enabled
            ? () => _confirm(
                'clearApps',
                _t(context, '清除应用记录', 'Clear app records'),
                _t(
                  context,
                  '仅清除本地应用归属历史，总量历史保留。',
                  'Only app attribution is cleared. Global history is kept.',
                ),
              )
            : null,
      ),
      if (Theme.of(context).platform == TargetPlatform.android) ...[
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.data_usage_rounded),
          title: Text(
            _t(
              context,
              '设备网络用量（系统统计）',
              'Device network usage (system statistics)',
            ),
          ),
          subtitle: Text(
            _t(
              context,
              '未启用 · 设备能力尚未验证',
              'Off · device capability not verified',
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _navigate(() => _systemSource = true),
        ),
      ],
      if (!enabled)
        _notice(
          _t(
            context,
            '离线仅查看历史；记录管理需要已有 Core 连接。本页不会启动服务。',
            'History is read-only offline. Record management needs an existing Core connection. This page never starts the service.',
          ),
        ),
    ],
  );

  Widget _systemInformation() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.phonelink_lock_rounded, size: 40),
      const SizedBox(height: 16),
      Text(
        _t(context, '设备能力尚未验证', 'Device capability not verified'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      Text(
        _t(
          context,
          '当前版本未启用 Android 设备网络统计，也不会读取系统应用用量或申请使用情况访问权限。Fluxora 代理流量继续正常记录。',
          'Android device statistics are not enabled in this version. No system app usage is read and Usage Access is not requested. Fluxora proxy statistics remain available.',
        ),
      ),
      const SizedBox(height: 20),
      Text(
        _t(
          context,
          '可用实现需要 Android 6.0（API 23）及以上的 NetworkStatsManager 和用户主动授予的使用情况访问权限。Wi-Fi 与移动网络须独立核验，双卡、工作资料、共享 UID 与 VPN 归属受系统和厂商限制。系统统计不能视作运营商精确账单。',
          'A supported implementation needs Android 6.0 (API 23) or later, NetworkStatsManager and user-granted Usage Access. Wi-Fi and mobile data require separate validation. Dual SIM, work profiles, shared UIDs and VPN attribution depend on Android and the device vendor. These are not precise carrier billing records.',
        ),
      ),
      const SizedBox(height: 20),
      SelectableText(
        'developer.android.com/reference/android/app/usage/NetworkStatsManager',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  Widget _coverage(
    TrafficLedger? ledger,
    TrafficReport? report,
  ) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    leading: const Icon(Icons.shield_outlined),
    title: Text(_t(context, '统计范围与准确性', 'Coverage & accuracy')),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          _t(
            context,
            '统计 Core X 可观察的连接字节，包含经 Core 的 DIRECT，不等于全设备用网、运营商计费或订阅余量。仅保存在本机，不进入配置备份。\n\n应用归属依赖已有进程信息；共享 UID 仅按共享组记录，权限不足及身份不明进入未知来源。未经过 Core 的应用不会用 0 B 代替。未知来源仅来自实测连接，不用全局差额补齐。\n\n按采集时的当地日期归档。跨日、时区变化和时钟回拨无法精确分时的字节只保留在累计中；历史暂停、崩溃后未落盘及采样缺口显示部分记录。保留 13 个月日桶、45 天小时桶，累计总额保留。',
            'Counts connections observed by Core X, including DIRECT through Core, not all device traffic, carrier billing or subscription quotas. Stored locally and excluded from configuration backups.\n\nApp attribution depends on existing process metadata. Shared UIDs are recorded as a shared group; missing permissions and uncertain identities remain unknown. Bypassed apps are not shown as 0 B. Unknown bytes come from observed connections, never a global residual.\n\nArchived using the local date at capture time. Ambiguous midnight, timezone and clock changes remain in all-time totals only. Gaps, pauses and unflushed crash intervals are partial. Daily buckets last 13 months, hourly buckets 45 days; all-time totals are preserved.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      const SizedBox(height: 12),
      if (ledger != null)
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${_t(context, '未归属日期（累计）', 'Unassigned date (all time)')}: ${formatTrafficBytes(report?.unassigned.total ?? ledger.history.unassigned.total)}\n${_t(context, '最后记录', 'Last observation')}: ${_date(ledger.updated)} ${DateFormat.Hms().format(ledger.updated.toLocal())}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
    ],
  );
}
