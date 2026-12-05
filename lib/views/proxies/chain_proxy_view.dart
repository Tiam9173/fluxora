import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/models/latency_freshness.dart';
import 'package:fluxora/services/chain_probe_service.dart';
import 'package:fluxora/services/residential_ip_check_service.dart';
import 'package:fluxora/views/proxies/chain_hop_picker.dart';

Set<String>? chainNodeUniverse(Set<String> nodeNames) {
  if (nodeNames.isEmpty) {
    return null;
  }
  return nodeNames;
}

bool isFallbackCandidateStale(Set<String>? universe, String nodeName) {
  if (universe == null) {
    return false;
  }
  return !universe.contains(nodeName);
}

/// P3 — the visual state of one topology node, derived from the **real** probe
/// report (`chainProbeReportProvider`) rather than from "is the chain enabled".
///
/// A small enum plus pure resolvers below, so the mapping is unit-testable
/// without a widget harness.
enum TopologySegmentState {
  /// The report says this node's own hop probed healthy.
  healthy,

  /// The report says this node's hop failed / timed out, or `failureHop` names
  /// it. Always a **confirmed** per-hop signal — a whole-chain failure alone
  /// never marks a specific hop.
  failed,

  /// A probe is in flight.
  checking,

  /// A report exists but carries no usable result for this node.
  unknown,

  /// No usable report at all: never probed, chain disabled, or report stale.
  notProbed,
}

/// P3 — resolves one topology node's state from the real probe report.
///
/// Matching is by **node name first**: the report's hop order and the card's
/// visual order are separate concerns, and an incomplete chain can leave a node
/// unprobed. Only when the report carries **no hop list at all** (a
/// topology-level rejection) does the resolver fall back to [hopIndex], which
/// the caller derives from the **current** hop mode.
///
/// `failureHop` is the authoritative failure signal — `chain_probe_service.dart`
/// sets it to the index of the hop whose own probe failed — so it outranks a
/// per-hop status.
///
/// Staleness reuses the project's frozen freshness bound
/// ([LatencyFreshness.degradedMaxAge], 30 min) instead of inventing a second
/// policy: an older report is no longer evidence of anything.
TopologySegmentState resolveTopologySegmentState({
  required String nodeName,
  required int hopIndex,
  required ChainProbeReport? report,
  DateTime? now,
}) {
  if (report == null) return TopologySegmentState.notProbed;

  final DateTime effectiveNow = now ?? DateTime.now();
  if (effectiveNow.difference(report.timestamp) >
      LatencyFreshness.degradedMaxAge) {
    return TopologySegmentState.notProbed;
  }

  if (report.isCancelled ||
      report.healthStatus == ChainHealthStatus.cancelled) {
    return TopologySegmentState.unknown;
  }

  final int? failureHop = report.failureHop;
  final String trimmed = nodeName.trim();

  if (trimmed.isNotEmpty) {
    for (final HopProbeState hop in report.hops) {
      if (hop.nodeName.trim() != trimmed) continue;
      if (failureHop != null && hop.hopIndex == failureHop) {
        return TopologySegmentState.failed;
      }
      if (hop.status == HopProbeStatus.checking) {
        return TopologySegmentState.checking;
      }
      if (hop.healthStatus == ChainHealthStatus.failed ||
          hop.healthStatus == ChainHealthStatus.unavailable) {
        return TopologySegmentState.failed;
      }
      // `degraded` means the transport is established (only the exit-IP lookup
      // failed — see `chain_probe_service.dart`), so the hop itself is usable.
      if (hop.healthStatus == ChainHealthStatus.healthy ||
          hop.healthStatus == ChainHealthStatus.degraded) {
        return TopologySegmentState.healthy;
      }
      return TopologySegmentState.unknown;
    }
  }

  // No hop entry matched by name. Only a **topology-level rejection** (an empty
  // hop list) still names the offending hop through `failureHop`; with a
  // populated list an unmatched name simply means "no evidence for this node",
  // which must not be turned into a fabricated failure.
  if (report.hops.isEmpty) {
    if (failureHop != null && failureHop == hopIndex) {
      return TopologySegmentState.failed;
    }
    if (report.healthStatus == ChainHealthStatus.checking) {
      return TopologySegmentState.checking;
    }
  }
  return TopologySegmentState.unknown;
}

/// P3 — the flow state of the segment between two topology nodes.
///
/// A segment is as bad as its worst probed end: error wins, then "checking",
/// then "healthy". When neither end has evidence the segment stays neutral
/// (`idle`) — it is never green.
FluxoraFlowState topologySegmentFlow(
  TopologySegmentState a,
  TopologySegmentState b,
) {
  final Set<TopologySegmentState> states = {a, b};
  if (states.contains(TopologySegmentState.failed)) {
    return FluxoraFlowState.error;
  }
  if (states.contains(TopologySegmentState.checking)) {
    return FluxoraFlowState.connecting;
  }
  if (states.contains(TopologySegmentState.healthy)) {
    return FluxoraFlowState.connected;
  }
  return FluxoraFlowState.idle;
}

/// B3 — whether [config] is driven by the `hop1Node`/`hop2Node`/`hop3Node`
/// fields, and so has to pass [ChainTopologyValidator] before it is written.
///
/// A two-hop config with no `hop2Node` is the landing-proxy chain, which the
/// validator does not model: it requires `hop2` to be non-empty, so validating
/// it would report `EMPTY_HOP` for the working production configuration.
bool usesHopFieldChain(ChainProxyConfig config) =>
    config.hopMode == ChainHopMode.threeHop ||
    config.hop2Node.trim().isNotEmpty;

/// B3 — whether the config claims three hops but has not had both of them
/// chosen yet.
///
/// This drives the topology card's "三跳链路未完整" warning, and it is why an
/// `EMPTY_HOP` from the validator is treated as work in progress rather than a
/// rejected node (see [hopChainValidationError]).
bool isThreeHopIncomplete(ChainProxyConfig config) =>
    config.hopMode == ChainHopMode.threeHop &&
    (config.hop2Node.trim().isEmpty || config.hop3Node.trim().isEmpty);

/// B3 — the validator errors that mean `ChainProxyConfig.applyToClashConfig`
/// would drop the chain instead of generating it.
///
/// `EMPTY_HOP` is deliberately absent: the two hop rows are filled one at a
/// time, so the first pick always leaves the other hop empty, and blocking that
/// would deadlock the pickers. An incomplete chain is surfaced by
/// [isThreeHopIncomplete] instead, so it is never read as a finished three-hop.
const Set<String> _blockingHopErrorCodes = {
  'DUPLICATE_HOP',
  'SELF_REFERENCE',
  'NODE_NOT_FOUND',
  'CIRCULAR_DEPENDENCY',
};

/// B3 — the pre-write gate for a hop configuration.
///
/// Returns the message to show the user, or `null` when [candidate] may be
/// applied. Pure on purpose (no manager, no `BuildContext`) so the decision can
/// be pinned by tests, like [isFallbackCandidateStale] above.
///
/// `ChainProxyConfig.applyToClashConfig` silently injects nothing when a hop
/// node is missing from the proxy map, and it is never handed an
/// `availableProxyNames` list, so it cannot report that itself. Checking here,
/// against the same node set the picker offers, is what stops the UI from
/// saving a chain that never got generated.
///
/// [availableProxyNames] `null` means the node set could not be read: the
/// structural checks still run, but availability is left unverified, so a
/// `null` result must not be read as "verified".
String? hopChainValidationError(
  ChainProxyConfig candidate,
  List<String>? availableProxyNames,
) {
  if (!usesHopFieldChain(candidate)) return null;

  final result = ChainTopologyValidator.validate(
    mode: candidate.hopMode,
    hop1: candidate.effectiveHop1,
    hop2: candidate.hop2Node,
    hop3: candidate.hopMode == ChainHopMode.threeHop
        ? candidate.hop3Node
        : null,
    availableProxyNames: availableProxyNames,
    dedicatedGroupName: candidate.dedicatedGroupName,
  );
  if (result.isValid) return null;

  return _blockingHopErrorCodes.contains(result.errorCode)
      ? result.message
      : null;
}

class ChainProxyView extends ConsumerStatefulWidget {
  const ChainProxyView({super.key});

  @override
  ConsumerState<ChainProxyView> createState() => _ChainProxyViewState();
}

class _ChainProxyViewState extends ConsumerState<ChainProxyView> {
  bool _isGuideExpanded = false;

  /// 住宅 IP 体检的结果与进行状态。只读检测，不改任何配置。
  ResidentialIpCheckResult? _ipCheckResult;
  bool _ipChecking = false;

  /// 「诊断信息」展开状态：探针报失败时，用户最需要看的就是它。
  bool _isDiagnosticsExpanded = false;

  @override
  void initState() {
    super.initState();
    chainProxyManager.init();
  }

  Future<void> _applyChange(Future<void> Function() change) async {
    try {
      await change();
    } catch (error) {
      if (mounted) {
        context.showSnackBar(
          chainProxyManager.configError ?? error.formatError,
        );
      }
    }
  }

  void _showQuickImportDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _QuickImportDialog(
        onImport: (proxies) async {
          final added = await chainProxyManager.addLandingProxies(proxies);
          if (!mounted) return;
          // Report what actually landed: names must be unique, so a repeated
          // import is skipped rather than written twice.
          context.showSnackBar(
            added == proxies.length
                ? appLocalizations.importSuccessCount(added)
                : appLocalizations.duplicateNodeSkipped,
          );
        },
      ),
    );
  }

  void _showEditProxyDialog([LandingProxy? existing]) {
    showDialog(
      context: context,
      builder: (ctx) => _EditLandingProxyDialog(
        proxy: existing,
        onSave: (proxy) async {
          final ok = existing == null
              ? await chainProxyManager.addLandingProxies([proxy]) > 0
              : await chainProxyManager.updateLandingProxy(proxy);
          if (!ok) throw FormatException(appLocalizations.duplicateNodeSkipped);
        },
      ),
    );
  }

  int _selectedFilter = 0; // 0: 全部, 1: 仅可用, 2: 异常/未测

  void _testAll() {
    final testUrl = globalState.config.appSetting.testUrl;
    chainProxyManager.testAllDelays(testUrl);
    // 节点延迟和"每一跳的延迟"是两份数据：上面那行刷的是按节点的延迟，
    // 而前置/落地行显示的是链路探针报告里的 hop 延迟。不触发探针的话，
    // 点了按钮只有节点列表在变，hop 上的数字永远停在旧值——看起来就像
    // "测延迟没有效果"。
    chainProxyManager.probeCurrentChain();
  }

  void _checkAllHealth() {
    chainProxyManager.checkAllProxiesHealth();
  }

  void _clearInvalidProxies() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassAlertDialog(
        title: Text(appLocalizations.clearInvalidProxies),
        content: Text(appLocalizations.confirmClearInvalid),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(appLocalizations.confirm),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final count = await chainProxyManager.clearInvalidProxies();
      if (!mounted) return;
      if (count > 0) {
        context.showSnackBar(appLocalizations.clearedInvalidCount(count));
      } else {
        context.showSnackBar(appLocalizations.noInvalidProxies);
      }
    }
  }

  void _showHealthReportDialog(LandingProxy proxy) {
    showDialog(
      context: context,
      builder: (ctx) => _ProxyHealthReportDialog(
        proxy: proxy,
        defaultHop: ref
            .read(chainProxyConfigProvider)
            .config
            .defaultDialerProxy,
      ),
    );
  }

  List<LandingProxy> _filterProxies(List<LandingProxy> list) {
    if (_selectedFilter == 1) {
      return list.where((p) {
        final report = chainProxyManager.getHealthReport(p.id);
        return report != null && report.status == HealthStatus.healthy;
      }).toList();
    } else if (_selectedFilter == 2) {
      return list.where((p) {
        final report = chainProxyManager.getHealthReport(p.id);
        return report == null ||
            report.status == HealthStatus.error ||
            report.status == HealthStatus.untested;
      }).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final manager = ref.watch(chainProxyConfigProvider);
    final config = manager.config;
    // 前置跳板链（至少一跳）。出口不在此列，它由落地节点决定。
    final frontHops = config.effectiveFrontHops;
    // 列表为空就是"跟随主选择"，但这一行必须仍然显示，否则用户点不进去。
    final hopsForUi = frontHops.isEmpty ? const <String>[''] : frontHops;
    final landingProxies = config.landingProxies;
    final filteredProxies = _filterProxies(landingProxies);

    final healthyCount = landingProxies.where((p) {
      final r = chainProxyManager.getHealthReport(p.id);
      return r != null && r.status == HealthStatus.healthy;
    }).length;

    final errorCount = landingProxies.where((p) {
      final r = chainProxyManager.getHealthReport(p.id);
      return r == null ||
          r.status == HealthStatus.error ||
          r.status == HealthStatus.untested;
    }).length;

    // The two filter chips carry a state icon (healthy / error), so they read
    // the brightness-aware semantic roles rather than `Colors.green` /
    // `Colors.redAccent`, which measure only 2.6–3.0:1 on the light page.
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: FluxoraSpacing.lg,
          vertical: FluxoraSpacing.md,
        ),
        children: [
          if (manager.isApplying) const LinearProgressIndicator(),
          if (manager.configError case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: FluxoraSpacing.md),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: context.colorScheme.error),
                ),
              ),
            ),
          // 0. Dynamic Topology Visualization Card
          _buildTopologyCard(context, config, landingProxies),
          const SizedBox(height: FluxoraSpacing.md),

          // 0b. 诊断信息：探针失败时能直接看到"它到底测了什么"。
          // 面向开发排障，普通用户不需要；开「开发者模式」才显示。
          if (ref.watch(appSettingProvider.select((s) => s.developerMode)) &&
              manager.lastProbeReport != null) ...[
            _buildProbeDiagnostics(context, config, manager.lastProbeReport!),
            const SizedBox(height: FluxoraSpacing.md),
          ],

          // 1. Master enable card
          CommonCard(
            type: CommonCardType.filled,
            child: Column(
              children: [
                ListItem(
                  leading: const Icon(Icons.alt_route_rounded, size: 28),
                  title: Text(
                    appLocalizations.enableChainProxy,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(appLocalizations.enableChainProxyDesc),
                  trailing: Switch(
                    value: config.enable,
                    onChanged: manager.isApplying || !manager.isInitialized
                        ? null
                        : (val) async {
                            if (val) {
                              final hasActive = landingProxies.any(
                                (p) => p.enable,
                              );
                              if (!hasActive) {
                                HapticFeedback.heavyImpact();
                                context.showSnackBar(
                                  appLocalizations.chainNeedLanding,
                                );
                                return;
                              }
                              HapticFeedback.lightImpact();
                              bool selected;
                              try {
                                selected = await chainProxyManager.setEnable(
                                  true,
                                );
                              } catch (error) {
                                commonPrint.log(
                                  'ChainProxyView: enable failed: $error',
                                );
                                if (context.mounted) {
                                  context.showSnackBar(
                                    chainProxyManager.configError ??
                                        appLocalizations.chainFailed,
                                  );
                                }
                                return;
                              }
                              // RC.10-A — probe once right after the chain turns on.
                              // Fire-and-forget on purpose: a failed probe must not
                              // roll the enable state back, and the UI must not block
                              // on a multi-second probe before confirming. The
                              // manager has no re-entrancy guard of its own, so skip
                              // when a probe is already running.
                              if (selected &&
                                  !chainProxyManager.isProbingChain) {
                                chainProxyManager.probeCurrentChain().then(
                                  (_) {},
                                  onError: (Object error) {
                                    commonPrint.log(
                                      'ChainProxyView: probe after enable failed: $error',
                                    );
                                  },
                                );
                              }
                              if (context.mounted) {
                                // "Enabled" and "actually routing" are different
                                // states: the config + core applied, but the live
                                // selector did not move. Do not merge the two.
                                context.showSnackBar(
                                  selected
                                      ? appLocalizations.chainEnabled
                                      : appLocalizations.chainFailed,
                                );
                              }
                            } else {
                              HapticFeedback.lightImpact();
                              try {
                                await chainProxyManager.setEnable(false);
                              } catch (error) {
                                commonPrint.log(
                                  'ChainProxyView: disable failed: $error',
                                );
                                if (context.mounted) {
                                  context.showSnackBar(
                                    appLocalizations.chainFailed,
                                  );
                                }
                              }
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: FluxoraSpacing.md),

          // 1c. 住宅 IP 体检
          _buildResidentialIpCheckCard(context, config),
          const SizedBox(height: FluxoraSpacing.md),

          // 2. Default Hop & Integration settings
          CommonCard(
            type: CommonCardType.filled,
            child: Column(
              children: [
                // 前置跳板可以有多跳，每跳单独选节点。出口不在这里：它由
                // 落地节点决定，所以增删中间跳不会改变最终出口。
                // 第 0 行无条件渲染：`frontHops` 为空正是"跟随主选择"的表示，
                // 按长度循环会让整行消失，用户就再也点不进去改。
                for (var i = 0; i < hopsForUi.length; i++)
                  ListItem(
                    leading: Icon(
                      i == 0 ? Icons.hub_outlined : Icons.swap_horiz_rounded,
                    ),
                    // 第 1 跳保留原名，后续按顺序叫中转节点 1、2、3…
                    title: Text(
                      i == 0
                          ? appLocalizations.defaultDialerProxy
                          : appLocalizations.chainRelayIndex('$i'),
                    ),
                    subtitle: Text(
                      hopsForUi[i].isEmpty
                          ? appLocalizations.followMainSelector
                          : hopsForUi[i],
                      style: TextStyle(
                        color: context.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 只剩一跳时不允许删除：空链路等于把代理页的选择直接
                        // 接给落地节点，那是一个不同的配置，不该由误触产生。
                        if (frontHops.length > 1)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            tooltip: appLocalizations.chainDeleteHop,
                            onPressed: manager.isApplying
                                ? null
                                : () => _applyChange(
                                    () => chainProxyManager.removeFrontHopAt(i),
                                  ),
                          ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () {
                      showChainHopPicker(
                        context: context,
                        title: i == 0
                            ? appLocalizations.defaultDialerProxy
                            : appLocalizations.chainRelayIndex('$i'),
                        allowFollowMain: i == 0 && hopsForUi.length == 1,
                        selectedName: hopsForUi[i],
                        excludeNames: {
                          ...hopsForUi.where((h) => h != hopsForUi[i]),
                          config.dedicatedGroupName,
                          '✈️ 链式跳板',
                        },
                        onSelect: (hop) =>
                            chainProxyManager.setFrontHopAt(i, hop),
                      );
                    },
                  ),
                ListItem(
                  leading: const Icon(Icons.add_circle_outline),
                  title: Text(appLocalizations.chainAddRelay),
                  subtitle: Text(appLocalizations.chainAddRelayDesc),
                  onTap: () {
                    showChainHopPicker(
                      context: context,
                      title: appLocalizations.chainAddRelay,
                      allowFollowMain: false,
                      excludeNames: {
                        ...frontHops,
                        config.dedicatedGroupName,
                        '✈️ 链式跳板',
                      },
                      onSelect: (hop) => chainProxyManager.addFrontHop(hop),
                    );
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingRow(
                  icon: Icons.layers_outlined,
                  title: appLocalizations.dedicatedGroup,
                  description: appLocalizations.dedicatedGroupDesc,
                  value: config.createDedicatedGroup,
                  onChanged: (val) =>
                      chainProxyManager.setCreateDedicatedGroup(val),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingRow(
                  icon: Icons.input_outlined,
                  title: appLocalizations.autoInjectGroups,
                  description: appLocalizations.autoInjectGroupsDesc,
                  value: config.autoInjectGroups,
                  onChanged: (val) =>
                      chainProxyManager.setAutoInjectGroups(val),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingRow(
                  icon: Icons.security,
                  iconColor: Colors.blueAccent,
                  title: appLocalizations.preventWebRtcLeak,
                  description: appLocalizations.preventWebRtcLeakDesc,
                  value: config.preventWebRtcLeak,
                  onChanged: (val) =>
                      chainProxyManager.setPreventWebRtcLeak(val),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingRow(
                  icon: Icons.dns_outlined,
                  iconColor: Colors.blueAccent,
                  title: appLocalizations.preventDnsLeak,
                  description: appLocalizations.preventDnsLeakDesc,
                  value: config.preventDnsLeak,
                  onChanged: (val) => chainProxyManager.setPreventDnsLeak(val),
                ),
              ],
            ),
          ),
          const SizedBox(height: FluxoraSpacing.md),
          _buildFingerprintGuideCard(context),
          const SizedBox(height: FluxoraSpacing.lg),

          // 3. Section Header for Landing Proxies with Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // P1: Expanded so a long localized title ellipsises instead of
              // pushing the trailing action buttons off-screen on a narrow phone.
              Expanded(
                child: Text(
                  '${appLocalizations.landingProxies} (${landingProxies.length})',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: FluxoraSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (landingProxies.isNotEmpty) ...[
                    IconButton(
                      icon: manager.isBatchHealthChecking
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.health_and_safety,
                              color: Colors.green,
                            ),
                      tooltip: appLocalizations.healthCheckAll,
                      onPressed: manager.isBatchHealthChecking
                          ? null
                          : _checkAllHealth,
                    ),
                    IconButton(
                      icon: const Icon(Icons.cleaning_services_outlined),
                      tooltip: appLocalizations.clearInvalidProxies,
                      onPressed: _clearInvalidProxies,
                    ),
                    IconButton(
                      icon: const Icon(Icons.bolt, color: Colors.amber),
                      tooltip: appLocalizations.testAll,
                      onPressed: _testAll,
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Icons.content_paste_go),
                    tooltip: appLocalizations.quickImport,
                    onPressed: _showQuickImportDialog,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: appLocalizations.addLandingProxy,
                    onPressed: () => _showEditProxyDialog(),
                  ),
                ],
              ),
            ],
          ),

          // Batch Checking Progress Banner
          if (manager.isBatchHealthChecking) ...[
            const SizedBox(height: FluxoraSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: manager.batchCheckTotal > 0
                    ? manager.batchCheckCompleted / manager.batchCheckTotal
                    : null,
              ),
            ),
            const SizedBox(height: FluxoraSpacing.xs),
            Text(
              appLocalizations.batchCheckingProgress(
                manager.batchCheckCompleted,
                manager.batchCheckTotal,
              ),
              style: TextStyle(
                fontSize: 12,
                color: context.colorScheme.primary,
              ),
            ),
          ],

          // Filter Segmented Chips (All / Healthy / Error)
          if (landingProxies.isNotEmpty) ...[
            const SizedBox(height: FluxoraSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text(
                      '${appLocalizations.filterAll} (${landingProxies.length})',
                    ),
                    selected: _selectedFilter == 0,
                    onSelected: (_) => setState(() => _selectedFilter = 0),
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  FilterChip(
                    avatar: Icon(
                      Icons.check_circle,
                      size: 14,
                      color: statusColors.success,
                    ),
                    label: Text(
                      '${appLocalizations.filterHealthy} ($healthyCount)',
                    ),
                    selected: _selectedFilter == 1,
                    onSelected: (_) => setState(() => _selectedFilter = 1),
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  FilterChip(
                    avatar: Icon(
                      Icons.error_outline,
                      size: 14,
                      color: statusColors.error,
                    ),
                    label: Text(
                      '${appLocalizations.filterError} ($errorCount)',
                    ),
                    selected: _selectedFilter == 2,
                    onSelected: (_) => setState(() => _selectedFilter = 2),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: FluxoraSpacing.sm),

          // 4. Landing Proxies List or Empty State
          if (landingProxies.isEmpty)
            CommonCard(
              type: CommonCardType.filled,
              child: FluxoraEmptyState(
                icon: Icons.alt_route_rounded,
                title: appLocalizations.chainNoResidential,
                description: appLocalizations.emptyLandingTip,
                action: Wrap(
                  spacing: FluxoraSpacing.md,
                  runSpacing: FluxoraSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      icon: const Icon(Icons.content_paste_go, size: 18),
                      label: Text(appLocalizations.quickImport),
                      onPressed: _showQuickImportDialog,
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(appLocalizations.addLandingProxy),
                      onPressed: () => _showEditProxyDialog(),
                    ),
                  ],
                ),
              ),
            )
          else if (filteredProxies.isEmpty)
            CommonCard(
              type: CommonCardType.filled,
              child: FluxoraEmptyState(
                compact: true,
                icon: Icons.filter_list_off_outlined,
                title: appLocalizations.chainNoMatch,
                action: TextButton.icon(
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(appLocalizations.chainResetFilter),
                  onPressed: () => setState(() => _selectedFilter = 0),
                ),
              ),
            )
          else
            for (final proxy in filteredProxies)
              Padding(
                padding: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
                child: _LandingProxyCard(
                  proxy: proxy,
                  defaultHop: config.defaultDialerProxy,
                  onEdit: () => _showEditProxyDialog(proxy),
                  onDelete: () => _applyChange(
                    () => chainProxyManager.deleteLandingProxy(proxy.id),
                  ),
                  onToggle: (val) => _applyChange(
                    () => chainProxyManager.toggleLandingProxy(proxy.id, val),
                  ),
                  onTest: () {
                    final testUrl = globalState.config.appSetting.testUrl;
                    chainProxyManager.testProxyDelay(proxy, testUrl);
                  },
                  onCheckHealth: () =>
                      chainProxyManager.checkProxyHealth(proxy),
                  onShowReport: () => _showHealthReportDialog(proxy),
                ),
              ),
        ],
      ),
    );
  }

  /// 探针的诊断信息。
  ///
  /// 只回答一个问题：**这次探测用的是哪套拓扑、出口算的是谁**。住宅 IP 在
  /// 别处能用、这里报失败时，先看这几行和实际配置对不对得上，再谈改逻辑。
  Widget _buildProbeDiagnostics(
    BuildContext context,
    ChainProxyConfig config,
    ChainProbeReport report,
  ) {
    final scheme = context.colorScheme;
    final hops = config.effectiveFrontHops;
    final exitName = config.effectiveExitNode;
    final exitSource =
        config.hop2Node.isNotEmpty &&
            config.landingProxies.any((p) => p.name == config.hop2Node)
        ? 'hop2Node'
        : '落地列表';
    final exitHop = report.hops
        .where((h) => h.role == HopRole.finalExit)
        .firstOrNull;
    final failed = report.hops
        .where((h) => h.errorMessage != null && h.errorMessage!.isNotEmpty)
        .toList();

    final rows = <(String, String)>[
      ('模式', config.hopMode.label),
      (
        '前置跳板',
        hops.isEmpty ? appLocalizations.followMainSelector : hops.join(' → '),
      ),
      ('落地出口', exitName.isEmpty ? '—' : '$exitName（来源：$exitSource）'),
      (
        '检测目标',
        globalState.config.appSetting.testUrl.isEmpty
            ? '默认 204'
            : globalState.config.appSetting.testUrl,
      ),
      ('出口 IP', exitHop?.observedPublicIp?.ip ?? '未取得'),
      for (final hop in failed) ('失败跳', '${hop.nodeName}：${hop.errorMessage}'),
    ];

    return CommonCard(
      type: CommonCardType.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListItem(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(appLocalizations.chainDiagnostics),
            subtitle: Text(
              failed.isEmpty
                  ? appLocalizations.chainDiagnosticsOk
                  : appLocalizations.chainDiagnosticsFailed,
            ),
            trailing: Icon(
              _isDiagnosticsExpanded
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
            ),
            onTap: () => setState(
              () => _isDiagnosticsExpanded = !_isDiagnosticsExpanded,
            ),
          ),
          if (_isDiagnosticsExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (label, value) in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 72,
                            child: Text(
                              label,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Expanded(
                            child: SelectableText(
                              value,
                              style: context.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 住宅 IP 体检：验账号密码 + 看真实出口。
  ///
  /// 和链路探针分开：探针测的是"这条链路的延迟与健康"，而这里回答的是
  /// "我买的这个住宅 IP 到底能不能用、出口是不是它"。
  Widget _buildResidentialIpCheckCard(
    BuildContext context,
    ChainProxyConfig config,
  ) {
    final result = _ipCheckResult;
    final landing = config.landingProxies.where((p) => p.enable).firstOrNull;
    final scheme = context.colorScheme;

    return CommonCard(
      type: CommonCardType.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListItem(
            leading: const Icon(Icons.fingerprint),
            title: Text(appLocalizations.residentialIpCheck),
            subtitle: Text(appLocalizations.residentialIpCheckDesc),
            trailing: const SizedBox.shrink(),
          ),
          if (landing == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                appLocalizations.chainNeedLanding,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FluxoraSpacing.lg,
              ),
              child: Text(
                '${landing.name} · ${landing.server}:${landing.port}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (result != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    Icon(
                      result.isUsable
                          ? Icons.check_circle
                          : Icons.error_outline,
                      size: 18,
                      color: result.isUsable ? scheme.primary : scheme.error,
                    ),
                    const SizedBox(width: FluxoraSpacing.sm),
                    Expanded(
                      child: Text(
                        [
                          result.message,
                          if (result.exitIp != null) result.exitIp!,
                          if (result.country != null) result.country!,
                          if (result.latencyMs != null) '${result.latencyMs}ms',
                        ].join(' · '),
                        style: context.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _ipChecking
                          ? null
                          : () => _runResidentialIpCheck(landing),
                      child: Text(appLocalizations.residentialIpCheckDirect),
                    ),
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _ipChecking
                          ? null
                          : () =>
                                _runResidentialIpCheck(landing, viaChain: true),
                      icon: _ipChecking
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.alt_route, size: 18),
                      label: Text(
                        _ipChecking
                            ? appLocalizations.residentialIpChecking
                            : appLocalizations.residentialIpCheckViaChain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _runResidentialIpCheck(
    LandingProxy landing, {
    bool viaChain = false,
  }) async {
    setState(() {
      _ipChecking = true;
      _ipCheckResult = null;
    });
    const service = ResidentialIpCheckService();
    // 经链路必须用**本次会话实际生效**的 mixed 端口：端口被占用时会避让，
    // 读配置里的原始值会连到一个没人监听的端口。
    final result = viaChain
        ? await service.checkThroughMixedPort(
            mixedPort: globalState.appController.effectiveMixedPort,
          )
        : await service.check(landing);
    if (!mounted) return;
    setState(() {
      _ipChecking = false;
      _ipCheckResult = result;
    });
  }

  /// item 3-B — one hop's own probe outcome.
  ///
  /// `HopProbeState` has always carried this hop's latency, error, diagnostic tip
  /// and IP-observation reason; the topology card above was colour-only, so none
  /// of it reached the user. The entry hop is what the chain view was missing.
  Widget _buildHopDetailRow(BuildContext context, HopProbeState hop) {
    final scheme = context.colorScheme;
    final roleLabel = switch (hop.role) {
      HopRole.hop1Entry => appLocalizations.roleEntry,
      HopRole.hop2Relay => appLocalizations.roleRelay,
      _ => appLocalizations.roleExit,
    };
    final failed =
        hop.healthStatus == ChainHealthStatus.failed ||
        hop.healthStatus == ChainHealthStatus.unavailable;
    final color = failed ? scheme.error : scheme.onSurface;
    final errorMessage = hop.errorMessage;
    final diagnosticTip = hop.diagnosticTip;
    final ipStatusReason = hop.ipStatusReason;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                failed ? Icons.error_outline : Icons.check_circle_outline,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$roleLabel · ${hop.nodeName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(color: color),
                ),
              ),
              const SizedBox(width: 6),
              // A missing measurement stays `unknown` — never a fabricated 0.
              Text(
                hop.latencyMs == null
                    ? appLocalizations.unknown
                    : '${hop.latencyMs}ms',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (errorMessage != null && errorMessage.isNotEmpty)
            _buildHopNote(context, errorMessage, scheme.error),
          if (diagnosticTip != null && diagnosticTip.isNotEmpty)
            _buildHopNote(context, diagnosticTip, scheme.onSurfaceVariant),
          if (ipStatusReason != null && ipStatusReason.isNotEmpty)
            _buildHopNote(context, ipStatusReason, scheme.onSurfaceVariant),
        ],
      ),
    );
  }

  Widget _buildHopNote(BuildContext context, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, left: 20),
      child: Text(
        text,
        style: context.textTheme.bodySmall?.copyWith(
          color: color,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildTopologyCard(
    BuildContext context,
    ChainProxyConfig config,
    List<LandingProxy> landingProxies,
  ) {
    final topologyHops = config.effectiveFrontHops.isEmpty
        ? const <String>['']
        : config.effectiveFrontHops;
    final isReady = config.enable && landingProxies.any((p) => p.enable);
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    final neutral = context.colorScheme.onSurfaceVariant;
    // B3: three hops insert a relay between the dialer and the exit. The exit
    // node is `ChainProxyConfig.effectiveExitNode` — hop3Node in three-hop mode,
    // hop2Node / the active landing proxy in two-hop mode. That is the node the
    // probe actually measured, so label and probed status agree.
    final exitName = config.effectiveExitNode.trim();
    final exitLabel = exitName.isEmpty
        ? appLocalizations.chainHopNotSelected
        : exitName;

    // P3: per-node state comes from the REAL probe report — never from "the
    // chain is enabled". When the chain is off nothing is probed, so every
    // segment is forced to `notProbed` instead of showing a stale green.
    final lastReport = ref.watch(chainProbeReportProvider);
    final ChainProbeReport? probeReport =
        config.enable &&
            lastReport != null &&
            !lastReport.isCancelled &&
            DateTime.now().difference(lastReport.timestamp) <=
                LatencyFreshness.degradedMaxAge
        ? lastReport
        : null;

    TopologySegmentState probedState(String name, int hopIndex) {
      if (!config.enable) return TopologySegmentState.notProbed;
      if (name.trim().isEmpty) return TopologySegmentState.notProbed;
      return resolveTopologySegmentState(
        nodeName: name,
        hopIndex: hopIndex,
        report: probeReport,
      );
    }

    final TopologySegmentState entryState = probedState(
      config.effectiveHop1,
      1,
    );

    // 落地是 hops 里的**最后一跳**，索引 = 前置跳数 + 1。
    //
    // 这里以前写死 `isThreeHop ? 3 : 2`，但中转现在存在 frontHops 里、hopMode
    // 未必是 threeHop —— 于是落地被算到"第二跳"，取到的是中转的探测结果，
    // 拓扑图上落地就跟着中转一起变绿，和明细里"落地握手失败"对不上。
    final TopologySegmentState exitState = probedState(
      exitName,
      topologyHops.length + 1,
    );
    // item 2 — the two edge nodes used to be pinned to `notProbed`, so the
    // client→hop and landing→target segments never reacted to a probe at all.
    // Neither edge is a chain hop, so nothing probes it directly; the honest
    // derivation is that the device side is usable exactly when the first hop
    // carrying it is, and the target is reachable exactly when the landing hop
    // is. A confirmed hop failure therefore shows up on the matching edge too,
    // instead of the card contradicting itself.
    /// Per-hop state for the topology row. Hop 0 is the probed entry; the rest
    /// are looked up by name so a chain with several front hops renders them
    /// all instead of collapsing them into one node.
    TopologySegmentState hopStateAt(int index) {
      if (index <= 0) return entryState;
      final hops = topologyHops;
      if (index >= hops.length) return exitState;
      return probedState(hops[index], index + 1);
    }

    final TopologySegmentState clientState = _edgeStateFrom(entryState);
    final TopologySegmentState targetState = _edgeStateFrom(exitState);

    // P3: an explicit per-hop summary, so a coloured row is never read as an
    // end-to-end availability proof — the probe measures each hop on its own.
    final List<({String label, String name, TopologySegmentState state})>
    probedSegments = [
      // 每一跳都单独列出，中转跳不再隐形。第一跳沿用原标签，后续按顺序叫
      // 中转节点 1、2、3，与上方设置里的命名保持一致。
      for (var i = 0; i < topologyHops.length; i++)
        (
          label: i == 0
              ? appLocalizations.topologyHop
              : appLocalizations.chainRelayIndex('$i'),
          name: topologyHops[i].isEmpty
              ? appLocalizations.followMainSelector
              : topologyHops[i],
          state: i == 0
              ? entryState
              : probedState(
                  topologyHops[i].isEmpty
                      ? appLocalizations.followMainSelector
                      : topologyHops[i],
                  i + 1,
                ),
        ),
      (
        label: appLocalizations.topologyLanding,
        name: exitName,
        state: exitState,
      ),
    ];

    // 横幅必须和下方明细同源。
    //
    // 明细渲染的是 `probeReport.hops`，而这里以前扫的是 `probedSegments`——
    // 两套索引一旦错位，就会把"落地握手失败"报成"中转探测失败"，界面上中转
    // 明明是绿的却被标红。现在统一从 hops 推导。
    ({String label, String name, TopologySegmentState state})? failedSegment;
    final reportHops = probeReport?.hops ?? const <HopProbeState>[];
    for (var i = 0; i < reportHops.length; i++) {
      final hop = reportHops[i];
      final broken =
          hop.status == HopProbeStatus.failed ||
          hop.status == HopProbeStatus.timeout ||
          hop.status == HopProbeStatus.unavailable;
      if (!broken) continue;
      failedSegment = (
        label: i == 0
            ? appLocalizations.topologyHop
            : (i == reportHops.length - 1
                  ? appLocalizations.topologyLanding
                  : appLocalizations.chainRelayIndex('$i')),
        name: hop.nodeName,
        state: TopologySegmentState.failed,
      );
      break;
    }
    final bool anyChecking = probedSegments.any(
      (s) => s.state == TopologySegmentState.checking,
    );
    final bool allHealthy = probedSegments.every(
      (s) => s.state == TopologySegmentState.healthy,
    );
    final bool noEvidence = probedSegments.every(
      (s) =>
          s.state == TopologySegmentState.notProbed ||
          s.state == TopologySegmentState.unknown,
    );

    String? probeNoticeText;
    IconData probeNoticeIcon = Icons.info_outline;
    Color probeNoticeColor = context.colorScheme.onSurfaceVariant;
    if (config.enable) {
      if (failedSegment != null) {
        probeNoticeText =
            '${failedSegment.label}（${failedSegment.name}）探测失败，该段链路不可用';
        probeNoticeIcon = Icons.error_outline;
        probeNoticeColor = context.colorScheme.error;
      } else if (anyChecking) {
        probeNoticeText = appLocalizations.chainProbing;
        probeNoticeIcon = Icons.sync;
        probeNoticeColor = context.colorScheme.primary;
      } else if (noEvidence) {
        probeNoticeText = appLocalizations.chainNotProbed;
      } else if (allHealthy) {
        probeNoticeText = appLocalizations.chainProbePassed;
        probeNoticeIcon = Icons.check_circle_outline;
        probeNoticeColor = context.colorScheme.primary;
      } else {
        probeNoticeText = appLocalizations.chainPartialProbe;
      }
    }

    return CommonCard(
      type: CommonCardType.filled,
      child: Padding(
        padding: const EdgeInsets.all(FluxoraSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // P1: the title sub-row is wrapped in Expanded (and the title in
                // Flexible) so the trailing probe button / status chip keep their
                // intrinsic width on a narrow phone instead of overflowing.
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.hub_rounded,
                        size: 20,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Flexible(
                        child: Text(
                          appLocalizations.chainTopology,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: FluxoraFontSize.section,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.sm),
                _buildChainProbeButton(context),
                const SizedBox(width: FluxoraSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isReady
                        ? statusColors.success.withValues(alpha: 0.15)
                        : context.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(FluxoraRadius.md),
                    border: Border.all(
                      color: isReady
                          ? statusColors.success.withValues(alpha: 0.5)
                          : context.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isReady ? statusColors.success : neutral,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isReady
                            ? appLocalizations.chainReady
                            : appLocalizations.chainDisabled,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isReady ? statusColors.success : neutral,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                borderRadius: BorderRadius.circular(FluxoraRadius.md),
                border: Border.all(
                  color: context.colorScheme.outlineVariant.withValues(
                    alpha: 0.4,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTopologyNode(
                      icon: Icons.devices_rounded,
                      title: appLocalizations.topologyClient,
                      subtitle: appLocalizations.chainDeviceSide,
                      state: clientState,
                    ),
                    for (var i = 0; i < topologyHops.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FluxoraSpacing.xs,
                        ),
                        child: FluxoraFlowIndicator(
                          animate: false,
                          state: topologySegmentFlow(
                            i == 0 ? clientState : hopStateAt(i - 1),
                            hopStateAt(i),
                          ),
                          width: 36,
                          height: 12,
                        ),
                      ),
                      _buildTopologyNode(
                        icon: i == 0
                            ? Icons.alt_route_rounded
                            : Icons.swap_horiz_rounded,
                        title: i == 0
                            ? appLocalizations.topologyHop
                            : appLocalizations.chainRelayIndex('$i'),
                        subtitle: topologyHops[i].isEmpty
                            ? appLocalizations.followMainSelector
                            : topologyHops[i],
                        state: hopStateAt(i),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FluxoraSpacing.xs,
                      ),
                      child: FluxoraFlowIndicator(
                        animate: false,
                        state: topologySegmentFlow(
                          hopStateAt(topologyHops.length - 1),
                          exitState,
                        ),
                        width: 36,
                        height: 12,
                      ),
                    ),
                    _buildTopologyNode(
                      icon: Icons.flight_land_rounded,
                      title: appLocalizations.topologyLanding,
                      subtitle: exitLabel,
                      state: exitState,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FluxoraSpacing.xs,
                      ),
                      child: FluxoraFlowIndicator(
                        animate: false,
                        state: topologySegmentFlow(exitState, targetState),
                        width: 36,
                        height: 12,
                      ),
                    ),
                    _buildTopologyNode(
                      icon: Icons.public_rounded,
                      title: appLocalizations.topologyTarget,
                      subtitle: appLocalizations.chainTargetNet,
                      state: targetState,
                    ),
                  ],
                ),
              ),
            ),
            // P3: the real per-hop probe outcome, stated in words. The colours
            // above carry the same information, but a legend keeps "probed
            // healthy" from being read as "the whole chain is proven usable".
            if (probeNoticeText != null) ...[
              const SizedBox(height: FluxoraSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(probeNoticeIcon, size: 14, color: probeNoticeColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      probeNoticeText,
                      style: TextStyle(fontSize: 11, color: probeNoticeColor),
                    ),
                  ),
                ],
              ),
            ],
            // item 3-B — per-hop detail.
            //
            // The topology above is colour-only, so the numbers behind it were
            // unreachable: `HopProbeState` already carries each hop's own
            // latency, error, diagnostic tip and IP-observation reason. This
            // surfaces them, entry hop first — the observability the chain view
            // was missing. A missing measurement renders as `unknown`, never as
            // a fabricated value.
            if (config.enable &&
                probeReport != null &&
                probeReport.hops.isNotEmpty) ...[
              const SizedBox(height: 6),
              // 明细默认收起：拓扑图已经给出结论，逐跳数字按需展开。
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  initiallyExpanded: false,
                  tilePadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: const Icon(Icons.fact_check_outlined, size: 16),
                  title: Text(
                    appLocalizations.chainProbeResult,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    for (final hop in probeReport.hops)
                      _buildHopDetailRow(context, hop),
                  ],
                ),
              ),
            ],
            // B3: an incomplete three-hop chain generates no shadow nodes at
            // all, so say so here rather than letting the card read as ready.
            if (isThreeHopIncomplete(config)) ...[
              const SizedBox(height: FluxoraSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  // Tinted from `error`, not `errorContainer`: the container is
                  // a dark tone in dark mode, so at 30–40% it darkens the card
                  // instead of tinting it (≈1.03:1 — invisible). See the status
                  // note in `fluxora_colors.dart`.
                  color: context.colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                  border: Border.all(
                    color: context.colorScheme.error.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: context.colorScheme.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        appLocalizations.chainHopIncomplete,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: false,
                tilePadding: EdgeInsets.zero,
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: const Icon(Icons.info_outline, size: 16),
                title: Text(
                  appLocalizations.chainHelpTitle,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: EdgeInsets.only(top: FluxoraSpacing.xs),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appLocalizations.chainHelpHop,
                          style: TextStyle(fontSize: 11, height: 1.4),
                        ),
                        SizedBox(height: FluxoraSpacing.xs),
                        Text(
                          appLocalizations.chainProtocolWarning,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.4,
                            color: context.colorScheme.error,
                          ),
                        ),
                        SizedBox(height: FluxoraSpacing.xs),
                        Text(
                          '• 落地节点 (Landing)：经由跳板中继后发起网络连接的出口节点，向目标端呈现该出口节点网络特征。',
                          style: TextStyle(fontSize: 11, height: 1.4),
                        ),
                        SizedBox(height: FluxoraSpacing.xs),
                        Text(
                          appLocalizations.chainHelpMultiHop,
                          style: TextStyle(fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// P3 — one topology node, coloured by its **real** probed state.
  ///
  /// `healthy` / `checking` keep the card's existing accent (「正常：保持现有配色」),
  /// a confirmed failure is red, and `unknown` / `notProbed` stay neutral — an
  /// unproven segment must never read as green.
  /// RC.10-A — the manual chain probe button, placed just left of the
  /// "已就绪" badge inside the topology card header.
  ///
  /// Reuses the existing probe state ([isProbingChainProvider]) so the button
  /// can never drift from what the card renders, and calls the real
  /// [ChainProxyManager.probeCurrentChain]. The manager has no re-entrancy
  /// guard, so the button is disabled while a probe runs.
  Widget _buildChainProbeButton(BuildContext context) {
    final isProbing = ref.watch(isProbingChainProvider);
    return IconButton(
      icon: isProbing
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.radar_rounded, size: 20),
      tooltip: appLocalizations.chainProbeNow,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: isProbing
          ? null
          : () {
              chainProxyManager.probeCurrentChain().then(
                (_) {},
                onError: (Object error) {
                  commonPrint.log(
                    'ChainProxyView: manual chain probe failed: $error',
                  );
                },
              );
            },
    );
  }

  /// item 2 — an edge node (device / target) mirrors the hop that carries it.
  ///
  /// Only a **confirmed** hop result is inherited: `checking` / `unknown` /
  /// `notProbed` all stay neutral, because the edge itself was never measured
  /// and a spinner on the device side would claim a probe that is not happening
  /// there.
  TopologySegmentState _edgeStateFrom(TopologySegmentState hopState) {
    return switch (hopState) {
      TopologySegmentState.healthy => TopologySegmentState.healthy,
      TopologySegmentState.failed => TopologySegmentState.failed,
      _ => TopologySegmentState.notProbed,
    };
  }

  /// A switch row that shows only the feature name.
  ///
  /// The explanation used to sit under every title, which made four settings
  /// read as a wall of text before the user had decided to care. Tapping the row
  /// now shows it, and the row itself stays scannable.
  Widget _settingRow({
    required IconData icon,
    Color? iconColor,
    required String title,
    required String description,
    required bool value,
    required Future<void> Function(bool) onChanged,
  }) {
    return ListItem(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged:
            chainProxyManager.isApplying || !chainProxyManager.isInitialized
            ? null
            : (value) => _applyChange(() => onChanged(value)),
      ),
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => GlassAlertDialog(
          title: Text(title),
          content: Text(description, style: const TextStyle(fontSize: 13)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(appLocalizations.confirm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopologyNode({
    required IconData icon,
    required String title,
    required String subtitle,
    required TopologySegmentState state,
  }) {
    return _TopologyNode(
      icon: icon,
      title: title,
      subtitle: subtitle,
      state: state,
    );
  }

  Widget _buildFingerprintGuideCard(BuildContext context) {
    final now = DateTime.now();
    final offsetHours = now.timeZoneOffset.inHours;
    final offsetMinutes = (now.timeZoneOffset.inMinutes % 60).abs();
    final offsetStr =
        'UTC${offsetHours >= 0 ? '+$offsetHours' : '$offsetHours'}'
        '${offsetMinutes > 0 ? ':${offsetMinutes.toString().padLeft(2, '0')}' : ''}';
    final tzName = now.timeZoneName.isNotEmpty ? ' (${now.timeZoneName})' : '';
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    // The timezone row reports a fact, not a state, so it reads as ordinary body
    // text rather than borrowing a status colour.
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return CommonCard(
      type: CommonCardType.filled,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _isGuideExpanded,
          onExpansionChanged: (expanded) {
            setState(() {
              _isGuideExpanded = expanded;
            });
          },
          tilePadding: const EdgeInsets.symmetric(
            horizontal: FluxoraSpacing.lg,
            vertical: FluxoraSpacing.xs,
          ),
          leading: const Icon(Icons.fingerprint, color: Colors.teal, size: 28),
          title: Text(
            appLocalizations.chainFingerprintGuide,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Text(
            appLocalizations.chainTzAdvice,
            style: TextStyle(
              fontSize: 12,
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(FluxoraSpacing.md),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                      border: Border.all(
                        color: context.colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 16, color: onSurface),
                            const SizedBox(width: FluxoraSpacing.sm),
                            Text(
                              appLocalizations.chainTz,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '$offsetStr$tzName',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 16,
                              color: statusColors.success,
                            ),
                            const SizedBox(width: FluxoraSpacing.sm),
                            Text(
                              appLocalizations.chainWebrtcProtect,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                appLocalizations.chainStunBlocked,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: statusColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                  Text(
                    appLocalizations.chainTzWhy,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColors.warning,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1. 产生原因：网页端（如 ToDetect/Pixelscan）通过前端 JavaScript 读取操作系统的实际时区并与住宅 IP 地理时区对比。若住宅 IP 在美国加州 (America/Los_Angeles, UTC-8)，而手机设置为北京时间 (UTC+8)，网页端将标红提示“时区不一致”。\n'
                    '2. 手机端养号建议：前往手机「设置 -> 日期与时间」，关闭“自动设置”，将时区修改为落地 IP 对应时区（如「美国/洛杉矶」），系统语言设为 en-US。\n'
                    '3. 电脑端养号最佳实践：强烈建议在电脑端搭配专业指纹浏览器（如 AdsPower、比特、Hubstudio），指纹浏览器将基于住宅代理 IP 自动伪装匹配系统时区、Canvas 指纹与语言，实现 100% 满分纯净养号防关联！\n'
                    '4. 适用场景：亚马逊/eBay 店铺运营、TikTok 本土小店、Facebook/Instagram 矩阵、ChatGPT/Claude/Gemini 账号防风控封禁。',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingProxyCard extends ConsumerWidget {
  final LandingProxy proxy;
  final String defaultHop;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTest;
  final VoidCallback onCheckHealth;
  final VoidCallback onShowReport;

  const _LandingProxyCard({
    required this.proxy,
    required this.defaultHop,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
    required this.onTest,
    required this.onCheckHealth,
    required this.onShowReport,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delay = ref.watch(chainProxyDelayProvider(proxy.id));
    final report = chainProxyManager.getHealthReport(proxy.id);
    final effectiveHop =
        (proxy.dialerProxy != null && proxy.dialerProxy!.isNotEmpty)
        ? proxy.dialerProxy!
        : (defaultHop.isEmpty ? appLocalizations.chainFollowMain : defaultHop);
    // All four service tags report the same thing — `isTargetAvailable` — so they
    // share one semantic role instead of four ad-hoc hues.
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);

    return CommonCard(
      type: CommonCardType.filled,
      child: Padding(
        padding: const EdgeInsets.all(FluxoraSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Protocol Tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(FluxoraRadius.badge),
                  ),
                  child: Text(
                    proxy.protocol.displayName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.sm),
                // Proxy Name
                Expanded(
                  child: Text(
                    proxy.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: FluxoraFontSize.section,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.xs),
                // Health status badge
                _buildHealthStatusBadge(context, report, delay),
                const SizedBox(width: FluxoraSpacing.xs),
                // Enable Switch
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: proxy.enable,
                    onChanged: onToggle,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Server address, port, username & service capability tags
            Row(
              children: [
                Icon(
                  Icons.dns_outlined,
                  size: 14,
                  color: context.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: FluxoraSpacing.xs),
                Flexible(
                  child: Text(
                    proxy.username.isNotEmpty
                        ? '${proxy.server}:${proxy.port} (${proxy.username})'
                        : '${proxy.server}:${proxy.port}',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (report != null &&
                    (report.status == HealthStatus.healthy ||
                        report.status == HealthStatus.warning)) ...[
                  const SizedBox(width: 6),
                  Wrap(
                    spacing: FluxoraSpacing.xs,
                    children: [
                      if (report.isTargetAvailable(TargetService.openai))
                        _buildServiceMiniTag('ChatGPT', statusColors.success),
                      if (report.isTargetAvailable(TargetService.tiktok))
                        _buildServiceMiniTag('TikTok', statusColors.success),
                      if (report.isTargetAvailable(TargetService.google))
                        _buildServiceMiniTag('Google', statusColors.success),
                      if (report.isTargetAvailable(TargetService.amazon))
                        _buildServiceMiniTag('Amazon', statusColors.success),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: FluxoraSpacing.sm),
            // Hop info, Delay badge & Action buttons
            Row(
              children: [
                // Hop chip
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(FluxoraRadius.badge),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.link, size: 13, color: Colors.blue),
                        const SizedBox(width: FluxoraSpacing.xs),
                        Flexible(
                          child: Text(
                            appLocalizations.chainDialerValue(effectiveHop),
                            style: const TextStyle(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _buildDelayBadge(context, delay),
                const SizedBox(width: FluxoraSpacing.xs),
                _buildActionButton(
                  icon: Icons.health_and_safety_outlined,
                  color: Colors.green,
                  tooltip: appLocalizations.healthCheck,
                  onPressed: onCheckHealth,
                ),
                _buildActionButton(
                  icon: Icons.analytics_outlined,
                  color: Colors.blue,
                  tooltip: appLocalizations.healthReport,
                  onPressed: onShowReport,
                ),
                _buildActionButton(
                  icon: Icons.edit_outlined,
                  color: null,
                  tooltip: appLocalizations.chainEdit,
                  onPressed: onEdit,
                ),
                _buildActionButton(
                  icon: Icons.delete_outline,
                  color: Colors.redAccent,
                  tooltip: appLocalizations.chainDelete,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color? color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, size: 18, color: color),
      tooltip: tooltip,
      onPressed: onPressed,
      padding: const EdgeInsets.all(FluxoraSpacing.xs),
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildServiceMiniTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildHealthStatusBadge(
    BuildContext context,
    ProxyHealthReport? report,
    int? delay,
  ) {
    // `FluxoraColorSet` is the brightness-aware semantic layer; the raw
    // `FluxoraColors.success` statics are brightness-agnostic and measure only
    // 2.5:1 on a light card, so they must not be used for text or icons here.
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    final neutral = context.colorScheme.onSurfaceVariant;
    if (report == null) {
      return InkWell(
        onTap: onCheckHealth,
        borderRadius: BorderRadius.circular(FluxoraRadius.badge),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(FluxoraRadius.badge),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.health_and_safety_outlined, size: 12, color: neutral),
              const SizedBox(width: 3),
              Text(
                appLocalizations.healthCheck,
                style: TextStyle(
                  fontSize: FluxoraFontSize.micro,
                  color: neutral,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (report.isTesting) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: statusColors.info.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(FluxoraRadius.badge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
            const SizedBox(width: FluxoraSpacing.xs),
            Text(
              appLocalizations.testingHealth,
              style: TextStyle(
                fontSize: FluxoraFontSize.micro,
                color: statusColors.info,
              ),
            ),
          ],
        ),
      );
    }

    final (color, text) = switch (report.status) {
      HealthStatus.healthy => (
        statusColors.success,
        '${appLocalizations.healthHealthy} ${report.minDelay ?? delay ?? ''}ms'
            .trim(),
      ),
      HealthStatus.warning => (
        statusColors.warning,
        appLocalizations.healthWarning,
      ),
      HealthStatus.error => (statusColors.error, appLocalizations.healthError),
      HealthStatus.testing => (
        statusColors.info,
        appLocalizations.testingHealth,
      ),
      HealthStatus.untested => (neutral, appLocalizations.healthUntested),
    };

    return InkWell(
      onTap: onShowReport,
      borderRadius: BorderRadius.circular(FluxoraRadius.badge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(FluxoraRadius.badge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              report.status == HealthStatus.healthy
                  ? Icons.check_circle
                  : (report.status == HealthStatus.warning
                        ? Icons.warning_amber_rounded
                        : Icons.cancel),
              size: 12,
              color: color,
            ),
            const SizedBox(width: 3),
            Text(
              text,
              style: TextStyle(
                fontSize: FluxoraFontSize.micro,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDelayBadge(BuildContext context, int? delay) {
    if (delay == 0) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (delay == null) {
      return InkWell(
        onTap: onTest,
        borderRadius: BorderRadius.circular(FluxoraRadius.badge),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt, size: 14, color: Colors.grey),
              SizedBox(width: FluxoraSpacing.xxs),
              Text(
                appLocalizations.chainSpeedTest,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    final Color color = switch (delay) {
      > 0 && < 300 => statusColors.success,
      >= 300 && < 800 => statusColors.warning,
      _ => statusColors.error,
    };

    final text = delay > 0 ? '$delay ms' : appLocalizations.chainTimeout;

    return InkWell(
      onTap: onTest,
      borderRadius: BorderRadius.circular(FluxoraRadius.badge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(FluxoraRadius.badge),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _QuickImportDialog extends StatefulWidget {
  final Future<void> Function(List<LandingProxy>) onImport;

  const _QuickImportDialog({required this.onImport});

  @override
  State<_QuickImportDialog> createState() => _QuickImportDialogState();
}

class _QuickImportDialogState extends State<_QuickImportDialog> {
  final TextEditingController _controller = TextEditingController();
  List<LandingProxy> _parsed = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
    _checkClipboardAutoPaste();
  }

  Future<void> _checkClipboardAutoPaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isNotEmpty && mounted) {
      final list = LandingProxyParser.parseText(text);
      if (list.isNotEmpty) {
        _controller.text = text;
      }
    }
  }

  void _handleTextChanged() {
    final list = LandingProxyParser.parseText(_controller.text);
    setState(() {
      _parsed = list;
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isNotEmpty) {
      _controller.text = text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassAlertDialog(
      title: Text(appLocalizations.quickImport),
      content: SizedBox(
        width: MediaQuery.of(context).size.width.clamp(0.0, 480.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    appLocalizations.quickImportDesc,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.paste, size: 16),
                  label: Text(appLocalizations.pasteFromClipboard),
                  onPressed: _pasteFromClipboard,
                ),
              ],
            ),
            const SizedBox(height: FluxoraSpacing.sm),
            TextField(
              controller: _controller,
              maxLines: 6,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: appLocalizations.inputProxyTextHint,
                hintStyle: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: FluxoraSpacing.sm),
            if (_parsed.isNotEmpty)
              Text(
                '已识别 ${_parsed.length} 个节点：${_parsed.map((e) => e.name).take(3).join(', ')}${_parsed.length > 3 ? ' 等' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.green),
              )
            else if (_controller.text.trim().isNotEmpty)
              Text(
                appLocalizations.parseNoValidNode,
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: _parsed.isEmpty || _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    await widget.onImport(_parsed);
                    if (context.mounted) Navigator.of(context).pop();
                  } catch (error) {
                    if (context.mounted) {
                      context.showSnackBar(error.formatError);
                    }
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(appLocalizations.confirm),
        ),
      ],
    );
  }
}

class _EditLandingProxyDialog extends StatefulWidget {
  final LandingProxy? proxy;
  final Future<void> Function(LandingProxy) onSave;

  const _EditLandingProxyDialog({this.proxy, required this.onSave});

  @override
  State<_EditLandingProxyDialog> createState() =>
      _EditLandingProxyDialogState();
}

class _EditLandingProxyDialogState extends State<_EditLandingProxyDialog> {
  late TextEditingController _nameController;
  late TextEditingController _serverController;
  late TextEditingController _portController;
  late TextEditingController _userController;
  late TextEditingController _passController;
  late TextEditingController _dialerController;
  ChainProxyProtocol _protocol = ChainProxyProtocol.socks5;
  bool _udp = true;
  bool _showPassword = false;
  bool _saving = false;
  bool _isTesting = false;
  DirectCheckResult? _testResult;

  @override
  void initState() {
    super.initState();
    final p = widget.proxy;
    _nameController = TextEditingController(text: p?.name ?? '');
    _serverController = TextEditingController(text: p?.server ?? '');
    _portController = TextEditingController(
      text: p?.port != null ? p!.port.toString() : '1080',
    );
    _userController = TextEditingController(text: p?.username ?? '');
    _passController = TextEditingController(text: p?.password ?? '');
    _dialerController = TextEditingController(text: p?.dialerProxy ?? '');
    _protocol = p?.protocol ?? ChainProxyProtocol.socks5;
    _udp = p?.udp ?? true;
  }

  void _testCurrentProxy() async {
    final server = _serverController.text.trim();
    final port =
        int.tryParse(_portController.text.trim()) ?? _protocol.defaultPort;
    if (server.isEmpty) {
      context.showSnackBar(appLocalizations.chainEnterServer);
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    final res = await chainProxyManager.directCheckProxy(
      server: server,
      port: port,
      protocol: _protocol,
      username: _userController.text.trim(),
      password: _passController.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _isTesting = false;
      _testResult = res;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serverController.dispose();
    _portController.dispose();
    _userController.dispose();
    _passController.dispose();
    _dialerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    return GlassAlertDialog(
      title: Text(
        widget.proxy == null
            ? appLocalizations.addLandingProxy
            : appLocalizations.chainEditLanding,
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width.clamp(0.0, 480.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: appLocalizations.nodeName,
                  hintText: appLocalizations.chainResidentialExample,
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              DropdownButtonFormField<ChainProxyProtocol>(
                initialValue: _protocol,
                decoration: InputDecoration(
                  labelText: appLocalizations.protocol,
                ),
                items: ChainProxyProtocol.values.map((proto) {
                  return DropdownMenuItem(
                    value: proto,
                    child: Text(proto.displayName),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _protocol = val;
                      if (_portController.text.isEmpty ||
                          _portController.text == '1080' ||
                          _portController.text == '8080' ||
                          _portController.text == '8388') {
                        _portController.text = val.defaultPort.toString();
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: FluxoraSpacing.md),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _serverController,
                      decoration: InputDecoration(
                        labelText: appLocalizations.serverAddress,
                        hintText: appLocalizations.chainIpOrDomain,
                      ),
                    ),
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: appLocalizations.port,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FluxoraSpacing.md),
              TextField(
                controller: _userController,
                decoration: InputDecoration(
                  labelText: appLocalizations.username,
                  hintText: appLocalizations.chainOptional,
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              TextField(
                controller: _passController,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  labelText: appLocalizations.password,
                  hintText: appLocalizations.chainOptional,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),
              TextField(
                controller: _dialerController,
                decoration: InputDecoration(
                  labelText: appLocalizations.specificDialerProxy,
                  hintText: appLocalizations.chainInheritDefault,
                ),
              ),
              const SizedBox(height: FluxoraSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(appLocalizations.udpForwarding),
                subtitle: Text(appLocalizations.udpForwardingDesc),
                value: _udp,
                onChanged: (val) => setState(() => _udp = val),
              ),
              if (_isTesting) ...[
                const SizedBox(height: FluxoraSpacing.md),
                Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: FluxoraSpacing.sm),
                    Text(
                      appLocalizations.testing,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ] else if (_testResult != null) ...[
                const SizedBox(height: FluxoraSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    // 8 % rather than 12 %: on the light dialog surface the
                    // 12 % wash pulled the 12 px result text down to 4.36–4.39:1,
                    // just under AA. Lowering the alpha moves the fill back
                    // towards the surface instead of towards the text colour.
                    color:
                        (_testResult!.isSuccess
                                ? statusColors.success
                                : (_testResult!.isAuthError
                                      ? statusColors.error
                                      : statusColors.warning))
                            .withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                    border: Border.all(
                      color:
                          (_testResult!.isSuccess
                                  ? statusColors.success
                                  : (_testResult!.isAuthError
                                        ? statusColors.error
                                        : statusColors.warning))
                              .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _testResult!.isSuccess
                            ? Icons.check_circle
                            : (_testResult!.isAuthError
                                  ? Icons.lock_clock
                                  : Icons.error_outline),
                        size: 16,
                        color: _testResult!.isSuccess
                            ? statusColors.success
                            : (_testResult!.isAuthError
                                  ? statusColors.error
                                  : statusColors.warning),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _testResult!.isSuccess
                              ? '${_testResult!.message} (${_testResult!.delay}ms)'
                              : _testResult!.message,
                          style: TextStyle(
                            fontSize: 12,
                            color: _testResult!.isSuccess
                                ? statusColors.success
                                : (_testResult!.isAuthError
                                      ? statusColors.error
                                      : statusColors.warning),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.network_check, size: 16),
          label: Text(appLocalizations.testCurrentProxy),
          onPressed: _isTesting ? null : _testCurrentProxy,
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  final server = _serverController.text.trim();
                  final port =
                      int.tryParse(_portController.text.trim()) ?? 1080;
                  if (server.isEmpty) {
                    context.showSnackBar(appLocalizations.chainEnterServerHint);
                    return;
                  }

                  final name = _nameController.text.trim().isNotEmpty
                      ? _nameController.text.trim()
                      : appLocalizations.chainResidentialIp(server, '$port');

                  final updated = LandingProxy(
                    id: widget.proxy?.id ?? utils.uuidV4,
                    name: name,
                    protocol: _protocol,
                    server: server,
                    port: port,
                    username: _userController.text.trim(),
                    password: _passController.text.trim(),
                    dialerProxy: _dialerController.text.trim(),
                    udp: _udp,
                    enable: widget.proxy?.enable ?? true,
                  );

                  setState(() => _saving = true);
                  try {
                    await widget.onSave(updated);
                    if (context.mounted) Navigator.of(context).pop();
                  } catch (error) {
                    if (context.mounted) {
                      context.showSnackBar(error.formatError);
                    }
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(appLocalizations.confirm),
        ),
      ],
    );
  }
}

/// Whether the topology node for [state] should show the pulsing halo.
///
/// Only a probe that is actually in flight pulses; every other state is static.
/// Under reduced motion (§10.5) the loop never starts at all.
bool topologyNodePulses(
  TopologySegmentState state, {
  required bool reduceMotion,
}) {
  if (reduceMotion) return false;
  return state == TopologySegmentState.checking;
}

/// Halo diameter at loop position [t] (0..1).
///
/// Grows from the icon's own 18 px to 30 px — a 1.67× growth on a decorative
/// halo, never on the content, and the growth is a fade-out so nothing ever
/// snaps. §10.4 caps *scale* changes at 1.1× on the element itself; the halo is
/// a separate layer, so this stays inside the brand's rules.
double topologyHaloDiameter(double t) => 18 + 12 * t;

/// Halo opacity at loop position [t] — fades out as it expands.
double topologyHaloOpacity(double t) => 0.20 * (1 - t);

/// item 3-B / D7 — one topology node, with the "checking" pulse.
///
/// §10.3 specifies a gentle node pulse while a probe is in flight. §10.4 forbids
/// scale changes over 1.1×, high-frequency flashing, continuous rotation and
/// decorative-only motion, so the pulse is an **expanding, fading halo behind
/// the icon** — never a transform on the content — looping at
/// [FluxoraMotion.connectingLoop]. It is informative, not decorative: it only
/// runs while this node is actually being probed.
///
/// Under reduced motion (§10.5) the loop never starts and the halo is omitted,
/// leaving the static node. State changes cross-fade through `AnimatedContainer`
/// at [FluxoraMotionSet.base] instead of snapping.
class _TopologyNode extends StatefulWidget {
  const _TopologyNode({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final TopologySegmentState state;

  @override
  State<_TopologyNode> createState() => _TopologyNodeState();
}

class _TopologyNodeState extends State<_TopologyNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: FluxoraMotion.connectingLoop,
  );

  bool get _reduceMotion => FluxoraMotion.ofContext(context).reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _TopologyNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncPulse();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _syncPulse() {
    if (_reduceMotion ||
        !TickerMode.valuesOf(context).enabled ||
        widget.state != TopologySegmentState.checking) {
      _pulse.stop();
      _pulse.value = 0;
      return;
    }
    if (!_pulse.isAnimating) {
      // `reverse: true` gives a smooth in-out breathing loop with no snap.
      _pulse.repeat(reverse: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = FluxoraMotionSet.of(reduceMotion: _reduceMotion);
    final colorScheme = context.colorScheme;
    final isFailed = widget.state == TopologySegmentState.failed;
    final isEvidence =
        widget.state == TopologySegmentState.healthy ||
        widget.state == TopologySegmentState.checking;
    final isEmphasised = isFailed || isEvidence;

    final background = isFailed
        ? colorScheme.error.withValues(alpha: 0.12)
        : isEvidence
        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
        : colorScheme.surfaceContainer;
    final borderColor = isFailed
        ? colorScheme.error.withValues(alpha: 0.6)
        : isEvidence
        ? colorScheme.primary.withValues(alpha: 0.4)
        : colorScheme.outlineVariant.withValues(alpha: 0.3);
    final accentColor = isFailed
        ? colorScheme.error
        : isEvidence
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;
    final pulsing = topologyNodePulses(
      widget.state,
      reduceMotion: motion.reduceMotion,
    );

    return AnimatedContainer(
      duration: motion.base,
      curve: motion.standard,
      constraints: const BoxConstraints(minWidth: 64, maxWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(FluxoraRadius.sm),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            height: 22,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (pulsing)
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) {
                      final t = _pulse.value;
                      final size = topologyHaloDiameter(t);
                      return Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withValues(
                            alpha: topologyHaloOpacity(t),
                          ),
                        ),
                      );
                    },
                  ),
                Icon(widget.icon, size: 18, color: accentColor),
              ],
            ),
          ),
          const SizedBox(height: FluxoraSpacing.xs),
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isEmphasised
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: FluxoraSpacing.xxs),
          Text(
            widget.subtitle,
            style: TextStyle(fontSize: 9, color: colorScheme.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// 拓扑连线：固定尺寸，滚动时不会把节点挤变形。
class _TopologyArrow extends StatelessWidget {
  const _TopologyArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: FluxoraSpacing.xs),
      child: Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
    );
  }
}

class _ProxyHealthReportDialog extends ConsumerWidget {
  final LandingProxy proxy;
  final String defaultHop;

  const _ProxyHealthReportDialog({
    required this.proxy,
    required this.defaultHop,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chainConfig = ref.watch(chainProxyConfigProvider).config;
    final report = chainProxyManager.getHealthReport(proxy.id);
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);

    return GlassAlertDialog(
      title: Row(
        children: [
          const Icon(Icons.verified_user_outlined, color: Colors.blue),
          const SizedBox(width: FluxoraSpacing.sm),
          Expanded(
            child: Text(
              appLocalizations.healthReport,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width.clamp(0.0, 480.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Topology link diagram
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    // min + 固定宽度：滚动容器里给 Row 无限宽度，spaceAround
                    // 会把节点摊到看不见的地方。
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 76,
                        child: _buildTopologyNode(
                          Icons.computer,
                          appLocalizations.topologyClient,
                          context,
                        ),
                      ),
                      // 前置跳板的每一跳都画出来，中转节点不再被吞掉。
                      for (
                        var i = 0;
                        i < chainConfig.effectiveFrontHops.length;
                        i++
                      ) ...[
                        const _TopologyArrow(),
                        SizedBox(
                          width: 96,
                          child: _buildTopologyNode(
                            i == 0 ? Icons.alt_route : Icons.swap_horiz,
                            '${chainConfig.effectiveFrontHops[i]}\n'
                            '(${i == 0 ? appLocalizations.topologyHop : appLocalizations.chainRelayIndex('$i')})',
                            context,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                      const _TopologyArrow(),
                      SizedBox(
                        width: 96,
                        child: _buildTopologyNode(
                          Icons.home_outlined,
                          '${proxy.name}\n(${appLocalizations.topologyLanding})',
                          context,
                          color: Colors.teal,
                        ),
                      ),
                      const _TopologyArrow(),
                      SizedBox(
                        width: 76,
                        child: _buildTopologyNode(
                          Icons.public,
                          appLocalizations.topologyTarget,
                          context,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: FluxoraSpacing.md),

              // 2. Health status card
              _buildOverallStatusCard(context, report),
              const SizedBox(height: FluxoraSpacing.md),

              // 3. Targets test results
              Text(
                appLocalizations.chainMainTargets,
                style: TextStyle(
                  fontSize: FluxoraFontSize.compact,
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              if (report == null || report.targets.isEmpty)
                Container(
                  padding: const EdgeInsets.all(FluxoraSpacing.lg),
                  alignment: Alignment.center,
                  child: Text(
                    '点击下方「${appLocalizations.retest}」开始体检',
                    style: TextStyle(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...report.targets.map(
                  (target) => _buildTargetRow(context, target),
                ),

              // 4. Diagnostic advice
              if (report != null && report.diagnosticTips.isNotEmpty) ...[
                const SizedBox(height: FluxoraSpacing.md),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color:
                        (report.status == HealthStatus.error
                                ? statusColors.error
                                : (report.status == HealthStatus.warning
                                      ? statusColors.warning
                                      : statusColors.info))
                            .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(FluxoraRadius.sm),
                    border: Border.all(
                      color:
                          (report.status == HealthStatus.error
                                  ? statusColors.error
                                  : (report.status == HealthStatus.warning
                                        ? statusColors.warning
                                        : statusColors.info))
                              .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 16,
                        color: report.status == HealthStatus.error
                            ? statusColors.error
                            : (report.status == HealthStatus.warning
                                  ? statusColors.warning
                                  : statusColors.info),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          report.diagnosticTips,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        FilledButton.tonalIcon(
          icon: report?.isTesting == true
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 16),
          label: Text(
            report?.isTesting == true
                ? appLocalizations.testingHealth
                : appLocalizations.retest,
          ),
          onPressed: report?.isTesting == true
              ? null
              : () => chainProxyManager.checkProxyHealth(proxy),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.confirm),
        ),
      ],
    );
  }

  Widget _buildTopologyNode(
    IconData icon,
    String text,
    BuildContext context, {
    Color? color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color ?? context.colorScheme.primary),
        const SizedBox(height: FluxoraSpacing.xxs),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildOverallStatusCard(
    BuildContext context,
    ProxyHealthReport? report,
  ) {
    if (report == null) {
      return Container(
        padding: const EdgeInsets.all(FluxoraSpacing.md),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(FluxoraRadius.sm),
        ),
        child: Row(
          children: [
            Icon(
              Icons.help_outline,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: FluxoraSpacing.sm),
            // P1: Expanded so a long localized label ellipsises rather than
            // overflowing this full-width status container.
            Expanded(
              child: Text(
                appLocalizations.healthUntested,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    final (color, icon, title) = switch (report.status) {
      HealthStatus.healthy => (
        statusColors.success,
        Icons.check_circle_outline,
        appLocalizations.healthHealthy,
      ),
      HealthStatus.warning => (
        statusColors.warning,
        Icons.warning_amber_rounded,
        appLocalizations.healthWarning,
      ),
      HealthStatus.error => (
        statusColors.error,
        Icons.error_outline,
        appLocalizations.healthError,
      ),
      HealthStatus.testing => (
        statusColors.info,
        Icons.sync,
        appLocalizations.testingHealth,
      ),
      HealthStatus.untested => (
        context.colorScheme.onSurfaceVariant,
        Icons.help_outline,
        appLocalizations.healthUntested,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(FluxoraSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FluxoraRadius.sm),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: FluxoraFontSize.section,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                if (report.minDelay != null && report.minDelay! > 0)
                  Text(
                    '响应延迟: 最优 ${report.minDelay}ms | 平均 ${report.avgDelay ?? report.minDelay}ms',
                    style: TextStyle(
                      fontSize: 11,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetRow(BuildContext context, TargetHealthResult target) {
    final isOk = target.isSuccess;
    final statusColors = FluxoraColorSet.of(Theme.of(context).brightness);
    final color = isOk ? statusColors.success : statusColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.4,
        ),
        borderRadius: BorderRadius.circular(FluxoraRadius.sm),
      ),
      child: Row(
        children: [
          Icon(
            isOk ? Icons.check_circle : Icons.cancel,
            color: color,
            size: 16,
          ),
          const SizedBox(width: FluxoraSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  target.service.label,
                  style: const TextStyle(
                    fontSize: FluxoraFontSize.compact,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  target.service.desc,
                  style: TextStyle(
                    fontSize: FluxoraFontSize.micro,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(FluxoraRadius.badge),
            ),
            child: Text(
              isOk
                  ? '${target.delay} ms'
                  : (target.error ?? appLocalizations.chainFailed),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
