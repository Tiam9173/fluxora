import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:intl/intl.dart';
import 'traffic_chart.dart';

String _t(BuildContext c, String zh, String en) =>
    Localizations.localeOf(c).languageCode == 'zh' ? zh : en;

class TrafficInsightsView extends StatefulWidget {
  final TrafficRepository? repository;
  const TrafficInsightsView({super.key, this.repository});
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
  TrafficRange _range = TrafficRange(TrafficPeriod.session, DateTime.now());
  String _search = '';
  int _sort = 0, _limit = 20;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_read());
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_foreground && !_busy) unawaited(_read());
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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _read() async {
    if (_reading || _busy) return;
    _reading = true;
    _readDone = Completer<void>();
    try {
      final result = await _repository.read();
      if (mounted) {
        setState(() {
          _snapshot = result;
          _failure = result.error;
          if (_followCurrent) {
            _range = TrafficRange(_range.period, DateTime.now());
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
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failure = 'write_failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    final report = ledger?.report(_range, app: app),
        enabled = _snapshot?.online == true && !_busy;
    final appReports = ledger == null || !_apps || app != null
        ? null
        : ledger.apps.map((a) => ledger.report(_range, app: a)).toList();
    final hasRecords = appReports == null
        ? report?.bytes != null
        : appReports.any((r) => r.bytes != null);
    final partial = appReports == null
        ? report?.partial == true
        : ledger?.appsPartial == true || appReports.any((r) => r.partial);
    final previous = ledger?.adjacent(_range, -1, includeApps: _apps);
    final next = ledger?.adjacent(_range, 1, includeApps: _apps);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  if (MediaQuery.textScalerOf(context).scale(1) < 1.5) ...[
                    Icon(Icons.data_usage_rounded, color: _up),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      _t(context, '流量统计', 'Traffic insights'),
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    enabled: enabled,
                    tooltip: _t(context, '统计选项', 'Statistics options'),
                    onSelected: (value) {
                      if (value == 'apps') {
                        unawaited(
                          _change(
                            'apps',
                            enabled: !(ledger?.appsEnabled ?? false),
                          ),
                        );
                      }
                      if (value == 'clearApps') {
                        unawaited(
                          _confirm(
                            'clearApps',
                            _t(context, '清除应用记录', 'Clear app records'),
                            _t(
                              context,
                              '仅清除本地应用归属历史，总量历史保留。',
                              'Only app attribution is cleared. Global history is kept.',
                            ),
                          ),
                        );
                      }
                      if (value == 'clearGlobal') {
                        unawaited(
                          _confirm(
                            'clearGlobal',
                            _t(context, '清空统计历史', 'Clear traffic history'),
                            _t(
                              context,
                              '今日、周、月及累计历史将被清空。本次计数、应用记录和代理连接保持不变。',
                              'Clears day, week, month and all-time history. Session counters, app records and the connection stay unchanged.',
                            ),
                          ),
                        );
                      }
                    },
                    itemBuilder: (c) => [
                      PopupMenuItem(
                        value: 'apps',
                        child: Text(
                          ledger?.appsEnabled == true
                              ? _t(c, '暂停按应用记录', 'Pause app recording')
                              : _t(c, '开启按应用记录', 'Enable app recording'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'clearApps',
                        child: Text(_t(c, '清除应用记录', 'Clear app records')),
                      ),
                      PopupMenuItem(
                        value: 'clearGlobal',
                        child: Text(_t(c, '清空统计历史', 'Clear traffic history')),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: _t(context, '关闭', 'Close'),
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final period in TrafficPeriod.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              key: ValueKey('period-${period.name}'),
                              label: Text(_period(period)),
                              selected: _range.period == period,
                              onSelected: (_) => setState(() {
                                _range = TrafficRange(period, DateTime.now());
                                _followCurrent = true;
                                _limit = 20;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _rangeLabel(ledger, app),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      if (_range.period == TrafficPeriod.week ||
                          _range.period == TrafficPeriod.month) ...[
                        IconButton(
                          tooltip: _t(context, '上一期', 'Previous period'),
                          onPressed: previous == null
                              ? null
                              : () => setState(() {
                                  _range = previous;
                                  _followCurrent = false;
                                }),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        IconButton(
                          tooltip: _t(context, '下一期', 'Next period'),
                          onPressed: next == null
                              ? null
                              : () => setState(() {
                                  _range = next;
                                  _followCurrent =
                                      next.start ==
                                      TrafficRange(
                                        _range.period,
                                        DateTime.now(),
                                      ).start;
                                }),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _status(
                        !hasRecords
                            ? _t(context, '尚未记录', 'No records yet')
                            : partial
                            ? _t(context, '部分记录', 'Partial records')
                            : _t(context, '已记录区间', 'Observed interval'),
                        Icons.history_rounded,
                      ),
                      if (_snapshot != null && !_snapshot!.online)
                        _status(
                          _t(context, '离线历史', 'Offline history'),
                          Icons.cloud_off_rounded,
                        ),
                    ],
                  ),
                  if (_failure != null || ledger?.warning != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _notice(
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
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(_t(context, '总览', 'Overview')),
                        selected: !_apps,
                        onSelected: (_) => setState(() {
                          _apps = false;
                          _appKey = null;
                        }),
                      ),
                      ChoiceChip(
                        label: Text(_t(context, '应用', 'Apps')),
                        selected: _apps,
                        onSelected: (_) => setState(() => _apps = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_snapshot == null && _failure == null)
                    const Center(child: CircularProgressIndicator())
                  else if (!_apps || app != null) ...[
                    if (app != null)
                      Row(
                        children: [
                          IconButton(
                            tooltip: _t(context, '返回排行榜', 'Back to ranking'),
                            onPressed: () => setState(() => _appKey = null),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          Expanded(
                            child: Text(
                              _appName(app),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    LayoutBuilder(
                      builder: (context, box) {
                        if (box.maxWidth /
                                MediaQuery.textScalerOf(context).scale(1) >=
                            760) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 4, child: _summary(report)),
                              const SizedBox(width: 16),
                              Expanded(flex: 6, child: _trend(report)),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            _summary(report),
                            const SizedBox(height: 16),
                            _trend(report),
                          ],
                        );
                      },
                    ),
                    if (app != null) ...[
                      const SizedBox(height: 12),
                      _notice(
                        '${_t(context, '仅包含可识别的代理连接；未核实当前安装状态。记录开始于', 'Identifiable proxy connections only; current installation status is not verified. Recorded since')} ${_date(app.since)}',
                      ),
                      TextButton.icon(
                        onPressed: enabled
                            ? () => _confirm(
                                'clearApps',
                                _t(context, '清除此应用记录', 'Clear this app'),
                                _t(
                                  context,
                                  '清除此应用的所有周期历史，总量统计保持不变。',
                                  'Clears every period for this app; global statistics are preserved.',
                                ),
                                key: app!.key,
                              )
                            : null,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(
                          _t(context, '清除此应用记录', 'Clear this app history'),
                        ),
                      ),
                    ],
                  ] else
                    ..._appList(ledger, enabled),
                  const SizedBox(height: 16),
                  _coverage(ledger, report),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: enabled
                            ? () => _confirm(
                                'resetSession',
                                _t(context, '重置本次', 'Reset session'),
                                _t(
                                  context,
                                  '仅从当前时刻重新显示本次计数，历史与代理连接保持不变。',
                                  'Starts a new display baseline. History and your connection are kept.',
                                ),
                              )
                            : null,
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: Text(_t(context, '重置本次', 'Reset session')),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _read,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(_t(context, '刷新', 'Refresh')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
          onPressed: _read,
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
                    300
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
  Widget _metric(String title, int? bytes, IconData icon, Color color) => Row(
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
              label: Text(_t(context, '↑ 上传 · 实心', '↑ Upload · solid')),
              selected: _upload,
              selectedColor: _up.withValues(alpha: .16),
              onSelected: (v) => setState(() => _upload = v),
            ),
            FilterChip(
              label: Text(_t(context, '↓ 下载 · 描边', '↓ Download · outlined')),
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
  List<Widget> _appList(TrafficLedger? ledger, bool enabled) {
    if (ledger == null || (!ledger.appsEnabled && ledger.apps.isEmpty)) {
      return [
        FluxoraCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.privacy_tip_outlined, color: _down),
              const SizedBox(height: 12),
              Text(
                _t(context, '各应用代理流量', 'Per-app proxy traffic'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                _t(
                  context,
                  '默认不记录应用。开启后仅在本机保存应用标识和字节汇总，不保存访问地址，也不回填过去流量。应用识别依赖内核现有的“查找进程”设置；关闭时来源显示未知。',
                  'App recording is off by default. Enabling it stores app identities and byte totals locally, without destinations or backfilling. Attribution requires the existing Find process setting; when disabled, sources remain unknown.',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: enabled
                    ? () => _change('apps', enabled: true)
                    : null,
                child: Text(_t(context, '开启按应用记录', 'Enable app recording')),
              ),
            ],
          ),
        ),
      ];
    }
    final ranked = ledger.apps
        .map((app) => (app: app, report: ledger.report(_range, app: app)))
        .where((v) => v.report.bytes != null)
        .toList();
    final known = ranked
            .where((v) => v.app.key != 'unknown')
            .fold<int>(0, (sum, v) => sum + v.report.bytes!.total),
        unknown = ranked
            .where((v) => v.app.key == 'unknown')
            .fold<int>(0, (sum, v) => sum + v.report.bytes!.total);
    ranked.sort((a, b) {
      int value(TrafficBytes b) => _sort == 1
          ? b.up
          : _sort == 2
          ? b.down
          : b.total;
      return value(b.report.bytes!).compareTo(value(a.report.bytes!));
    });
    final filtered = ranked
        .where(
          (v) => '${v.app.name} ${v.app.key}'.toLowerCase().contains(
            _search.toLowerCase(),
          ),
        )
        .toList();
    return [
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(_t(context, '按应用记录', 'Record app traffic')),
        subtitle: Text(
          '${_t(context, '开始记录于', 'Recording since')} ${_date(ledger.appsSince)}',
        ),
        value: ledger.appsEnabled,
        onChanged: enabled ? (v) => _change('apps', enabled: v) : null,
      ),
      Text(
        _t(
          context,
          '比例分母：本期已归属流量。应用与总量采样窗口不同，不直接对账。未开启内核“查找进程”或系统无法识别时记为未知。',
          'Shares use attributed traffic in this period. App and global windows are not directly comparable. If Find process is off or identity is unavailable, sources remain unknown.',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 10),
      _notice(
        '${_t(context, '已识别 / 已观察应用流量', 'Identified / observed app bytes')}: ${known + unknown == 0 ? '—' : '${(known / (known + unknown) * 100).toStringAsFixed(1)}%'} · ${_t(context, '未知来源', 'Unknown')}: ${formatTrafficBytes(unknown)}',
      ),
      const SizedBox(height: 12),
      TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded),
          hintText: _t(context, '搜索应用名称或 ID', 'Search app name or ID'),
        ),
        onChanged: (v) => setState(() {
          _search = v;
          _limit = 20;
        }),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        children: [
          for (var i = 0; i < 3; i++)
            ChoiceChip(
              label: Text(
                i == 0
                    ? _t(context, '总量', 'Total')
                    : i == 1
                    ? _t(context, '上传', 'Upload')
                    : _t(context, '下载', 'Download'),
              ),
              selected: _sort == i,
              onSelected: (_) => setState(() => _sort = i),
            ),
        ],
      ),
      const SizedBox(height: 12),
      if (filtered.isEmpty)
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            _t(context, '本期尚无可展示的应用记录', 'No app records for this period'),
          ),
        ),
      for (final row in filtered.take(_limit))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FluxoraCard(
            onTap: () => setState(() => _appKey = row.app.key),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      row.app.key == 'unknown'
                          ? Icons.help_outline_rounded
                          : Icons.apps_rounded,
                      color: _down,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _appName(row.app),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text(formatTrafficBytes(row.report.bytes!.total)),
                    Text(
                      '↑ ${formatTrafficBytes(row.report.bytes!.up)}',
                      style: TextStyle(color: _up),
                    ),
                    Text(
                      '↓ ${formatTrafficBytes(row.report.bytes!.down)}',
                      style: TextStyle(color: _down),
                    ),
                    if (row.app.key != 'unknown' && known > 0)
                      Text(
                        '${(row.report.bytes!.total / known * 100).toStringAsFixed(1)}%',
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: row.app.key == 'unknown' || known == 0
                        ? 0
                        : row.report.bytes!.total / known,
                    minHeight: 4,
                    color: _down,
                    backgroundColor: _down.withValues(alpha: .08),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (filtered.length > _limit)
        TextButton(
          onPressed: () => setState(() => _limit += 20),
          child: Text(_t(context, '显示更多', 'Show more')),
        ),
    ];
  }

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
