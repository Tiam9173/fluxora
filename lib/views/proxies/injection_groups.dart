import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/chain_proxy.dart';
import 'package:fluxora/providers/state.dart';
import 'package:fluxora/providers/warp.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/choice_picker.dart';
import 'package:fluxora/widgets/text.dart';

Future<List<String>> _loadGroups(
  Profile profile,
  bool warp,
  Map<String, String> labels,
) async {
  // Use the profile after scripts and aggregation, before injecting any exits.
  final raw = await globalState.patchRawConfig(
    patchConfig: globalState.config.patchClashConfig,
    profile: profile,
    rethrowScriptErrors: true,
    preferCachedProviderNodes: true,
    forInjectionPicker: true,
    aggregateLabels: labels,
  );
  final chain = chainProxyManager.config;
  final warpConfig = warpManager.config;
  final warpHop = warpConfig.routingMode == WarpRoutingMode.warpOverProxy
      ? warpConfig.defaultDialerProxy.trim()
      : 'DIRECT';
  final hops = warp ? [warpHop] : chain.effectiveFrontHops;
  // Resolve explicit provider hops using the same exact-name bindings as apply.
  // The HTTP reader may download on a cache miss, so preview only its local file.
  try {
    await bindProviderRouteNodes(
      raw,
      hops.where(
        (name) =>
            warp ||
            !chain.landingProxies.any(
              (landing) => landing.enable && landing.name == name,
            ),
      ),
      (source) => ClashCore.readProviderNodes(
        source['type'] == 'http' ? {...source, 'type': 'file'} : source,
      ),
    );
  } on FormatException {
    // A stale or ambiguous hop must remain editable. Apply validates it again.
  } on StateError {
    // A missing provider cache cannot establish a binding for this preview.
  }
  final groups = (raw['proxy-groups'] as List? ?? const []).whereType<Map>();
  const chainHop = '✈️ 链式跳板';
  final hop = warp ? WarpConfig.warpHopGroupName : chainHop;
  final excluded =
      proxyDependencyClosure(
        [
          if (hops.isEmpty || hops.first.isEmpty) hop else ...hops,
          if (!warp)
            for (final landing in chain.landingProxies)
              if (landing.enable && landing.dialerProxy != null)
                landing.dialerProxy!.trim(),
        ],
        [
          ...groups,
          // The implicit hop pool can itself reference groups via dialer-proxy.
          {'name': hop, 'include-all': true},
        ],
        raw['proxies'] as List? ?? const [],
        raw['proxy-providers'] as Map? ?? const {},
      )..addAll({
        chainHop,
        WarpConfig.warpHopGroupName,
        chain.dedicatedGroupName,
        ?warpConfig.exitGroupName,
      });
  final keys = {for (final e in labels.entries) e.value: e.key};
  return [
    for (final group in groups)
      if (isInjectionSelector(group) && !excluded.contains(group['name']))
        keys[group['name']] ?? group['name'] as String,
  ];
}

class InjectionGroupsTile extends ConsumerStatefulWidget {
  const InjectionGroupsTile.chain({super.key}) : warp = false;
  const InjectionGroupsTile.warp({super.key}) : warp = true;

  final bool warp;

  @override
  ConsumerState<InjectionGroupsTile> createState() =>
      _InjectionGroupsTileState();
}

class _InjectionGroupsTileState extends ConsumerState<InjectionGroupsTile> {
  bool _loading = false;

  bool get _ready => widget.warp
      ? warpManager.isInitialized &&
            !warpManager.isApplying &&
            !warpManager.isRegistering
      : chainProxyManager.isInitialized && !chainProxyManager.isApplying;

  Map<String, List<String>> get _targets => widget.warp
      ? warpManager.config.injectionGroupsByProfile
      : chainProxyManager.config.injectionGroupsByProfile;

  Future<void> _edit(Profile profile) async {
    if (_loading || !_ready) return;
    final id = profile.id;
    final selected = _targets[id];
    bool stillCurrent() =>
        mounted &&
        _ready &&
        ref.read(currentProfileProvider)?.id == id &&
        listEquals(selected, _targets[id]);
    setState(() => _loading = true);
    late final List<String> groups;
    final labels = <String, String>{};
    try {
      groups = await _loadGroups(profile, widget.warp, labels);
    } catch (_) {
      if (mounted && stillCurrent()) {
        context.showSnackBar(context.l10n.uiCannotReadSavedConfiguration);
      }
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (!mounted || !stillCurrent()) return;
    for (final key in selected ?? const <String>[]) {
      if (key == aggregateSelectorKey) {
        labels[key] ??= context.l10n.aggregateGroupNodes;
      } else if (key.startsWith(memberSelectorPrefix)) {
        final memberId = key.substring(memberSelectorPrefix.length);
        final member = globalState.config.profiles
            .where((p) => p.id == memberId)
            .firstOrNull;
        labels[key] ??= context.l10n.aggregateMemberGroup(
          member?.label ?? context.l10n.unknown,
        );
      }
    }
    var automatic = false;
    final updated = await pickPolicyGroups(
      context,
      title: context.l10n.injectionGroups,
      groups: groups,
      labels: labels,
      selected: selected ?? const [],
      allowAutomatic: true,
      automatic: selected == null,
      onAutomatic: () => automatic = true,
    );
    if (!stillCurrent() ||
        (updated == null && !automatic) ||
        setEquals(updated?.toSet(), selected?.toSet())) {
      return;
    }
    try {
      if (widget.warp) {
        await warpManager.setInjectionGroups(id, updated);
      } else {
        await chainProxyManager.setInjectionGroups(id, updated);
      }
    } catch (_) {
      if (mounted) {
        final error = widget.warp
            ? warpManager.configError
            : chainProxyManager.configError;
        context.showSnackBar(
          error ??
              context.l10n.domainConfigSaveFailed(context.l10n.injectionGroups),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (widget.warp) {
      ref.watch(
        warpProvider.select(
          (m) => (m.config, m.isInitialized, m.isApplying, m.isRegistering),
        ),
      );
    } else {
      ref.watch(
        chainProxyConfigProvider.select(
          (m) => (m.config, m.isInitialized, m.isApplying),
        ),
      );
    }
    final profile = ref.watch(currentProfileProvider);
    final groups = _targets[profile?.id];
    final active = widget.warp || chainProxyManager.config.autoInjectGroups;
    final editable = active && _ready && profile != null;
    final summary = switch (groups) {
      null => l.injectionAuto,
      [] => l.injectionNone,
      _ => '${l.injectionCustom} (${groups.length})',
    };
    return ListTile(
      leading: Icon(
        Icons.account_tree_outlined,
        color: widget.warp ? context.colorScheme.primary : null,
      ),
      title: Text(l.injectionGroups),
      subtitle: TooltipText(
        text: Text(
          profile == null
              ? l.noProfileInEffect
              : '${active ? summary : l.chainDisabled} · ${profile.label ?? profile.id}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodySmall?.copyWith(
            color: editable
                ? context.colorScheme.primary
                : context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_loading)
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (editable)
            const Icon(Icons.chevron_right_rounded, size: 20),
          if (!widget.warp)
            Semantics(
              label: l.autoInjectGroups,
              child: Switch(
                value: active,
                onChanged: !_ready || _loading
                    ? null
                    : (value) async {
                        try {
                          await chainProxyManager.setAutoInjectGroups(value);
                        } catch (_) {
                          if (context.mounted) {
                            context.showSnackBar(
                              chainProxyManager.configError ?? l.chainFailed,
                            );
                          }
                        }
                      },
              ),
            ),
        ],
      ),
      onTap: editable && !_loading ? () => _edit(profile) : null,
    );
  }
}
