import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';

String configReviewTitle(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'zh'
    ? '配置检查与差异'
    : 'Config review';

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
    candidate['dns'] = settings.patchClashConfig.dns.toJson();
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
              label: Localizations.localeOf(context).languageCode == 'zh'
                  ? '正在检查配置'
                  : 'Reviewing configuration',
              child: const CircularProgressIndicator(),
            ),
          );
        }
        if (!snapshot.hasData) {
          final zh = Localizations.localeOf(context).languageCode == 'zh';
          return SingleChildScrollView(
            child: FluxoraEmptyState(
              icon: Icons.error_outline,
              iconColor: context.colorScheme.error,
              title: zh ? '无法读取已保存配置' : 'Cannot read saved configuration',
              description: zh
                  ? '请检查文件是否存在、可读且不超过 16 MiB。'
                  : 'Check that the file exists, is readable and is no larger than 16 MiB.',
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

  String tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;
  String categoryName(ConfigDiffCategory category) => switch (category) {
    ConfigDiffCategory.nodes => tr('节点与 Provider', 'Nodes and providers'),
    ConfigDiffCategory.groups => tr('代理组', 'Groups'),
    ConfigDiffCategory.members => tr('成员引用', 'Members'),
    ConfigDiffCategory.rules => appLocalizations.rule,
    ConfigDiffCategory.dns => 'DNS',
    ConfigDiffCategory.overrides => appLocalizations.override,
    ConfigDiffCategory.other => tr('其他设置', 'Other settings'),
  };
  String kindName(ConfigDiffKind kind) => switch (kind) {
    ConfigDiffKind.added => tr('添加', 'Added'),
    ConfigDiffKind.removed => tr('删除', 'Removed'),
    ConfigDiffKind.modified => tr('修改', 'Modified'),
    ConfigDiffKind.reordered => tr('顺序变化', 'Reordered'),
    ConfigDiffKind.formatOnly => tr('仅格式变化', 'Formatting only'),
  };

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
                                    tr(
                                      '仅预览，尚未应用',
                                      'Preview only · not applied',
                                    ),
                                    style: context.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.isDraft
                                  ? tr(
                                      '当前已保存原始配置 → 编辑器草稿。尚未执行覆写与运行期校验。',
                                      'Saved raw configuration → editor draft. Overrides and runtime validation have not run.',
                                    )
                                  : tr(
                                      '已保存原始配置 → 本地覆写候选。已纳入节点、规则及启用的 DNS 等覆写；脚本、聚合和平台补丁未执行。',
                                      'Saved raw configuration → local override candidate. Includes node, rule and enabled DNS overrides; scripts, aggregation and platform patches have not run.',
                                    ),
                              style: context.textTheme.bodySmall,
                            ),
                            if (data.sourceIsAggregate)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  tr(
                                    '原始版本来自聚合的基础订阅；完整聚合结果未知。',
                                    'The source is the aggregate base subscription; the complete aggregate output is unknown.',
                                  ),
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
                            (0, tr('已保存原始配置', 'Saved raw')),
                            (
                              1,
                              data.isDraft
                                  ? tr('编辑器草稿', 'Editor draft')
                                  : tr(
                                      '覆写候选（部分）',
                                      'Override candidate (partial)',
                                    ),
                            ),
                            (2, tr('差异', 'Changes')),
                          ])
                            ChoiceChip(
                              label: Text(label),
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
                              labelText: tr('分类', 'Category'),
                              border: const OutlineInputBorder(),
                            ),
                            isExpanded: true,
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(tr('全部', 'All')),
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
                            ? tr(
                                '配置无法解析，不能计算可靠差异。',
                                'A config could not be parsed; a reliable diff is unavailable.',
                              )
                            : diff.formatOnly
                            ? tr(
                                '仅格式、注释或键顺序变化，解析后的内容相同。',
                                'Only formatting, comments or mapping key order changed; parsed content is identical.',
                              )
                            : tr('没有变化', 'No changes'),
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
                              tr(
                                '显示更多（${count - visible}）',
                                'Show more (${count - visible})',
                              ),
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
                                  tr(
                                    '结果已达到显示上限；检查仍覆盖整份配置。',
                                    'The display limit was reached; checks still covered the full configuration.',
                                  ),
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

  Widget _reportSummary(ConfigPreflightResult report) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: FluxoraSpacing.sm,
    children: [
      Text(
        '${report.hasErrors ? tr('发现错误', 'Errors found') : tr('未发现确定错误', 'No confirmed errors')} · ${report.totalIssues} ${tr('项', 'items')}',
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
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: FluxoraSpacing.xs,
                children: [
                  Icon(
                    _severityStyle(severity).$1,
                    color: _severityStyle(severity).$2,
                    size: 18,
                  ),
                  Text(
                    '${severity.name.toUpperCase()} ${severity == ConfigIssueSeverity.error ? report.errorCount : report.issues.where((issue) => issue.severity == severity).length}${report.truncated && severity != ConfigIssueSeverity.error ? '+' : ''}',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: _severityStyle(severity).$2,
                    ),
                  ),
                ],
              ),
        ],
      ),
    ],
  );

  Widget _issueTile(ConfigPreflightIssue issue) {
    final translated = _issueChinese[issue.code];
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final reason = zh && translated != null ? translated.$1 : issue.message;
    final advice = zh && translated != null ? translated.$2 : issue.suggestion;
    final (icon, color) = _severityStyle(issue.severity);
    final position = issue.line == null
        ? ''
        : ' · ${tr('行', 'line')} ${issue.line}:${issue.column ?? 1}';
    return FluxoraCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FluxoraSpacing.xs,
          children: [
            Row(
              spacing: FluxoraSpacing.xs,
              children: [
                Icon(icon, color: color, size: 18),
                Flexible(
                  child: Text(
                    issue.severity.name.toUpperCase(),
                    style: context.textTheme.labelMedium?.copyWith(
                      color: color,
                    ),
                  ),
                ),
              ],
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
          Align(alignment: Alignment.centerLeft, child: SelectableText(advice)),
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
        '${categoryName(entry.category)}${entry.secretChanged ? tr(' · 敏感字段已变更（已隐藏）', ' · Secret changed (hidden)') : ''}${entry.orderMayAffectBehavior ? tr(' · 顺序可能影响行为', ' · Order may affect behavior') : ''}',
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        if (entry.before != null) _value(tr('当前', 'Current'), entry.before!),
        if (entry.after != null) _value(tr('候选', 'Candidate'), entry.after!),
      ],
    ),
  );

  Widget _value(String label, String value) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SelectableText(
        '$label\n$value',
        style: context.textTheme.bodySmall,
      ),
    ),
  );
}

const _issueChinese = <String, (String, String)>{
  'script_reference_unknown': ('目标可能由已启用的脚本生成，本次未执行脚本。', '检查脚本输出后再确认引用是否有效。'),
  'encrypted_input': ('配置已加密，本次未解密检查。', '备份时保留解密密钥；结构检查需要解密后的候选。'),
  'empty_config': ('配置内容为空。', '应用前确认这是预期状态。'),
  'input_limit': ('配置超过 16 MiB 检查上限。', '拆分或缩小配置后再检查。'),
  'root_mapping': ('配置根节点必须是文本键的映射。', '使用 YAML 映射或 JSON 对象。'),
  'syntax': ('YAML 或 JSON 语法无法解析。', '检查缩进、引号、括号及重复字段。'),
  'unsupported_document': ('配置包含不支持或循环引用的数据。', '使用普通映射、列表和标量，移除循环别名。'),
  'list_type': ('该字段必须是列表。', '改为 YAML 列表，或移除可选字段。'),
  'mapping_type': ('该字段必须是映射。', '使用带名称和设置的条目。'),
  'entry_mapping': ('条目必须是映射。', '填写名称、类型和相应设置。'),
  'required_text': ('缺少必填文本字段。', '填写非空文本。'),
  'duplicate_name': ('节点或组的名称重复。', '使用唯一名称，并同步更新引用。'),
  'builtin_name': ('名称与内置策略重叠。', '使用不同名称，避免引用产生歧义。'),
  'provider_mapping': ('Provider 必须是映射。', '填写类型和来源。'),
  'provider_unloaded': (
    '未加载 Provider 内容，运行时节点未知。',
    '检查 Provider 内容；本次检查不会下载它。',
  ),
  'reference_type': ('策略引用必须是非空文本。', '选择已有节点、组或内置策略。'),
  'self_reference': ('策略引用了自身。', '移除自引用。'),
  'missing_reference': ('找不到引用的节点或组。', '检查名称拼写或补充目标。'),
  'provider_reference_unknown': (
    '本地没有该目标，它可能来自 Provider。',
    '检查名称与 Provider 内容，暂不能判定失效。',
  ),
  'port_range': ('端口必须是 1 到 65535 的整数。', '填写有效端口。'),
  'tls_verification_disabled': ('TLS 证书校验已关闭。', '服务端支持时开启证书校验。'),
  'missing_provider': ('引用的代理 Provider 未定义。', '补充 Provider 定义或移除此引用。'),
  'group_type_unknown': ('本地检查尚不支持该代理组类型。', '确认当前 Core 支持此类型。'),
  'empty_group': ('代理组没有成员来源。', '添加节点、组或 Provider。'),
  'dynamic_members': ('最终成员依赖运行时展开与过滤。', '在明确应用后检查实际成员。'),
  'relay_provider': ('Provider 更新可能改变链式组跳数和顺序。', '使用前核对实际链路。'),
  'reference_cycle': ('节点、组或子规则引用形成循环。', '移除一条循环引用。'),
  'rule_type': ('规则必须是非空文本。', '填写规则动作、匹配内容和目标。'),
  'rule_action_unknown': ('本地解析器无法识别此规则动作。', '确认 Core 支持；没有推测其目标。'),
  'missing_sub_rule': ('引用的子规则未定义。', '补充子规则或修正引用。'),
  'rule_value': ('规则缺少匹配内容。', '填写域名、网段、条件或 Provider。'),
  'missing_rule_provider': ('引用的规则 Provider 未定义。', '补充 Provider 定义或修正引用。'),
  'sub_rule_list': ('子规则必须包含规则列表。', '将该值改为规则列表。'),
  'rule_alias_conflict': ('新旧规则字段同时存在。', '保留一个 rules 字段，明确规则来源。'),
  'dns_enable_type': ('DNS 开关必须是布尔值。', '使用不带引号的 true 或 false。'),
  'dns_list_entry': ('DNS 列表成员必须是非空文本。', '检查解析器地址或过滤条目。'),
  'dns_nameserver_empty': ('DNS 已启用但没有明确的解析器。', '应用前检查 DNS 覆写和 Core 默认行为。'),
  'lan_without_auth': ('允许局域网连接，但未配置代理认证。', '检查监听地址与认证设置。'),
  'script_not_executed': ('存在启用的脚本，本次未执行。', '当前候选不完整，脚本最终输出尚未验证。'),
  'effective_config_partial': ('候选不包含运行时、聚合或平台补丁。', '单独核对这些设置；这不是最终 Core 配置。'),
  'runtime_not_verified': (
    '只读预检不能证明运行时成功。',
    '由你明确应用后，再验证实际 Core 和 Provider 行为。',
  ),
};
