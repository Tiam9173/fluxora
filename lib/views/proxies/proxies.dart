import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/models/widget.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/list.dart';
import 'package:fluxora/views/proxies/providers.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../profiles/scripts.dart'
    show showGroupSwitchOptions, showScriptCustomOptions;
import '../profiles/profile_import_empty_state.dart';
import 'advanced_settings.dart';
import 'chain_proxy_view.dart';
import 'warp_view.dart';
import 'setting.dart';
import 'tab.dart';
import 'icon_library.dart';

class ProxiesView extends ConsumerStatefulWidget {
  const ProxiesView({super.key});

  @override
  ConsumerState<ProxiesView> createState() => _ProxiesViewState();
}

class _ProxiesViewState extends ConsumerState<ProxiesView> {
  final GlobalKey<ProxiesTabViewState> _proxiesTabKey = GlobalKey();

  /// item 6 (Bettbox 1.19.3) — drop the icon cache.
  ///
  /// Confirmed first: it is safe (everything is re-fetchable from the remote
  /// URL) but not free — every visible icon re-downloads afterwards.
  Future<void> _handleResetIconCache(BuildContext context) async {
    final res = await globalState.showMessage(
      title: appLocalizations.resetIconCache,
      message: TextSpan(text: appLocalizations.resetIconCacheDesc),
    );
    if (res != true) return;
    await globalState.appController.safeRun(() async {
      await CommonTargetIcon.clearCache();
      globalState.showNotifier(appLocalizations.success);
    });
  }

  bool _hasProviders = false;
  bool _isTab = false;

  List<Widget> _buildActions({required bool hasGroups}) {
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final showHiddenItems = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.showHiddenItems),
    );
    final script = ref.watch(
      scriptStateProvider.select((state) => state.currentScript),
    );
    final compatible =
        script != null &&
        (ref.watch(scriptOptionsAvailableProvider(script)).asData?.value ??
            script.isCompatibleWithFluxora);
    final profileOverride = ref.watch(
      currentProfileProvider.select((p) => p?.useScriptOverride ?? false),
    );
    final hasScriptCustom = compatible && profileOverride;
    final hasGroupCustom =
        !hasScriptCustom && ref.watch(currentProfileIdProvider) != null;
    final hasCustom = hasScriptCustom || hasGroupCustom;
    return [
      if (hasGroups && _isTab)
        IconButton(
          onPressed: () {
            _proxiesTabKey.currentState?.scrollToGroupSelected();
          },
          tooltip: appLocalizations.locate,
          icon: const Icon(Icons.adjust, weight: 1),
        ),
      if (hasCustom)
        IconButton(
          onPressed: _handleCustomOptions,
          icon: const Icon(Icons.tune),
          tooltip: appLocalizations.custom,
        ),
      CommonPopupBox(
        targetBuilder: (open) {
          return IconButton(
            onPressed: () {
              open(offset: const Offset(0, 20));
            },
            tooltip: appLocalizations.more,
            icon: const Icon(Icons.more_vert),
          );
        },
        popup: CommonPopupMenu(
          items: [
            PopupMenuItemData(
              icon: Icons.tune,
              label: appLocalizations.settings,
              section: chinese ? '显示与筛选' : 'Display & filters',
              onPressed: () {
                showSheet(
                  context: context,
                  props: SheetProps(isScrollControlled: true),
                  builder: (_, type) {
                    return AdaptiveSheetScaffold(
                      type: type,
                      body: const ProxiesSetting(),
                      title: appLocalizations.settings,
                    );
                  },
                );
              },
            ),
            if (_hasProviders)
              PopupMenuItemData(
                icon: Icons.poll_outlined,
                label: appLocalizations.providers,
                onPressed: () {
                  showExtend(
                    context,
                    builder: (_, type) {
                      return ProvidersView(type: type);
                    },
                  );
                },
              ),
            PopupMenuItemData(
              icon: Icons.settings_suggest_outlined,
              label: appLocalizations.advancedSettings,
              onPressed: () {
                showExtend(
                  context,
                  builder: (_, type) {
                    return AdaptiveSheetScaffold(
                      type: type,
                      body: const ProxiesAdvancedSettings(),
                      title: appLocalizations.advancedSettings,
                    );
                  },
                );
              },
            ),
            if (hasGroups || showHiddenItems)
              PopupMenuItemData(
                icon: showHiddenItems
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                label: appLocalizations.showHiddenItems,
                onPressed: () {
                  ref
                      .read(proxiesStyleSettingProvider.notifier)
                      .updateState(
                        (state) =>
                            state.copyWith(showHiddenItems: !showHiddenItems),
                      );
                },
              ),
            if (hasGroups ||
                ref.watch(proxiesStyleSettingProvider).hideTimeoutProxies)
              PopupMenuItemData(
                icon: ref.watch(proxiesStyleSettingProvider).hideTimeoutProxies
                    ? Icons.filter_alt_rounded
                    : Icons.filter_alt_outlined,
                label: appLocalizations.hideTimeoutProxies,
                onPressed: () => ref
                    .read(proxiesStyleSettingProvider.notifier)
                    .updateState(
                      (s) =>
                          s.copyWith(hideTimeoutProxies: !s.hideTimeoutProxies),
                    ),
              ),
            PopupMenuItemData(
              icon: Icons.alt_route,
              label: appLocalizations.chainProxy,
              section: chinese ? '路由工具' : 'Routing tools',
              onPressed: () {
                showExtend(
                  context,
                  builder: (_, type) {
                    return AdaptiveSheetScaffold(
                      type: type,
                      body: const ChainProxyView(),
                      title: appLocalizations.chainProxy,
                    );
                  },
                );
              },
            ),
            PopupMenuItemData(
              icon: Icons.cloud_outlined,
              label: 'WARP',
              onPressed: () {
                showExtend(
                  context,
                  builder: (_, type) {
                    return const WarpView();
                  },
                );
              },
            ),
            if (!_isTab)
              PopupMenuItemData(
                icon: Icons.style_outlined,
                label: appLocalizations.iconConfiguration,
                onPressed: () {
                  showExtend(
                    context,
                    builder: (_, type) {
                      return AdaptiveSheetScaffold(
                        type: type,
                        body: const _IconConfigView(),
                        title: appLocalizations.iconConfiguration,
                        actions: [
                          Consumer(
                            builder: (_, ref, _) {
                              return IconButton(
                                onPressed: () => _handleResetIconCache(context),
                                tooltip: appLocalizations.resetIconCache,
                                icon: const Icon(
                                  Icons.cleaning_services_outlined,
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: () async {
                              await showProxyIconLibrary(context);
                            },
                            tooltip:
                                Localizations.localeOf(context).languageCode ==
                                    'zh'
                                ? '图标库'
                                : 'Icon library',
                            icon: const Icon(Icons.collections_outlined),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    ];
  }

  Widget? _buildFAB() {
    if (!_isTab || globalState.isAndroidTV) return null;
    return Consumer(
      builder: (_, ref, _) {
        final isMobileView = ref.watch(isMobileViewProvider);
        final currentGroupName = ref.watch(
          proxiesTabControllerStateProvider.select((state) => state.b),
        );
        return Padding(
          padding: EdgeInsets.only(
            bottom: isMobileView
                ? getFloatingBottomBarFABReserveHeight(context)
                : 0,
          ),
          child: DelayTestButton(
            groupName: currentGroupName ?? '',
            onClick: () async {
              await _proxiesTabKey.currentState?.delayTestCurrentGroup();
            },
          ),
        );
      },
    );
  }

  void _onSearch(String value) {
    ref.read(queryProvider.notifier).value = value;
  }

  Future<void> _handleCustomOptions() async {
    final profileOverride =
        ref.read(currentProfileProvider)?.useScriptOverride ?? false;
    final script = ref.read(scriptStateProvider).currentScript;
    if (script != null &&
        profileOverride &&
        await ref.read(scriptOptionsAvailableProvider(script).future)) {
      if (!mounted) return;
      await showScriptCustomOptions(context, ref, script: script);
      return;
    }
    if (!mounted) return;
    final profileId = ref.read(currentProfileIdProvider);
    if (profileId != null) {
      await showGroupSwitchOptions(context, ref, profileId: profileId);
    }
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(providersProvider.select((state) => state.isNotEmpty), (
      prev,
      next,
    ) {
      if (prev != next) {
        setState(() {
          _hasProviders = next;
        });
      }
    }, fireImmediately: true);
    ref.listenManual(
      proxiesStyleSettingProvider.select(
        (state) => state.type == ProxiesType.tab,
      ),
      (prev, next) {
        if (prev != next) {
          setState(() {
            _isTab = next;
          });
        }
      },
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final proxiesType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.type),
    );
    final hasGroups = ref.watch(
      groupsProvider.select((state) => state.isNotEmpty),
    );
    ref.watch(appSettingProvider.select((state) => state.locale));
    final applying = ref.watch(isRestartingCoreProvider);
    final hasProfiles = ref.watch(
      profilesProvider.select((profiles) => profiles.isNotEmpty),
    );
    final hasUnloadedProviders = ref.watch(
      providersProvider.select(
        (providers) => providers.any(
          (provider) =>
              provider.type == 'Proxy' &&
              provider.vehicleType == 'HTTP' &&
              provider.count == 0 &&
              !provider.isUpdating,
        ),
      ),
    );
    final proxies = switch (hasGroups) {
      false when !hasProfiles && !hasUnloadedProviders =>
        const ProfileImportEmptyState(),
      false => Align(
        alignment: Alignment.topCenter,
        child: FluxoraEmptyState(
          icon: Icons.hub_outlined,
          title: appLocalizations.noProxy,
          action: FilledButton.icon(
            onPressed: () =>
                globalState.appController.toPage(PageLabel.profiles),
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(appLocalizations.profiles),
          ),
        ),
      ),
      true => switch (proxiesType) {
        ProxiesType.tab => ProxiesTabView(key: _proxiesTabKey),
        ProxiesType.list => const ProxiesListView(),
      },
    };
    return CommonScaffold(
      actionsInCapsule: true,
      floatingActionButton: hasGroups && !applying ? _buildFAB() : null,
      actions: _buildActions(hasGroups: hasGroups && !applying),
      title: appLocalizations.proxies,
      searchState: hasGroups ? AppBarSearchState(onSearch: _onSearch) : null,
      body: applying
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(FluxoraSpacing.lg),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FluxoraMotion.ofContext(context).reduceMotion
                          ? const Icon(Icons.hourglass_top_rounded, size: 32)
                          : const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? '正在应用配置'
                            : 'Applying configuration',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasUnloadedProviders)
                  MaterialBanner(
                    dividerColor: Colors.transparent,
                    content: Text(
                      Localizations.localeOf(context).languageCode == 'zh'
                          ? '部分订阅源尚无节点'
                          : 'Some subscription sources have no nodes yet',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => updateExternalProviders(
                          ref,
                          context,
                          type: 'Proxy',
                        ),
                        child: Text(appLocalizations.update),
                      ),
                    ],
                  ),
                Expanded(child: proxies),
              ],
            ),
    );
  }
}

class _IconConfigView extends ConsumerWidget {
  const _IconConfigView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconMap = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconMap),
    );
    return MapInputPage(
      title: appLocalizations.iconConfiguration,
      map: iconMap,
      keyLabel: appLocalizations.regExp,
      valueLabel: appLocalizations.icon,
      titleBuilder: (item) => EmojiText(item.key),
      leadingBuilder: (item) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: CommonTargetIcon(src: item.value, size: 42),
      ),
      subtitleBuilder: (item) =>
          Text(item.value, maxLines: 2, overflow: TextOverflow.ellipsis),
      onChange: (value) {
        ref
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(iconMap: value));
      },
    );
  }
}
