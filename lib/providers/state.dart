import 'package:dynamic_color/dynamic_color.dart';
import 'package:collection/collection.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';

export 'package:fluxora/common/proxy_groups.dart' show getVisibleGroups;

part 'generated/state.g.dart';

/// RC.9 — built-in adapters whose delay probe always fails, so a timeout says
/// nothing about them and they must never be hidden.
const unprobeableProxyTypes = {
  'REJECT',
  'REJECTDROP',
  'PASS',
  'PASSRULE',
  'REMATCH',
  'COMPATIBLE',
  'DNS',
};

/// The visible proxy list only depends on whether a delay is negative.
///
/// Probing updates successful delays frequently; comparing this projection
/// prevents those updates from rerunning the full proxy-group filter. Keeping
/// this derived from the complete delay map also covers direct state restores.
class _TimeoutDelaySnapshot {
  _TimeoutDelaySnapshot(DelayMap delays) : values = _onlyTimeouts(delays);

  final DelayMap values;

  static const _equality = DeepCollectionEquality();

  static DelayMap _onlyTimeouts(DelayMap delays) {
    final timeouts = <String, Map<String, int?>>{};
    for (final urlEntry in delays.entries) {
      Map<String, int?>? urlTimeouts;
      for (final delay in urlEntry.value.entries) {
        final value = delay.value;
        if (value != null && value < 0) {
          (urlTimeouts ??= {})[delay.key] = -1;
        }
      }
      if (urlTimeouts != null) timeouts[urlEntry.key] = urlTimeouts;
    }
    return timeouts;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _TimeoutDelaySnapshot && _equality.equals(values, other.values);

  @override
  int get hashCode => _equality.hash(values);
}

final _timeoutDelayMapProvider = Provider.autoDispose<DelayMap>((ref) {
  final snapshot = ref.watch(
    delayDataSourceProvider.select(_TimeoutDelaySnapshot.new),
  );
  return snapshot.values;
});

/// RC.9 — hide the proxies whose **last** delay test timed out.
///
/// A proxy is dropped only when a delay value exists for it AND that value is
/// **negative**:
///
///  * `null` — never tested → **kept** (an untested node is not a timed-out
///    node; hiding it would silently remove nodes the user never measured);
///  * `0`    — a test is in flight → **kept** (must not be read as a timeout);
///  * `< 0`  — timeout / unreachable → **hidden**;
///  * `> 0`  — measured milliseconds → **kept**.
///
/// Invariants:
///  * the currently selected proxy is **never** hidden;
///  * unprobeable built-in adapters ([unprobeableProxyTypes]) are never hidden;
///  * a group whose members would all be hidden falls back to its full member
///    list, so no empty group can appear;
///  * nested groups are resolved through the existing [_getProxyCardState]
///    resolver — this deliberately does **not** re-implement that logic.
List<Group> computeHideTimeout({
  required List<Group> groups,
  required List<Group> allGroups,
  required DelayMap delayMap,
  required SelectedMap selectedMap,
  required String defaultTestUrl,
  bool overrideTestUrl = false,
}) {
  return _computeHideTimeout(
    groups: groups,
    index: _indexProxies(allGroups),
    delayMap: delayMap,
    selectedMap: selectedMap,
    defaultTestUrl: defaultTestUrl,
    overrideTestUrl: overrideTestUrl,
  );
}

List<Group> _computeHideTimeout({
  required List<Group> groups,
  required _ProxyIndex index,
  required DelayMap delayMap,
  required SelectedMap selectedMap,
  required String defaultTestUrl,
  bool overrideTestUrl = false,
}) {
  final resolved = <String, ProxyCardState>{};
  final (groupsByName, nodesByName, proxyTypes) = index;
  return groups.map((group) {
    final groupTestUrl = group.testUrl.getSafeValue(defaultTestUrl);
    final liveGroup = groupsByName[group.name] ?? group;
    final explicitlySelectedName = selectedMap[group.name];
    final selectedName = liveGroup.getCurrentSelectedName(
      explicitlySelectedName ?? '',
    );
    List<Proxy>? visible;
    for (var i = 0; i < group.all.length; i++) {
      final proxy = group.all[i];
      if (proxy.name == selectedName || proxy.name == explicitlySelectedName) {
        visible?.add(proxy);
        continue;
      }
      final state = resolved.putIfAbsent(
        proxy.name,
        () => _getProxyCardState(
          groupsByName,
          nodesByName,
          selectedMap,
          ProxyCardState(proxyName: proxy.name),
        ),
      );
      if (unprobeableProxyTypes.contains(proxyTypes[state.proxyName])) {
        visible?.add(proxy);
        continue;
      }
      final url = overrideTestUrl
          ? defaultTestUrl
          : state.testUrl.getSafeValue(groupTestUrl);
      final delaysForUrl = delayMap[url];
      final delay = delaysForUrl?[proxy.name] ?? delaysForUrl?[state.proxyName];
      // Only a definite negative measurement is a timeout. `null` (never
      // tested) and `0` (test in flight) are both kept — unlike FlClash, whose
      // delay map uses 0 for "no data"; Fluxora's convention is
      // `null` = untested / `0` = testing / `< 0` = timeout / `> 0` = ms.
      final isTimeout = delay != null && delay < 0;
      if (isTimeout) {
        // Successful probe updates are common; defer allocating a filtered
        // member list until the first item actually needs to be removed.
        visible ??= group.all.take(i).toList();
      } else {
        visible?.add(proxy);
      }
    }
    if (visible == null || visible.isEmpty) return group;
    return group.copyWith(all: visible);
  }).toList();
}

@riverpod
Config configState(Ref ref) {
  final themeProps = ref.watch(themeSettingProvider);
  final patchClashConfig = ref.watch(patchClashConfigProvider);
  final appSetting = ref.watch(appSettingProvider);
  final profiles = ref.watch(profilesProvider);
  final currentProfileId = ref.watch(currentProfileIdProvider);
  final overrideDns = ref.watch(overrideDnsProvider);
  final overrideNtp = ref.watch(overrideNtpProvider);
  final overrideSniffer = ref.watch(overrideSnifferProvider);
  final overrideTunnel = ref.watch(overrideTunnelProvider);
  final overrideExperimental = ref.watch(overrideExperimentalProvider);
  final overrideTestUrl = ref.watch(overrideTestUrlProvider);
  final networkProps = ref.watch(networkSettingProvider);
  final vpnProps = ref.watch(vpnSettingProvider);
  final proxiesStyle = ref.watch(proxiesStyleSettingProvider);
  final scriptProps = ref.watch(scriptStateProvider);
  final hotKeyActions = ref.watch(hotKeyActionsProvider);
  final dav = ref.watch(appDAVSettingProvider);
  final windowProps = ref.watch(windowSettingProvider);
  return Config(
    nodeExcludeFilter: ref.watch(nodeExcludeFilterProvider),
    healthCheckTimeout: ref.watch(healthCheckTimeoutProvider),
    dav: dav,
    windowProps: windowProps,
    hotKeyActions: hotKeyActions,
    scriptProps: scriptProps,
    proxiesStyle: proxiesStyle,
    vpnProps: vpnProps,
    networkProps: networkProps,
    overrideDns: overrideDns,
    overrideNtp: overrideNtp,
    overrideSniffer: overrideSniffer,
    overrideTunnel: overrideTunnel,
    overrideExperimental: overrideExperimental,
    overrideTestUrl: overrideTestUrl,
    currentProfileId: currentProfileId,
    profiles: profiles,
    appSetting: appSetting,
    themeProps: themeProps,
    patchClashConfig: patchClashConfig,
  );
}

@riverpod
GroupsState currentGroupsState(Ref ref) {
  final mode = ref.watch(
    patchClashConfigProvider.select((state) => state.mode),
  );
  final groups = ref.watch(groupsProvider);
  final showHiddenItems = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.showHiddenItems),
  );
  return GroupsState(
    value: getVisibleGroups(
      mode: mode,
      groups: groups,
      showHiddenItems: showHiddenItems,
    ),
  );
}

/// RC.9 — the group list as the **proxies page** should show it.
///
/// Sits between [currentGroupsState] and [filterGroupsState] so the timed-out
/// node filtering only affects the proxies page: the tray keeps consuming
/// [currentGroupsState] and therefore never loses a node the user may need to
/// switch back to.
@riverpod
GroupsState visibleGroupsState(Ref ref) {
  final currentGroups = ref.watch(currentGroupsStateProvider);
  final hideTimeoutProxies = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.hideTimeoutProxies),
  );
  if (!hideTimeoutProxies) {
    return currentGroups;
  }
  return GroupsState(
    value: _computeHideTimeout(
      groups: currentGroups.value,
      index: ref.watch(_proxyIndexProvider),
      delayMap: ref.watch(_timeoutDelayMapProvider),
      selectedMap: ref.watch(selectedMapProvider),
      defaultTestUrl: ref.watch(getRealTestUrlProvider()),
      overrideTestUrl: ref.watch(overrideTestUrlProvider),
    ),
  );
}

@riverpod
NavigationItemsState navigationItemsState(Ref ref) {
  ref.watch(appSettingProvider.select((state) => state.locale));
  final openLogs = ref.watch(appSettingProvider).openLogs;
  return NavigationItemsState(
    value: navigation.getItems(openLogs: openLogs, hasProxies: true),
  );
}

@riverpod
NavigationItemsState currentNavigationItemsState(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final navigationItemsState = ref.watch(navigationItemsStateProvider);
  final navigationItemMode = switch (viewWidth <= maxMobileWidth) {
    true => NavigationItemMode.mobile,
    false => NavigationItemMode.desktop,
  };

  var items = navigationItemsState.value
      .where(
        (element) =>
            element.modes.contains(navigationItemMode) || element.modes.isEmpty,
      )
      .toList();

  if (globalState.isAndroidTV) {
    items = items
        .where(
          (element) => [
            PageLabel.dashboard,
            PageLabel.proxies,
            PageLabel.profiles,
            PageLabel.tools,
          ].contains(element.label),
        )
        .toList();
  }

  return NavigationItemsState(value: items);
}

@riverpod
CoreState coreState(Ref ref) {
  final vpnProps = ref.watch(vpnSettingProvider);
  final bypassPrivateRoute = ref.watch(
    networkSettingProvider.select((state) => state.bypassPrivateRoute),
  );
  final currentProfile = ref.watch(currentProfileProvider);
  final onlyStatisticsProxy = ref.watch(appSettingProvider).onlyStatisticsProxy;
  return CoreState(
    vpnProps: vpnProps.copyWith(bypassPrivateRoute: bypassPrivateRoute),
    onlyStatisticsProxy: onlyStatisticsProxy,
    currentProfileName: currentProfile?.label ?? currentProfile?.id ?? '',
  );
}

/// Session-only candidate selected before the Core binds its listeners.
@Riverpod(keepAlive: true)
class MixedPortFallback extends _$MixedPortFallback {
  @override
  int? build() {
    ref.watch(patchClashConfigProvider.select((state) => state.mixedPort));
    ref.watch(vpnSettingProvider.select((state) => state.portFallback));
    return null;
  }

  void set(int? port) {
    state = port;
  }
}

/// Only successful Core setup/update acknowledgements can change the live port.
final appliedMixedPortProvider = StateProvider<int?>((ref) => null);

final effectiveMixedPortProvider = Provider<int>((ref) {
  final running = ref.watch(runTimeProvider.select((value) => value != null));
  final applied = ref.watch(appliedMixedPortProvider);
  if (running && applied != null) return applied;
  return ref.watch(mixedPortFallbackProvider) ??
      ref.watch(patchClashConfigProvider.select((state) => state.mixedPort));
});

@riverpod
UpdateParams updateParams(Ref ref) {
  final (:bypassPrivateRoute, :realBypassPrivateRouteAddress) = ref.watch(
    networkSettingProvider.select(
      (state) => (
        bypassPrivateRoute: state.bypassPrivateRoute,
        realBypassPrivateRouteAddress: state.realBypassPrivateRouteAddress,
      ),
    ),
  );
  // item 6 — a cold-start fallback port, if the configured one was taken. Read
  // outside the `select` so the derived `UpdateParams` still rebuilds when it
  // changes, and so the user's own setting is never touched.
  final mixedPortFallback = ref.watch(mixedPortFallbackProvider);
  return ref.watch(
    patchClashConfigProvider.select(
      (state) => UpdateParams(
        tun: state.tun.getRealTun(
          bypassPrivateRoute,
          fakeIpRange: state.dns.fakeIpRange,
          fakeIpRangeV6: state.dns.effectiveFakeIpRangeV6(
            ipv6Enabled: state.ipv6,
          ),
          bypassPrivateRouteAddress: realBypassPrivateRouteAddress,
        ),
        allowLan: state.allowLan,
        findProcessMode: state.findProcessMode,
        mode: state.mode,
        logLevel: state.logLevel,
        ipv6: state.ipv6,
        tcpConcurrent: state.tcpConcurrent,
        externalController: state.externalController,
        unifiedDelay: state.unifiedDelay,
        mixedPort: mixedPortFallback ?? state.mixedPort,
      ),
    ),
  );
}

@riverpod
ProxyState proxyState(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final vm2 = ref.watch(
    networkSettingProvider.select(
      (state) => VM2(a: state.systemProxy, b: state.bypassDomain),
    ),
  );
  final mixedPort = ref.watch(effectiveMixedPortProvider);
  return ProxyState(
    isStart: isStart,
    systemProxy: vm2.a,
    bypassDomain: vm2.b,
    port: mixedPort,
  );
}

final wakelockStateProvider = StateProvider<bool>((ref) => false);

final isRestartingCoreProvider = StateProvider<bool>((ref) => false);

final connectionTargetProvider = StateProvider<bool?>((ref) => null);

enum ConnectionCheck { untested, checking, reachable, limited }

final connectionCheckProvider = StateProvider<ConnectionCheck>(
  (ref) => ConnectionCheck.untested,
);

final desktopLocalProxyOnlyProvider = Provider<bool>((ref) {
  if (!system.isDesktop) return false;
  final systemProxy = ref.watch(
    networkSettingProvider.select((state) => state.systemProxy),
  );
  final wantsTun = ref.watch(
    patchClashConfigProvider.select((state) => state.tun.enable),
  );
  // A restored Windows preference alone does not take over another desktop.
  final managed =
      systemProxy &&
      (system.canSetSystemProxy ||
          ref.watch(systemProxyAppliedProvider) == true);
  return !managed && !wantsTun && !ref.watch(realTunEnableProvider);
});

final systemProxyAppliedProvider = StateProvider<bool?>((ref) => null);
// Last lifecycle failure is shared by all foreground entry points. It is not
// cleared by dismissing a panel or by an unrelated widget rebuild.
final connectionOperationErrorProvider = StateProvider<String?>((ref) => null);

/// P1 ⑥ — the raw core message of the **last successful** setup that carried
/// rule-provider warnings, or `''` when the config is fully loaded.
///
/// Only a tolerable apply writes here (see `_setupCoreConfig`); a fatal one
/// leaves the previous value, because the rollback keeps running the config the
/// notice describes. A later clean apply clears it.
final ruleProviderWarningsProvider = StateProvider<String>((ref) => '');

@riverpod
TrayState trayState(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final networkProps = ref.watch(networkSettingProvider);
  final clashConfig = ref.watch(patchClashConfigProvider);
  final appSetting = ref.watch(appSettingProvider);
  final groups = ref.watch(currentGroupsStateProvider).value;
  final brightness = ref.watch(systemBrightnessProvider);
  final vpnProps = ref.watch(vpnSettingProvider);

  final selectedMap = ref.watch(selectedMapProvider);

  final wakelockEnabled = ref.watch(wakelockStateProvider);

  return TrayState(
    mode: clashConfig.mode,
    // 端口避让生效时，托盘里的局域网地址必须跟着变，否则用户按它连会失败。
    port: ref.watch(effectiveMixedPortProvider),
    autoLaunch: appSetting.autoLaunch,
    systemProxy: system.canSetSystemProxy && networkProps.systemProxy,
    tunEnable: clashConfig.tun.enable,
    isStart: isStart,
    locale: appSetting.locale,
    brightness: brightness,
    groups: groups,
    selectedMap: selectedMap,
    wakelockEnabled: wakelockEnabled,
    trayEnhancement: vpnProps.trayEnhancement,
    enableTraySpeed: vpnProps.enableTraySpeed,
  );
}

@riverpod
VpnState vpnState(Ref ref) {
  final vpnProps = ref.watch(vpnSettingProvider);
  final stack = ref.watch(
    patchClashConfigProvider.select((state) => state.tun.stack),
  );

  return VpnState(stack: stack, vpnProps: vpnProps);
}

@riverpod
NavigationState navigationState(Ref ref) {
  final pageLabel = ref.watch(currentPageLabelProvider);
  final navigationItems = ref.watch(currentNavigationItemsStateProvider).value;
  final viewMode = ref.watch(viewModeProvider);
  final locale = ref.watch(appSettingProvider).locale;
  final currentIndex = navigationIndexForPage(pageLabel, navigationItems);
  return NavigationState(
    pageLabel: pageLabel,
    navigationItems: navigationItems,
    viewMode: viewMode,
    locale: locale,
    currentIndex: currentIndex,
  );
}

@riverpod
DashboardState dashboardState(Ref ref) {
  final dashboardWidgets = ref.watch(
    appSettingProvider.select(
      (state) => system.isAndroid
          ? state.mobileDashboardWidgets
          : state.desktopDashboardWidgets,
    ),
  );
  final viewWidth = ref.watch(viewWidthProvider);
  // The start button is the connection Hero (D4.6) and `isDeletable: false`,
  // but a stored list predating it (or one edited by an older build) can still
  // lack it. Re-insert it at the **front** rather than the back: appended last
  // it sat below every other card and a fresh install needed a scroll before
  // the main switch was visible.
  final widgets = dashboardWidgets.contains(DashboardWidget.startButton)
      ? dashboardWidgets
      : [DashboardWidget.startButton, ...dashboardWidgets];
  return DashboardState(dashboardWidgets: widgets, viewWidth: viewWidth);
}

@riverpod
StartButtonSelectorState startButtonSelectorState(Ref ref) {
  final isInit = ref.watch(initProvider);
  final hasProfile = ref.watch(
    profilesProvider.select((state) => state.isNotEmpty),
  );
  return StartButtonSelectorState(isInit: isInit, hasProfile: hasProfile);
}

@riverpod
ProfilesSelectorState profilesSelectorState(Ref ref) {
  final currentProfileId = ref.watch(currentProfileIdProvider);
  final profiles = ref.watch(profilesProvider);
  final aggregates = globalState.config.aggregates;
  final profileIds = profiles.map((profile) => profile.id).toSet();
  final aggregateProfileIds = aggregates
      .map((aggregate) => aggregate.profileId)
      .whereType<String>()
      .where(profileIds.contains)
      .toSet();
  final hiddenSourceIds = <String>{
    for (final aggregate in aggregates)
      if (aggregate.hideSourceProfiles &&
          aggregateProfileIds.contains(aggregate.profileId)) ...[
        ?aggregate.baseProfileId,
        ...aggregate.memberIds,
      ],
  };
  final visibleProfiles = profiles
      .where(
        (profile) =>
            !hiddenSourceIds.contains(profile.id) ||
            aggregateProfileIds.contains(profile.id),
      )
      .toList();
  final columns = ref.watch(
    viewWidthProvider.select((state) => utils.getProfilesColumns(state)),
  );
  return ProfilesSelectorState(
    profiles: visibleProfiles,
    currentProfileId: currentProfileId,
    columns: columns,
  );
}

@riverpod
GroupsState filterGroupsState(Ref ref, String query) {
  final currentGroups = ref.watch(visibleGroupsStateProvider);
  if (query.isEmpty) {
    return currentGroups;
  }
  final lowQuery = query.toLowerCase();
  final groups = currentGroups.value
      .map((group) {
        final groupNameMatch = group.name.toLowerCase().contains(lowQuery);
        if (groupNameMatch) {
          return group;
        }
        return group.copyWith(
          all: group.all
              .where((proxy) => proxy.name.toLowerCase().contains(lowQuery))
              .toList(),
        );
      })
      .where((group) => group.all.isNotEmpty)
      .toList();
  return GroupsState(value: groups);
}

@Riverpod(dependencies: [Query])
ProxiesListState proxiesListState(Ref ref) {
  final query = ref.watch(queryProvider);
  final currentGroups = ref.watch(filterGroupsStateProvider(query));
  final currentUnfoldSet = ref.watch(unfoldSetProvider);
  final vm2 = ref.watch(
    proxiesStyleSettingProvider.select(
      (state) => VM2(a: state.sortType, b: state.cardType),
    ),
  );

  final sortNum = ref.watch(sortNumProvider);
  final columns = ref.watch(getProxiesColumnsProvider);
  return ProxiesListState(
    groups: currentGroups.value,
    currentUnfoldSet: currentUnfoldSet,
    proxiesSortType: vm2.a,
    proxyCardType: vm2.b,
    sortNum: sortNum,
    columns: columns,
  );
}

@Riverpod(dependencies: [Query])
ProxiesTabState proxiesTabState(Ref ref) {
  final query = ref.watch(queryProvider);
  final currentGroups = ref.watch(filterGroupsStateProvider(query));
  final currentGroupName = ref.watch(
    currentProfileProvider.select((state) => state?.currentGroupName),
  );
  final vm2 = ref.watch(
    proxiesStyleSettingProvider.select(
      (state) => VM2(a: state.sortType, b: state.cardType),
    ),
  );
  final sortNum = ref.watch(sortNumProvider);
  final columns = ref.watch(getProxiesColumnsProvider);
  return ProxiesTabState(
    groups: currentGroups.value,
    currentGroupName: currentGroupName,
    proxiesSortType: vm2.a,
    proxyCardType: vm2.b,
    sortNum: sortNum,
    columns: columns,
  );
}

@Riverpod(dependencies: [proxiesTabState])
VM2<List<String>, String?> proxiesTabControllerState(Ref ref) {
  return ref.watch(
    proxiesTabStateProvider.select(
      (state) => VM2(
        a: state.groups.map((group) => group.name).toList(),
        b: state.currentGroupName,
      ),
    ),
  );
}

@riverpod
PackageListSelectorState packageListSelectorState(Ref ref) {
  final packages = ref.watch(packagesProvider);
  final accessControl = ref.watch(
    vpnSettingProvider.select((state) => state.accessControl),
  );
  return PackageListSelectorState(
    packages: packages,
    accessControl: accessControl,
  );
}

@riverpod
MoreToolsSelectorState moreToolsSelectorState(Ref ref) {
  final viewMode = ref.watch(viewModeProvider);
  final navigationItems = ref.watch(
    navigationItemsStateProvider.select((state) {
      return state.value.where((element) {
        final isMore = element.modes.contains(NavigationItemMode.more);

        if (globalState.isAndroidTV) {
          return isMore;
        }

        final isDesktop = element.modes.contains(NavigationItemMode.desktop);
        if (isMore && !isDesktop) return true;
        if (viewMode != ViewMode.mobile || !isMore) {
          return false;
        }
        return true;
      }).toList();
    }),
  );

  return MoreToolsSelectorState(navigationItems: navigationItems);
}

@riverpod
String getRealTestUrl(Ref ref, [String? testUrl]) {
  final overrideTestUrl = ref.watch(overrideTestUrlProvider);
  final currentTestUrl = ref.watch(appSettingProvider).testUrl;

  // If override is enabled or testUrl is null or empty, use client setting
  if (overrideTestUrl || testUrl == null || testUrl.isEmpty) {
    return currentTestUrl;
  }

  // Otherwise use the provided testUrl from config file
  return testUrl;
}

@riverpod
int? getDelay(Ref ref, {required String proxyName, String? testUrl}) {
  final proxyCardState = ref.watch(getProxyCardStateProvider(proxyName));
  final currentTestUrl = ref.watch(
    getRealTestUrlProvider(proxyCardState.testUrl.getSafeValue(testUrl ?? '')),
  );
  final delay = ref.watch(
    delayDataSourceProvider.select((state) {
      final delayMap = state[currentTestUrl];
      return delayMap?[proxyName] ?? delayMap?[proxyCardState.proxyName];
    }),
  );
  return delay;
}

@riverpod
SelectedMap selectedMap(Ref ref) {
  final selectedMap = ref.watch(
    currentProfileProvider.select((state) => state?.selectedMap ?? {}),
  );
  return selectedMap;
}

@riverpod
Set<String> unfoldSet(Ref ref) {
  final unfoldSet = ref.watch(
    currentProfileProvider.select((state) => state?.unfoldSet ?? {}),
  );
  return unfoldSet;
}

@riverpod
HotKeyAction getHotKeyAction(Ref ref, HotAction hotAction) {
  return ref.watch(
    hotKeyActionsProvider.select((state) {
      final index = state.indexWhere((item) => item.action == hotAction);
      return index != -1 ? state[index] : HotKeyAction(action: hotAction);
    }),
  );
}

@riverpod
Profile? currentProfile(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  return ref.watch(
    profilesProvider.select((state) => state.getProfile(profileId)),
  );
}

@riverpod
int getProxiesColumns(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final proxiesLayout = ref.watch(
    proxiesStyleSettingProvider.select((state) => state.layout),
  );
  return utils.getProxiesColumns(viewWidth, proxiesLayout);
}

typedef _ProxyIndex = (
  Map<String, Group>,
  Map<String, Proxy>,
  Map<String, String>,
);

_ProxyIndex _indexProxies(List<Group> groups) {
  final groupsByName = <String, Group>{};
  final nodesByName = <String, Proxy>{};
  final proxyTypes = <String, String>{};
  for (final group in groups) {
    groupsByName.putIfAbsent(group.name, () => group);
    for (final proxy in group.all) {
      nodesByName.putIfAbsent(proxy.name, () => proxy);
      proxyTypes[proxy.name] = proxy.type.toUpperCase();
    }
  }
  return (groupsByName, nodesByName, proxyTypes);
}

final _proxyIndexProvider = Provider.autoDispose<_ProxyIndex>(
  (ref) => _indexProxies(ref.watch(groupsProvider)),
);

// The probe follows the user's rules. Its chain is leaf-first and belongs
// only to this running profile, mode and check destination.
final connectionProbeChainProvider = StateProvider<List<String>>((ref) {
  ref.watch(runTimeProvider.select((time) => time != null));
  ref.watch(currentProfileIdProvider);
  ref.watch(patchClashConfigProvider.select((config) => config.mode));
  ref.watch(getRealTestUrlProvider(null));
  return const [];
});

typedef RuntimeOutbound = ({
  String? profileId,
  Mode mode,
  String group,
  String? memberGroup,
  String? provider,
  bool canProbe,
  Proxy proxy,
  String url,
});

/// Resolve the running policy, never the tab being browsed or a saved choice.
/// In rule mode, a policy-group selection is not evidence of the route used by
/// this probe destination, so wait for the Core's observed chain.
final runtimeOutboundProvider = Provider<RuntimeOutbound?>((ref) {
  if (!ref.watch(runTimeProvider.select((time) => time != null))) return null;
  final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
  if (mode == Mode.direct) return null;
  final chain = ref.watch(connectionProbeChainProvider);
  final (groups, nodes, _) = ref.watch(_proxyIndexProvider);
  final observed = chain.reversed.where(groups.containsKey).firstOrNull;
  final terminal = chain.firstOrNull;
  final root =
      observed ??
      (chain.isNotEmpty
          ? terminal
          : mode == Mode.global
          ? GroupName.GLOBAL.name
          : null);
  if (root == null) return null;
  var name = root;
  String? memberGroup;
  String? url;
  final visited = <String>{};
  while (true) {
    if (!visited.add(name)) return null;
    final group = groups[name];
    if (group == null) {
      final proxy = nodes[name];
      if (proxy?.type.toUpperCase() == 'REMATCH' &&
          proxy!.now?.isNotEmpty == true) {
        name = proxy.now!;
        memberGroup = null;
        continue;
      }
      break;
    }
    if (group.testUrl?.isNotEmpty == true) url = group.testUrl;
    // Load balancing has no fixed "now"; only a measured hop is evidence.
    final index = chain.indexOf(name);
    final candidate = index > 0 ? chain[index - 1] : group.realNow;
    final next = group.all.any((proxy) => proxy.name == candidate)
        ? candidate
        : '';
    if (next.isEmpty) return null;
    memberGroup = name;
    name = next;
  }
  final proxy = name == 'DIRECT'
      ? const Proxy(name: 'DIRECT', type: 'Direct')
      : nodes[name];
  if (proxy == null || GroupTypeExtension.getGroupType(proxy.type) != null) {
    return null;
  }
  final providerMatches = ref
      .watch(providersProvider)
      .where(
        (provider) =>
            provider.proxies?.any(
              (item) => item is Map && item['name'] == name,
            ) ==
            true,
      )
      .toList();
  return (
    profileId: ref.watch(currentProfileIdProvider),
    mode: mode,
    group: groups.containsKey(root) ? root : '',
    memberGroup: memberGroup,
    provider: providerMatches.length == 1 ? providerMatches.single.name : null,
    canProbe:
        providerMatches.length < 2 &&
        !providerMatches.any(
          (provider) => provider.vehicleType.toLowerCase() == 'compatible',
        ),
    proxy: proxy,
    url: ref.watch(getRealTestUrlProvider(url)),
  );
});

// A proxy-list test (including a group or same-named provider member) cannot
// replace a measurement for the running route.
final runtimeDelayProvider = StateProvider<({int? ms, DateTime at})?>((ref) {
  ref.watch(runtimeOutboundProvider);
  return null;
});

final runtimeDelayTestingProvider = StateProvider<bool>((ref) {
  ref.watch(runtimeOutboundProvider);
  return false;
});

ProxyCardState _getProxyCardState(
  Map<String, Group> groups,
  Map<String, Proxy> nodes,
  SelectedMap selectedMap,
  ProxyCardState proxyDelayState, [
  Set<String>? visited,
]) {
  if (proxyDelayState.proxyName.isEmpty) return proxyDelayState;
  final name = proxyDelayState.proxyName;
  if (visited != null && !visited.add(name)) return proxyDelayState;
  final group = groups[name];
  if (group == null) {
    final proxy = nodes[name];
    final now = proxy?.now;
    if (proxy != null &&
        proxy.type.toUpperCase() == 'REMATCH' &&
        now != null &&
        now.isNotEmpty &&
        now != proxyDelayState.proxyName) {
      return _getProxyCardState(
        groups,
        nodes,
        selectedMap,
        proxyDelayState.copyWith(proxyName: now),
        visited ?? {name},
      );
    }
    return proxyDelayState;
  }
  final currentSelectedName = group.getCurrentSelectedName(
    selectedMap[proxyDelayState.proxyName] ?? '',
  );
  if (currentSelectedName.isEmpty) {
    return proxyDelayState;
  }
  return _getProxyCardState(
    groups,
    nodes,
    selectedMap,
    proxyDelayState.copyWith(
      proxyName: currentSelectedName,
      testUrl: group.testUrl,
    ),
    visited ?? {name},
  );
}

@riverpod
ProxyCardState getProxyCardState(Ref ref, String proxyName) {
  final (groups, nodes, _) = ref.watch(_proxyIndexProvider);
  final selectedMap = ref.watch(selectedMapProvider);
  return _getProxyCardState(
    groups,
    nodes,
    selectedMap,
    ProxyCardState(proxyName: proxyName),
  );
}

@riverpod
String? getProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(
    selectedMapProvider.select((state) => state[groupName]),
  );
  return proxyName;
}

@riverpod
String? getSelectedProxyName(Ref ref, String groupName) {
  final proxyName = ref.watch(getProxyNameProvider(groupName));
  final group = ref.watch(
    groupsProvider.select((state) => state.getGroup(groupName)),
  );
  return group?.getCurrentSelectedName(proxyName ?? '');
}

@riverpod
class ProfileOverrideState extends _$ProfileOverrideState {
  @override
  ProfileOverrideStateModel build() {
    return ProfileOverrideStateModel(selectedRules: {});
  }

  void updateState(
    ProfileOverrideStateModel? Function(ProfileOverrideStateModel state)
    builder,
  ) {
    final value = builder(state);
    if (value == null) {
      return;
    }
    state = value;
  }
}

@riverpod
OverrideData? getProfileOverrideData(Ref ref, String profileId) {
  return ref.watch(
    profilesProvider.select(
      (state) => state.getProfile(profileId)?.overrideData,
    ),
  );
}

@riverpod
VM2? layoutChange(Ref ref) {
  final viewWidth = ref.watch(viewWidthProvider);
  final textScale = ref.watch(
    themeSettingProvider.select((state) => state.textScale),
  );
  return VM2(a: viewWidth, b: textScale);
}

/// A route identity for diagnostic results, never a routing decision.
final connectionRouteKeyProvider = Provider<Object>((ref) {
  final profile = ref.watch(currentProfileProvider);
  final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
  final running = ref.watch(runTimeProvider.select((s) => s != null));
  final selected = ref.watch(selectedMapProvider);
  final groups = ref.watch(
    groupsProvider.select(
      (groups) =>
          groups.map((g) => '${g.name}\u0000${g.realNow}').join('\u0001'),
    ),
  );
  return (profile?.id, mode, running, selected.toString(), groups);
});

@riverpod
VM2<int, bool> checkIp(Ref ref) {
  final checkIpNum = ref.watch(checkIpNumProvider);
  final containsDetection = ref.watch(
    dashboardStateProvider.select(
      (state) => state.dashboardWidgets.contains(DashboardWidget.startButton),
    ),
  );
  return VM2(a: checkIpNum, b: containsDetection);
}

@riverpod
VM2<int, bool> checkMediaUnlock(Ref ref) {
  final checkIpNum = ref.watch(checkIpNumProvider);
  final containsMediaUnlock = ref.watch(
    dashboardStateProvider.select(
      (state) =>
          state.dashboardWidgets.contains(DashboardWidget.mediaUnlock) ||
          state.dashboardWidgets.contains(DashboardWidget.mediaUnlockSmall),
    ),
  );
  return VM2(a: checkIpNum, b: containsMediaUnlock);
}

/// The platform's Material You palette, **refreshed while the app runs**.
///
/// `globalState.corePalette` is filled once in `state.dart`'s `init()`, which is
/// enough for a cold start but wrong the moment the user changes the wallpaper
/// or the system theme — the app then keeps painting the palette it read at
/// launch until it is restarted. `DynamicColorBuilder` at the app root reports
/// those changes; this provider is where they land.
///
/// Both entries are null on pre-Android-12 and on every non-Android platform
/// (`dynamic_color` documents exactly that), which is also how the settings page
/// tells "Monet is not available here" apart from "the palette happens to be
/// the fallback".
/// `keepAlive` is load-bearing: the palette arrives out-of-band from the
/// platform, so an auto-dispose provider would drop the update as soon as no
/// widget happened to be listening, and the next read would fall back to the
/// stale value captured at launch.
@Riverpod(keepAlive: true)
class DynamicPalette extends _$DynamicPalette {
  @override
  ({ColorScheme? light, ColorScheme? dark}) build() => (
    light: globalState.corePalette?.toColorScheme(brightness: Brightness.light),
    dark: globalState.corePalette?.toColorScheme(brightness: Brightness.dark),
  );

  /// No-op when nothing actually moved: `DynamicColorBuilder` rebuilds on every
  /// platform notification, and writing the same value back would re-run every
  /// `genColorScheme` watcher for nothing.
  void update(ColorScheme? light, ColorScheme? dark) {
    if (state.light == light && state.dark == dark) return;
    state = (light: light, dark: dark);
  }
}

/// Builds the app's [ColorScheme] for [brightness].
///
/// Seed priority follows `ThemeProps.colorSource` (D4.2 §5.2): `fluxora` and
/// `custom` resolve `primaryColor` → Fluxora brand indigo, while `system` resolves
/// `corePalette` → `accentColor` → Flux. Only `system` consults Android Material
/// You, so the brand identity survives on Android. [ignoreConfig] forces the
/// `system` path and an explicit [color] wins over every mode.
///
/// The seed-derived scheme is then re-skinned with the Fluxora surface ladder so
/// the canvas, cards and dividers use the Deep Space / Mist neutrals rather than
/// seed-tinted greys. `pureBlack` is applied by the caller afterwards.
@riverpod
ColorScheme genColorScheme(
  Ref ref,
  Brightness brightness, {
  Color? color,
  bool ignoreConfig = false,
}) {
  final vm3 = ref.watch(
    themeSettingProvider.select(
      (state) => VM3(
        a: state.primaryColor,
        b: state.schemeVariant,
        c: state.colorSource,
      ),
    ),
  );
  final dynamicPalette = ref.watch(dynamicPaletteProvider);
  final variant = vm3.b;
  final source = ignoreConfig == true ? ColorSource.system : vm3.c;

  // `ThemeProps.primaryColor` → Flux preset, falling back to brand indigo for null or legacy teal.
  final isLegacyColor =
      vm3.a != null &&
      (vm3.a == legacyDefaultPrimaryColor ||
          vm3.a!.toUnsigned(32) == legacyDefaultPrimaryColor);
  final configured = (vm3.a == null || isLegacyColor)
      ? FluxoraColors.brandSeed
      : Color(vm3.a!);

  final seed = switch (source) {
    // Brand accent is independent of wallpaper; custom/system choices stay intact.
    ColorSource.fluxora => FluxoraColors.brandSeed,
    // Material You / system dynamic colour stays fully functional here. Read
    // through the provider, not `globalState`, so a wallpaper change is picked
    // up without a restart.
    ColorSource.system =>
      (brightness == Brightness.dark
                  ? dynamicPalette.dark
                  : dynamicPalette.light)
              ?.primary ??
          globalState.accentColor,
    // User-picked colour from the palette picker.
    ColorSource.custom => configured,
  };

  return fluxoraSchemeFromSeed(
    brightness: brightness,
    seed: color ?? seed,
    variant: variant,
    // 品牌配色画设计稿那套中性色；系统取色和用户自选颜色走**完整**方案——
    // 否则"换了颜色"只有按钮和文字动，画布、卡片、分隔线、选中态全是原来的，
    // 用户看到的就是"怎么换都没啥大变化"。
    followSeed: source != ColorSource.fluxora,
  );
}

@riverpod
VM3<String?, String?, Dns?> needSetup(Ref ref) {
  final profileId = ref.watch(currentProfileIdProvider);
  final scriptDigest = ref.watch(
    scriptStateProvider.select((state) {
      final script = state.currentScript;
      return script == null ? null : '${script.id}:${script.digest ?? ''}';
    }),
  );
  final overrideDns = ref.watch(overrideDnsProvider);
  final dns = overrideDns == true
      ? ref.watch(patchClashConfigProvider.select((state) => state.dns))
      : null;
  return VM3(a: profileId, b: scriptDigest, c: dns);
}

@riverpod
Brightness currentBrightness(Ref ref) {
  final themeMode = ref.watch(
    themeSettingProvider.select((state) => state.themeMode),
  );
  final systemBrightness = ref.watch(systemBrightnessProvider);
  return switch (themeMode) {
    ThemeMode.system => systemBrightness,
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
  };
}

@riverpod
VM2<bool, bool> autoSetSystemDnsState(Ref ref) {
  final isStart = ref.watch(runTimeProvider.select((state) => state != null));
  final realTunEnable = ref.watch(realTunEnableProvider);
  final autoSetSystemDns = ref.watch(
    networkSettingProvider.select((state) => state.autoSetSystemDns),
  );
  return VM2(a: isStart ? realTunEnable : false, b: autoSetSystemDns);
}

@riverpod
class Query extends _$Query with AutoDisposeNotifierMixin {
  @override
  String build() => '';
}

final pendingProfileIdProvider = StateProvider<String?>((ref) => null);
