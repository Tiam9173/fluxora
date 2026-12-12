import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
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
  });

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
      );
    });
  }
  final scriptPending =
      settings.scriptProps.currentScript != null && profile.useScriptOverride;
  if (raw.config == null) {
    return ConfigReviewData(
      current: raw,
      candidate: raw,
      diff: null,
      isDraft: false,
      sourceIsAggregate: aggregate != null,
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
  var _limit = 40;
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
    final filtered =
        diff?.entries
            .where((entry) => _category == null || entry.category == _category)
            .toList() ??
        [];
    final count = _tab == 2 ? filtered.length : report.issues.length;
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
                      FluxoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 20,
                                  color: context.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    context.l10n.uiPreviewOnlyNotApplied,
                                    style: context.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.isDraft
                                  ? context
                                        .l10n
                                        .uiSavedRawConfigurationEditorDraftOverridesAndRuntime
                                  : context
                                        .l10n
                                        .uiSavedRawConfigurationLocalOverrideCandidateIncludesNode,
                              style: context.textTheme.bodySmall,
                            ),
                            if (data.sourceIsAggregate)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  context
                                      .l10n
                                      .uiTheSourceIsTheAggregateBaseSubscriptionThe,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: FluxoraSpacing.md),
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
                              onSelected: (_) => setState(() {
                                _tab = index;
                                _limit = 40;
                              }),
                            ),
                        ],
                      ),
                      if (_tab != 2)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: _reportSummary(report),
                        ),
                      if (_tab == 2 && diff != null && diff.entries.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: DropdownButtonFormField<ConfigDiffCategory?>(
                            key: ValueKey(_category),
                            initialValue: _category,
                            decoration: InputDecoration(
                              labelText: context.l10n.uiCategory,
                              border: const OutlineInputBorder(),
                            ),
                            isExpanded: true,
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(context.l10n.filterAll),
                              ),
                              for (final category in ConfigDiffCategory.values)
                                DropdownMenuItem(
                                  value: category,
                                  child: Text(categoryName(category)),
                                ),
                            ],
                            onChanged: (value) => setState(() {
                              _category = value;
                              _limit = 40;
                            }),
                          ),
                        ),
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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
                        final truncated = _tab == 2
                            ? diff?.truncated == true
                            : report.truncated;
                        return truncated
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  context
                                      .l10n
                                      .uiTheDisplayLimitWasReachedChecksStillCovered,
                                ),
                              )
                            : const SizedBox.shrink();
                      }
                      return _tab == 2
                          ? _diffTile(filtered[index])
                          : _issueTile(report.issues[index]);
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

  Widget _reportSummary(ConfigPreflightResult report) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: FluxoraSpacing.sm,
    children: [
      Text(
        context.l10n.uiConfigReviewSummary(
          report.totalIssues,
          report.hasErrors
              ? context.l10n.uiErrorsFound
              : context.l10n.uiNoConfirmedErrors,
        ),
        style: context.textTheme.titleSmall,
      ),
      Wrap(
        spacing: FluxoraSpacing.md,
        runSpacing: FluxoraSpacing.sm,
        children: [
          for (final severity in ConfigIssueSeverity.values)
            if (severity == ConfigIssueSeverity.error
                ? report.errorCount > 0
                : report.issues.any((issue) => issue.severity == severity))
              StatusCapsule(
                label:
                    '${_severityLabel(severity)} ${severity == ConfigIssueSeverity.error ? report.errorCount : report.issues.where((issue) => issue.severity == severity).length}${report.truncated && severity != ConfigIssueSeverity.error ? '+' : ''}',
                icon: _severityStyle(severity).$1,
                color: _severityStyle(severity).$2,
              ),
        ],
      ),
    ],
  );

  Widget _issueTile(ConfigPreflightIssue issue) {
    final translated = localizedConfigIssue(issue, context.l10n);
    final reason = translated.message;
    final advice = translated.suggestion;
    final (icon, color) = _severityStyle(issue.severity);
    final position = issue.line == null
        ? ''
        : ' · ${context.l10n.uiConfigIssuePosition(issue.column ?? 1, issue.line!)}';
    return FluxoraCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FluxoraSpacing.xs,
          children: [
            StatusCapsule(
              label: _severityLabel(issue.severity),
              icon: icon,
              color: color,
            ),
            Text('${issue.path}$position', style: context.textTheme.labelLarge),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: FluxoraSpacing.xs),
          child: Text(reason),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SelectableText(advice),
          ),
        ],
      ),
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
      subtitle: Text(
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
