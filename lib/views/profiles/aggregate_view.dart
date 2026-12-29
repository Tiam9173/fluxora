import 'dart:async';
import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/node_details.dart';
import 'package:fluxora/common/startup_cancellation.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/views/profiles/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/card.dart';
import 'package:fluxora/widgets/choice_picker.dart';
import 'package:fluxora/widgets/dialog.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/section_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:flutter/services.dart';
import 'profile_export.dart';

@visibleForTesting
bool isAggregatePreviewRequestCurrent({
  required int requestGeneration,
  required int currentGeneration,
  required String? requestAggregateId,
  required String? currentAggregateId,
  required Object? requestAggregateIdentity,
  required Object? currentAggregateIdentity,
  required Object requestSourceIdentity,
  required Object? currentSourceIdentity,
}) {
  return requestGeneration == currentGeneration &&
      requestAggregateId == currentAggregateId &&
      identical(requestAggregateIdentity, currentAggregateIdentity) &&
      identical(requestSourceIdentity, currentSourceIdentity);
}

/// Edits a derived configuration without switching the active subscription.
class AggregateView extends ConsumerStatefulWidget {
  final String? aggregateId;

  const AggregateView({super.key, this.aggregateId});

  @override
  ConsumerState<AggregateView> createState() => _AggregateViewState();
}

class _AggregateMemberStats {
  final int nodes;
  final int groups;
  final int rules;
  final bool failed;
  final _AggregateMemberError? error;

  const _AggregateMemberStats({
    required this.nodes,
    required this.groups,
    required this.rules,
    this.failed = false,
    this.error,
  });
}

enum _AggregateMemberError { missing, unreadable, invalidConfig }

class _AggregateViewState extends ConsumerState<AggregateView> {
  late List<Profile> profiles;
  String? _editingId;
  final Map<String, TextEditingController> _aliasControllers = {};
  final Map<String, Timer> _aliasTimers = {};
  final Map<String, _AggregateMemberStats> _stats = {};
  bool _loadingStats = true;
  bool _syncingSources = false;
  bool _buildingPreview = false;
  Completer<void>? _previewCancellation;
  int _previewGeneration = 0;

  @override
  void initState() {
    super.initState();
    profiles = globalState.config.profiles
        .where((p) => globalState.config.aggregateForProfile(p.id) == null)
        .toList();
    _editingId = widget.aggregateId ?? globalState.config.currentAggregate?.id;
    _loadStats();
  }

  Future<void> _loadStats() async {
    if (!_loadingStats && mounted) {
      setState(() => _loadingStats = true);
    }
    final next = <String, _AggregateMemberStats>{};
    for (final profile in profiles) {
      if (!mounted) return;
      try {
        // Statistics describe saved subscriptions, even while the service is
        // stopped or reconnecting. Do not wake the core just to count rows.
        final content = await File(
          await appPath.getProfilePath(profile.id),
        ).readAsString();
        final config =
            content.trimLeft().startsWith('age-encryption.org/') ||
                content.contains('-----BEGIN AGE ENCRYPTED FILE-----')
            ? await globalState.getProfileConfig(profile.id)
            : await compute(decodeNodeConfig, utils.patchYamlConfig(content));
        if (config.isEmpty) throw const FormatException('Empty subscription');
        final proxies = config['proxies'];
        final groups = config['proxy-groups'];
        final rules = config['rules'] ?? config['rule'];
        next[profile.id] = _AggregateMemberStats(
          nodes: proxies is List ? proxies.length : 0,
          groups: groups is List ? groups.length : 0,
          rules: rules is List ? rules.length : 0,
        );
      } on FileSystemException catch (e) {
        next[profile.id] = _AggregateMemberStats(
          nodes: 0,
          groups: 0,
          rules: 0,
          failed: true,
          error: e.osError?.errorCode == 2
              ? _AggregateMemberError.missing
              : _AggregateMemberError.unreadable,
        );
      } on FormatException {
        next[profile.id] = const _AggregateMemberStats(
          nodes: 0,
          groups: 0,
          rules: 0,
          failed: true,
          error: _AggregateMemberError.invalidConfig,
        );
      } catch (_) {
        next[profile.id] = const _AggregateMemberStats(
          nodes: 0,
          groups: 0,
          rules: 0,
          failed: true,
          error: _AggregateMemberError.unreadable,
        );
      }
    }
    if (!mounted) return;
    setState(() {
      _stats
        ..clear()
        ..addAll(next);
      _loadingStats = false;
    });
  }

  Future<void> _syncSources() async {
    if (_loadingStats || _syncingSources) return;
    _invalidatePreview();
    final aggregate = _activeAggregate;
    if (aggregate == null) {
      await _loadStats();
      return;
    }

    final sourceIds = {aggregate.baseProfileId, ...aggregate.memberIds}
      ..remove(null);
    final sources = ref
        .read(profilesProvider)
        .where((profile) => sourceIds.contains(profile.id))
        .toList();
    if (mounted) setState(() => _syncingSources = true);
    try {
      await syncProfileSources(context, sources);
      if (mounted) {
        profiles = ref
            .read(profilesProvider)
            .where(
              (profile) =>
                  globalState.config.aggregateForProfile(profile.id) == null,
            )
            .toList();
      }
      await _loadStats();
    } finally {
      if (mounted) setState(() => _syncingSources = false);
    }
  }

  @override
  void dispose() {
    _invalidatePreview();
    for (final timer in _aliasTimers.values) {
      timer.cancel();
    }
    for (final controller in _aliasControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _aliasController(Profile profile) {
    return _aliasControllers.putIfAbsent(
      profile.id,
      () => TextEditingController(text: profile.aggregateAlias),
    );
  }

  Profile? _profileById(String id) {
    final index = profiles.indexWhere((profile) => profile.id == id);
    return index == -1 ? null : profiles[index];
  }

  void _replaceProfile(Profile profile) {
    _invalidatePreview();
    final index = profiles.indexWhere((item) => item.id == profile.id);
    if (index == -1) return;
    final previous = profiles[index];
    var next = profile;
    if (previous.aggregateAlias != profile.aggregateAlias) {
      final oldAlias = previous.aggregateAlias.isNotEmpty
          ? previous.aggregateAlias
          : (previous.label ?? previous.id);
      final newAlias = profile.aggregateAlias.isNotEmpty
          ? profile.aggregateAlias
          : (profile.label ?? profile.id);
      final oldPrefix = '[$oldAlias] ';
      final currentGroup = profile.currentGroupName;
      next = profile.copyWith(
        selectedMap: remapAggregateSelection(
          profile.selectedMap,
          oldAlias: oldAlias,
          newAlias: newAlias,
        ),
        currentGroupName:
            currentGroup != null && currentGroup.startsWith(oldPrefix)
            ? '[$newAlias] ${currentGroup.substring(oldPrefix.length)}'
            : currentGroup,
      );
    }
    setState(() => profiles[index] = next);
    globalState.appController.setProfileAndAutoApply(next);
  }

  AggregateProfile? get _activeAggregate => globalState.config.aggregates
      .where((aggregate) => aggregate.id == _editingId)
      .firstOrNull;

  Config get _settings => globalState.config.copyWith(
    currentProfileId: _activeAggregate?.profileId,
    currentAggregateId: _editingId,
  );

  String? get _baseProfileId =>
      _activeAggregate?.baseProfileId ??
      globalState.config.currentAggregate?.baseProfileId ??
      globalState.config.currentProfileId ??
      profiles.firstOrNull?.id;

  void _applyIfActive() {
    if (_activeAggregate?.id == globalState.config.currentAggregate?.id) {
      globalState.appController.applyProfileDebounce(silence: true);
    }
  }

  bool _isMember(Profile profile) {
    final active = _activeAggregate;
    if (active != null) return active.memberIds.contains(profile.id);
    return profile.joinAggregate;
  }

  Future<void> _pickAggregate() async {
    final l = context.l10n;
    final names = {for (final p in profiles) p.id: p.label ?? p.id};
    final selected = _activeAggregate?.id ?? '';
    int memberCount(AggregateProfile item) => item.memberIds
        .where((id) => id != item.baseProfileId && names.containsKey(id))
        .toSet()
        .length;
    final result = await showChoicePicker<String>(
      context,
      title: l.aggregateProfiles,
      selected: {selected},
      options: [
        ChoiceOption('', l.aggregateDefault, Icons.tune_rounded),
        for (final item in globalState.config.aggregates)
          ChoiceOption(
            item.id,
            item.name,
            Icons.layers_outlined,
            detail: [
              '${l.aggregateMembers} ${memberCount(item)}',
              names[item.baseProfileId] ?? l.aggregateSourceMissing,
            ].join(' · '),
          ),
      ],
    );
    if (!mounted || result == null || result.single == selected) return;
    _invalidatePreview();
    setState(() => _editingId = result.single.isEmpty ? null : result.single);
  }

  Future<void> _pickBase(AggregateProfile aggregate) async {
    final selected = _baseProfileId;
    final result = await showChoicePicker<String>(
      context,
      title: context.l10n.aggregateBaseProfile,
      selected: {?selected},
      options: [
        for (final profile in profiles)
          ChoiceOption(
            profile.id,
            profile.label ?? profile.id,
            Icons.folder_outlined,
            detail: _stats.containsKey(profile.id)
                ? _statsText(profile.id)
                : null,
          ),
      ],
    );
    if (!mounted || result == null || result.single == selected) return;
    final current = _activeAggregate;
    if (current == null || current.id != aggregate.id) return;
    _invalidatePreview();
    await globalState.appController.saveAggregate(
      current.copyWith(baseProfileId: result.single),
    );
    if (mounted) setState(() {});
  }

  Future<void> _editAggregateName({AggregateProfile? aggregate}) async {
    final controller = TextEditingController(text: aggregate?.name ?? '');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GlassAlertDialog(
          title: Text(
            aggregate == null
                ? appLocalizations.aggregateNew
                : appLocalizations.aggregateRename,
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: appLocalizations.aggregateName,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(appLocalizations.cancel),
            ),
            TextButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                final current = globalState.config;
                final updated =
                    aggregate?.copyWith(name: name) ??
                    AggregateProfile(
                      id: utils.uuidV4,
                      name: name,
                      baseProfileId: _baseProfileId,
                      mode: current.effectiveAggregateMode,
                    );
                _invalidatePreview();
                await globalState.appController.saveAggregate(updated);
                if (mounted) setState(() => _editingId = updated.id);
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(appLocalizations.save),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAggregate() async {
    final aggregate = _activeAggregate;
    if (aggregate == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        title: Text(appLocalizations.aggregateDelete),
        content: Text(aggregate.name),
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
    if (confirmed != true) return;
    _invalidatePreview();
    if (aggregate.profileId case final id?) {
      await globalState.appController.deleteProfile(id);
    }
    if (mounted) setState(() => _editingId = null);
  }

  Future<void> _setJoin(Profile profile, bool value) async {
    final active = _activeAggregate;
    if (active == null) {
      if (!value) {
        _replaceProfile(profile.copyWith(joinAggregate: false));
        return;
      }
      final created = AggregateProfile(
        id: utils.uuidV4,
        name: appLocalizations.aggregateTitle,
        baseProfileId: _baseProfileId,
        memberIds: [profile.id],
      );
      _invalidatePreview();
      await globalState.appController.saveAggregate(created);
      if (mounted) setState(() => _editingId = created.id);
      return;
    }
    final memberIds = [...active.memberIds];
    if (value) {
      if (!memberIds.contains(profile.id)) memberIds.add(profile.id);
    } else {
      memberIds.remove(profile.id);
    }
    _invalidatePreview();
    await globalState.appController.saveAggregate(
      active.copyWith(memberIds: memberIds),
    );
    if (mounted) setState(() {});
  }

  Future<void> _setHideSourceProfiles(bool value) async {
    final aggregate = _activeAggregate;
    if (aggregate == null || aggregate.hideSourceProfiles == value) return;
    _invalidatePreview();
    await globalState.appController.saveAggregate(
      aggregate.copyWith(hideSourceProfiles: value),
      applyIfActive: false,
    );
    if (mounted) setState(() {});
  }

  Config _withAggregateSettings({
    AggregateMode? mode,
    bool? nodes,
    bool? groups,
    bool? rules,
    bool? ruleProviders,
    bool? nodeOverrides,
    OverrideData? overrideData,
  }) {
    final current = globalState.config;
    final active = _activeAggregate;
    if (active == null) {
      return current.copyWith(
        aggregateMode: mode ?? current.aggregateMode,
        aggregateMergeNodes: nodes ?? current.aggregateMergeNodes,
        aggregateMergeGroups: groups ?? current.aggregateMergeGroups,
        aggregateMergeRules: rules ?? current.aggregateMergeRules,
        aggregateMergeRuleProviders:
            ruleProviders ?? current.aggregateMergeRuleProviders,
        aggregateApplyNodeOverrides:
            nodeOverrides ?? current.aggregateApplyNodeOverrides,
        aggregateOverrideData: overrideData ?? current.aggregateOverrideData,
      );
    }
    final updated = active.copyWith(
      mode: mode ?? active.mode,
      mergeNodes: nodes ?? active.mergeNodes,
      mergeGroups: groups ?? active.mergeGroups,
      mergeRules: rules ?? active.mergeRules,
      mergeRuleProviders: ruleProviders ?? active.mergeRuleProviders,
      applyNodeOverrides: nodeOverrides ?? active.applyNodeOverrides,
      overrideData: overrideData ?? active.overrideData,
    );
    return current.copyWith(
      aggregates: current.aggregates
          .map((item) => item.id == active.id ? updated : item)
          .toList(),
    );
  }

  Future<void> _setMode(AggregateMode mode) async {
    if (_settings.effectiveAggregateMode == mode) return;
    _invalidatePreview();
    final next = _withAggregateSettings(mode: mode);
    globalState.config = next;
    await preferences.saveConfig(next);
    _applyIfActive();
    if (mounted) setState(() {});
  }

  Future<void> _setCustomOption({
    bool? nodes,
    bool? groups,
    bool? rules,
    bool? ruleProviders,
    bool? nodeOverrides,
  }) async {
    _invalidatePreview();
    final next = _withAggregateSettings(
      nodes: nodes,
      groups: groups,
      rules: rules,
      ruleProviders: ruleProviders,
      nodeOverrides: nodeOverrides,
    );
    globalState.config = next;
    await preferences.saveConfig(next);
    _applyIfActive();
    if (mounted) setState(() {});
  }

  Future<void> _setAggregateOverride({
    bool? enable,
    OverrideRuleType? type,
  }) async {
    _invalidatePreview();
    final override = _settings.effectiveAggregateOverride;
    final next = override.copyWith(
      enable: enable ?? override.enable,
      rule: type == null ? override.rule : override.rule.copyWith(type: type),
    );
    final config = _withAggregateSettings(overrideData: next);
    globalState.config = config;
    await preferences.saveConfig(config);
    _applyIfActive();
    if (mounted) setState(() {});
  }

  Future<void> _editAggregateOverrideRules() async {
    final override = _settings.effectiveAggregateOverride;
    final controller = TextEditingController(
      text: override.rule.rules.map((rule) => rule.value).join('\n'),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GlassAlertDialog(
          title: Text(appLocalizations.aggregateOverride),
          content: TextField(
            controller: controller,
            minLines: 10,
            maxLines: 16,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: 'DOMAIN,example.com,DIRECT',
              helperText: appLocalizations.aggregateOverrideHint,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(appLocalizations.cancel),
            ),
            TextButton(
              onPressed: () async {
                final rules = controller.text
                    .split('\n')
                    .map((line) => line.trim())
                    .where((line) => line.isNotEmpty)
                    .map(Rule.value)
                    .toList();
                final override = _settings.effectiveAggregateOverride;
                final next = override.copyWith(
                  rule: override.rule.updateRules((_) => rules),
                );
                final config = _withAggregateSettings(overrideData: next);
                _invalidatePreview();
                globalState.config = config;
                await preferences.saveConfig(config);
                _applyIfActive();
                if (mounted) setState(() {});
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(appLocalizations.save),
            ),
          ],
        );
      },
    );
  }

  bool _hasDuplicateAliases(String currentProfileId) {
    final seen = <String>{};
    for (final profile in profiles) {
      if (profile.id == currentProfileId || !_isMember(profile)) continue;
      final alias = profile.aggregateAlias.isNotEmpty
          ? profile.aggregateAlias
          : (profile.label ?? profile.id);
      if (!seen.add(alias.toLowerCase())) return true;
    }
    return false;
  }

  void _fixDuplicateAliases(String currentProfileId) {
    final used = <String>{};
    var changed = false;
    for (var index = 0; index < profiles.length; index++) {
      final profile = profiles[index];
      if (profile.id == currentProfileId || !_isMember(profile)) continue;
      final preferred = profile.aggregateAlias.isNotEmpty
          ? profile.aggregateAlias
          : (profile.label ?? profile.id);
      final unique = uniqueAggregateAlias(preferred, used);
      if (profile.aggregateAlias != unique) {
        profiles[index] = profile.copyWith(aggregateAlias: unique);
        changed = true;
      }
    }
    if (!changed) return;
    _invalidatePreview();
    globalState.appController.setProfiles([
      ...profiles,
      ...globalState.config.profiles.where(
        (p) => globalState.config.aggregateForProfile(p.id) != null,
      ),
    ]);
    globalState.appController.applyProfileDebounce(silence: true);
    globalState.showNotifier(appLocalizations.aggregateFixAliasesDone);
    if (mounted) setState(() {});
  }

  void _reorderProfiles(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    _invalidatePreview();
    setState(() {
      final profile = profiles.removeAt(oldIndex);
      profiles.insert(newIndex, profile);
    });
    globalState.appController.setProfiles([
      ...profiles,
      ...globalState.config.profiles.where(
        (p) => globalState.config.aggregateForProfile(p.id) != null,
      ),
    ]);
    globalState.appController.applyProfileDebounce(silence: true);
  }

  void _scheduleAlias(Profile profile, String value) {
    _aliasTimers[profile.id]?.cancel();
    _aliasTimers[profile.id] = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final current = _profileById(profile.id);
      if (current == null) return;
      final alias = value.trim();
      if (alias == current.aggregateAlias) return;
      _replaceProfile(current.copyWith(aggregateAlias: alias));
    });
  }

  Map<String, String> _memberAliases(String currentProfileId) {
    final aliases = <String, String>{};
    final used = <String>{};
    for (final profile in profiles) {
      if (profile.id == currentProfileId || !_isMember(profile)) continue;
      aliases[profile.id] = uniqueAggregateAlias(
        profile.aggregateAlias.isNotEmpty
            ? profile.aggregateAlias
            : (profile.label ?? profile.id),
        used,
      );
    }
    return aliases;
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(text, style: context.textTheme.titleSmall),
    );
  }

  Widget _card(BuildContext context, Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(FluxoraRadius.md),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(FluxoraSpacing.md),
      child: child,
    );
  }

  String _statsText(String id) {
    final stats = _stats[id];
    if (stats == null && _loadingStats) return '…';
    if (stats == null || stats.failed) return context.l10n.aggregateStatsFailed;
    return context.l10n.aggregateStats(stats.nodes, stats.groups, stats.rules);
  }

  Widget _memberTile(
    BuildContext context,
    Profile profile,
    bool isCurrent,
    int index,
  ) {
    final isMember = _isMember(profile);
    final stats = _stats[profile.id];
    final failed = stats?.failed == true;
    final updated = profile.lastUpdateDate;
    final statsText = _statsText(profile.id);
    final subtitle = updated == null
        ? statsText
        : '$statsText · ${appLocalizations.aggregateLastUpdated(updated.displayDate)}';
    return Padding(
      key: ValueKey(profile.id),
      padding: const EdgeInsets.only(bottom: 8),
      child: _card(
        context,
        Column(
          children: [
            Row(
              children: [
                Icon(
                  isCurrent ? Icons.flag_outlined : Icons.link_rounded,
                  size: 18,
                  color: isCurrent
                      ? context.colorScheme.primary
                      : context.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.label ?? profile.id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyLarge,
                      ),
                      Text(
                        subtitle,
                        style: context.textTheme.labelSmall?.toLight.copyWith(
                          color: failed ? context.colorScheme.error : null,
                        ),
                      ),
                      if (failed && stats?.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            switch (stats!.error!) {
                              _AggregateMemberError.missing =>
                                context.l10n.aggregateSourceMissing,
                              _AggregateMemberError.unreadable =>
                                context.l10n.uiAggregateSourceUnreadable,
                              _AggregateMemberError.invalidConfig =>
                                context.l10n.profileParseErrorDesc,
                            },
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.toLight
                                .copyWith(color: context.colorScheme.error),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isCurrent)
                  Chip(
                    label: Text(appLocalizations.aggregateBaseProfile),
                    visualDensity: VisualDensity.compact,
                  )
                else
                  Switch(
                    value: isMember,
                    onChanged: (value) => _setJoin(profile, value),
                  ),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.drag_handle,
                      size: 20,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (!isCurrent && isMember) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _aliasController(profile),
                onChanged: (value) => _scheduleAlias(profile, value),
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.aggregatePrefix,
                  hintText: profile.label ?? profile.id,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _modeCard(
    BuildContext context, {
    required AggregateMode mode,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final selected = _settings.effectiveAggregateMode == mode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CommonCard(
        radius: FluxoraRadius.compactCard,
        isSelected: selected,
        onPressed: () => _setMode(mode),
        child: Padding(
          padding: const EdgeInsets.all(FluxoraSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? context.colorScheme.primary
                    : context.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: context.textTheme.titleSmall,
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check_circle,
                            size: 18,
                            color: context.colorScheme.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: context.textTheme.bodySmall?.toLight,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, String currentProfileId) {
    final aliases = _memberAliases(currentProfileId);
    if (aliases.isEmpty) {
      return Text(
        appLocalizations.aggregateNoMembers,
        style: context.textTheme.bodyMedium?.toLight,
      );
    }
    if (_settings.effectiveAggregateMode == AggregateMode.nodePool) {
      return Column(
        children: [
          for (final entry in aliases.entries)
            _previewRow(
              context,
              icon: Icons.add_link_rounded,
              title: entry.value,
              source: appLocalizations.aggregateBaseProfile,
            ),
        ],
      );
    }
    final rows = <Widget>[];
    for (final entry in aliases.entries) {
      rows.add(
        _previewRow(
          context,
          icon: Icons.dns_outlined,
          title: appLocalizations.aggregateMemberGroup(entry.value),
          source: appLocalizations.aggregateNotCurrent,
        ),
      );
      rows.add(
        _previewRow(
          context,
          icon: Icons.speed_outlined,
          title: appLocalizations.aggregateMemberAuto(entry.value),
          source: appLocalizations.aggregateNotCurrent,
        ),
      );
    }
    rows.add(
      _previewRow(
        context,
        icon: Icons.hub_outlined,
        title: appLocalizations.aggregateGroupNodes,
        source: appLocalizations.aggregateCurrent,
      ),
    );
    rows.add(
      _previewRow(
        context,
        icon: Icons.auto_awesome_outlined,
        title: appLocalizations.aggregateGroupAuto,
        source: appLocalizations.aggregateCurrent,
      ),
    );
    return Column(children: rows);
  }

  Widget _previewRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String source,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: context.textTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(source, style: context.textTheme.labelSmall?.toLight),
        ],
      ),
    );
  }

  String _scriptCoverageText(String currentProfileId) {
    final currentProfile =
        _settings.currentProfile ?? _profileById(currentProfileId);
    final scriptEnabled =
        globalState.config.scriptProps.currentScript != null &&
        (currentProfile?.useScriptOverride ?? false);
    if (!scriptEnabled) return appLocalizations.aggregateScriptOff;
    var nodes = 0;
    for (final profile in profiles) {
      if (profile.id != currentProfileId && !_isMember(profile)) continue;
      nodes += _stats[profile.id]?.nodes ?? 0;
    }
    return appLocalizations.aggregateScriptSees(nodes);
  }

  Future<void> _showEffectivePreview() async {
    if (_buildingPreview) return;
    final profile = _settings.currentProfile;
    if (profile == null) {
      globalState.showNotifier(appLocalizations.aggregatePreviewFailed);
      return;
    }
    final aggregate = _activeAggregate;
    final generation = ++_previewGeneration;
    setState(() => _buildingPreview = true);
    final cancellation = Completer<void>();
    _previewCancellation = cancellation;
    try {
      final sourceConfig = await globalState.getProfileConfig(
        profile.id,
        applyNodeOverrides: false,
      );
      if (!_previewIsCurrent(generation, aggregate, profile)) return;
      final sourceYaml = await encodeYamlTask(sourceConfig);
      if (!_previewIsCurrent(generation, aggregate, profile)) return;
      final preview = await globalState.previewAggregate(
        profile,
        cancellation: cancellation,
      );
      if (!_previewIsCurrent(generation, aggregate, profile)) return;
      final raw = preview.config;
      final mergeReport = preview.mergeReport;
      final diff = preview.diff;
      final limited = preview.limited;
      if (raw.isEmpty) throw StateError('empty config');
      final yaml = await encodeYamlTask(raw);
      if (!_previewIsCurrent(generation, aggregate, profile)) return;
      final proxies = raw['proxies'];
      final groups = raw['proxy-groups'];
      final rules = raw['rules'];
      final groupNames = groups is List
          ? groups
                .whereType<Map>()
                .map((group) => group['name'])
                .whereType<String>()
                .toList()
          : <String>[];
      final proxyNames = proxies is List
          ? proxies
                .whereType<Map>()
                .map((proxy) => proxy['name'])
                .whereType<String>()
                .toList()
          : <String>[];
      final ruleStrings = rules is List
          ? rules.whereType<String>().toList()
          : <String>[];
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return GlassAlertDialog(
            title: Text(appLocalizations.aggregatePreviewTitle),
            content: SizedBox(
              width: double.maxFinite,
              height: 480,
              child: DefaultTabController(
                length: 6,
                child: Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      tabs: [
                        Tab(text: appLocalizations.aggregatePreviewOverview),
                        Tab(text: appLocalizations.aggregatePreviewNodes),
                        Tab(text: appLocalizations.aggregatePreviewGroups),
                        Tab(text: appLocalizations.aggregatePreviewRules),
                        Tab(text: appLocalizations.aggregatePreviewSourceYaml),
                        Tab(text: appLocalizations.aggregatePreviewYaml),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          ListView(
                            children: [
                              Text(
                                appLocalizations.aggregateStats(
                                  proxyNames.length,
                                  groupNames.length,
                                  ruleStrings.length,
                                ),
                                style: Theme.of(
                                  dialogContext,
                                ).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              if (!limited)
                                Text(
                                  appLocalizations.aggregatePreviewHint,
                                  style: Theme.of(
                                    dialogContext,
                                  ).textTheme.bodySmall,
                                ),
                              if (limited) ...[
                                const SizedBox(height: 8),
                                Text(
                                  appLocalizations.aggregatePreviewLimited,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          dialogContext,
                                        ).colorScheme.error,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                appLocalizations.aggregatePreviewSensitive,
                                style: Theme.of(dialogContext)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        dialogContext,
                                      ).colorScheme.error,
                                    ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                appLocalizations.aggregateConflicts,
                                style: Theme.of(
                                  dialogContext,
                                ).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 6),
                              if (mergeReport == null || mergeReport.isEmpty)
                                Text(appLocalizations.aggregateNoConflicts)
                              else ...[
                                for (final rename
                                    in mergeReport.groupRenames.take(8))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: Text(
                                      appLocalizations.aggregateGroupRenamed(
                                        rename.from,
                                        rename.to,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                if (mergeReport.droppedRules.isNotEmpty)
                                  Text(
                                    appLocalizations.aggregateDroppedRules(
                                      mergeReport.droppedRules.length,
                                    ),
                                  ),
                                if (mergeReport.droppedGroupProxies.isNotEmpty)
                                  Text(
                                    appLocalizations.aggregateDroppedProxies(
                                      mergeReport.droppedGroupProxies.length,
                                    ),
                                  ),
                                if (mergeReport.skippedProviders.isNotEmpty)
                                  Text(
                                    appLocalizations.aggregateSkippedProviders(
                                      mergeReport.skippedProviders.length,
                                    ),
                                  ),
                              ],
                              const SizedBox(height: 14),
                              Text(
                                appLocalizations.aggregateDiff,
                                style: Theme.of(
                                  dialogContext,
                                ).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 6),
                              if (diff == null)
                                Text(appLocalizations.aggregatePreviewNote)
                              else if (!diff.comparable)
                                Text(appLocalizations.uiComparisonUnavailable)
                              else if (diff.isEmpty)
                                Text(appLocalizations.aggregateNoDiff)
                              else ...[
                                Text(
                                  appLocalizations.aggregateDiffNodes(
                                    diff.addedNodes,
                                    diff.removedNodes,
                                  ),
                                ),
                                Text(
                                  appLocalizations.aggregateDiffGroups(
                                    diff.addedGroups,
                                    diff.removedGroups,
                                  ),
                                ),
                                Text(
                                  appLocalizations.aggregateDiffRules(
                                    diff.addedRules,
                                    diff.removedRules,
                                  ),
                                ),
                                if (diff.modifiedNodes > 0)
                                  Text(
                                    appLocalizations.aggregateDiffNodesChanged(
                                      diff.modifiedNodes,
                                    ),
                                  ),
                                if (diff.modifiedGroups > 0)
                                  Text(
                                    appLocalizations.aggregateDiffGroupsChanged(
                                      diff.modifiedGroups,
                                    ),
                                  ),
                                if (diff.nodeOrderChanged ||
                                    diff.groupOrderChanged ||
                                    diff.reorderedGroupMembers > 0 ||
                                    diff.ruleOrderChanged)
                                  Text(
                                    appLocalizations.aggregateDiffOrderChanged(
                                      diff.nodeOrderChanged ? 1 : 0,
                                      diff.groupOrderChanged ? 1 : 0,
                                      diff.reorderedGroupMembers,
                                      diff.ruleOrderChanged ? 1 : 0,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                          ListView(
                            children: [
                              for (final name in proxyNames.take(300))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          ListView(
                            children: [
                              for (final name in groupNames.take(300))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          ListView(
                            children: [
                              for (final rule in ruleStrings.take(300))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    rule,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  appLocalizations.aggregatePreviewSensitive,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          dialogContext,
                                        ).colorScheme.error,
                                      ),
                                ),
                              ),
                              Expanded(
                                child: Scrollbar(
                                  child: SingleChildScrollView(
                                    child: SelectableText(
                                      sourceYaml,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  appLocalizations.aggregatePreviewSensitive,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          dialogContext,
                                        ).colorScheme.error,
                                      ),
                                ),
                              ),
                              Expanded(
                                child: Scrollbar(
                                  child: SingleChildScrollView(
                                    child: SelectableText(
                                      yaml,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: yaml));
                  globalState.showNotifier(appLocalizations.copySuccess);
                },
                child: Text(appLocalizations.copy),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(appLocalizations.close),
              ),
            ],
          );
        },
      );
    } on StartupCancelled {
      // Cancellation is expected when the edited aggregate or source changes.
    } catch (e) {
      if (mounted) {
        globalState.showNotifier(
          '${appLocalizations.aggregatePreviewFailed}: $e',
        );
      }
    } finally {
      if (identical(_previewCancellation, cancellation)) {
        _previewCancellation = null;
      }
      if (!cancellation.isCompleted) cancellation.complete();
      if (mounted) setState(() => _buildingPreview = false);
    }
  }

  void _invalidatePreview() {
    _previewGeneration++;
    final cancellation = _previewCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }

  bool _previewIsCurrent(
    int generation,
    AggregateProfile? aggregate,
    Profile profile,
  ) {
    return isAggregatePreviewRequestCurrent(
          requestGeneration: generation,
          currentGeneration: _previewGeneration,
          requestAggregateId: aggregate?.id,
          currentAggregateId: _activeAggregate?.id,
          requestAggregateIdentity: aggregate,
          currentAggregateIdentity: _activeAggregate,
          requestSourceIdentity: profile,
          currentSourceIdentity: globalState.config.profiles.getProfile(
            profile.id,
          ),
        ) &&
        _editingId == aggregate?.id;
  }

  Widget _selector({
    required Key key,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback? onTap,
    bool missing = false,
  }) {
    final colors = context.colorScheme;
    return FluxoraCard(
      key: key,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SectionIcon(icon, color: missing ? colors.error : colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Tooltip(
                  message: value,
                  excludeFromSemantics: true,
                  child: Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: missing ? colors.error : colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.unfold_more_rounded,
              color: colors.onSurfaceVariant,
              size: 20,
            ),
        ],
      ),
    );
  }

  Widget _selectors(AggregateProfile? aggregate, String currentProfileId) {
    final l = context.l10n;
    final aggregateCard = _selector(
      key: const ValueKey('aggregate-picker'),
      icon: Icons.layers_outlined,
      label: l.aggregateProfiles,
      value: aggregate?.name ?? l.aggregateDefault,
      onTap: globalState.config.aggregates.isEmpty ? null : _pickAggregate,
    );
    if (aggregate == null) return aggregateCard;
    final profile = _profileById(currentProfileId);
    final baseCard = _selector(
      key: const ValueKey('aggregate-base-picker'),
      icon: profile == null
          ? Icons.error_outline_rounded
          : Icons.folder_open_rounded,
      label: l.aggregateBaseProfile,
      value: profile?.label ?? profile?.id ?? l.aggregateSourceMissing,
      missing: profile == null,
      onTap: profiles.isEmpty ? null : () => _pickBase(aggregate),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 600
          ? Column(
              children: [aggregateCard, const SizedBox(height: 8), baseCard],
            )
          : Row(
              children: [
                Expanded(child: aggregateCard),
                const SizedBox(width: 12),
                Expanded(child: baseCard),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentProfileId = _baseProfileId ?? '';
    final activeAggregate = _activeAggregate;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.aggregateManage,
                style: context.textTheme.titleSmall,
              ),
            ),
            IconButton.filledTonal(
              tooltip: context.l10n.aggregateNew,
              onPressed: () => _editAggregateName(),
              icon: const Icon(Icons.add_rounded),
            ),
            if (activeAggregate != null) ...[
              IconButton(
                tooltip: context.l10n.aggregateRename,
                onPressed: () => _editAggregateName(aggregate: activeAggregate),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: context.l10n.aggregateDelete,
                onPressed: _deleteAggregate,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        _selectors(activeAggregate, currentProfileId),
        _sectionTitle(context, context.l10n.aggregateMode),
        _modeCard(
          context,
          mode: AggregateMode.nodePool,
          icon: Icons.hub_outlined,
          title: context.l10n.aggregateNodePool,
          description: context.l10n.aggregateNodePoolDesc,
        ),
        _modeCard(
          context,
          mode: AggregateMode.custom,
          icon: Icons.tune,
          title: context.l10n.aggregateCustom,
          description: context.l10n.aggregateCustomDesc,
        ),
        if (_settings.effectiveAggregateMode == AggregateMode.custom) ...[
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateMergeNodes),
            value: _settings.effectiveMergeNodes,
            onChanged: (value) => _setCustomOption(nodes: value),
          ),
          if (!_settings.effectiveMergeNodes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                context.l10n.aggregateNodesOffHint,
                style: context.textTheme.labelSmall?.toLight,
              ),
            ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateMergeGroups),
            value: _settings.effectiveMergeGroups,
            onChanged: (value) => _setCustomOption(groups: value),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateMergeRules),
            value: _settings.effectiveMergeRules,
            onChanged: (value) => _setCustomOption(rules: value),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateMergeRuleProviders),
            value: _settings.effectiveMergeRuleProviders,
            onChanged: (value) => _setCustomOption(ruleProviders: value),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateApplyNodeOverrides),
            value: _settings.effectiveApplyNodeOverrides,
            onChanged: (value) => _setCustomOption(nodeOverrides: value),
          ),
        ],
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.aggregateOverride),
          subtitle: Text(context.l10n.aggregateOverrideHint),
          value: _settings.effectiveAggregateOverride.enable,
          onChanged: (value) => _setAggregateOverride(enable: value),
        ),
        if (_settings.effectiveAggregateOverride.enable) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(context.l10n.overrideOriginRules),
                selected:
                    _settings.effectiveAggregateOverride.rule.type ==
                    OverrideRuleType.override,
                onSelected: (_) =>
                    _setAggregateOverride(type: OverrideRuleType.override),
              ),
              ChoiceChip(
                label: Text(context.l10n.addedOriginRules),
                selected:
                    _settings.effectiveAggregateOverride.rule.type ==
                    OverrideRuleType.added,
                onSelected: (_) =>
                    _setAggregateOverride(type: OverrideRuleType.added),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _editAggregateOverrideRules,
              icon: const Icon(Icons.edit_note),
              label: Text(
                '${context.l10n.rule} (${_settings.effectiveAggregateOverride.rule.rules.length})',
              ),
            ),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: _sectionTitle(context, context.l10n.aggregateMembers),
            ),
            IconButton(
              tooltip: context.l10n.refresh,
              key: const ValueKey('aggregate-source-sync'),
              onPressed: _loadingStats || _syncingSources ? null : _syncSources,
              icon: _loadingStats || _syncingSources
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        if (activeAggregate != null)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.aggregateHideSources),
            subtitle: Text(context.l10n.aggregateHideSourcesDesc),
            value: activeAggregate.hideSourceProfiles,
            onChanged: _setHideSourceProfiles,
          ),
        for (final id in activeAggregate?.memberIds ?? <String>[])
          if (!profiles.any((p) => p.id == id))
            ListTile(
              leading: Icon(
                Icons.warning_amber_rounded,
                color: context.colorScheme.error,
              ),
              title: Text(context.l10n.aggregateSourceMissing),
              trailing: IconButton(
                tooltip: context.l10n.delete,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () async {
                  _invalidatePreview();
                  await globalState.appController.saveAggregate(
                    activeAggregate!.copyWith(
                      memberIds: activeAggregate.memberIds
                          .where((member) => member != id)
                          .toList(),
                    ),
                  );
                  if (mounted) setState(() {});
                },
              ),
            ),
        if (_hasDuplicateAliases(currentProfileId))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _fixDuplicateAliases(currentProfileId),
              icon: const Icon(Icons.build_outlined),
              label: Text(context.l10n.aggregateFixAliases),
            ),
          ),
      ],
    );
    final footer = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_memberAliases(currentProfileId).isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              context.l10n.aggregateNoMembers,
              style: context.textTheme.bodyMedium?.toLight,
            ),
          ),
        if (!_loadingStats && _stats.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            _scriptCoverageText(currentProfileId),
            style: context.textTheme.labelSmall?.toLight,
          ),
        ],
        _sectionTitle(context, context.l10n.aggregateTitle),
        _card(context, _preview(context, currentProfileId)),
        const SizedBox(height: 10),
        Text(
          context.l10n.aggregatePreviewNote,
          style: context.textTheme.labelSmall?.toLight,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: _buildingPreview ? null : _showEffectivePreview,
            icon: _buildingPreview
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.description_outlined),
            label: Text(context.l10n.aggregatePreviewTitle),
          ),
        ),
        if (globalState.config.profiles.getProfile(activeAggregate?.profileId)
            case final profile?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: () => exportProfileFile(context, profile),
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(context.l10n.export),
            ),
          ),
      ],
    );
    return ReorderableListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      buildDefaultDragHandles: false,
      onReorderItem: _reorderProfiles,
      header: header,
      footer: footer,
      children: [
        for (var index = 0; index < profiles.length; index++)
          _memberTile(
            context,
            profiles[index],
            profiles[index].id == currentProfileId,
            index,
          ),
      ],
    );
  }
}
