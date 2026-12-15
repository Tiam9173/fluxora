import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:fluxora/widgets/fluxora/fluxora_latency_badge.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/choice_picker.dart';
import 'package:fluxora/widgets/section_icon.dart';
import 'package:fluxora/widgets/text.dart';

typedef MeshFrontChoice = ({String name, String provider});

class MeshBindingCard extends StatelessWidget {
  const MeshBindingCard({
    super.key,
    required this.profiles,
    required this.profile,
    required this.bindings,
    required this.groups,
    required this.fronts,
    required this.loading,
    required this.onProfileChanged,
    required this.onBindingChanged,
  });

  final Map<String, String> profiles;
  final String? profile;
  final Map<String, MeshBinding> bindings;
  final List<String> groups;
  final List<MeshFrontChoice> fronts;
  final bool loading;
  final ValueChanged<String> onProfileChanged;
  final ValueChanged<MeshBinding> onBindingChanged;

  Future<void> _pickProfile(BuildContext context) async {
    final l = context.l10n;
    final result = await showChoicePicker<String>(
      context,
      title: l.profiles,
      selected: {?profile},
      options: [
        for (final p in profiles.entries)
          ChoiceOption(
            p.key,
            p.value,
            Icons.folder_outlined,
            detail: bindings[p.key]?.groups.isNotEmpty == true
                ? bindings[p.key]!.groups.take(2).join(' · ')
                : null,
          ),
      ],
    );
    if (context.mounted && result != null && result.single != profile) {
      onProfileChanged(result.single);
    }
  }

  Future<void> _pickGroups(BuildContext context, MeshBinding binding) async {
    final result = await pickPolicyGroups(
      context,
      title: context.l10n.meshGroups,
      selected: binding.groups,
      groups: groups.where(
        (group) => binding.provider.isNotEmpty || group != binding.front,
      ),
    );
    if (!context.mounted || result == null) return;
    onBindingChanged(
      MeshBinding(
        profileId: binding.profileId,
        groups: result,
        front: binding.front,
        provider: binding.provider,
      ),
    );
  }

  Future<void> _pickFront(BuildContext context, MeshBinding binding) async {
    final l = context.l10n;
    const none = (name: '', provider: '');
    final current = (name: binding.front, provider: binding.provider);
    final policyNames = groups.toSet();
    final bound = binding.groups.toSet();
    final eligible = fronts
        .where((f) => f.provider.isNotEmpty || !bound.contains(f.name))
        .toSet();
    final tests = _FrontTests(binding.profileId);
    // A name alone cannot distinguish providers or a same-named top-level hop.
    final result = await showChoicePicker<MeshFrontChoice>(
      context,
      title: l.meshFront,
      selected: {current},
      action: (visible) => tests.button(
        visible.where((o) => !o.missing && o.value != none).map((o) => o.value),
      ),
      options: [
        ChoiceOption(none, l.meshNoFront, Icons.block_rounded),
        for (final f in {if (current != none) current, ...eligible})
          if (f != none)
            ChoiceOption(
              f,
              f.name,
              f.provider.isNotEmpty
                  ? Icons.cloud_outlined
                  : policyNames.contains(f.name)
                  ? Icons.account_tree_outlined
                  : Icons.dns_outlined,
              detail: f.provider.isNotEmpty
                  ? f.provider
                  : policyNames.contains(f.name)
                  ? l.proxyGroup
                  : l.chainNodeSubscription,
              missing: !eligible.contains(f),
              onLongPress: eligible.contains(f) ? () => tests.run([f]) : null,
              trailing: eligible.contains(f)
                  ? tests.badge(f, current == f)
                  : null,
            ),
      ],
    ).whenComplete(tests.close);
    if (!context.mounted || result == null) return;
    onBindingChanged(
      MeshBinding(
        profileId: binding.profileId,
        groups: binding.groups,
        front: result.single.name,
        provider: result.single.provider,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.colorScheme;
    final binding =
        bindings[profile] ??
        MeshBinding(profileId: profile ?? '', groups: const []);
    final selected = binding.groups;
    final ready = !loading && profile != null;
    final divider = Divider(
      height: 1,
      indent: 58,
      endIndent: 12,
      color: colors.outlineVariant.withValues(alpha: .55),
    );
    return FluxoraCard(
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          _BindingRow(
            key: const ValueKey('mesh-profile'),
            icon: Icons.folder_open_rounded,
            title: l.profile,
            value: profiles[profile] ?? l.chainHopNotSelected,
            onTap: profiles.isEmpty ? null : () => _pickProfile(context),
          ),
          if (loading) const LinearProgressIndicator(minHeight: 2) else divider,
          _BindingRow(
            key: const ValueKey('mesh-groups'),
            icon: Icons.layers_outlined,
            title: l.meshGroups,
            value: selected.isEmpty
                ? l.chainHopNotSelected
                : selected.take(2).join(' · '),
            count: selected.length,
            missing: ready && selected.any((g) => !groups.contains(g)),
            onTap: ready ? () => _pickGroups(context, binding) : null,
          ),
          divider,
          _BindingRow(
            key: const ValueKey('mesh-front'),
            icon: Icons.route_outlined,
            title: l.meshFront,
            value: binding.front.isEmpty
                ? l.meshNoFront
                : [
                    binding.front,
                    if (binding.provider.isNotEmpty) binding.provider,
                  ].join(' · '),
            missing:
                ready &&
                binding.front.isNotEmpty &&
                ((binding.provider.isEmpty &&
                        selected.contains(binding.front)) ||
                    !fronts.contains((
                      name: binding.front,
                      provider: binding.provider,
                    ))),
            onTap: ready && selected.isNotEmpty
                ? () => _pickFront(context, binding)
                : null,
          ),
        ],
      ),
    );
  }
}

class _BindingRow extends StatelessWidget {
  const _BindingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.count,
    this.missing = false,
  });
  final IconData icon;
  final String title, value;
  final VoidCallback? onTap;
  final int? count;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return ListTile(
      shape: const RoundedRectangleBorder(
        borderRadius: FluxoraRadius.listItemAll,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      horizontalTitleGap: 12,
      leading: SectionIcon(
        icon,
        color: missing
            ? colors.error
            : onTap == null
            ? colors.outline
            : colors.primary,
      ),
      title: Text(
        title,
        style: context.textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      subtitle: TooltipText(
        text: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: missing
                ? colors.error
                : onTap == null
                ? colors.onSurfaceVariant
                : colors.onSurface,
          ),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (missing)
            Tooltip(
              message: context.l10n.domainUnavailable,
              child: Icon(
                Icons.error_outline_rounded,
                color: colors.error,
                size: 20,
              ),
            )
          else if (count != null && count! > 0)
            Badge(
              backgroundColor: colors.primaryContainer,
              textColor: colors.onPrimaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              largeSize: 24,
              label: Text(
                '$count',
                semanticsLabel: context.l10n.selectedCountTitle(count!),
              ),
            ),
          if (onTap != null) const SizedBox(width: 6),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
              size: 20,
            ),
        ],
      ),
      enabled: onTap != null,
      onTap: onTap,
    );
  }
}

/// Scoped to one picker. Name-only delay history is ambiguous across providers.
class _FrontTests extends ChangeNotifier {
  _FrontTests(this.profileId);
  final String profileId;
  final _values = <MeshFrontChoice, int?>{};
  bool _closed = false;
  bool _testing = false;
  int? _generation;
  int? _groupGeneration;
  String? _url;

  void close() {
    _closed = true;
    dispose();
  }

  bool get _ready =>
      !_closed &&
      globalState.appController.canTestProfileDelay(profileId) &&
      clashCore.canProbeHop;

  bool get _current {
    if (!_ready) return false;
    final controller = globalState.appController;
    return controller.delayConfigGeneration == _generation &&
        controller.groupDelayGeneration == _groupGeneration &&
        controller.ref.read(getRealTestUrlProvider()) == _url;
  }

  Future<void> run(Iterable<MeshFrontChoice> choices) async {
    if (!_ready || _testing) return;
    final controller = globalState.appController;
    if (!_current) _values.clear();
    _generation = controller.delayConfigGeneration;
    _groupGeneration = controller.groupDelayGeneration;
    _url = controller.ref.read(getRealTestUrlProvider());
    final targets = choices.iterator;
    _testing = true;
    notifyListeners();
    Future<void> worker() async {
      while (_current && targets.moveNext()) {
        final target = targets.current;
        _values[target] = 0;
        notifyListeners();
        int? result;
        try {
          result = await clashCore.getHopDelay(
            _url!,
            target.name,
            target.provider,
            isCurrent: () => _current,
          );
        } catch (_) {
          // An interrupted transport does not prove the node timed out.
          result = null;
        }
        if (!_current) return;
        _values[target] = result;
        notifyListeners();
      }
    }

    try {
      final limit = globalState.config.proxiesStyle.concurrencyLimit.clamp(
        1,
        maxConcurrentDelayTests,
      );
      await Future.wait(List.generate(limit, (_) => worker()));
    } finally {
      _testing = false;
      if (!_current) _values.clear();
      if (!_closed) notifyListeners();
    }
  }

  Widget button(Iterable<MeshFrontChoice> visible) => Consumer(
    builder: (context, ref, _) {
      final active = ref.watch(currentProfileIdProvider) == profileId;
      final ready =
          ref.watch(initProvider) &&
          !ref.watch(isRestartingCoreProvider) &&
          ref.watch(connectionTargetProvider) == null;
      return ListenableBuilder(
        listenable: this,
        builder: (context, _) => HopDelayButton(
          active: active,
          testing: _testing,
          onPressed: ready && _ready && visible.isNotEmpty
              ? () => run(visible)
              : null,
        ),
      );
    },
  );

  Widget badge(MeshFrontChoice target, bool selected) => Consumer(
    builder: (context, ref, _) {
      final active =
          ref.watch(currentProfileIdProvider) == profileId &&
          ref.watch(initProvider) &&
          !ref.watch(isRestartingCoreProvider) &&
          ref.watch(connectionTargetProvider) == null &&
          clashCore.canProbeHop;
      ref.watch(getRealTestUrlProvider());
      ref.watch(selectedMapProvider);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active)
            ListenableBuilder(
              listenable: this,
              builder: (context, _) {
                final valid = _current && _values.containsKey(target);
                final value = valid ? _values[target] : null;
                final failed = valid && value == null;
                return Tooltip(
                  message: failed
                      ? context.l10n.uiErrorSpeedTestUnavailable
                      : context.l10n.startTest,
                  child: InkWell(
                    onTap: _testing || !_ready ? null : () => run([target]),
                    child: Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 48,
                        maxWidth: 86,
                      ),
                      child: failed
                          ? Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: context.colorScheme.error,
                            )
                          : FluxoraLatencyBadge(
                              delay: value,
                              timeoutLabel: context.l10n.timeoutLabel,
                            ),
                    ),
                  ),
                );
              },
            ),
          const SizedBox(width: 6),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 21,
            color: selected
                ? context.colorScheme.primary
                : context.colorScheme.onSurfaceVariant,
          ),
        ],
      );
    },
  );
}
