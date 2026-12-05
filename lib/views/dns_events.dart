import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DnsEventsView extends StatefulWidget {
  const DnsEventsView({super.key, required this.service});
  final DnsQueryService service;

  @override
  State<DnsEventsView> createState() => _DnsEventsViewState();
}

class _DnsEventsViewState extends State<DnsEventsView>
    with WidgetsBindingObserver {
  Timer? _timer;
  CancelToken? _token;
  var _generation = 0;
  bool? _enabled;
  var _routeCurrent = false;
  var _foreground = true;
  var _busy = false;
  var _following = true;
  var _newestFirst = true;
  var _filter = 0;
  var _typeFilter = -1;
  var _sourceFilter = 'all';
  var _search = '';
  List<DnsQueryEvent> _events = const [];
  DnsQueryFailure? _failure;

  String tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didUpdateWidget(covariant DnsEventsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      _suspendRefresh();
      _enabled = null;
      _events = const [];
      _refreshWhenVisible();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) != false;
    if (_routeCurrent == current) return;
    _routeCurrent = current;
    if (current) {
      _refreshWhenVisible();
    } else {
      _suspendRefresh();
    }
  }

  bool get _visible => _routeCurrent && _foreground;

  void _refreshWhenVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _visible && _following) _refresh();
    });
  }

  void _suspendRefresh() {
    _timer?.cancel();
    _timer = null;
    _generation++;
    _token?.cancel();
    _token = null;
    _busy = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      if (_visible && _following) _refresh();
    } else {
      setState(_suspendRefresh);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _suspendRefresh();
    super.dispose();
  }

  Future<void> _refresh({bool clear = false, bool? enabled}) async {
    if (_busy || !_visible) return;
    _timer?.cancel();
    final generation = ++_generation;
    final token = _token = CancelToken();
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final snapshot = await widget.service.history(
        enabled: enabled,
        clear: clear,
        cancelToken: token,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _events = snapshot.events;
        _enabled = snapshot.enabled;
      });
    } on DnsQueryException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _enabled = null;
        _failure = error.failure;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _enabled = null;
        _failure = DnsQueryFailure.network;
      });
    } finally {
      if (mounted && generation == _generation) {
        setState(() {
          _busy = false;
          _token = null;
        });
        final retryable = switch (_failure) {
          DnsQueryFailure.timeout ||
          DnsQueryFailure.network ||
          DnsQueryFailure.coreNotReady => true,
          _ => false,
        };
        if (_visible && _following && (_enabled == true || retryable)) {
          // A failed snapshot does not mean recording stopped. Retry reads at
          // a slower cadence without issuing another start/stop command.
          _timer = Timer(Duration(seconds: retryable ? 5 : 2), _refresh);
        }
      }
    }
  }

  String get _errorText => switch (_failure) {
    DnsQueryFailure.unsupported => tr(
      '当前内核不支持查询记录，请更新到配套版本。',
      'Update the core to a version that supports DNS history.',
    ),
    DnsQueryFailure.coreNotReady => tr(
      '请先启动服务，再开始记录。',
      'Start the service before recording.',
    ),
    DnsQueryFailure.unauthorized || DnsQueryFailure.forbidden => tr(
      '本地控制器鉴权失败，请重新连接服务后重试。',
      'Controller authentication failed. Reconnect the service and retry.',
    ),
    DnsQueryFailure.timeout => tr(
      '读取超时，记录状态暂不可用，请重试。',
      'The request timed out. Recording status is unavailable; retry.',
    ),
    _ => tr(
      '无法读取内核记录，状态暂不可用。请检查服务后重试。',
      'Could not read core history. Check the service and retry.',
    ),
  };

  String _source(DnsQueryEvent event) => switch (event.mode) {
    'fakeip' => 'Fake-IP',
    'host' => 'Hosts',
    _ when event.cacheHit == true => tr('缓存', 'Cache'),
    'raw' => tr('解析器', 'Resolver'),
    _ => tr('未知来源', 'Unknown source'),
  };

  String _modeLabel(String mode) => switch (mode) {
    'raw' => tr('解析器', 'Resolver'),
    'fakeip' => 'Fake-IP',
    'host' => 'Hosts',
    _ => tr('未知来源', 'Unknown source'),
  };

  String _statusLabel(DnsQueryEvent event) => switch (event.failure) {
    'timeout' => tr('超时', 'Timed out'),
    'cancelled' => tr('已取消', 'Cancelled'),
    'resolver_error' => tr('解析失败', 'Failed'),
    _ => switch (event.rcode) {
      0 => event.answers == 0 ? tr('无记录', 'No records') : tr('已解析', 'Resolved'),
      3 => tr('域名不存在', 'Name not found'),
      5 => tr('拒绝查询', 'Refused'),
      _ => event.status,
    },
  };

  void _toggleFollowing() {
    setState(() {
      _following = !_following;
      if (!_following) _suspendRefresh();
    });
    if (_following) _refresh();
  }

  String _timeLabel(DnsQueryEvent event) {
    final time = event.time.toLocal();
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }

  Widget _columns(List<Widget> cells) => Row(
    children: [
      for (var index = 0; index < cells.length; index++)
        Expanded(
          flex: index == 0
              ? 4
              : index == 1
              ? 1
              : 2,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: cells[index],
          ),
        ),
    ],
  );

  Widget _tableRow(DnsQueryEvent event) => FluxoraCard(
    key: ValueKey('dns-event-table-${event.id}'),
    onTap: () => _details(event),
    padding: const EdgeInsets.all(12),
    child: _columns([
      Tooltip(
        message: event.name,
        child: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      Text(dnsRecordTypeLabel(event.type)),
      Text(_source(event), maxLines: 1, overflow: TextOverflow.ellipsis),
      Text(
        _statusLabel(event),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: event.failed ? context.colorScheme.error : null,
        ),
      ),
      Text('${event.durationMs.toStringAsFixed(1)} ms'),
      Text(_timeLabel(event)),
    ]),
  );

  Future<void> _details(DnsQueryEvent event) => showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final details =
          '${event.name}\n${dnsRecordTypeLabel(event.type)} · ${event.status}\n'
          '${_source(event)} · ${event.durationMs.toStringAsFixed(1)} ms\n'
          '${event.time.toLocal()}\n${event.addresses.join('\n')}';
      return CommonDialog(
        title: tr('查询详情', 'Query details'),
        maxWidth: 420,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.copy_outlined),
            label: Text(appLocalizations.copy),
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(text: details));
                if (dialogContext.mounted) {
                  dialogContext.showNotifier(appLocalizations.copySuccess);
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  dialogContext.showNotifier(
                    tr('无法复制，请重试', 'Could not copy. Try again.'),
                  );
                }
              }
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(appLocalizations.close),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SelectableText(event.name, style: context.textTheme.titleMedium),
            Text('${dnsRecordTypeLabel(event.type)} · ${event.status}'),
            Text(
              '${_source(event)} · ${event.durationMs.toStringAsFixed(1)} ms',
            ),
            Text(event.time.toLocal().toString()),
            Text(tr('答案 ${event.answers}', '${event.answers} answers')),
            Text(tr('上游 DNS：未提供', 'Upstream DNS: not provided')),
            Text(tr('发起来源：未提供', 'Initiator: not provided')),
            Text(
              '${tr('缓存', 'Cache')}: ${switch (event.cacheHit) {
                true => tr('命中', 'Hit'),
                false => tr('未命中', 'Miss'),
                null => tr('未提供', 'Not provided'),
              }}',
            ),
            if (event.addresses.isNotEmpty)
              SelectableText(event.addresses.join('\n')),
            if (event.failure != null)
              Text(switch (event.failure) {
                'timeout' => tr('解析超时', 'Resolution timed out'),
                'cancelled' => tr('请求已取消', 'Request cancelled'),
                _ => tr('解析失败', 'Resolution failed'),
              }),
          ],
        ),
      );
    },
  );

  Widget _event(DnsQueryEvent event) {
    final color = event.failed
        ? context.colorScheme.error
        : context.colorScheme.primary;
    return FluxoraCard(
      onTap: () => _details(event),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            spacing: 10,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Text(
                    dnsRecordTypeLabel(event.type),
                    style: context.textTheme.labelMedium,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  event.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(_source(event), style: context.textTheme.labelMedium),
              Text(
                _statusLabel(event),
                style: context.textTheme.labelMedium?.copyWith(color: color),
              ),
              Text(
                '${event.durationMs.toStringAsFixed(1)} ms',
                style: context.textTheme.labelMedium,
              ),
              Text(_timeLabel(event), style: context.textTheme.labelMedium),
            ],
          ),
          if (event.addresses.isNotEmpty)
            Text(
              event.addresses.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall,
            )
          else
            Text(
              tr('答案 ${event.answers}', '${event.answers} answers'),
              style: context.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        _events
            .where(
              (event) =>
                  (_filter != 1 || event.cacheHit == true) &&
                  (_filter != 2 || event.failed) &&
                  (_filter != 3 || !event.failed) &&
                  (_typeFilter == -1 || event.type == _typeFilter) &&
                  (_sourceFilter == 'all' || event.mode == _sourceFilter) &&
                  (_search.isEmpty ||
                      event.name.toLowerCase().contains(_search)),
            )
            .toList()
          ..sort((a, b) {
            final time = a.time.compareTo(b.time);
            final order = time == 0 ? a.id.compareTo(b.id) : time;
            return _newestFirst ? -order : order;
          });
    return LayoutBuilder(
      builder: (context, constraints) {
        final table =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
            720;
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      tr(
                        '开启后持续记录至手动暂停或内核结束。仅保留内核 DNS 最近 10 分钟、最多 300 条；主动查询与应用自带加密 DNS 不计入。',
                        'Records until paused or the core stops. Keeps up to 300 core DNS requests for 10 minutes in memory. Active lookups and apps’ own encrypted DNS are excluded.',
                      ),
                      style: context.textTheme.bodySmall,
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.tonalIcon(
                          key: const ValueKey('dns-events-record'),
                          onPressed: _busy
                              ? null
                              : () => _refresh(
                                  enabled: _enabled == null ? null : !_enabled!,
                                ),
                          icon: Icon(
                            _enabled == null
                                ? Icons.refresh_rounded
                                : _enabled!
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            _enabled == null
                                ? tr('重试', 'Retry')
                                : _enabled!
                                ? tr('暂停记录', 'Pause')
                                : tr('开始记录', 'Start recording'),
                          ),
                        ),
                        IconButton(
                          tooltip: appLocalizations.refresh,
                          onPressed: _busy ? null : _refresh,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        IconButton(
                          tooltip: appLocalizations.clear,
                          onPressed: _busy ? null : () => _refresh(clear: true),
                          icon: const Icon(Icons.delete_sweep_outlined),
                        ),
                        TextButton.icon(
                          key: const ValueKey('dns-events-follow'),
                          onPressed: _busy ? null : _toggleFollowing,
                          icon: Icon(
                            _following
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                          ),
                          label: Text(
                            _following
                                ? tr('暂停刷新', 'Freeze view')
                                : tr('恢复刷新', 'Resume updates'),
                          ),
                        ),
                        Text(
                          '${visible.length} / ${_events.length}',
                          style: context.textTheme.labelMedium,
                        ),
                      ],
                    ),
                    TextField(
                      key: const ValueKey('dns-events-search'),
                      onChanged: (value) =>
                          setState(() => _search = value.trim().toLowerCase()),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: tr('筛选域名', 'Filter domains'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final entry in [
                          (0, tr('全部', 'All')),
                          (1, tr('缓存', 'Cached')),
                          (2, tr('失败', 'Failed')),
                          (3, tr('成功', 'Successful')),
                        ])
                          ChoiceChip(
                            label: Text(entry.$2),
                            selected: _filter == entry.$1,
                            onSelected: (_) =>
                                setState(() => _filter = entry.$1),
                          ),
                      ],
                    ),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DropdownButton<int>(
                          key: const ValueKey('dns-events-type'),
                          value: _typeFilter,
                          items: [
                            DropdownMenuItem(
                              value: -1,
                              child: Text(tr('全部类型', 'All types')),
                            ),
                            for (final type in {
                              ...DnsRecordType.values.map((v) => v.code),
                              ..._events.map((v) => v.type),
                              if (_typeFilter != -1) _typeFilter,
                            }.toList()..sort())
                              DropdownMenuItem(
                                value: type,
                                child: Text(dnsRecordTypeLabel(type)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _typeFilter = value);
                            }
                          },
                        ),
                        DropdownButton<String>(
                          key: const ValueKey('dns-events-source'),
                          value: _sourceFilter,
                          items: [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text(tr('全部来源', 'All sources')),
                            ),
                            for (final mode in ['raw', 'host', 'fakeip', ''])
                              DropdownMenuItem(
                                value: mode,
                                child: Text(_modeLabel(mode)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _sourceFilter = value);
                            }
                          },
                        ),
                        IconButton(
                          key: const ValueKey('dns-events-order'),
                          tooltip: _newestFirst
                              ? tr('时间：从新到旧', 'Time: newest first')
                              : tr('时间：从旧到新', 'Time: oldest first'),
                          onPressed: () =>
                              setState(() => _newestFirst = !_newestFirst),
                          icon: Icon(
                            _newestFirst
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),
                    if (_failure != null)
                      Text(
                        _errorText,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colorScheme.error,
                        ),
                      ),
                    if (_busy && _events.isEmpty)
                      const LinearProgressIndicator(),
                    if (!_busy && visible.isEmpty)
                      Text(
                        _events.isNotEmpty
                            ? tr('没有符合筛选条件的记录。', 'No matching records.')
                            : _enabled == true
                            ? tr('等待 DNS 请求…', 'Waiting for DNS requests…')
                            : tr(
                                '暂无记录。开始记录后，正常访问网站即可查看。',
                                'No records yet. Start recording, then browse normally.',
                              ),
                        style: context.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            if (table && visible.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 8,
                ),
                sliver: SliverToBoxAdapter(
                  child: DefaultTextStyle.merge(
                    style: context.textTheme.labelMedium,
                    child: _columns([
                      Text(tr('域名', 'Domain')),
                      Text(tr('类型', 'Type')),
                      Text(tr('来源', 'Source')),
                      Text(tr('结果', 'Result')),
                      Text(tr('耗时', 'Duration')),
                      Text(tr('时间', 'Time')),
                    ]),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (_, index) => Padding(
                  key: ValueKey(visible[index].id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: table
                      ? _tableRow(visible[index])
                      : _event(visible[index]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
