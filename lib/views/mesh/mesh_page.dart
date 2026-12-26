import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/chain_proxy.dart' show isStaticSnapshot;
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/models/mesh_status.dart';
import 'package:fluxora/models/widget.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/mesh/mesh_binding_card.dart';
import 'package:fluxora/views/profiles/add_profile.dart';
import 'package:fluxora/widgets/scaffold.dart';
import 'package:fluxora/widgets/section_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/fluxora/fluxora_action_capsule.dart';
import 'package:url_launcher/url_launcher.dart';

typedef MeshCommand =
    Future<MeshStatus> Function(String op, {String id, String revision});
typedef MeshChoices = ({List<String> groups, List<MeshFrontChoice> fronts});
typedef MeshChoiceLoader = Future<MeshChoices> Function(String profile);

Future<MeshChoices> loadMeshChoices(String profile) async {
  final selected = globalState.config.profiles
      .where((p) => p.id == profile)
      .firstOrNull;
  if (selected == null) {
    throw const FormatException('Missing mesh subscription');
  }
  // Use the same script/aggregate/chain output as the runtime. Excluding only
  // mesh lets users repair bindings after a script has removed a target group.
  final source = await globalState.patchRawConfig(
    patchConfig: globalState.config.patchClashConfig,
    profile: selected,
    rethrowScriptErrors: true,
    preferCachedProviderNodes: true,
    includeMesh: false,
  );
  final groups = [
    for (final g in (source['proxy-groups'] as List? ?? []).whereType<Map>())
      if (g['type'] == 'select' &&
          g['name'] != 'GLOBAL' &&
          g['x-fluxora-chain-default'] != true &&
          g['x-fluxora-warp-default'] == null)
        g['name'].toString(),
  ];
  final fronts = <MeshFrontChoice>[
    for (final p in (source['proxies'] as List? ?? []).whereType<Map>())
      if (!p.containsKey('mesh-id')) (name: p['name'].toString(), provider: ''),
    for (final g in groups) (name: g, provider: ''),
  ];
  for (final entry in (source['proxy-providers'] as Map? ?? {}).entries) {
    if (entry.value is! Map || isStaticSnapshot(entry.value)) continue;
    for (final p in await ClashCore.readProfileProviderNodes(
      entry.value,
      profile,
      preferCache: true,
    )) {
      fronts.add((name: p['name'].toString(), provider: entry.key.toString()));
    }
  }
  return (groups: groups, fronts: fronts.toSet().toList());
}

extension _ProtocolInfo on MeshProtocol {
  String get title => switch (this) {
    MeshProtocol.tailscale => 'Tailscale',
    MeshProtocol.easytier => 'EasyTier',
    MeshProtocol.zerotier => 'ZeroTier',
  };
  IconData get icon => switch (this) {
    MeshProtocol.tailscale => Icons.hub_outlined,
    MeshProtocol.easytier => Icons.cable_rounded,
    MeshProtocol.zerotier => Icons.lan_outlined,
  };
  String description(BuildContext context) => switch (this) {
    MeshProtocol.tailscale => context.l10n.meshTailnetNote,
    MeshProtocol.easytier => context.l10n.meshEasyNote,
    MeshProtocol.zerotier => context.l10n.meshZeroNote,
  };
}

String meshStateLabel(BuildContext context, String state) => switch (state) {
  'connecting' => context.l10n.meshConnecting,
  'needsLogin' => context.l10n.meshNeedsLogin,
  'needsApproval' => context.l10n.meshApproval,
  'connected' => context.l10n.meshConnected,
  'failed' => context.l10n.meshFailed,
  'denied' => context.l10n.meshDenied,
  _ => context.l10n.meshDisconnected,
};
String meshErrorLabel(BuildContext context, String error) => switch (error) {
  'serviceStopped' => context.l10n.meshStartService,
  'notBound' || 'stale' => context.l10n.meshBindingInvalid,
  'timeout' => context.l10n.meshTimeout,
  'exitUnavailable' => context.l10n.meshExitUnavailable,
  'unsupported' => context.l10n.meshUnsupported,
  'invalid' => context.l10n.meshInvalid,
  'credential' => context.l10n.meshCredentialError,
  'easyInvalid' => context.l10n.meshEasyInvalid,
  'zeroInvalid' => context.l10n.meshZeroInvalid,
  _ => context.l10n.meshOperationFailed,
};

String _availableName(List<MeshNode> nodes, String base) {
  final names = nodes.map((n) => n.displayName).toSet();
  if (!names.contains(base)) return base;
  for (var i = 2; ; i++) {
    final suffix = ' · $i';
    var stem = base.characters;
    while (stem.isNotEmpty && stem.string.length + suffix.length > 128) {
      stem = stem.skipLast(1);
    }
    final name = '${stem.string.trimRight()}$suffix'.trimLeft();
    if (!names.contains(name)) return name;
  }
}

class MeshPage extends ConsumerStatefulWidget {
  static final protocolNames = MeshProtocol.values
      .map((p) => p.title)
      .join(' · ');

  static Future<void> open(BuildContext context, {String? profileId}) =>
      BaseNavigator.push<void>(context, MeshPage(profileId: profileId));

  const MeshPage({
    super.key,
    this.profileId,
    this.manager,
    this.profiles,
    this.loadChoices,
    this.command,
  });
  final String? profileId;
  final MeshManager? manager;
  final Map<String, String>? profiles;
  final MeshChoiceLoader? loadChoices;
  final MeshCommand? command;
  @override
  ConsumerState<MeshPage> createState() => _MeshPageState();
}

class _MeshPageState extends ConsumerState<MeshPage> {
  late final MeshManager store = widget.manager ?? meshManager;
  String? selected;
  String query = '';
  late final search = AppBarSearchState(
    onSearch: (value) => setState(() => query = value.trim().toLowerCase()),
  );
  bool loading = true;
  String error = '';
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!loading) setState(() => loading = true);
    try {
      await store.init();
      if (mounted) {
        setState(() {
          loading = false;
          error = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = e is MeshCredentialException ? 'credential' : 'unavailable';
        });
      }
    }
  }

  Future<MeshProtocol?> _chooseProtocol() {
    final command = widget.command ?? clashCore.meshControl;
    final capabilities = command('capabilities', id: '', revision: '').onError(
      (Object _, StackTrace _) => const MeshStatus(error: 'unavailable'),
    );
    final selector = FutureBuilder<MeshStatus>(
      future: capabilities,
      builder: (context, snapshot) {
        final supported = snapshot.data?.protocols ?? const <String>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (snapshot.connectionState == ConnectionState.waiting)
              const LinearProgressIndicator()
            else if (supported.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  snapshot.data?.error == 'unavailable'
                      ? context.l10n.meshOperationFailed
                      : context.l10n.meshNoCore,
                ),
              ),
            for (final type in MeshProtocol.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FluxoraCard(
                  key: ValueKey('mesh-add-${type.name}'),
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    horizontalTitleGap: 12,
                    leading: SectionIcon(type.icon),
                    title: Text(
                      type.title,
                      style: context.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      supported.isNotEmpty && !supported.contains(type.name)
                          ? context.l10n.meshUnsupported
                          : type.description(context),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(context, type),
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (MediaQuery.sizeOf(context).width < 600) {
      return showModalBottomSheet<MeshProtocol>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.meshCreate,
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                selector,
              ],
            ),
          ),
        ),
      );
    }
    return showDialog<MeshProtocol>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.meshCreate),
        scrollable: true,
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        content: SizedBox(width: 480, child: selector),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _edit([MeshNode? node]) async {
    final original = node;
    if (node == null) {
      final type = await _chooseProtocol();
      if (type == null || !mounted) return;
      node = MeshNode.create(
        _availableName(store.nodes, type.title),
        type: type,
      );
    }
    final id = node.id;
    final profiles =
        widget.profiles ??
        {for (final p in ref.read(profilesProvider)) p.id: p.label ?? p.id};
    final preferred =
        widget.profileId ??
        (original == null ? ref.read(currentProfileIdProvider) : null);
    final result = await BaseNavigator.push<MeshNode>(
      context,
      MeshEditor(
        node: node,
        profiles: profiles,
        profileId: preferred,
        loadChoices: widget.loadChoices ?? loadMeshChoices,
        onSave: (updated) => store.update((nodes) {
          final current = nodes.where((n) => n.id == id).firstOrNull;
          if (!identical(current, original)) {
            throw StateError('Mesh changed while editing');
          }
          return [
            for (final n in nodes) n.id == id ? updated : n,
            if (original == null) updated,
          ];
        }),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        selected = id;
        error = '';
      });
    }
  }

  Widget _detail(MeshNode node, {VoidCallback? onRemoved}) => MeshDetail(
    key: ValueKey(node.id),
    node: node,
    store: store,
    command: widget.command ?? clashCore.meshControl,
    onEdit: () => _edit(store.nodes.singleWhere((n) => n.id == node.id)),
    onRemoved: onRemoved,
  );
  void _select(MeshNode node, bool wide) {
    setState(() => selected = node.id);
    if (wide) return;
    unawaited(
      BaseNavigator.push<void>(
        context,
        Builder(
          builder: (routeContext) => CommonScaffold(
            title: node.type.title,
            body: _detail(
              node,
              onRemoved: () => Navigator.of(routeContext).pop(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasProfiles =
        widget.profiles?.isNotEmpty ??
        ref.watch<bool>(profilesProvider.select((items) => items.isNotEmpty));
    final l = context.l10n;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => CommonScaffold(
        title: l.meshTitle,
        actionsInCapsule: true,
        searchState: store.nodes.length > 1 || query.isNotEmpty ? search : null,
        actions: [
          if (!loading &&
              error.isEmpty &&
              store.nodes.isNotEmpty &&
              hasProfiles)
            IconButton(
              tooltip: l.meshCreate,
              onPressed: store.busy ? null : () => _edit(),
              icon: const Icon(Icons.add_rounded),
            ),
        ],
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, box) {
                  final wide = box.maxWidth >= 920;
                  final nodes = query.isEmpty
                      ? store.nodes
                      : store.nodes
                            .where(
                              (n) =>
                                  n.displayName.toLowerCase().contains(query) ||
                                  n.type.name.contains(query),
                            )
                            .toList();
                  final current =
                      nodes.where((n) => n.id == selected).firstOrNull ??
                      nodes.where((n) => n.enabled).firstOrNull ??
                      nodes.firstOrNull;
                  final list = ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: nodes.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (error.isNotEmpty)
                              _MeshError(code: error, onRetry: _load),
                            if (store.cleanupPending)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: FluxoraCard(
                                  child: Text(l.meshCleanupPending),
                                ),
                              ),
                            if (error.isEmpty &&
                                (store.nodes.isEmpty || !hasProfiles))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: FluxoraCard(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    children: [
                                      const SectionIcon(
                                        Icons.hub_outlined,
                                        size: 48,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        hasProfiles
                                            ? l.meshEmpty
                                            : l.checkOrAddProfile,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        MeshPage.protocolNames,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: context
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 20),
                                      FilledButton.icon(
                                        onPressed: store.busy
                                            ? null
                                            : () => hasProfiles
                                                  ? _edit()
                                                  : showAddProfileSheet(
                                                      context,
                                                    ),
                                        icon: const Icon(Icons.add),
                                        label: Text(
                                          hasProfiles
                                              ? l.meshCreate
                                              : l.addProfile,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else if (nodes.isEmpty && error.isEmpty)
                              Center(child: Text(l.noData)),
                          ],
                        );
                      }
                      final node = nodes[index - 1];
                      final active = wide && current?.id == node.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FluxoraCard(
                          selected: active,
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            horizontalTitleGap: 12,
                            leading: SectionIcon(
                              node.type.icon,
                              color: node.enabled
                                  ? context.colorScheme.primary
                                  : context.colorScheme.onSurfaceVariant,
                            ),
                            title: Text(
                              node.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              [
                                node.type.title,
                                l.meshProfileCount(node.bindings.length),
                                node.enabled
                                    ? l.connectionEnabled
                                    : l.connectionDisabled,
                              ].join(' · '),
                            ),
                            trailing: wide
                                ? null
                                : const Icon(Icons.chevron_right_rounded),
                            onTap: () => _select(node, wide),
                          ),
                        ),
                      );
                    },
                  );
                  if (!wide || current == null) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: list,
                      ),
                    );
                  }
                  return Row(
                    children: [
                      SizedBox(width: 344, child: list),
                      const VerticalDivider(width: 1),
                      Expanded(child: _detail(current)),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class MeshDetail extends StatefulWidget {
  const MeshDetail({
    super.key,
    required this.node,
    required this.store,
    required this.command,
    required this.onEdit,
    this.onRemoved,
  });
  final MeshNode node;
  final MeshManager store;
  final MeshCommand command;
  final VoidCallback onEdit;
  final VoidCallback? onRemoved;
  @override
  State<MeshDetail> createState() => _MeshDetailState();
}

class _MeshDetailState extends State<MeshDetail> with WidgetsBindingObserver {
  MeshStatus status = const MeshStatus();
  Timer? timer;
  bool busy = false, querying = false, visible = true;
  bool cancelling = false, saving = false;
  int generation = 0, operation = 0;
  String error = '';
  String? failedMenu;
  MeshNode? get node =>
      widget.store.nodes.where((n) => n.id == widget.node.id).firstOrNull;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _poll();
    });
  }

  void _changed() {
    generation++;
    if (mounted) {
      setState(() {
        status = const MeshStatus();
        error = '';
        failedMenu = null;
      });
      if (!widget.store.busy) _poll();
    }
  }

  @override
  void dispose() {
    generation++;
    timer?.cancel();
    widget.store.removeListener(_changed);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    visible = state == AppLifecycleState.resumed;
    if (visible) {
      _poll();
    } else {
      timer?.cancel();
    }
  }

  void _schedule() {
    timer?.cancel();
    if (mounted && visible && node?.enabled == true) {
      timer = Timer(const Duration(seconds: 5), _poll);
    }
  }

  // Responses can arrive after stopping an instance or switching profiles.
  bool _matches(MeshStatus value, MeshNode current) =>
      (value.id.isEmpty || value.id == current.id) &&
      (value.protocol.isEmpty || value.protocol == current.type.name) &&
      (value.revision != status.revision ||
          value.generation == 0 ||
          value.generation >= status.generation);

  Future<void> _poll() async {
    if (!mounted || !visible || busy || querying) {
      _schedule();
      return;
    }
    if (ModalRoute.of(context)?.isCurrent == false) {
      _schedule();
      return;
    }
    final current = node;
    if (current == null || !current.enabled || widget.store.busy) {
      _schedule();
      return;
    }
    final token = generation;
    querying = true;
    try {
      final next = await widget.command('status', id: current.id, revision: '');
      if (mounted &&
          token == generation &&
          next.error != 'busy' &&
          _matches(next, current) &&
          (!status.sameAs(next) || error != next.error)) {
        setState(() {
          status = next;
          error = next.error;
        });
      }
    } catch (_) {
      if (mounted && token == generation) setState(() => error = 'unavailable');
    } finally {
      querying = false;
      _schedule();
    }
  }

  Future<void> _operate(String op) async {
    final current = node;
    if (current == null) return;
    timer?.cancel();
    final token = ++generation;
    operation = token;
    setState(() {
      busy = true;
      cancelling = op == 'cancel';
      error = '';
      failedMenu = null;
    });
    try {
      // Cancellation must not wait on a probe of an initializing runtime.
      final latest = op == 'cancel' && status.revision.isNotEmpty
          ? status
          : await widget.command('status', id: current.id, revision: '');
      if (!mounted || token != generation) return;
      if (!_matches(latest, current) ||
          latest.error == 'busy' ||
          latest.revision.isEmpty ||
          !latest.supported) {
        setState(
          () => error = latest.error.isNotEmpty
              ? latest.error
              : latest.revision.isEmpty
              ? 'serviceStopped'
              : 'unsupported',
        );
        return;
      }
      if (status.revision.isNotEmpty && status.revision != latest.revision) {
        setState(() {
          status = latest;
          error = 'stale';
        });
        return;
      }
      if (op != 'cancel') {
        setState(() => status = latest);
      }
      final result = await widget.command(
        op,
        id: current.id,
        revision: latest.revision,
      );
      if (!mounted ||
          token != generation ||
          !_matches(result, current) ||
          (result.revision.isNotEmpty && result.revision != latest.revision)) {
        return;
      }
      setState(() {
        status = result;
        error = result.error;
      });
    } on MeshCredentialException {
      if (mounted && operation == token) setState(() => error = 'credential');
    } catch (_) {
      if (mounted && operation == token) setState(() => error = 'unavailable');
    } finally {
      if (mounted && operation == token) {
        setState(() => busy = false);
        _schedule();
      }
    }
  }

  Future<void> _openLogin() async {
    final current = node;
    if (current == null || current.type != MeshProtocol.tailscale || busy) {
      return;
    }
    final previous = status;
    final token = generation;
    try {
      final live = await widget.command('status', id: current.id, revision: '');
      if (!mounted ||
          token != generation ||
          !visible ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      final uri = Uri.tryParse(live.loginUrl);
      if (!_matches(live, current) ||
          live.id != current.id ||
          live.error.isNotEmpty ||
          previous.revision.isEmpty ||
          live.revision != previous.revision ||
          live.generation != previous.generation ||
          live.loginUrl != previous.loginUrl ||
          uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty) {
        setState(() {
          status = const MeshStatus();
          error = 'stale';
        });
        return;
      }
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted &&
          token == generation) {
        setState(() => error = 'unavailable');
      }
    } catch (_) {
      if (mounted && token == generation) setState(() => error = 'unavailable');
    }
  }

  Future<void> _save(MeshNode next) async {
    if (saving || busy || widget.store.busy) return;
    final snapshot = widget.store.nodes;
    setState(() {
      saving = true;
      failedMenu = null;
      error = '';
    });
    try {
      if (next.enabled && node?.enabled != true) {
        if (next.type == MeshProtocol.easytier && !next.hasCredential) {
          setState(() => error = 'credential');
          return;
        }
        final caps = await widget.command('capabilities', id: '', revision: '');
        if (!mounted) return;
        if (caps.error.isNotEmpty) {
          setState(() => error = caps.error);
          return;
        }
        if (caps.protocols.isNotEmpty &&
            !caps.protocols.contains(next.type.name)) {
          setState(() => error = 'unsupported');
          return;
        }
        if (widget.store.nodes.any((n) => n.enabled && n.id != next.id) &&
            !await _confirm(context.l10n.meshSingleActive)) {
          return;
        }
        if (!mounted) return;
      }
      await widget.store.update((nodes) {
        if (!identical(nodes, snapshot)) {
          throw StateError('Mesh changed while waiting for confirmation');
        }
        return [
          for (final n in nodes)
            n.id == next.id
                ? next
                : next.enabled
                ? n.copyWith(enabled: false)
                : n,
        ];
      });
    } on MeshCredentialException {
      if (mounted) setState(() => error = 'credential');
    } catch (_) {
      if (mounted) setState(() => error = 'unavailable');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<bool> _confirm(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.confirm),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> _menu(String action) async {
    final current = node;
    if (current == null || saving || busy || widget.store.busy) return;
    if (action == 'edit') {
      widget.onEdit();
      return;
    }
    if (action != 'duplicate') {
      final message = action == 'reset'
          ? context.l10n.meshConfirmReset
          : context.l10n.meshConfirmDelete;
      if (!await _confirm(message) || !mounted) return;
    }
    try {
      await widget.store.update((nodes) {
        if (!nodes.any((n) => identical(n, current))) {
          throw StateError('Mesh changed while waiting for confirmation');
        }
        if (action == 'duplicate') {
          return [
            ...nodes,
            current.newIdentity(
              name: _availableName(nodes, current.displayName),
            ),
          ];
        }
        return [
          for (final n in nodes)
            if (n.id != current.id) n,
          if (action == 'reset') current.newIdentity(),
        ];
      });
      if (mounted && action != 'duplicate') widget.onRemoved?.call();
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'unavailable';
          failedMenu = action;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = node;
    if (current == null) return Center(child: Text(context.l10n.meshNoDevices));
    final l = context.l10n, colors = Theme.of(context).colorScheme;
    final activeState = current.enabled ? status.state : 'disconnected';
    final retryMenu = failedMenu;
    final tailnet = current.type == MeshProtocol.tailscale;
    final zero = current.type == MeshProtocol.zerotier;
    final running =
        activeState != 'disconnected' && activeState != 'failed' ||
        status.runtimeReady;
    final canOperate =
        !saving && !busy && !widget.store.busy && current.enabled;
    final label = switch (activeState) {
      'connected' when !tailnet => l.meshJoined,
      'connecting'
          when current.type == MeshProtocol.easytier && status.runtimeReady =>
        l.meshWaitingPeer,
      _ => meshStateLabel(context, activeState),
    };
    final color = activeState == 'connected'
        ? colors.primary
        : activeState == 'failed' || activeState == 'denied'
        ? colors.error
        : colors.onSurfaceVariant;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.list(
            children: [
              FluxoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            current.displayName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        FluxoraActionCapsule(
                          children: [
                            IconButton(
                              onPressed: busy ? null : _poll,
                              tooltip: l.refresh,
                              icon: const Icon(Icons.refresh_rounded),
                            ),
                            PopupMenuButton<String>(
                              enabled: !saving && !busy && !widget.store.busy,
                              onSelected: _menu,
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l.edit),
                                ),
                                PopupMenuItem(
                                  value: 'duplicate',
                                  child: Text(l.meshDuplicate),
                                ),
                                PopupMenuItem(
                                  value: 'reset',
                                  child: Text(l.meshReset),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l.delete),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          activeState == 'connected'
                              ? Icons.check_circle_outline
                              : Icons.hub_outlined,
                          color: color,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (zero) ...[
                      const SizedBox(height: 12),
                      Text(
                        l.network,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      SelectableText(
                        status.network.isEmpty
                            ? current.protocolConfig['network'] as String? ?? ''
                            : status.network,
                        textDirection: TextDirection.ltr,
                      ),
                      if (status.name.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.meshNodeId,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        SelectableText(
                          status.name,
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ] else ...[
                      if (status.network.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(status.network),
                        ),
                      if (status.name.isNotEmpty) Text(status.name),
                    ],
                    if (tailnet && status.exitNode.isNotEmpty)
                      Text('${l.meshExit} · ${status.exitNode}'),
                    if (current.type == MeshProtocol.easytier)
                      SelectableText(
                        (current.protocolConfig['peers'] as List?)?.firstOrNull
                                as String? ??
                            '',
                        textDirection: TextDirection.ltr,
                      ),
                    if (status.routes.isNotEmpty)
                      ExpansionTile(
                        expandedAlignment: AlignmentDirectional.centerStart,
                        title: Text(l.meshNetworkRoutes),
                        tilePadding: EdgeInsets.zero,
                        children: [
                          SelectableText(
                            status.routes.join('\n'),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                    if (status.ips.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SelectableText(
                          status.ips.join('  ·  '),
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    const SizedBox(height: 12),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.meshEnabled),
                      value: current.enabled,
                      onChanged: saving || busy || widget.store.busy
                          ? null
                          : (value) => _save(current.copyWith(enabled: value)),
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        if (!running)
                          FilledButton.icon(
                            onPressed: canOperate
                                ? () => _operate('start')
                                : null,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(zero ? l.meshJoin : l.start),
                          ),
                        if (tailnet &&
                            (!running || activeState == 'needsLogin'))
                          OutlinedButton.icon(
                            onPressed: canOperate
                                ? () => _operate('login')
                                : null,
                            icon: const Icon(Icons.login_rounded),
                            label: Text(l.meshLogin),
                          ),
                        if (tailnet &&
                            status.revision.isNotEmpty &&
                            activeState != 'disconnected')
                          TextButton(
                            onPressed: canOperate
                                ? () => _operate('logout')
                                : null,
                            child: Text(l.meshLogout),
                          ),
                        if (busy ||
                            running ||
                            activeState == 'failed' &&
                                status.revision.isNotEmpty)
                          OutlinedButton.icon(
                            onPressed: busy && cancelling
                                ? null
                                : () => _operate('cancel'),
                            icon: const Icon(Icons.stop_rounded),
                            label: Text(
                              busy
                                  ? l.cancel
                                  : zero
                                  ? l.meshLeave
                                  : l.stop,
                            ),
                          ),
                      ],
                    ),
                    if (busy)
                      const Padding(
                        padding: EdgeInsets.only(top: 14),
                        child: LinearProgressIndicator(),
                      ),
                    if (tailnet &&
                        status.loginUrl.isNotEmpty &&
                        !busy &&
                        current.enabled)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: FilledButton.tonalIcon(
                          onPressed: _openLogin,
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: Text(l.meshOpenLogin),
                        ),
                      ),
                  ],
                ),
              ),
              if (error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _MeshError(
                    code: error,
                    onRetry: retryMenu != null
                        ? () => _menu(retryMenu)
                        : error == 'credential' || error == 'notBound'
                        ? widget.onEdit
                        : !current.enabled
                        ? () => _save(current.copyWith(enabled: true))
                        : _poll,
                  ),
                ),
              const SizedBox(height: 16),
              FluxoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tailnet ? l.meshDevices : l.meshPeers,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (status.devices.isEmpty) Text(l.meshNoDevices),
                  ],
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: status.devices.length,
            itemBuilder: (context, index) {
              final device = status.devices[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FluxoraCard(
                  key: ValueKey('mesh-device-${device.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.devices_rounded,
                      color: device.online ? colors.primary : colors.outline,
                    ),
                    title: Text(
                      device.name.isEmpty ? device.id : device.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      [
                        device.online ? l.meshOnline : l.meshOffline,
                        if (device.ips.isNotEmpty) device.ips.join(' · '),
                      ].join('\n'),
                    ),
                    isThreeLine: device.ips.isNotEmpty,
                    trailing:
                        tailnet && device.exitNode && device.ips.isNotEmpty
                        ? IconButton(
                            tooltip: l.meshExit,
                            icon: const Icon(Icons.output_rounded),
                            onPressed: busy
                                ? null
                                : () => _save(
                                    current.copyWith(
                                      protocolConfig: {
                                        ...current.protocolConfig,
                                        'exit-node': device.ips.first,
                                      },
                                    ),
                                  ),
                          )
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.list(
            children: [
              Text(l.meshScope, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(
                tailnet ? l.meshDnsNote : current.type.description(context),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MeshError extends StatelessWidget {
  const _MeshError({required this.code, required this.onRetry});
  final String code;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => FluxoraCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          meshErrorLabel(context, code),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(context.l10n.retry),
        ),
      ],
    ),
  );
}

class MeshEditor extends StatefulWidget {
  const MeshEditor({
    super.key,
    required this.node,
    required this.profiles,
    required this.loadChoices,
    this.onSave,
    this.profileId,
  });
  final MeshNode node;
  final Map<String, String> profiles;
  final MeshChoiceLoader loadChoices;
  final Future<void> Function(MeshNode)? onSave;
  final String? profileId;
  @override
  State<MeshEditor> createState() => _MeshEditorState();
}

class _MeshEditorState extends State<MeshEditor> {
  late final name = TextEditingController(text: widget.node.displayName);
  late final hostname = TextEditingController(
    text: widget.node.protocolConfig['hostname'] as String? ?? '',
  );
  final keyText = TextEditingController();
  final scroll = ScrollController();
  bool clearKey = false, saving = false;
  late final network = TextEditingController(
    text:
        widget.node.protocolConfig['network-name'] as String? ??
        widget.node.protocolConfig['network'] as String? ??
        '',
  );
  late final peer = TextEditingController(
    text:
        (widget.node.protocolConfig['peers'] as List?)?.firstOrNull
            as String? ??
        '',
  );
  late final ipv4 = TextEditingController(
    text: widget.node.protocolConfig['ipv4'] as String? ?? '',
  );
  late final control = TextEditingController(
    text: widget.node.protocolConfig['control-url'] as String? ?? '',
  );
  late final exit = TextEditingController(
    text: widget.node.protocolConfig['exit-node'] as String? ?? '',
  );
  late final routes = TextEditingController(
    text: (widget.node.protocolConfig['mesh-subnets'] as List? ?? []).join(
      '\n',
    ),
  );
  late final tags = TextEditingController(
    text: (widget.node.protocolConfig['advertise-tags'] as List? ?? []).join(
      '\n',
    ),
  );
  late final bindings = {for (final b in widget.node.bindings) b.profileId: b};
  String? profile;
  MeshChoices choices = (groups: [], fronts: []);
  bool loading = true;
  String error = '';
  int generation = 0;
  @override
  void initState() {
    super.initState();
    profile = widget.profiles.containsKey(widget.profileId)
        ? widget.profileId
        : bindings.keys.where(widget.profiles.containsKey).firstOrNull ??
              widget.profiles.keys.firstOrNull;
    _load();
  }

  @override
  void dispose() {
    generation++;
    scroll.dispose();
    for (final c in [
      name,
      hostname,
      keyText,
      control,
      exit,
      routes,
      tags,
      network,
      peer,
      ipv4,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final id = profile, token = ++generation;
    if (id == null) {
      setState(() => loading = false);
      return;
    }
    setState(() {
      loading = true;
      choices = (groups: [], fronts: []);
      error = '';
    });
    try {
      final next = await widget.loadChoices(id);
      if (mounted && token == generation) {
        setState(() {
          choices = next;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted && token == generation) {
        setState(() {
          error = 'notBound';
          loading = false;
        });
      }
    }
  }

  void _showError(String code) {
    if (!mounted) return;
    setState(() => error = code);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  bool get _hasValidBinding {
    if (bindings.values.any(
      (b) =>
          b.provider.isEmpty &&
          b.front.isNotEmpty &&
          b.groups.contains(b.front),
    )) {
      return false;
    }
    final current = bindings[profile];
    if (current == null || current.groups.isEmpty) {
      return bindings.values.any((binding) => binding.groups.isNotEmpty);
    }
    return current.groups.every(choices.groups.contains) &&
        (current.front.isEmpty ||
            choices.fronts.contains((
              name: current.front,
              provider: current.provider,
            )));
  }

  Future<void> _save() async {
    if (saving || loading) return;
    if (!_hasValidBinding) {
      _showError('notBound');
      return;
    }
    late final MeshNode node;
    try {
      final subnets = routes.text
          .split(RegExp(r'\s+'))
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList();
      final advertiseTags = tags.text
          .split(RegExp(r'[\s,]+'))
          .where((tag) => tag.isNotEmpty)
          .toSet()
          .toList();
      if (widget.node.type == MeshProtocol.easytier &&
          keyText.text.trim().isEmpty &&
          !widget.node.hasCredential) {
        _showError('easyInvalid');
        return;
      }
      node = widget.node.copyWith(
        displayName: name.text.trim(),
        bindings: bindings.values.where((b) => b.groups.isNotEmpty).toList(),
        protocolConfig: switch (widget.node.type) {
          MeshProtocol.tailscale => {
            if (hostname.text.trim().isNotEmpty)
              'hostname': hostname.text.trim(),
            if (clearKey || keyText.text.trim().isNotEmpty)
              'auth-key': clearKey ? '' : keyText.text.trim(),
            if (control.text.trim().isNotEmpty)
              'control-url': control.text.trim(),
            if (exit.text.trim().isNotEmpty) 'exit-node': exit.text.trim(),
            if (advertiseTags.isNotEmpty) 'advertise-tags': advertiseTags,
            'accept-routes': subnets.isNotEmpty,
            'mesh-subnets': subnets,
          },
          MeshProtocol.easytier => {
            'network-name': network.text.trim(),
            if (hostname.text.trim().isNotEmpty)
              'hostname': hostname.text.trim(),
            if (keyText.text.trim().isNotEmpty) 'network-secret': keyText.text,
            'peers': [peer.text.trim()],
            if (ipv4.text.trim().isNotEmpty) 'ipv4': ipv4.text.trim(),
          },
          MeshProtocol.zerotier => {
            'network': network.text.trim().toLowerCase(),
          },
        },
      );
    } on FormatException {
      _showError(switch (widget.node.type) {
        MeshProtocol.easytier => 'easyInvalid',
        MeshProtocol.zerotier => 'zeroInvalid',
        _ => 'invalid',
      });
      return;
    }
    setState(() => saving = true);
    try {
      await widget.onSave?.call(node);
      if (mounted) {
        Navigator.pop(
          context,
          widget.onSave == null
              ? node
              : node.copyWith(protocolConfig: node.publicConfig),
        );
      }
    } on MeshCredentialException {
      _showError('credential');
    } catch (_) {
      _showError('unavailable');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget field(
      TextEditingController c,
      String label, {
      bool secret = false,
      int lines = 1,
      String? hint,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        obscureText: secret,
        enabled: !secret || !clearKey,
        enableIMEPersonalizedLearning: !secret,
        smartDashesType: SmartDashesType.disabled,
        smartQuotesType: SmartQuotesType.disabled,
        textDirection:
            c == peer ||
                c == ipv4 ||
                c == control ||
                c == exit ||
                c == routes ||
                c == tags ||
                (c == network && widget.node.type == MeshProtocol.zerotier)
            ? TextDirection.ltr
            : null,
        autocorrect: !secret,
        enableSuggestions: !secret,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          helperText: secret && widget.node.hasCredential && !clearKey
              ? l.meshKeepKey
              : null,
          helperMaxLines: 3,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
    final type = widget.node.type;
    final form = FluxoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          field(name, l.name),
          if (type != MeshProtocol.zerotier) field(hostname, l.meshHostname),
          if (type == MeshProtocol.easytier) field(network, l.meshNetworkName),
          if (type != MeshProtocol.zerotier)
            field(
              keyText,
              type == MeshProtocol.easytier
                  ? l.meshNetworkSecret
                  : l.meshAuthKey,
              secret: true,
            ),
          if (type == MeshProtocol.tailscale) ...[
            if (widget.node.hasCredential)
              CheckboxListTile.adaptive(
                title: Text(l.meshClearKey),
                contentPadding: EdgeInsets.zero,
                value: clearKey,
                onChanged: (value) => setState(() {
                  clearKey = value ?? false;
                  if (clearKey) keyText.clear();
                }),
              ),
            field(control, l.meshControlUrl, hint: 'https://…'),
            field(exit, l.meshExit, hint: l.meshNoExit),
            field(
              tags,
              l.meshAdvertiseTags,
              lines: 2,
              hint: l.meshAdvertiseTagsHint,
            ),
          ],
          if (type == MeshProtocol.easytier) ...[
            field(peer, l.meshPeer, hint: 'tcp://192.0.2.1:11010'),
            field(ipv4, l.meshAddress, hint: 'DHCP'),
          ],
          if (type == MeshProtocol.zerotier) field(network, l.meshNetworkId),
          if (type != MeshProtocol.tailscale)
            Text(
              type.description(context),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
    final selection = MeshBindingCard(
      profiles: widget.profiles,
      profile: profile,
      bindings: bindings,
      groups: choices.groups,
      fronts: choices.fronts,
      loading: loading,
      onProfileChanged: (id) {
        profile = id;
        _load();
      },
      onBindingChanged: (value) => setState(() {
        bindings[value.profileId] = value;
        if (error == 'notBound' && _hasValidBinding) error = '';
      }),
    );
    final connection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        selection,
        if (type == MeshProtocol.tailscale) ...[
          const SizedBox(height: 16),
          FluxoraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                field(routes, l.meshRoutes, lines: 3),
                Text(l.meshRoutesNote),
                const SizedBox(height: 12),
                Text(l.meshDnsNote),
              ],
            ),
          ),
        ],
      ],
    );
    final save = loading || saving ? null : _save;
    return PopScope(
      canPop: !saving,
      child: CommonScaffold(
        title: type.title,
        actions: [
          if (saving)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(onPressed: save, child: Text(l.save)),
        ],
        body: AbsorbPointer(
          absorbing: saving,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: LayoutBuilder(
                builder: (context, box) => ListView(
                  controller: scroll,
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _MeshError(
                          code: error,
                          onRetry: error == 'notBound' ? _load : _save,
                        ),
                      ),
                    if (box.maxWidth >= 840)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: form),
                          const SizedBox(width: 16),
                          Expanded(child: connection),
                        ],
                      )
                    else ...[
                      form,
                      const SizedBox(height: 16),
                      connection,
                    ],
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 12,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l.cancel),
                        ),
                        FilledButton(onPressed: save, child: Text(l.save)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
