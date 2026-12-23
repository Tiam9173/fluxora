import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/config_history_view.dart';
import 'package:fluxora/views/profiles/rule_sources.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

class OverrideProfileView extends StatefulWidget {
  final String profileId;

  const OverrideProfileView({super.key, required this.profileId});

  @override
  State<OverrideProfileView> createState() => _OverrideProfileViewState();
}

class _OverrideProfileViewState extends State<OverrideProfileView> {
  final _controller = ScrollController();
  double _currentMaxWidth = 0;

  bool _loading = false;
  Object? _loadError;

  void _initState(WidgetRef ref) {
    if (_loading) return;
    _loading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final snippet = await globalState
            .getProfileRuleSnippet(
              widget.profileId,
              appliedGroups:
                  ref.read(currentProfileIdProvider) == widget.profileId
                  ? ref.read(groupsProvider)
                  : null,
            )
            .timeout(const Duration(seconds: 8));
        if (!mounted) return;
        final overrideData = ref.read(
          getProfileOverrideDataProvider(widget.profileId),
        );
        final newOverrideData =
            overrideData?.rule.type == OverrideRuleType.override &&
                overrideData?.rule.overrideRules.isEmpty == true
            ? overrideData?.copyWith(
                rule: overrideData.rule.copyWith(overrideRules: snippet.rule),
              )
            : overrideData;
        ref
            .read(profileOverrideStateProvider.notifier)
            .updateState(
              (state) => state.copyWith(
                snippet: snippet,
                overrideData: newOverrideData,
              ),
            );
      } catch (error) {
        if (mounted) setState(() => _loadError = error);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSave(WidgetRef ref, OverrideData overrideData) {
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          widget.profileId,
          (state) => state.copyWith(overrideData: overrideData),
        );
    globalState.appController.setupClashConfigDebounce();
  }

  Future<void> _handleDelete(WidgetRef ref) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteMultipTip(appLocalizations.rule),
      ),
    );
    if (res != true) {
      return;
    }
    final selectedRules = ref.read(
      profileOverrideStateProvider.select((state) => state.selectedRules),
    );
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final overrideRule = state.overrideData!.rule.updateRules(
        (rules) =>
            List.from(rules.where((item) => !selectedRules.contains(item.id))),
      );
      return state.copyWith.overrideData!(rule: overrideRule);
    });
    ref
        .read(profileOverrideStateProvider.notifier)
        .updateState((state) => state.copyWith(selectedRules: {}));
  }

  Widget _buildContent() {
    if (_loadError != null) {
      return Center(
        child: FilledButton.tonalIcon(
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.l10n.uiCouldNotLoadRulesRetry),
          onPressed: () => setState(() {
            _loadError = null;
            _loading = false;
          }),
        ),
      );
    }
    return Consumer(
      builder: (_, ref, child) {
        final isInit = ref.watch(
          profileOverrideStateProvider.select(
            (state) => state.snippet != null && state.overrideData != null,
          ),
        );
        if (!isInit) {
          return Center(
            child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
          );
        }
        return FadeBox(
          child: !isInit
              ? Center(
                  child: SyncedLoading(
                    size: 40,
                    child: CircularProgressIndicator(),
                  ),
                )
              : child!,
        );
      },
      child: LayoutBuilder(
        builder: (_, constraints) {
          _currentMaxWidth = constraints.maxWidth - 104;
          return CommonScrollBar(
            controller: _controller,
            child: CustomScrollView(
              controller: _controller,
              // ignore: deprecated_member_use
              cacheExtent: 500,
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(
                  child: Consumer(
                    builder: (_, ref, child) {
                      final scriptMode = ref.watch(
                        scriptStateProvider.select(
                          (state) => state.realId != null,
                        ),
                      );
                      if (!scriptMode) {
                        return SizedBox();
                      }
                      return child!;
                    },
                    child: ListItem(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 0,
                      ),
                      title: Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.info),
                          Text(appLocalizations.overrideInvalidTip),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(child: OverrideSwitch()),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(left: 8, right: 8),
                    child: RuleTitle(profileId: widget.profileId),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
                  sliver: RuleContent(maxWidth: _currentMaxWidth),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        profileOverrideStateProvider.overrideWith(() => ProfileOverrideState()),
      ],
      child: Consumer(
        builder: (_, ref, child) {
          _initState(ref);
          return child!;
        },
        child: Consumer(
          builder: (_, ref, _) {
            final editCount = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.selectedRules.length,
              ),
            );
            final isEdit = editCount != 0;
            final overrideData = ref.watch(
              getProfileOverrideDataProvider(widget.profileId),
            );
            final newOverrideData = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.overrideData,
              ),
            );
            final equals = overrideData == newOverrideData;
            final hasUnsavedChanges =
                !isEdit && !equals && newOverrideData != null;

            return CommonPopScope(
              onPop: () async {
                if (!hasUnsavedChanges) {
                  return true;
                }
                final res = await globalState.showMessage(
                  message: TextSpan(text: context.l10n.saveChanges),
                );
                if (res == true && context.mounted) {
                  _handleSave(ref, newOverrideData);
                }
                return true;
              },
              child: CommonScaffold(
                title: context.l10n.override,
                body: _buildContent(),
                actions: [
                  if (editCount == 0)
                    IconButton(
                      tooltip: context.l10n.configTrail,
                      onPressed: () {
                        final profile = ref
                            .read(profilesProvider)
                            .getProfile(widget.profileId);
                        final snippet = ref.read(
                          profileOverrideStateProvider.select(
                            (state) => state.snippet,
                          ),
                        );
                        if (profile == null || snippet == null) return;
                        BaseNavigator.push<void>(
                          context,
                          _RuleSourcesPage(profile: profile, snippet: snippet),
                        );
                      },
                      icon: const Icon(Icons.account_tree_outlined),
                    ),
                  if (editCount == 0)
                    IconButton(
                      tooltip: context.l10n.configHistoryTitle,
                      onPressed: () async {
                        final restored = await BaseNavigator.push<bool>(
                          context,
                          ConfigHistoryView(profileId: widget.profileId),
                        );
                        if (restored == true && context.mounted) {
                          final current = ref.read(
                            getProfileOverrideDataProvider(widget.profileId),
                          );
                          ref
                              .read(profileOverrideStateProvider.notifier)
                              .updateState(
                                (state) => state.copyWith(
                                  overrideData: current,
                                  selectedRules: {},
                                ),
                              );
                        }
                      },
                      icon: const Icon(Icons.history_rounded),
                    ),
                  if (editCount > 0)
                    IconButton(
                      tooltip: context.l10n.copy,
                      onPressed: () async {
                        final selected = ref.read(
                          profileOverrideStateProvider.select(
                            (state) => state.selectedRules,
                          ),
                        );
                        final rules = ref.read(
                          profileOverrideStateProvider.select(
                            (state) => state.overrideData?.rule.rules ?? [],
                          ),
                        );
                        await Clipboard.setData(
                          ClipboardData(
                            text: rules
                                .where((rule) => selected.contains(rule.id))
                                .map((rule) => rule.value)
                                .join('\n'),
                          ),
                        );
                        if (context.mounted) {
                          context.showNotifier(appLocalizations.copySuccess);
                        }
                      },
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  if (hasUnsavedChanges)
                    IconButton(
                      onPressed: () async {
                        final res = await globalState.showMessage(
                          message: TextSpan(text: context.l10n.saveChanges),
                        );
                        if (res != true) {
                          return;
                        }
                        _handleSave(ref, newOverrideData);
                      },
                      icon: Icon(Icons.save),
                    ),
                  if (editCount == 1)
                    IconButton(
                      onPressed: () {
                        final rule = ref.read(
                          profileOverrideStateProvider.select((state) {
                            return state.overrideData?.rule.rules.firstWhere(
                              (item) => item.id == state.selectedRules.first,
                            );
                          }),
                        );
                        if (rule == null) {
                          return;
                        }
                        globalState.appController.handleAddOrUpdate(
                          ref,
                          rule,
                          widget.profileId,
                        );
                      },
                      icon: Icon(Icons.edit),
                    ),
                  if (editCount > 0)
                    IconButton(
                      onPressed: () {
                        _handleDelete(ref);
                      },
                      icon: Icon(Icons.delete_outline),
                    ),
                ],
                editState: AppBarEditState(
                  editCount: editCount,
                  onExit: () {
                    ref
                        .read(profileOverrideStateProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(selectedRules: {}),
                        );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RuleSourcesPage extends StatelessWidget {
  const _RuleSourcesPage({required this.profile, required this.snippet});

  final Profile profile;
  final ClashConfigSnippet snippet;

  @override
  Widget build(BuildContext context) => CommonScaffold(
    title: context.l10n.configTrail,
    body: RuleSources(profile: profile, snippet: snippet),
  );
}

class OverrideSwitch extends ConsumerWidget {
  const OverrideSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enable = ref.watch(
      profileOverrideStateProvider.select(
        (state) => state.overrideData?.enable,
      ),
    );
    return CommonCard(
      type: CommonCardType.filled,
      radius: 18,
      child: ListItem.switchItem(
        padding: const EdgeInsets.only(left: 16, right: 16),
        title: Text(context.l10n.enableOverride),
        delegate: SwitchDelegate(
          value: enable ?? false,
          onChanged: (value) {
            ref
                .read(profileOverrideStateProvider.notifier)
                .updateState(
                  (state) => state.copyWith.overrideData!(enable: value),
                );
          },
        ),
      ),
    );
  }
}

class RuleTitle extends ConsumerWidget {
  final String profileId;

  const RuleTitle({super.key, required this.profileId});

  void _handleChangeType(WidgetRef ref, isOverrideRule) {
    ref
        .read(profileOverrideStateProvider.notifier)
        .updateState(
          (state) => state.copyWith.overrideData!.rule(
            type: isOverrideRule
                ? OverrideRuleType.added
                : OverrideRuleType.override,
          ),
        );
  }

  @override
  Widget build(BuildContext context, ref) {
    final isEdit = ref.watch(
      profileOverrideStateProvider.select(
        (state) => state.selectedRules.isNotEmpty,
      ),
    );
    final isOverrideRule = ref.watch(
      profileOverrideStateProvider.select(
        (state) => state.overrideData?.rule.type == OverrideRuleType.override,
      ),
    );
    return FilledButtonTheme(
      data: FilledButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
          visualDensity: VisualDensity.compact,
        ),
      ),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
            iconSize: WidgetStatePropertyAll(20),
          ),
        ),
        child: ListHeader(
          title: context.l10n.rule,
          subTitle: isOverrideRule
              ? context.l10n.overrideOriginRules
              : context.l10n.addedOriginRules,
          space: 8,
          actions: [
            if (!isEdit)
              IconButton.filledTonal(
                icon: Icon(
                  isOverrideRule ? Icons.edit_document : Icons.note_add,
                ),
                onPressed: () {
                  _handleChangeType(ref, isOverrideRule);
                },
              ),
            if (!isEdit)
              FilledButton.tonal(
                onPressed: () {
                  globalState.appController.handleAddOrUpdate(
                    ref,
                    null,
                    profileId,
                  );
                },
                child: Text(context.l10n.add),
              ),
          ],
        ),
      ),
    );
  }
}

class RuleContent extends ConsumerStatefulWidget {
  final double maxWidth;

  const RuleContent({super.key, required this.maxWidth});

  @override
  ConsumerState<RuleContent> createState() => _RuleContentState();
}

class _RuleContentState extends ConsumerState<RuleContent> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _onlyIssues = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildItem({
    required Rule rule,
    required bool isSelected,
    required VoidCallback onTab,
    required BuildContext context,
    required bool hasIssue,
  }) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        child: CommonCard(
          padding: EdgeInsets.zero,
          radius: 18,
          type: CommonCardType.filled,
          isSelected: isSelected,
          // decoration: BoxDecoration(
          //   color: isSelected
          //       ? context.colorScheme.secondaryContainer.opacity80
          //       : context.colorScheme.surfaceContainer,
          //   borderRadius: BorderRadius.circular(18),
          // ),
          onPressed: () {
            onTab();
          },
          child: ListTile(
            minTileHeight: 0,
            minVerticalPadding: 0,
            titleTextStyle: context.textTheme.bodyMedium?.toJetBrainsMono,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasIssue) ...[
                  Tooltip(
                    message: context.l10n.ruleConflict,
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 19,
                      color: context.colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                CommonCheckBox(
                  value: isSelected,
                  isCircle: true,
                  onChanged: (_) {
                    onTab();
                  },
                ),
              ],
            ),
            title: EmojiText(rule.value),
          ),
        ),
      ),
    );
  }

  void _handleSelect(WidgetRef ref, String ruleId) {
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final newSelectedRules = Set<String>.from(state.selectedRules);
      if (newSelectedRules.contains(ruleId)) {
        newSelectedRules.remove(ruleId);
      } else {
        newSelectedRules.add(ruleId);
      }
      return state.copyWith(selectedRules: newSelectedRules);
    });
  }

  List<bool> _ruleIssues(
    List<Rule> rules,
    List<Rule> sourceRules,
    Set<String> groupNames,
  ) {
    final seen = <String>{};
    final sourceValues = sourceRules.map((rule) => rule.value.trim()).toSet();
    final priorActionPayloads = <String>{};
    final priorDomainSuffixes = <String>{};
    final issues = <bool>[];
    var hasPriorMatch = false;
    for (final rule in rules) {
      final value = rule.value.trim();
      final parts = value.split(',').map((part) => part.trim()).toList();
      final duplicate = !seen.add(value) || sourceValues.contains(value);
      final action = RuleAction.values
          .where((candidate) => candidate.value == parts.firstOrNull)
          .firstOrNull;
      final target = action == RuleAction.MATCH
          ? (parts.length == 2 ? parts[1] : null)
          : action == null ||
                action == RuleAction.SUB_RULE ||
                action == RuleAction.AND ||
                action == RuleAction.OR ||
                action == RuleAction.NOT
          ? null
          : (parts.length >= 3 ? parts[2] : null);
      const builtInTargets = {
        'DIRECT',
        'REJECT',
        'REJECT-DROP',
        'REJECT-TIN',
        'PASS',
        'GLOBAL',
        'COMPATIBLE',
      };
      final invalidTarget =
          target != null &&
          groupNames.isNotEmpty &&
          !builtInTargets.contains(target) &&
          !groupNames.contains(target);
      final actionPayload = parts.length >= 3 && !parts.skip(3).contains('src')
          ? '${parts[0].toUpperCase()}\u0000${parts[1].toLowerCase()}'
          : null;
      final overlapsPrior =
          hasPriorMatch ||
          (actionPayload != null &&
              priorActionPayloads.contains(actionPayload)) ||
          (action == RuleAction.DOMAIN &&
              parts.length >= 2 &&
              _hasPriorDomainSuffix(parts[1], priorDomainSuffixes));
      issues.add(duplicate || invalidTarget || overlapsPrior);
      if (parts.length == 2 && parts.first.toUpperCase() == 'MATCH') {
        hasPriorMatch = true;
      }
      if (actionPayload != null) priorActionPayloads.add(actionPayload);
      if (action == RuleAction.DOMAIN_SUFFIX && parts.length >= 2) {
        priorDomainSuffixes.add(parts[1].toLowerCase());
      }
    }
    return issues;
  }

  bool _hasPriorDomainSuffix(String domain, Set<String> suffixes) {
    final labels = domain.toLowerCase().split('.');
    for (var start = 0; start < labels.length; start++) {
      if (suffixes.contains(labels.skip(start).join('.'))) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      profileOverrideStateProvider.select((state) {
        final overrideRule = state.overrideData?.rule;
        return (
          rules: overrideRule?.rules ?? <Rule>[],
          type: overrideRule?.type ?? OverrideRuleType.added,
          selected: state.selectedRules,
          sourceRules: state.snippet?.rule ?? <Rule>[],
          groups: state.snippet?.proxyGroups ?? <ProxyGroup>[],
        );
      }),
    );
    final rules = state.rules;
    final type = state.type;
    final selectedRules = state.selected;
    if (rules.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 300,
          child: Center(
            child: type == OverrideRuleType.added
                ? Text(context.l10n.noData)
                : FilledButton(
                    onPressed: () {
                      final rules = ref.read(
                        profileOverrideStateProvider.select(
                          (state) => state.snippet?.rule ?? [],
                        ),
                      );
                      ref
                          .read(profileOverrideStateProvider.notifier)
                          .updateState((state) {
                            return state.copyWith.overrideData!.rule(
                              overrideRules: rules,
                            );
                          });
                    },
                    child: Text(context.l10n.getOriginRules),
                  ),
          ),
        ),
      );
    }
    final issues = _ruleIssues(
      rules,
      type == OverrideRuleType.added ? state.sourceRules : const [],
      state.groups.map((group) => group.name).toSet(),
    );
    final query = _query.trim().toLowerCase();
    final visibleIndexes = [
      for (var index = 0; index < rules.length; index++)
        if ((!_onlyIssues || issues[index]) &&
            (query.isEmpty || rules[index].value.toLowerCase().contains(query)))
          index,
    ];
    final isFiltered = query.isNotEmpty || _onlyIssues;
    final toolbar = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('rule-workbench-search'),
              controller: _searchController,
              onChanged: (value) {
                ref
                    .read(profileOverrideStateProvider.notifier)
                    .updateState((state) => state.copyWith(selectedRules: {}));
                setState(() => _query = value);
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: context.l10n.search,
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.uiClearSearch,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text(context.l10n.filterAll),
                  selected: !_onlyIssues,
                  onSelected: (_) {
                    ref
                        .read(profileOverrideStateProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(selectedRules: {}),
                        );
                    setState(() => _onlyIssues = false);
                  },
                ),
                FilterChip(
                  label: Text(
                    context.l10n.ruleConflict,
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: _onlyIssues,
                  onSelected: (_) {
                    ref
                        .read(profileOverrideStateProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(selectedRules: {}),
                        );
                    setState(() => _onlyIssues = true);
                  },
                ),
                TextButton.icon(
                  onPressed: () {
                    final visibleIds = visibleIndexes
                        .map((index) => rules[index].id)
                        .toSet();
                    ref.read(profileOverrideStateProvider.notifier).updateState(
                      (state) {
                        final selected = Set<String>.from(state.selectedRules);
                        if (visibleIds.every(selected.contains)) {
                          selected.removeAll(visibleIds);
                        } else {
                          selected.addAll(visibleIds);
                        }
                        return state.copyWith(selectedRules: selected);
                      },
                    );
                  },
                  icon: const Icon(Icons.select_all_rounded),
                  label: Text(context.l10n.selectAll),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (visibleIndexes.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          toolbar,
          SliverToBoxAdapter(
            child: SizedBox(
              height: 160,
              child: Center(child: Text(context.l10n.noData)),
            ),
          ),
        ],
      );
    }
    Widget buildVisibleItem(int visibleIndex) {
      final index = visibleIndexes[visibleIndex];
      final rule = rules[index];
      return _buildItem(
        rule: rule,
        isSelected: selectedRules.contains(rule.id),
        hasIssue: issues[index],
        onTab: () {
          _handleSelect(ref, rule.id);
        },
        context: context,
      );
    }

    if (isFiltered) {
      return SliverMainAxisGroup(
        slivers: [
          toolbar,
          SliverList.builder(
            itemCount: visibleIndexes.length,
            itemBuilder: (context, index) => KeyedSubtree(
              key: ObjectKey(rules[visibleIndexes[index]]),
              child: buildVisibleItem(index),
            ),
          ),
        ],
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        toolbar,
        CacheItemExtentSliverReorderableList(
          tag: CacheTag.rules,
          itemBuilder: (context, index) {
            return ReorderableDelayedDragStartListener(
              key: ObjectKey(rules[index]),
              index: index,
              child: buildVisibleItem(index),
            );
          },
          proxyDecorator: proxyDecorator,
          itemCount: visibleIndexes.length,
          onReorder: (oldIndex, newIndex) {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            final newRules = List<Rule>.from(rules);
            final item = newRules.removeAt(oldIndex);
            newRules.insert(newIndex, item);
            ref
                .read(profileOverrideStateProvider.notifier)
                .updateState(
                  (state) => state.copyWith.overrideData!(
                    rule: state.overrideData!.rule.updateRules((_) => newRules),
                  ),
                );
          },
          keyBuilder: (int index) {
            return rules[index].value;
          },
          itemExtentBuilder: (index) {
            return 40 +
                globalState.measure
                    .computeTextSize(
                      Text(
                        rules[index].value,
                        style: context.textTheme.bodyMedium?.toJetBrainsMono,
                      ),
                      maxWidth: widget.maxWidth,
                    )
                    .height;
          },
        ),
      ],
    );
  }
}

class AddRuleDialog extends ConsumerStatefulWidget {
  final ClashConfigSnippet snippet;
  final Rule? rule;
  final String? profileId;

  const AddRuleDialog({
    super.key,
    required this.snippet,
    this.rule,
    this.profileId,
  });

  @override
  ConsumerState<AddRuleDialog> createState() => _AddRuleDialogState();
}

class _AddRuleDialogState extends ConsumerState<AddRuleDialog> {
  late RuleAction _ruleAction;
  final _ruleTargetController = TextEditingController();
  final _contentController = TextEditingController();
  final _ruleProviderController = TextEditingController();
  final _subRuleController = TextEditingController();
  bool _noResolve = false;
  bool _src = false;
  List<DropdownMenuEntry<String>> _targetItems = [];
  List<DropdownMenuEntry<String>> _ruleProviderItems = [];
  List<DropdownMenuEntry<String>> _subRuleItems = [];
  final _formKey = GlobalKey<FormState>();

  /// Android TV renders the three pickers (provider / sub-rule / target) as an
  /// [OutlinedButton] instead of a [DropdownMenu]; they share one style.
  static final ButtonStyle _tvPickerStyle = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    shape: const RoundedRectangleBorder(borderRadius: FluxoraRadius.fieldAll),
  );

  @override
  void initState() {
    _initState();
    super.initState();
  }

  void _initState() {
    _targetItems = [
      ...widget.snippet.proxyGroups.map(
        (item) => DropdownMenuEntry<String>(value: item.name, label: item.name),
      ),
      ...RuleTarget.values.map(
        (item) => DropdownMenuEntry<String>(value: item.name, label: item.name),
      ),
    ];
    _ruleProviderItems = [
      ...widget.snippet.ruleProvider.map(
        (item) => DropdownMenuEntry<String>(value: item.name, label: item.name),
      ),
    ];
    _subRuleItems = [
      ...widget.snippet.subRules.map(
        (item) => DropdownMenuEntry<String>(value: item.name, label: item.name),
      ),
    ];
    if (widget.rule != null) {
      final parsedRule = ParsedRule.parseString(widget.rule!.value);
      _ruleAction = parsedRule.ruleAction;
      _contentController.text = parsedRule.content ?? '';
      _ruleTargetController.text = parsedRule.ruleTarget ?? '';
      _ruleProviderController.text = parsedRule.ruleProvider ?? '';
      _subRuleController.text = parsedRule.subRule ?? '';
      _noResolve = parsedRule.noResolve;
      _src = parsedRule.src;
      return;
    }
    _ruleAction = RuleAction.values.first;
    if (_targetItems.isNotEmpty) {
      _ruleTargetController.text = _targetItems.first.value;
    }
    if (_ruleProviderItems.isNotEmpty) {
      _ruleProviderController.text = _ruleProviderItems.first.value;
    }
    if (_subRuleItems.isNotEmpty) {
      _subRuleController.text = _subRuleItems.first.value;
    }
  }

  @override
  void didUpdateWidget(AddRuleDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rule != widget.rule) {
      _initState();
    }
  }

  List<Rule> _buildRules() => ParsedRule(
    ruleAction: _ruleAction,
    content: _contentController.text,
    ruleProvider: _ruleProviderController.text,
    ruleTarget: _ruleTargetController.text,
    subRule: _subRuleController.text,
    noResolve: _noResolve,
    src: _src,
  ).toRules(original: widget.rule);

  void _handleSubmit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop(_buildRules());
  }

  @override
  void dispose() {
    _ruleTargetController.dispose();
    _contentController.dispose();
    _ruleProviderController.dispose();
    _subRuleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeId = ref.watch(currentProfileIdProvider);
    final liveGroups = ref.watch(groupsProvider);
    final targetItems =
        widget.profileId != null &&
            widget.profileId == activeId &&
            liveGroups.isNotEmpty
        ? [
            for (final name in {
              ...liveGroups.map((g) => g.name),
              ...RuleTarget.values.map((v) => v.name),
            })
              DropdownMenuEntry(value: name, label: name),
          ]
        : _targetItems;
    return CommonDialog(
      title: context.l10n.addRule,
      actions: [
        TextButton(onPressed: _handleSubmit, child: Text(context.l10n.confirm)),
      ],
      child: DropdownMenuTheme(
        data: DropdownMenuThemeData(
          // Inherit the app's input theme (18 px radius, enabled / focused /
          // error borders) and override only the label style. This field
          // *replaces* the global one rather than merging, so building a bare
          // `InputDecorationTheme` here would drop the radius and the error
          // borders.
          inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
            labelStyle: context.textTheme.bodyLarge?.copyWith(
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        child: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (_, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilledButton.tonal(
                    onPressed: () async {
                      _ruleAction =
                          await globalState.showCommonDialog<RuleAction>(
                            child: OptionsDialog<RuleAction>(
                              title: context.l10n.ruleName,
                              options: RuleAction.values,
                              textBuilder: (item) => item.value,
                              value: _ruleAction,
                            ),
                          ) ??
                          _ruleAction;
                      setState(() {});
                    },
                    child: Text(_ruleAction.name),
                  ),
                  SizedBox(height: 24),
                  _ruleAction == RuleAction.RULE_SET
                      ? FormField(
                          validator: (_) {
                            if (_ruleProviderController.text.isEmpty) {
                              return context.l10n.emptyTip(
                                context.l10n.ruleProviders,
                              );
                            }
                            return null;
                          },
                          builder: (field) {
                            if (globalState.isAndroidTV) {
                              return OutlinedButton(
                                style: _tvPickerStyle,
                                onPressed: () async {
                                  final selected = await globalState
                                      .showCommonDialog<String>(
                                        child: OptionsDialog<String>(
                                          title: context.l10n.ruleProviders,
                                          options: _ruleProviderItems
                                              .map((e) => e.value)
                                              .toList(),
                                          textBuilder: (item) => item,
                                          value: _ruleProviderController.text,
                                        ),
                                      );
                                  if (selected != null) {
                                    setState(() {
                                      _ruleProviderController.text = selected;
                                    });
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _ruleProviderController.text.isEmpty
                                          ? context.l10n.ruleProviders
                                          : _ruleProviderController.text,
                                      style: context.textTheme.bodyLarge,
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              );
                            }
                            return DropdownMenu<String>(
                              expandedInsets: EdgeInsets.zero,
                              controller: _ruleProviderController,
                              label: Text(context.l10n.ruleProviders),
                              menuHeight: 250,
                              errorText: field.errorText,
                              dropdownMenuEntries: _ruleProviderItems,
                            );
                          },
                        )
                      : TextFormField(
                          controller: _contentController,
                          enabled: _ruleAction != RuleAction.MATCH,
                          minLines: 1,
                          maxLines: _ruleAction == RuleAction.PROCESS_NAME
                              ? 4
                              : 1,
                          textInputAction:
                              _ruleAction == RuleAction.PROCESS_NAME
                              ? TextInputAction.newline
                              : TextInputAction.next,
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            labelText: context.l10n.content,
                            helperText: _ruleAction == RuleAction.PROCESS_NAME
                                ? context.l10n.processNamesHint
                                : null,
                            helperMaxLines: 3,
                            errorMaxLines: 3,
                          ),
                          validator: (_) {
                            if (_ruleAction == RuleAction.MATCH) {
                              return null;
                            }
                            if (_contentController.text.isEmpty) {
                              return context.l10n.emptyTip(
                                context.l10n.content,
                              );
                            }
                            if (_ruleAction == RuleAction.PROCESS_NAME) {
                              try {
                                _buildRules();
                              } on FormatException {
                                return context.l10n.processNamesInvalid;
                              }
                            }
                            return null;
                          },
                        ),
                  SizedBox(height: 24),
                  _ruleAction == RuleAction.SUB_RULE
                      ? FormField(
                          validator: (_) {
                            if (_subRuleController.text.isEmpty) {
                              return context.l10n.emptyTip(
                                context.l10n.subRule,
                              );
                            }
                            return null;
                          },
                          builder: (filed) {
                            if (globalState.isAndroidTV) {
                              return OutlinedButton(
                                style: _tvPickerStyle,
                                onPressed: () async {
                                  final selected = await globalState
                                      .showCommonDialog<String>(
                                        child: OptionsDialog<String>(
                                          title: context.l10n.subRule,
                                          options: _subRuleItems
                                              .map((e) => e.value)
                                              .toList(),
                                          textBuilder: (item) => item,
                                          value: _subRuleController.text,
                                        ),
                                      );
                                  if (selected != null) {
                                    setState(() {
                                      _subRuleController.text = selected;
                                    });
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _subRuleController.text.isEmpty
                                          ? context.l10n.subRule
                                          : _subRuleController.text,
                                      style: context.textTheme.bodyLarge,
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              );
                            }
                            return DropdownMenu<String>(
                              width: 200,
                              enableFilter: false,
                              enableSearch: false,
                              controller: _subRuleController,
                              label: Text(context.l10n.subRule),
                              menuHeight: 250,
                              errorText: filed.errorText,
                              dropdownMenuEntries: _subRuleItems,
                            );
                          },
                        )
                      : FormField<String>(
                          validator: (_) {
                            if (_ruleTargetController.text.isEmpty) {
                              return context.l10n.emptyTip(
                                context.l10n.ruleTarget,
                              );
                            }
                            return null;
                          },
                          builder: (filed) {
                            if (globalState.isAndroidTV) {
                              return OutlinedButton(
                                style: _tvPickerStyle,
                                onPressed: () async {
                                  final selected = await globalState
                                      .showCommonDialog<String>(
                                        child: OptionsDialog<String>(
                                          title: context.l10n.ruleTarget,
                                          options: targetItems
                                              .map((e) => e.value)
                                              .toList(),
                                          textBuilder: (item) => item,
                                          value: _ruleTargetController.text,
                                        ),
                                      );
                                  if (selected != null) {
                                    setState(() {
                                      _ruleTargetController.text = selected;
                                    });
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _ruleTargetController.text.isEmpty
                                          ? context.l10n.ruleTarget
                                          : _ruleTargetController.text,
                                      style: context.textTheme.bodyLarge,
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              );
                            }
                            return DropdownMenu<String>(
                              controller: _ruleTargetController,
                              label: Text(context.l10n.ruleTarget),
                              width: 200,
                              menuHeight: 250,
                              enableFilter: false,
                              enableSearch: false,
                              dropdownMenuEntries: targetItems,
                              errorText: filed.errorText,
                            );
                          },
                        ),
                  if (_ruleAction.hasParams) ...[
                    SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      children: [
                        CommonCard(
                          radius: FluxoraRadius.sm,
                          isSelected: _src,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Text(
                              context.l10n.sourceIp,
                              style: context.textTheme.bodyMedium,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _src = !_src;
                            });
                          },
                        ),
                        CommonCard(
                          radius: FluxoraRadius.sm,
                          isSelected: _noResolve,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Text(
                              context.l10n.noResolve,
                              style: context.textTheme.bodyMedium,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _noResolve = !_noResolve;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
