import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/config_review.dart';
import 'package:fluxora/widgets/widgets.dart';

bool canCreateRuleDraft(
  WidgetRef ref,
  Profile? profile,
  AppliedConfig? receipt, {
  DateTime? sourceStartedAt,
}) {
  if (profile == null ||
      receipt == null ||
      !globalState.hasAppController ||
      !globalState.isStart ||
      profile.isUpdating ||
      globalState.lastAppliedConfig != receipt ||
      receipt.id != profile.id ||
      receipt.id != ref.read(currentProfileIdProvider) ||
      receipt.generation != globalState.appController.delayConfigGeneration ||
      receipt.warnings ||
      (sourceStartedAt != null && sourceStartedAt.isBefore(receipt.at))) {
    return false;
  }
  final config = globalState.config;
  return !((profile.useScriptOverride &&
          config.scriptProps.currentScript != null) ||
      config.effectiveAggregateOverride.enable ||
      (!profile.overrideData.enable &&
          (profile.overrideData.rule.addedRules.isNotEmpty ||
              profile.overrideData.rule.overrideRules.isNotEmpty)));
}

Future<bool> showRuleDraftFromCurrentProfile(
  BuildContext context,
  WidgetRef ref, {
  required AppliedConfig receipt,
  required List<String> targets,
  String? processPath,
  String? title,
  DateTime? sourceStartedAt,
}) async {
  if (!context.mounted) return false;
  final profile = ref.read(currentProfileProvider);
  if (!canCreateRuleDraft(
    ref,
    profile,
    receipt,
    sourceStartedAt: sourceStartedAt,
  )) {
    return false;
  }
  final existing = await readAcceptedRules(
    await appPath.configFilePath,
    receipt,
  );
  if (!context.mounted ||
      ref.read(currentProfileProvider) != profile ||
      !canCreateRuleDraft(
        ref,
        profile,
        receipt,
        sourceStartedAt: sourceStartedAt,
      )) {
    return false;
  }
  final groups = ref
      .read(groupsProvider)
      .where(
        (group) =>
            group.hidden != true &&
            group.name != 'GLOBAL' &&
            group.name != 'DIRECT' &&
            group.name != 'REJECT' &&
            validRuleGroup(group.name),
      )
      .map((group) => group.name)
      .toSet()
      .toList();
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => RuleDraftDialog(
          profile: profile!,
          receipt: receipt,
          targets: targets,
          groups: [...groups, 'DIRECT', 'REJECT'],
          existing: existing,
          save: globalState.appController.saveConnectionRule,
          processPath: processPath,
          title: title,
        ),
      ) ==
      true;
}

class ConnectionRuleActions extends ConsumerStatefulWidget {
  const ConnectionRuleActions({super.key, required this.info});
  final TrackerInfo info;
  @override
  ConsumerState<ConnectionRuleActions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<ConnectionRuleActions> {
  CancelToken? _token;
  String? _notice;
  AppliedConfig? _for;
  @override
  void dispose() {
    _token?.cancel();
    super.dispose();
  }

  bool current(AppliedConfig receipt) =>
      mounted &&
      globalState.hasAppController &&
      globalState.isStart &&
      globalState.lastAppliedConfig == receipt &&
      receipt.generation == globalState.appController.delayConfigGeneration &&
      receipt.id == ref.read(currentProfileIdProvider);

  void _configTrail(Profile profile, AppliedConfig receipt) {
    if (!context.mounted) return;
    if (ref.read(currentProfileProvider) != profile ||
        !current(receipt) ||
        receipt.warnings ||
        !widget.info.hasKnownStart ||
        widget.info.start.isBefore(receipt.at)) {
      context.showNotifier(context.l10n.ruleContextChanged);
      return;
    }
    showProfileConfigReview(context, profile);
  }

  Future<void> _hits(AppliedConfig receipt) async {
    if (_token != null || !current(receipt)) return;
    final token = CancelToken();
    setState(() {
      _token = token;
      _notice = null;
    });
    final l = context.l10n;
    var message = l.ruleHitsUnavailable;
    try {
      final stats = await CoreTrafficRepository().read();
      if (!current(receipt)) return;
      if (!stats.online || stats.ledger?.enabled != true) {
        message = l.connectionDisabled;
      } else {
        final rules = await readAcceptedRules(
          await appPath.configFilePath,
          receipt,
        );
        if (!current(receipt) || rules.isEmpty) return;
        final json = await DnsQueryService().readRules(token);
        final hits = confirmedRuleHits(
          json,
          rules,
          widget.info.rule,
          widget.info.rulePayload,
          widget.info.chains.last,
        );
        if (hits != null) {
          message = '#${receipt.generation} · ${widget.info.rule} × $hits';
        }
      }
    } catch (_) {
      message = l.uiTheLocalControllerIsUnavailableOrItsActive;
    } finally {
      if (mounted) {
        setState(() {
          _token = null;
          _for = receipt;
          _notice = message;
        });
      }
    }
  }

  Future<void> _draft(
    AppliedConfig receipt,
    List<String> matchTargets, {
    String? processPath,
  }) async {
    final l = context.l10n;
    try {
      await showRuleDraftFromCurrentProfile(
        context,
        ref,
        receipt: receipt,
        targets: matchTargets,
        processPath: processPath,
        sourceStartedAt: widget.info.start,
      );
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) context.showNotifier(l.ruleContextChanged);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(currentProfileProvider);
    if (p == null || !globalState.hasAppController) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final receipt = globalState.lastAppliedConfig;
    final groups = ref
        .watch(groupsProvider)
        .where(
          (g) =>
              g.hidden != true &&
              g.name != 'GLOBAL' &&
              g.name != 'DIRECT' &&
              g.name != 'REJECT' &&
              validRuleGroup(g.name),
        )
        .map((g) => g.name)
        .toSet()
        .toList();
    final ruleTargets = [...groups, 'DIRECT', 'REJECT'];
    final meta = widget.info.metadata;
    final matchTargets = {
      if (exactRule(meta.host, 'group') != null) meta.host,
      if (InternetAddress.tryParse(meta.destinationIP) != null &&
          !meta.destinationIP.contains('%'))
        meta.destinationIP,
    }.toList();
    final processPath = exactProcessPathRule(meta.processPath, 'group') == null
        ? null
        : meta.processPath;
    final valid = receipt != null && current(receipt) && !receipt.warnings;
    final sameGeneration = valid && !widget.info.start.isBefore(receipt.at);
    final config = globalState.config;
    final owned =
        (p.useScriptOverride && config.scriptProps.currentScript != null) ||
        config.effectiveAggregateOverride.enable ||
        (!p.overrideData.enable &&
            (p.overrideData.rule.addedRules.isNotEmpty ||
                p.overrideData.rule.overrideRules.isNotEmpty));
    final undo = globalState.appController.pendingRuleUndo;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              if (sameGeneration)
                TextButton.icon(
                  icon: const Icon(Icons.account_tree_outlined),
                  label: Text(l.configTrail),
                  onPressed: () => _configTrail(p, receipt),
                ),
              if (sameGeneration &&
                  ruleTargets.isNotEmpty &&
                  (matchTargets.isNotEmpty || processPath != null) &&
                  !owned)
                TextButton.icon(
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l.ruleFromConnection),
                  onPressed: () =>
                      _draft(receipt, matchTargets, processPath: processPath),
                ),
              if (valid &&
                  undo != null &&
                  undo.receipt == receipt &&
                  undo.after == p.overrideData)
                TextButton.icon(
                  icon: const Icon(Icons.undo),
                  label: Text(l.undo),
                  onPressed: () async {
                    try {
                      await globalState.appController.saveConnectionRule(
                        undo.edit(p),
                      );
                      if (mounted) setState(() {});
                    } catch (_) {
                      if (context.mounted) {
                        context.showNotifier(l.ruleContextChanged);
                      }
                    }
                  },
                ),
              if (sameGeneration &&
                  widget.info.chains.isNotEmpty &&
                  widget.info.rulePayload.isNotEmpty)
                TextButton.icon(
                  icon: const Icon(Icons.bar_chart),
                  label: Text(l.ruleStatsRead),
                  onPressed: _token == null ? () => _hits(receipt) : null,
                ),
            ],
          ),
          if (!sameGeneration)
            Text(l.ruleNoReceipt, style: context.textTheme.bodySmall),
          if (valid &&
              undo != null &&
              undo.receipt == receipt &&
              undo.observed(widget.info))
            Text(l.ruleObservedExact, style: context.textTheme.bodyMedium),
          if (owned && (matchTargets.isNotEmpty || processPath != null))
            Text(l.ruleScriptOwner, style: context.textTheme.bodySmall),
          if (valid && _notice != null && _for == receipt) Text(_notice!),
        ],
      ),
    );
  }
}

class RuleDraftDialog extends StatefulWidget {
  const RuleDraftDialog({
    super.key,
    required this.profile,
    required this.receipt,
    required this.targets,
    required this.groups,
    required this.existing,
    required this.save,
    this.processPath,
    this.title,
  });
  final Profile profile;
  final AppliedConfig receipt;
  final List<String> targets, groups, existing;
  final Future<bool> Function(ConnectionRuleEdit) save;
  final String? processPath;
  final String? title;
  @override
  State<RuleDraftDialog> createState() => _DraftState();
}

class _DraftState extends State<RuleDraftDialog> {
  late final input = TextEditingController(
    text: widget.targets.isNotEmpty
        ? widget.targets.first
        : (widget.processPath ?? ''),
  );
  String? group;
  bool first = true, busy = false, _processPathSelected = false;
  String? error;
  @override
  void initState() {
    super.initState();
    _processPathSelected = widget.targets.isEmpty && widget.processPath != null;
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> apply(String value) async {
    final l = context.l10n;
    final rule = Rule.value(value);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final ok = await widget.save(
        ConnectionRuleEdit(
          receipt: widget.receipt,
          profile: widget.profile,
          rule: rule,
          target: group!,
          next: withExactRule(widget.profile.overrideData, rule, first),
        ),
      );
      if (!ok) throw const FormatException();
      if (mounted) {
        Navigator.pop(context, true);
        globalState.showNotifier(
          _processPathSelected ? l.uiProcessRuleScope : l.ruleExactHint,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = l.ruleContextChanged;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final selectedTarget =
        group ?? (widget.groups.isEmpty ? '' : widget.groups.first);
    final value = widget.groups.isEmpty
        ? null
        : _processPathSelected
        ? exactProcessPathRule(input.text, selectedTarget)
        : exactRule(input.text.trim(), selectedTarget);
    final invalid =
        value == null ||
        (group != null &&
            ruleConflict(
              value,
              widget.existing,
              first ? 0 : widget.profile.overrideData.runningRule.length,
            ));
    return PopScope(
      canPop: !busy,
      child: GlassAlertDialog(
        title: Text(widget.title ?? l.ruleFromConnection),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.targets.length > 1 || widget.processPath != null)
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final t in widget.targets)
                        ChoiceChip(
                          label: Text(
                            t,
                            textDirection: TextDirection.ltr,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: input.text == t,
                          onSelected: busy
                              ? null
                              : (_) => setState(() {
                                  input.text = t;
                                  _processPathSelected = false;
                                }),
                        ),
                      if (widget.processPath != null)
                        ChoiceChip(
                          label: Text(l.uiProcessPath),
                          selected: _processPathSelected,
                          onSelected: busy
                              ? null
                              : (_) => setState(() {
                                  input.text = widget.processPath!;
                                  _processPathSelected = true;
                                }),
                        ),
                    ],
                  ),
                TextField(
                  controller: input,
                  enabled: !busy,
                  maxLines: 2,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l.rule),
                  onChanged: (_) => setState(() {}),
                ),
                DropdownButton<String>(
                  isExpanded: true,
                  hint: Text(l.aggregatePreviewGroups),
                  value: group,
                  items: [
                    for (final g in widget.groups)
                      DropdownMenuItem(
                        value: g,
                        child: Text(
                          switch (g) {
                            'DIRECT' => l.direct,
                            'REJECT' => l.uiRejectTarget,
                            _ => g,
                          },
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: busy ? null : (v) => setState(() => group = v),
                ),
                if (widget.profile.overrideData.runningRule.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final v in [true, false])
                        ChoiceChip(
                          label: Text(v ? l.ruleFirst : l.ruleLast),
                          selected: first == v,
                          onSelected: busy
                              ? null
                              : (_) => setState(() => first = v),
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                if (group != null && value != null)
                  SelectableText(value, textDirection: TextDirection.ltr),
                Text(
                  error ??
                      (invalid
                          ? l.ruleConflict
                          : _processPathSelected
                          ? l.uiProcessRuleScope
                          : l.ruleExactHint),
                  style: TextStyle(
                    color: invalid || error != null
                        ? context.colorScheme.error
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: busy || invalid || group == null
                ? null
                : () => apply(value),
            child: Text(l.saveAndApply),
          ),
        ],
      ),
    );
  }
}
