import 'dart:io';
import 'rule_actions.dart';
import 'diagnostic_summary.dart';
import 'dart:typed_data';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_path.dart';
import 'package:fluxora/common/network_evidence_analysis.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/views/dns_queries.dart';

Uint8List? _defaultIconCache;
Future<Uint8List?>? _defaultIconFuture;

class TrackerInfoItem extends ConsumerWidget {
  final TrackerInfo trackerInfo;
  final Function(String)? onClickKeyword;
  final Widget? trailing;
  final String detailTitle;
  final int index;
  final int count;
  final bool reversed;
  final bool? active;

  const TrackerInfoItem({
    super.key,
    required this.trackerInfo,
    this.onClickKeyword,
    this.trailing,
    required this.detailTitle,
    required this.index,
    required this.count,
    this.reversed = false,
    this.active,
  });

  static double get subTitleHeight {
    final contentHeight = globalState.measure.bodySmallHeight + 20;
    return contentHeight < 48 ? 48 : contentHeight;
  }

  static double get height {
    final measure = globalState.measure;
    return measure.bodyMediumHeight +
        8 +
        8 +
        measure.bodyLargeHeight +
        subTitleHeight +
        16 * 2;
  }

  String _getSourceText(TrackerInfo trackerInfo) {
    final up = TrafficValue(value: trackerInfo.upload).toString();
    final down = TrafficValue(value: trackerInfo.download).toString();
    return [
      if (trackerInfo.metadata.network.isNotEmpty)
        trackerInfo.metadata.network.toUpperCase(),
      if (trackerInfo.progressText.isNotEmpty) trackerInfo.progressText,
      '↑ $up  ↓ $down',
    ].join(' · ');
  }

  String _compactTraffic(int bytes) =>
      bytes < 1024 ? '${bytes}B' : TrafficValue(value: bytes).shortShow;

  @override
  Widget build(BuildContext context, ref) {
    final value = ref.watch(
      patchClashConfigProvider.select(
        (state) =>
            state.findProcessMode == FindProcessMode.always && system.isAndroid,
      ),
    );
    final metadata = trackerInfo.metadata;
    final host = metadata.host.isEmpty ? metadata.destinationIP : metadata.host;
    final endpoint = metadata.destinationPort.isEmpty || host.isEmpty
        ? host
        : '${host.contains(':') && !host.startsWith('[') ? '[$host]' : host}:${metadata.destinationPort}';
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          children: [
            Expanded(
              flex: 3,
              child: Tooltip(
                message: trackerInfo.desc,
                child: Text(
                  endpoint.isEmpty ? trackerInfo.desc : endpoint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Flexible(
              flex: 2,
              child: Text(
                trackerInfo.hasKnownStart
                    ? trackerInfo.start.lastUpdateTimeDesc
                    : '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Tooltip(
          message: _getSourceText(trackerInfo),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  [
                    if (metadata.network.isNotEmpty)
                      metadata.network.toUpperCase(),
                    if (trackerInfo.progressText.isNotEmpty)
                      trackerInfo.progressText,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Flexible(
                flex: 3,
                child: Text(
                  '↑ ${_compactTraffic(trackerInfo.upload)}  ↓ ${_compactTraffic(trackerInfo.download)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final chains = trackerInfo.chains.reversed;

    final labelStyle = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final subTitle = SizedBox(
      height: subTitleHeight,
      child: Row(
        spacing: 8,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                spacing: 6,
                children: [
                  CommonChip(
                    label: trackerInfo.rule.isEmpty
                        ? (context.l10n.uiRuleUnavailable)
                        : trackerInfo.rule,
                    labelStyle: labelStyle,
                    onPressed:
                        trackerInfo.rule.isEmpty || onClickKeyword == null
                        ? null
                        : () => onClickKeyword?.call(trackerInfo.rule),
                  ),
                  if (chains.isEmpty)
                    Text(context.l10n.uiPathUnavailable, style: labelStyle),
                  for (final chain in chains)
                    CommonChip(
                      label: chain.isEmpty ? '—' : chain,
                      labelStyle: labelStyle,
                      onPressed: onClickKeyword == null || chain.isEmpty
                          ? null
                          : () => onClickKeyword!(chain),
                    ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
    final icon = value
        ? _ProcessIcon(
            process: trackerInfo.metadata.process,
            path: trackerInfo.metadata.processPath,
            onClick: onClickKeyword,
          )
        : null;
    final listItem = ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: () {
        showExtend(
          context,
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: TrackerInfoDetailView(
                trackerInfo: trackerInfo,
                detailTitle: detailTitle,
                initiallyActive: active,
              ),
              title: detailTitle,
            );
          },
        );
      },
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              ?icon,
              Flexible(child: title),
            ],
          ),
          const SizedBox(height: 8),
          subTitle,
        ],
      ),
    );
    return RepaintBoundary(
      child: ContinuousListItem(
        index: index,
        count: count,
        reversed: reversed,
        child: listItem,
      ),
    );
  }
}

Future<Uint8List?> _getPackageIcon(String process, String path) async {
  if (process.isEmpty && path.isEmpty) {
    return _getDefaultPackageIcon();
  }
  // item 6 进程图标性能: the serial queue + LRU + platform extraction live in
  // `ProcessIcon` now. A path (desktop) beats a bare name (mobile) because
  // the Windows extractor wants the file, not the name.
  final icon = await processIcon.get(path.isNotEmpty ? path : process);
  return icon ?? await _getDefaultPackageIcon();
}

Future<Uint8List?> _getDefaultPackageIcon() {
  final cachedIcon = _defaultIconCache;
  if (cachedIcon != null) {
    return Future.value(cachedIcon);
  }
  return _defaultIconFuture ??= app.getPackageIcon('').then((icon) {
    if (icon != null) {
      _defaultIconCache = icon;
    }
    _defaultIconFuture = null;
    return icon;
  });
}

class _ProcessIcon extends StatefulWidget {
  final String process;
  final String path;
  final Function(String)? onClick;

  const _ProcessIcon({required this.process, this.path = '', this.onClick});

  @override
  State<_ProcessIcon> createState() => _ProcessIconState();
}

class _ProcessIconState extends State<_ProcessIcon> {
  late Future<Uint8List?> _iconFuture;

  @override
  void initState() {
    super.initState();
    _iconFuture = _getPackageIcon(widget.process, widget.path);
  }

  @override
  void didUpdateWidget(_ProcessIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.process != widget.process || oldWidget.path != widget.path) {
      _iconFuture = _getPackageIcon(widget.process, widget.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (42 * devicePixelRatio).ceil();

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          if (widget.process.isEmpty) return;
          widget.onClick?.call(widget.process);
        },
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          width: 42,
          height: 42,
          alignment: Alignment.center,
          child: FutureBuilder<Uint8List?>(
            future: _iconFuture,
            builder: (context, snapshot) {
              final iconBytes = snapshot.data;
              if (iconBytes == null) {
                return const SizedBox(width: 42, height: 42);
              }
              return Image(
                image: ResizeImage(
                  MemoryImage(iconBytes),
                  width: cacheSize,
                  height: cacheSize,
                  allowUpscaling: false,
                ),
                width: 42,
                height: 42,
                gaplessPlayback: true,
              );
            },
          ),
        ),
      ),
    );
  }
}

class TrackerInfoDetailView extends ConsumerStatefulWidget {
  final TrackerInfo trackerInfo;
  final String detailTitle;
  final bool? initiallyActive;

  const TrackerInfoDetailView({
    super.key,
    required this.trackerInfo,
    required this.detailTitle,
    this.initiallyActive,
  });

  @override
  ConsumerState<TrackerInfoDetailView> createState() =>
      _TrackerInfoDetailViewState();
}

class _TrackerInfoDetailViewState extends ConsumerState<TrackerInfoDetailView> {
  late TrackerInfo _latest = widget.trackerInfo;
  bool _observedLive = false;

  @override
  void didUpdateWidget(TrackerInfoDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackerInfo.id != widget.trackerInfo.id) {
      _latest = widget.trackerInfo;
      _observedLive = false;
    }
  }

  String _getRuleText(TrackerInfo info) {
    final rule = info.rule.trim();
    final rulePayload = info.rulePayload.trim();
    if (rulePayload.isNotEmpty) {
      return '$rule($rulePayload)';
    }
    return rule;
  }

  String _getProgressText(TrackerInfo info) {
    final process = info.metadata.process;
    final uid = info.metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }

  bool _isIpAddress(String str) {
    return InternetAddress.tryParse(str) != null;
  }

  (String, String?)? _parseIpAndPort(String text) {
    var raw = text.trim();
    if (raw.isEmpty) return null;
    if (raw.startsWith('[') && raw.contains(']')) {
      final end = raw.indexOf(']');
      final ip = raw.substring(1, end);
      final rest = raw.substring(end + 1);
      final port = rest.startsWith(':') ? rest.substring(1) : null;
      if (_isIpAddress(ip)) return (ip, port);
    }
    if (raw.contains(':')) {
      final parts = raw.split(':');
      if (parts.length == 2 && int.tryParse(parts[1]) != null) {
        if (_isIpAddress(parts[0])) return (parts[0], parts[1]);
      }
    }
    if (_isIpAddress(raw)) return (raw, null);
    return null;
  }

  Widget _buildIpItem(
    BuildContext context, {
    required String title,
    required String ip,
    String? port,
  }) {
    final category = utils.classifyIp(ip);
    final IconData icon = switch (category) {
      IpCategory.tun => Icons.stacked_line_chart,
      IpCategory.lan => Icons.shuffle,
      IpCategory.public => Icons.search_rounded,
    };

    return _detailItem(
      title: title,
      value: Material(
        color: context.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: FluxoraRadius.compactCardAll,
        child: InkWell(
          borderRadius: FluxoraRadius.compactCardAll,
          onTap: () => showIpDetailDialog(context, ip),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FluxoraSpacing.sm,
                vertical: FluxoraSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: context.colorScheme.primary),
                  const SizedBox(width: FluxoraSpacing.sm),
                  Flexible(
                    child: Text(
                      port == null || port.isEmpty
                          ? ip
                          : '${ip.contains(':') ? '[$ip]' : ip}:$port',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.primary,
                        fontWeight: FontWeight.w600,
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

  Widget _detailItem({required String title, required Widget value}) =>
      ListItem(
        padding: const EdgeInsets.symmetric(
          horizontal: FluxoraSpacing.md,
          vertical: FluxoraSpacing.sm,
        ),
        title: LayoutBuilder(
          builder: (context, constraints) {
            final label = Text(
              title,
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            );
            if (constraints.maxWidth < 560 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.3) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FluxoraSpacing.xs,
                children: [label, value],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FluxoraSpacing.md,
              children: [
                Expanded(flex: 2, child: label),
                Expanded(flex: 3, child: value),
              ],
            );
          },
        ),
      );

  Widget _buildItem({required String title, required String desc}) =>
      _detailItem(
        title: title,
        value: EmojiText(desc, style: context.textTheme.bodyMedium),
      );

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(
      connectionsProvider.select(
        (list) => list.firstWhereOrNull((e) => e.id == widget.trackerInfo.id),
      ),
    );
    final closed = ref.watch(
      requestsProvider.select(
        (state) =>
            state.list.firstWhereOrNull((e) => e.id == widget.trackerInfo.id),
      ),
    );
    _observedLive |= live != null;
    _latest = closed ?? live ?? _latest;
    final info = _latest;

    final unknown = context.l10n.uiNotProvided;
    final isClosed =
        closed != null ||
        widget.initiallyActive == false ||
        (_observedLive && live == null);
    final status = isClosed
        ? (context.l10n.uiClosed)
        : live != null
        ? (context.l10n.uiConnectionActiveStatus)
        : (context.l10n.uiStatusUnknown);
    final groups = ref.watch(
      groupsProvider.select(
        (groups) => groups.map((group) => group.name).toSet(),
      ),
    );
    final path = ConnectionPath(info, knownGroups: groups);
    final evidence = NetworkEvidenceAnalysis.analyze(
      connection: info,
      path: path,
    );

    final remoteDestParsed = _parseIpAndPort(info.metadata.remoteDestination);

    final items = [
      _ConnectionPathCard(
        info: info,
        path: path,
        evidence: evidence,
        status: status,
        active: isClosed
            ? false
            : live != null
            ? true
            : null,
      ),
      ConnectionRuleActions(key: ValueKey(info.id), info: info),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DiagnosticSummaryButton(connection: info),
        ),
      ),
      if (info.metadata.host.isNotEmpty &&
          !_isIpAddress(info.metadata.host) &&
          isDnsQueryName(info.metadata.host))
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const ValueKey('connection-dns-query'),
              icon: const Icon(Icons.dns_outlined),
              label: Text(context.l10n.uiQueryThisDomain),
              onPressed: () => showExtend(
                context,
                builder: (_, type) => AdaptiveSheetScaffold(
                  type: type,
                  title: context.l10n.uiDNSQuery,
                  body: DnsQueriesView(initialName: info.metadata.host),
                ),
              ),
            ),
          ),
        ),
      _buildItem(
        title: context.l10n.creationTime,
        desc: info.hasKnownStart ? info.start.displayDateTime : unknown,
      ),
      _buildItem(
        title: context.l10n.progress,
        desc: _getProgressText(info).isEmpty ? unknown : _getProgressText(info),
      ),
      if (info.metadata.processPath.isNotEmpty)
        _buildItem(
          title: context.l10n.uiProcessPath,
          desc: info.metadata.processPath,
        ),
      _buildItem(
        title: context.l10n.networkType,
        desc: info.metadata.network.isEmpty
            ? unknown
            : info.metadata.network.toUpperCase(),
      ),
      _buildItem(
        title: context.l10n.rule,
        desc: _getRuleText(info).isEmpty ? unknown : _getRuleText(info),
      ),
      if (info.metadata.host.isNotEmpty)
        _isIpAddress(info.metadata.host)
            ? _buildIpItem(
                context,
                title: context.l10n.host,
                ip: info.metadata.host,
              )
            : _buildItem(title: context.l10n.host, desc: info.metadata.host),
      if (info.metadata.sourceIP.isNotEmpty)
        _buildIpItem(
          context,
          title: context.l10n.source,
          ip: info.metadata.sourceIP,
          port: info.metadata.sourcePort.isNotEmpty
              ? info.metadata.sourcePort
              : null,
        ),
      if (info.metadata.destinationIP.isNotEmpty)
        _buildIpItem(
          context,
          title: context.l10n.destination,
          ip: info.metadata.destinationIP,
          port: info.metadata.destinationPort.isNotEmpty
              ? info.metadata.destinationPort
              : null,
        ),
      _buildItem(
        title: context.l10n.upload,
        desc: TrafficValue(value: info.upload).show,
      ),
      _buildItem(
        title: context.l10n.download,
        desc: TrafficValue(value: info.download).show,
      ),
      if (!isClosed && live != null)
        _buildItem(
          title: context.l10n.realTimeSpeed,
          desc: Traffic(
            up: live.uploadSpeed,
            down: live.downloadSpeed,
          ).toString(),
        ),
      if (info.metadata.destinationGeoIP.isNotEmpty)
        _buildItem(
          title: context.l10n.destinationGeoIP,
          desc: info.metadata.destinationGeoIP.join(' '),
        ),
      if (info.metadata.destinationIPASN.isNotEmpty)
        _buildItem(
          title: context.l10n.destinationIPASN,
          desc: info.metadata.destinationIPASN,
        ),
      if (info.metadata.dnsMode != null)
        _buildItem(
          title: context.l10n.dnsMode,
          desc: info.metadata.dnsMode!.name,
        ),
      if (info.metadata.specialProxy.isNotEmpty)
        _buildItem(
          title: context.l10n.specialProxy,
          desc: info.metadata.specialProxy,
        ),
      if (info.metadata.specialRules.isNotEmpty)
        _buildItem(
          title: context.l10n.specialRules,
          desc: info.metadata.specialRules,
        ),
      if (info.metadata.remoteDestination.isNotEmpty)
        remoteDestParsed != null
            ? _buildIpItem(
                context,
                title: context.l10n.remoteDestination,
                ip: remoteDestParsed.$1,
                port: remoteDestParsed.$2,
              )
            : _buildItem(
                title: context.l10n.remoteDestination,
                desc: info.metadata.remoteDestination,
              ),
    ];
    return SafeArea(
      top: false,
      child: SelectionArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: FluxoraSpacing.md),
          itemCount: items.length,
          itemBuilder: (_, index) => items[index],
        ),
      ),
    );
  }
}

class _ConnectionPathCard extends StatelessWidget {
  const _ConnectionPathCard({
    required this.info,
    required this.path,
    required this.evidence,
    required this.status,
    required this.active,
  });

  final TrackerInfo info;
  final ConnectionPath path;
  final NetworkEvidenceAnalysis evidence;
  final String status;
  final bool? active;

  @override
  Widget build(BuildContext context) {
    final unknown = context.l10n.uiNotProvided;
    final evidenceSuggestion = _evidenceSuggestion(
      context,
      evidence.kind,
      info,
      path,
    );
    final metadata = info.metadata;
    String endpoint(String address, String port) => address.isEmpty
        ? unknown
        : port.isEmpty
        ? address
        : '${address.contains(':') ? '[$address]' : address}:$port';
    final source = [
      if (info.progressText.isNotEmpty) info.progressText,
      if (metadata.sourceIP.isNotEmpty)
        endpoint(metadata.sourceIP, metadata.sourcePort),
    ].join('\n');
    final target = [
      if (metadata.host.isNotEmpty)
        endpoint(metadata.host, metadata.destinationPort),
      if (metadata.destinationIP.isNotEmpty &&
          metadata.destinationIP != metadata.host)
        endpoint(metadata.destinationIP, metadata.destinationPort),
    ].join('\n');
    final rule = [
      info.rule,
      info.rulePayload,
    ]
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty)
        .join(' · ');
    final steps = <(IconData, String, String)>[
      (
        Icons.devices_outlined,
        context.l10n.uiApplicationSource,
        source.isEmpty ? unknown : source,
      ),
      (
        Icons.language_outlined,
        context.l10n.destination,
        target.isEmpty ? unknown : target,
      ),
      (
        Icons.rule_outlined,
        context.l10n.uiMatchedRule,
        rule.isEmpty ? unknown : rule,
      ),
      if (path.groups.isNotEmpty)
        (
          Icons.account_tree_outlined,
          context.l10n.uiGroupsMatchingCurrentDefinitions,
          path.groups.join(' → '),
        ),
      (
        path.rejected
            ? Icons.block
            : path.direct
            ? Icons.straight
            : Icons.route_outlined,
        context.l10n.uiObservedPath,
        path.observed.isEmpty
            ? unknown
            : path.observed.map((v) => v.isEmpty ? unknown : v).join(' → '),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: CommonCard(
        type: CommonCardType.plain,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.uiConnectionPath,
                    style: context.textTheme.titleMedium,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: FluxoraSpacing.xs,
                    children: [
                      Icon(
                        active == true
                            ? Icons.sensors_outlined
                            : active == false
                            ? Icons.history
                            : Icons.help_outline,
                        size: 18,
                        color: active == true
                            ? context.colorScheme.primary
                            : context.colorScheme.onSurfaceVariant,
                      ),
                      Text(
                        status,
                        key: const ValueKey('connection-status'),
                        style: context.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ],
              ),
              for (final step in steps)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        step.$1,
                        size: 20,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.$2,
                              style: context.textTheme.labelMedium?.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(step.$3, style: context.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: context.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _evidenceDescription(context, evidence.kind),
                        style: context.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              if (evidenceSuggestion != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 32),
                  child: Text(
                    evidenceSuggestion,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                path.terminal == null
                    ? (context.l10n.uiTerminalNodeUnknown)
                    : (context.l10n.uiObservedTerminal(path.terminal!)),
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.uiRecordedByCoreForThisConnectionNotA,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _evidenceDescription(
    BuildContext context,
    NetworkEvidenceKind kind,
  ) => switch (kind) {
    NetworkEvidenceKind.noConnectionEvidence =>
      context.l10n.networkEvidenceNoSnapshot,
    NetworkEvidenceKind.ruleRejected => context.l10n.networkEvidenceRejected,
    NetworkEvidenceKind.directPath => context.l10n.networkEvidenceDirect,
    NetworkEvidenceKind.chainProbeFailed =>
      context.l10n.networkEvidenceChainFailed,
    NetworkEvidenceKind.chainProbeTimeout =>
      context.l10n.networkEvidenceTimeout,
    NetworkEvidenceKind.evidenceInsufficient =>
      context.l10n.networkEvidenceInsufficient,
    NetworkEvidenceKind.pathObserved => context.l10n.networkEvidenceObserved,
  };

  String? _evidenceSuggestion(
    BuildContext context,
    NetworkEvidenceKind kind,
    TrackerInfo info,
    ConnectionPath path,
  ) => switch (kind) {
    NetworkEvidenceKind.ruleRejected when info.rule.trim().isNotEmpty =>
      context.l10n.networkEvidenceReviewRule,
    NetworkEvidenceKind.directPath => context.l10n.networkEvidenceReviewRule,
    NetworkEvidenceKind.evidenceInsufficient
        when path.observed.every((hop) => hop.trim().isEmpty) =>
      context.l10n.networkEvidenceCaptureNewRequest,
    _ => null,
  };
}
