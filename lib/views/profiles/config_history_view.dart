import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/rule_checks.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConfigHistoryView extends ConsumerStatefulWidget {
  const ConfigHistoryView({super.key, required this.profileId, this.store});

  final String profileId;
  final ConfigHistoryStore? store;

  @override
  ConsumerState<ConfigHistoryView> createState() => _ConfigHistoryViewState();
}

class _ConfigHistoryViewState extends ConsumerState<ConfigHistoryView> {
  ConfigHistoryStore get _store => widget.store ?? ConfigHistoryStore.instance;

  Future<List<ConfigHistorySnapshot>>? _history;
  bool _busy = false;
  bool _comparisonMode = false;
  final Set<String> _comparisonSelection = {};

  String? _scope;

  bool _isCurrent(Profile profile) =>
      ref.read(profilesProvider).getProfile(widget.profileId)?.url ==
      profile.url;

  Future<void> _reload() async {
    if (!mounted) return;
    _comparisonSelection.clear();
    final profile = ref.read(profilesProvider).getProfile(widget.profileId);
    if (profile == null) return;
    setState(() => _history = _store.list(profile));
    await _history;
  }

  Future<void> _createCheckpoint(Profile profile) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final config = globalState.config;
      if (!_isCurrent(profile) ||
          config.profiles.getProfile(profile.id)?.url != profile.url) {
        context.showNotifier(context.l10n.configHistoryIdentityChanged);
        return;
      }
      final active = ref.read(currentProfileIdProvider) == profile.id;
      await _store.createCheckpoint(
        config,
        profile.id,
        includeRules: true,
        includeDns: active,
      );
      await _reload();
      if (mounted) context.showNotifier(context.l10n.configHistoryCreated);
    } catch (_) {
      if (mounted) context.showNotifier(context.l10n.configHistoryLoadFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear(Profile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.configHistoryClear),
        content: Text(context.l10n.configHistoryClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.clear),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (!_isCurrent(profile)) {
        context.showNotifier(context.l10n.configHistoryIdentityChanged);
        return;
      }
      await _store.clear(profile);
      await _reload();
    } catch (_) {
      if (mounted) context.showNotifier(context.l10n.configHistoryLoadFailed);
    }
  }

  String _operationLabel(
    BuildContext context,
    ConfigHistorySnapshot snapshot,
  ) => switch (snapshot.operation) {
    ConfigHistoryOperation.manual => context.l10n.configHistoryOperationManual,
    ConfigHistoryOperation.beforeChange =>
      context.l10n.configHistoryOperationBeforeChange,
    ConfigHistoryOperation.restore =>
      context.l10n.configHistoryOperationRestore,
  };

  String _sourceLabel(BuildContext context, ConfigHistorySnapshot snapshot) =>
      switch (snapshot.source) {
        'manual-checkpoint' => context.l10n.configHistorySourceManual,
        'automatic-config-save' => context.l10n.configHistorySourceAutomatic,
        _ => context.l10n.configHistorySourceRestore,
      };

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profilesProvider).getProfile(widget.profileId);
    if (profile == null) {
      return CommonScaffold(
        title: context.l10n.configHistoryTitle,
        body: Center(child: Text(context.l10n.configHistoryIdentityChanged)),
      );
    }
    final scope = _store.scopeFor(profile);
    if (_scope != scope) {
      _scope = scope;
      _comparisonMode = false;
      _comparisonSelection.clear();
      _history = _store.list(profile);
    }
    final history = _history;
    return CommonScaffold(
      title: context.l10n.configHistoryTitle,
      actions: [
        IconButton(
          tooltip: context.l10n.configHistoryCompareVersions,
          onPressed: _busy
              ? null
              : () => setState(() {
                  _comparisonMode = !_comparisonMode;
                  _comparisonSelection.clear();
                }),
          icon: Icon(
            _comparisonMode
                ? Icons.close_rounded
                : Icons.compare_arrows_rounded,
          ),
        ),
        IconButton(
          tooltip: context.l10n.configHistoryCreate,
          onPressed: _busy ? null : () => _createCheckpoint(profile),
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
        IconButton(
          tooltip: context.l10n.configHistoryClear,
          onPressed: _busy ? null : () => _clear(profile),
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                CommonCard(
                  type: CommonCardType.filled,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          redactConfigText(
                            profile.label ?? context.l10n.profile,
                          ),
                          style: context.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.configHistoryDescription,
                          style: context.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: _busy
                              ? null
                              : () => _createCheckpoint(profile),
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: Text(context.l10n.configHistoryCreate),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<ConfigHistorySnapshot>>(
                  key: ValueKey(scope),
                  future: history,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return CommonCard(
                        child: ListTile(
                          leading: const Icon(Icons.error_outline),
                          title: Text(context.l10n.configHistoryLoadFailed),
                          trailing: IconButton(
                            tooltip: context.l10n.retry,
                            onPressed: () =>
                                setState(() => _history = _store.list(profile)),
                            icon: const Icon(Icons.refresh),
                          ),
                        ),
                      );
                    }
                    if (snapshot.connectionState != ConnectionState.done ||
                        !snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final entries = snapshot.data!;
                    if (entries.isEmpty) {
                      return CommonCard(
                        child: ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(context.l10n.configHistoryEmpty),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        if (_comparisonMode)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: CommonCard(
                              type: CommonCardType.filled,
                              child: ListTile(
                                leading: const Icon(Icons.compare_arrows),
                                title: Text(
                                  context.l10n.configHistorySelectTwoVersions,
                                ),
                                subtitle: _comparisonSelection.length == 2
                                    ? FilledButton.tonalIcon(
                                        onPressed: () {
                                          final selected = entries
                                              .where(
                                                (item) => _comparisonSelection
                                                    .contains(item.id),
                                              )
                                              .toList();
                                          if (selected.length != 2) return;
                                          BaseNavigator.push<void>(
                                            context,
                                            ConfigHistoryCompareView(
                                              profileId: profile.id,
                                              store: _store,
                                              first: selected[0],
                                              second: selected[1],
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.compare_arrows_rounded,
                                        ),
                                        label: Text(
                                          context
                                              .l10n
                                              .configHistoryCompareVersions,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        for (final entry in entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: CommonCard(
                              type: CommonCardType.filled,
                              onPressed: () async {
                                if (_comparisonMode) {
                                  setState(() {
                                    if (!_comparisonSelection.remove(
                                          entry.id,
                                        ) &&
                                        _comparisonSelection.length < 2) {
                                      _comparisonSelection.add(entry.id);
                                    }
                                  });
                                  return;
                                }
                                final changed = await BaseNavigator.push<bool>(
                                  context,
                                  ConfigHistoryDetailView(
                                    profileId: profile.id,
                                    snapshot: entry,
                                    store: _store,
                                  ),
                                );
                                if (!mounted || !context.mounted) return;
                                if (changed == true) {
                                  Navigator.of(context).pop(true);
                                } else if (changed == false) {
                                  await _reload();
                                }
                              },
                              child: ListTile(
                                leading: _comparisonMode
                                    ? Checkbox(
                                        value: _comparisonSelection.contains(
                                          entry.id,
                                        ),
                                        onChanged: (_) {
                                          setState(() {
                                            if (!_comparisonSelection.remove(
                                                  entry.id,
                                                ) &&
                                                _comparisonSelection.length <
                                                    2) {
                                              _comparisonSelection.add(
                                                entry.id,
                                              );
                                            }
                                          });
                                        },
                                      )
                                    : const Icon(Icons.history_rounded),
                                title: Text(_operationLabel(context, entry)),
                                subtitle: Text(
                                  '${_timestamp(context, entry.createdAt)}\n'
                                  '${context.l10n.configHistorySource}: '
                                  '${_sourceLabel(context, entry)} · '
                                  '${[if (entry.overrideData != null) context.l10n.configHistorySectionRules, if (entry.dns != null) context.l10n.configHistorySectionDns].join(' · ')}',
                                ),
                                isThreeLine: true,
                                trailing: const Icon(Icons.chevron_right),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _timestamp(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final material = MaterialLocalizations.of(context);
  return '${material.formatMediumDate(local)} · '
      '${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}

// Compare all saved fields before limiting the visible changed lines. Rule
// identifiers are editor bookkeeping, not a change to the matching order.
List<String> _rules(BuildContext context, OverrideData? data) {
  if (data == null) return const [];
  final l = context.l10n;
  if (!ConfigHistoryStore.safeSection({'overrideData': data})) {
    return [l.uiSecretChangedValuesAreHidden];
  }
  final replace = data.rule.type == OverrideRuleType.override;
  return [
    '${l.enableOverride} · ${data.enable ? l.connectionEnabled : l.connectionDisabled}',
    replace ? l.overrideOriginRules : l.addedOriginRules,
    for (final item in data.rule.rules) item.value,
    if ((replace ? data.rule.addedRules : data.rule.overrideRules)
        .isNotEmpty) ...[
      '${replace ? l.addedOriginRules : l.overrideOriginRules} · ${l.connectionDisabled}',
      for (final item
          in replace ? data.rule.addedRules : data.rule.overrideRules)
        item.value,
    ],
  ];
}

List<String> _dns(BuildContext context, Dns? dns, bool? enabled) {
  if (dns == null) return const [];
  if (!ConfigHistoryStore.safeSection({'dns': dns})) {
    return [context.l10n.uiSecretChangedValuesAreHidden];
  }
  return [
    '${context.l10n.overrideDns} · ${enabled == true ? context.l10n.connectionEnabled : context.l10n.connectionDisabled}',
    for (final entry in dns.toJson().entries)
      '${entry.key}: ${jsonEncode(entry.value)}',
  ];
}

Widget _comparison(
  BuildContext context, {
  required String title,
  required List<String> saved,
  required List<String> current,
  String? savedLabel,
  String? currentLabel,
}) {
  final changed = [
    for (var i = 0; i < saved.length || i < current.length; i++)
      if (i >= saved.length || i >= current.length || saved[i] != current[i]) i,
  ];
  if (changed.isEmpty) {
    return CommonCard(
      type: CommonCardType.filled,
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline),
        title: Text(title),
        subtitle: Text(context.l10n.configHistoryNoDifference),
      ),
    );
  }
  Widget panel(String label, List<String> values) {
    final lines = [
      for (final index in changed.take(100))
        '${index + 1}  ${index < values.length ? values[index] : "—"}',
      if (changed.length > 100) '… (+${changed.length - 100})',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 260),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            primary: false,
            child: SelectableText(
              lines.join('\n').characters.take(12000).toString(),
              style: context.textTheme.bodySmall?.toJetBrainsMono,
            ),
          ),
        ),
      ],
    );
  }

  final left = panel(
    savedLabel ?? context.l10n.configHistorySavedVersion,
    saved,
  );
  final right = panel(
    currentLabel ?? context.l10n.configHistoryCurrentVersion,
    current,
  );
  return CommonCard(
    type: CommonCardType.filled,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (MediaQuery.sizeOf(context).width >= 900)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 12),
                Expanded(child: right),
              ],
            )
          else ...[
            left,
            const SizedBox(height: 8),
            right,
          ],
        ],
      ),
    ),
  );
}

class ConfigHistoryCompareView extends ConsumerWidget {
  const ConfigHistoryCompareView({
    super.key,
    required this.first,
    required this.second,
    required this.profileId,
    required this.store,
  });

  final ConfigHistorySnapshot first;
  final ConfigHistorySnapshot second;
  final String? profileId;
  final ConfigHistoryStore store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profilesProvider).getProfile(profileId);
    if (first.scope != second.scope ||
        (profileId != null &&
            (profile == null || store.scopeFor(profile) != first.scope))) {
      return CommonScaffold(
        title: context.l10n.configHistoryTitle,
        body: Center(child: Text(context.l10n.configHistoryIdentityChanged)),
      );
    }
    final left = '① ${_timestamp(context, first.createdAt)}';
    final right = '② ${_timestamp(context, second.createdAt)}';
    return CommonScaffold(
      title: context.l10n.configHistoryCompareVersions,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (first.overrideData != null || second.overrideData != null)
                _comparison(
                  context,
                  title: context.l10n.configHistorySectionRules,
                  savedLabel: left,
                  currentLabel: right,
                  saved: _rules(context, first.overrideData),
                  current: _rules(context, second.overrideData),
                ),
              const SizedBox(height: 8),
              if (first.dns != null || second.dns != null)
                _comparison(
                  context,
                  title: context.l10n.configHistorySectionDns,
                  savedLabel: left,
                  currentLabel: right,
                  saved: _dns(context, first.dns, first.overrideDns),
                  current: _dns(context, second.dns, second.overrideDns),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConfigHistoryDetailView extends ConsumerStatefulWidget {
  const ConfigHistoryDetailView({
    super.key,
    required this.profileId,
    required this.snapshot,
    required this.store,
  });

  final String profileId;
  final ConfigHistorySnapshot snapshot;
  final ConfigHistoryStore store;

  @override
  ConsumerState<ConfigHistoryDetailView> createState() =>
      _ConfigHistoryDetailViewState();
}

class _ConfigHistoryDetailViewState
    extends ConsumerState<ConfigHistoryDetailView> {
  bool? _restoreRules;
  bool? _restoreDns;
  bool _busy = false;

  Future<bool> _confirmRestore({
    required bool restoreRules,
    required bool restoreDns,
    required BuildContext context,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(context.l10n.configHistoryPreviewTitle),
            content: Text(
              '${context.l10n.configHistoryPreviewImpact}\n\n'
              '${[if (restoreRules) context.l10n.configHistorySectionRules, if (restoreDns) context.l10n.configHistorySectionDns].join(' · ')}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(context.l10n.configHistoryRestoreSelected),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _restore(
    Profile profile,
    Dns currentDns,
    bool currentOverrideDns,
  ) async {
    final snapshot = widget.snapshot;
    final currentProfileId = ref.read(currentProfileIdProvider);
    final identityChangedMessage = context.l10n.configHistoryIdentityChanged;
    final restoreRules = _restoreRules == true;
    final restoreDns = _restoreDns == true;
    if (!restoreRules && !restoreDns) {
      context.showNotifier(context.l10n.configHistoryChooseSection);
      return;
    }
    if (snapshot.scope != widget.store.scopeFor(profile)) {
      context.showNotifier(context.l10n.configHistoryIdentityChanged);
      return;
    }
    if (restoreRules &&
        ref.read(scriptStateProvider).currentScript != null &&
        profile.useScriptOverride) {
      context.showNotifier(context.l10n.configHistoryScriptRulesBlocked);
      return;
    }
    if (restoreDns && currentProfileId != profile.id) {
      context.showNotifier(context.l10n.configHistoryDnsRequiresActive);
      return;
    }
    if (!await _confirmRestore(
      restoreRules: restoreRules,
      restoreDns: restoreDns,
      context: context,
    )) {
      return;
    }
    if (!mounted) return;
    final latestProfile = ref.read(profilesProvider).getProfile(profile.id);
    if (latestProfile == null ||
        ref.read(currentProfileIdProvider) != currentProfileId ||
        latestProfile.useScriptOverride != profile.useScriptOverride ||
        (restoreRules &&
            latestProfile.useScriptOverride &&
            ref.read(scriptStateProvider).currentScript != null) ||
        latestProfile.url != profile.url ||
        latestProfile.overrideData != profile.overrideData ||
        widget.snapshot.scope != widget.store.scopeFor(profile)) {
      context.showNotifier(context.l10n.configHistoryIdentityChanged);
      return;
    }
    setState(() => _busy = true);
    try {
      final stillExists = (await widget.store.list(profile)).any(
        (item) =>
            item.id == snapshot.id &&
            item.overrideData == snapshot.overrideData &&
            item.dns == snapshot.dns &&
            item.overrideDns == snapshot.overrideDns,
      );
      if (!mounted) return;
      if (!stillExists) {
        throw StateError(identityChangedMessage);
      }
      await globalState.appController.restoreConfigHistory(
        ConfigHistoryRestorePlan(
          profile: profile,
          snapshotScope: snapshot.scope,
          restoreRules: restoreRules,
          nextOverrideData: restoreRules ? snapshot.overrideData : null,
          restoreDns: restoreDns,
          expectedDns: currentDns,
          nextDns: snapshot.dns ?? currentDns,
          expectedOverrideDns: currentOverrideDns,
          nextOverrideDns: snapshot.overrideDns ?? currentOverrideDns,
        ),
      );
      if (mounted) {
        context.showNotifier(context.l10n.configHistoryRestoreSuccess);
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        final l = context.l10n;
        final safe = {
          identityChangedMessage,
          l.ruleContextChanged,
          l.dnsConfigChanged,
          l.dnsConfigRollbackFailed,
          l.uiSettingsCouldNotBeSavedPleaseRetry,
        };
        context.showNotifier(
          error is StateError && safe.contains(error.message)
              ? error.message
              : l.uiErrorRestoreFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Profile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.configHistoryDelete),
        content: Text(context.l10n.configHistoryDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (ref.read(profilesProvider).getProfile(profile.id)?.url !=
          profile.url) {
        context.showNotifier(context.l10n.configHistoryIdentityChanged);
        return;
      }
      await widget.store.delete(profile, widget.snapshot.id);
      if (mounted) Navigator.of(context).pop(false);
    } catch (_) {
      if (mounted) context.showNotifier(context.l10n.configHistoryLoadFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profilesProvider).getProfile(widget.profileId);
    if (profile == null ||
        widget.snapshot.scope != widget.store.scopeFor(profile)) {
      return CommonScaffold(
        title: context.l10n.configHistoryTitle,
        body: Center(child: Text(context.l10n.configHistoryIdentityChanged)),
      );
    }
    final currentDns = ref.watch(patchClashConfigProvider).dns;
    final currentOverrideDns = ref.watch(overrideDnsProvider);
    final isActive = ref.watch(currentProfileIdProvider) == profile.id;
    final rulesAvailable = widget.snapshot.overrideData != null;
    final dnsAvailable =
        widget.snapshot.dns != null && widget.snapshot.overrideDns != null;
    final scriptControlsRules =
        ref.watch(scriptStateProvider).currentScript != null &&
        profile.useScriptOverride;
    final rulesChanged =
        rulesAvailable && widget.snapshot.overrideData != profile.overrideData;
    final dnsChanged =
        dnsAvailable &&
        (widget.snapshot.dns != currentDns ||
            widget.snapshot.overrideDns != currentOverrideDns);
    if (!rulesChanged || scriptControlsRules) _restoreRules = false;
    if (!dnsChanged || !isActive) _restoreDns = false;
    _restoreRules ??= true;
    _restoreDns ??= true;
    final ruleData = widget.snapshot.overrideData;
    final conflicts =
        ruleData != null &&
        checkLocalRules(
          ruleData.rule.rules.map((rule) => rule.value),
          groupNames: isActive
              ? ref.watch(groupsProvider).map((group) => group.name).toSet()
              : const {},
        ).any((check) => check.isIssue);
    return CommonScaffold(
      title: context.l10n.configHistoryTitle,
      actions: [
        IconButton(
          tooltip: context.l10n.configHistoryDelete,
          onPressed: _busy ? null : () => _delete(profile),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                CommonCard(
                  type: CommonCardType.filled,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(switch (widget.snapshot.operation) {
                          ConfigHistoryOperation.manual =>
                            context.l10n.configHistoryOperationManual,
                          ConfigHistoryOperation.beforeChange =>
                            context.l10n.configHistoryOperationBeforeChange,
                          ConfigHistoryOperation.restore =>
                            context.l10n.configHistoryOperationRestore,
                        }, style: context.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(_timestamp(context, widget.snapshot.createdAt)),
                        Text(
                          '${context.l10n.configHistorySource}: '
                          '${switch (widget.snapshot.source) {
                            'manual-checkpoint' => context.l10n.configHistorySourceManual,
                            'automatic-config-save' => context.l10n.configHistorySourceAutomatic,
                            _ => context.l10n.configHistorySourceRestore,
                          }}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (rulesAvailable)
                  _comparison(
                    context,
                    title: context.l10n.configHistorySectionRules,
                    saved: _rules(context, widget.snapshot.overrideData),
                    current: _rules(context, profile.overrideData),
                  ),
                if (rulesAvailable) const SizedBox(height: 8),
                if (dnsAvailable)
                  _comparison(
                    context,
                    title: context.l10n.configHistorySectionDns,
                    saved: _dns(
                      context,
                      widget.snapshot.dns,
                      widget.snapshot.overrideDns,
                    ),
                    current: _dns(context, currentDns, currentOverrideDns),
                  ),
                if (conflicts) ...[
                  const SizedBox(height: 8),
                  CommonCard(
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber_rounded),
                      title: Text(context.l10n.configHistoryConflictWarning),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                if (rulesAvailable)
                  CommonCard(
                    type: CommonCardType.filled,
                    child: CheckboxListTile(
                      value: _restoreRules == true,
                      onChanged: rulesChanged && !scriptControlsRules && !_busy
                          ? (value) =>
                                setState(() => _restoreRules = value ?? false)
                          : null,
                      title: Text(context.l10n.configHistorySectionRules),
                      subtitle: scriptControlsRules
                          ? Text(context.l10n.configHistoryScriptRulesBlocked)
                          : null,
                    ),
                  ),
                if (dnsAvailable) ...[
                  const SizedBox(height: 8),
                  CommonCard(
                    type: CommonCardType.filled,
                    child: CheckboxListTile(
                      value: _restoreDns == true,
                      onChanged: dnsChanged && isActive && !_busy
                          ? (value) =>
                                setState(() => _restoreDns = value ?? false)
                          : null,
                      title: Text(context.l10n.configHistorySectionDns),
                      subtitle: !isActive
                          ? Text(context.l10n.configHistoryDnsRequiresActive)
                          : null,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(context.l10n.configHistoryPreviewImpact),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed:
                      _busy || (_restoreRules != true && _restoreDns != true)
                      ? null
                      : () => _restore(profile, currentDns, currentOverrideDns),
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.restore_rounded),
                  label: Text(context.l10n.configHistoryRestoreSelected),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
