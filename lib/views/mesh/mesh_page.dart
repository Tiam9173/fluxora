import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/models/mesh_status.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/scaffold.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/fluxora/fluxora_action_capsule.dart';
import 'package:url_launcher/url_launcher.dart';

typedef MeshCommand =
    Future<MeshStatus> Function(String op, {String id, String revision});
typedef MeshChoices = ({
  List<String> groups,
  List<({String name, String provider})> fronts,
});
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
      if (g['type'] == 'select' && g['name'] != 'GLOBAL') g['name'].toString(),
  ];
  final fronts = <({String name, String provider})>[
    for (final p in (source['proxies'] as List? ?? []).whereType<Map>())
      if (!p.containsKey('mesh-id')) (name: p['name'].toString(), provider: ''),
    for (final g in groups) (name: g, provider: ''),
  ];
  for (final entry in (source['proxy-providers'] as Map? ?? {}).entries) {
    if (entry.value is! Map) continue;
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

String meshStateLabel(BuildContext context, String state) => switch (state) {
  'connecting' => context.l10n.meshConnecting,
  'needsLogin' => context.l10n.meshNeedsLogin,
  'needsApproval' => context.l10n.meshApproval,
  'connected' => context.l10n.meshConnected,
  'failed' => context.l10n.meshFailed,
  _ => context.l10n.meshDisconnected,
};
String meshErrorLabel(BuildContext context, String error) => switch (error) {
  'serviceStopped' => context.l10n.meshStartService,
  'notBound' || 'stale' => context.l10n.meshBindingInvalid,
  'timeout' => context.l10n.meshTimeout,
  'exitUnavailable' => context.l10n.meshExitUnavailable,
  'unsupported' => context.l10n.meshUnsupported,
  'invalid' => context.l10n.meshInvalid,
  _ => context.l10n.meshOperationFailed,
};

class MeshPage extends StatefulWidget {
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
  State<MeshPage> createState() => _MeshPageState();
}

class _MeshPageState extends State<MeshPage> {
  late final MeshManager store = widget.manager ?? meshManager;
  String? selected;
  bool loading = true;
  String error = '';
  Map<String, String> get profiles =>
      widget.profiles ??
      {for (final p in globalState.config.profiles) p.id: p.label ?? p.id};
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await store.init();
      if (mounted) {
        setState(() {
          loading = false;
          error = '';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'unavailable';
        });
      }
    }
  }

  Future<void> _edit([MeshNode? node]) async {
    final result = await Navigator.of(context).push<MeshNode>(
      MaterialPageRoute(
        builder: (_) => MeshEditor(
          node: node ?? MeshNode.create('Tailscale'),
          profiles: profiles,
          profileId: widget.profileId,
          loadChoices: widget.loadChoices ?? loadMeshChoices,
        ),
      ),
    );
    if (result == null) return;
    try {
      await store.update(
        (nodes) => [
          for (final n in nodes)
            if (n.id != result.id)
              result.enabled ? n.copyWith(enabled: false) : n,
          result,
        ],
      );
      if (mounted) {
        setState(() {
          selected = result.id;
          error = '';
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = 'unavailable');
    }
  }

  Widget _detail(MeshNode node, {VoidCallback? onRemoved}) => MeshDetail(
    key: ValueKey(node.id),
    node: node,
    store: store,
    command: widget.command ?? clashCore.meshControl,
    onEdit: () => _edit(node),
    onRemoved: onRemoved,
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => CommonScaffold(
      title: context.l10n.meshTitle,
      actionsInCapsule: true,
      actions: [
        IconButton(
          tooltip: context.l10n.meshCreate,
          onPressed: store.busy ? null : () => _edit(),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 920;
                final current =
                    store.nodes.where((n) => n.id == selected).firstOrNull ??
                    store.nodes.firstOrNull;
                final list = ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (error.isNotEmpty)
                      _MeshError(code: error, onRetry: _load),
                    if (store.cleanupPending)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FluxoraCard(
                          child: Text(context.l10n.meshCleanupPending),
                        ),
                      ),
                    if (store.nodes.isEmpty)
                      FluxoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.hub_outlined,
                              size: 36,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.meshEmpty,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: () => _edit(),
                              icon: const Icon(Icons.add),
                              label: Text(context.l10n.meshCreate),
                            ),
                          ],
                        ),
                      ),
                    for (final node in store.nodes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FluxoraCard(
                          selected: wide && current?.id == node.id,
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            leading: Icon(
                              Icons.hub_outlined,
                              color: node.enabled
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            title: Text(
                              node.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              context.l10n.meshProfileCount(
                                node.bindings.length,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              if (wide) {
                                setState(() => selected = node.id);
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (routeContext) => CommonScaffold(
                                      title: node.displayName,
                                      body: _detail(
                                        node,
                                        onRemoved: () =>
                                            Navigator.of(routeContext).pop(),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                );
                return wide && current != null
                    ? Row(
                        children: [
                          SizedBox(width: 320, child: list),
                          const VerticalDivider(width: 1),
                          Expanded(child: _detail(current)),
                        ],
                      )
                    : list;
              },
            ),
    ),
  );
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
  int generation = 0, operation = 0;
  String error = '';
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
      });
      _poll();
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
    if (mounted && visible) timer = Timer(const Duration(seconds: 5), _poll);
  }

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
    if (current == null || !current.enabled) {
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
      error = '';
    });
    try {
      final latest = await widget.command(
        'status',
        id: current.id,
        revision: '',
      );
      if (!mounted || token != generation) return;
      final result = await widget.command(
        op,
        id: current.id,
        revision: latest.revision,
      );
      if (!mounted || token != generation) return;
      setState(() {
        status = result;
        error = result.error;
      });
      if (op == 'logout' && result.error.isEmpty) {
        await widget.store.update(
          (nodes) => [
            for (final n in nodes)
              n.id == current.id
                  ? n.copyWith(
                      enabled: false,
                      protocolConfig: {...n.protocolConfig}..remove('auth-key'),
                    )
                  : n,
          ],
        );
      }
    } catch (_) {
      if (mounted && token == generation) setState(() => error = 'unavailable');
    } finally {
      if (mounted && operation == token) {
        setState(() => busy = false);
        _schedule();
      }
    }
  }

  Future<void> _save(MeshNode next) async {
    try {
      await widget.store.update(
        (nodes) => [
          for (final n in nodes)
            n.id == next.id
                ? next
                : next.enabled
                ? n.copyWith(enabled: false)
                : n,
        ],
      );
    } catch (_) {
      if (mounted) setState(() => error = 'unavailable');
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
    if (current == null) return;
    if (action == 'edit') {
      widget.onEdit();
      return;
    }
    if (action == 'duplicate') {
      await widget.store.update(
        (nodes) => [
          ...nodes,
          current.newIdentity(name: '${current.displayName} · 2'),
        ],
      );
      return;
    }
    final message = action == 'reset'
        ? context.l10n.meshConfirmReset
        : context.l10n.meshConfirmDelete;
    if (!await _confirm(message)) return;
    try {
      await widget.store.update(
        (nodes) => [
          for (final n in nodes)
            if (n.id != current.id) n,
          if (action == 'reset') current.newIdentity(),
        ],
      );
      if (mounted) widget.onRemoved?.call();
    } catch (_) {
      if (mounted) setState(() => error = 'unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = node;
    if (current == null) return Center(child: Text(context.l10n.meshNoDevices));
    final l = context.l10n, colors = Theme.of(context).colorScheme;
    final activeState = current.enabled ? status.state : 'disconnected';
    final color = activeState == 'connected'
        ? colors.primary
        : activeState == 'failed'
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
                              enabled: !busy && !widget.store.busy,
                              onSelected: (value) async {
                                try {
                                  await _menu(value);
                                } catch (_) {
                                  if (mounted) {
                                    setState(() => error = 'unavailable');
                                  }
                                }
                              },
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
                            meshStateLabel(context, activeState),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (status.network.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(status.network),
                      ),
                    if (status.name.isNotEmpty) Text(status.name),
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
                      onChanged: busy || widget.store.busy
                          ? null
                          : (value) => _save(current.copyWith(enabled: value)),
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: busy || !current.enabled
                              ? null
                              : () => _operate('start'),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(l.start),
                        ),
                        OutlinedButton.icon(
                          onPressed: busy || !current.enabled
                              ? null
                              : () => _operate('login'),
                          icon: const Icon(Icons.login_rounded),
                          label: Text(l.meshLogin),
                        ),
                        if (status.revision.isNotEmpty &&
                            activeState != 'disconnected')
                          TextButton(
                            onPressed: busy ? null : () => _operate('logout'),
                            child: Text(l.meshLogout),
                          ),
                        if (busy)
                          TextButton(
                            onPressed: () => _operate('cancel'),
                            child: Text(l.cancel),
                          ),
                      ],
                    ),
                    if (busy)
                      const Padding(
                        padding: EdgeInsets.only(top: 14),
                        child: LinearProgressIndicator(),
                      ),
                    if (status.loginUrl.isNotEmpty && !busy && current.enabled)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            final uri = Uri.tryParse(status.loginUrl);
                            if (uri != null &&
                                uri.scheme == 'https' &&
                                uri.userInfo.isEmpty) {
                              try {
                                if (!await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    ) &&
                                    mounted) {
                                  setState(() => error = 'unavailable');
                                }
                              } catch (_) {
                                if (mounted) {
                                  setState(() => error = 'unavailable');
                                }
                              }
                            }
                          },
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
                  child: _MeshError(code: error, onRetry: _poll),
                ),
              const SizedBox(height: 16),
              FluxoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.meshDevices,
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
                      device.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${device.online ? l.meshOnline : l.meshOffline}\n${device.ips.join(' · ')}',
                    ),
                    isThreeLine: true,
                    trailing: device.exitNode && device.ips.isNotEmpty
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
              Text(l.meshDnsNote, style: Theme.of(context).textTheme.bodySmall),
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
    this.profileId,
  });
  final MeshNode node;
  final Map<String, String> profiles;
  final MeshChoiceLoader loadChoices;
  final String? profileId;
  @override
  State<MeshEditor> createState() => _MeshEditorState();
}

class _MeshEditorState extends State<MeshEditor> {
  late final name = TextEditingController(text: widget.node.displayName);
  late final hostname = TextEditingController(
    text: widget.node.protocolConfig['hostname'] as String? ?? '',
  );
  late final keyText = TextEditingController(
    text: widget.node.protocolConfig['auth-key'] as String? ?? '',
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
  late final bindings = {for (final b in widget.node.bindings) b.profileId: b};
  String? profile;
  MeshChoices choices = (groups: [], fronts: []);
  bool loading = true;
  String error = '';
  int generation = 0;
  @override
  void initState() {
    super.initState();
    profile =
        widget.profileId ??
        widget.node.bindings.firstOrNull?.profileId ??
        widget.profiles.keys.firstOrNull;
    _load();
  }

  @override
  void dispose() {
    generation++;
    for (final c in [name, hostname, keyText, control, exit, routes]) {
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

  void _save() {
    try {
      final subnets = routes.text
          .split(RegExp(r'\s+'))
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList();
      final node = widget.node.copyWith(
        displayName: name.text.trim(),
        bindings: bindings.values.where((b) => b.groups.isNotEmpty).toList(),
        protocolConfig: {
          if (hostname.text.trim().isNotEmpty) 'hostname': hostname.text.trim(),
          if (keyText.text.trim().isNotEmpty) 'auth-key': keyText.text.trim(),
          if (control.text.trim().isNotEmpty)
            'control-url': control.text.trim(),
          if (exit.text.trim().isNotEmpty) 'exit-node': exit.text.trim(),
          'accept-routes': subnets.isNotEmpty,
          'mesh-subnets': subnets,
        },
      );
      if (node.bindings.isEmpty) throw const FormatException('missing binding');
      Navigator.pop(context, node);
    } catch (_) {
      setState(() => error = 'invalid');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final binding =
        bindings[profile] ??
        MeshBinding(profileId: profile ?? '', groups: const []);
    final selectedFront = jsonEncode([binding.provider, binding.front]);
    final options = <String>{
      jsonEncode(['', '']),
    };
    for (final front in choices.fronts) {
      options.add(jsonEncode([front.provider, front.name]));
    }
    if (!options.contains(selectedFront)) options.add(selectedFront);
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
        autocorrect: !secret,
        enableSuggestions: !secret,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
    return CommonScaffold(
      title: l.meshTitle,
      actions: [
        TextButton(onPressed: loading ? null : _save, child: Text(l.save)),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _MeshError(code: error, onRetry: _load),
                ),
              FluxoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    field(name, l.name),
                    field(hostname, l.meshHostname),
                    field(keyText, l.meshAuthKey, secret: true),
                    field(
                      control,
                      l.meshControlUrl,
                      hint: 'https://controlplane.tailscale.com',
                    ),
                    field(exit, l.meshExit, hint: l.meshNoExit),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FluxoraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: widget.profiles.containsKey(profile)
                          ? profile
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l.profiles),
                      items: [
                        for (final entry in widget.profiles.entries)
                          DropdownMenuItem(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        profile = value;
                        _load();
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.meshGroups,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    if (loading)
                      const LinearProgressIndicator()
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final group in {
                            ...choices.groups,
                            ...binding.groups,
                          })
                            FilterChip(
                              label: Text(group),
                              selected: binding.groups.contains(group),
                              onSelected: (value) => setState(
                                () => bindings[profile!] = MeshBinding(
                                  profileId: profile!,
                                  groups: [
                                    ...binding.groups.where((g) => g != group),
                                    if (value) group,
                                  ],
                                  front: binding.front,
                                  provider: binding.provider,
                                ),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: ValueKey('$profile:$selectedFront'),
                      initialValue: selectedFront,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l.meshFront),
                      items: [
                        for (final option in options)
                          DropdownMenuItem(
                            value: option,
                            child: Builder(
                              builder: (_) {
                                final parts = List<String>.from(
                                  jsonDecode(option) as List,
                                );
                                return Text(
                                  parts[1].isEmpty
                                      ? l.meshNoFront
                                      : '${parts[1]}${parts[0].isEmpty ? '' : ' · ${parts[0]}'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                );
                              },
                            ),
                          ),
                      ],
                      onChanged: loading || profile == null
                          ? null
                          : (value) {
                              if (value != null) {
                                final parts = List<String>.from(
                                  jsonDecode(value) as List,
                                );
                                setState(
                                  () => bindings[profile!] = MeshBinding(
                                    profileId: profile!,
                                    groups: binding.groups,
                                    front: parts[1],
                                    provider: parts[0],
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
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
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.cancel),
                  ),
                  FilledButton(
                    onPressed: loading ? null : _save,
                    child: Text(l.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
