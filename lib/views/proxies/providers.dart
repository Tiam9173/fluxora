import 'dart:io';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/services/provider_updates.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _providerUpdates = ProviderUpdates(clashCore);

/// Resource and proxy views share the same per-source update queue.
Future<void> updateExternalProviders(
  WidgetRef ref,
  BuildContext context, {
  String? type,
}) => _updateProviders(
  ref
      .read(providersProvider)
      .where(
        (s) =>
            (type == null || s.type == type) &&
            (s.vehicleType == 'HTTP' || s.vehicleType == 'File'),
      ),
);

Future<void> _updateProviders(
  Iterable<ExternalProvider> sources, {
  bool pickFile = false,
}) async {
  final controller = globalState.appController;
  final generation = controller.delayConfigGeneration;
  final profileId = globalState.config.currentProfileId;
  bool isCurrent() =>
      !globalState.isExiting &&
      controller.context.mounted &&
      identical(controller, globalState.appController) &&
      generation == controller.delayConfigGeneration &&
      profileId == globalState.config.currentProfileId;

  List<int>? bytes;
  String? filename;
  if (pickFile) {
    if (sources.single.type != 'Proxy') {
      globalState.showNotifier(appLocalizations.providerImportUnsupported);
      return;
    }
    try {
      final file = await picker.pickerFile();
      if (file == null || !isCurrent()) return;
      filename = file.name;
      bytes = file.bytes;
      if (bytes == null) {
        globalState.showNotifier(appLocalizations.providerImportUnsupported);
        return;
      }
    } catch (_) {
      if (isCurrent()) globalState.showNotifier(appLocalizations.syncFailed);
      return;
    }
  }

  final errors = <String>[];
  final confirmed = <String>{};
  await Future.wait(
    sources.map((source) async {
      if (source.isUpdating && !pickFile || !isCurrent()) return;
      final busy = source.copyWith(isUpdating: true);
      controller.setProvider(busy);
      try {
        final current = await _providerUpdates.run(
          source,
          isCurrent: isCurrent,
          upload: bytes,
          filename: filename,
        );
        if (!isCurrent()) return;
        controller.setProvider(current);
        confirmed.add(current.type);
      } on ProviderUpdateError catch (error) {
        if (!isCurrent()) return;
        // A provider callback can already have published a newer snapshot.
        if (globalState.appState.providers.any((p) => identical(p, busy))) {
          controller.setProvider(source.copyWith(isUpdating: false));
        }
        final message = switch (error) {
          ProviderUpdateError.unsupported =>
            appLocalizations.providerImportUnsupported,
          ProviderUpdateError.rejected => appLocalizations.syncFailed,
          ProviderUpdateError.unverified =>
            appLocalizations.providerImportUnverified,
          ProviderUpdateError.interrupted =>
            appLocalizations.providerImportInterrupted,
        };
        errors.add('${redactDiagnosticText(source.name)}: $message');
      }
    }),
  );

  if (!isCurrent()) return;
  if (confirmed.isNotEmpty) controller.updateGroupsDebounce();
  if (confirmed.contains('Rule')) {
    controller.applyProfileDebounce(silence: true);
  }
  if (errors.isNotEmpty) {
    globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: errors.join('\n')),
      cancelable: false,
    );
  } else if (pickFile && confirmed.isNotEmpty) {
    globalState.showNotifier(appLocalizations.success);
  }
}

/// The provider list on its own, without a scaffold.
///
/// item 6 (Bettbox 1.19.4) — the resources page hosts this directly so a user
/// with providers lands on them first. `ProvidersView` wraps it for the
/// sheet-based entry point, which is why the list and the scaffold are separate.
class ProvidersBody extends ConsumerStatefulWidget {
  const ProvidersBody({super.key});

  @override
  ConsumerState<ProvidersBody> createState() => _ProvidersBodyState();
}

class _ProvidersBodyState extends ConsumerState<ProvidersBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      globalState.appController.updateProviders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(providersProvider);
    final proxyProviders = providers
        .where((item) => item.type == 'Proxy')
        .toList();
    final ruleProviders = providers
        .where((item) => item.type == 'Rule')
        .toList();
    final sections =
        <
          ({
            String title,
            List<ExternalProvider> providers,
            VoidCallback onSync,
          })
        >[
          if (proxyProviders.isNotEmpty)
            (
              title: context.l10n.proxyProviders,
              providers: proxyProviders,
              onSync: () =>
                  updateExternalProviders(ref, context, type: 'Proxy'),
            ),
          if (ruleProviders.isNotEmpty)
            (
              title: context.l10n.ruleProviders,
              providers: ruleProviders,
              onSync: () => updateExternalProviders(ref, context, type: 'Rule'),
            ),
        ];

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final itemCount = sections.fold<int>(
      0,
      (sum, section) => sum + 1 + section.providers.length,
    );
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 24 + bottomPadding, top: 12),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        var current = 0;
        for (final section in sections) {
          if (index == current) {
            return ListHeader(
              title: section.title,
              padding: current == 0
                  ? const EdgeInsets.only(left: 16, right: 8, top: 4, bottom: 8)
                  : null,
              actions: [
                IconButton(
                  onPressed: section.onSync,
                  tooltip: context.l10n.update,
                  icon: const Icon(Icons.sync),
                  iconSize: 20,
                  splashRadius: 20,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            );
          }
          current++;
          if (index < current + section.providers.length) {
            final providerIndex = index - current;
            final provider = section.providers[providerIndex];
            return ContinuousListItem(
              index: providerIndex,
              count: section.providers.length,
              child: ProviderItem(
                key: ValueKey(provider.name),
                provider: provider,
              ),
            );
          }
          current += section.providers.length;
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class ProvidersView extends ConsumerStatefulWidget {
  final SheetType type;

  const ProvidersView({super.key, required this.type});

  @override
  ConsumerState<ProvidersView> createState() => _ProvidersViewState();
}

class _ProvidersViewState extends ConsumerState<ProvidersView> {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AdaptiveSheetScaffold(
        actions: [
          IconButton(
            onPressed: () => updateExternalProviders(ref, context),
            tooltip: context.l10n.update,
            icon: const Icon(Icons.sync),
          ),
        ],
        type: widget.type,
        // The list itself lives in ProvidersBody, which also triggers the
        // post-frame refresh — so this class no longer needs its own initState.
        body: const ProvidersBody(),
        title: context.l10n.providers,
      ),
    );
  }
}

class ProviderItem extends StatelessWidget {
  final ExternalProvider provider;

  const ProviderItem({super.key, required this.provider});

  Future<void> _handleViewProviderContent(BuildContext context) async {
    await globalState.appController.safeRun(
      () async {
        final path = provider.path;
        String content = '';
        if (path != null && path.isNotEmpty && !path.endsWith('.mrs')) {
          final file = File(path);
          if (await file.exists()) {
            try {
              content = await file.readAsString();
            } catch (_) {}
          }
        }
        if (content.isEmpty) {
          content = await clashCore.parseExternalProviderContent(provider.name);
        }
        if (!context.mounted) return;
        BaseNavigator.push(
          context,
          EditorPage(
            title: '${appLocalizations.view} - ${provider.name}',
            content: content,
            readOnly: true,
            simple: provider.type == 'Rule',
          ),
          maintainState: false,
        );
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    final subtitleText = provider.subscriptionInfo?.expireDesc;

    return Row(
      children: [
        Flexible(
          child: EmojiText(
            provider.name,
            style: context.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (subtitleText != null && subtitleText.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text('·', style: context.textTheme.labelMedium?.toLight),
          const SizedBox(width: 6),
          // P1: Flexible so a long expire descriptor ellipsises instead of
          // overflowing the row on a narrow phone.
          Flexible(
            child: Text(
              subtitleText,
              style: context.textTheme.labelMedium?.toLight,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  String _buildProviderDesc() {
    final updateTimeText = provider.updateAt.lastUpdateTimeDesc;
    final subInfo = provider.subscriptionInfo;
    final trafficText = _buildTrafficInfoText(subInfo);
    final count = provider.count;
    final countText = count == 0 ? null : '$count${appLocalizations.entries}';

    final parts = [
      if (trafficText != null && trafficText.isNotEmpty) trafficText,
      updateTimeText,
      ?countText,
    ];

    return parts.join(' · ');
  }

  String? _buildTrafficInfoText(SubscriptionInfo? subscriptionInfo) {
    if (subscriptionInfo == null) {
      return null;
    }
    final use = subscriptionInfo.upload + subscriptionInfo.download;
    final total = subscriptionInfo.total;
    if (use == 0 && total == 0) {
      return null;
    }
    if (total == 0) {
      final useShow = TrafficValue(value: use).show;
      return '$useShow / Unlimited';
    }
    final useShow = TrafficValue(value: use).show;
    final totalShow = TrafficValue(value: total).show;
    return '$useShow / $totalShow';
  }

  @override
  Widget build(BuildContext context) {
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: _buildTitleRow(context),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(_buildProviderDesc()),
          const SizedBox(height: 4),
          if (provider.subscriptionInfo != null)
            SubscriptionInfoView(subscriptionInfo: provider.subscriptionInfo),
          const SizedBox(height: 8),
          Wrap(
            runSpacing: 6,
            spacing: 12,
            runAlignment: WrapAlignment.center,
            children: [
              CommonChip(
                avatar: const Icon(Icons.upload),
                label: context.l10n.upload,
                onPressed: () => _updateProviders([provider], pickFile: true),
              ),
              CommonChip(
                avatar: const Icon(Icons.visibility),
                label: context.l10n.view,
                onPressed: () => _handleViewProviderContent(context),
              ),
              if (provider.vehicleType == 'HTTP')
                provider.isUpdating
                    ? SizedBox(
                        height: 30,
                        width: 30,
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: SyncedLoading(
                            size: 26,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      )
                    : CommonChip(
                        avatar: const Icon(Icons.sync),
                        label: context.l10n.sync,
                        onPressed: () => _updateProviders([provider]),
                      ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
