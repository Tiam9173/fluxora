import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/node_cleanup.dart';
import 'package:fluxora/models/node_share_link.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';
import 'package:fluxora/views/proxies/node_details_dialog.dart';
import 'package:fluxora/views/mesh/mesh_page.dart';
import 'package:fluxora/views/profiles/profile_sync.dart';

class ProfileNodesView extends StatefulWidget {
  final Profile profile;
  final NodeQualityHistory? qualityHistory;

  const ProfileNodesView({
    super.key,
    required this.profile,
    this.qualityHistory,
  });

  /// Test-only override for the per-node latency map that [_sortedProxies]
  /// reads.
  ///
  /// `null` keeps the real behaviour (the private `_delays`, filled only by
  /// `_testProxy`). An **empty map is a valid override** meaning "no node has
  /// been measured" — it must not be read as "not enabled".
  ///
  /// It exists because `_delays` is written only from `clashCore.getDelay`,
  /// which cannot answer without a live core, so a positive latency could
  /// otherwise never be exercised by a widget test. Production never sets it.
  @visibleForTesting
  static Map<String, int?>? delaysOverrideForTest;

  /// Test-only override for the proxy list that `_loadProxies` would otherwise
  /// read from the profile YAML.
  ///
  /// `_loadProxies` parses that YAML through `compute` (a background isolate),
  /// which never completes inside a widget test's fake-async zone — so without
  /// this the page would stay empty and its sort could not be exercised at all.
  /// Production never sets it.
  @visibleForTesting
  static List<Map<String, dynamic>>? proxiesOverrideForTest;

  @visibleForTesting
  static void Function(int proxyCount)? sortedProxiesRecomputedForTest;

  @visibleForTesting
  static Map<String, dynamic>? runtimeConfigOverrideForTest;

  @visibleForTesting
  static bool legacyDelayProjectionInvalidationForTest = false;

  @visibleForTesting
  static void Function(int groupMemberships)? testUrlGroupIndexBuiltForTest;

  @visibleForTesting
  static Future<List<Map<String, dynamic>>> Function(String)?
  parseImportOverrideForTest;

  @override
  State<ProfileNodesView> createState() => _ProfileNodesViewState();
}

enum _NodeSortMode { original, name, protocol, delay }

typedef _RuntimeProxyIndex = ({
  Map<String, MapEntry<dynamic, dynamic>> byName,
  Map<String, List<MapEntry<dynamic, dynamic>>> byEndpoint,
});
typedef _SourceNodeIndex = Map<String, List<Map<String, dynamic>>>;

class _ProfileNodesViewState extends State<ProfileNodesView> {
  late Profile _profile;
  List<Map<String, dynamic>> _proxies = [];
  List<String> _protocols = [];
  final Map<Map<String, dynamic>, ProfileNode> _sources = Map.identity();
  Set<String> _ambiguousNames = {};
  Set<String> _references = {};
  final _failures = <String, ({String target, String url, int count})>{};
  String? _loadError;
  int _loadGeneration = 0;
  int _importGeneration = 0;
  final _measuredNames = <String, String>{};

  /// 同名节点按订阅来源分开，导出和测速不会串用另一个 Provider。
  bool _exportMode = false;
  final Set<(String?, String)> _selected = {};
  bool _isLoading = true;
  final Map<String, int?> _delays = {};
  Object? _sortedProxiesCacheKey;
  List<Map<String, dynamic>> _sortedProxiesCache = const [];
  List<Group>? _testUrlGroups;
  String? _testUrlGroupPreference;
  final Map<String, Group> _testUrlGroupByProxyName = {};
  int _delayRevision = 0;
  _NodeSortMode _sortMode = _NodeSortMode.original;
  bool _batchTesting = false;
  bool _cancelBatch = false;
  int _batchDone = 0;
  int _batchTotal = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _protocolFilter;
  bool _onlyFailed = false;

  // Only delay sort and "only failed" include this revision in the cache key.
  void _delayResultsChanged() {
    _delayRevision++;
    if (ProfileNodesView.legacyDelayProjectionInvalidationForTest) {
      _sortedProxiesCacheKey = null;
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    _cancelBatch = true;
    _testUrlGroupByProxyName.clear();
    _testUrlGroups = null;
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadProxies();
  }

  @override
  void didUpdateWidget(covariant ProfileNodesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.id != oldWidget.profile.id) {
      _profile = widget.profile;
      _loadProxies();
    }
  }

  Future<void> _loadProxies() async {
    final generation = ++_loadGeneration;
    setState(() {
      _isLoading = true;
      _loadError = null;
      _cancelBatch = true;
      _failures.clear();
      _measuredNames.clear();
      _delays.removeWhere((_, delay) => delay == 0);
      _delayResultsChanged();
    });
    try {
      final override = ProfileNodesView.proxiesOverrideForTest;
      var references = <String>{};
      final nodes = override == null
          ? await ManualProxyHelper.getProfileNodes(
              _profile,
              onReferences: (names) => references = names,
            )
          : [for (final config in override) ProfileNode(config)];
      if (!mounted || generation != _loadGeneration) return;
      final names = {for (final node in nodes) node.name};
      final keys = nodes.map((node) => node.key).toSet();
      final proxies = nodes.map((node) => node.config).toList();
      final protocols = {
        for (final proxy in proxies)
          if (proxy['type'] is String) (proxy['type'] as String).toUpperCase(),
      }.toList()..sort();
      final seen = <String>{};
      final ambiguous = <String>{};
      for (final node in nodes) {
        if (node.storedOnly) continue;
        if (!seen.add(node.name)) ambiguous.add(node.name);
      }
      setState(() {
        _proxies = proxies;
        _protocols = protocols;
        _sources
          ..clear()
          ..addEntries(nodes.map((node) => MapEntry(node.config, node)));
        _delays.removeWhere(
          (name, _) => !names.contains(name) || ambiguous.contains(name),
        );
        _delayResultsChanged();
        _ambiguousNames = ambiguous;
        _references = references;
        _selected.removeWhere((key) => !keys.contains(key));
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadError = redactDiagnosticText(error.formatError);
        _isLoading = false;
      });
    }
  }

  ProfileNode _source(Map<String, dynamic> proxy) =>
      _sources[proxy] ?? ProfileNode(proxy);

  Future<void> _handleDeleteProxy(ProfileNode node) async {
    final generation = _loadGeneration;
    final confirm = await globalState.showMessage(
      title: appLocalizations.confirmDelete,
      message: TextSpan(text: appLocalizations.confirmDeleteNodeMsg(node.name)),
    );
    if (confirm != true || !mounted || generation != _loadGeneration) return;
    await _deleteNames({node.name}, source: node);
  }

  Future<void> _showBatchImportDialog() async {
    final controller = TextEditingController();
    final savingImport = ValueNotifier(false);
    var inputRevision = 0;
    var observedInput = controller.text;
    var dialogClosed = false;
    int? pendingLoadGeneration;
    int? pendingImportGeneration;
    controller.addListener(() {
      if (controller.text != observedInput) {
        inputRevision++;
        observedInput = controller.text;
      }
    });
    ModalRoute<dynamic>? dialogRoute;
    try {
      await showDialog(
        context: context,
        builder: (ctx) {
          dialogRoute = ModalRoute.of(ctx);
          return GlassAlertDialog(
            title: Row(
              children: [
                const Icon(Icons.link_rounded, color: Colors.blueAccent),
                const SizedBox(width: FluxoraSpacing.sm),
                // item 4 — unwrapped this dialog title overflowed by 32 px at
                // 320 dp and 72 px at 280 dp under the 1.4x text scale.
                Flexible(
                  child: Text(
                    appLocalizations.batchImportShareLinks,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 480,
              // RC.7: this content is taller than a small window (the protocol
              // list plus an 8-line input) and `AlertDialog` does not scroll its
              // content, so it used to overflow by up to 497 px. Same treatment as
              // `_ManualNodeFormDialog` below.
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${appLocalizations.batchImportSupportHint}\n'
                      // Share-link schemes are listed only when the parser
                      // can reconstruct their proxy fields without loss.
                      'vmess://, vless://, ss://, ssr://, trojan://, hy2://, hysteria://, tuic://, '
                      'wireguard://, snell://, mierus://, anytls://, ssh://, socks5://, http://, direct://',
                      style: TextStyle(
                        fontSize: 12,
                        // Secondary hint copy: the theme's muted foreground rather
                        // than a fixed grey that ignores both brightnesses.
                        color: ctx.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: FluxoraSpacing.md),
                    TextField(
                      controller: controller,
                      maxLines: 8,
                      decoration: InputDecoration(
                        hintText: appLocalizations.batchImportPasteHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: FluxoraSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Icons.paste_rounded, size: 16),
                        label: Text(appLocalizations.pasteFromClipboard),
                        onPressed: () async {
                          final data = await Clipboard.getData(
                            Clipboard.kTextPlain,
                          );
                          if (ctx.mounted && data?.text != null) {
                            controller.text = data!.text!;
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              ValueListenableBuilder<bool>(
                valueListenable: savingImport,
                builder: (context, saving, _) => TextButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: Text(appLocalizations.cancel),
                ),
              ),
              FilledButton(
                onPressed: () async {
                  if (_isLoading) return;
                  final text = controller.text.trim();
                  if (text.isEmpty) return;
                  final generation = _loadGeneration;
                  final importGeneration = ++_importGeneration;
                  pendingLoadGeneration = generation;
                  pendingImportGeneration = importGeneration;
                  final profile = _profile;
                  final revision = inputRevision;
                  final activeProfileId = globalState.config.currentProfileId;
                  final activeAggregateId =
                      globalState.config.currentAggregate?.id;
                  bool stillCurrent() =>
                      mounted &&
                      !dialogClosed &&
                      ctx.mounted &&
                      dialogRoute?.isCurrent == true &&
                      generation == _loadGeneration &&
                      importGeneration == _importGeneration &&
                      _profile.id == profile.id &&
                      inputRevision == revision &&
                      globalState.config.currentProfileId == activeProfileId &&
                      globalState.config.currentAggregate?.id ==
                          activeAggregateId;
                  setState(() => _isLoading = true);
                  try {
                    final override =
                        ProfileNodesView.parseImportOverrideForTest;
                    final prepared = override == null
                        ? await ManualProxyHelper.prepareImport(text)
                        : (
                            proxies: await override(text),
                            unsupported:
                                ManualProxyHelper.containsUnsupportedLinks(
                                  text,
                                ),
                          );
                    if (!stillCurrent()) return;
                    final parsedList = prepared.proxies;
                    if (prepared.unsupported ||
                        (override != null &&
                            parsedList.any(
                              ManualProxyHelper.unsupportedStandalone,
                            ))) {
                      if (ctx.mounted) {
                        ctx.showSnackBar(
                          appLocalizations.nodeStandaloneUnsupported,
                        );
                      }
                      return;
                    }
                    if (parsedList.isEmpty) {
                      if (ctx.mounted) {
                        ctx.showSnackBar(
                          appLocalizations.batchImportParseFailed,
                        );
                      }
                      return;
                    }
                    savingImport.value = true;
                    final updated =
                        await ManualProxyHelper.addOrUpdateProxiesToProfile(
                          profile,
                          parsedList,
                          stillCurrent: () async => stillCurrent(),
                        );
                    if (!stillCurrent()) return;
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    setState(() => _profile = updated);
                    await _loadProxies();
                    if (mounted) {
                      context.showNotifier(
                        appLocalizations.batchImportSuccess(parsedList.length),
                      );
                    }
                    if (globalState.config.currentProfileId == _profile.id) {
                      globalState.appController.applyProfileDebounce(
                        silence: true,
                      );
                    }
                  } catch (error) {
                    if (stillCurrent() && ctx.mounted) {
                      ctx.showSnackBar(redactDiagnosticText(error.formatError));
                    }
                  } finally {
                    if (!dialogClosed && ctx.mounted) {
                      savingImport.value = false;
                    }
                    if (mounted &&
                        generation == _loadGeneration &&
                        importGeneration == _importGeneration) {
                      setState(() => _isLoading = false);
                    }
                  }
                },
                child: Text(appLocalizations.confirmImport),
              ),
            ],
          );
        },
      );
    } finally {
      dialogClosed = true;
      if (mounted &&
          pendingImportGeneration == _importGeneration &&
          pendingLoadGeneration == _loadGeneration) {
        _importGeneration++;
        setState(() => _isLoading = false);
      }
      await dialogRoute?.completed;
      controller.dispose();
      savingImport.dispose();
    }
  }

  void _showAddManualNodeDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _ManualNodeFormDialog(
        profile: _profile,
        onSaved: (updatedProfile) async {
          if (!mounted) return;
          setState(() => _profile = updatedProfile);
          await _loadProxies();
          if (globalState.config.currentProfileId == _profile.id) {
            globalState.appController.applyProfileDebounce(silence: true);
          }
        },
      ),
    );
  }

  Color _getProtocolColor(String type) {
    switch (type.toLowerCase()) {
      case 'vless':
        return Colors.indigoAccent;
      case 'vmess':
        return Colors.blueAccent;
      case 'ss':
      case 'ssr':
        return Colors.teal;
      case 'trojan':
      case 'trojan-go':
        return Colors.deepPurpleAccent;
      case 'hysteria':
        return Colors.pinkAccent;
      case 'hysteria2':
      case 'hy2':
        return Colors.deepOrangeAccent;
      case 'tuic':
        return Colors.purpleAccent;
      case 'wireguard':
      case 'amnezia-wg':
      case 'awg':
        return Colors.green;
      case 'snell':
        return Colors.indigo;
      case 'ssh':
        return Colors.brown;
      case 'shadow-tls':
        return Colors.purple;
      case 'juicity':
        return Colors.lime.shade900;
      case 'socks5':
      case 'socks':
      case 'http':
        return Colors.amber.shade800;
      case 'direct':
        return Colors.green.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  bool get _isActiveProfile {
    final config = globalState.config;
    if (config.currentProfileId == _profile.id) return true;

    // A subscription can be active through the selected aggregate profile.
    // Its source page should still be able to test the nodes that aggregate
    // exposes through the running Core.
    final aggregate = config.currentAggregate;
    return aggregate != null &&
        (aggregate.baseProfileId == _profile.id ||
            aggregate.memberIds.contains(_profile.id));
  }

  String get _testUrl {
    final configured = globalState.config.appSetting.testUrl.trim();
    return configured.isEmpty ? defaultTestUrl : configured;
  }

  String _testUrlForNode(String name) {
    final container = ProviderScope.containerOf(context, listen: false);
    final groups = container.read(groupsProvider);
    final activeProfile = container.read(currentProfileProvider);
    final preferredGroupName =
        activeProfile != null && activeProfile.id == _profile.id
        ? activeProfile.currentGroupName
        : _profile.currentGroupName;
    var sameGroups = _testUrlGroups?.length == groups.length;
    if (sameGroups) {
      for (var index = 0; index < groups.length; index++) {
        if (!identical(_testUrlGroups![index], groups[index])) {
          sameGroups = false;
          break;
        }
      }
    }
    if (!sameGroups || _testUrlGroupPreference != preferredGroupName) {
      _testUrlGroupByProxyName.clear();
      var groupMemberships = 0;
      for (final group in groups) {
        for (final proxy in group.all) {
          groupMemberships++;
          final previous = _testUrlGroupByProxyName[proxy.name];
          if (previous == null ||
              (group.name == preferredGroupName &&
                  previous.name != preferredGroupName)) {
            _testUrlGroupByProxyName[proxy.name] = group;
          }
        }
      }
      _testUrlGroups = List.of(groups);
      _testUrlGroupPreference = preferredGroupName;
      ProfileNodesView.testUrlGroupIndexBuiltForTest?.call(groupMemberships);
    }

    final proxyState = container.read(getProxyCardStateProvider(name));
    final fallbackUrl =
        _testUrlGroupByProxyName[name]?.testUrl.getSafeValue(_testUrl) ??
        _testUrl;
    final configuredUrl = proxyState.testUrl.getSafeValue(fallbackUrl);
    return container.read(getRealTestUrlProvider(configuredUrl));
  }

  bool get _usesScriptOverride =>
      _profile.useScriptOverride &&
      globalState.config.scriptProps.currentScript != null;

  Future<Map<dynamic, dynamic>> _readRuntimeProxyConfigs({
    Iterable<String> sourceNames = const [],
  }) async {
    final proxies = Map<dynamic, dynamic>.from(
      await clashCore.clashInterface.getProxies(),
    );
    final providers = await clashCore.getExternalProviders();
    for (final provider in providers) {
      for (final proxy in provider.proxies ?? const []) {
        if (proxy is! Map || proxy['name'] is! String) continue;
        proxies.putIfAbsent(proxy['name'], () => proxy);
      }
    }
    final runtimeNames = _indexRuntimeProxyConfigs(proxies).byName;
    if (sourceNames.any((name) => !runtimeNames.containsKey(name))) {
      await _mergeAppliedProxyConfigs(proxies);
    }
    return proxies;
  }

  Future<void> _mergeAppliedProxyConfigs(Map<dynamic, dynamic> proxies) async {
    Map<String, dynamic>? config =
        ProfileNodesView.runtimeConfigOverrideForTest;
    if (config == null) {
      try {
        final file = File(await appPath.configFilePath);
        if (await file.exists()) {
          final parsed = loadYaml(await file.readAsString());
          if (parsed is Map) {
            config = ManualProxyHelper.deepConvertYamlMap(parsed);
          }
        }
      } catch (_) {
        // Keep name-based tests available when the local config snapshot
        // cannot be read; it is only needed to map nodes renamed by a script.
      }
    }
    final entries = config?['proxies'];
    if (entries is! List) return;
    for (final raw in entries) {
      if (raw is! Map || raw['name'] is! String) continue;
      final name = raw['name'] as String;
      final live = proxies[name];
      if (live is! Map || live['all'] is List) continue;
      final applied = Map<dynamic, dynamic>.from(raw);
      applied.putIfAbsent('provider-name', () => live['provider-name']);
      proxies[name] = applied;
    }
  }

  String? _nodeEndpointKey(Map node) {
    final type = node['type']?.toString().toLowerCase();
    final server = node['server']?.toString();
    final port = node['port']?.toString();
    if (type == null ||
        type.isEmpty ||
        server == null ||
        server.isEmpty ||
        port == null ||
        port.isEmpty) {
      return null;
    }
    return jsonEncode([type, server, port]);
  }

  _RuntimeProxyIndex _indexRuntimeProxyConfigs(Map proxies) {
    final byName = <String, MapEntry<dynamic, dynamic>>{};
    final byEndpoint = <String, List<MapEntry<dynamic, dynamic>>>{};
    for (final entry in proxies.entries) {
      final proxy = entry.value;
      if (proxy is! Map || proxy['all'] is List) continue;
      byName[entry.key.toString()] = entry;
      final key = _nodeEndpointKey(proxy);
      if (key == null) continue;
      byEndpoint.putIfAbsent(key, () => []).add(entry);
    }
    return (byName: byName, byEndpoint: byEndpoint);
  }

  _SourceNodeIndex _indexSourceNodes() {
    final index = <String, List<Map<String, dynamic>>>{};
    for (final proxy in _proxies) {
      final key = _nodeEndpointKey(proxy);
      if (key == null) continue;
      index.putIfAbsent(key, () => []).add(proxy);
    }
    return index;
  }

  String? _runtimeNodeName(
    String name,
    Map<String, dynamic> source,
    _RuntimeProxyIndex runtimeProxies,
    _SourceNodeIndex sourceNodes,
  ) {
    // The Core's live `/proxies` snapshot intentionally exposes proxy names
    // and status, not connection credentials or endpoint details. If the
    // source name is present as a leaf proxy, use that exact runtime target;
    // requiring server/port here makes every script-enabled test disappear
    // against the real IPC response shape.
    final exact = runtimeProxies.byName[name];
    if (exact?.value is Map &&
        _matchesRuntimeProvider(source, exact!.value as Map)) {
      return name;
    }

    final key = _nodeEndpointKey(source);
    if (key == null) return null;
    final candidates = runtimeProxies.byEndpoint[key] ?? const [];
    final matches = <String>[];
    for (final entry in candidates) {
      final runtime = entry.value;
      if (runtime is! Map) continue;
      if (_sameNodeIdentity(source, runtime) &&
          _matchesRuntimeProvider(source, runtime)) {
        matches.add(entry.key.toString());
      }
    }
    if (matches.length != 1) return null;
    final matchedRuntime =
        candidates
                .firstWhere((entry) => entry.key.toString() == matches.single)
                .value
            as Map;
    final matchingSources = (sourceNodes[key] ?? const [])
        .where(
          (candidate) =>
              _sameNodeIdentity(candidate, matchedRuntime) &&
              _matchesRuntimeProvider(candidate, matchedRuntime),
        )
        .length;
    return matchingSources == 1 ? matches.single : null;
  }

  bool _matchesRuntimeProvider(Map<String, dynamic> source, Map runtime) {
    final sourceProvider = _source(source).provider;
    final runtimeProvider = runtime['provider-name']?.toString();
    if (sourceProvider == null) {
      return runtimeProvider == null || runtimeProvider.isEmpty;
    }
    return runtimeProvider == sourceProvider;
  }

  bool _sameNodeIdentity(Map<String, dynamic> source, Map runtime) {
    if (source['type']?.toString().toLowerCase() !=
            runtime['type']?.toString().toLowerCase() ||
        source['server'] == null ||
        source['port'] == null ||
        source['server'] != runtime['server'] ||
        source['port'].toString() != runtime['port']?.toString()) {
      return false;
    }

    // A script may rename a node. Match only when the runtime adapter retains
    // the source endpoint and every supplied credential/transport identity
    // field, and the result is unique. Never infer a mapping from a similar
    // name or server alone.
    const identityFields = {
      'uuid',
      'password',
      'cipher',
      'username',
      'token',
      'auth',
      'alterId',
      'client-fingerprint',
      'servername',
      'sni',
      'flow',
      'network',
      'ws-opts',
      'grpc-opts',
      'reality-opts',
      'tls',
      'plugin',
      'plugin-opts',
      'obfs',
      'private-key',
      'public-key',
      'pre-shared-key',
      'ip',
      'ipv6',
      'mtu',
      'up',
      'down',
      'dialer-proxy',
      'skip-cert-verify',
      'alpn',
      'socks5',
    };
    for (final key in identityFields) {
      if (!source.containsKey(key) || source[key] == null) continue;
      if (!runtime.containsKey(key) ||
          jsonEncode(_canonicalValue(source[key])) !=
              jsonEncode(_canonicalValue(runtime[key]))) {
        return false;
      }
    }
    return true;
  }

  Object? _canonicalValue(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return {
        for (final key in keys)
          key: _canonicalValue(
            value.entries
                .firstWhere((entry) => entry.key.toString() == key)
                .value,
          ),
      };
    }
    if (value is List) {
      return value.map(_canonicalValue).toList();
    }
    return value;
  }

  DelayHistoryKey? _historyKey(ProfileNode node, String url) {
    final active = globalState.config.currentProfileId;
    if (active == null ||
        !_isActiveProfile ||
        _ambiguousNames.contains(node.name) ||
        !globalState.hasAppController) {
      return null;
    }
    final controller = globalState.appController;
    final provider = node.provider == null
        ? null
        : controller.ref
              .read(providersProvider)
              .where((p) => p.name == node.provider && p.type != 'Rule')
              .firstOrNull;
    if (provider?.isUpdating == true) return null;
    return (
      profileId: active,
      generation: controller.delayConfigGeneration,
      sourceId: _profile.id,
      provider: node.provider,
      revision: provider?.updateAt ?? _profile.lastUpdateDate,
      group: null,
      name: node.name,
      url: url,
    );
  }

  Future<void> _testProxy(
    String name, {
    Map<String, dynamic>? source,
    _RuntimeProxyIndex? runtimeProxyIndex,
    _SourceNodeIndex? sourceNodeIndex,
  }) async {
    final generation = _loadGeneration;
    if (_delays[name] == 0) return;
    if (_ambiguousNames.contains(name)) {
      context.showSnackBar(appLocalizations.uiProviderNodeAmbiguous(name));
      return;
    }
    if (!_isActiveProfile) {
      if (mounted) {
        context.showSnackBar(appLocalizations.nodeTestUnavailable);
      }
      return;
    }
    final sourceConfig =
        source ??
        _proxies.firstWhere(
          (proxy) => proxy['name']?.toString() == name,
          orElse: () => <String, dynamic>{'name': name},
        );
    var runtimeName = name;
    if (_usesScriptOverride) {
      _RuntimeProxyIndex liveProxies;
      try {
        liveProxies =
            runtimeProxyIndex ??
            _indexRuntimeProxyConfigs(
              await _readRuntimeProxyConfigs(sourceNames: [name]),
            );
      } catch (_) {
        if (mounted && generation == _loadGeneration) {
          context.showSnackBar(appLocalizations.networkErrorRetryLater);
        }
        return;
      }
      runtimeName =
          _runtimeNodeName(
            name,
            sourceConfig,
            liveProxies,
            sourceNodeIndex ?? _indexSourceNodes(),
          ) ??
          '';
      if (runtimeName.isEmpty) {
        // Script-filtered or ambiguously transformed source nodes are not
        // running targets. Leave them unmeasured instead of showing a false
        // timeout for a name that the Core cannot resolve.
        if (mounted && generation == _loadGeneration) {
          setState(() {
            _delays.remove(name);
            _failures.remove(name);
            _delayResultsChanged();
          });
        }
        return;
      }
    }
    if (!mounted || generation != _loadGeneration || _delays[name] == 0) return;
    final testUrl = _testUrlForNode(runtimeName);
    final node = _source(sourceConfig);
    final key = _historyKey(node, testUrl);
    setState(() {
      _delays[name] = 0;
      _delayResultsChanged();
    });
    try {
      final environment = networkEnvironment.ticket;
      final result = await clashCore.getDelay(testUrl, runtimeName);
      final value = result.value;
      if (!mounted || generation != _loadGeneration) return;
      if (result.name == runtimeName &&
          result.url == testUrl &&
          key != null &&
          key == _historyKey(node, testUrl)) {
        if (runtimeName != name) _measuredNames[name] = runtimeName;
        final measured = result.copyWith(name: name);
        final observedAt = DateTime.now();
        final network = networkEnvironment.contextFor(environment);
        delayHistory.record(key, measured, now: observedAt, network: network);
        unawaited(
          (widget.qualityHistory ?? nodeQualityHistory).record(
            key,
            measured,
            now: observedAt,
            network: network,
            environment: environment,
          ),
        );
      }
      setState(() {
        if (value != null &&
            value < 0 &&
            result.name == runtimeName &&
            result.url == testUrl &&
            _isActiveProfile) {
          final last = _failures[name];
          final repeated = last?.target == runtimeName && last?.url == testUrl;
          _failures[name] = (
            target: runtimeName,
            url: testUrl,
            count: repeated ? 2 : 1,
          );
        } else {
          _failures.remove(name);
        }
        _delays[name] = value == null || value <= 0 ? -1 : value;
        _delayResultsChanged();
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _failures.remove(name);
        _delays[name] = -1;
        _delayResultsChanged();
      });
    }
  }

  Future<void> _testAll() async {
    if (_batchTesting) {
      setState(() => _cancelBatch = true);
      return;
    }
    if (!_isActiveProfile) {
      context.showSnackBar(appLocalizations.nodeTestUnavailable);
      return;
    }
    final generation = _loadGeneration;
    final nodes = _sortedProxies
        .where((proxy) => proxy['name'] is String)
        .where((proxy) => !_source(proxy).retired)
        .where((proxy) => !_ambiguousNames.contains(proxy['name']?.toString()))
        .toList();
    if (nodes.isEmpty) return;
    setState(() {
      _batchTesting = true;
      _cancelBatch = false;
      _batchDone = 0;
      _batchTotal = nodes.length;
    });
    try {
      _RuntimeProxyIndex? runtimeProxyIndex;
      _SourceNodeIndex? sourceNodeIndex;
      if (_usesScriptOverride) {
        try {
          runtimeProxyIndex = _indexRuntimeProxyConfigs(
            await _readRuntimeProxyConfigs(
              sourceNames: nodes.map((proxy) => proxy['name'].toString()),
            ),
          );
          sourceNodeIndex = _indexSourceNodes();
        } catch (_) {
          if (mounted && generation == _loadGeneration && !_cancelBatch) {
            context.showSnackBar(appLocalizations.networkErrorRetryLater);
          }
          return;
        }
      }
      if (!mounted || generation != _loadGeneration || _cancelBatch) return;

      var next = 0;
      Future<void> worker() async {
        while (true) {
          if (_cancelBatch || generation != _loadGeneration) return;
          final index = next++;
          if (index >= nodes.length) return;
          final node = nodes[index];
          await _testProxy(
            node['name'].toString(),
            source: node,
            runtimeProxyIndex: runtimeProxyIndex,
            sourceNodeIndex: sourceNodeIndex,
          );
          if (!mounted || generation != _loadGeneration) return;
          setState(() => _batchDone++);
        }
      }

      final concurrencyLimit = globalState.config.proxiesStyle.concurrencyLimit
          .clamp(1, maxConcurrentDelayTests);
      await Future.wait(List.generate(concurrencyLimit, (_) => worker()));
    } finally {
      if (mounted) setState(() => _batchTesting = false);
    }
  }

  List<Map<String, dynamic>> get _sortedProxies {
    final query = _query.trim().toLowerCase();
    final delayOverride = ProfileNodesView.delaysOverrideForTest;
    final delays = delayOverride ?? _delays;
    final cacheKey = (
      _proxies,
      _exportMode,
      query,
      _protocolFilter,
      _onlyFailed,
      _sortMode,
      _sortMode == _NodeSortMode.delay || _onlyFailed ? _delayRevision : null,
      delayOverride,
    );
    if (_sortedProxiesCacheKey == cacheKey) return _sortedProxiesCache;
    ProfileNodesView.sortedProxiesRecomputedForTest?.call(_proxies.length);

    final list = _proxies.where((proxy) {
      if (_exportMode && _source(proxy).retired) return false;
      final name = (proxy['name']?.toString() ?? '').toLowerCase();
      final server = (proxy['server']?.toString() ?? '').toLowerCase();
      final type = (proxy['type']?.toString() ?? '').toLowerCase();
      if (query.isNotEmpty &&
          !name.contains(query) &&
          !server.contains(query) &&
          !type.contains(query)) {
        return false;
      }
      if (_protocolFilter != null && type != _protocolFilter) return false;
      if (_onlyFailed) {
        final delay = delays[proxy['name']?.toString() ?? ''];
        if (delay == null || delay >= 0) return false;
      }
      return true;
    }).toList();
    switch (_sortMode) {
      case _NodeSortMode.original:
        break;
      case _NodeSortMode.name:
        // A rebuild can happen for each batch-test result. Cache the page
        // projection above and compute each node's pinyin key only once per
        // sort, rather than from every O(n log n) comparator call.
        final pinyinByName = <String, String>{};
        for (final proxy in list) {
          final name = proxy['name']?.toString() ?? '';
          pinyinByName.putIfAbsent(name, () => utils.getPinyin(name));
        }
        list.sort((a, b) {
          final aName = a['name']?.toString() ?? '';
          final bName = b['name']?.toString() ?? '';
          // Same rule as the proxies page (`AppController._sortOfName`, E4):
          // first-character pinyin compared case-insensitively, then the whole
          // name by code point. Both pages must agree on one order.
          final byPinyin = utils.sortByChar(
            pinyinByName[aName] ?? '',
            pinyinByName[bName] ?? '',
          );
          if (byPinyin != 0) return byPinyin;
          return aName.compareTo(bName);
        });
        break;
      case _NodeSortMode.protocol:
        list.sort(
          (a, b) => (a['type']?.toString() ?? '').compareTo(
            b['type']?.toString() ?? '',
          ),
        );
        break;
      case _NodeSortMode.delay:
        int rank(int? value) => value == null ? 2 : (value <= 0 ? 1 : 0);
        list.sort((a, b) {
          final left = delays[a['name']?.toString() ?? ''];
          final right = delays[b['name']?.toString() ?? ''];
          final byRank = rank(left).compareTo(rank(right));
          if (byRank != 0) return byRank;
          if (left != null && right != null && left > 0 && right > 0) {
            return left.compareTo(right);
          }
          return 0;
        });
        break;
    }
    _sortedProxiesCacheKey = cacheKey;
    _sortedProxiesCache = list;
    return _sortedProxiesCache;
  }

  void _toggleSelected((String?, String) key) {
    setState(() {
      if (!_selected.remove(key)) _selected.add(key);
    });
  }

  /// 把勾选的节点转成分享链接并放进剪贴板。
  ///
  /// 复制而不是只展示：这些链接的用途就是粘到导入框里，剪贴板是最近的一步。
  Future<void> _exportSelected() async {
    final chosen = _proxies
        .where((p) => !_source(p).retired && _selected.contains(_source(p).key))
        .toList();
    if (chosen.isEmpty) {
      context.showSnackBar(appLocalizations.nodeExportEmpty);
      return;
    }
    final text = NodeShareLink.exportAll(chosen);
    if (text.isEmpty) {
      // 选中的全是导出不了的协议（wireguard 之类），要说清楚而不是静默复制空串。
      context.showSnackBar(appLocalizations.nodeExportEmpty);
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() {
      _exportMode = false;
      _selected.clear();
    });
    context.showSnackBar(appLocalizations.nodeExportDone);
  }

  void _clearResults() {
    setState(() {
      _delays.clear();
      _failures.clear();
      _measuredNames.clear();
      _delayResultsChanged();
    });
  }

  Set<String> _bindingNames() {
    final config = globalState.config;
    final profile = config.profiles.getProfile(_profile.id) ?? _profile;
    final local = profileChainManager.getChain(profile.id);
    final chain = chainProxyManager.config;
    final overrides = NodeOverrideStore.instance;
    final names = <String>{
      ...profile.selectedMap.values,
      ...nodeReferences({'dns': config.patchClashConfig.dns.toJson()}),
      ?local.preProxy,
      ?local.landingProxy,
      chain.defaultDialerProxy,
      ...chain.frontHops,
      chain.hop1Node,
      chain.hop2Node,
      chain.hop3Node,
      for (final landing in chain.landingProxies) ?landing.dialerProxy,
      warpManager.config.defaultDialerProxy,
    };
    for (final node in _sources.values) {
      final fields = overrides.overridesFor(profile.id, node.name);
      if (fields != null && fields.isNotEmpty) {
        names.add(node.name);
        names.addAll(nodeReferences(fields));
      }
      final rename = overrides.renameFor(profile.id, node.name);
      if (rename != null) names.addAll([node.name, rename]);
    }
    for (final data in [
      profile.overrideData,
      config.aggregateOverrideData,
      for (final aggregate in config.aggregates) ?aggregate.overrideData,
    ]) {
      for (final rule in [
        ...data.rule.overrideRules,
        ...data.rule.addedRules,
      ]) {
        final target = ParsedRule.parseString(rule.value).ruleTarget;
        if (target != null) names.add(target);
      }
    }
    // Aggregates disambiguate members with a generated "[alias] " prefix.
    for (final member in config.profiles) {
      names.addAll(
        member.selectedMap.values.where((value) => value.startsWith('[')),
      );
    }
    return {
      ...names,
      for (final name in names)
        if (name.startsWith('[') && name.contains('] '))
          name.substring(name.indexOf('] ') + 2),
    };
  }

  NodeCleanupPlan _plan(
    Iterable<ProfileNode> nodes,
    Set<String> references,
    bool failed,
  ) => NodeCleanupPlan(
    nodes,
    references: {...references, ..._bindingNames()},
    failed: failed
        ? {
            for (final entry in _failures.entries)
              if (_isActiveProfile &&
                  entry.value.count >= 2 &&
                  _delays[entry.key] == -1)
                entry.key,
          }
        : null,
  );

  Future<void> _deleteNames(
    Set<String> names, {
    ProfileNode? source,
    Future<bool> Function()? stillCurrent,
  }) async {
    names = names.intersection({
      for (final proxy in _proxies)
        if (_source(proxy).isEditable) _source(proxy).name,
    });
    if (names.isEmpty) return;
    try {
      final result = source != null && source.storedOnly
          ? (
              profile: _profile,
              removed: await ManualProxyHelper.deleteStoredLegacyNode(
                _profile,
                source,
              ),
            )
          : await ManualProxyHelper.deleteProxiesFromProfile(
              _profile,
              names,
              expectedType: source?.config['type']?.toString(),
              stillCurrent: stillCurrent,
            );
      if (!mounted) return;
      setState(() {
        _profile = result.profile;
        if (source?.storedOnly == true || result.removed == 0) return;
        _delays.removeWhere((name, _) => names.contains(name));
        _delayResultsChanged();
        _selected.removeWhere(
          (key) => key.$1 == null && names.contains(key.$2),
        );
      });
      await _loadProxies();
      if (result.removed == 0) {
        // 文件没变（YAML 解析失败 / `proxies` 不是列表 / 文件还没落盘）。以前这里
        // 照样报"已删除 N 个"，用户看到的就是点了没反应、提示却说删了。
        if (mounted) {
          context.showNotifier(appLocalizations.nodeDeleteNoChange);
        }
        return;
      }
      if (globalState.config.currentProfileId == _profile.id &&
          source?.storedOnly != true &&
          !_sources.values.any(
            (n) => n.retired && !n.storedOnly && n.isEditable,
          )) {
        globalState.appController.applyProfileDebounce(silence: true);
      }
      if (mounted) {
        context.showNotifier(appLocalizations.nodeDeletedCount(result.removed));
      }
    } catch (error) {
      if (mounted) {
        context.showNotifier(
          stillCurrent == null
              ? redactDiagnosticText(error.formatError)
              : appLocalizations.nodeDeleteNoChange,
        );
      }
    }
  }

  Future<void> _deleteDuplicates() => _confirmCleanup(failed: false);

  Future<void> _cleanUnavailable() => _confirmCleanup(failed: true);

  Future<void> _confirmCleanup({required bool failed}) async {
    final generation = _loadGeneration;
    final meshGeneration = meshManager.generation;
    final Set<String> fronts;
    try {
      await NodeOverrideStore.instance.ensureLoaded();
      fronts = await meshManager.frontReferences(_profile.id);
    } catch (_) {
      if (mounted) context.showNotifier(appLocalizations.nodeDeleteNoChange);
      return;
    }
    if (!mounted || generation != _loadGeneration) return;
    if (meshManager.busy || meshManager.generation != meshGeneration) {
      context.showNotifier(appLocalizations.nodeDeleteNoChange);
      return;
    }
    final version = globalState.config.profiles
        .getProfile(_profile.id)
        ?.lastUpdateDate;
    final nodes = _proxies.map(_source).toList();
    final plan = _plan(nodes, {..._references, ...fronts}, failed);
    final l = appLocalizations;
    if (plan.remove.isEmpty &&
        plan.protected.isEmpty &&
        plan.different.isEmpty) {
      context.showSnackBar(
        failed ? l.nodeCleanupFailures : l.nodeDuplicatesNone,
      );
      return;
    }
    final rows = [
      for (final name in plan.keep) (l.nodeCleanupKeep, name),
      for (final name in plan.remove) (l.delete, name),
      for (final name in plan.protected) (l.nodeCleanupProtected, name),
      for (final name in plan.different) (l.nodeCleanupDifferent, name),
    ];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        title: Text(failed ? l.nodeCleanUnavailable : l.nodeDeleteDuplicates),
        content: SizedBox(
          width: 400,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: rows.length + 1,
            itemBuilder: (_, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      failed
                          ? l.nodeCleanupFailures
                          : plan.keep.isEmpty
                          ? l.nodeDuplicatesNone
                          : l.nodeCleanupIdentical,
                    ),
                    if (_profile.url.isNotEmpty && plan.remove.isNotEmpty)
                      Text(l.nodeCleanupRenewal),
                  ],
                );
              }
              final (action, name) = rows[index - 1];
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('$action · ${redactDiagnosticText(name)}'),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          if (plan.remove.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('${l.delete} (${plan.remove.length})'),
            ),
        ],
      ),
    );
    if (confirmed != true || !mounted || generation != _loadGeneration) return;
    await _deleteNames(
      plan.remove,
      stillCurrent: () async {
        var references = <String>{};
        final latest = await ManualProxyHelper.getProfileNodes(
          _profile,
          onReferences: (names) => references = names,
        );
        references.addAll(await meshManager.frontReferences(_profile.id));
        if (!mounted || generation != _loadGeneration) return false;
        final current = globalState.config.profiles.getProfile(_profile.id);
        if (current == null ||
            meshManager.busy ||
            meshManager.generation != meshGeneration ||
            current.isUpdating ||
            current.lastUpdateDate != version ||
            current.url != _profile.url ||
            current.ageSecretKey != _profile.ageSecretKey) {
          return false;
        }
        if (!sameNodeSnapshot(nodes, latest)) return false;
        return _plan(
          latest,
          references,
          failed,
        ).remove.containsAll(plan.remove);
      },
    );
  }

  Future<void> _updateSubscription() async {
    if (_profile.url.isEmpty) return;
    await syncProfileSources(context, [_profile]);
    if (!mounted) return;
    final refreshed = globalState.config.profiles
        .where((profile) => profile.id == _profile.id)
        .firstOrNull;
    if (refreshed != null) {
      setState(() => _profile = refreshed);
    }
    await _loadProxies();
  }

  Widget _filterBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              hintText: appLocalizations.nodeSearchHint,
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text(appLocalizations.nodeAllProtocols),
                  selected: _protocolFilter == null,
                  onSelected: (_) => setState(() => _protocolFilter = null),
                ),
                for (final protocol in _protocols) ...[
                  const SizedBox(width: 6),
                  FilterChip(
                    label: Text(protocol),
                    selected: _protocolFilter == protocol.toLowerCase(),
                    onSelected: (_) => setState(
                      () => _protocolFilter = protocol.toLowerCase(),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                FilterChip(
                  label: Text(appLocalizations.nodeOnlyFailed),
                  selected: _onlyFailed,
                  onSelected: (value) => setState(() => _onlyFailed = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nodeCard(
    BuildContext context,
    Map<String, dynamic> proxy, {
    bool grid = false,
  }) {
    final colorScheme = context.colorScheme;
    final name = proxy['name']?.toString() ?? appLocalizations.unnamedNode;
    final type =
        proxy['type']?.toString().toUpperCase() ?? appLocalizations.proxies;
    final server = proxy['server']?.toString() ?? '';
    final port = proxy['port']?.toString() ?? '';
    final protoColor = _getProtocolColor(type);
    final source = _source(proxy);
    final unsupported = ManualProxyHelper.unsupportedStandalone(proxy);
    final supportHint = unsupported
        ? context.l10n.nodeUnsupportedLegacy
        : context.l10n.meshUnsupported;
    final selected = _selected.contains(source.key);

    return Card(
      margin: grid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        side: BorderSide(
          color: selected
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(FluxoraRadius.card),
        onTap: _exportMode ? () => _toggleSelected(source.key) : null,
        onLongPress: () {
          if (source.retired && !unsupported) return;
          if (_exportMode) {
            _toggleSelected(source.key);
            return;
          }
          showNodeDetailsDialog(
            context,
            proxyName: name,
            profileId: _profile.id,
            sourceConfig: source.isEditable && !unsupported ? null : proxy,
            historyKey: unsupported
                ? null
                : _historyKey(
                    source,
                    _testUrlForNode(_measuredNames[name] ?? name),
                  ),
            ambiguousSource: _ambiguousNames.contains(name),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(FluxoraSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: protoColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: protoColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        color: protoColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (!_exportMode && source.isEditable)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        // Destructive affordance — the theme's error role, not
                        // Material's `redAccent`, so it matches every other
                        // destructive surface and dark-mode contrast.
                        color: colorScheme.error,
                        size: 20,
                      ),
                      tooltip: appLocalizations.deleteNode,
                      onPressed: () => _handleDeleteProxy(source),
                    ),
                  if (!_exportMode && !source.isEditable)
                    Tooltip(
                      message: context.l10n.nodeProviderReadOnly,
                      child: Icon(
                        Icons.cloud_outlined,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: FluxoraSpacing.xs),
              Text(
                server.isNotEmpty
                    ? '$server:$port'
                    : appLocalizations.customConfigNode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontFamily: server.isNotEmpty ? 'monospace' : null,
                ),
              ),
              const SizedBox(height: FluxoraSpacing.sm),
              Row(
                children: [
                  if (source.retired)
                    Expanded(
                      child: Tooltip(
                        message: supportHint,
                        child: Text(
                          supportHint,
                          maxLines: grid ? 1 : null,
                          overflow: grid ? TextOverflow.ellipsis : null,
                          style: context.textTheme.labelMedium,
                        ),
                      ),
                    )
                  else if (!_exportMode)
                    FluxoraLatencyBadge(
                      delay: _delays[name],
                      dense: true,
                      timeoutLabel: appLocalizations.timeoutLabel,
                      onTap: () => _testProxy(name),
                    ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  if (!source.retired || source.provider != null)
                    Expanded(
                      child: source.provider == null
                          ? const SizedBox.shrink()
                          : Text(
                              source.provider!,
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                  if (_exportMode)
                    Checkbox(
                      value: selected,
                      onChanged: (_) => _toggleSelected(source.key),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dns_outlined,
            size: 64,
            color: colorScheme.outline.withValues(alpha: 0.5),
          ),
          const SizedBox(height: FluxoraSpacing.lg),
          Text(
            appLocalizations.noNodesInGroup,
            style: context.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: FluxoraSpacing.sm),
          Text(
            appLocalizations.noNodesInGroupHint,
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: FluxoraSpacing.md,
            runSpacing: FluxoraSpacing.sm,
            children: [
              FilledButton.tonalIcon(
                icon: const Icon(Icons.link_rounded),
                label: Text(appLocalizations.importShareLinks),
                onPressed: _showBatchImportDialog,
              ),
              FilledButton.icon(
                icon: const Icon(Icons.edit_rounded),
                label: Text(appLocalizations.manualEntry),
                onPressed: _showAddManualNodeDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleProxies = _sortedProxies;
    final hasNodes = !_isLoading && _loadError == null && _proxies.isNotEmpty;
    final width = MediaQuery.sizeOf(context).width;
    final nodeListBottomReserve =
        64 + MediaQuery.textScalerOf(context).scale(16);
    final compact = width < 380;
    final name = _profile.label ?? _profile.id;
    final title = context.l10n.nodeManagement(name);
    return CommonScaffold(
      actionsInCapsule: true,
      titleWidget: Tooltip(
        message: title,
        child: EmojiText(
          _exportMode
              ? context.l10n.selectedCountTitle('${_selected.length}')
              : width < 600
              ? name
              : title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        if (!_exportMode) ...[
          IconButton(
            icon: const Icon(Icons.link_rounded),
            tooltip: context.l10n.batchImportLinks,
            onPressed: _showBatchImportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: _isLoading ? null : _loadProxies,
          ),
          CommonPopupBox(
            popup: CommonPopupMenu(
              minWidth: 224,
              minItemVerticalPadding: 8,
              fontSize: 14,
              items: [
                PopupMenuItemData(
                  section: context.l10n.tools,
                  icon: Icons.system_update_alt_rounded,
                  label: context.l10n.nodeUpdateSubscription,
                  onPressed: _profile.url.isEmpty ? null : _updateSubscription,
                ),
                PopupMenuItemData(
                  icon: Icons.hub_outlined,
                  label: context.l10n.meshTitle,
                  onPressed: () =>
                      MeshPage.open(context, profileId: _profile.id),
                ),
                if (compact)
                  PopupMenuItemData(
                    icon: Icons.ios_share_rounded,
                    label: context.l10n.nodeExport,
                    onPressed: hasNodes
                        ? () => setState(() => _exportMode = true)
                        : null,
                  ),
                PopupMenuItemData(
                  icon: Icons.copy_all_rounded,
                  label: context.l10n.nodeDeleteDuplicates,
                  onPressed: hasNodes ? _deleteDuplicates : null,
                ),
                PopupMenuItemData(
                  icon: Icons.cleaning_services_rounded,
                  label: context.l10n.nodeCleanUnavailable,
                  onPressed: hasNodes ? _cleanUnavailable : null,
                ),
                PopupMenuItemData(
                  icon: _batchTesting
                      ? Icons.stop_circle_outlined
                      : Icons.network_ping_rounded,
                  label: _batchTesting
                      ? context.l10n.nodeTestCancel
                      : context.l10n.nodeTestAll,
                  onPressed: hasNodes || _batchTesting ? _testAll : null,
                ),
                PopupMenuItemData(
                  icon: Icons.clear_all_rounded,
                  label: context.l10n.nodeClearResults,
                  onPressed: _delays.isNotEmpty ? _clearResults : null,
                ),
                PopupMenuItemData(
                  section: context.l10n.uiDisplayFilters,
                  icon: _sortMode == _NodeSortMode.original
                      ? Icons.check_circle_rounded
                      : Icons.sort_rounded,
                  label: context.l10n.nodeSortDefault,
                  onPressed: () =>
                      setState(() => _sortMode = _NodeSortMode.original),
                ),
                PopupMenuItemData(
                  icon: _sortMode == _NodeSortMode.name
                      ? Icons.check_circle_rounded
                      : Icons.sort_by_alpha_rounded,
                  label: context.l10n.nodeSortName,
                  onPressed: () =>
                      setState(() => _sortMode = _NodeSortMode.name),
                ),
                PopupMenuItemData(
                  icon: _sortMode == _NodeSortMode.protocol
                      ? Icons.check_circle_rounded
                      : Icons.category_outlined,
                  label: context.l10n.nodeSortProtocol,
                  onPressed: () =>
                      setState(() => _sortMode = _NodeSortMode.protocol),
                ),
                PopupMenuItemData(
                  icon: _sortMode == _NodeSortMode.delay
                      ? Icons.check_circle_rounded
                      : Icons.speed_rounded,
                  label: context.l10n.nodeSortDelay,
                  onPressed: () =>
                      setState(() => _sortMode = _NodeSortMode.delay),
                ),
              ],
            ),
            targetBuilder: (open) => IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: context.l10n.more,
              onPressed: () => open(offset: const Offset(0, 20)),
            ),
          ),
        ],
        if (_exportMode) ...[
          IconButton(
            icon: const Icon(Icons.select_all_rounded),
            tooltip: context.l10n.nodeSelectAll,
            onPressed: !hasNodes
                ? null
                : () {
                    setState(() {
                      _selected
                        ..clear()
                        ..addAll(
                          _sources.values
                              .where((n) => !n.retired)
                              .map((n) => n.key),
                        );
                    });
                  },
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: context.l10n.nodeExport,
            onPressed: hasNodes ? _exportSelected : null,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: context.l10n.cancel,
            onPressed: () => setState(() {
              _exportMode = false;
              _selected.clear();
            }),
          ),
        ] else if (!compact)
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: context.l10n.nodeExport,
            onPressed: hasNodes
                ? () => setState(() => _exportMode = true)
                : null,
          ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _showAddManualNodeDialog,
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.manualAddNode),
      ),
      body: Column(
        children: [
          _filterBar(context),
          if (_batchTesting) _batchBanner(context),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(FluxoraSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_loadError!, textAlign: TextAlign.center),
                          const SizedBox(height: FluxoraSpacing.md),
                          FilledButton.tonalIcon(
                            onPressed: _loadProxies,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(context.l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                : _proxies.isEmpty
                ? _emptyState(context)
                : LayoutBuilder(
                    builder: (ctx, constraints) {
                      if (visibleProxies.isEmpty) {
                        return Center(child: Text(context.l10n.nodeNoMatches));
                      }
                      if (constraints.maxWidth < 700) {
                        return ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            FluxoraSpacing.lg,
                            FluxoraSpacing.sm,
                            FluxoraSpacing.lg,
                            nodeListBottomReserve,
                          ),
                          itemCount: visibleProxies.length,
                          itemBuilder: (_, index) =>
                              _nodeCard(context, visibleProxies[index]),
                        );
                      }
                      return GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          FluxoraSpacing.lg,
                          FluxoraSpacing.sm,
                          FluxoraSpacing.lg,
                          nodeListBottomReserve,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent:
                              132 +
                              (MediaQuery.textScalerOf(context).scale(14) - 14)
                                      .clamp(0, double.infinity) *
                                  5,
                        ),
                        itemCount: visibleProxies.length,
                        itemBuilder: (_, index) => _nodeCard(
                          context,
                          visibleProxies[index],
                          grid: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _batchBanner(BuildContext context) {
    final progress = _batchTotal == 0 ? null : _batchDone / _batchTotal;
    return Material(
      color: context.colorScheme.surfaceContainerHigh,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: FluxoraSpacing.xs),
            Text(
              appLocalizations.nodeTestingProgress(
                '$_batchDone',
                '$_batchTotal',
              ),
              style: context.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualNodeFormDialog extends StatefulWidget {
  final Profile profile;
  final ValueChanged<Profile> onSaved;

  const _ManualNodeFormDialog({required this.profile, required this.onSaved});

  @override
  State<_ManualNodeFormDialog> createState() => _ManualNodeFormDialogState();
}

class _ManualNodeFormDialogState extends State<_ManualNodeFormDialog> {
  ManualProtocol _protocol = ManualProtocol.vless;

  final _nameCtrl = TextEditingController();
  final _serverCtrl = TextEditingController();
  final _portCtrl = TextEditingController(text: '443');
  final _uuidPasswordCtrl = TextEditingController();
  final _sniCtrl = TextEditingController();
  final _pathCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _cipherCtrl = TextEditingController(text: 'aes-256-gcm');
  final _flowCtrl = TextEditingController(text: 'xtls-rprx-vision');
  final _pbkCtrl = TextEditingController(); // Reality / WireGuard public key
  final _sidCtrl = TextEditingController(); // Reality short id
  final _customConfigCtrl = TextEditingController();

  // AmneziaWG fields
  final _jcCtrl = TextEditingController(text: '4');
  final _jminCtrl = TextEditingController(text: '40');
  final _jmaxCtrl = TextEditingController(text: '70');
  final _s1Ctrl = TextEditingController(text: '0');
  final _s2Ctrl = TextEditingController(text: '0');
  final _h1Ctrl = TextEditingController(text: '1');
  final _h2Ctrl = TextEditingController(text: '2');
  final _h3Ctrl = TextEditingController(text: '3');
  final _h4Ctrl = TextEditingController(text: '4');

  String _network = 'tcp'; // tcp, ws, grpc, httpupgrade
  String _security = 'reality'; // none, tls, reality
  bool _udp = true;
  bool _naiveUdp = false;
  bool _naiveUdpOverTcp = false;
  bool _skipCertVerify = false;
  bool _saving = false;
  int _snellVersion = 4;
  String _snellMode = 'default';
  bool _snellReuse = false;
  String _mieruTransport = 'TCP';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _serverCtrl.dispose();
    _portCtrl.dispose();
    _uuidPasswordCtrl.dispose();
    _sniCtrl.dispose();
    _pathCtrl.dispose();
    _hostCtrl.dispose();
    _cipherCtrl.dispose();
    _flowCtrl.dispose();
    _pbkCtrl.dispose();
    _sidCtrl.dispose();
    _customConfigCtrl.dispose();
    _jcCtrl.dispose();
    _jminCtrl.dispose();
    _jmaxCtrl.dispose();
    _s1Ctrl.dispose();
    _s2Ctrl.dispose();
    _h1Ctrl.dispose();
    _h2Ctrl.dispose();
    _h3Ctrl.dispose();
    _h4Ctrl.dispose();
    super.dispose();
  }

  void _onProtocolChanged(ManualProtocol proto) {
    setState(() {
      _protocol = proto;
      switch (proto) {
        case ManualProtocol.vless:
          _portCtrl.text = '443';
          _security = 'reality';
          _network = 'tcp';
          break;
        case ManualProtocol.vmess:
          _portCtrl.text = '443';
          _security = 'tls';
          _network = 'ws';
          break;
        case ManualProtocol.ss:
          _portCtrl.text = '8388';
          _cipherCtrl.text = 'aes-256-gcm';
          break;
        case ManualProtocol.ssr:
          _portCtrl.text = '8388';
          _cipherCtrl.text = 'aes-256-cfb';
          break;
        case ManualProtocol.trojan:
          _portCtrl.text = '443';
          _security = 'tls';
          _network = 'tcp';
          break;
        case ManualProtocol.trojanGo:
          _portCtrl.text = '443';
          _security = 'tls';
          _network = 'ws';
          break;
        case ManualProtocol.hysteria:
          _portCtrl.text = '443';
          _flowCtrl.text = '30 Mbps';
          _cipherCtrl.text = '100 Mbps';
          break;
        case ManualProtocol.hysteria2:
          _portCtrl.text = '443';
          _security = 'tls';
          break;
        case ManualProtocol.anytls:
          _portCtrl.text = '443';
          _security = 'tls';
          break;
        case ManualProtocol.tuic:
          _portCtrl.text = '8443';
          _security = 'tls';
          break;
        case ManualProtocol.wireguard:
          _portCtrl.text = '51820';
          _pathCtrl.text = '10.0.0.2';
          break;
        case ManualProtocol.amneziaWg:
          _portCtrl.text = '51820';
          _pathCtrl.text = '10.0.0.2';
          break;
        case ManualProtocol.snell:
          _portCtrl.text = '443';
          _security = 'tls';
          break;
        case ManualProtocol.mieru:
          _portCtrl.text = '2090';
          break;
        case ManualProtocol.ssh:
          _portCtrl.text = '22';
          _hostCtrl.text = 'root';
          break;
        case ManualProtocol.shadowTls:
          _portCtrl.text = '443';
          _flowCtrl.text = '3'; // version 3
          break;
        case ManualProtocol.juicity:
          _portCtrl.text = '443';
          break;
        case ManualProtocol.naive:
          _portCtrl.text = '443';
          break;
        case ManualProtocol.socks5:
          _portCtrl.text = '1080';
          break;
        case ManualProtocol.http:
          _portCtrl.text = '8080';
          break;
        case ManualProtocol.direct:
          _nameCtrl.text = 'DIRECT_NODE';
          break;
        case ManualProtocol.custom:
          _customConfigCtrl.text =
              'name: CustomNode\ntype: vless\nserver: 1.2.3.4\nport: 443\nuuid: 00000000-0000-0000-0000-000000000000';
          break;
      }
    });
  }

  Map<String, dynamic>? _buildProxyMap() {
    if (_protocol == ManualProtocol.custom) {
      try {
        final loaded = loadYaml(_customConfigCtrl.text.trim());
        if (loaded is Map &&
            loaded['name'] is String &&
            loaded['type'] is String &&
            (loaded['name'] as String).trim().isNotEmpty &&
            (loaded['type'] as String).trim().isNotEmpty) {
          return ManualProxyHelper.deepConvertYamlMap(loaded);
        }
      } catch (_) {}
      return null;
    }

    if (_protocol == ManualProtocol.direct) {
      return {
        'name': _nameCtrl.text.trim().isNotEmpty
            ? _nameCtrl.text.trim()
            : 'DIRECT_NODE',
        'type': 'direct',
      };
    }

    final name = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()
        : '${_protocol.displayName}_${_serverCtrl.text.trim()}';
    final server = _serverCtrl.text.trim();
    final port = int.tryParse(_portCtrl.text.trim()) ?? 443;
    final secret = _uuidPasswordCtrl.text.trim();
    final sni = _sniCtrl.text.trim();
    final path = _pathCtrl.text.trim();
    final host = _hostCtrl.text.trim();

    final map = <String, dynamic>{
      'name': name,
      'type': _protocol.typeKey,
      'server': server,
      'port': port,
      'udp': _udp,
    };

    switch (_protocol) {
      case ManualProtocol.anytls:
        // anytls 只有密码 + TLS，没有 uuid/flow。
        map['password'] = secret;
        map['skip-cert-verify'] = _skipCertVerify;
        if (sni.isNotEmpty) map['sni'] = sni;
      case ManualProtocol.vless:
        map['uuid'] = secret;
        if (_flowCtrl.text.trim().isNotEmpty) {
          map['flow'] = _flowCtrl.text.trim();
        }
        if (_security == 'tls') {
          map['tls'] = true;
          map['skip-cert-verify'] = _skipCertVerify;
          if (sni.isNotEmpty) map['servername'] = sni;
        } else if (_security == 'reality') {
          map['tls'] = true;
          map['skip-cert-verify'] = _skipCertVerify;
          if (sni.isNotEmpty) map['servername'] = sni;
          map['reality-opts'] = {
            if (_pbkCtrl.text.trim().isNotEmpty)
              'public-key': _pbkCtrl.text.trim(),
            if (_sidCtrl.text.trim().isNotEmpty)
              'short-id': _sidCtrl.text.trim(),
          };
          map['client-fingerprint'] = 'chrome';
        }
        if (_network == 'ws') {
          map['network'] = 'ws';
          map['ws-opts'] = {
            if (path.isNotEmpty) 'path': path,
            if (host.isNotEmpty) 'headers': {'Host': host},
          };
        } else if (_network == 'grpc') {
          map['network'] = 'grpc';
          map['grpc-opts'] = {if (path.isNotEmpty) 'grpc-service-name': path};
        } else if (_network == 'httpupgrade') {
          map['network'] = 'httpupgrade';
          map['httpupgrade-opts'] = {
            if (path.isNotEmpty) 'path': path,
            if (host.isNotEmpty) 'headers': {'Host': host},
          };
        }
        break;

      case ManualProtocol.vmess:
        map['uuid'] = secret;
        map['alterId'] = 0;
        map['cipher'] = 'auto';
        if (_security == 'tls') {
          map['tls'] = true;
          map['skip-cert-verify'] = _skipCertVerify;
          if (sni.isNotEmpty) map['servername'] = sni;
        }
        if (_network == 'ws') {
          map['network'] = 'ws';
          map['ws-opts'] = {
            if (path.isNotEmpty) 'path': path,
            if (host.isNotEmpty) 'headers': {'Host': host},
          };
        } else if (_network == 'grpc') {
          map['network'] = 'grpc';
          map['grpc-opts'] = {if (path.isNotEmpty) 'grpc-service-name': path};
        }
        break;

      case ManualProtocol.ss:
        map['cipher'] = _cipherCtrl.text.trim().isNotEmpty
            ? _cipherCtrl.text.trim()
            : 'aes-256-gcm';
        map['password'] = secret;
        break;

      case ManualProtocol.ssr:
        map['cipher'] = _cipherCtrl.text.trim().isNotEmpty
            ? _cipherCtrl.text.trim()
            : 'aes-256-cfb';
        map['password'] = secret;
        map['protocol'] = 'auth_aes128_md5';
        map['obfs'] = 'tls1.2_ticket_auth';
        break;

      case ManualProtocol.trojan:
        map['password'] = secret;
        map['skip-cert-verify'] = _skipCertVerify;
        if (sni.isNotEmpty) map['sni'] = sni;
        if (_network == 'ws') {
          map['network'] = 'ws';
          map['ws-opts'] = {if (path.isNotEmpty) 'path': path};
        }
        break;

      case ManualProtocol.trojanGo:
        map['type'] = 'trojan';
        map['password'] = secret;
        map['skip-cert-verify'] = _skipCertVerify;
        if (sni.isNotEmpty) map['sni'] = sni;
        map['network'] = 'ws';
        map['ws-opts'] = {
          'path': path.isNotEmpty ? path : '/',
          if (host.isNotEmpty) 'headers': {'Host': host},
        };
        break;

      case ManualProtocol.hysteria:
        map['auth_str'] = secret;
        map['up'] = _flowCtrl.text.trim().isNotEmpty
            ? _flowCtrl.text.trim()
            : '30 Mbps';
        map['down'] = _cipherCtrl.text.trim().isNotEmpty
            ? _cipherCtrl.text.trim()
            : '100 Mbps';
        if (sni.isNotEmpty) map['sni'] = sni;
        if (path.isNotEmpty) map['obfs'] = path;
        map['protocol'] = 'udp';
        map['skip-cert-verify'] = _skipCertVerify;
        break;

      case ManualProtocol.hysteria2:
        map['password'] = secret;
        map['skip-cert-verify'] = _skipCertVerify;
        if (sni.isNotEmpty) map['sni'] = sni;
        break;

      case ManualProtocol.tuic:
        map['uuid'] = secret;
        map['password'] = _hostCtrl.text.trim();
        map['congestion-controller'] = 'bbr';
        map['udp-relay-mode'] = 'native';
        map['skip-cert-verify'] = _skipCertVerify;
        if (sni.isNotEmpty) map['sni'] = sni;
        break;

      case ManualProtocol.wireguard:
        map['private-key'] = secret;
        map['public-key'] = _pbkCtrl.text.trim();
        map['ip'] = _pathCtrl.text.trim().isNotEmpty
            ? _pathCtrl.text.trim()
            : '10.0.0.2';
        map['remote-dns-resolve'] = true;
        break;

      case ManualProtocol.amneziaWg:
        map['type'] = 'wireguard';
        map['private-key'] = secret;
        map['public-key'] = _pbkCtrl.text.trim();
        map['ip'] = _pathCtrl.text.trim().isNotEmpty
            ? _pathCtrl.text.trim()
            : '10.0.0.2';
        map['remote-dns-resolve'] = true;
        map['jc'] = int.tryParse(_jcCtrl.text.trim()) ?? 4;
        map['jmin'] = int.tryParse(_jminCtrl.text.trim()) ?? 40;
        map['jmax'] = int.tryParse(_jmaxCtrl.text.trim()) ?? 70;
        map['s1'] = int.tryParse(_s1Ctrl.text.trim()) ?? 0;
        map['s2'] = int.tryParse(_s2Ctrl.text.trim()) ?? 0;
        map['h1'] = int.tryParse(_h1Ctrl.text.trim()) ?? 1;
        map['h2'] = int.tryParse(_h2Ctrl.text.trim()) ?? 2;
        map['h3'] = int.tryParse(_h3Ctrl.text.trim()) ?? 3;
        map['h4'] = int.tryParse(_h4Ctrl.text.trim()) ?? 4;
        break;

      case ManualProtocol.snell:
        map['psk'] = secret;
        map['version'] = _snellVersion;
        map['udp'] = _snellVersion >= 3 && _udp;
        if (_snellVersion >= 4) {
          map['reuse'] = _snellReuse;
        }
        if (_snellVersion == 6) {
          map['mode'] = _snellMode;
        } else if (_security != 'none') {
          map['obfs-opts'] = {
            'mode': _security,
            if (sni.isNotEmpty) 'host': sni,
          };
        }
        break;

      case ManualProtocol.mieru:
        final binding = _portCtrl.text.trim();
        if (binding.contains('-')) {
          map.remove('port');
          map['port-range'] = binding;
        }
        map['transport'] = _mieruTransport;
        map['username'] = host;
        map['password'] = secret;
        break;

      case ManualProtocol.ssh:
        map['username'] = _hostCtrl.text.trim().isNotEmpty
            ? _hostCtrl.text.trim()
            : 'root';
        map['password'] = secret;
        break;

      case ManualProtocol.shadowTls:
        map['password'] = secret;
        map['sni'] = sni;
        map['version'] = int.tryParse(_flowCtrl.text.trim()) ?? 3;
        break;

      case ManualProtocol.juicity:
        map['uuid'] = secret;
        map['password'] = _hostCtrl.text.trim();
        map['sni'] = sni;
        map['congestion-control'] = 'bbr';
        map['allow-insecure'] = _skipCertVerify;
        break;

      case ManualProtocol.naive:
        map['username'] = _hostCtrl.text.trim();
        map['password'] = secret;
        map['udp-over-tcp'] = _naiveUdpOverTcp;
        map['udp'] = _naiveUdp;
        if (sni.isNotEmpty) map['sni'] = sni;
        break;

      case ManualProtocol.socks5:
      case ManualProtocol.http:
        if (secret.isNotEmpty) map['password'] = secret;
        if (_hostCtrl.text.trim().isNotEmpty) {
          map['username'] = _hostCtrl.text.trim();
        }
        if (_security == 'tls') map['tls'] = true;
        break;

      case ManualProtocol.direct:
      case ManualProtocol.custom:
        break;
    }

    return map;
  }

  @override
  Widget build(BuildContext context) {
    return GlassAlertDialog(
      title: Row(
        children: [
          const Icon(Icons.edit_note_rounded, color: Colors.blueAccent),
          const SizedBox(width: FluxoraSpacing.sm),
          // item 4 — unwrapped this dialog title overflowed by 24 px at 280 dp
          // under the 1.4x text scale.
          Flexible(
            child: Text(
              context.l10n.manualAddNode,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部留白：第一个字段的浮动标签画在边框之上，紧贴内容顶部
              // 会被裁掉一半（"节点协议"显示不全就是这个原因）。
              const SizedBox(height: 10),
              // Protocol Picker
              DropdownButtonFormField<ManualProtocol>(
                key: ValueKey(_protocol),
                // RC.7: without this the button sizes to its content and the
                // decorator's internal Row overflows by up to 181 px in a
                // narrow window.
                isExpanded: true,
                initialValue: _protocol,
                decoration: InputDecoration(
                  labelText: context.l10n.nodeProtocol,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: FluxoraSpacing.md,
                    vertical: FluxoraSpacing.sm,
                  ),
                ),
                items: ManualProtocol.values.where((p) => p.kernelSupported).map((
                  p,
                ) {
                  return DropdownMenuItem(
                    value: p,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.badgeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: FluxoraSpacing.sm),
                        // item 4 — long protocol names overflowed the dropdown
                        // by 2.8 px at 280 dp under the 1.4x text scale.
                        Flexible(
                          child: Text(
                            p.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) _onProtocolChanged(val);
                },
              ),
              const SizedBox(height: FluxoraSpacing.md),

              if (_protocol == ManualProtocol.custom) ...[
                Text(
                  context.l10n.customConfigHintText,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: FluxoraSpacing.sm),
                TextField(
                  controller: _customConfigCtrl,
                  maxLines: 10,
                  decoration: InputDecoration(
                    labelText: context.l10n.customConfigLabel,
                    hintText:
                        'name: Custom_01\ntype: wireguard\nserver: 1.2.3.4\n...',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ] else if (_protocol == ManualProtocol.direct) ...[
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: context.l10n.nodeNameLabel,
                    hintText: 'DIRECT_NODE',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ] else ...[
                // Name
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: context.l10n.nodeNameLabel,
                    hintText: context.l10n.nodeNameHint(_protocol.displayName),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: FluxoraSpacing.md),

                // Keep the port field wide enough for localized labels and
                // large text on phones; retain the compact row on desktop.
                LayoutBuilder(
                  builder: (context, constraints) {
                    final serverField = TextField(
                      controller: _serverCtrl,
                      decoration: InputDecoration(
                        labelText: context.l10n.serverAddressLabel,
                        hintText: context.l10n.serverAddressHint,
                        border: const OutlineInputBorder(),
                      ),
                    );
                    final portField = TextField(
                      controller: _portCtrl,
                      keyboardType: _protocol == ManualProtocol.mieru
                          ? TextInputType.text
                          : TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.portLabel,
                        hintText: _protocol == ManualProtocol.mieru
                            ? '2090-2099'
                            : null,
                        border: const OutlineInputBorder(),
                      ),
                    );
                    if (MediaQuery.sizeOf(context).width < 600 ||
                        constraints.maxWidth < 400) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          serverField,
                          const SizedBox(height: FluxoraSpacing.md),
                          portField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(flex: 3, child: serverField),
                        const SizedBox(width: FluxoraSpacing.sm),
                        Expanded(flex: 1, child: portField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: FluxoraSpacing.md),

                // Secret (UUID / Password / PrivateKey)
                if (_protocol != ManualProtocol.direct) ...[
                  TextField(
                    controller: _uuidPasswordCtrl,
                    decoration: InputDecoration(
                      labelText: switch (_protocol) {
                        ManualProtocol.vless || ManualProtocol.vmess => 'UUID',
                        ManualProtocol.wireguard ||
                        ManualProtocol.amneziaWg => context.l10n.privateKey,
                        ManualProtocol.snell => context.l10n.pskKey,
                        _ => context.l10n.passwordAuth,
                      },
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // SSH or Juicity or Naive Username / Password
                if (_protocol == ManualProtocol.ssh ||
                    _protocol == ManualProtocol.mieru ||
                    _protocol == ManualProtocol.juicity ||
                    _protocol == ManualProtocol.naive ||
                    _protocol == ManualProtocol.socks5 ||
                    _protocol == ManualProtocol.http) ...[
                  TextField(
                    controller: _hostCtrl,
                    decoration: InputDecoration(
                      labelText: switch (_protocol) {
                        ManualProtocol.juicity => context.l10n.juicityPassword,
                        ManualProtocol.mieru => context.l10n.username,
                        _ => context.l10n.usernameOptional,
                      },
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                if (_protocol == ManualProtocol.mieru)
                  DropdownButtonFormField<String>(
                    initialValue: _mieruTransport,
                    decoration: InputDecoration(
                      labelText: context.l10n.networkLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'TCP', child: Text('TCP')),
                      DropdownMenuItem(value: 'UDP', child: Text('UDP')),
                    ],
                    onChanged: (value) =>
                        setState(() => _mieruTransport = value ?? 'TCP'),
                  ),

                // Protocol-specific fields
                if (_protocol == ManualProtocol.vless ||
                    _protocol == ManualProtocol.vmess ||
                    _protocol == ManualProtocol.trojan) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('net_$_network'),
                          // RC.7: see the protocol picker above.
                          isExpanded: true,
                          initialValue: _network,
                          decoration: InputDecoration(
                            labelText: context.l10n.networkLabel,
                            border: const OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'tcp', child: Text('TCP')),
                            DropdownMenuItem(
                              value: 'ws',
                              child: Text('WebSocket'),
                            ),
                            DropdownMenuItem(
                              value: 'grpc',
                              child: Text('gRPC'),
                            ),
                            DropdownMenuItem(
                              value: 'httpupgrade',
                              child: Text('HTTPUpgrade'),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _network = val ?? 'tcp'),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('sec_$_security'),
                          // RC.7: see the protocol picker above.
                          isExpanded: true,
                          initialValue: _security,
                          decoration: InputDecoration(
                            labelText: context.l10n.securityLabel,
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'none',
                              child: Text(context.l10n.securityNonePlain),
                            ),
                            const DropdownMenuItem(
                              value: 'tls',
                              child: Text('TLS'),
                            ),
                            if (_protocol == ManualProtocol.vless)
                              const DropdownMenuItem(
                                value: 'reality',
                                child: Text('REALITY'),
                              ),
                          ],
                          onChanged: (val) =>
                              setState(() => _security = val ?? 'none'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // Snell obfs
                if (_protocol == ManualProtocol.snell) ...[
                  Row(
                    children: [
                      if (_snellVersion != 6)
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('snell_obfs_$_security'),
                            isExpanded: true,
                            initialValue: _security,
                            decoration: InputDecoration(
                              labelText: context.l10n.obfsModeLabel,
                              border: const OutlineInputBorder(),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'none',
                                child: Text(context.l10n.obfsNoneOff),
                              ),
                              DropdownMenuItem(
                                value: 'http',
                                child: Text('HTTP'),
                              ),
                              DropdownMenuItem(
                                value: 'tls',
                                child: Text('TLS'),
                              ),
                            ],
                            onChanged: (val) =>
                                setState(() => _security = val ?? 'none'),
                          ),
                        ),
                      if (_snellVersion != 6)
                        const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue: _snellVersion,
                          decoration: InputDecoration(
                            labelText: context.l10n.snellVersion,
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            for (var version = 1; version <= 6; version++)
                              DropdownMenuItem(
                                value: version,
                                child: Text('$version'),
                              ),
                          ],
                          onChanged: (version) {
                            if (version != null) {
                              setState(() => _snellVersion = version);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_snellVersion == 6) ...[
                    const SizedBox(height: FluxoraSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _snellMode,
                      decoration: InputDecoration(
                        labelText: context.l10n.uiSnellV6Mode,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'default',
                          child: Text(context.l10n.defaultText),
                        ),
                        DropdownMenuItem(
                          value: 'unshaped',
                          child: Text(context.l10n.uiUnshaped),
                        ),
                      ],
                      onChanged: (mode) {
                        if (mode != null) setState(() => _snellMode = mode);
                      },
                    ),
                  ],
                  if (_snellVersion >= 4)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.uiReuseConnections),
                      value: _snellReuse,
                      onChanged: (value) => setState(() => _snellReuse = value),
                    ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // REALITY fields
                if (_protocol == ManualProtocol.vless &&
                    _security == 'reality') ...[
                  TextField(
                    controller: _pbkCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.realityPublicKey,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _sidCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Short ID',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _flowCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Flow',
                            hintText: 'xtls-rprx-vision',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // SNI field for TLS / REALITY / Trojan / Hysteria / Juicity / ShadowTLS / Naive
                if ((_protocol == ManualProtocol.vless &&
                        _security != 'none') ||
                    (_protocol == ManualProtocol.vmess && _security == 'tls') ||
                    _protocol == ManualProtocol.trojan ||
                    _protocol == ManualProtocol.trojanGo ||
                    _protocol == ManualProtocol.hysteria ||
                    _protocol == ManualProtocol.hysteria2 ||
                    _protocol == ManualProtocol.tuic ||
                    _protocol == ManualProtocol.shadowTls ||
                    _protocol == ManualProtocol.juicity ||
                    _protocol == ManualProtocol.naive ||
                    (_protocol == ManualProtocol.snell &&
                        _snellVersion != 6 &&
                        _security != 'none')) ...[
                  TextField(
                    controller: _sniCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.sniLabel,
                      hintText: context.l10n.sniHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // WebSocket Path / Host
                if (_network == 'ws' ||
                    _network == 'httpupgrade' ||
                    _protocol == ManualProtocol.trojanGo) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pathCtrl,
                          decoration: InputDecoration(
                            labelText: context.l10n.uiNodePath,
                            hintText: '/ws',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _hostCtrl,
                          decoration: InputDecoration(
                            labelText: context.l10n.host,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // SS / SSR Cipher
                if (_protocol == ManualProtocol.ss ||
                    _protocol == ManualProtocol.ssr) ...[
                  TextField(
                    controller: _cipherCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.cipherLabel,
                      hintText: 'aes-256-gcm / chacha20-poly1305',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // Hysteria 1 rates
                if (_protocol == ManualProtocol.hysteria) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _flowCtrl,
                          decoration: InputDecoration(
                            labelText: context.l10n.upLabel,
                            hintText: '30 Mbps',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _cipherCtrl,
                          decoration: InputDecoration(
                            labelText: context.l10n.downLabel,
                            hintText: '100 Mbps',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // WireGuard & AmneziaWG fields
                if (_protocol == ManualProtocol.wireguard ||
                    _protocol == ManualProtocol.amneziaWg) ...[
                  TextField(
                    controller: _pbkCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.peerPublicKey,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  TextField(
                    controller: _pathCtrl,
                    decoration: InputDecoration(
                      labelText: context.l10n.localIpLabel,
                      hintText: '10.0.0.2',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // AmneziaWG 2/3 Obfuscation Parameters
                if (_protocol == ManualProtocol.amneziaWg) ...[
                  Text(
                    context.l10n.amneziaObfsParams,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: FluxoraFontSize.compact,
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _jcCtrl,
                          decoration: InputDecoration(
                            labelText: context.l10n.jcLabel,
                            hintText: '4',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _jminCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Jmin',
                            hintText: '40',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _jmaxCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Jmax',
                            hintText: '70',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _s1Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'S1',
                            hintText: '0',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _s2Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'S2',
                            hintText: '0',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _h1Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'H1',
                            hintText: '1',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _h2Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'H2',
                            hintText: '2',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _h3Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'H3',
                            hintText: '3',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _h4Ctrl,
                          decoration: const InputDecoration(
                            labelText: 'H4',
                            hintText: '4',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // Options
                if (_protocol == ManualProtocol.naive) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.enableUdpOverTcp),
                    value: _naiveUdpOverTcp,
                    onChanged: (value) =>
                        setState(() => _naiveUdpOverTcp = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.enableUdpForwarding),
                    value: _naiveUdp,
                    onChanged: (value) => setState(() => _naiveUdp = value),
                  ),
                ] else if (_protocol != ManualProtocol.snell ||
                    _snellVersion >= 3)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.enableUdpForwarding),
                    value: _udp,
                    onChanged: (v) => setState(() => _udp = v),
                  ),
                if (_protocol != ManualProtocol.snell &&
                    _protocol != ManualProtocol.naive &&
                    _protocol != ManualProtocol.mieru)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.skipCertVerify),
                    subtitle: Text(
                      context.l10n.skipCertVerifyDesc,
                      style: const TextStyle(fontSize: 11),
                    ),
                    value: _skipCertVerify,
                    onChanged: (v) => setState(() => _skipCertVerify = v),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (_protocol != ManualProtocol.custom &&
                      _protocol != ManualProtocol.direct &&
                      _serverCtrl.text.trim().isEmpty) {
                    context.showSnackBar(context.l10n.serverAddressRequired);
                    return;
                  }
                  if (_protocol == ManualProtocol.snell) {
                    final length = utf8
                        .encode(_uuidPasswordCtrl.text.trim())
                        .length;
                    if (length == 0 ||
                        (_snellVersion == 6 && (length < 12 || length > 255))) {
                      context.showSnackBar(
                        _snellVersion == 6
                            ? (context.l10n.uiSnellV6PSKMustBeBytes)
                            : context.l10n.emptyTip(context.l10n.pskKey),
                      );
                      return;
                    }
                  }
                  if (_protocol == ManualProtocol.mieru) {
                    if (!ManualProxyHelper.validMieruPort(
                      _portCtrl.text.trim(),
                    )) {
                      context.showSnackBar(
                        context.l10n.uiEnterAValidPortOrPortRange,
                      );
                      return;
                    }
                    if (_hostCtrl.text.trim().isEmpty ||
                        _uuidPasswordCtrl.text.trim().isEmpty) {
                      context.showSnackBar(
                        context.l10n.emptyTip(
                          _hostCtrl.text.trim().isEmpty
                              ? context.l10n.username
                              : context.l10n.password,
                        ),
                      );
                      return;
                    }
                  }
                  final proxyMap = _buildProxyMap();
                  if (proxyMap == null) {
                    context.showSnackBar(context.l10n.formatError);
                    return;
                  }
                  if (ManualProxyHelper.unsupportedStandalone(proxyMap)) {
                    context.showSnackBar(
                      context.l10n.nodeStandaloneUnsupported,
                    );
                    return;
                  }
                  setState(() => _saving = true);
                  try {
                    final updated =
                        await ManualProxyHelper.addOrUpdateProxiesToProfile(
                          widget.profile,
                          [proxyMap],
                        );
                    if (!mounted || !context.mounted) return;
                    widget.onSaved(updated);
                    Navigator.of(context).pop();
                  } catch (error) {
                    if (context.mounted) {
                      context.showSnackBar(
                        redactDiagnosticText(error.formatError),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(context.l10n.saveNode),
        ),
      ],
    );
  }
}
