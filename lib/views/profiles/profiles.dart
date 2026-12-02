import 'dart:convert';
import 'dart:ui';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/edit_profile.dart';
import 'package:fluxora/views/profiles/override_profile.dart';
import 'package:fluxora/views/profiles/scripts.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'add_profile.dart';
import 'aggregate_view.dart';
import 'profile_nodes_view.dart';
import 'profile_chain_dialog.dart';
import 'profile_import_empty_state.dart';
import 'config_review.dart';

class ProfilesView extends ConsumerStatefulWidget {
  const ProfilesView({super.key});

  @override
  ConsumerState<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends ConsumerState<ProfilesView> {
  Function? applyConfigDebounce;

  /// item 6 — inline drag-to-reorder for the subscription grid.
  final _profilesGridKey = GlobalKey<SuperGridState>();

  /// Persist the order the user just dragged into place.
  ///
  /// `SuperGrid` reorders the same `GridItem` objects, and each carries a
  /// `ValueKey(profile.id)`, so the new order can be read back off the keys. Done
  /// in a post-frame callback because the drag that triggered this is still
  /// finishing when `onUpdate` fires.
  void _handleProfilesReordered() {
    final ordered = _profilesGridKey.currentState?.children;
    if (ordered == null) return;
    final byId = {
      for (final profile in globalState.config.profiles) profile.id: profile,
    };
    final next = <Profile>[];
    for (final item in ordered) {
      final id = item.key is ValueKey<String>
          ? (item.key! as ValueKey<String>).value
          : null;
      final profile = id == null ? null : byId[id];
      if (profile != null) next.add(profile);
    }
    // Bail out unless every item mapped back: a partial list would silently drop
    // subscriptions.
    if (next.length != ordered.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      globalState.appController.setProfiles(next);
    });
  }

  void _handleShowAddExtendPage() {
    showAddProfileSheet(context);
  }

  Future<void> _updateProfiles() async {
    final profiles = globalState.config.profiles;
    final messages = <String>[];
    final updateProfiles = profiles.map<Future>((profile) async {
      if (profile.type == ProfileType.file) return;
      globalState.appController.setProfile(profile.copyWith(isUpdating: true));
      try {
        await globalState.appController.updateProfile(profile);
      } on Object catch (e) {
        messages.add('${profile.label ?? profile.id}: ${e.formatError}\n');
        globalState.appController.setProfile(
          profile.copyWith(isUpdating: false),
        );
      }
    });
    await Future.wait(updateProfiles);
    if (messages.isNotEmpty) {
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(
          children: [for (final message in messages) TextSpan(text: message)],
        ),
        cancelable: false,
      );
    }
  }

  List<Widget> _buildActions({required bool hasProfiles}) {
    return [
      ..._buildProfileControls(hasProfiles: hasProfiles),
      if (hasProfiles)
        IconButton(
          onPressed: _updateProfiles,
          icon: const Icon(Icons.sync_rounded),
          tooltip: appLocalizations.syncAll,
        ),
      CommonPopupBox(
        targetBuilder: (open) => IconButton(
          tooltip: appLocalizations.more,
          icon: const Icon(Icons.more_horiz_rounded),
          onPressed: () => open(offset: const Offset(0, 20)),
        ),
        popup: CommonPopupMenu(
          items: [
            PopupMenuItemData(
              icon: Icons.layers_outlined,
              label: appLocalizations.aggregateManage,
              onPressed: () async {
                await showExtend(
                  context,
                  builder: (_, type) => AdaptiveSheetScaffold(
                    type: type,
                    body: const AggregateView(),
                    title: appLocalizations.aggregateTitle,
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
            PopupMenuItemData(
              icon: Icons.cleaning_services_outlined,
              label: appLocalizations.clearAllRulesAndScripts,
              type: PopupMenuItemType.danger,
              onPressed: () async {
                final confirmed = await globalState.showMessage(
                  title: appLocalizations.tip,
                  message: TextSpan(
                    text: appLocalizations.clearAllRulesAndScriptsTip,
                  ),
                );
                if (confirmed == true) {
                  await globalState.appController.clearAllRulesAndScripts();
                }
              },
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildProfileControls({required bool hasProfiles}) {
    final scriptOn = ref.watch(
      scriptStateProvider.select((s) => s.realId != null),
    );
    return [
      IconButton(
        key: const ValueKey('profile-script'),
        tooltip: appLocalizations.script,
        color: scriptOn ? context.colorScheme.primary : null,
        icon: const Icon(Icons.code_rounded),
        onPressed: () =>
            showExtend(context, builder: (_, type) => const ScriptsView()),
      ),
      if (hasProfiles)
        IconButton(
          key: const ValueKey('profile-sort'),
          tooltip: appLocalizations.sort,
          icon: const Icon(Icons.reorder_rounded),
          onPressed: () => showSheet(
            context: context,
            builder: (_, type) => ReorderableProfilesSheet(
              type: type,
              profiles: globalState.config.profiles,
            ),
          ),
        ),
    ];
  }

  Widget _buildFAB() {
    final isMobileView = ref.watch(isMobileViewProvider);
    return Padding(
      padding: EdgeInsets.only(
        bottom: isMobileView
            ? getFloatingBottomBarFABReserveHeight(context)
            : 0,
      ),
      child: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _handleShowAddExtendPage,
        icon: const Icon(Icons.add),
        label: Text(appLocalizations.addProfile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appSettingProvider.select((state) => state.locale));
    final hasProfiles = ref.watch(
      profilesProvider.select((profiles) => profiles.isNotEmpty),
    );
    return CommonScaffold(
      title: appLocalizations.profiles,
      floatingActionButton: hasProfiles ? _buildFAB() : null,
      actions: _buildActions(hasProfiles: hasProfiles),
      body: Column(
        children: [
          Expanded(
            child: Consumer(
              builder: (_, ref, _) {
                // Watch the profile list itself, not only the derived selector: the
                // selector is a scoped provider (`dependencies: [Query]`), and a
                // scoped provider can keep serving its cached value when the
                // unscoped list changes. That mismatch is why edits used to appear
                // only after leaving and re-entering the page.
                ref.watch(profilesProvider);
                final profilesSelectorState = ref.watch(
                  profilesSelectorStateProvider,
                );
                final pendingProfileId = ref.watch(pendingProfileIdProvider);
                final isMobileView = ref.watch(isMobileViewProvider);
                if (profilesSelectorState.profiles.isEmpty) {
                  return const ProfileImportEmptyState();
                }
                final columns = system.isAndroid
                    ? 1
                    : profilesSelectorState.profiles.length <
                          profilesSelectorState.columns
                    ? profilesSelectorState.profiles.length
                    : profilesSelectorState.columns;
                return Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    key: profilesStoreKey,
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom:
                          (profilesSelectorState.profiles.isNotEmpty &&
                                  profilesSelectorState.profiles.length %
                                          columns ==
                                      0
                              ? 88
                              : 16) +
                          (isMobileView
                              ? getFloatingBottomBarReserveHeight(context)
                              : 0),
                    ),
                    child: SuperGrid(
                      key: _profilesGridKey,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      crossAxisCount: columns,
                      onUpdate: _handleProfilesReordered,
                      // Only the handle drags, so `ProfileItem` keeps its tap (select)
                      // and long-press (edit the subscription file) untouched.
                      dragHandleBuilder: (index) => const _ProfileDragHandle(),
                      children: [
                        for (final profile in profilesSelectorState.profiles)
                          GridItem(
                            // Read back by `_handleProfilesReordered` after a reorder.
                            key: ValueKey(profile.id),
                            // Subscriptions are deleted from their own menu, never via
                            // the grid's corner X: that X also put a tappable delete
                            // over the card's top-right, stealing the tap that selects
                            // a profile.
                            isDeletable: false,
                            child: ProfileItem(
                              key: Key(profile.id),
                              profile: profile,
                              groupValue:
                                  profilesSelectorState.currentProfileId,
                              isPending: profile.id == pendingProfileId,
                              onChanged: (profileId) {
                                if (profileId != null) {
                                  globalState.appController.selectProfile(
                                    profileId,
                                  );
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// item 6 — the drag handle that `SuperGrid` turns into a drag source.
///
/// Deliberately small and in the corner: it is the only part of the card that
/// starts a drag, so it must read as a distinct affordance rather than inviting
/// a swipe across the card. The hit area is padded a little beyond the glyph so
/// it stays comfortable to grab on touch.
///
/// Top-level on purpose — a widget class nested inside the page's State would
/// rebuild with it on every frame and loses const identity.
class AggregateSubscriptionSwitcher extends StatelessWidget {
  const AggregateSubscriptionSwitcher({
    super.key,
    required this.aggregates,
    required this.selectedId,
    required this.enabled,
    required this.onSelected,
  });

  final List<AggregateProfile> aggregates;
  final String? selectedId;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
        child: Row(
          children: [
            for (final aggregate in aggregates) ...[
              if (aggregate != aggregates.first) const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(Icons.layers_outlined, size: 18),
                label: Text(
                  '${aggregate.name} · ${aggregate.memberIds.length}',
                ),
                selected: selectedId == aggregate.id,
                onSelected: enabled ? (_) => onSelected(aggregate.id) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileDragHandle extends StatelessWidget {
  const _ProfileDragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(FluxoraSpacing.xs),
      child: Icon(
        Icons.drag_indicator,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final Profile profile;
  final String? groupValue;
  final bool isPending;
  final void Function(String? value) onChanged;

  AggregateProfile? get _aggregate =>
      globalState.config.aggregateForProfile(profile.id);

  const ProfileItem({
    super.key,
    required this.profile,
    required this.groupValue,
    required this.onChanged,
    this.isPending = false,
  });

  Future<void> _handleDeleteProfile(BuildContext context) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.profile),
      ),
    );
    if (res != true) {
      return;
    }
    await globalState.appController.deleteProfile(profile.id);
  }

  Future<void> _handlePreviewRuntimeConfig(BuildContext context) async {
    await globalState.appController.safeRun(
      () async {
        final patchConfig = globalState.config.patchClashConfig;
        final runtimeConfig = await globalState.patchRawConfig(
          patchConfig: patchConfig,
          profile: profile,
          preferCachedProviderNodes: true,
        );
        final content = await encodeYamlTask(runtimeConfig);
        if (!context.mounted) {
          return;
        }

        final previewPage = EditorPage(
          title:
              '${appLocalizations.runtimeConfig} - ${profile.label ?? profile.id}',
          content: content,
          readOnly: true,
        );
        BaseNavigator.push<String>(context, previewPage, maintainState: false);
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Future updateProfile() async {
    final appController = globalState.appController;
    if (profile.type == ProfileType.file) return;
    try {
      appController.setProfile(profile.copyWith(isUpdating: true));
      await appController.updateProfile(profile);
    } on Object catch (e) {
      appController.setProfile(profile.copyWith(isUpdating: false));
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(
          text: '${profile.label ?? profile.id}: ${e.formatError}',
        ),
        cancelable: false,
      );
    }
  }

  void _handleShowEditExtendPage(
    BuildContext context, {
    bool focusPortal = false,
  }) {
    if (_aggregate case final aggregate?) {
      BaseNavigator.push(
        context,
        CommonScaffold(
          title: aggregate.name,
          body: AggregateView(aggregateId: aggregate.id),
        ),
      );
      return;
    }
    final editKey = GlobalKey<EditProfileViewState>();
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          actions: [
            IconButton(
              icon: const Icon(Icons.security),
              tooltip: appLocalizations.ageKeyGenerateTitle,
              onPressed: () {
                editKey.currentState?.showAgeKeyGenerator();
              },
            ),
          ],
          body: EditProfileView(
            key: editKey,
            profile: profile,
            context: context,
            focusPortal: focusPortal,
          ),
          title: appLocalizations.edit,
        );
      },
    );
  }

  String get _portalActionLabel {
    final label = profile.portalLabel.trim();
    return label.isEmpty
        ? appLocalizations.openSubscriptionWebsite
        : '${appLocalizations.openSubscriptionWebsite} · $label';
  }

  Future<void> _handleOpenPortal(BuildContext context) async {
    final url = profile.portalUrl.trim();
    final host = url.webUrlHost;
    if (host == null) {
      _showPortalOpenFailure(context, url);
      return;
    }

    if (profile.portalSource == ProfilePortalSource.subscription &&
        !await preferences.isPortalHostTrusted(host)) {
      if (!context.mounted) return;
      var rememberHost = false;
      final confirmed = await globalState.showCommonDialog<bool>(
        child: StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return CommonDialog(
              title: appLocalizations.subscriptionWebsiteTrustTitle,
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(appLocalizations.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(appLocalizations.open),
                ),
              ],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    host,
                    style: dialogContext.textTheme.titleMedium?.copyWith(
                      color: dialogContext.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appLocalizations.subscriptionWebsiteTrustDesc,
                    style: dialogContext.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: rememberHost,
                    onChanged: (value) {
                      setDialogState(() => rememberHost = value == true);
                    },
                    title: Text(
                      appLocalizations.subscriptionWebsiteTrustRemember,
                      style: dialogContext.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
      if (confirmed != true) return;
      if (rememberHost) {
        await preferences.trustPortalHost(host);
      }
    }

    if (!context.mounted) return;
    final opened = await globalState.openSafeWebUrl(url);
    if (!opened && context.mounted) {
      _showPortalOpenFailure(context, url);
    }
  }

  void _showPortalOpenFailure(BuildContext context, String url) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(appLocalizations.subscriptionWebsiteOpenFailed),
        action: SnackBarAction(
          label: appLocalizations.copyLink,
          onPressed: () {
            if (url.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: url));
            }
          },
        ),
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    final subtitleText = _aggregate != null
        ? appLocalizations.aggregateTitle
        : profile.type == ProfileType.file
        ? appLocalizations.localFile
        : profile.subscriptionInfo?.expireDesc;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: profile.label ?? profile.id,
          child: EmojiText(
            profile.label ?? profile.id,
            style: context.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (subtitleText != null && subtitleText.isNotEmpty) ...[
          Text(
            subtitleText,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildContentInfo(BuildContext context) {
    if (_aggregate case final aggregate?) {
      final ids = {
        if (aggregate.baseProfileId != null) aggregate.baseProfileId!,
        ...aggregate.memberIds,
      };
      final members = ids.map(
        (id) => globalState.config.profiles.getProfile(id),
      );
      final missing = members.any((p) => p == null);
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          '${appLocalizations.aggregateMembers} · ${ids.length}\n'
          '${members.map((p) => p?.label ?? p?.id ?? appLocalizations.aggregateSourceMissing).join(' · ')}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelMedium?.copyWith(
            color: missing
                ? context.colorScheme.error
                : context.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final subscriptionInfo = profile.subscriptionInfo;
    final updateTimeText = profile.lastUpdateDate?.lastUpdateTimeDesc ?? '';
    final hasUsageBar =
        subscriptionInfo != null &&
        ((subscriptionInfo.upload + subscriptionInfo.download > 0) ||
            subscriptionInfo.total > 0);

    String bottomText;
    if (hasUsageBar) {
      bottomText = '${_getTrafficText(subscriptionInfo)} · $updateTimeText';
    } else if (profile.type == ProfileType.url) {
      bottomText = updateTimeText;
    } else {
      bottomText = '${appLocalizations.lastEdit} · $updateTimeText';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 6),
        if (hasUsageBar)
          SizedBox(
            height: 14,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2.5),
                child: Container(
                  height: 5,
                  alignment: Alignment.centerLeft,
                  color: context.colorScheme.primary.withValues(alpha: 0.15),
                  child: FractionallySizedBox(
                    widthFactor:
                        (subscriptionInfo.total > 0
                                ? (subscriptionInfo.upload +
                                          subscriptionInfo.download) /
                                      subscriptionInfo.total
                                : 0.0)
                            .clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary,
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Text(
            appLocalizations.noUsageData,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        const SizedBox(height: 6),
        Text(
          bottomText,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getTrafficText(SubscriptionInfo subscriptionInfo) {
    final use = subscriptionInfo.upload + subscriptionInfo.download;
    final total = subscriptionInfo.total;

    // Show Unlimited when no traffic info
    if (use == 0 && total == 0) {
      return 'Unlimited';
    }

    // Total is 0 but has usage
    if (total == 0) {
      final useShow = TrafficValue(value: use).show;
      return '$useShow / Unlimited';
    }

    final useShow = TrafficValue(value: use).show;
    final totalShow = TrafficValue(value: total).show;
    return '$useShow / $totalShow';
  }

  // _handleCopyLink(BuildContext context) async {
  //   await Clipboard.setData(
  //     ClipboardData(
  //       text: profile.url,
  //     ),
  //   );
  //   if (context.mounted) {
  //     context.showNotifier(appLocalizations.copySuccess);
  //   }
  // }

  Future<void> _handleExportFile(BuildContext context) async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final data = _aggregate == null
            ? await (await profile.getFile()).readAsBytes()
            : Uint8List.fromList(
                utf8.encode(
                  await encodeYamlTask(
                    await globalState.patchRawConfig(
                      patchConfig: globalState.config.patchClashConfig,
                      profile: profile,
                      preferCachedProviderNodes: true,
                    ),
                  ),
                ),
              );
        final rawName = (profile.label ?? profile.id).trim();
        final fileName = (rawName.endsWith('.yaml') || rawName.endsWith('.yml'))
            ? rawName
            : '$rawName.yaml';
        final value = await picker.saveFile(
          fileName,
          data,
          allowedExtensions: ['yaml', 'yml'],
        );
        if (value == null) return false;
        return true;
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
    if (res == true && context.mounted) {
      context.showNotifier(appLocalizations.exportSuccess);
    }
  }

  void _handlePushGenProfilePage(BuildContext context, String id) {
    final overrideProfileView = OverrideProfileView(profileId: id);
    BaseNavigator.push(context, overrideProfileView);
  }

  List<PopupMenuItemData> _buildMenuItems(BuildContext context) {
    final hasPortal = profile.portalUrl.isSafeWebUrl;
    return [
      PopupMenuItemData(
        icon: Icons.fact_check_outlined,
        label: configReviewTitle(context),
        onPressed: () => showProfileConfigReview(context, profile),
      ),
      PopupMenuItemData(
        icon: _aggregate == null ? Icons.dns_outlined : Icons.layers_outlined,
        label: _aggregate == null
            ? appLocalizations.profileManageNodes
            : appLocalizations.aggregateMembers,
        onPressed: () {
          if (_aggregate != null) {
            _handleShowEditExtendPage(context);
          } else {
            BaseNavigator.push(context, ProfileNodesView(profile: profile));
          }
        },
      ),
      PopupMenuItemData(
        icon: Icons.alt_route_rounded,
        label: appLocalizations.profileChainProxies,
        onPressed: () {
          ProfileChainDialog.show(context, profile);
        },
      ),
      PopupMenuItemData(
        icon: Icons.edit_outlined,
        label: appLocalizations.edit,
        onPressed: () {
          _handleShowEditExtendPage(context);
        },
      ),
      if (hasPortal)
        PopupMenuItemData(
          icon: Icons.language_rounded,
          label: _portalActionLabel,
          onPressed: () {
            _handleOpenPortal(context);
          },
        )
      else if (profile.type == ProfileType.url)
        PopupMenuItemData(
          icon: Icons.link_rounded,
          label: appLocalizations.setSubscriptionWebsite,
          onPressed: () {
            _handleShowEditExtendPage(context, focusPortal: true);
          },
        ),
      if (profile.type == ProfileType.url) ...[
        PopupMenuItemData(
          icon: Icons.sync_alt_sharp,
          label: appLocalizations.sync,
          onPressed: () {
            updateProfile();
          },
        ),
      ],
      PopupMenuItemData(
        icon: Icons.extension_outlined,
        label: appLocalizations.override,
        onPressed: () {
          _handlePushGenProfilePage(context, profile.id);
        },
      ),
      PopupMenuItemData(
        icon: Icons.file_copy_outlined,
        label: appLocalizations.exportFile,
        onPressed: () {
          _handleExportFile(context);
        },
      ),
      PopupMenuItemData(
        icon: Icons.delete_outline,
        label: appLocalizations.delete,
        onPressed: () {
          _handleDeleteProfile(context);
        },
      ),
    ];
  }

  void _showTVMenu(BuildContext context) {
    final items = _buildMenuItems(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              ListTile(
                leading: item.icon != null ? Icon(item.icon) : null,
                title: Text(item.label),
                onTap: () {
                  Navigator.of(context).pop();
                  item.onPressed!();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _pendingIndicator(BuildContext context) {
    return Center(
      child: Semantics(
        container: true,
        label: Localizations.localeOf(context).languageCode == 'zh'
            ? '等待应用配置'
            : 'Configuration queued',
        liveRegion: true,
        child: SizedBox.square(
          dimension: 18,
          child: FluxoraMotion.ofContext(context).reduceMotion
              ? const Icon(Icons.hourglass_top_rounded, size: 18)
              : const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildNormalLayout(BuildContext context) {
    final hasPortal = profile.portalUrl.isSafeWebUrl;
    final trailingWidget = FadeThroughBox(
      child: profile.isUpdating
          ? SizedBox.square(
              dimension: 48,
              child: Semantics(
                container: true,
                label: Localizations.localeOf(context).languageCode == 'zh'
                    ? '正在更新'
                    : 'Updating',
                liveRegion: true,
                child: Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: FluxoraMotion.ofContext(context).reduceMotion
                        ? const Icon(Icons.hourglass_top_rounded, size: 20)
                        : const CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasPortal)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => _handleOpenPortal(context),
                    tooltip: _portalActionLabel,
                    icon: const Icon(Icons.language_rounded, size: 20),
                  ),
                CommonPopupBox(
                  popup: CommonPopupMenu(items: _buildMenuItems(context)),
                  targetBuilder: (open) {
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 48,
                        height: 48,
                      ),
                      onPressed: () {
                        open();
                      },
                      tooltip: appLocalizations.more,
                      icon: const Icon(Icons.more_vert, size: 20),
                    );
                  },
                ),
              ],
            ),
    );
    final stateIcon = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withValues(alpha: .10),
        borderRadius: FluxoraRadius.smAll,
      ),
      child: isPending
          ? _pendingIndicator(context)
          : Icon(
              profile.id == groupValue
                  ? Icons.check_rounded
                  : (_aggregate != null
                        ? Icons.layers_outlined
                        : profile.type == ProfileType.file
                        ? Icons.description_outlined
                        : Icons.cloud_download_outlined),
              size: 20,
              color: context.colorScheme.primary,
            ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackActions =
            constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.3;
        if (stackActions) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    stateIcon,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        profile.id == groupValue && !isPending
                            ? appLocalizations.selected
                            : '',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    trailingWidget,
                  ],
                ),
                const SizedBox(height: 8),
                _buildTitleRow(context),
                _buildContentInfo(context),
              ],
            ),
          );
        }
        return Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  stateIcon,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: hasPortal ? 88 : 40),
                          child: _buildTitleRow(context),
                        ),
                        _buildContentInfo(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(top: 4, right: 4, child: trailingWidget),
          ],
        );
      },
    );
  }

  Widget _buildTVLayout(BuildContext context) {
    return Row(
      children: [
        if (isPending) _pendingIndicator(context),
        Expanded(
          child: InkWell(
            onTap: () => onChanged(profile.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [_buildTitleRow(context), _buildContentInfo(context)],
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => _showTVMenu(context),
          icon: const Icon(Icons.more_vert),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTV = globalState.isAndroidTV;
    return Semantics(
      selected: profile.id == groupValue,
      child: CommonCard(
        isSelected: profile.id == groupValue,
        onPressed: isTV ? null : () => onChanged(profile.id),
        onLongPress: isTV ? null : () => _handlePreviewRuntimeConfig(context),
        child: isTV ? _buildTVLayout(context) : _buildNormalLayout(context),
      ),
    );
  }
}

class ReorderableProfilesSheet extends StatefulWidget {
  final List<Profile> profiles;
  final SheetType type;

  const ReorderableProfilesSheet({
    super.key,
    required this.profiles,
    required this.type,
  });

  @override
  State<ReorderableProfilesSheet> createState() =>
      _ReorderableProfilesSheetState();
}

class _ReorderableProfilesSheetState extends State<ReorderableProfilesSheet> {
  late List<Profile> profiles;

  @override
  void initState() {
    super.initState();
    profiles = List.from(widget.profiles);
  }

  Widget proxyDecorator(Widget child, int index, Animation<double> animation) {
    final profile = profiles[index];
    return AnimatedBuilder(
      animation: animation,
      builder: (_, Widget? child) {
        final double animValue = Curves.easeInOut.transform(animation.value);
        final double scale = lerpDouble(1, 1.02, animValue)!;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        key: Key(profile.id),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: CommonCard(
          type: CommonCardType.filled,
          child: ListTile(
            contentPadding: const EdgeInsets.only(right: 44, left: 16),
            title: EmojiText(profile.label ?? profile.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveSheetScaffold(
      type: widget.type,
      actions: [
        IconButton(
          onPressed: () {
            Navigator.of(context).pop();
            globalState.appController.setProfiles(profiles);
          },
          icon: Icon(Icons.save),
        ),
      ],
      body: Padding(
        padding: EdgeInsets.only(bottom: 32, top: 16),
        child: ReorderableListView.builder(
          buildDefaultDragHandles: false,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          proxyDecorator: proxyDecorator,
          // ignore: deprecated_member_use
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              final profile = profiles.removeAt(oldIndex);
              profiles.insert(newIndex, profile);
            });
          },
          itemBuilder: (_, index) {
            final profile = profiles[index];
            return Container(
              key: Key(profile.id),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: CommonCard(
                type: CommonCardType.filled,
                child: ListTile(
                  contentPadding: const EdgeInsets.only(right: 16, left: 16),
                  title: EmojiText(profile.label ?? profile.id),
                  trailing: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                ),
              ),
            );
          },
          itemCount: profiles.length,
        ),
      ),
      title: appLocalizations.profilesSort,
    );
  }
}
