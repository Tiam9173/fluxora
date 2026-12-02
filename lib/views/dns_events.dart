import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:flutter/material.dart';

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
  var _following = false;
  var _busy = false;
  var _filter = 0;
  var _search = '';
  List<DnsQueryEvent> _events = const [];
  DnsQueryFailure? _failure;

  String tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(covariant DnsEventsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      _stop(service: oldWidget.service);
      _events = const [];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false && _following) _stop();
  }

  void _stop({DnsQueryService? service}) {
    _timer?.cancel();
    _timer = null;
    _generation++;
    _token?.cancel();
    _token = null;
    _busy = false;
    final wasFollowing = _following;
    _following = false;
    if (wasFollowing) {
      // The core lease also expires if the connection has already disappeared.
      unawaited(
        (service ?? widget.service)
            .history(enabled: false)
            .then<void>((_) {}, onError: (Object _) {}),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _following) {
      setState(_stop);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  Future<void> _refresh({bool clear = false}) async {
    if (_busy) return;
    _timer?.cancel();
    final generation = ++_generation;
    final token = _token = CancelToken();
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final snapshot = await widget.service.history(
        enabled: _following && !clear ? true : null,
        clear: clear,
        cancelToken: token,
      );
      if (!mounted || generation != _generation) return;
      setState(() => _events = snapshot.events);
    } on DnsQueryException catch (error) {
      if (!mounted || generation != _generation) return;
      _stop();
      setState(() => _failure = error.failure);
    } catch (_) {
      if (!mounted || generation != _generation) return;
      _stop();
      setState(() => _failure = DnsQueryFailure.network);
    } finally {
      if (mounted && generation == _generation) {
        setState(() {
          _busy = false;
          _token = null;
        });
        if (_following) {
          _timer = Timer(const Duration(seconds: 2), _refresh);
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
      '读取超时，已暂停记录，可重试。',
      'The request timed out. Recording is paused; try again.',
    ),
    _ => tr(
      '无法读取内核记录，已暂停。请检查服务状态后重试。',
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

  Widget _event(DnsQueryEvent event) {
    final time = event.time.toLocal();
    final timestamp =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
    final color = event.failed
        ? context.colorScheme.error
        : context.colorScheme.primary;
    return FluxoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SelectableText(event.name, style: context.textTheme.titleSmall),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                dnsRecordTypeLabel(event.type),
                style: context.textTheme.labelMedium,
              ),
              Text(_source(event), style: context.textTheme.labelMedium),
              Text(
                event.status,
                style: context.textTheme.labelMedium?.copyWith(color: color),
              ),
              Text(
                '${event.durationMs.toStringAsFixed(1)} ms',
                style: context.textTheme.labelMedium,
              ),
              Text(timestamp, style: context.textTheme.labelMedium),
            ],
          ),
          if (event.addresses.isNotEmpty)
            SelectableText(
              event.addresses.join(' · '),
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
    final visible = _events
        .where(
          (event) =>
              (_filter != 1 || event.cacheHit == true) &&
              (_filter != 2 || event.failed) &&
              (_search.isEmpty || event.name.toLowerCase().contains(_search)),
        )
        .toList();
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
                    '仅记录经过内核 DNS 服务的请求，保留最近 10 分钟、最多 300 条。仅存于内存；主动查询与应用自带加密 DNS 不计入。',
                    'Up to 300 requests from the core DNS service, from the last 10 minutes, in memory only. Active lookups and apps’ own encrypted DNS are excluded.',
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
                      onPressed: _following
                          ? () => setState(_stop)
                          : _busy
                          ? null
                          : () {
                              setState(() => _following = true);
                              _refresh();
                            },
                      icon: Icon(
                        _following
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _following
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
                    ])
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: _filter == entry.$1,
                        onSelected: (_) => setState(() => _filter = entry.$1),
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
                if (_busy && _events.isEmpty) const LinearProgressIndicator(),
                if (!_busy && visible.isEmpty)
                  Text(
                    _events.isNotEmpty
                        ? tr('没有符合筛选条件的记录。', 'No matching records.')
                        : _following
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
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.builder(
            itemCount: visible.length,
            itemBuilder: (_, index) => Padding(
              key: ValueKey(visible[index].id),
              padding: const EdgeInsets.only(bottom: 8),
              child: _event(visible[index]),
            ),
          ),
        ),
      ],
    );
  }
}
