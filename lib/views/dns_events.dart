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
    DnsQueryFailure.unsupported =>
      context.l10n.uiUpdateTheCoreToAVersionThatSupports,
    DnsQueryFailure.coreNotReady =>
      context.l10n.uiStartTheServiceBeforeRecording,
    DnsQueryFailure.unauthorized || DnsQueryFailure.forbidden =>
      context.l10n.uiControllerAuthenticationFailedReconnectTheServiceAndRetry,
    DnsQueryFailure.timeout =>
      context.l10n.uiTheRequestTimedOutRecordingStatusIsUnavailable,
    _ => context.l10n.uiCouldNotReadCoreHistoryCheckTheService,
  };

  String _source(DnsQueryEvent event) => switch (event.mode) {
    'fakeip' => 'Fake-IP',
    'host' => 'Hosts',
    _ when event.cacheHit == true => context.l10n.uiCache,
    'raw' => context.l10n.uiResolver,
    _ => context.l10n.uiUnknownSource,
  };

  String _modeLabel(String mode) => switch (mode) {
    'raw' => context.l10n.uiResolver,
    'fakeip' => 'Fake-IP',
    'host' => 'Hosts',
    _ => context.l10n.uiUnknownSource,
  };

  String _statusLabel(DnsQueryEvent event) => switch (event.failure) {
    'timeout' => context.l10n.chainTimeout,
    'cancelled' => context.l10n.uiCancelled,
    'resolver_error' => context.l10n.chainFailed,
    _ => switch (event.rcode) {
      0 =>
        event.answers == 0 ? context.l10n.uiNoRecords : context.l10n.uiResolved,
      3 => context.l10n.uiNameNotFound,
      5 => context.l10n.uiRefused,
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
        title: context.l10n.uiQueryDetails,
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
                    dialogContext.l10n.uiCouldNotCopyTryAgain,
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
            Text(context.l10n.uiAnswers(event.answers)),
            Text(context.l10n.uiUpstreamDNSNotProvided),
            Text(context.l10n.uiInitiatorNotProvided),
            Text(
              '${context.l10n.uiCache}: ${switch (event.cacheHit) {
                true => context.l10n.uiHit,
                false => context.l10n.uiMiss,
                null => context.l10n.uiNotProvided,
              }}',
            ),
            if (event.addresses.isNotEmpty)
              SelectableText(event.addresses.join('\n')),
            if (event.failure != null)
              Text(switch (event.failure) {
                'timeout' => context.l10n.uiResolutionTimedOut,
                'cancelled' => context.l10n.uiRequestCancelled,
                _ => context.l10n.uiResolutionFailed,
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
              context.l10n.uiAnswers(event.answers),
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
                      context.l10n.uiRecordsUntilPausedOrTheCoreStopsKeeps,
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
                                ? context.l10n.retry
                                : _enabled!
                                ? context.l10n.uiPause
                                : context.l10n.uiStartRecording,
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.refresh,
                          onPressed: _busy ? null : _refresh,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        IconButton(
                          tooltip: context.l10n.clear,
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
                                ? context.l10n.uiFreezeView
                                : context.l10n.uiResumeUpdates,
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
                        hintText: context.l10n.uiFilterDomains,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final entry in [
                          (0, context.l10n.filterAll),
                          (1, context.l10n.uiCached),
                          (2, context.l10n.chainFailed),
                          (3, context.l10n.uiSuccessful),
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
                              child: Text(context.l10n.uiAllTypes),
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
                              child: Text(context.l10n.uiAllSources),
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
                              ? context.l10n.uiTimeNewestFirst
                              : context.l10n.uiTimeOldestFirst,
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
                            ? context.l10n.uiNoMatchingRecords
                            : _enabled == true
                            ? context.l10n.uiWaitingForDNSRequests
                            : context
                                  .l10n
                                  .uiNoRecordsYetStartRecordingThenBrowseNormally,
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
                      Text(context.l10n.domainName),
                      Text(context.l10n.uiType),
                      Text(context.l10n.connectionSource),
                      Text(context.l10n.uiResult),
                      Text(context.l10n.uiDuration),
                      Text(context.l10n.time),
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
