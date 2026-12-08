import 'dart:convert';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/node_share_link.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';
import 'package:fluxora/views/proxies/node_details_dialog.dart';

class ProfileNodesView extends StatefulWidget {
  final Profile profile;

  const ProfileNodesView({super.key, required this.profile});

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

  @override
  State<ProfileNodesView> createState() => _ProfileNodesViewState();
}

enum _NodeSortMode { original, name, protocol, delay }

class _ProfileNodesViewState extends State<ProfileNodesView> {
  late Profile _profile;
  List<Map<String, dynamic>> _proxies = [];

  /// 批量导出：进入选择模式后按节点名记录勾选项。
  bool _exportMode = false;
  final Set<String> _selected = {};
  bool _isLoading = true;
  final Map<String, int?> _delays = {};
  _NodeSortMode _sortMode = _NodeSortMode.original;
  bool _batchTesting = false;
  bool _cancelBatch = false;
  int _batchDone = 0;
  int _batchTotal = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _protocolFilter;
  bool _onlyFailed = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadProxies();
  }

  Future<void> _loadProxies() async {
    setState(() => _isLoading = true);
    final list =
        ProfileNodesView.proxiesOverrideForTest ??
        await ManualProxyHelper.getProfileProxies(_profile);
    if (mounted) {
      final names = {
        for (final proxy in list)
          if (proxy['name'] is String) proxy['name'] as String,
      };
      setState(() {
        _proxies = list;
        _delays.removeWhere((name, _) => !names.contains(name));
        _isLoading = false;
      });
    }
  }

  Future<void> _handleDeleteProxy(String proxyName) async {
    final confirm = await globalState.showMessage(
      title: appLocalizations.confirmDelete,
      message: TextSpan(text: appLocalizations.confirmDeleteNodeMsg(proxyName)),
    );
    if (confirm != true || !mounted) return;
    await _deleteNames({proxyName});
  }

  Future<void> _showBatchImportDialog() async {
    final controller = TextEditingController();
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
                      // 只列内核真正支持的协议：trojan-go / awg / juicity / naive
                      // 是 sing-box 的东西，导入进来也加载不了。
                      'vmess://, vless://, ss://, ssr://, trojan://, hy2://, hysteria://, tuic://, '
                      'wireguard://, snell://, mierus://, anytls://, ssh://, shadow-tls://, socks5://, http://, direct://',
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
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(appLocalizations.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  if (_isLoading) return;
                  final text = controller.text.trim();
                  if (text.isEmpty) return;
                  final parsedList = ManualProxyHelper.parseMultipleLinks(text);
                  if (parsedList.isEmpty) {
                    if (ctx.mounted) {
                      ctx.showSnackBar(appLocalizations.batchImportParseFailed);
                    }
                    return;
                  }
                  setState(() => _isLoading = true);
                  try {
                    final updated =
                        await ManualProxyHelper.addOrUpdateProxiesToProfile(
                          _profile,
                          parsedList,
                        );
                    if (!mounted) return;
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
                    if (ctx.mounted) {
                      ctx.showSnackBar(redactDiagnosticText(error.toString()));
                    }
                  } finally {
                    if (mounted) setState(() => _isLoading = false);
                  }
                },
                child: Text(appLocalizations.confirmImport),
              ),
            ],
          );
        },
      );
    } finally {
      await dialogRoute?.completed;
      controller.dispose();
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

  bool get _isActiveProfile =>
      globalState.config.currentProfileId == _profile.id;

  String get _testUrl {
    final configured = globalState.config.appSetting.testUrl.trim();
    return configured.isEmpty ? defaultTestUrl : configured;
  }

  Future<void> _testProxy(String name) async {
    if (_delays[name] == 0) return;
    if (!_isActiveProfile) {
      if (mounted) {
        context.showSnackBar(appLocalizations.nodeTestUnavailable);
      }
      return;
    }
    setState(() => _delays[name] = 0);
    try {
      final result = await clashCore.getDelay(_testUrl, name);
      final value = result.value;
      if (!mounted) return;
      setState(() {
        _delays[name] = value == null || value <= 0 ? -1 : value;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _delays[name] = -1);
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
    final names = _sortedProxies
        .map((proxy) => proxy['name']?.toString())
        .whereType<String>()
        .toList();
    if (names.isEmpty) return;
    setState(() {
      _batchTesting = true;
      _cancelBatch = false;
      _batchDone = 0;
      _batchTotal = names.length;
    });
    var next = 0;
    Future<void> worker() async {
      while (true) {
        if (_cancelBatch) return;
        final index = next++;
        if (index >= names.length) return;
        await _testProxy(names[index]);
        if (!mounted) return;
        setState(() => _batchDone++);
      }
    }

    await Future.wait(List.generate(4, (_) => worker()));
    if (!mounted) return;
    setState(() => _batchTesting = false);
  }

  List<Map<String, dynamic>> get _sortedProxies {
    final delays = ProfileNodesView.delaysOverrideForTest ?? _delays;
    final query = _query.trim().toLowerCase();
    final list = _proxies.where((proxy) {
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
        return list;
      case _NodeSortMode.name:
        list.sort((a, b) {
          final aName = a['name']?.toString() ?? '';
          final bName = b['name']?.toString() ?? '';
          // Same rule as the proxies page (`AppController._sortOfName`, E4):
          // first-character pinyin compared case-insensitively, then the whole
          // name by code point. Both pages must agree on one order.
          final byPinyin = utils.sortByChar(
            utils.getPinyin(aName),
            utils.getPinyin(bName),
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
    return list;
  }

  void _toggleSelected(String name) {
    setState(() {
      if (!_selected.remove(name)) _selected.add(name);
    });
  }

  /// 把勾选的节点转成分享链接并放进剪贴板。
  ///
  /// 复制而不是只展示：这些链接的用途就是粘到导入框里，剪贴板是最近的一步。
  Future<void> _exportSelected() async {
    final chosen = _proxies
        .where((p) => _selected.contains(p['name']?.toString() ?? ''))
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

  List<String> get _protocols {
    final values = {
      for (final proxy in _proxies)
        if (proxy['type'] is String) (proxy['type'] as String).toUpperCase(),
    }.toList()..sort();
    return values;
  }

  void _clearResults() {
    setState(_delays.clear);
  }

  String _fingerprint(Map<String, dynamic> proxy) {
    const keys = [
      'type',
      'server',
      'port',
      'uuid',
      'password',
      'cipher',
      'network',
      'servername',
      'sni',
      'flow',
      'auth',
      'username',
      'ws-opts',
      'grpc-opts',
      'reality-opts',
    ];
    return keys.map((key) => '$key=${jsonEncode(proxy[key])}').join('|');
  }

  List<List<Map<String, dynamic>>> get _duplicateGroups {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final proxy in _proxies) {
      groups.putIfAbsent(_fingerprint(proxy), () => []).add(proxy);
    }
    return groups.values.where((group) => group.length > 1).toList();
  }

  Future<void> _deleteNames(Set<String> names) async {
    if (names.isEmpty) return;
    try {
      final result = await ManualProxyHelper.deleteProxiesFromProfile(
        _profile,
        names,
      );
      if (!mounted) return;
      setState(() {
        _profile = result.profile;
        _delays.removeWhere((name, _) => names.contains(name));
        _selected.removeWhere(names.contains);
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
      if (globalState.config.currentProfileId == _profile.id) {
        globalState.appController.applyProfileDebounce(silence: true);
      }
      if (mounted) {
        context.showNotifier(appLocalizations.nodeDeletedCount(result.removed));
      }
    } catch (error) {
      if (mounted) context.showNotifier(redactDiagnosticText(error.toString()));
    }
  }

  Future<void> _deleteDuplicates() async {
    final groups = _duplicateGroups;
    if (groups.isEmpty) {
      context.showSnackBar(appLocalizations.nodeDuplicatesNone);
      return;
    }
    final names = <String>{
      for (final group in groups)
        for (final proxy in group.skip(1))
          if (proxy['name'] is String) proxy['name'] as String,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        title: Text(appLocalizations.nodeDeleteDuplicates),
        content: Text(
          '${appLocalizations.nodeDuplicatesFound(groups.length)}\n'
          '${appLocalizations.nodeDuplicatesDelete(names.length)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(appLocalizations.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await _deleteNames(names);
  }

  Future<void> _cleanUnavailable() async {
    final names = <String>{
      for (final proxy in _proxies)
        if ((_delays[proxy['name']?.toString() ?? ''] ?? 0) < 0)
          proxy['name']?.toString() ?? '',
    }..removeWhere((name) => name.isEmpty);
    if (names.isEmpty) {
      context.showSnackBar(appLocalizations.nodeCleanUnavailableNone);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        title: Text(appLocalizations.nodeCleanUnavailable),
        content: Text(
          appLocalizations.nodeCleanUnavailableConfirm(names.length),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(appLocalizations.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await _deleteNames(names);
  }

  Future<void> _updateSubscription() async {
    if (_profile.url.isEmpty) return;
    await globalState.appController.updateProfile(_profile);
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
    final type = proxy['type']?.toString().toUpperCase() ?? 'PROXY';
    final server = proxy['server']?.toString() ?? '';
    final port = proxy['port']?.toString() ?? '';
    final protoColor = _getProtocolColor(type);
    final selected = _selected.contains(name);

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
        onTap: _exportMode ? () => _toggleSelected(name) : null,
        onLongPress: () {
          if (_exportMode) {
            _toggleSelected(name);
            return;
          }
          showNodeDetailsDialog(
            context,
            proxyName: name,
            profileId: _profile.id,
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
                  if (!_exportMode)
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
                      onPressed: () => _handleDeleteProxy(name),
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
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: FluxoraSpacing.sm),
              Row(
                children: [
                  if (!_exportMode)
                    FluxoraLatencyBadge(
                      delay: _delays[name],
                      dense: true,
                      timeoutLabel: appLocalizations.timeoutLabel,
                      onTap: () => _testProxy(name),
                    ),
                  const Spacer(),
                  if (_exportMode)
                    Checkbox(
                      value: selected,
                      onChanged: (_) => _toggleSelected(name),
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
    return CommonScaffold(
      actionsInCapsule: !_exportMode,
      titleWidget: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: EmojiText(
          appLocalizations.nodeManagement(_profile.label ?? _profile.id),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.link_rounded),
          tooltip: appLocalizations.batchImportLinks,
          onPressed: _showBatchImportDialog,
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded),
          tooltip: appLocalizations.refresh,
          onPressed: _loadProxies,
        ),
        PopupMenuButton<Object>(
          icon: const Icon(Icons.more_vert),
          tooltip: appLocalizations.more,
          onSelected: (value) {
            if (value is _NodeSortMode) {
              setState(() => _sortMode = value);
            } else if (value == 'test') {
              _testAll();
            } else if (value == 'clear') {
              _clearResults();
            } else if (value == 'update') {
              _updateSubscription();
            } else if (value == 'duplicates') {
              _deleteDuplicates();
            } else if (value == 'clean') {
              _cleanUnavailable();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'update',
              enabled: _profile.url.isNotEmpty,
              child: Text(appLocalizations.nodeUpdateSubscription),
            ),
            PopupMenuItem(
              value: 'duplicates',
              child: Text(appLocalizations.nodeDeleteDuplicates),
            ),
            PopupMenuItem(
              value: 'clean',
              child: Text(appLocalizations.nodeCleanUnavailable),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'test',
              child: Text(
                _batchTesting
                    ? appLocalizations.nodeTestCancel
                    : appLocalizations.nodeTestAll,
              ),
            ),
            const PopupMenuDivider(),
            CheckedPopupMenuItem(
              value: _NodeSortMode.original,
              checked: _sortMode == _NodeSortMode.original,
              child: Text(appLocalizations.nodeSortDefault),
            ),
            CheckedPopupMenuItem(
              value: _NodeSortMode.name,
              checked: _sortMode == _NodeSortMode.name,
              child: Text(appLocalizations.nodeSortName),
            ),
            CheckedPopupMenuItem(
              value: _NodeSortMode.protocol,
              checked: _sortMode == _NodeSortMode.protocol,
              child: Text(appLocalizations.nodeSortProtocol),
            ),
            CheckedPopupMenuItem(
              value: _NodeSortMode.delay,
              checked: _sortMode == _NodeSortMode.delay,
              child: Text(appLocalizations.nodeSortDelay),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'clear',
              enabled: _delays.isNotEmpty,
              child: Text(appLocalizations.nodeClearResults),
            ),
          ],
        ),
        if (_exportMode) ...[
          IconButton(
            icon: const Icon(Icons.select_all_rounded),
            tooltip: appLocalizations.nodeSelectAll,
            onPressed: () {
              setState(() {
                _selected
                  ..clear()
                  ..addAll(_proxies.map((p) => p['name']?.toString() ?? ''));
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: appLocalizations.nodeExport,
            onPressed: _exportSelected,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: appLocalizations.cancel,
            onPressed: () => setState(() {
              _exportMode = false;
              _selected.clear();
            }),
          ),
        ] else
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: appLocalizations.nodeExport,
            onPressed: () => setState(() => _exportMode = true),
          ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _showAddManualNodeDialog,
        icon: const Icon(Icons.add_rounded),
        label: Text(appLocalizations.manualAddNode),
      ),
      body: Column(
        children: [
          _filterBar(context),
          if (_batchTesting) _batchBanner(context),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _proxies.isEmpty
                ? _emptyState(context)
                : LayoutBuilder(
                    builder: (ctx, constraints) {
                      if (visibleProxies.isEmpty) {
                        return Center(
                          child: Text(appLocalizations.nodeNoMatches),
                        );
                      }
                      if (constraints.maxWidth < 700) {
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: FluxoraSpacing.lg,
                            vertical: FluxoraSpacing.sm,
                          ),
                          itemCount: visibleProxies.length,
                          itemBuilder: (_, index) =>
                              _nodeCard(context, visibleProxies[index]),
                        );
                      }
                      return GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FluxoraSpacing.lg,
                          vertical: FluxoraSpacing.sm,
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

  Map<String, dynamic> _buildProxyMap() {
    if (_protocol == ManualProtocol.custom) {
      try {
        final loaded = loadYaml(_customConfigCtrl.text.trim());
        if (loaded is Map) {
          return ManualProxyHelper.deepConvertYamlMap(loaded);
        }
      } catch (_) {}
      return {
        'name': 'Custom_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'direct',
      };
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
        map['type'] = 'http';
        map['username'] = _hostCtrl.text.trim();
        map['password'] = secret;
        map['tls'] = true;
        if (sni.isNotEmpty) map['sni'] = sni;
        map['skip-cert-verify'] = _skipCertVerify;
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
              appLocalizations.manualAddNode,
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
                  labelText: appLocalizations.nodeProtocol,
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
                  appLocalizations.customConfigHintText,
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
                    labelText: appLocalizations.customConfigLabel,
                    hintText:
                        'name: Custom_01\ntype: wireguard\nserver: 1.2.3.4\n...',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ] else if (_protocol == ManualProtocol.direct) ...[
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: appLocalizations.nodeNameLabel,
                    hintText: 'DIRECT_NODE',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ] else ...[
                // Name
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: appLocalizations.nodeNameLabel,
                    hintText: appLocalizations.nodeNameHint(
                      _protocol.displayName,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: FluxoraSpacing.md),

                // Server & Port
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _serverCtrl,
                        decoration: InputDecoration(
                          labelText: appLocalizations.serverAddressLabel,
                          hintText: appLocalizations.serverAddressHint,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: FluxoraSpacing.sm),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _portCtrl,
                        keyboardType: _protocol == ManualProtocol.mieru
                            ? TextInputType.text
                            : TextInputType.number,
                        decoration: InputDecoration(
                          labelText: appLocalizations.portLabel,
                          hintText: _protocol == ManualProtocol.mieru
                              ? '2090-2099'
                              : null,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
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
                        ManualProtocol.amneziaWg => appLocalizations.privateKey,
                        ManualProtocol.snell => appLocalizations.pskKey,
                        _ => appLocalizations.passwordAuth,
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
                        ManualProtocol.juicity =>
                          appLocalizations.juicityPassword,
                        ManualProtocol.mieru => appLocalizations.username,
                        _ => appLocalizations.usernameOptional,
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
                      labelText: appLocalizations.networkLabel,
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
                            labelText: appLocalizations.networkLabel,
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
                            labelText: appLocalizations.securityLabel,
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'none',
                              child: Text(appLocalizations.securityNonePlain),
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
                              labelText: appLocalizations.obfsModeLabel,
                              border: const OutlineInputBorder(),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'none',
                                child: Text(appLocalizations.obfsNoneOff),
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
                            labelText: appLocalizations.snellVersion,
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
                        labelText:
                            Localizations.localeOf(context).languageCode == 'zh'
                            ? 'Snell v6 模式'
                            : 'Snell v6 mode',
                        border: const OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'default',
                          child: Text('Default'),
                        ),
                        DropdownMenuItem(
                          value: 'unshaped',
                          child: Text('Unshaped'),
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
                      title: Text(
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? '复用连接'
                            : 'Reuse connections',
                      ),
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
                      labelText: appLocalizations.realityPublicKey,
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
                      labelText: appLocalizations.sniLabel,
                      hintText: appLocalizations.sniHint,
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
                          decoration: const InputDecoration(
                            labelText: 'Path',
                            hintText: '/ws',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: FluxoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _hostCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Host',
                            border: OutlineInputBorder(),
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
                      labelText: appLocalizations.cipherLabel,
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
                            labelText: appLocalizations.upLabel,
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
                            labelText: appLocalizations.downLabel,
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
                      labelText: appLocalizations.peerPublicKey,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.sm),
                  TextField(
                    controller: _pathCtrl,
                    decoration: InputDecoration(
                      labelText: appLocalizations.localIpLabel,
                      hintText: '10.0.0.2',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FluxoraSpacing.md),
                ],

                // AmneziaWG 2/3 Obfuscation Parameters
                if (_protocol == ManualProtocol.amneziaWg) ...[
                  Text(
                    appLocalizations.amneziaObfsParams,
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
                            labelText: appLocalizations.jcLabel,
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
                if (_protocol != ManualProtocol.snell || _snellVersion >= 3)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(appLocalizations.enableUdpForwarding),
                    value: _udp,
                    onChanged: (v) => setState(() => _udp = v),
                  ),
                if (_protocol != ManualProtocol.snell &&
                    _protocol != ManualProtocol.mieru)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(appLocalizations.skipCertVerify),
                    subtitle: Text(
                      appLocalizations.skipCertVerifyDesc,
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
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (_protocol != ManualProtocol.custom &&
                      _protocol != ManualProtocol.direct &&
                      _serverCtrl.text.trim().isEmpty) {
                    context.showSnackBar(
                      appLocalizations.serverAddressRequired,
                    );
                    return;
                  }
                  if (_protocol == ManualProtocol.snell) {
                    final length = utf8
                        .encode(_uuidPasswordCtrl.text.trim())
                        .length;
                    if (length == 0 ||
                        (_snellVersion == 6 && (length < 12 || length > 255))) {
                      final chinese =
                          Localizations.localeOf(context).languageCode == 'zh';
                      context.showSnackBar(
                        _snellVersion == 6
                            ? (chinese
                                  ? 'Snell v6 的 PSK 须为 12–255 字节'
                                  : 'Snell v6 PSK must be 12–255 bytes')
                            : appLocalizations.emptyTip(
                                appLocalizations.pskKey,
                              ),
                      );
                      return;
                    }
                  }
                  if (_protocol == ManualProtocol.mieru) {
                    if (!ManualProxyHelper.validMieruPort(
                      _portCtrl.text.trim(),
                    )) {
                      final chinese =
                          Localizations.localeOf(context).languageCode == 'zh';
                      context.showSnackBar(
                        chinese
                            ? '请输入有效端口或端口范围'
                            : 'Enter a valid port or port range',
                      );
                      return;
                    }
                    if (_hostCtrl.text.trim().isEmpty ||
                        _uuidPasswordCtrl.text.trim().isEmpty) {
                      context.showSnackBar(
                        appLocalizations.emptyTip(
                          _hostCtrl.text.trim().isEmpty
                              ? appLocalizations.username
                              : appLocalizations.password,
                        ),
                      );
                      return;
                    }
                  }
                  final proxyMap = _buildProxyMap();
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
                        redactDiagnosticText(error.toString()),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(appLocalizations.saveNode),
        ),
      ],
    );
  }
}
