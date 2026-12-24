import 'package:dio/dio.dart' show CancelToken;
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/services.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/network_environment/network_environment_page.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ip_reputation_result.dart';

class ConnectionIpLabel extends StatelessWidget {
  const ConnectionIpLabel({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<NetworkDetectionState>(
        valueListenable: detectionState.state,
        builder: (context, state, _) {
          // Keep the last successful result visible while a refresh is in
          // flight. A new result replaces it atomically in DetectionState.
          final info = state.ipInfo;
          final country = info?.flagCountryCode;
          final text = info?.ip ?? '—';
          return Tooltip(
            message: info == null ? context.l10n.connectionAwaitingCheck : text,
            child: TextButton(
              key: const ValueKey('connection-ip'),
              onPressed: onTap,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (country != null) ...[
                    Text(
                      utils.countryCodeToEmoji(country),
                      semanticsLabel: info?.country ?? country,
                      style: TextStyle(
                        fontFamily: FontFamily.twEmoji.value,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

class NetworkDetectionActions extends ConsumerStatefulWidget {
  const NetworkDetectionActions({super.key});
  @override
  ConsumerState<NetworkDetectionActions> createState() =>
      _NetworkDetectionActionsState();
}

class _NetworkDetectionActionsState
    extends ConsumerState<NetworkDetectionActions> {
  void _showSettings() {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    globalState.showCommonDialog(
      child: CommonDialog(
        title: appLocalizations.networkDetection,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.sync),
              title: Text(appLocalizations.manualRefreshIp),
              onTap: () {
                Navigator.of(context, rootNavigator: true).pop();
                detectionState.manualRefresh();
              },
            ),
            if (isZh)
              ListTile(
                leading: Icon(Icons.public),
                title: Text(appLocalizations.switchToDomesticIp),
                onTap: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  detectionState.switchToDomesticIp();
                },
              ),
            ListTile(
              leading: const Icon(Icons.timeline_outlined),
              title: Text(context.l10n.r28Title),
              onTap: () {
                final navigator = Navigator.of(context, rootNavigator: true);
                navigator.pop();
                navigator.push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(context.l10n.r28Title)),
                      body: const SafeArea(child: NetworkEnvironmentPage()),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.security),
              title: Text(appLocalizations.ipPrivacyProtection),
              onTap: () {
                Navigator.of(context, rootNavigator: true).pop();
                detectionState.toggleIpPrivacy();
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: Text(appLocalizations.networkDetectionUrl),
              subtitle: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  ref.read(
                    appSettingProvider.select(
                      (state) => state.networkDetectionUrl,
                    ),
                  ),
                ),
              ),
              onTap: () async {
                Navigator.of(context, rootNavigator: true).pop();
                await globalState.showCommonDialog(
                  child: const _NetworkDetectionUrlDialog(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.networkDetection,
    onPressed: _showSettings,
    icon: const Icon(Icons.tune_rounded),
  );
}

class NetworkIpInfoDialog extends ConsumerWidget {
  const NetworkIpInfoDialog({super.key, required this.info});
  final IpInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ValueListenableBuilder(
    valueListenable: detectionState.state,
    builder: (context, _, _) => _buildInfo(context, ref),
  );

  Widget _buildInfo(BuildContext context, WidgetRef ref) {
    final visibleIp = detectionState.isIpMasked ? '*** *** *** ***' : info.ip;
    final fields = ref.watch(
      appSettingProvider.select((settings) => settings.networkInfoFields),
    );
    final country = (info.country?.isNotEmpty ?? false)
        ? info.country!
        : info.countryCode;
    final facts = <(String, String)>[
      if (fields.contains('country') &&
          (country.isNotEmpty || (info.continent?.isNotEmpty ?? false)))
        (
          appLocalizations.countryOrRegion,
          [
            country,
            info.continent,
          ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
        ),
      if (fields.contains('region') &&
          ((info.province?.isNotEmpty ?? false) ||
              (info.city?.isNotEmpty ?? false)))
        (
          appLocalizations.provinceAndCity,
          [
            info.province,
            if (info.city != info.province) info.city,
          ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
        ),
      if (fields.contains('isp') && (info.isp?.isNotEmpty ?? false))
        (appLocalizations.isp, info.isp!),
      if (fields.contains('asn') &&
          ((info.asn?.isNotEmpty ?? false) ||
              ((info.asName?.isNotEmpty ?? false) &&
                  info.asName != info.isp &&
                  info.asName != info.asDomain)))
        (
          appLocalizations.operatorOrAsn,
          [
            if (info.asName != info.isp && info.asName != info.asDomain)
              info.asName,
            info.asn,
          ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
        ),
      if (fields.contains('domain') && (info.asDomain?.isNotEmpty ?? false))
        (appLocalizations.domain, info.asDomain!),
    ];
    return CommonDialog(
      title: appLocalizations.moreIpInfo,
      maxWidth: 600,
      padding: const EdgeInsets.symmetric(
        horizontal: FluxoraSpacing.xl,
        vertical: FluxoraSpacing.lg,
      ),
      actions: [
        TextButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const _NetworkInfoFieldsDialog(),
          ),
          icon: const Icon(Icons.tune_rounded, size: 18),
          label: Text(appLocalizations.ipInfoFieldsTitle),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FluxoraSpacing.md,
        children: [
          FluxoraCard(
            filled: true,
            padding: const EdgeInsets.all(FluxoraSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DialogSectionTitle(
                        appLocalizations.ipAddress,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    IconButton(
                      tooltip: appLocalizations.viewDetailedIpData,
                      icon: const Icon(Icons.open_in_new_rounded, size: 20),
                      onPressed: () {
                        Navigator.of(context).pop();
                        globalState.openUrl('https://www.ip2location.com/demo');
                      },
                    ),
                  ],
                ),
                SelectableText(
                  visibleIp,
                  style: context.textTheme.bodyLarge?.toJetBrainsMono,
                ),
              ],
            ),
          ),
          if (facts.isNotEmpty)
            FluxoraCard(
              filled: true,
              padding: const EdgeInsets.all(FluxoraSpacing.lg),
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final columns =
                      constraints.maxWidth >= 420 &&
                          MediaQuery.textScalerOf(context).scale(14) <= 18
                      ? 2
                      : 1;
                  return Wrap(
                    spacing: FluxoraSpacing.lg,
                    runSpacing: FluxoraSpacing.lg,
                    children: [
                      for (final (label, value) in facts)
                        SizedBox(
                          width:
                              (constraints.maxWidth -
                                  FluxoraSpacing.lg * (columns - 1)) /
                              columns,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: FluxoraSpacing.xs),
                              SelectableText(
                                value,
                                style: context.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          if (info.ip.isNotEmpty && !detectionState.isIpMasked)
            _IpRiskSection(ip: info.ip),
        ],
      ),
    );
  }
}

class _NetworkInfoFieldsDialog extends ConsumerWidget {
  const _NetworkInfoFieldsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      appSettingProvider.select((settings) => settings.networkInfoFields),
    );
    final labels = {
      'country': context.l10n.countryOrRegion,
      'region': context.l10n.provinceAndCity,
      'isp': context.l10n.isp,
      'asn': context.l10n.operatorOrAsn,
      'domain': context.l10n.domain,
    };
    void save(Set<String> fields) => ref
        .read(appSettingProvider.notifier)
        .updateState(
          (settings) => settings.copyWith(networkInfoFields: fields),
        );
    return CommonDialog(
      title: context.l10n.ipInfoFieldsTitle,
      actions: [
        TextButton(
          onPressed: () => save(defaultAppSettingProps.networkInfoFields),
          child: Text(context.l10n.reset),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in labels.entries)
            CheckboxListTile(
              key: ValueKey('ip-info-field-${entry.key}'),
              contentPadding: EdgeInsets.zero,
              title: Text(entry.value),
              value: selected.contains(entry.key),
              onChanged: (value) {
                final fields = {...selected};
                value == true
                    ? fields.add(entry.key)
                    : fields.remove(entry.key);
                save(fields);
              },
            ),
        ],
      ),
    );
  }
}

class _NetworkDetectionUrlDialog extends ConsumerWidget {
  const _NetworkDetectionUrlDialog();

  @override
  Widget build(BuildContext context, ref) {
    final currentUrl = ref.watch(
      appSettingProvider.select((state) => state.networkDetectionUrl),
    );
    final isPresetUrl = presetNetworkDetectionUrls.contains(currentUrl);

    return CommonDialog(
      title: context.l10n.networkDetectionUrl,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...presetNetworkDetectionUrls.map((url) {
            final isSelected = currentUrl == url;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(networkDetectionUrl: url),
                      );
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pop();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 21,
                        color: isSelected
                            ? context.colorScheme.primary
                            : context.colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.6,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: isSelected
                            ? SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(
                                  url,
                                  style: context.textTheme.bodyMedium,
                                ),
                              )
                            : Text(
                                url,
                                style: context.textTheme.bodyMedium,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          // Custom URL option
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final notifier = ref.read(appSettingProvider.notifier);
                Navigator.of(context, rootNavigator: true).pop();
                final customUrl = await globalState.showCommonDialog<String>(
                  child: InputDialog(
                    title: context.l10n.customUrl,
                    value: isPresetUrl ? '' : currentUrl,
                    resetValue: defaultNetworkDetectionUrl,
                    validator: (String? inputValue) {
                      if (inputValue == null || inputValue.isEmpty) {
                        return context.l10n.emptyTip(
                          context.l10n.networkDetectionUrl,
                        );
                      }
                      if (!inputValue.isUrl) {
                        return context.l10n.urlTip(
                          context.l10n.networkDetectionUrl,
                        );
                      }
                      return null;
                    },
                  ),
                );

                if (customUrl != null) {
                  notifier.updateState(
                    (state) => state.copyWith(networkDetectionUrl: customUrl),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      !isPresetUrl
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 21,
                      color: !isPresetUrl
                          ? context.colorScheme.primary
                          : context.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.6,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.customUrl,
                        style: context.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// item 6 — pick which IP-reputation rows the detail view shows.
///
/// A flat checkbox list rather than the shared `OptionsDialog`, which is
/// single-select and would need a different return contract. Saving an empty
/// selection preserves the existing default of showing all fields.
class _IpRiskFieldsDialog extends StatefulWidget {
  const _IpRiskFieldsDialog({required this.selected});

  final Set<String> selected;

  @override
  State<_IpRiskFieldsDialog> createState() => _IpRiskFieldsDialogState();
}

class _IpRiskFieldsDialogState extends State<_IpRiskFieldsDialog> {
  late final Set<String> _selected = Set<String>.of(widget.selected);

  static String _label(String id) => switch (id) {
    IpReputationFieldIds.markers => appLocalizations.fieldMarkers,
    IpReputationFieldIds.score => appLocalizations.fieldScore,
    IpReputationFieldIds.scenarios => appLocalizations.fieldScenarios,
    IpReputationFieldIds.nativeType => appLocalizations.fieldNativeType,
    IpReputationFieldIds.usageType => appLocalizations.fieldUsageType,
    IpReputationFieldIds.asn => appLocalizations.fieldAsn,
    IpReputationFieldIds.abuse => appLocalizations.fieldAbuse,
    IpReputationFieldIds.blocklists => appLocalizations.fieldBlocklists,
    IpReputationFieldIds.unknownNotes => appLocalizations.fieldUnknownNotes,
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: context.l10n.ipRiskFieldsTitle,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(context.l10n.save),
        ),
      ],
      child: Column(
        children: [
          for (final id in IpReputationFieldIds.all)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: _selected.contains(id),
              title: Text(_label(id)),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selected.add(id);
                  } else {
                    _selected.remove(id);
                  }
                });
              },
            ),
        ],
      ),
    );
  }
}

class _IpRiskSection extends ConsumerStatefulWidget {
  const _IpRiskSection({required this.ip});

  final String ip;

  @override
  ConsumerState<_IpRiskSection> createState() => _IpRiskSectionState();
}

class _IpRiskSectionState extends ConsumerState<_IpRiskSection> {
  static final IpReputationService _service = IpReputationService();
  IpReputation? _report;
  bool _loading = false;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    // Only fires for users who already opted in.
    if (ref.read(appSettingProvider).ipReputationEnabled) {
      _query();
    }
  }

  Future<void> _query() async {
    _cancelToken?.cancel();
    final token = _cancelToken = CancelToken();
    setState(() => _loading = true);
    final report = await _service.lookup(widget.ip, cancelToken: token);
    if (!mounted || _cancelToken != token) return;
    setState(() {
      _report = report;
      _loading = false;
    });
  }

  @override
  void didUpdateWidget(covariant _IpRiskSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ip == widget.ip) return;
    _cancelToken?.cancel();
    _cancelToken = null;
    _loading = false;
    _report = null;
    if (ref.read(appSettingProvider).ipReputationEnabled) _query();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  void _setEnabled(bool value) {
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(ipReputationEnabled: value));
    if (value) {
      _query();
    } else {
      // Turning it off drops the result rather than leaving it on screen.
      _cancelToken?.cancel();
      _cancelToken = null;
      setState(() {
        _report = null;
        _loading = false;
      });
    }
  }

  /// Cancel keeps the saved selection; an empty set retains the existing default.
  Future<void> _pickFields() async {
    final current = resolveIpReputationFields(
      ref.read(appSettingProvider).ipReputationFields,
    );
    final next = await globalState.showCommonDialog<Set<String>>(
      child: _IpRiskFieldsDialog(selected: current),
    );
    if (next == null) return;
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(ipReputationFields: next));
  }

  @override
  Widget build(BuildContext context) {
    final fields = resolveIpReputationFields(
      ref.watch(appSettingProvider.select((s) => s.ipReputationFields)),
    );
    final enabled = ref.watch(
      appSettingProvider.select((s) => s.ipReputationEnabled),
    );
    final report = _report;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FluxoraSpacing.md,
      children: [
        FluxoraCard(
          filled: true,
          padding: const EdgeInsets.all(FluxoraSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: context.colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: FluxoraSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: DialogSectionTitle(
                        context.l10n.ipRiskIntel,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (enabled)
                    IconButton(
                      onPressed: _pickFields,
                      tooltip: context.l10n.ipRiskFieldsTitle,
                      icon: const Icon(Icons.tune_rounded, size: 20),
                    ),
                  Semantics(
                    label: context.l10n.ipRiskEnable,
                    child: Switch.adaptive(
                      value: enabled,
                      onChanged: _setEnabled,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FluxoraSpacing.sm),
              Text(
                context.l10n.ipRiskPrivacyNote,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (enabled && _loading)
          Padding(
            padding: const EdgeInsets.all(FluxoraSpacing.lg),
            child: Center(
              child: FluxoraMotion.ofContext(context).reduceMotion
                  ? const Icon(Icons.hourglass_top_rounded)
                  : const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
            ),
          )
        else if (enabled && report != null)
          IpReputationResult(
            report: report,
            fields: fields,
            onRetry: _query,
            onOpenReport: report.reportUrl == null
                ? null
                : () => globalState.openUrl(report.reportUrl!),
          ),
      ],
    );
  }
}
