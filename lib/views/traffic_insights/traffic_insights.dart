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
import 'package:fluxora/widgets/tab.dart';
import 'package:intl/intl.dart';
import 'traffic_chart.dart';
import 'traffic_live_panel.dart';
import 'traffic_composition.dart';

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
  bool _knownOnly = false, _settings = false;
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
      if (_foreground &&
          !_busy &&
          (_snapshot?.ledger?.enabled != false ||
              _snapshot?.online != true ||
              _failure != null) &&
          TickerMode.valuesOf(context).enabled) {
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
    // Per-app counters are session bytes, not independently sampled rates.
    TrafficPeriod.session =>
      _nested ? _t(context, '本次', 'Session') : _t(context, '实时', 'Live'),
    TrafficPeriod.today => _t(context, '日', 'Day'),
    TrafficPeriod.week => _t(context, '周', 'Week'),
    TrafficPeriod.month => _t(context, '月', 'Month'),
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
    final app = ledger?.apps.where((a) => a.key == _appKey).firstOrNull;
    final report = ledger?.report(_range, app: app);
    final canChange = _snapshot?.online == true && !_busy;
    final rows = _rows(ledger);
    final sorted = rows
        .where(
          (r) =>
              (!_knownOnly || r.app.key != 'unknown') &&
              '${_appName(r.app)} ${r.app.key}'.toLowerCase().contains(
                _search.toLowerCase(),
              ),
        )
        .toList();
    int rank(TrafficBytes b) => switch (_sort) {
      1 => b.up,
      2 => b.down,
      _ => b.total,
    };
    sorted.sort((a, b) {
      final value = rank(b.report.bytes!).compareTo(rank(a.report.bytes!));
      return value == 0 ? a.app.key.compareTo(b.app.key) : value;
    });
    final pageCount = math.max(1, (sorted.length / 20).ceil());
    final page = _page.clamp(0, pageCount - 1);
    final observed = rows.fold(0, (sum, r) => sum + r.report.bytes!.total);
    final visible = _apps
        ? sorted.skip(page * 20).take(20).toList()
        : (rows.toList()..sort(
                (a, b) =>
                    b.report.bytes!.total.compareTo(a.report.bytes!.total),
              ))
              .take(5)
              .toList();
    final title = _settings
        ? _t(context, '流量设置', 'Traffic settings')
        : app != null
        ? _appName(app)
        : _apps
        ? _t(context, '应用流量', 'App usage')
        : _t(context, '流量统计', 'Traffic statistics');
    Widget section(Widget child) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
    );
    final ranking = _rankingCard(ledger, visible, observed, canChange);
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
                    child: Row(
                      children: [
                        if (_nested)
                          IconButton(
                            tooltip: app != null
                                ? _t(context, '返回排行榜', 'Back to ranking')
                                : _t(context, '返回', 'Back'),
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
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton(
                          tooltip: _t(context, '刷新', 'Refresh'),
                          onPressed: _busy ? null : _refresh,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        if (!_settings)
                          IconButton(
                            tooltip: _t(context, '统计选项', 'Statistics options'),
                            onPressed: () => _navigate(() => _settings = true),
                            icon: const Icon(Icons.more_horiz_rounded),
                          ),
                        if (!_nested)
                          IconButton(
                            tooltip: _t(context, '关闭', 'Close'),
                            onPressed: _back,
                            icon: const Icon(Icons.close_rounded),
                          ),
                      ],
                    ),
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
                                  section(_coverage(ledger, report)),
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
                                            ? _t(
                                                context,
                                                '保存失败，请重试。',
                                                'Could not save. Please retry.',
                                              )
                                            : _t(
                                                context,
                                                '统计暂时不可用，显示已有记录。',
                                                'Statistics unavailable. Showing saved records.',
                                              ),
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
                                    section(_trend(report)),
                                    section(
                                      ExpansionTile(
                                        leading: TrafficAppIcon(
                                          app: app,
                                          processPath: _iconPaths[app.key],
                                        ),
                                        title: Text(
                                          _t(
                                            context,
                                            '应用信息',
                                            'App information',
                                          ),
                                        ),
                                        children: [
                                          ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            title: SelectableText(
                                              _appName(app),
                                            ),
                                            subtitle: Text(
                                              '${_t(context, '开始记录于', 'Recording since')} ${_date(app.since)}\n${_identityDescription(app)}',
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: canChange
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
                                                    key: app.key,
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
                                        ],
                                      ),
                                    ),
                                  ] else if (_apps) ...[
                                    if (ledger != null &&
                                        (ledger.appsEnabled ||
                                            ledger.apps.isNotEmpty))
                                      section(_appFilters(ledger)),
                                    section(ranking),
                                    if (visible.isNotEmpty)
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
                                              tooltip: _t(
                                                context,
                                                '下一页',
                                                'Next page',
                                              ),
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

  Widget _periodControl() => LayoutBuilder(
    builder: (context, box) {
      final scheme = Theme.of(context).colorScheme;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final chinese = Localizations.localeOf(context).languageCode == 'zh';
      final width = math.max(box.maxWidth, (chinese ? 260 : 400) * scale);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: CommonTabBar<TrafficPeriod>(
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
            tooltip: _t(context, '上一期', 'Previous period'),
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
              _t(context, '离线历史', 'Offline history'),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        if (partial)
          Tooltip(
            message: _t(
              context,
              '部分记录，仅统计已观察到的流量',
              'Partial records: observed traffic only',
            ),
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
            tooltip: _t(context, '下一期', 'Next period'),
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
        Row(
          children: [
            const Icon(Icons.apps_rounded, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _range.period == TrafficPeriod.session
                    ? _t(context, '本次应用用量', 'Session app usage')
                    : _t(context, '应用流量排行', 'App ranking'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            if (!_apps)
              TextButton(
                onPressed: () => _navigate(() => _apps = true),
                child: Text(_t(context, '全部', 'All apps')),
              ),
          ],
        ),
        if (ledger == null || (!ledger.appsEnabled && ledger.apps.isEmpty))
          _appOptIn(canChange && ledger?.enabled == true)
        else if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _t(context, '暂无应用记录', 'No app records'),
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
          tooltip: _t(context, '重试', 'Retry'),
          onPressed: _refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
    ],
  );
  Widget _summary(TrafficReport? report) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final values = [
        (
          _t(context, '上传', 'Upload'),
          report?.bytes?.up,
          Icons.north_rounded,
          _up,
        ),
        (
          _t(context, '下载', 'Download'),
          report?.bytes?.down,
          Icons.south_rounded,
          _down,
        ),
        (
          _t(context, '总量', 'Total'),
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
                      ? _t(context, '尚未记录', 'Not recorded')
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
                  ? _t(context, '流量趋势', 'Traffic trend')
                  : switch (_range.period) {
                      TrafficPeriod.today => _t(
                        context,
                        '时段分布',
                        'Hourly usage',
                      ),
                      TrafficPeriod.week => _t(context, '每日用量', 'Daily usage'),
                      TrafficPeriod.month => _t(
                        context,
                        '月内趋势',
                        'Days this month',
                      ),
                      TrafficPeriod.all => _t(
                        context,
                        '月度趋势',
                        'Monthly history',
                      ),
                      _ => _t(context, '流量趋势', 'Traffic trend'),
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
          emptyLabel: _t(context, '暂无趋势记录', 'No trend recorded'),
        ),
        if (!_nested && report != null) _periodHighlights(report),
      ],
    ),
  );

  Widget _directionControls() => Wrap(
    spacing: 2,
    children: [
      _legend(
        _t(context, '上传', 'Upload'),
        _up,
        _upload,
        (v) => setState(() => _upload = v),
      ),
      _legend(
        _t(context, '下载', 'Download'),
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
        ? _t(context, '高峰时段', 'Peak hour')
        : _range.period == TrafficPeriod.all
        ? _t(context, '最高月份', 'Peak month')
        : _t(context, '最高用量日', 'Peak day');
    final averageLabel = _range.period == TrafficPeriod.today
        ? _t(context, '已记录时段均量', 'Per recorded hour')
        : _range.period == TrafficPeriod.all
        ? _t(context, '已记录月均', 'Per recorded month')
        : _t(context, '已记录日均', 'Per recorded day');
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

  Widget _appOptIn(bool enabled) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(context, '开启后查看各应用用量', 'Enable to see usage by app'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        FilledButton.tonal(
          onPressed: enabled ? () => _change('apps', enabled: true) : null,
          child: Text(_t(context, '开启按应用记录', 'Enable app recording')),
        ),
      ],
    ),
  );
  Widget _appFilters(TrafficLedger ledger) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${ledger.enabled && ledger.appsEnabled ? _t(context, '正在记录', 'Recording') : _t(context, '已暂停记录', 'Recording paused')} · ${_date(ledger.appsSince)}',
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
                      label: _t(
                        context,
                        '占已观察应用流量',
                        'Share of observed app traffic',
                      ),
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

  Widget _recordingSwitch(TrafficLedger? ledger, bool canChange) => FluxoraCard(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: SwitchListTile.adaptive(
      key: const ValueKey('traffic-recording-switch'),
      title: Text(_t(context, '启用流量统计', 'Enable traffic statistics')),
      subtitle: Text(
        ledger?.enabled == true
            ? _t(
                context,
                '仅保存在本机，关闭后保留历史',
                'Saved locally. History is kept when off.',
              )
            : _t(context, '已关闭 · 实时网速不受影响', 'Off · live speed is unaffected'),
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
              ? _t(
                  context,
                  '设置未保存，请重试。',
                  'Settings could not be saved. Please retry.',
                )
              : _t(
                  context,
                  '统计暂时不可用或仅恢复了部分记录，请重试。',
                  'Statistics are unavailable or only partly recovered. Please retry.',
                ),
          retry: true,
        ),
      const SizedBox(height: 16),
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
            '不记录访问地址，关闭后保留历史',
            'No destinations saved. History is kept when off.',
          ),
        ),
        value: ledger?.appsEnabled == true,
        onChanged: enabled && ledger?.enabled == true
            ? (v) => _change('apps', enabled: v)
            : null,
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
      if (_snapshot?.online != true)
        _notice(
          _t(
            context,
            '离线仅查看历史，连接服务后可修改设置。',
            'History is read-only offline. Connect the service to change settings.',
          ),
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
            '仅统计经过 Fluxora 的流量（含直连），不代表设备总用量、运营商账单或订阅余额。\n\n应用占比以已观察到的应用流量为基准。无法识别的归入“未知来源”，共享身份合并记录。采集暂停、异常退出或日期变化可能造成缺口，显示为部分记录。\n\n记录仅存于本机，不保存访问地址，不随配置备份。按当地日期归档，保留 13 个月每日记录、45 天小时记录；累计总量保留。',
            'Counts traffic through Fluxora, including direct connections. This is not device-wide usage, carrier billing or subscription balance.\n\nApp shares use observed app traffic. Unidentified traffic stays unknown; shared identities are grouped. Pauses, unexpected exits and date changes can leave partial records.\n\nStored locally without destinations and excluded from configuration backups. Local daily records are kept for 13 months, hourly records for 45 days, and all-time totals are retained.',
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
      if (ledger != null && ledger.apps.isNotEmpty)
        Builder(
          builder: (context) {
            final rows = _rows(ledger);
            final observed = rows.fold(
              0,
              (sum, r) => sum + r.report.bytes!.total,
            );
            final known = rows
                .where((r) => r.app.key != 'unknown')
                .fold(0, (sum, r) => sum + r.report.bytes!.total);
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${_t(context, '本期应用识别率', 'App attribution this period')}: ${observed == 0 ? '—' : '${(known / observed * 100).toStringAsFixed(1)}%'}',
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
    title: Text(_t(context, '原始字节明细', 'Exact byte details')),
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
