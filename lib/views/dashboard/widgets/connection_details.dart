import 'dart:async';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_timezone.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/pages/media_unlock.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/providers/warp.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/views/logs.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'connection_presentation.dart';
import 'network_detection.dart';

/// The existing detail route, using the same presentation as the power card.
class ConnectionDetails extends ConsumerStatefulWidget {
  static const sheetProps = ExtendProps(
    maxWidth: 1040,
    maxWidthBuilder: _sideSheetWidth,
  );

  static double _sideSheetWidth(double availableWidth) {
    // Keep the home visible beside ordinary windows' single-column details.
    // Two columns need room for both the panel and the underlying home.
    if (availableWidth >= 1240) return 1040;
    if (availableWidth < 600) return availableWidth;
    return (availableWidth - 200).clamp(400.0, 560.0);
  }

  const ConnectionDetails({
    super.key,
    required this.type,
    required this.actionUpdates,
    required this.presentation,
    required this.operationError,
    required this.onRestart,
  });

  final SheetType type;
  final Listenable actionUpdates;
  final ConnectionPresentation Function(WidgetRef) presentation;
  final String? Function() operationError;
  final VoidCallback onRestart;

  @override
  ConsumerState<ConnectionDetails> createState() => _ConnectionDetailsState();
}

class _ConnectionDetailsState extends ConsumerState<ConnectionDetails>
    with WidgetsBindingObserver {
  bool _advanced = false;
  bool _active = true;
  Future<({int count, DateTime at})?>? _count;
  ({DnsQueryResult result, Object route, int networkRevision, DateTime at})?
  _dns;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    setState(() {
      _active = state == AppLifecycleState.resumed;
      if (!_active) _dns = null;
    });
  }

  void _openDns() {
    setState(() => _dns = null);
    final route = ref.read(connectionRouteKeyProvider);
    final networkRevision = detectionState.requestRevision;
    showExtend(
      context,
      props: const ExtendProps(maxWidth: 760),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: dnsQueriesTitle(context),
        body: DnsQueriesView(
          onResult: (result) {
            if (!mounted ||
                !_active ||
                detectionState.requestRevision != networkRevision ||
                ref.read(connectionRouteKeyProvider) != route) {
              return;
            }
            setState(
              () => _dns = (
                result: result,
                route: route,
                networkRevision: networkRevision,
                at: DateTime.now(),
              ),
            );
          },
          onFailure: () {
            if (mounted) setState(() => _dns = null);
          },
        ),
      ),
    );
  }

  void _refresh() {
    setState(() => _dns = null);
    if (ref.read(runTimeProvider) != null) {
      globalState.appController.refreshConnectionCheck(immediate: true);
    } else {
      detectionState.manualRefresh();
    }
  }

  Future<({int count, DateTime at})?> _connectionCount() async {
    if (ref.read(runTimeProvider) == null ||
        !clashCore.clashInterface.hasLiveProcess) {
      return null;
    }
    try {
      final connections = await clashCore
          .getConnections(throwOnError: true)
          .timeout(const Duration(seconds: 3));
      return (count: connections.length, at: DateTime.now());
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionRouteKeyProvider, (previous, next) {
      if (previous != next) {
        _dns = null;
        _count = null;
      }
    });
    return ListenableBuilder(
      listenable: widget.actionUpdates,
      builder: (context, _) {
        final status = widget.presentation(ref);
        final selection = connectionSelection(ref);
        final running = ref.watch(
          runTimeProvider.select((value) => value != null),
        );
        return AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.connectionDetails,
          body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, bounds) {
                final wide =
                    bounds.maxWidth >= 850 &&
                    MediaQuery.textScalerOf(context).scale(14) < 22;
                final gap = wide ? 20.0 : 14.0;
                final left = [
                  _overview(status, selection, running),
                  _ConnectionRates(active: _active),
                  const _NetworkExit(),
                ];
                final right = [
                  const _TimezoneCard(),
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      detectionState.state,
                      dashboardRefreshManager.tick5s,
                    ]),
                    builder: (_, _) => _health(status, running),
                  ),
                  _advancedCard(selection, running),
                ];
                Widget column(List<Widget> children) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: children,
                );
                return SingleChildScrollView(
                  key: const ValueKey('connection-details-scroll'),
                  padding: EdgeInsets.all(wide ? 24 : 16),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: column(left)),
                            SizedBox(width: gap),
                            Expanded(flex: 5, child: column(right)),
                          ],
                        )
                      : column([...left, ...right]),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _overview(
    ConnectionPresentation status,
    ConnectionSelection selection,
    bool running,
  ) {
    final scheme = context.colorScheme;
    final color = FluxoraStatus.colorOf(context, status.kind);
    final icon = switch (status.kind) {
      FluxoraStatusKind.connected => Icons.verified_user_rounded,
      FluxoraStatusKind.warning ||
      FluxoraStatusKind.error => Icons.error_outline_rounded,
      FluxoraStatusKind.connecting => Icons.hourglass_top_rounded,
      _ => Icons.shield_outlined,
    };
    final tun = ref.watch(realTunEnableProvider);
    final proxy = ref.watch(systemProxyAppliedProvider);
    return _DetailsCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: .28),
                      scheme.primary.withValues(alpha: .12),
                    ],
                  ),
                  border: Border.all(color: color.withValues(alpha: .32)),
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        status.label,
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (status.value.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        status.value,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if ((widget.operationError() ??
                  ref.watch(connectionOperationErrorProvider))
              case final String error) ...[
            const SizedBox(height: 12),
            SelectableText(error, style: TextStyle(color: scheme.error)),
          ],
          const Divider(height: 28),
          LayoutBuilder(
            builder: (context, box) {
              final columns =
                  box.maxWidth >= 300 &&
                      MediaQuery.textScalerOf(context).scale(14) < 19
                  ? 3
                  : 1;
              final values = <(String, Widget)>[
                (
                  appLocalizations.connectionCurrentNode,
                  Tooltip(
                    message: selection.name,
                    child: Text(
                      selection.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                (
                  appLocalizations.mode,
                  Text(
                    [
                      Intl.message(selection.mode.name),
                      if (running && tun) 'TUN',
                      if (running && system.isDesktop && proxy == true)
                        appLocalizations.systemProxy,
                    ].join(' · '),
                  ),
                ),
                (
                  appLocalizations.connectionDuration,
                  Consumer(
                    builder: (_, ref, _) => Text(
                      connectionRunTime(ref.watch(runTimeProvider)),
                      style: const TextStyle(fontFamily: 'JetBrainsMono'),
                    ),
                  ),
                ),
              ];
              return Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  for (final (label, value) in values)
                    SizedBox(
                      width: (box.maxWidth - 16 * (columns - 1)) / columns,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 5),
                          DefaultTextStyle(
                            style: context.textTheme.titleSmall!.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            child: value,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _health(ConnectionPresentation status, bool running) {
    final check = ref.watch(connectionCheckProvider);
    final tun = ref.watch(realTunEnableProvider);
    final wantsTun = ref.watch(
      patchClashConfigProvider.select((s) => s.tun.enable),
    );
    final proxy = ref.watch(systemProxyAppliedProvider);
    final wantsProxy = ref.watch(
      networkSettingProvider.select((s) => s.systemProxy),
    );
    final takeover = !running
        ? appLocalizations.connectionDisabled
        : tun
        ? 'TUN · ${appLocalizations.connectionEnabled}'
        : wantsTun
        ? '${appLocalizations.tun} · ${appLocalizations.connectionAwaitingCheck}'
        : system.isDesktop && wantsProxy
        ? '${appLocalizations.systemProxy} · ${proxy == null
              ? appLocalizations.unknown
              : proxy
              ? appLocalizations.connectionEnabled
              : appLocalizations.connectionLimited}'
        : appLocalizations.localProxyOnly;
    final dns = _dns;
    final dnsFresh =
        dns != null &&
        _active &&
        dns.networkRevision == detectionState.requestRevision &&
        dns.route == ref.watch(connectionRouteKeyProvider) &&
        DateTime.now().difference(dns.at) < const Duration(minutes: 5);
    return _DetailsCard(
      title: appLocalizations.connectionHealth,
      icon: Icons.monitor_heart_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Fact(
            label: appLocalizations.connectionProxyPath,
            value: running ? status.label : appLocalizations.connectionUntested,
          ),
          _Fact(
            label: appLocalizations.connectionDns,
            value: dnsFresh
                ? '${dns.result.name} · ${dns.result.type.name.toUpperCase()} · ${dns.result.status}'
                : appLocalizations.connectionUntested,
          ),
          if (dnsFresh)
            Text(
              '${dns.result.source.name} · ${DateFormat.Hms().format(dns.at)}',
              style: context.textTheme.bodySmall,
            ),
          TextButton.icon(
            onPressed: _openDns,
            icon: const Icon(Icons.dns_rounded, size: 18),
            label: Text(appLocalizations.connectionDnsLookup),
          ),
          _Fact(label: appLocalizations.connectionTakeover, value: takeover),
          _Fact(
            label: appLocalizations.connectionBrowser,
            value: appLocalizations.connectionBrowserRequired,
          ),
          const SizedBox(height: 8),
          Text(
            appLocalizations.connectionDnsScope,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const ValueKey('details-recheck'),
            onPressed:
                check == ConnectionCheck.checking ||
                    ref.watch(connectionTargetProvider) != null
                ? null
                : _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              check == ConnectionCheck.checking
                  ? appLocalizations.checking
                  : appLocalizations.connectionRefresh,
            ),
          ),
          const Divider(height: 32),
          const _ServiceChecks(),
        ],
      ),
    );
  }

  Widget _expand(Widget child) {
    final motion = FluxoraMotion.ofContext(context);
    return motion.reduceMotion
        ? child
        : AnimatedSize(
            duration: motion.base,
            curve: motion.standard,
            alignment: Alignment.topCenter,
            child: child,
          );
  }

  Widget _advancedCard(ConnectionSelection selection, bool running) =>
      _DetailsCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              key: const ValueKey('connection-advanced'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 4,
              ),
              leading: Icon(
                Icons.layers_outlined,
                color: context.colorScheme.primary,
              ),
              title: Text(
                appLocalizations.connectionAdvanced,
                style: context.textTheme.titleSmall,
              ),
              trailing: Icon(
                _advanced
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              onTap: () => setState(() {
                _advanced = !_advanced;
                if (_advanced) _count = _connectionCount();
              }),
            ),
            _expand(
              _advanced
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      child: _AdvancedInfo(
                        selection: selection,
                        running: running,
                        count: _count,
                        onRestart: widget.onRestart,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
}

class _ConnectionRates extends ConsumerWidget {
  const _ConnectionRates({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(runTimeProvider.select((value) => value != null));
    final sample = ref.watch(
      trafficsProvider.select((value) => value.list.lastOrNull),
    );
    return ValueListenableBuilder(
      valueListenable: dashboardRefreshManager.tick1s,
      builder: (context, _, _) {
        final age = sample == null
            ? null
            : DateTime.now().millisecondsSinceEpoch - sample.id;
        final available =
            running && active && age != null && age >= 0 && age < 5000;
        Widget rate(bool down) => _DetailsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    down
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 20,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      down
                          ? appLocalizations.connectionDownload
                          : appLocalizations.connectionUpload,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                connectionRate(
                  available
                      ? down
                            ? sample!.down.value
                            : sample!.up.value
                      : null,
                ),
                key: ValueKey(down ? 'details-download' : 'details-upload'),
                style: context.textTheme.titleLarge?.copyWith(
                  fontFamily: 'JetBrainsMono',
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
        return LayoutBuilder(
          builder: (context, box) =>
              box.maxWidth >= 320 &&
                  MediaQuery.textScalerOf(context).scale(14) < 22
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: rate(true)),
                    const SizedBox(width: 12),
                    Expanded(child: rate(false)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [rate(true), rate(false)],
                ),
        );
      },
    );
  }
}

class _NetworkExit extends StatelessWidget {
  const _NetworkExit();

  Future<void> _copy(BuildContext context, String value) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (context.mounted) context.showNotifier(appLocalizations.copySuccess);
    } catch (_) {
      if (context.mounted) context.showSnackBar(appLocalizations.retry);
    }
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<NetworkDetectionState>(
        valueListenable: detectionState.state,
        builder: (context, state, _) {
          final info = state.ipInfo;
          final status = state.isLoading
              ? appLocalizations.checking
              : state.isStale && info != null
              ? appLocalizations.connectionStale
              : info != null
              ? appLocalizations.connectionObserved
              : appLocalizations.connectionUntested;
          final region = [
            info?.country,
            info?.province,
            if (info?.city != info?.province) info?.city,
          ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
          Widget address(String family, IpInfo? value) => _Fact(
            label: '$family ${appLocalizations.ipAddress}',
            value: value?.ip ?? appLocalizations.connectionUntested,
            trailing: value != null && !state.isIpMasked
                ? IconButton(
                    tooltip: appLocalizations.copy,
                    onPressed: () => _copy(context, value.ip),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  )
                : null,
          );
          return _DetailsCard(
            title: appLocalizations.connectionExit,
            icon: Icons.language_rounded,
            action: const NetworkDetectionActions(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  status,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.colorScheme.primary,
                  ),
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.errorMessage!,
                      style: TextStyle(color: context.colorScheme.error),
                    ),
                  ),
                if (info != null &&
                    state.ipv4 == null &&
                    state.ipv6 == null &&
                    !info.ip.contains(':') &&
                    !info.ip.contains('.'))
                  _Fact(label: appLocalizations.ipAddress, value: info.ip),
                address(
                  'IPv6',
                  state.ipv6 ?? (info?.ip.contains(':') == true ? info : null),
                ),
                address(
                  'IPv4',
                  state.ipv4 ?? (info?.ip.contains('.') == true ? info : null),
                ),
                _Fact(
                  label: appLocalizations.connectionRegion,
                  value: region.isEmpty
                      ? info?.flagCountryCode ??
                            appLocalizations.connectionZoneUnknown
                      : region,
                ),
                if (state.checkedAt != null)
                  _Fact(
                    label: appLocalizations.connectionDetectedAt,
                    value: DateFormat.yMd().add_Hms().format(
                      state.checkedAt!.toLocal(),
                    ),
                  ),
                if (info?.source != null)
                  _Fact(
                    label: appLocalizations.connectionSource,
                    value: info!.source!,
                  ),
                const SizedBox(height: 8),
                Text(
                  state.isDirect
                      ? appLocalizations.connectionDirectScope
                      : state.isDomestic
                      ? appLocalizations.connectionDomesticScope
                      : appLocalizations.connectionExitScope,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      key: const ValueKey('details-ip-refresh'),
                      onPressed: state.isLoading
                          ? detectionState.cancel
                          : detectionState.manualRefresh,
                      icon: Icon(
                        state.isLoading
                            ? Icons.close_rounded
                            : Icons.refresh_rounded,
                        size: 18,
                      ),
                      label: Text(
                        state.isLoading
                            ? appLocalizations.cancel
                            : appLocalizations.manualRefreshIp,
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('details-ip-privacy'),
                      onPressed: detectionState.toggleIpPrivacy,
                      icon: Icon(
                        state.isIpMasked
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                      ),
                      label: Text(appLocalizations.ipPrivacyProtection),
                    ),
                    TextButton.icon(
                      key: const ValueKey('details-ip-info'),
                      onPressed: info == null
                          ? null
                          : () => showDialog<void>(
                              context: context,
                              builder: (_) => NetworkIpInfoDialog(
                                info: detectionState.rawIpInfo ?? info,
                              ),
                            ),
                      icon: const Icon(Icons.info_outline_rounded, size: 18),
                      label: Text(appLocalizations.moreIpInfo),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}

class _TimezoneCard extends StatelessWidget {
  const _TimezoneCard();
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: dashboardRefreshManager.tick5s,
    builder: (context, _, _) => _content(context),
  );

  Widget _content(
    BuildContext context,
  ) => ValueListenableBuilder<NetworkDetectionState>(
    valueListenable: detectionState.state,
    builder: (context, state, _) {
      final instant = DateTime.now();
      final info = state.isStale ? null : state.ipInfo;
      final exit = connectionExitTimezone(info, instant);
      final device = instant.timeZoneOffset;
      final diff = exit == null ? null : exit.offset - device;
      return _DetailsCard(
        title: appLocalizations.connectionEnvironment,
        icon: Icons.schedule_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Fact(
              label: appLocalizations.connectionDeviceZone,
              value: '${connectionUtcOffset(device)} · ${instant.timeZoneName}',
            ),
            _Fact(
              label: appLocalizations.connectionExitZone,
              value: exit == null
                  ? appLocalizations.connectionZoneUnknown
                  : '${connectionUtcOffset(exit.offset)}${exit.estimated ? '' : ' · ${info!.timezone}'}',
            ),
            _Fact(
              label: appLocalizations.connectionZoneDifference,
              value: diff == null
                  ? appLocalizations.connectionZoneUnknown
                  : diff == Duration.zero
                  ? appLocalizations.connectionSameZone
                  : '${diff.isNegative ? '−' : '+'}${diff.inMinutes.abs() ~/ 60} h ${diff.inMinutes.abs() % 60} min',
            ),
            Text(
              exit?.estimated == true
                  ? appLocalizations.connectionOffsetEstimate
                  : appLocalizations.connectionZoneNote,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _AdvancedInfo extends ConsumerWidget {
  const _AdvancedInfo({
    required this.selection,
    required this.running,
    required this.count,
    required this.onRestart,
  });
  final ConnectionSelection selection;
  final bool running;
  final Future<({int count, DateTime at})?>? count;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dns = ref.watch(patchClashConfigProvider.select((s) => s.dns));
    final override = ref.watch(overrideDnsProvider);
    final chain = ref.watch(chainProxyConfigProvider).config;
    final warp = ref.watch(warpProvider).config;
    final total = ref.watch(totalTrafficProvider);
    final protocol = ref.watch(
      groupsProvider.select((groups) {
        for (final group in groups) {
          for (final proxy in group.all) {
            if (proxy.name == selection.leaf) return proxy.type;
          }
        }
        return '';
      }),
    );
    final chainNames = [
      ...chain.effectiveFrontHops,
      if (chain.hopMode == ChainHopMode.threeHop) chain.hop2Node,
      chain.effectiveExitNode,
    ].where((name) => name.isNotEmpty).join(' → ');
    final warpPath = switch (warp.routingMode) {
      WarpRoutingMode.direct => 'DIRECT → ${warp.proxyName}',
      WarpRoutingMode.warpOverProxy =>
        '${warp.defaultDialerProxy.isEmpty ? WarpConfig.warpHopGroupName : warp.defaultDialerProxy} → ${warp.proxyName}',
      WarpRoutingMode.proxyOverWarp => '${warp.proxyName} → ${selection.name}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selection.group.isNotEmpty)
          _Fact(label: appLocalizations.proxyGroup, value: selection.group),
        _Fact(label: appLocalizations.proxies, value: selection.name),
        if (selection.leaf.isNotEmpty && selection.leaf != selection.name)
          _Fact(
            label: appLocalizations.connectionResolvedNode,
            value: selection.leaf,
          ),
        if (protocol.isNotEmpty)
          _Fact(label: appLocalizations.protocol, value: protocol),
        _Fact(
          label: appLocalizations.delay,
          value: connectionDelayLabel(selection.delay),
        ),
        _Fact(
          label: appLocalizations.connectionDnsConfig,
          value: override
              ? '${dns.enable ? appLocalizations.connectionEnabled : appLocalizations.connectionDisabled} · ${dns.enhancedMode.name} · IPv6 ${dns.ipv6}'
              : appLocalizations.connectionProfileDns,
        ),
        if (chain.enable || warp.enable) ...[
          const SizedBox(height: 12),
          Text(
            appLocalizations.connectionKnownTopology,
            style: context.textTheme.bodySmall,
          ),
          if (chain.enable)
            _Fact(
              label: 'Chain Proxy',
              value: chainNames.isEmpty ? appLocalizations.unknown : chainNames,
            ),
          if (warp.enable) _Fact(label: 'WARP', value: warpPath),
        ],
        _Fact(
          label: 'Mihomo Core X',
          value: running
              ? appLocalizations.serviceRunning
              : appLocalizations.connectionDisabled,
        ),
        _Fact(
          label: appLocalizations.trafficUsage,
          value: running ? '↓ ${total.down.show} · ↑ ${total.up.show}' : '—',
        ),
        FutureBuilder<({int count, DateTime at})?>(
          future: count,
          builder: (context, snapshot) => _Fact(
            label: appLocalizations.connections,
            value: running && count != null && snapshot.data != null
                ? '${snapshot.data!.count} · ${DateFormat.Hms().format(snapshot.data!.at)}'
                : appLocalizations.connectionNoSnapshot,
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => showExtend(
                context,
                props: const ExtendProps(maxWidth: 1000),
                builder: (_, _) =>
                    const ConnectionsView(respectCurrentPage: false),
              ),
              icon: const Icon(Icons.swap_vert_rounded),
              label: Text(appLocalizations.connections),
            ),
            TextButton.icon(
              onPressed: () => showExtend(
                context,
                props: const ExtendProps(maxWidth: 1000),
                builder: (_, _) => const LogsView(),
              ),
              icon: const Icon(Icons.article_outlined),
              label: Text(appLocalizations.logs),
            ),
            if (running)
              OutlinedButton.icon(
                onPressed:
                    ref.watch(connectionTargetProvider) != null ||
                        ref.watch(isRestartingCoreProvider)
                    ? null
                    : onRestart,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(appLocalizations.restartCore),
              ),
          ],
        ),
      ],
    );
  }
}

/// Shares the dashboard's pinned services and results; opening the details
/// sheet never starts a new scan or changes the connection health verdict.
class _ServiceChecks extends ConsumerWidget {
  const _ServiceChecks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = ref.watch(
      appSettingProvider.select((s) => s.pinnedMediaPlatforms),
    );
    final platforms = (pinned.isEmpty ? defaultPinnedMediaPlatforms : pinned)
        .take(4)
        .toList();
    final colorful = ref.watch(
      appSettingProvider.select((s) => s.mediaUnlockColorfulIcons),
    );
    final running = ref.watch(runTimeProvider.select((s) => s != null));
    final scheme = context.colorScheme;
    return ValueListenableBuilder<MediaUnlockState>(
      valueListenable: mediaUnlockState.state,
      builder: (context, state, _) {
        final testing = platforms.any(state.testingPlatforms.contains);
        final heading = Semantics(
          header: true,
          child: Text(
            appLocalizations.mediaUnlock,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        );
        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const ValueKey('details-services-refresh'),
              visualDensity: VisualDensity.standard,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              tooltip: appLocalizations.connectionRefresh,
              onPressed: testing
                  ? null
                  : () =>
                        mediaUnlockState.checkPlatforms(platforms, force: true),
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
            IconButton(
              key: const ValueKey('details-services-more'),
              visualDensity: VisualDensity.standard,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              tooltip: appLocalizations.mediaUnlockDetails,
              onPressed: () => showExtend(
                context,
                builder: (_, type) => MediaUnlockPage(type: type),
              ),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        );
        return Column(
          key: const ValueKey('details-service-checks'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, bounds) =>
                  bounds.maxWidth < 320 &&
                      MediaQuery.textScalerOf(context).scale(14) > 20
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heading,
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: actions,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: heading),
                        actions,
                      ],
                    ),
            ),
            const SizedBox(height: 4),
            LayoutBuilder(
              builder: (context, bounds) {
                final columns =
                    bounds.maxWidth >= 350 &&
                        MediaQuery.textScalerOf(context).scale(14) <= 18
                    ? 2
                    : 1;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final platform in platforms)
                      SizedBox(
                        width: (bounds.maxWidth - (columns - 1) * 10) / columns,
                        child: _ServiceResult(
                          platform: platform,
                          result: state.results[platform],
                          testing: state.testingPlatforms.contains(platform),
                          colorful: colorful,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            if (state.lastChecked != null)
              Text(
                '${appLocalizations.connectionDetectedAt} · ${DateFormat.Hms().format(state.lastChecked!)}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            Text(
              running
                  ? appLocalizations.connectionExitScope
                  : appLocalizations.connectionDirectScope,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ServiceResult extends StatelessWidget {
  const _ServiceResult({
    required this.platform,
    required this.result,
    required this.testing,
    required this.colorful,
  });

  final MediaPlatform platform;
  final MediaUnlockResult? result;
  final bool testing;
  final bool colorful;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final status = testing
        ? MediaUnlockStatus.testing
        : result?.status ?? MediaUnlockStatus.unknown;
    final label = switch (status) {
      MediaUnlockStatus.unlocked =>
        platform.category == MediaCategory.streaming
            ? appLocalizations.mediaUnlocked
            : appLocalizations.unlocked,
      MediaUnlockStatus.limited =>
        platform.category == MediaCategory.streaming
            ? appLocalizations.limitedUnlock
            : appLocalizations.flagged,
      MediaUnlockStatus.flagged => appLocalizations.flagged,
      MediaUnlockStatus.blocked => appLocalizations.notUnlocked,
      MediaUnlockStatus.failed => appLocalizations.stPhaseFailed,
      MediaUnlockStatus.testing => appLocalizations.testing,
      MediaUnlockStatus.unknown => appLocalizations.connectionUntested,
    };
    final color = FluxoraStatus.colorOf(context, switch (status) {
      MediaUnlockStatus.unlocked => FluxoraStatusKind.connected,
      MediaUnlockStatus.limited ||
      MediaUnlockStatus.flagged => FluxoraStatusKind.warning,
      MediaUnlockStatus.blocked ||
      MediaUnlockStatus.failed => FluxoraStatusKind.error,
      MediaUnlockStatus.testing => FluxoraStatusKind.connecting,
      MediaUnlockStatus.unknown => FluxoraStatusKind.unknown,
    });
    final hasResult =
        !testing &&
        result != null &&
        status != MediaUnlockStatus.testing &&
        status != MediaUnlockStatus.unknown &&
        status != MediaUnlockStatus.failed;
    final region = hasResult ? utils.normalizeRegion(result?.region ?? '') : '';
    Widget icon = SvgPicture.asset(
      'assets/images/platforms/${platform.name}.svg',
      width: 20,
      height: 20,
      colorFilter: platform.isMonochrome
          ? ColorFilter.mode(scheme.onSurface, BlendMode.srcIn)
          : null,
    );
    if (!platform.isMonochrome && !colorful) {
      icon = ColorFiltered(colorFilter: monochromeColorFilter, child: icon);
    }
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    final retry = IconButton(
      key: ValueKey('details-service-${platform.name}'),
      visualDensity: VisualDensity.standard,
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      tooltip: '${appLocalizations.retry} · ${platform.defaultName}',
      onPressed: testing ? null : () => mediaUnlockState.checkSingle(platform),
      icon: testing && !FluxoraMotion.ofContext(context).reduceMotion
          ? const RepaintBoundary(
              child: SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Icon(
              testing ? Icons.hourglass_top_rounded : Icons.refresh_rounded,
              size: 18,
            ),
    );
    return Container(
      padding: EdgeInsets.fromLTRB(12, largeText ? 12 : 4, 4, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(FluxoraRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(child: icon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  platform.defaultName,
                  style: context.textTheme.labelLarge,
                ),
              ),
              if (!largeText) retry,
            ],
          ),
          if (largeText) const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasResult &&
                    result!.latency != null &&
                    result!.latency! > 0)
                  Text(
                    '${result!.latency} ms',
                    style: context.textTheme.bodySmall,
                  ),
                if (region.isNotEmpty)
                  Text.rich(
                    TextSpan(
                      children: [
                        if (region.length == 2)
                          TextSpan(
                            text: '${utils.countryCodeToEmoji(region)} ',
                            style: TextStyle(
                              fontFamily: FontFamily.twEmoji.value,
                            ),
                          ),
                        TextSpan(text: region),
                      ],
                    ),
                    semanticsLabel: region,
                    style: context.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (largeText)
            Align(alignment: AlignmentDirectional.centerEnd, child: retry),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.child,
    this.title,
    this.icon,
    this.action,
    this.hero = false,
    this.padding,
  });
  final Widget child;
  final String? title;
  final IconData? icon;
  final Widget? action;
  final bool hero;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Icon(icon, size: 23, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
    return RepaintBoundary(
      child: FluxoraCard(
        padding: EdgeInsets.zero,
        filled: true,
        child: CustomPaint(
          painter: ConnectionGlass(
            scheme,
            FluxoraMaterial.of(context),
            prominent: hero,
          ),
          child: content,
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.trailing});
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: LayoutBuilder(
      builder: (context, box) {
        final vertical =
            box.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(14) > 20;
        final labelWidget = Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        );
        final valueWidget = SelectableText(
          value,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFamilyFallback: const ['JetBrainsMono'],
          ),
        );
        if (vertical) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              labelWidget,
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(child: valueWidget),
                  ?trailing,
                ],
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 4, child: labelWidget),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: Align(
                alignment: Alignment.centerRight,
                child: valueWidget,
              ),
            ),
            ?trailing,
          ],
        );
      },
    ),
  );
}
