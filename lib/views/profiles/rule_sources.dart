import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/config_review.dart';

enum _Source { original, accepted, script }

/// Read-only, app-owned data. Never evaluate the script or expand a provider.
class RuleSources extends ConsumerStatefulWidget {
  const RuleSources({
    super.key,
    required this.profile,
    required this.snippet,
    this.onDraft,
  });
  final Profile profile;
  final ClashConfigSnippet snippet;
  final ValueChanged<String>? onDraft;

  @override
  ConsumerState<RuleSources> createState() => _RuleSourcesState();
}

class _RuleSourcesState extends ConsumerState<RuleSources> {
  final _search = TextEditingController();
  _Source _source = _Source.original;
  bool _providers = false;
  AppliedConfig? _loaded;
  List<String> _accepted = const [];
  Map<int, int>? _counts;
  CancelToken? _request;
  String? _notice;

  @override
  void dispose() {
    _request?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RuleSources oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.id != oldWidget.profile.id ||
        widget.profile.url != oldWidget.profile.url) {
      _source = _Source.original;
      _providers = false;
      _search.clear();
      _cancel();
      _accepted = const [];
      _loaded = null;
    }
  }

  void _cancel() {
    _request?.cancel();
    _request = null;
    _notice = null;
    _counts = null;
  }

  bool _current(AppliedConfig? receipt) {
    if (!mounted ||
        receipt == null ||
        receipt.warnings ||
        !globalState.hasAppController ||
        !globalState.isStart ||
        globalState.lastAppliedConfig != receipt ||
        receipt.id != widget.profile.id ||
        receipt.generation != globalState.appController.delayConfigGeneration) {
      return false;
    }
    final active = ref.read(currentProfileProvider);
    return active?.id == widget.profile.id &&
        active?.url == widget.profile.url &&
        receipt.profileScope ==
            ConfigHistoryStore.instance.scopeFor(widget.profile);
  }

  Future<void> _read(AppliedConfig receipt, {bool hits = false}) async {
    if (!_current(receipt) || _request != null) return;
    final token = CancelToken();
    final l = context.l10n;
    setState(() {
      _request = token;
      _notice = null;
      _counts = null;
    });
    bool valid() => _request == token && _current(receipt);
    try {
      final rules = await readAcceptedRules(
        await appPath.configFilePath,
        receipt,
      );
      if (!valid()) return;
      _accepted = rules;
      _loaded = receipt;
      if (!hits || rules.isEmpty) return;
      final stats = await CoreTrafficRepository().read();
      if (!valid()) return;
      if (!stats.online || stats.ledger?.enabled != true) {
        _notice = '${l.uiEnableTrafficStatistics} · ${l.connectionDisabled}';
        return;
      }
      final data = await DnsQueryService().readRules(token);
      if (!valid()) return;
      _counts = confirmedRuleCounts(data, rules);
      if (_counts!.isEmpty) _notice = l.ruleHitsUnavailable;
    } catch (_) {
      if (_request == token) {
        _notice = hits
            ? l.uiTheLocalControllerIsUnavailableOrItsActive
            : l.uiRuleUnavailable;
        _accepted = const [];
        _loaded = null;
      }
    } finally {
      if (mounted && _request == token) setState(() => _request = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = ref.watch(profilesProvider).getProfile(widget.profile.id);
    if (profile == null || profile.url != widget.profile.url) {
      return Center(child: Text(l.configHistoryIdentityChanged));
    }
    ref.watch(currentProfileIdProvider);
    // Inspect the receipt alongside existing runtime ticks, without a new timer.
    ref.watch(
      runTimeProvider.select(
        (time) => (
          time != null,
          globalState.lastAppliedConfig,
          globalState.appController.delayConfigGeneration,
        ),
      ),
    );
    final receipt = globalState.lastAppliedConfig;
    final current = _current(receipt);
    final raw = _source == _Source.original;
    final valid = !raw && current && receipt == _loaded;
    final query = _search.text.trim().toLowerCase();
    final original = widget.snippet.rule;
    String line(int i) => raw ? original[i].value : _accepted[i];
    final length = raw
        ? original.length
        : valid
        ? _accepted.length
        : 0;
    final indexes = <int>[
      for (var i = 0; i < length; i++)
        if ((_source != _Source.script ||
                receipt!.scriptRuleIndexes.contains(i)) &&
            (!_providers || line(i).trimLeft().startsWith('RULE-SET,')) &&
            (query.isEmpty ||
                line(i).toLowerCase().contains(query) &&
                    redactLogText(line(i)).toLowerCase().contains(query)))
          i,
    ];
    final originalLabel =
        globalState.config.aggregateForProfile(profile.id) != null
        ? l.aggregateBaseProfile
        : profile.url.isEmpty
        ? l.uiSavedRaw
        : l.subscriptionWebsiteFromSubscription;
    String label(_Source source) => switch (source) {
      _Source.original => originalLabel,
      _Source.accepted => l.configAppliedAt,
      _Source.script => l.script,
    };
    void select(_Source source) {
      setState(() {
        _cancel();
        _source = source;
      });
      if (source != _Source.original && current) _read(receipt!);
    }

    return CustomScrollView(
      primary: false,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.configTrail,
                        style: context.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l.uiConfigReview,
                      onPressed: () =>
                          showProfileConfigReview(context, profile),
                      icon: const Icon(Icons.account_tree_outlined),
                    ),
                  ],
                ),
                TextField(
                  key: const ValueKey('rule-source-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l.search,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.uiClearSearch,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final source in _Source.values)
                      ChoiceChip(
                        label: Text(label(source)),
                        selected: _source == source,
                        onSelected: (_) => select(source),
                      ),
                    FilterChip(
                      label: Text(l.ruleProvidersCount),
                      selected: _providers,
                      onSelected: (value) => setState(() => _providers = value),
                    ),
                  ],
                ),
                if (_providers)
                  Text(l.configTrailHint, style: context.textTheme.bodySmall),
                if (!raw && !current)
                  Text(
                    receipt?.warnings == true && receipt?.id == profile.id
                        ? l.ruleProviderWarningsTitle
                        : l.ruleContextChanged,
                  )
                else if (!raw && _request != null)
                  const LinearProgressIndicator()
                else if (!raw && (!valid || _notice != null))
                  Text(_notice ?? l.ruleContextChanged),
                if (!raw && current && _request == null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => _read(receipt!, hits: valid),
                      icon: Icon(
                        valid ? Icons.bar_chart : Icons.refresh_rounded,
                      ),
                      label: Text(valid ? l.ruleStatsRead : l.refresh),
                    ),
                  ),
                if (raw || valid)
                  Text(
                    '${label(_source)}${raw ? '' : ' #${receipt!.generation}'} · ${indexes.length}',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (indexes.isEmpty && (raw || valid) && _request == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(l.noData)),
            ),
          ),
        SliverList.builder(
          itemCount: indexes.length,
          itemBuilder: (context, index) {
            final i = indexes[index];
            final originalLine = line(i);
            final safe = redactLogText(originalLine);
            final hits = _counts?[i];
            return ListTile(
              contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
              title: Text(
                safe,
                textDirection: TextDirection.ltr,
                style: context.textTheme.bodyMedium,
              ),
              subtitle: Text(
                [
                  '#${i + 1}',
                  if (!raw && receipt!.scriptRuleIndexes.contains(i)) l.script,
                  if (_counts != null) '× ${hits ?? l.unknown}',
                ].join(' · '),
              ),
              trailing: widget.onDraft == null || safe != originalLine
                  ? null
                  : IconButton(
                      tooltip: '${l.add} · ${l.configHistorySectionRules}',
                      icon: const Icon(Icons.playlist_add),
                      onPressed: () {
                        if (raw || _current(receipt)) widget.onDraft!(safe);
                      },
                    ),
            );
          },
        ),
      ],
    );
  }
}
