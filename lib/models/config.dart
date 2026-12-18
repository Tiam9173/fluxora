// ignore_for_file: invalid_annotation_target

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'models.dart';
import 'quick_control.dart';

part 'generated/config.freezed.dart';
part 'generated/config.g.dart';

const defaultBypassDomain = [
  '*jd.com',
  '*zhihu.com',
  '*zhimg.com',
  '*360buyimg.com',
  'localhost',
  '*.local',
  '127.*',
  '10.*',
  '172.16.*',
  '172.17.*',
  '172.18.*',
  '172.19.*',
  '172.20.*',
  '172.21.*',
  '172.22.*',
  '172.23.*',
  '172.24.*',
  '172.25.*',
  '172.26.*',
  '172.27.*',
  '172.28.*',
  '172.29.*',
  '172.30.*',
  '172.31.*',
  '192.168.*',
];

const defaultAppSettingProps = AppSettingProps();
const defaultVpnProps = VpnProps();
const defaultNetworkProps = NetworkProps();
const defaultProxiesStyle = ProxiesStyle();
const defaultWindowProps = WindowProps();
const defaultAccessControl = AccessControl();
final defaultThemeProps = ThemeProps(primaryColor: defaultPrimaryColor);

const List<DashboardWidget> defaultDashboardWidgets = [
  // The connection Hero leads the dashboard: appended last, a fresh install
  // needed a scroll before the main switch was visible.
  DashboardWidget.startButton,
  DashboardWidget.networkSpeed,
  DashboardWidget.systemProxyButton,
  DashboardWidget.tunButton,
  DashboardWidget.outboundMode,
  DashboardWidget.intranetIp,
  DashboardWidget.trafficUsage,
  DashboardWidget.memoryInfo,
  DashboardWidget.connectionsCount,
];

const List<DashboardWidget> defaultAndroidDashboardWidgets = [
  // Same reasoning as the desktop list: the Hero comes first.
  DashboardWidget.startButton,
  DashboardWidget.outboundModeV2,
  DashboardWidget.networkSpeed,
  DashboardWidget.trafficUsage,
  DashboardWidget.intranetIp,
  DashboardWidget.connectionsCount,
  DashboardWidget.memoryInfo,
];

List<DashboardWidget> dashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  try {
    return DashboardWidget.unique(
      dashboardWidgets
              ?.map((e) => $enumDecode(_$DashboardWidgetEnumMap, e))
              .toList() ??
          (system.isAndroid
              ? defaultAndroidDashboardWidgets
              : defaultDashboardWidgets),
    );
  } catch (_) {
    return system.isAndroid
        ? defaultAndroidDashboardWidgets
        : defaultDashboardWidgets;
  }
}

List<DashboardWidget> mobileDashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  try {
    return DashboardWidget.unique(
      dashboardWidgets
              ?.map((e) => $enumDecode(_$DashboardWidgetEnumMap, e))
              .toList() ??
          defaultAndroidDashboardWidgets,
    );
  } catch (_) {
    return defaultAndroidDashboardWidgets;
  }
}

List<DashboardWidget> desktopDashboardWidgetsSafeFromJson(
  List<dynamic>? dashboardWidgets,
) {
  try {
    return DashboardWidget.unique(
      dashboardWidgets
              ?.map((e) => $enumDecode(_$DashboardWidgetEnumMap, e))
              .toList() ??
          defaultDashboardWidgets,
    );
  } catch (_) {
    return defaultDashboardWidgets;
  }
}

Map<String, String> dashboardWidgetLayoutsSafeFromJson(
  Map<String, dynamic>? layouts,
) {
  if (layouts == null) return const {};
  final widgetNames = DashboardWidget.values
      .map((widget) => widget.name)
      .toSet();
  final result = <String, String>{};
  for (final entry in layouts.entries) {
    if (!widgetNames.contains(entry.key) ||
        entry.key == DashboardWidget.startButton.name ||
        entry.value is! String) {
      continue;
    }
    final widget = DashboardWidget.values.byName(entry.key);
    final layout = widget.resolveLayout(
      DashboardWidgetLayout.fromName(entry.value as String),
    );
    if (layout != DashboardWidgetLayout.original) {
      result[entry.key] = layout.name;
    }
  }
  return result;
}

const List<MediaPlatform> defaultPinnedMediaPlatforms = [
  MediaPlatform.reddit,
  MediaPlatform.gemini,
  MediaPlatform.cloudflare,
];

List<MediaPlatform> pinnedMediaPlatformsSafeFromJson(
  List<dynamic>? pinnedMediaPlatforms,
) {
  try {
    if (pinnedMediaPlatforms == null) return defaultPinnedMediaPlatforms;
    final list = <MediaPlatform>[];
    for (final e in pinnedMediaPlatforms) {
      final str = e.toString();
      if (str == 'chatgpt') {
        list.add(MediaPlatform.openai);
        continue;
      }
      final p = MediaPlatform.values.where((v) => v.name == str).firstOrNull;
      if (p != null) list.add(p);
    }
    return list.isEmpty ? defaultPinnedMediaPlatforms : list;
  } catch (_) {
    return defaultPinnedMediaPlatforms;
  }
}

@freezed
abstract class AppSettingProps with _$AppSettingProps {
  const factory AppSettingProps({
    String? locale,
    @Default(QuickControlPreferences())
    @JsonKey(fromJson: QuickControlPreferences.fromJson)
    QuickControlPreferences quickControl,
    @Default(defaultDashboardWidgets)
    @JsonKey(fromJson: dashboardWidgetsSafeFromJson)
    List<DashboardWidget> dashboardWidgets,
    @Default(defaultAndroidDashboardWidgets)
    @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)
    List<DashboardWidget> mobileDashboardWidgets,
    @Default(defaultDashboardWidgets)
    @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)
    List<DashboardWidget> desktopDashboardWidgets,
    @Default(<String, String>{})
    @JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson)
    Map<String, String> dashboardWidgetLayouts,
    @Default(defaultPinnedMediaPlatforms)
    @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)
    List<MediaPlatform> pinnedMediaPlatforms,
    @Default(false) bool mediaUnlockExtraDetails,
    @Default(true) bool mediaUnlockRefreshOnNodeChange,
    @Default(true) bool mediaUnlockColorfulIcons,
    @Default(true) bool onlyStatisticsProxy,
    @Default(false) bool autoLaunch,
    @Default(false) bool silentLaunch,
    @Default(false) bool smartDelayLaunch,
    @Default(false) bool autoRun,
    @Default(true) bool openLogs,
    @Default(true) bool closeConnections,
    @Default(defaultTestUrl) String testUrl,
    @Default(defaultNetworkDetectionUrl) String networkDetectionUrl,
    @Default({'country', 'region', 'isp', 'asn', 'domain'})
    Set<String> networkInfoFields,
    // P4 (E-5): the IP reputation section is opt-in. Default OFF means no
    // third-party lookup happens until the user explicitly turns it on.
    @Default(false) bool ipReputationEnabled,

    /// P1 — keep a config even when some rule providers could not be fetched.
    ///
    /// Off by default: any non-empty `setupConfig` message is fatal, which is
    /// what the project has always done. On, a message that consists *only* of
    /// rule-provider warnings is downgraded to a notice and the rest of the
    /// config still applies. Anything unrecognised stays fatal either way.
    @Default(false) bool tolerateRuleProviderErrors,

    /// Which IP-reputation rows the detail view shows.
    ///
    /// Empty means **not customised yet** — the view then shows every field, so
    /// nobody's display changes until they go and pick. Once non-empty it is the
    /// exact list, so a user can hide everything.
    @Default(<String>{}) Set<String> ipReputationFields,
    @Default(false) bool showStartSwitch,
    @Default(true) bool enableNavBarHapticFeedback,
    @Default(true) bool autoCheckUpdate,
    @Default(true) bool showLabel,
    @Default(false) bool disclaimerAccepted,
    @Default(true) bool minimizeOnExit,
    @Default(false) bool hidden,
    @Default(false) bool developerMode,
    @Default(false) bool enableHighRefreshRate,
    @Default(RecoveryStrategy.compatible) RecoveryStrategy recoveryStrategy,
    @Default(false) bool enableHighPriority,
  }) = _AppSettingProps;

  factory AppSettingProps.fromJson(Map<String, Object?> json) =>
      _$AppSettingPropsFromJson(json);

  factory AppSettingProps.safeFromJson(Map<String, Object?>? json) {
    var props = json == null
        ? defaultAppSettingProps
        : AppSettingProps.fromJson(json);

    if (json != null) {
      final oldWidgets = json['dashboardWidgets'];
      if (oldWidgets is List) {
        final parsedOld = dashboardWidgetsSafeFromJson(oldWidgets);
        if (json['mobileDashboardWidgets'] == null) {
          props = props.copyWith(mobileDashboardWidgets: parsedOld);
        }
        if (json['desktopDashboardWidgets'] == null) {
          props = props.copyWith(desktopDashboardWidgets: parsedOld);
        }
      }
    } else if (system.isAndroid) {
      props = props.copyWith(
        mobileDashboardWidgets: defaultAndroidDashboardWidgets,
      );
    }

    return props.copyWith(minimizeOnExit: true, openLogs: true);
  }
}

@freezed
abstract class AccessControl with _$AccessControl {
  const factory AccessControl({
    @Default(false) bool enable,
    @Default(AccessControlMode.rejectSelected) AccessControlMode mode,
    @Default([]) List<String> acceptList,
    @Default([]) List<String> rejectList,
    @Default([]) List<String> manualList,
    @JsonKey(unknownEnumValue: AccessSortType.none)
    @Default(AccessSortType.none)
    AccessSortType sort,
    @Default(false) bool isFilterSystemApp,
    @Default(false) bool isFilterNonInternetApp,
  }) = _AccessControl;

  factory AccessControl.fromJson(Map<String, Object?> json) =>
      _$AccessControlFromJson(json);
}

extension AccessControlExt on AccessControl {
  List<String> get currentList => switch (mode) {
    AccessControlMode.acceptSelected => acceptList,
    AccessControlMode.rejectSelected => rejectList,
  };
}

@freezed
abstract class WindowProps with _$WindowProps {
  const factory WindowProps({
    @Default(910) double width,
    @Default(620) double height,
    double? top,
    double? left,
    @Default(false) bool isPinned,
  }) = _WindowProps;

  factory WindowProps.fromJson(Map<String, Object?>? json) =>
      json == null ? const WindowProps() : _$WindowPropsFromJson(json);
}

@freezed
abstract class VpnProps with _$VpnProps {
  const factory VpnProps({
    @Default(true) bool enable,
    @Default(false) bool systemProxy,
    @Default(false) bool allowBypass,
    @Default(true) bool bypassPrivateRoute,
    @Default(true) bool dozeSuspend,
    @Default(false) bool smartAutoStop,
    @Default('') String smartAutoStopNetworks,
    @Default(false) bool storeFix,
    @Default(false) bool networkFix,
    @Default(false) bool disableQuic,
    @Default(false) bool highPriorityNotification,
    @Default(true) bool networkSpeedNotification,
    @Default(true) bool notificationShowProfile,
    @Default(false) bool notificationShowNode,
    @Default(false) bool excludeChina,

    /// item 6 (Bettbox 1.19.3) — reject loopback traffic aimed at our own
    /// listener ports, so a misrouted packet cannot loop back into the proxy.
    /// Off by default, matching upstream.
    @Default(false) bool loopbackProtection,

    /// item 6 — when the configured mixed proxy port is taken at cold start,
    /// start on the next free port for this session instead of failing.
    /// Disabled by default; when enabled, the alternative is a core that may
    /// not start if another process already owns this port.
    @Default(false) bool portFallback,

    /// 控制器端口（默认 9090）被占用时，本次会话换一个端口。
    ///
    /// 和 [portFallback] 分开：混合端口是给"上网"用的，控制器端口只服务于
    /// App 自己和通知栏卡片，有人希望前者自动避让、后者保持固定便于调试。
    /// 默认关闭，避免未明确开启时改变本机控制器地址。
    @Default(false) bool controllerPortFallback,

    /// 端口被占用、本次会话改用其他端口时，是否弹一条提示。
    ///
    /// 默认关：避让本身是为了"别让内核起不来"，属于静默修好的行为；每次冷启动
    /// 都弹一条对普通用户只是噪声。真正需要它的是排查「LAN 分享地址为什么连
    /// 不上」的人——所以开关放在开发者选项里，而不是常规设置。
    @Default(false) bool portFallbackNotice,
    @Default(false) bool trayEnhancement,
    @Default(TrayClickBehavior.showPanel)
    TrayClickBehavior trayLeftClickBehavior,
    @Default(TrayClickBehavior.showMenu)
    TrayClickBehavior trayRightClickBehavior,
    @Default(false) bool enableTraySpeed,
    @Default(true) bool alwaysShowTitleBar,
    @Default(true) bool quickResponse,
    @Default(defaultAccessControl) AccessControl accessControl,
  }) = _VpnProps;

  factory VpnProps.fromJson(Map<String, Object?> json) =>
      _$VpnPropsFromJson(json);

  factory VpnProps.safeFromJson(Map<String, Object?>? json) {
    return json == null ? defaultVpnProps : VpnProps.fromJson(json);
  }
}

@freezed
abstract class NetworkProps with _$NetworkProps {
  const factory NetworkProps({
    @Default(false) bool systemProxy,
    @Default(defaultBypassDomain) List<String> bypassDomain,
    @Default(true) bool bypassPrivateRoute,
    @Default([]) List<String> bypassPrivateRouteAddress,
    @Default(true) bool autoSetSystemDns,
  }) = _NetworkProps;

  /// item 6 (Bettbox 1.19.4) — the persisted bypass list is not trusted; see
  /// [NetworkPropsSanitize.withoutInvalidBypassEntries].
  ///
  /// Kept expression-bodied on purpose: a block-bodied `fromJson` makes freezed
  /// skip generating `_$NetworkPropsFromJson`, which then breaks
  /// `json_serializable` for every model that nests a `NetworkProps`.
  factory NetworkProps.fromJson(Map<String, Object?>? json) =>
      (json == null ? const NetworkProps() : _$NetworkPropsFromJson(json))
          .withoutInvalidBypassEntries();
}

extension NetworkPropsSanitize on NetworkProps {
  /// Drops bypass entries the Windows system-proxy call cannot accept.
  ///
  /// A bare `::1` in the bypass list makes `InternetSetOption` fail outright,
  /// leaving the system proxy unset rather than merely misconfigured. Fluxora's
  /// own default list never contains it, but a user can type it, paste it, or
  /// import a config that does — so it is filtered on read, mirroring upstream's
  /// `bypassDomainSafeFromJson`.
  ///
  /// Only the exact `::1` form is removed: `127.*`-style wildcards and
  /// `localhost` still cover loopback the way the list intends.
  NetworkProps withoutInvalidBypassEntries() {
    final bypass = bypassDomain.where((e) => e != '::1').toList();
    return bypass.length == bypassDomain.length
        ? this
        : copyWith(bypassDomain: bypass);
  }
}

extension NetworkPropsExt on NetworkProps {
  List<String> get realBypassPrivateRouteAddress {
    if (bypassPrivateRouteAddress.isNotEmpty) return bypassPrivateRouteAddress;
    return system.isDesktop
        ? defaultDesktopBypassPrivateRouteAddress
        : defaultBypassPrivateRouteAddress;
  }
}

@freezed
abstract class ProxiesStyle with _$ProxiesStyle {
  const factory ProxiesStyle({
    @Default(ProxiesType.tab) ProxiesType type,
    @Default(ProxiesSortType.none) ProxiesSortType sortType,
    @Default(ProxiesLayout.standard) ProxiesLayout layout,
    @Default(ProxiesIconStyle.none) ProxiesIconStyle iconStyle,
    @Default(ProxyCardType.shrink) ProxyCardType cardType,
    @Default(DelayAnimationType.none) DelayAnimationType delayAnimation,

    /// item 6 (Bettbox 1.19.4) — show the chosen delay animation on other pages
    /// too, instead of the plain spinner.
    ///
    /// On by default, matching upstream. Turning it off, or leaving the animation
    /// at `none`, restores the previous spinner everywhere.
    @Default(true) bool syncDelayAnimation,
    @Default({}) Map<String, String> iconMap,
    @Default(250) int concurrencyLimit,
    @Default(false) bool showHiddenItems,
    @Default(false) bool hideTimeoutProxies,
    @Default(false) bool hasCustomizedStyle,
  }) = _ProxiesStyle;

  factory ProxiesStyle.fromJson(Map<String, Object?>? json) =>
      json == null ? defaultProxiesStyle : _$ProxiesStyleFromJson(json);
}

extension ProxiesStyleIconExtension on ProxiesStyle {
  ProxiesStyle withGroupIcon(String group, String url) => copyWith(
    iconStyle: iconStyle == ProxiesIconStyle.none
        ? ProxiesIconStyle.standard
        : iconStyle,
    hasCustomizedStyle: true,
    iconMap: setGroupIcon(iconMap, group, url),
  );
}

@freezed
abstract class TextScale with _$TextScale {
  const factory TextScale({
    @Default(false) bool enable,
    @Default(1.0) double scale,
  }) = _TextScale;

  factory TextScale.fromJson(Map<String, Object?> json) =>
      _$TextScaleFromJson(json);
}

@freezed
abstract class ThemeProps with _$ThemeProps {
  const factory ThemeProps({
    int? primaryColor,
    @Default(defaultPrimaryColors) List<int> primaryColors,
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(DynamicSchemeVariant.tonalSpot) DynamicSchemeVariant schemeVariant,

    /// Which colour source seeds the `ColorScheme` (D4.2 §5.2).
    ///
    /// Defaults to [ColorSource.fluxora] so the brand stays in charge — and so
    /// configs written before this field existed keep working: `@Default`
    /// applies whenever the key is absent from JSON.
    @Default(ColorSource.fluxora) ColorSource colorSource,
    @Default(false) bool pureBlack,
    @Default(TextScale()) TextScale textScale,
    @Default(false) bool useDarkIcon,
    @Default('official') String appIconStyle,
    @Default('flow') String notificationIconStyle,
    @JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic)
    @Default(FluxoraSurfaceStyle.hybrid)
    FluxoraSurfaceStyle surfaceStyle,
    @JsonKey(unknownEnumValue: FluxoraMotionStyle.system)
    @Default(FluxoraMotionStyle.system)
    FluxoraMotionStyle motionStyle,
    @Default(.55) double glassIntensity,
    @Default(.5) double glassClarity,
    @Default(.5) double motionIntensity,
    @Default(true) bool launchAnimation,
    @Default(false) bool autoHideNavigationBar,
    @JsonKey(fromJson: ThemeProps.readBackgroundImage) String? backgroundImage,
    @Default(.25) double backgroundBlur,
    @Default(.35) double backgroundShade,
    @Default(.82) double backgroundCardOpacity,
    @Default(false) bool useHarmonyFont,
    @Default(false) bool invertTrayIcon,
  }) = _ThemeProps;

  factory ThemeProps.fromJson(Map<String, Object?> json) =>
      _$ThemePropsFromJson(json);

  // Store an app-owned filename, never a picker path or a remote URL.
  static String? readBackgroundImage(Object? value) =>
      value is String && RegExp(r'^background-[0-9]+\.png$').hasMatch(value)
      ? value
      : null;

  factory ThemeProps.safeFromJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultThemeProps;
    }
    try {
      return ThemeProps.fromJson(migrateColorSource(json));
    } catch (_) {
      return defaultThemeProps;
    }
  }

  static bool _isLegacyPrimaryColor(Object? color) {
    if (color is! num) return false;
    final val = color.toInt();
    return val == legacyDefaultPrimaryColor ||
        val.toUnsigned(32) == legacyDefaultPrimaryColor;
  }

  static const _oldPaletteExamples = [
    0xFF7C75FF,
    0xFF4C8DFF,
    0xFF29D6C7,
    0xFF0E9AA7,
    0xFF34D399,
    0xFFF59E0B,
    0xFF334155,
  ];

  /// Back-fills and normalizes `colorSource` and `primaryColor` for legacy configs,
  /// **without ever overwriting a colour the user picked themselves**.
  ///
  /// Handles unsigned/signed 32-bit legacy Bettbox defaults (0xFF00897B / -16741989),
  /// normalizes legacy primary colors to [defaultPrimaryColor] (Flux Cyan),
  /// upgrades legacy Bettbox teal to `fluxora`, and cleans legacy swatches from `primaryColors`.
  static Map<String, Object?> migrateColorSource(Map<String, Object?> json) {
    final migrated = Map<String, Object?>.from(json);
    final rawPrimary = migrated['primaryColor'];
    final isLegacy = _isLegacyPrimaryColor(rawPrimary);

    if (!migrated.containsKey('colorSource')) {
      if (rawPrimary == null || isLegacy) {
        migrated['colorSource'] = ColorSource.fluxora.name;
        migrated['primaryColor'] = defaultPrimaryColor;
      } else {
        migrated['colorSource'] = ColorSource.custom.name;
      }
    } else {
      if (isLegacy) {
        migrated['primaryColor'] = defaultPrimaryColor;
        if (migrated['colorSource'] == ColorSource.custom.name) {
          migrated['colorSource'] = ColorSource.fluxora.name;
        }
      }
    }

    final rawColors = migrated['primaryColors'];
    if (rawColors is List) {
      final oldExamples = rawColors.take(_oldPaletteExamples.length).toList();
      final hasDefaultPrefix = intListEquality.equals(
        oldExamples.whereType<int>().toList(),
        _oldPaletteExamples,
      );
      // An exact prefix distinguishes the shipped examples from a curated list.
      final saved = hasDefaultPrefix
          ? [
              if (migrated['colorSource'] == ColorSource.custom.name &&
                  _oldPaletteExamples.contains(rawPrimary))
                rawPrimary,
              ...rawColors.skip(_oldPaletteExamples.length),
            ]
          : rawColors;
      bool hasLegacy = false;
      final newColors = saved.map((c) {
        if (_isLegacyPrimaryColor(c)) {
          hasLegacy = true;
          return defaultPrimaryColor;
        }
        return c;
      }).toList();
      if (hasLegacy || hasDefaultPrefix) {
        migrated['primaryColors'] = newColors;
      }
    }

    return migrated;
  }
}

@freezed
abstract class ScriptProps with _$ScriptProps {
  const factory ScriptProps({
    String? currentId,
    @Default([]) List<Script> scripts,
  }) = _ScriptProps;

  factory ScriptProps.fromJson(Map<String, Object?> json) =>
      _$ScriptPropsFromJson(json);
}

extension ScriptPropsExt on ScriptProps {
  String? get realId {
    final index = scripts.indexWhere((script) => script.id == currentId);
    if (index != -1) {
      return currentId;
    }
    return null;
  }

  Script? get currentScript {
    final index = scripts.indexWhere((script) => script.id == currentId);
    if (index != -1) {
      return scripts[index];
    }
    return null;
  }

  /// P1 ② — move legacy inline content into side files so the config JSON
  /// stays small no matter how large the scripts are. Runs on every config
  /// load; a no-op once migrated (idempotent: all content already empty).
  Future<ScriptProps> externalize() async {
    final next = <Script>[];
    var changed = false;
    for (final script in scripts) {
      if (script.content.isEmpty) {
        final checked = script.id == currentId
            ? await script.refreshCompatibility()
            : script;
        next.add(checked);
        changed |= !identical(checked, script);
        continue;
      }
      try {
        next.add(await script.writeContent(script.content));
        changed = true;
      } catch (e) {
        commonPrint.log('Failed to store script ${script.label}: $e');
        next.add(script);
      }
    }
    return changed ? copyWith(scripts: next) : this;
  }
}

// `full` remains readable for existing backups and maps to custom merging.
enum AggregateMode { nodePool, full, custom }

enum AggregateScriptTiming { before, after }

@freezed
abstract class AggregateProfile with _$AggregateProfile {
  const factory AggregateProfile({
    required String id,
    required String name,
    String? profileId,
    String? baseProfileId,
    @Default([]) List<String> memberIds,
    @Default(false) bool hideSourceProfiles,
    AggregateMode? mode,
    AggregateScriptTiming? scriptTiming,
    bool? mergeNodes,
    bool? mergeGroups,
    bool? mergeRules,
    bool? mergeRuleProviders,
    bool? mergeMemberScripts,
    bool? applyNodeOverrides,
    OverrideData? overrideData,
  }) = _AggregateProfile;

  factory AggregateProfile.fromJson(Map<String, Object?> json) =>
      _$AggregateProfileFromJson(json);
}

@freezed
abstract class Config with _$Config {
  const factory Config({
    @JsonKey(fromJson: AppSettingProps.safeFromJson)
    @Default(defaultAppSettingProps)
    AppSettingProps appSetting,
    @Default([]) List<Profile> profiles,
    @Default([]) List<HotKeyAction> hotKeyActions,
    @Default(AggregateMode.nodePool) AggregateMode aggregateMode,
    @Default(AggregateScriptTiming.after)
    AggregateScriptTiming aggregateScriptTiming,
    @Default(true) bool aggregateMergeNodes,
    @Default(true) bool aggregateMergeGroups,
    @Default(true) bool aggregateMergeRules,
    @Default(true) bool aggregateMergeRuleProviders,
    @Default(true) bool aggregateMergeMemberScripts,
    @Default(true) bool aggregateApplyNodeOverrides,
    @Default(OverrideData()) OverrideData aggregateOverrideData,
    @Default([]) List<AggregateProfile> aggregates,
    String? currentAggregateId,
    String? currentProfileId,
    @Default(false) bool overrideDns,
    @Default(false) bool overrideNtp,
    @Default(false) bool overrideSniffer,
    @Default(false) bool overrideTunnel,
    @Default(false) bool overrideExperimental,
    @Default(true) bool overrideTestUrl,
    DAV? dav,
    @Default(defaultNetworkProps) NetworkProps networkProps,
    @JsonKey(fromJson: VpnProps.safeFromJson)
    @Default(defaultVpnProps)
    VpnProps vpnProps,
    @JsonKey(fromJson: ThemeProps.safeFromJson) required ThemeProps themeProps,
    @Default(defaultProxiesStyle) ProxiesStyle proxiesStyle,
    @Default(defaultWindowProps) WindowProps windowProps,
    @JsonKey(fromJson: ClashConfig.safeFormJson)
    @Default(defaultClashConfig)
    ClashConfig patchClashConfig,
    @Default(ScriptProps()) ScriptProps scriptProps,
    @Default('') String nodeExcludeFilter,
    @Default(5000) int healthCheckTimeout,
  }) = _Config;

  factory Config.fromJson(Map<String, Object?> json) => _$ConfigFromJson(json);

  factory Config.compatibleFromJson(Map<String, Object?> json) {
    try {
      final accessControlMap = json['accessControl'];
      final isAccessControl = json['isAccessControl'];
      if (accessControlMap != null) {
        (accessControlMap as Map)['enable'] = isAccessControl;
        if (json['vpnProps'] != null) {
          (json['vpnProps'] as Map)['accessControl'] = accessControlMap;
        }
      }
    } catch (_) {}

    // Migrate legacy AccessControl sort values: 'name' -> 'none', 'time' -> 'updateTime'
    try {
      void migrateSort(dynamic accessControl) {
        if (accessControl is Map) {
          final sort = accessControl['sort'];
          if (sort == 'name') {
            accessControl['sort'] = 'none';
          } else if (sort == 'time') {
            accessControl['sort'] = 'updateTime';
          }
        }
      }

      migrateSort(json['accessControl']);
      if (json['vpnProps'] is Map) {
        migrateSort((json['vpnProps'] as Map)['accessControl']);
      }
    } catch (_) {}

    // Migrate legacy int profile IDs to string
    try {
      final currentProfileId = json['currentProfileId'];
      if (currentProfileId != null && currentProfileId is int) {
        json['currentProfileId'] = currentProfileId.toString();
      }
    } catch (_) {}

    try {
      final profiles = json['profiles'];
      if (profiles != null && profiles is List) {
        for (final profile in profiles) {
          if (profile is Map) {
            final id = profile['id'];
            if (id != null && id is int) {
              profile['id'] = id.toString();
            }
          }
        }
      }
    } catch (_) {}

    return Config.fromJson({
      ...json,
      'proxiesStyle': _recoverDisplayFields(
        json['proxiesStyle'],
        ProxiesStyle.fromJson,
      ),
      'windowProps': _recoverDisplayFields(
        json['windowProps'],
        WindowProps.fromJson,
      ),
    });
  }
}

// Only display preferences may recover field by field. Invalid network,
// subscription and script data must still fail validation rather than disappear.
Map<String, dynamic>? _recoverDisplayFields(
  Object? value,
  Object Function(Map<String, dynamic>) decode,
) {
  if (value == null) return null;
  if (value is! Map<String, dynamic>) return {};
  try {
    decode(value);
    return value;
  } catch (_) {
    final recovered = <String, dynamic>{};
    for (final entry in value.entries) {
      try {
        decode({entry.key: entry.value});
        recovered[entry.key] = entry.value;
      } catch (_) {
        // Omission restores this field's model default, preserving its siblings.
      }
    }
    return recovered;
  }
}

extension ConfigExt on Config {
  AggregateProfile? aggregateForProfile(String? profileId) {
    if (profileId == null) return null;
    for (final aggregate in aggregates) {
      if (aggregate.profileId == profileId) return aggregate;
    }
    return null;
  }

  /// Give each aggregate a normal selectable profile, keeping its source intact.
  /// Existing named/legacy aggregates are migrated once and remain editable.
  Config withAggregateProfiles() {
    var nextAggregates = aggregates;
    if (nextAggregates.isEmpty && profiles.any((p) => p.joinAggregate)) {
      nextAggregates = [
        AggregateProfile(
          id: utils.uuidV4,
          name: (appSetting.locale ?? '').startsWith('zh')
              ? '订阅聚合'
              : 'Aggregate',
          baseProfileId: currentProfileId,
          memberIds: profiles
              .where((p) => p.joinAggregate)
              .map((p) => p.id)
              .toList(),
        ),
      ];
    }
    if (nextAggregates.isEmpty) return this;
    final nextProfiles = [...profiles];
    final oldAggregate =
        currentAggregateId ??
        (aggregates.isEmpty ? nextAggregates.first.id : null);
    final updated = <AggregateProfile>[];
    final sourceIds = <String>{
      for (final aggregate in nextAggregates) ...[
        if (aggregate.baseProfileId != null) aggregate.baseProfileId!,
        ...aggregate.memberIds,
      ],
    };
    final claimedIds = <String>{};
    for (final aggregate in nextAggregates) {
      final mode = aggregate.mode ?? aggregateMode;
      final independent = aggregate.copyWith(
        mode: mode == AggregateMode.full ? AggregateMode.custom : mode,
        scriptTiming: AggregateScriptTiming.after,
        mergeNodes: mode == AggregateMode.full
            ? false
            : aggregate.mergeNodes ?? aggregateMergeNodes,
        mergeGroups: aggregate.mergeGroups ?? aggregateMergeGroups,
        mergeRules: aggregate.mergeRules ?? aggregateMergeRules,
        mergeRuleProviders:
            aggregate.mergeRuleProviders ?? aggregateMergeRuleProviders,
        mergeMemberScripts: false,
        applyNodeOverrides:
            aggregate.applyNodeOverrides ?? aggregateApplyNodeOverrides,
        overrideData: aggregate.overrideData ?? aggregateOverrideData,
      );
      final existing = nextProfiles.getProfile(aggregate.profileId);
      if (existing != null &&
          RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(existing.id) &&
          existing.url.isEmpty &&
          !sourceIds.contains(existing.id) &&
          claimedIds.add(existing.id)) {
        final index = nextProfiles.indexOf(existing);
        nextProfiles[index] = existing.copyWith(label: aggregate.name);
        updated.add(independent);
        continue;
      }
      final baseId =
          aggregate.baseProfileId ??
          (aggregateForProfile(currentProfileId) == null
              ? currentProfileId
              : currentAggregate?.baseProfileId);
      final base = profiles.getProfile(baseId);
      // Missing sources remain visible and repairable. Never reuse an imported
      // ID as a path or turn a source subscription into a generated profile.
      final id = utils.uuidV4;
      claimedIds.add(id);
      nextProfiles.add(
        (base ?? Profile.normal()).copyWith(
          id: id,
          label: aggregate.name,
          url: '',
          portalUrl: '',
          portalLabel: '',
          portalSource: ProfilePortalSource.unset,
          subscriptionInfo: null,
          autoUpdate: false,
          joinAggregate: false,
          ageSecretKey: null,
        ),
      );
      updated.add(independent.copyWith(profileId: id, baseProfileId: baseId));
    }
    final oldSelection = nextAggregates
        .where((a) => a.id == oldAggregate)
        .firstOrNull;
    final active =
        updated.where((a) => a.profileId == currentProfileId).firstOrNull ??
        (oldSelection != null &&
                (oldSelection.profileId == null ||
                    oldSelection.profileId == currentProfileId)
            ? updated.where((a) => a.id == oldAggregate).firstOrNull
            : null);
    return copyWith(
      aggregateMode: aggregateMode == AggregateMode.full
          ? AggregateMode.custom
          : aggregateMode,
      aggregateScriptTiming: AggregateScriptTiming.after,
      aggregateMergeNodes: aggregateMode == AggregateMode.full
          ? false
          : aggregateMergeNodes,
      aggregateMergeMemberScripts: false,
      profiles: nextProfiles
          .map((p) => p.copyWith(joinAggregate: false))
          .toList(),
      aggregates: updated,
      currentAggregateId: active?.id,
      currentProfileId: active?.profileId ?? currentProfileId,
    );
  }

  Profile? get currentProfile {
    return profiles.getProfile(currentProfileId);
  }

  AggregateProfile? get currentAggregate {
    final selected = aggregateForProfile(currentProfileId);
    if (selected != null) return selected;
    final id = currentAggregateId;
    if (id == null || id.isEmpty) return null;
    for (final aggregate in aggregates) {
      if (aggregate.id == id && aggregate.profileId == null) return aggregate;
    }
    return null;
  }

  AggregateMode get effectiveAggregateMode {
    final mode = currentAggregate?.mode ?? aggregateMode;
    return mode == AggregateMode.full ? AggregateMode.custom : mode;
  }

  AggregateScriptTiming get effectiveScriptTiming =>
      AggregateScriptTiming.after;

  bool get effectiveMergeNodes =>
      (currentAggregate?.mode ?? aggregateMode) == AggregateMode.full
      ? false
      : currentAggregate?.mergeNodes ?? aggregateMergeNodes;

  bool get effectiveMergeGroups =>
      currentAggregate?.mergeGroups ?? aggregateMergeGroups;

  bool get effectiveMergeRules =>
      currentAggregate?.mergeRules ?? aggregateMergeRules;

  bool get effectiveMergeRuleProviders =>
      currentAggregate?.mergeRuleProviders ?? aggregateMergeRuleProviders;

  bool get effectiveApplyNodeOverrides =>
      currentAggregate?.applyNodeOverrides ?? aggregateApplyNodeOverrides;

  OverrideData get effectiveAggregateOverride =>
      currentAggregate?.overrideData ?? aggregateOverrideData;
}
