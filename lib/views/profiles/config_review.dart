import 'dart:convert';
import 'package:intl/intl.dart' show DateFormat;
import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/views/profiles/override_profile.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/config_issue_localizations.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';

String configReviewTitle(BuildContext context) => context.l10n.uiConfigReview;

class ConfigReviewData {
  const ConfigReviewData({
    required this.current,
    required this.candidate,
    required this.diff,
    required this.isDraft,
    this.sourceIsAggregate = false,
    this.profile,
    this.receipt,
    this.scriptPending = false,
    this.dnsPending = false,
  });

  final Profile? profile;
  final AppliedConfig? receipt;
  final bool scriptPending;
  final bool dnsPending;
  final ConfigPreflightResult current;
  final ConfigPreflightResult candidate;
  final ConfigDiffResult? diff;
  final bool isDraft;
  final bool sourceIsAggregate;
}

/// Opens a read-only review. The editor passes its draft explicitly; otherwise
/// the candidate contains only safe, deterministic local and rule/DNS overrides.
Future<void> showProfileConfigReview(
  BuildContext context,
  Profile profile, {
  String? candidateText,
}) async {
  await BaseNavigator.push<void>(
    context,
    ConfigReviewPage(
      load: () =>
          loadProfileConfigReview(profile, candidateText: candidateText),
    ),
  );
}

Future<ConfigReviewData> loadProfileConfigReview(
  Profile profile, {
  String? candidateText,
}) async {
  // getFile() creates missing files, and getProfileConfig() calls Core. Neither
  // belongs in a read-only review. Read the already-saved file directly.
  final settings = globalState.config;
  final aggregate = settings.aggregateForProfile(profile.id);
  final sourceId = aggregate?.baseProfileId ?? profile.id;
  final receipt = globalState.lastAppliedConfig?.id == profile.id
      ? globalState.lastAppliedConfig
      : null;
  final scriptPending =
      settings.scriptProps.currentScript != null && profile.useScriptOverride;
  final file = File(await appPath.getProfilePath(sourceId));
  if (!await file.exists() || await file.length() > 16 * 1024 * 1024) {
    throw const FormatException(
      'Saved configuration is unavailable for review.',
    );
  }
  final saved = await file.readAsString();
  final raw = await Isolate.run(() => preflightConfig(saved));
  if (candidateText != null) {
    return Isolate.run(() {
      final draft = preflightConfig(candidateText);
      return ConfigReviewData(
        current: raw,
        candidate: draft,
        diff: raw.config == null || draft.config == null
            ? null
            : diffConfigs(
                raw.config!,
                draft.config!,
                currentText: saved,
                candidateText: candidateText,
              ),
        isDraft: true,
        sourceIsAggregate: aggregate != null,
        profile: profile,
        receipt: receipt,
        dnsPending: settings.overrideDns,
        scriptPending: scriptPending,
      );
    });
  }
  if (raw.config == null) {
    return ConfigReviewData(
      current: raw,
      candidate: raw,
      diff: null,
      isDraft: false,
      sourceIsAggregate: aggregate != null,
      profile: profile,
      receipt: receipt,
      dnsPending: settings.overrideDns,
      scriptPending: scriptPending,
    );
  }
  final candidate = jsonDecode(jsonEncode(raw.config)) as Map<String, dynamic>;
  await NodeOverrideStore.instance.ensureLoaded();
  NodeOverrideStore.instance.apply(sourceId, candidate);
  if (sourceId != profile.id) {
    NodeOverrideStore.instance.apply(profile.id, candidate);
  }
  final override = profile.overrideData;
  if (override.enable && !scriptPending && aggregate == null) {
    final originalRules = candidate['rules'] ?? candidate['rule'];
    candidate['rules'] = override.rule.type == OverrideRuleType.override
        ? override.runningRule
        : [
            ...override.runningRule,
            if (originalRules is List) ...originalRules,
          ];
    candidate.remove('rule');
  }
  if (settings.overrideDns) {
    candidate['dns'] = settings.patchClashConfig.dns.toCoreJson();
  }
  if (settings.overrideNtp) {
    candidate['ntp'] = settings.patchClashConfig.ntp.toJson();
  }
  if (settings.overrideSniffer) {
    candidate['sniffer'] = settings.patchClashConfig.sniffer.toJson();
  }
  if (settings.overrideExperimental) {
    candidate['experimental'] = settings.patchClashConfig.experimental.toJson();
  }
  final overrides = <String, Object?>{
    'profile-rules': override.toJson(),
    'script-enabled': scriptPending,
    'dns-enabled': settings.overrideDns,
    'ntp-enabled': settings.overrideNtp,
    'sniffer-enabled': settings.overrideSniffer,
    'experimental-enabled': settings.overrideExperimental,
  };
  return Isolate.run(() {
    final checked = preflightConfig(
      jsonEncode(candidate),
      scope: ConfigReviewScope.effectiveCandidate,
      scriptPending: scriptPending,
      effectiveConfigIncomplete: true,
    );
    return ConfigReviewData(
      current: raw,
      candidate: checked,
      diff: diffConfigs(raw.config!, candidate, candidateOverrides: overrides),
      isDraft: false,
      sourceIsAggregate: aggregate != null,
      profile: profile,
      receipt: receipt,
      dnsPending: settings.overrideDns,
      scriptPending: scriptPending,
    );
  });
}

class ConfigReviewPage extends StatefulWidget {
  const ConfigReviewPage({super.key, required this.load});
  final Future<ConfigReviewData> Function() load;

  @override
  State<ConfigReviewPage> createState() => _ConfigReviewPageState();
}

class _ConfigReviewPageState extends State<ConfigReviewPage> {
  late Future<ConfigReviewData> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  Widget build(BuildContext context) => CommonScaffold(
    title: configReviewTitle(context),
    body: FutureBuilder<ConfigReviewData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: Semantics(
              liveRegion: true,
              label: context.l10n.uiReviewingConfiguration,
              child: const CircularProgressIndicator(),
            ),
          );
        }
        if (!snapshot.hasData) {
          return SingleChildScrollView(
            child: FluxoraEmptyState(
              icon: Icons.error_outline,
              iconColor: context.colorScheme.error,
              title: context.l10n.uiCannotReadSavedConfiguration,
              description: context.l10n.uiCheckThatTheFileExistsIsReadableAnd,
              action: FilledButton.tonal(
                onPressed: () => setState(() {
                  _future = widget.load();
                }),
                child: Text(appLocalizations.retry),
              ),
            ),
          );
        }
        return ConfigReviewContent(data: snapshot.data!);
      },
    ),
  );
}

class ConfigReviewContent extends StatefulWidget {
  const ConfigReviewContent({super.key, required this.data});
  final ConfigReviewData data;

  @override
  State<ConfigReviewContent> createState() => _ConfigReviewContentState();
}

class _ConfigReviewContentState extends State<ConfigReviewContent> {
  var _tab = 1;
  static const _initialLimit = 10;
  var _limit = _initialLimit;
  ConfigDiffCategory? _category;

  String categoryName(ConfigDiffCategory category) => switch (category) {
    ConfigDiffCategory.nodes => context.l10n.uiNodesAndProviders,
    ConfigDiffCategory.groups => context.l10n.aggregatePreviewGroups,
    ConfigDiffCategory.members => context.l10n.aggregateMembers,
    ConfigDiffCategory.rules => appLocalizations.rule,
    ConfigDiffCategory.dns => 'DNS',
    ConfigDiffCategory.overrides => appLocalizations.override,
    ConfigDiffCategory.other => context.l10n.uiOtherSettings,
  };
  String kindName(ConfigDiffKind kind) =>
      configDiffKindLabel(kind, context.l10n);

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final report = _tab == 0 ? data.current : data.candidate;
    final diff = data.diff;
    final entries = _tab == 2
        ? diff?.entries ?? const <ConfigDiffEntry>[]
        : const <ConfigDiffEntry>[];
    final categories = groupBy(entries, (entry) => entry.category);
    final filtered = categories[_category] ?? entries;
    final groups = _tab == 2
        ? const <List<ConfigPreflightIssue>>[]
        : _groupIssues(report);
    final count = _tab == 2 ? filtered.length : groups.length;
    final visible = count < _limit ? count : _limit;
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: CustomScrollView(
            key: ValueKey('config-review-$_tab-${_category?.name}'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(FluxoraSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _previewDetails(data),
                      const SizedBox(height: FluxoraSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final (index, label) in [
                            (0, context.l10n.uiSavedRaw),
                            (
                              1,
                              data.isDraft
                                  ? context.l10n.uiEditorDraft
                                  : context.l10n.uiOverrideCandidatePartial,
                            ),
                            (2, context.l10n.uiChanges2),
                          ])
                            CategoryFilterChip(
                              label: label,
                              selected: _tab == index,
                              showCheckmark: false,
                              onSelected: (_) => setState(() {
                                _tab = index;
                                _limit = _initialLimit;
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: FluxoraSpacing.sm),
                      if (data.profile != null) ConfigSourceTile(data: data),
                      if (_tab != 2 && (report.hasErrors || report.isParsed))
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: FluxoraSpacing.sm,
                          ),
                          child: Text(
                            report.hasErrors
                                ? context.l10n.uiConfigReviewSummary(
                                    report.errorCount,
                                    context.l10n.uiErrorsFound,
                                  )
                                : context.l10n.uiNoConfirmedErrors,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: report.hasErrors
                                  ? context.colorScheme.error
                                  : null,
                            ),
                          ),
                        ),
                      if (_tab != 2 && report.truncated)
                        Text(
                          context
                              .l10n
                              .uiTheDisplayLimitWasReachedChecksStillCovered,
                        ),
                      if (entries.isNotEmpty &&
                          diff != null &&
                          !diff.formatOnly)
                        _diffSummary(diff, categories),
                    ],
                  ),
                ),
              ),
              if (_tab == 2 &&
                  (diff == null || !diff.hasChanges || diff.formatOnly))
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        diff == null
                            ? context.l10n.uiAConfigCouldNotBeParsedAReliable
                            : diff.formatOnly
                            ? context
                                  .l10n
                                  .uiOnlyFormattingCommentsOrMappingKeyOrderChanged
                            : context.l10n.aggregateNoDiff,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    FluxoraSpacing.md,
                    0,
                    FluxoraSpacing.md,
                    24,
                  ),
                  sliver: SliverList.builder(
                    itemCount: visible + 1,
                    itemBuilder: (context, index) {
                      if (index == visible) {
                        if (visible < count) {
                          return TextButton(
                            onPressed: () => setState(() => _limit += 40),
                            child: Text(
                              context.l10n.uiShowMore2(count - visible),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }
                      return _tab == 2
                          ? _diffTile(filtered[index])
                          : _issueTile(groups[index]);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color) _severityStyle(ConfigIssueSeverity severity) {
    final colors = FluxoraColorSet.of(Theme.of(context).brightness);
    return switch (severity) {
      ConfigIssueSeverity.error => (Icons.error_outline, colors.error),
      ConfigIssueSeverity.warning => (
        Icons.warning_amber_rounded,
        colors.warning,
      ),
      ConfigIssueSeverity.unknown => (Icons.help_outline, colors.info),
      ConfigIssueSeverity.info => (
        Icons.info_outline,
        context.colorScheme.onSurfaceVariant,
      ),
    };
  }

  String _severityLabel(ConfigIssueSeverity severity) =>
      configIssueSeverityLabel(severity, context.l10n);

  Widget _previewDetails(ConfigReviewData data) {
    final l10n = context.l10n;
    return FluxoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: Icon(
          Icons.visibility_outlined,
          color: context.colorScheme.primary,
          size: 20,
        ),
        title: Text(
          l10n.uiPreviewOnlyNotApplied,
          style: context.textTheme.titleSmall,
        ),
        subtitle: data.sourceIsAggregate
            ? Text(
                l10n.uiTheSourceIsTheAggregateBaseSubscriptionThe,
                style: context.textTheme.bodySmall,
              )
            : null,
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          Text(
            data.isDraft
                ? l10n.uiSavedRawConfigurationEditorDraftOverridesAndRuntime
                : l10n.uiSavedRawConfigurationLocalOverrideCandidateIncludesNode,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: FluxoraSpacing.xs),
          Text(
            l10n.uiConfigRuntimeNotVerifiedMessage,
            style: context.textTheme.bodySmall,
          ),
          Text(
            l10n.uiConfigRuntimeNotVerifiedAdvice,
            style: context.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  List<List<ConfigPreflightIssue>> _groupIssues(ConfigPreflightResult report) {
    // Keep distinct localized advice and first-definition references separate.
    final groups = groupBy(
      report.issues.where(
        (issue) =>
            issue.code != 'runtime_not_verified' &&
            issue.code != 'effective_config_partial',
      ),
      (issue) => (
        issue.severity,
        issue.code,
        localizedConfigIssue(issue, context.l10n),
      ),
    );
    return [
      for (final severity in ConfigIssueSeverity.values)
        for (final group in groups.values)
          if (group.first.severity == severity) group,
    ];
  }

  String _location(ConfigPreflightIssue issue) => issue.line == null
      ? issue.path
      : context.l10n.uiConfigIssuePosition(issue.column ?? 1, issue.line!);

  Widget _issueTile(List<ConfigPreflightIssue> group) {
    final issue = group.first;
    final translated = localizedConfigIssue(issue, context.l10n);
    final (icon, color) = _severityStyle(issue.severity);
    final label = _severityLabel(issue.severity);
    return FluxoraCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Wrap(
          spacing: FluxoraSpacing.sm,
          runSpacing: FluxoraSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusCapsule(
              label: group.length > 1 ? '$label ${group.length}' : label,
              icon: icon,
              color: color,
            ),
            if (group.length == 1 && _location(issue) != r'$')
              Text(_location(issue), style: context.textTheme.bodySmall),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: FluxoraSpacing.xs),
          child: Text(translated.message, style: context.textTheme.bodyMedium),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          SelectableText(
            translated.suggestion,
            style: context.textTheme.bodyMedium,
          ),
          if (group.length > 1) ...[
            const SizedBox(height: FluxoraSpacing.sm),
            _IssueLocations(group.map(_location).toList()),
          ],
        ],
      ),
    );
  }

  Widget _diffSummary(
    ConfigDiffResult diff,
    Map<ConfigDiffCategory, List<ConfigDiffEntry>> categories,
  ) {
    final l10n = context.l10n;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: FluxoraSpacing.md,
      children: [
        Text(
          diff.truncated
              ? l10n.uiDisplayIsLimitedTotalChanges(diff.totalChanges)
              : l10n.uiChanges(diff.totalChanges),
          style: context.textTheme.titleSmall,
        ),
        if (categories.length > 1)
          PopupMenuButton<ConfigDiffCategory?>(
            tooltip: l10n.uiCategory,
            itemBuilder: (context) => [
              for (final category in [null, ...categories.keys])
                CheckedPopupMenuItem(
                  checked: _category == category,
                  onTap: () => setState(() {
                    _category = category;
                    _limit = _initialLimit;
                  }),
                  child: Text(
                    category == null
                        ? l10n.filterAll
                        : '${categoryName(category)} · ${categories[category]!.length}',
                  ),
                ),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list_rounded,
                    size: 18,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: FluxoraSpacing.xs),
                  Flexible(
                    child: Text(
                      _category == null
                          ? l10n.filterAll
                          : categoryName(_category!),
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _diffTile(ConfigDiffEntry entry) => FluxoraCard(
    padding: EdgeInsets.zero,
    margin: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
    child: ExpansionTile(
      title: Text(
        '${kindName(entry.kind)} · ${entry.path}',
        style: context.textTheme.titleSmall,
      ),
      subtitle:
          _category != null &&
              !entry.secretChanged &&
              !entry.orderMayAffectBehavior
          ? null
          : Text(
              '${categoryName(entry.category)}${entry.secretChanged ? context.l10n.uiSecretChangedHidden : ''}${entry.orderMayAffectBehavior ? context.l10n.uiOrderMayAffectBehavior : ''}',
            ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        if (entry.before != null)
          _value(context.l10n.aggregateCurrent, entry.before!),
        if (entry.after != null) _value(context.l10n.uiCandidate, entry.after!),
      ],
    ),
  );

  Widget _value(String label, String value) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.textTheme.bodySmall),
          SelectableText(
            value,
            textDirection: TextDirection.ltr,
            style: context.textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _IssueLocations extends StatefulWidget {
  const _IssueLocations(this.locations);

  final List<String> locations;

  @override
  State<_IssueLocations> createState() => _IssueLocationsState();
}

class _IssueLocationsState extends State<_IssueLocations> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    const previewSize = 6;
    final items = widget.locations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          (_all ? items : items.take(previewSize)).join('\n'),
          style: context.textTheme.bodySmall,
          textDirection: TextDirection.ltr,
        ),
        if (!_all && items.length > previewSize)
          TextButton(
            onPressed: () => setState(() => _all = true),
            child: Text(context.l10n.uiShowMore2(items.length - previewSize)),
          ),
      ],
    );
  }
}

class ConfigSourceTile extends StatelessWidget {
  const ConfigSourceTile({super.key, required this.data});
  final ConfigReviewData data;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = data.profile!;
    final receipt = data.receipt;
    final names = {
      'dns': 'DNS',
      'rules': l.aggregatePreviewRules,
      'rule-providers': l.ruleProvidersCount,
      'proxy-groups': l.aggregatePreviewGroups,
      'proxy-providers': l.proxyProvidersCount,
    };
    String label(ConfigStage s) => switch (s) {
      ConfigStage.subscription => l.profile,
      ConfigStage.script => l.script,
      ConfigStage.user => l.override,
      ConfigStage.aggregate => l.configAggregateStage,
      ConfigStage.client => l.configConstraints,
      ConfigStage.privateDns => l.configPrivateDns,
    };
    final index = globalState.config.profiles.indexWhere(
      (p) => p.id == profile.id,
    );
    final name = redactDiagnosticText(profile.label ?? '');
    final planned = [
      l.profile,
      if (data.sourceIsAggregate) l.configAggregateStage,
      if (data.scriptPending) l.script,
      if ((profile.overrideData.enable &&
              !data.scriptPending &&
              !data.sourceIsAggregate) ||
          data.dnsPending)
        l.override,
    ];
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(l.configTrail),
      subtitle: Text(
        [
          if (index >= 0) '#${index + 1}',
          if (name.isNotEmpty) name,
          data.isDraft ? l.preview : l.configCandidate,
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(planned.join(' · '), style: context.textTheme.titleSmall),
        if (data.scriptPending && profile.overrideData.enable)
          Text(l.ruleScriptOwner, style: context.textTheme.bodySmall),
        Text(l.configTrailHint, style: context.textTheme.bodySmall),
        const Divider(),
        Text(l.configAppliedAt, style: context.textTheme.titleSmall),
        Text(
          receipt == null
              ? l.unknown
              : '${DateFormat.yMd().add_Hm().format(receipt.at.toLocal())} · #${receipt.generation}',
          style: context.textTheme.bodySmall,
        ),
        if (receipt != null) ...[
          if (receipt.warnings) Text(l.ruleProviderWarningsTitle),
          for (final entry in names.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.value,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                  Text(
                    receipt.changes[entry.key]
                            ?.map((e) {
                              final change = switch (e.kind) {
                                SectionChange.added => l.add,
                                SectionChange.removed => l.chainDelete,
                                SectionChange.changed => l.nodeDetailModified,
                              };
                              return '${label(e.stage)} ($change · ${e.count})';
                            })
                            .join(' → ') ??
                        l.unknown,
                    style: context.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
        ],
        if (index >= 0 &&
            !data.isDraft &&
            !data.sourceIsAggregate &&
            !data.scriptPending)
          TextButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: Text(l.override),
            onPressed: () {
              if (globalState.config.profiles.getProfile(profile.id) != null) {
                BaseNavigator.push<void>(
                  context,
                  OverrideProfileView(profileId: profile.id),
                );
              }
            },
          ),
      ],
    );
  }
}
