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
    Profile p,
    AppliedConfig receipt,
    List<String> targets,
    List<String> groups,
  ) async {
    final l = context.l10n;
    try {
      final rules = await readAcceptedRules(
        await appPath.configFilePath,
        receipt,
      );
      if (!mounted) return;
      if (!current(receipt) || ref.read(currentProfileProvider) != p) {
        throw const FormatException();
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => RuleDraftDialog(
          profile: p,
          receipt: receipt,
          targets: targets,
          groups: groups,
          existing: rules,
          save: globalState.appController.saveConnectionRule,
        ),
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
              g.hidden != true && g.name != 'GLOBAL' && validRuleGroup(g.name),
        )
        .map((g) => g.name)
        .toSet()
        .toList();
    final meta = widget.info.metadata;
    final targets = {
      if (exactRule(meta.host, 'group') != null) meta.host,
      if (InternetAddress.tryParse(meta.destinationIP) != null &&
          !meta.destinationIP.contains('%'))
        meta.destinationIP,
    }.toList();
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
                  onPressed: () => showProfileConfigReview(context, p),
                ),
              if (sameGeneration &&
                  groups.isNotEmpty &&
                  targets.isNotEmpty &&
                  !owned)
                TextButton.icon(
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l.ruleFromConnection),
                  onPressed: () => _draft(p, receipt, targets, groups),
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
          if (owned && targets.isNotEmpty)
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
  });
  final Profile profile;
  final AppliedConfig receipt;
  final List<String> targets, groups, existing;
  final Future<bool> Function(ConnectionRuleEdit) save;
  @override
  State<RuleDraftDialog> createState() => _DraftState();
}

class _DraftState extends State<RuleDraftDialog> {
  late final input = TextEditingController(text: widget.targets.first);
  String? group;
  bool first = true, busy = false;
  String? error;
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
        Navigator.pop(context);
        globalState.showNotifier(l.ruleExactHint);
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
    final value = exactRule(input.text.trim(), group ?? widget.groups.first);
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
        title: Text(l.ruleFromConnection),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.targets.length > 1)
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
                              : (_) => setState(() => input.text = t),
                        ),
                    ],
                  ),
                TextField(
                  controller: input,
                  enabled: !busy,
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
                          g,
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
                  error ?? (invalid ? l.ruleConflict : l.ruleExactHint),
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
