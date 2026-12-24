import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum _TimelineFilter { all, network, dns, tunnel, failures, recovery }

class NetworkEnvironmentPage extends StatefulWidget {
  const NetworkEnvironmentPage({super.key, this.history, this.save});

  final NetworkEnvironmentHistory? history;
  final Future<String?> Function(String, Uint8List)? save;

  @override
  State<NetworkEnvironmentPage> createState() => _NetworkEnvironmentPageState();
}

class _NetworkEnvironmentPageState extends State<NetworkEnvironmentPage> {
  _TimelineFilter _filter = _TimelineFilter.all;
  int? _selectedSequence;

  NetworkEnvironmentHistory get _history =>
      widget.history ?? networkEnvironment;

  @override
  Widget build(BuildContext context) => StreamBuilder<void>(
    stream: _history.changes,
    builder: (context, _) {
      final events = _history.events.reversed.toList(growable: false);
      final selected = events.where(
        (event) => event.sequence == _selectedSequence,
      );
      final event = selected.isEmpty
          ? (events.isEmpty ? null : events.first)
          : selected.first;
      return LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final overview = _buildOverview(context);
          final timeline = _buildTimeline(
            context,
            events,
            event,
            compact: !wide,
          );
          final details = event == null
              ? _buildEmptyDetails(context)
              : _buildEventDetails(context, event, compact: !wide);
          if (!wide) {
            return ListView(
              padding: const EdgeInsets.all(FluxoraSpacing.pagePadding),
              children: [
                overview,
                const SizedBox(height: FluxoraSpacing.lg),
                timeline,
                const SizedBox(height: FluxoraSpacing.lg),
                details,
              ],
            );
          }
          return Padding(
            padding: const EdgeInsets.all(FluxoraSpacing.pagePadding),
            child: Column(
              children: [
                overview,
                const SizedBox(height: FluxoraSpacing.lg),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: constraints.maxWidth < 1200 ? 350 : 420,
                        child: timeline,
                      ),
                      const SizedBox(width: FluxoraSpacing.lg),
                      Expanded(child: details),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Widget _buildOverview(BuildContext context) {
    final l = context.l10n;
    final snapshot = _history.current;
    final fields = const [
      EnvironmentField.ipv6,
      EnvironmentField.ipv4,
      EnvironmentField.privateDns,
      EnvironmentField.vpn,
      EnvironmentField.tun,
      EnvironmentField.service,
      EnvironmentField.connection,
      EnvironmentField.proxyMode,
      EnvironmentField.lifecycle,
    ];
    return FluxoraCard(
      padding: const EdgeInsets.all(FluxoraSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.r28Overview, style: context.textTheme.titleMedium),
          const SizedBox(height: FluxoraSpacing.md),
          Text(l.r28AccessType, style: context.textTheme.labelLarge),
          const SizedBox(height: FluxoraSpacing.sm),
          Wrap(
            spacing: FluxoraSpacing.sm,
            runSpacing: FluxoraSpacing.sm,
            children: [
              for (final access in snapshot.access)
                Chip(
                  avatar: Icon(_accessIcon(access), size: 17),
                  label: Text(_accessLabel(l, access)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          Text(
            l.r28Caution,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const Divider(height: FluxoraSpacing.xl),
          Wrap(
            spacing: FluxoraSpacing.xl,
            runSpacing: FluxoraSpacing.sm,
            children: [
              for (final field in fields)
                _ObservationLabel(
                  label: _fieldLabel(l, field),
                  value: _observationLabel(
                    l,
                    snapshot,
                    field,
                    elapsedNow: _history.elapsed,
                  ),
                  stale: !snapshot.isCurrent(
                    field,
                    elapsedNow: _history.elapsed,
                  ),
                ),
            ],
          ),
          const SizedBox(height: FluxoraSpacing.md),
          Text(
            _history.recording ? l.r28HistoryLimit : l.r28RecordOff,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(l.connections)),
                    body: const SafeArea(
                      child: ConnectionsView(respectCurrentPage: false),
                    ),
                  ),
                ),
              ),
              icon: const Icon(Icons.swap_vert_rounded),
              label: Text(l.connections),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    List<NetworkEnvironmentEvent> events,
    NetworkEnvironmentEvent? selected, {
    required bool compact,
  }) {
    final l = context.l10n;
    final filtered = events.where(_matchesFilter).toList(growable: false);
    return FluxoraCard(
      padding: const EdgeInsets.all(FluxoraSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.r28Timeline,
                  style: context.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l.safeReport,
                onPressed: () => _showReport(context),
                icon: const Icon(Icons.description_outlined),
              ),
              IconButton(
                tooltip: l.clear,
                onPressed: events.isEmpty ? null : () => _confirmClear(context),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l.r28Record),
            value: _history.recording,
            onChanged: _history.setRecording,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _TimelineFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: FluxoraSpacing.xs),
                    child: ChoiceChip(
                      label: Text(_filterLabel(l, filter)),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          if (compact)
            if (filtered.isEmpty)
              FluxoraEmptyState(
                compact: true,
                icon: Icons.timeline_outlined,
                title: l.r28Empty,
              )
            else
              for (final event in filtered)
                _buildTimelineTile(context, l, event, selected)
          else
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: FluxoraEmptyState(
                        compact: true,
                        icon: Icons.timeline_outlined,
                        title: l.r28Empty,
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => _buildTimelineTile(
                        context,
                        l,
                        filtered[index],
                        selected,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventDetails(
    BuildContext context,
    NetworkEnvironmentEvent event, {
    required bool compact,
  }) {
    final l = context.l10n;
    final history = _history.events;
    final correlation = EnvironmentCorrelation.analyze(event, history);
    final before = event.before;
    final after = event.after;
    final changed =
        <EnvironmentField>{
          ...?before?.observations.keys,
          ...after.observations.keys,
        }.where(
          (field) =>
              field == event.changedField ||
              before == null ||
              before.valueOf(field) != after.valueOf(field) ||
              before.observations[field]?.value !=
                  after.observations[field]?.value,
        );
    final children = <Widget>[
      Text(_eventLabel(l, event.kind), style: context.textTheme.titleLarge),
      const SizedBox(height: FluxoraSpacing.xs),
      Text(
        MaterialLocalizations.of(
          context,
        ).formatFullDate(event.after.at.toLocal()),
        style: context.textTheme.bodySmall,
      ),
      const SizedBox(height: FluxoraSpacing.sm),
      Text(
        '${l.r28EvidenceSource}: ${_sourceLabel(l, event.source)}',
        style: context.textTheme.bodySmall,
      ),
      Text(
        '${l.r28EvidenceLevel}: ${_confidenceLabel(l, event.confidence)}',
        style: context.textTheme.bodySmall,
      ),
      const SizedBox(height: FluxoraSpacing.lg),
      _ComparisonRow(
        label: l.r28AccessType,
        before: before == null
            ? l.r28NotMeasured
            : _accessesLabel(l, before.access),
        after: _accessesLabel(l, after.access),
      ),
      for (final field in changed)
        _buildFieldComparison(context, field, before, after),
      if (event.code != null) ...[
        const SizedBox(height: FluxoraSpacing.sm),
        Text(
          event.code == 'PRIVATE_DNS_REFRESH_FAILED'
              ? l.r28DnsFailure
              : event.code!,
          style: context.textTheme.labelMedium?.copyWith(
            fontFamily: 'monospace',
          ),
        ),
      ],
      const Divider(height: FluxoraSpacing.xl),
      Text(l.r28Correlation, style: context.textTheme.titleMedium),
      const SizedBox(height: FluxoraSpacing.sm),
      _EvidenceSection(
        title: l.r28Facts,
        values: [
          _eventLabel(l, event.kind),
          if (event.code == 'PRIVATE_DNS_REFRESH_FAILED') l.r28DnsFailure,
        ],
      ),
      _EvidenceSection(
        title: l.r28Concurrent,
        values: correlation.concurrent
            .map((kind) => _eventLabelName(l, kind))
            .toList(growable: false),
        emptyLabel: l.r28NotMeasured,
      ),
      _EvidenceSection(
        title: l.r28Possible,
        values: correlation.possible
            .map((_) => l.r28Possible)
            .toList(growable: false),
        emptyLabel: l.r28NotMeasured,
      ),
      _EvidenceSection(
        title: l.r28Missing,
        values: correlation.missing
            .map(
              (code) => code == 'NO_CAUSAL_PROOF'
                  ? l.r28NoCause
                  : code == 'NO_EXTRA_PROBES'
                  ? l.r28NoProbe
                  : code,
            )
            .toList(growable: false),
      ),
      _EvidenceSection(
        title: l.r28Checks,
        values: correlation.checks
            .map((code) => _checkLabel(l, code))
            .toList(growable: false),
        emptyLabel: l.r28NotMeasured,
      ),
    ];
    return FluxoraCard(
      padding: const EdgeInsets.all(FluxoraSpacing.lg),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            )
          : ListView(children: children),
    );
  }

  Widget _buildTimelineTile(
    BuildContext context,
    AppLocalizations l,
    NetworkEnvironmentEvent event,
    NetworkEnvironmentEvent? selected,
  ) {
    final isSelected = event.sequence == selected?.sequence;
    return ListTile(
      key: ValueKey('network-event-${event.sequence}'),
      selected: isSelected,
      selectedTileColor: context.colorScheme.secondaryContainer,
      leading: Icon(_eventIcon(event.kind)),
      title: Text(
        _eventLabel(l, event.kind),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        _eventSubtitle(l, event),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        MaterialLocalizations.of(
          context,
        ).formatTimeOfDay(TimeOfDay.fromDateTime(event.after.at.toLocal())),
        style: context.textTheme.labelSmall,
      ),
      onTap: () => setState(() => _selectedSequence = event.sequence),
    );
  }

  Widget _buildFieldComparison(
    BuildContext context,
    EnvironmentField field,
    NetworkEnvironmentSnapshot? before,
    NetworkEnvironmentSnapshot after,
  ) {
    final l = context.l10n;
    final prior = before?.observations[field];
    final current = after.observations[field];
    final compatibleRuntime =
        before != null &&
        before.ticket.epoch == after.ticket.epoch &&
        before.ticket.session == after.ticket.session &&
        before.ticket.generation == after.ticket.generation;
    final fresh =
        compatibleRuntime &&
        prior != null &&
        current != null &&
        before.isCurrent(field, elapsedNow: _history.elapsed) &&
        after.isCurrent(field, elapsedNow: _history.elapsed) &&
        (field != EnvironmentField.nodeTest ||
            (prior.measurementIdentity != null &&
                prior.measurementIdentity == current.measurementIdentity));
    return _ComparisonRow(
      label: _fieldLabel(l, field),
      before: fresh ? _valueLabel(l, prior.value) : l.r28NotComparable,
      after: fresh ? _valueLabel(l, current.value) : l.r28NotComparable,
      comparable: fresh,
    );
  }

  Widget _buildEmptyDetails(BuildContext context) => FluxoraEmptyState(
    icon: Icons.info_outline,
    title: context.l10n.r28Empty,
    description: context.l10n.r28NoProbe,
  );

  bool _matchesFilter(NetworkEnvironmentEvent event) => switch (_filter) {
    _TimelineFilter.all => true,
    _TimelineFilter.network => event.kind == EnvironmentEventKind.access,
    _TimelineFilter.dns => event.kind == EnvironmentEventKind.dns,
    _TimelineFilter.tunnel => event.kind == EnvironmentEventKind.tunnel,
    _TimelineFilter.failures =>
      event.code != null ||
          (event.changedField != null &&
              {
                EnvironmentValue.failure,
                EnvironmentValue.timedOut,
              }.contains(event.after.valueOf(event.changedField!))),
    _TimelineFilter.recovery => event.recovery,
  };

  Future<void> _confirmClear(BuildContext context) async {
    final l = context.l10n;
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.clear),
        content: Text(l.r28ClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.clear),
          ),
        ],
      ),
    );
    if (clear == true) _history.clear();
  }

  Future<void> _showReport(BuildContext context) async {
    final l = context.l10n;
    final report = _history.report(_platformName(defaultTargetPlatform));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var busy = false;
        var failed = false;
        var saved = false;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: Text(l.safeReport),
            content: SizedBox(
              width: 560,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.r28SafeReport),
                    const SizedBox(height: FluxoraSpacing.md),
                    SelectableText(report, textDirection: TextDirection.ltr),
                    if (saved) ...[
                      const SizedBox(height: FluxoraSpacing.sm),
                      Text(l.exportSuccess),
                    ],
                    if (failed) ...[
                      const SizedBox(height: FluxoraSpacing.sm),
                      Text(
                        l.uiError,
                        style: TextStyle(
                          color: dialogContext.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l.close),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        setDialogState(() {
                          busy = true;
                          failed = false;
                          saved = false;
                        });
                        try {
                          final save = widget.save ?? picker.saveFile;
                          final path = await save(
                            'Fluxora-network-environment.txt',
                            Uint8List.fromList(utf8.encode(report)),
                          );
                          if (dialogContext.mounted && path != null) {
                            setDialogState(() => saved = true);
                          }
                        } catch (_) {
                          if (dialogContext.mounted) {
                            setDialogState(() => failed = true);
                          }
                        } finally {
                          if (dialogContext.mounted) {
                            setDialogState(() => busy = false);
                          }
                        }
                      },
                child: Text(failed ? l.retry : l.export),
              ),
            ],
          ),
        );
      },
    );
  }

  String _filterLabel(AppLocalizations l, _TimelineFilter filter) =>
      switch (filter) {
        _TimelineFilter.all => l.r28FilterAll,
        _TimelineFilter.network => l.r28FilterNetwork,
        _TimelineFilter.dns => l.r28FilterDns,
        _TimelineFilter.tunnel => l.r28FilterTunnel,
        _TimelineFilter.failures => l.r28FilterFailures,
        _TimelineFilter.recovery => l.r28FilterRecovery,
      };
}

class _ObservationLabel extends StatelessWidget {
  const _ObservationLabel({
    required this.label,
    required this.value,
    required this.stale,
  });

  final String label;
  final String value;
  final bool stale;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 145,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelMedium),
        const SizedBox(height: FluxoraSpacing.xs),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodyMedium?.copyWith(
            color: stale
                ? context.colorScheme.onSurfaceVariant
                : context.colorScheme.onSurface,
          ),
        ),
      ],
    ),
  );
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.before,
    required this.after,
    this.comparable = true,
  });

  final String label;
  final String before;
  final String after;
  final bool comparable;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: FluxoraSpacing.xs),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 500;
        final values = [
          _ComparisonValue(label: context.l10n.r28Before, value: before),
          _ComparisonValue(label: context.l10n.r28After, value: after),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.textTheme.labelLarge),
            const SizedBox(height: FluxoraSpacing.xs),
            if (stacked)
              for (final item in values)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: FluxoraSpacing.xs,
                  ),
                  child: _value(context, item, comparable),
                )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in values)
                    Expanded(child: _value(context, item, comparable)),
                ],
              ),
          ],
        );
      },
    ),
  );

  Widget _value(BuildContext context, _ComparisonValue item, bool comparable) =>
      Padding(
        padding: const EdgeInsets.only(right: FluxoraSpacing.sm),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${item.label}: ',
                style: context.textTheme.labelMedium,
              ),
              TextSpan(
                text: item.value,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: comparable
                      ? context.colorScheme.onSurface
                      : context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
}

class _ComparisonValue {
  const _ComparisonValue({required this.label, required this.value});
  final String label;
  final String value;
}

class _EvidenceSection extends StatelessWidget {
  const _EvidenceSection({
    required this.title,
    required this.values,
    this.emptyLabel,
  });

  final String title;
  final List<String> values;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty && emptyLabel == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FluxoraSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textTheme.labelLarge),
          const SizedBox(height: FluxoraSpacing.xs),
          for (final value in values.isEmpty ? [emptyLabel!] : values)
            Padding(
              padding: const EdgeInsets.only(bottom: FluxoraSpacing.xs),
              child: Text('• $value', style: context.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}

String _eventLabel(AppLocalizations l, EnvironmentEventKind kind) =>
    switch (kind) {
      EnvironmentEventKind.initial => l.r28Initial,
      EnvironmentEventKind.access => l.r28NetworkChange,
      EnvironmentEventKind.dns => l.r28DnsChange,
      EnvironmentEventKind.tunnel => l.r28TunnelChange,
      EnvironmentEventKind.service => l.r28ServiceChange,
      EnvironmentEventKind.connection => l.r28ConnectionChange,
      EnvironmentEventKind.lifecycle => l.r28LifecycleChange,
      EnvironmentEventKind.configuration => l.r28ConfigChange,
      EnvironmentEventKind.session => l.r28SessionChange,
      EnvironmentEventKind.nodeTest => l.r28NodeTest,
    };

String _eventLabelName(AppLocalizations l, String name) => switch (name) {
  'initial' => l.r28Initial,
  'access' => l.r28NetworkChange,
  'dns' => l.r28DnsChange,
  'tunnel' => l.r28TunnelChange,
  'service' => l.r28ServiceChange,
  'connection' => l.r28ConnectionChange,
  'lifecycle' => l.r28LifecycleChange,
  'configuration' => l.r28ConfigChange,
  'session' => l.r28SessionChange,
  'nodeTest' => l.r28NodeTest,
  _ => l.unknown,
};

String _sourceLabel(AppLocalizations l, EnvironmentSource source) =>
    switch (source) {
      EnvironmentSource.connectivity => l.r28SourceConnectivity,
      EnvironmentSource.androidCallback => l.r28SourceAndroid,
      EnvironmentSource.client => l.r28SourceClient,
      EnvironmentSource.core => l.r28SourceCore,
      EnvironmentSource.detection => l.r28SourceDetection,
    };

String _confidenceLabel(AppLocalizations l, EnvironmentConfidence confidence) =>
    switch (confidence) {
      EnvironmentConfidence.directlyObserved => l.r28DirectlyObserved,
      EnvironmentConfidence.systemReported => l.r28SystemReported,
      EnvironmentConfidence.unknown => l.r28Unknown,
    };

String _accessLabel(AppLocalizations l, NetworkAccess access) =>
    switch (access) {
      NetworkAccess.wifi => l.r28Wifi,
      NetworkAccess.mobile => l.r28Mobile,
      NetworkAccess.ethernet => l.r28Ethernet,
      NetworkAccess.vpn => l.r28Vpn,
      NetworkAccess.bluetooth => l.r28Bluetooth,
      NetworkAccess.none => l.r28NoNetwork,
      NetworkAccess.other => l.r28OtherNetwork,
      NetworkAccess.unknown => l.r28UnknownNetwork,
    };

String _accessesLabel(AppLocalizations l, List<NetworkAccess> access) =>
    access.map((item) => _accessLabel(l, item)).join(' · ');

String _observationLabel(
  AppLocalizations l,
  NetworkEnvironmentSnapshot snapshot,
  EnvironmentField field, {
  required Duration elapsedNow,
}) {
  final observation = snapshot.observations[field];
  if (observation == null) return l.r28NotMeasured;
  final value = _valueLabel(l, observation.value);
  return snapshot.isCurrent(field, elapsedNow: elapsedNow)
      ? value
      : '$value · ${l.expired}';
}

String _fieldLabel(AppLocalizations l, EnvironmentField field) =>
    switch (field) {
      EnvironmentField.ipv6 => 'IPv6',
      EnvironmentField.ipv4 => 'IPv4',
      EnvironmentField.privateDns => l.configPrivateDns,
      EnvironmentField.dnsRefresh => l.dnsDesc,
      EnvironmentField.service => l.connectionStatus,
      EnvironmentField.tun || EnvironmentField.vpn => l.r28TunnelChange,
      EnvironmentField.proxyMode => l.mode,
      EnvironmentField.connection => l.connectionHealth,
      EnvironmentField.lifecycle => l.status,
      EnvironmentField.nodeTest => l.r28NodeTest,
    };

String _valueLabel(AppLocalizations l, EnvironmentValue value) =>
    switch (value) {
      EnvironmentValue.unknown => l.unknown,
      EnvironmentValue.enabled => l.connectionEnabled,
      EnvironmentValue.disabled => l.connectionDisabled,
      EnvironmentValue.strict => l.configPrivateDns,
      EnvironmentValue.success => l.success,
      EnvironmentValue.failure => l.checkFailed,
      EnvironmentValue.pending => l.checking,
      EnvironmentValue.running => l.connectionConnected,
      EnvironmentValue.stopped => l.connectionDisconnected,
      EnvironmentValue.foreground => l.r28Foreground,
      EnvironmentValue.background => l.r28Background,
      EnvironmentValue.inactive => l.r28Inactive,
      EnvironmentValue.hidden => l.r28Hidden,
      EnvironmentValue.detached => l.r28Detached,
      EnvironmentValue.rule => l.rule,
      EnvironmentValue.global => l.global,
      EnvironmentValue.direct => l.direct,
      EnvironmentValue.timedOut => l.r28TimedOut,
      EnvironmentValue.inconclusive => l.r28Inconclusive,
    };

IconData _eventIcon(EnvironmentEventKind kind) => switch (kind) {
  EnvironmentEventKind.initial => Icons.info_outline,
  EnvironmentEventKind.access => Icons.swap_horiz_rounded,
  EnvironmentEventKind.dns => Icons.dns_outlined,
  EnvironmentEventKind.tunnel => Icons.vpn_lock_outlined,
  EnvironmentEventKind.service => Icons.power_settings_new_rounded,
  EnvironmentEventKind.connection => Icons.link_rounded,
  EnvironmentEventKind.lifecycle => Icons.visibility_outlined,
  EnvironmentEventKind.configuration => Icons.settings_outlined,
  EnvironmentEventKind.session => Icons.sync_rounded,
  EnvironmentEventKind.nodeTest => Icons.speed_rounded,
};

IconData _accessIcon(NetworkAccess access) => switch (access) {
  NetworkAccess.wifi => Icons.wifi_rounded,
  NetworkAccess.mobile => Icons.cell_tower_rounded,
  NetworkAccess.ethernet => Icons.cable_rounded,
  NetworkAccess.vpn => Icons.vpn_lock_rounded,
  NetworkAccess.bluetooth => Icons.bluetooth_rounded,
  NetworkAccess.none => Icons.signal_wifi_off_rounded,
  NetworkAccess.other || NetworkAccess.unknown => Icons.device_hub_rounded,
};

String _eventSubtitle(AppLocalizations l, NetworkEnvironmentEvent event) {
  final before = event.before;
  final current = event.after;
  final access = before == null
      ? _accessesLabel(l, current.access)
      : '${_accessesLabel(l, before.access)} → ${_accessesLabel(l, current.access)}';
  return event.code == 'PRIVATE_DNS_REFRESH_FAILED'
      ? '$access · ${l.r28DnsFailure}'
      : access;
}

String _checkLabel(AppLocalizations l, String code) => switch (code) {
  'EXISTING_CONNECTION_CHECK' => l.connectionHealth,
  'DNS_SETTINGS' => l.configPrivateDns,
  'NODE_DETAILS' => l.details,
  _ => l.r28Checks,
};

String _platformName(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android => 'android',
  TargetPlatform.iOS => 'ios',
  TargetPlatform.linux => 'linux',
  TargetPlatform.macOS => 'macos',
  TargetPlatform.windows => 'windows',
  TargetPlatform.fuchsia => 'fuchsia',
};
