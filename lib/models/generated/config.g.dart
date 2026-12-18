// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettingProps _$AppSettingPropsFromJson(
  Map<String, dynamic> json,
) => _AppSettingProps(
  locale: json['locale'] as String?,
  quickControl: json['quickControl'] == null
      ? const QuickControlPreferences()
      : QuickControlPreferences.fromJson(json['quickControl']),
  dashboardWidgets: json['dashboardWidgets'] == null
      ? defaultDashboardWidgets
      : dashboardWidgetsSafeFromJson(json['dashboardWidgets'] as List?),
  mobileDashboardWidgets: json['mobileDashboardWidgets'] == null
      ? defaultAndroidDashboardWidgets
      : mobileDashboardWidgetsSafeFromJson(
          json['mobileDashboardWidgets'] as List?,
        ),
  desktopDashboardWidgets: json['desktopDashboardWidgets'] == null
      ? defaultDashboardWidgets
      : desktopDashboardWidgetsSafeFromJson(
          json['desktopDashboardWidgets'] as List?,
        ),
  dashboardWidgetLayouts: json['dashboardWidgetLayouts'] == null
      ? const <String, String>{}
      : dashboardWidgetLayoutsSafeFromJson(
          json['dashboardWidgetLayouts'] as Map<String, dynamic>?,
        ),
  pinnedMediaPlatforms: json['pinnedMediaPlatforms'] == null
      ? defaultPinnedMediaPlatforms
      : pinnedMediaPlatformsSafeFromJson(json['pinnedMediaPlatforms'] as List?),
  mediaUnlockExtraDetails: json['mediaUnlockExtraDetails'] as bool? ?? false,
  mediaUnlockRefreshOnNodeChange:
      json['mediaUnlockRefreshOnNodeChange'] as bool? ?? true,
  mediaUnlockColorfulIcons: json['mediaUnlockColorfulIcons'] as bool? ?? true,
  onlyStatisticsProxy: json['onlyStatisticsProxy'] as bool? ?? true,
  autoLaunch: json['autoLaunch'] as bool? ?? false,
  silentLaunch: json['silentLaunch'] as bool? ?? false,
  smartDelayLaunch: json['smartDelayLaunch'] as bool? ?? false,
  autoRun: json['autoRun'] as bool? ?? false,
  openLogs: json['openLogs'] as bool? ?? true,
  closeConnections: json['closeConnections'] as bool? ?? true,
  testUrl: json['testUrl'] as String? ?? defaultTestUrl,
  networkDetectionUrl:
      json['networkDetectionUrl'] as String? ?? defaultNetworkDetectionUrl,
  networkInfoFields:
      (json['networkInfoFields'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toSet() ??
      const {'country', 'region', 'isp', 'asn', 'domain'},
  ipReputationEnabled: json['ipReputationEnabled'] as bool? ?? false,
  tolerateRuleProviderErrors:
      json['tolerateRuleProviderErrors'] as bool? ?? false,
  ipReputationFields:
      (json['ipReputationFields'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toSet() ??
      const <String>{},
  showStartSwitch: json['showStartSwitch'] as bool? ?? false,
  enableNavBarHapticFeedback:
      json['enableNavBarHapticFeedback'] as bool? ?? true,
  autoCheckUpdate: json['autoCheckUpdate'] as bool? ?? true,
  showLabel: json['showLabel'] as bool? ?? true,
  disclaimerAccepted: json['disclaimerAccepted'] as bool? ?? false,
  minimizeOnExit: json['minimizeOnExit'] as bool? ?? true,
  hidden: json['hidden'] as bool? ?? false,
  developerMode: json['developerMode'] as bool? ?? false,
  enableHighRefreshRate: json['enableHighRefreshRate'] as bool? ?? false,
  recoveryStrategy:
      $enumDecodeNullable(
        _$RecoveryStrategyEnumMap,
        json['recoveryStrategy'],
      ) ??
      RecoveryStrategy.compatible,
  enableHighPriority: json['enableHighPriority'] as bool? ?? false,
);

Map<String, dynamic> _$AppSettingPropsToJson(_AppSettingProps instance) =>
    <String, dynamic>{
      'locale': instance.locale,
      'quickControl': instance.quickControl,
      'dashboardWidgets': instance.dashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'mobileDashboardWidgets': instance.mobileDashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'desktopDashboardWidgets': instance.desktopDashboardWidgets
          .map((e) => _$DashboardWidgetEnumMap[e]!)
          .toList(),
      'dashboardWidgetLayouts': instance.dashboardWidgetLayouts,
      'pinnedMediaPlatforms': instance.pinnedMediaPlatforms
          .map((e) => _$MediaPlatformEnumMap[e]!)
          .toList(),
      'mediaUnlockExtraDetails': instance.mediaUnlockExtraDetails,
      'mediaUnlockRefreshOnNodeChange': instance.mediaUnlockRefreshOnNodeChange,
      'mediaUnlockColorfulIcons': instance.mediaUnlockColorfulIcons,
      'onlyStatisticsProxy': instance.onlyStatisticsProxy,
      'autoLaunch': instance.autoLaunch,
      'silentLaunch': instance.silentLaunch,
      'smartDelayLaunch': instance.smartDelayLaunch,
      'autoRun': instance.autoRun,
      'openLogs': instance.openLogs,
      'closeConnections': instance.closeConnections,
      'testUrl': instance.testUrl,
      'networkDetectionUrl': instance.networkDetectionUrl,
      'networkInfoFields': instance.networkInfoFields.toList(),
      'ipReputationEnabled': instance.ipReputationEnabled,
      'tolerateRuleProviderErrors': instance.tolerateRuleProviderErrors,
      'ipReputationFields': instance.ipReputationFields.toList(),
      'showStartSwitch': instance.showStartSwitch,
      'enableNavBarHapticFeedback': instance.enableNavBarHapticFeedback,
      'autoCheckUpdate': instance.autoCheckUpdate,
      'showLabel': instance.showLabel,
      'disclaimerAccepted': instance.disclaimerAccepted,
      'minimizeOnExit': instance.minimizeOnExit,
      'hidden': instance.hidden,
      'developerMode': instance.developerMode,
      'enableHighRefreshRate': instance.enableHighRefreshRate,
      'recoveryStrategy': _$RecoveryStrategyEnumMap[instance.recoveryStrategy]!,
      'enableHighPriority': instance.enableHighPriority,
    };

const _$RecoveryStrategyEnumMap = {
  RecoveryStrategy.compatible: 'compatible',
  RecoveryStrategy.override: 'override',
};

const _$DashboardWidgetEnumMap = {
  DashboardWidget.networkSpeed: 'networkSpeed',
  DashboardWidget.networkSpeedSmall: 'networkSpeedSmall',
  DashboardWidget.outboundModeV2: 'outboundModeV2',
  DashboardWidget.outboundMode: 'outboundMode',
  DashboardWidget.trafficUsage: 'trafficUsage',
  DashboardWidget.networkDetection: 'networkDetection',
  DashboardWidget.tunButton: 'tunButton',
  DashboardWidget.vpnButton: 'vpnButton',
  DashboardWidget.systemProxyButton: 'systemProxyButton',
  DashboardWidget.intranetIp: 'intranetIp',
  DashboardWidget.profileConfig: 'profileConfig',
  DashboardWidget.memoryInfo: 'memoryInfo',
  DashboardWidget.connectionsCount: 'connectionsCount',
  DashboardWidget.ipv6Switch: 'ipv6Switch',
  DashboardWidget.wakelockSwitch: 'wakelockSwitch',
  DashboardWidget.dnsOverride: 'dnsOverride',
  DashboardWidget.snifferOverride: 'snifferOverride',
  DashboardWidget.ntpOverride: 'ntpOverride',
  DashboardWidget.providersInfo: 'providersInfo',
  DashboardWidget.fcmStatus: 'fcmStatus',
  DashboardWidget.onlinePanel: 'onlinePanel',
  DashboardWidget.mediaUnlock: 'mediaUnlock',
  DashboardWidget.mediaUnlockSmall: 'mediaUnlockSmall',
  DashboardWidget.startButton: 'startButton',
};

const _$MediaPlatformEnumMap = {
  MediaPlatform.openai: 'openai',
  MediaPlatform.claude: 'claude',
  MediaPlatform.gemini: 'gemini',
  MediaPlatform.grok: 'grok',
  MediaPlatform.openrouter: 'openrouter',
  MediaPlatform.poe: 'poe',
  MediaPlatform.suno: 'suno',
  MediaPlatform.cloudflare: 'cloudflare',
  MediaPlatform.perplexity: 'perplexity',
  MediaPlatform.netflix: 'netflix',
  MediaPlatform.disney: 'disney',
  MediaPlatform.youtube: 'youtube',
  MediaPlatform.spotify: 'spotify',
  MediaPlatform.tiktok: 'tiktok',
  MediaPlatform.iqiyi: 'iqiyi',
  MediaPlatform.crunchyroll: 'crunchyroll',
  MediaPlatform.missav: 'missav',
  MediaPlatform.ehentai: 'ehentai',
  MediaPlatform.qqnews: 'qqnews',
  MediaPlatform.alidnsprobe: 'alidnsprobe',
  MediaPlatform.netease: 'netease',
  MediaPlatform.bytedance: 'bytedance',
  MediaPlatform.bilibili: 'bilibili',
  MediaPlatform.cloudflarecn: 'cloudflarecn',
  MediaPlatform.reddit: 'reddit',
  MediaPlatform.x: 'x',
  MediaPlatform.discord: 'discord',
  MediaPlatform.v2ex: 'v2ex',
  MediaPlatform.medium: 'medium',
  MediaPlatform.stackoverflow: 'stackoverflow',
  MediaPlatform.quora: 'quora',
  MediaPlatform.telegram: 'telegram',
  MediaPlatform.github: 'github',
  MediaPlatform.wikipedia: 'wikipedia',
  MediaPlatform.apple: 'apple',
  MediaPlatform.onetrust: 'onetrust',
  MediaPlatform.gitlab: 'gitlab',
  MediaPlatform.npm: 'npm',
  MediaPlatform.cdnjs: 'cdnjs',
  MediaPlatform.unpkg: 'unpkg',
  MediaPlatform.nodejs: 'nodejs',
  MediaPlatform.steam: 'steam',
  MediaPlatform.epic: 'epic',
  MediaPlatform.ubisoft: 'ubisoft',
  MediaPlatform.humblebundle: 'humblebundle',
  MediaPlatform.coinbase: 'coinbase',
  MediaPlatform.okx: 'okx',
  MediaPlatform.kraken: 'kraken',
  MediaPlatform.cryptocom: 'cryptocom',
  MediaPlatform.phantom: 'phantom',
  MediaPlatform.paypal: 'paypal',
  MediaPlatform.mytvsuper: 'mytvsuper',
  MediaPlatform.viutv: 'viutv',
  MediaPlatform.hoytv: 'hoytv',
  MediaPlatform.rthk: 'rthk',
};

_AccessControl _$AccessControlFromJson(Map<String, dynamic> json) =>
    _AccessControl(
      enable: json['enable'] as bool? ?? false,
      mode:
          $enumDecodeNullable(_$AccessControlModeEnumMap, json['mode']) ??
          AccessControlMode.rejectSelected,
      acceptList:
          (json['acceptList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rejectList:
          (json['rejectList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      manualList:
          (json['manualList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      sort:
          $enumDecodeNullable(
            _$AccessSortTypeEnumMap,
            json['sort'],
            unknownValue: AccessSortType.none,
          ) ??
          AccessSortType.none,
      isFilterSystemApp: json['isFilterSystemApp'] as bool? ?? false,
      isFilterNonInternetApp: json['isFilterNonInternetApp'] as bool? ?? false,
    );

Map<String, dynamic> _$AccessControlToJson(_AccessControl instance) =>
    <String, dynamic>{
      'enable': instance.enable,
      'mode': _$AccessControlModeEnumMap[instance.mode]!,
      'acceptList': instance.acceptList,
      'rejectList': instance.rejectList,
      'manualList': instance.manualList,
      'sort': _$AccessSortTypeEnumMap[instance.sort]!,
      'isFilterSystemApp': instance.isFilterSystemApp,
      'isFilterNonInternetApp': instance.isFilterNonInternetApp,
    };

const _$AccessControlModeEnumMap = {
  AccessControlMode.acceptSelected: 'acceptSelected',
  AccessControlMode.rejectSelected: 'rejectSelected',
};

const _$AccessSortTypeEnumMap = {
  AccessSortType.none: 'none',
  AccessSortType.installTime: 'installTime',
  AccessSortType.updateTime: 'updateTime',
};

_WindowProps _$WindowPropsFromJson(Map<String, dynamic> json) => _WindowProps(
  width: (json['width'] as num?)?.toDouble() ?? 910,
  height: (json['height'] as num?)?.toDouble() ?? 620,
  top: (json['top'] as num?)?.toDouble(),
  left: (json['left'] as num?)?.toDouble(),
  isPinned: json['isPinned'] as bool? ?? false,
);

Map<String, dynamic> _$WindowPropsToJson(_WindowProps instance) =>
    <String, dynamic>{
      'width': instance.width,
      'height': instance.height,
      'top': instance.top,
      'left': instance.left,
      'isPinned': instance.isPinned,
    };

_VpnProps _$VpnPropsFromJson(Map<String, dynamic> json) => _VpnProps(
  enable: json['enable'] as bool? ?? true,
  systemProxy: json['systemProxy'] as bool? ?? false,
  allowBypass: json['allowBypass'] as bool? ?? false,
  bypassPrivateRoute: json['bypassPrivateRoute'] as bool? ?? true,
  dozeSuspend: json['dozeSuspend'] as bool? ?? true,
  smartAutoStop: json['smartAutoStop'] as bool? ?? false,
  smartAutoStopNetworks: json['smartAutoStopNetworks'] as String? ?? '',
  storeFix: json['storeFix'] as bool? ?? false,
  networkFix: json['networkFix'] as bool? ?? false,
  disableQuic: json['disableQuic'] as bool? ?? false,
  highPriorityNotification: json['highPriorityNotification'] as bool? ?? false,
  networkSpeedNotification: json['networkSpeedNotification'] as bool? ?? true,
  notificationShowProfile: json['notificationShowProfile'] as bool? ?? true,
  notificationShowNode: json['notificationShowNode'] as bool? ?? false,
  excludeChina: json['excludeChina'] as bool? ?? false,
  loopbackProtection: json['loopbackProtection'] as bool? ?? false,
  portFallback: json['portFallback'] as bool? ?? false,
  controllerPortFallback: json['controllerPortFallback'] as bool? ?? false,
  portFallbackNotice: json['portFallbackNotice'] as bool? ?? false,
  trayEnhancement: json['trayEnhancement'] as bool? ?? false,
  trayLeftClickBehavior:
      $enumDecodeNullable(
        _$TrayClickBehaviorEnumMap,
        json['trayLeftClickBehavior'],
      ) ??
      TrayClickBehavior.showPanel,
  trayRightClickBehavior:
      $enumDecodeNullable(
        _$TrayClickBehaviorEnumMap,
        json['trayRightClickBehavior'],
      ) ??
      TrayClickBehavior.showMenu,
  enableTraySpeed: json['enableTraySpeed'] as bool? ?? false,
  alwaysShowTitleBar: json['alwaysShowTitleBar'] as bool? ?? true,
  quickResponse: json['quickResponse'] as bool? ?? true,
  accessControl: json['accessControl'] == null
      ? defaultAccessControl
      : AccessControl.fromJson(json['accessControl'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VpnPropsToJson(_VpnProps instance) => <String, dynamic>{
  'enable': instance.enable,
  'systemProxy': instance.systemProxy,
  'allowBypass': instance.allowBypass,
  'bypassPrivateRoute': instance.bypassPrivateRoute,
  'dozeSuspend': instance.dozeSuspend,
  'smartAutoStop': instance.smartAutoStop,
  'smartAutoStopNetworks': instance.smartAutoStopNetworks,
  'storeFix': instance.storeFix,
  'networkFix': instance.networkFix,
  'disableQuic': instance.disableQuic,
  'highPriorityNotification': instance.highPriorityNotification,
  'networkSpeedNotification': instance.networkSpeedNotification,
  'notificationShowProfile': instance.notificationShowProfile,
  'notificationShowNode': instance.notificationShowNode,
  'excludeChina': instance.excludeChina,
  'loopbackProtection': instance.loopbackProtection,
  'portFallback': instance.portFallback,
  'controllerPortFallback': instance.controllerPortFallback,
  'portFallbackNotice': instance.portFallbackNotice,
  'trayEnhancement': instance.trayEnhancement,
  'trayLeftClickBehavior':
      _$TrayClickBehaviorEnumMap[instance.trayLeftClickBehavior]!,
  'trayRightClickBehavior':
      _$TrayClickBehaviorEnumMap[instance.trayRightClickBehavior]!,
  'enableTraySpeed': instance.enableTraySpeed,
  'alwaysShowTitleBar': instance.alwaysShowTitleBar,
  'quickResponse': instance.quickResponse,
  'accessControl': instance.accessControl,
};

const _$TrayClickBehaviorEnumMap = {
  TrayClickBehavior.showPanel: 'showPanel',
  TrayClickBehavior.showMenu: 'showMenu',
};

_NetworkProps _$NetworkPropsFromJson(Map<String, dynamic> json) =>
    _NetworkProps(
      systemProxy: json['systemProxy'] as bool? ?? false,
      bypassDomain:
          (json['bypassDomain'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          defaultBypassDomain,
      bypassPrivateRoute: json['bypassPrivateRoute'] as bool? ?? true,
      bypassPrivateRouteAddress:
          (json['bypassPrivateRouteAddress'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      autoSetSystemDns: json['autoSetSystemDns'] as bool? ?? true,
    );

Map<String, dynamic> _$NetworkPropsToJson(_NetworkProps instance) =>
    <String, dynamic>{
      'systemProxy': instance.systemProxy,
      'bypassDomain': instance.bypassDomain,
      'bypassPrivateRoute': instance.bypassPrivateRoute,
      'bypassPrivateRouteAddress': instance.bypassPrivateRouteAddress,
      'autoSetSystemDns': instance.autoSetSystemDns,
    };

_ProxiesStyle _$ProxiesStyleFromJson(Map<String, dynamic> json) =>
    _ProxiesStyle(
      type:
          $enumDecodeNullable(_$ProxiesTypeEnumMap, json['type']) ??
          ProxiesType.tab,
      sortType:
          $enumDecodeNullable(_$ProxiesSortTypeEnumMap, json['sortType']) ??
          ProxiesSortType.none,
      layout:
          $enumDecodeNullable(_$ProxiesLayoutEnumMap, json['layout']) ??
          ProxiesLayout.standard,
      iconStyle:
          $enumDecodeNullable(_$ProxiesIconStyleEnumMap, json['iconStyle']) ??
          ProxiesIconStyle.none,
      cardType:
          $enumDecodeNullable(_$ProxyCardTypeEnumMap, json['cardType']) ??
          ProxyCardType.shrink,
      delayAnimation:
          $enumDecodeNullable(
            _$DelayAnimationTypeEnumMap,
            json['delayAnimation'],
          ) ??
          DelayAnimationType.none,
      syncDelayAnimation: json['syncDelayAnimation'] as bool? ?? true,
      iconMap:
          (json['iconMap'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      concurrencyLimit: (json['concurrencyLimit'] as num?)?.toInt() ?? 250,
      showHiddenItems: json['showHiddenItems'] as bool? ?? false,
      hideTimeoutProxies: json['hideTimeoutProxies'] as bool? ?? false,
      hasCustomizedStyle: json['hasCustomizedStyle'] as bool? ?? false,
    );

Map<String, dynamic> _$ProxiesStyleToJson(_ProxiesStyle instance) =>
    <String, dynamic>{
      'type': _$ProxiesTypeEnumMap[instance.type]!,
      'sortType': _$ProxiesSortTypeEnumMap[instance.sortType]!,
      'layout': _$ProxiesLayoutEnumMap[instance.layout]!,
      'iconStyle': _$ProxiesIconStyleEnumMap[instance.iconStyle]!,
      'cardType': _$ProxyCardTypeEnumMap[instance.cardType]!,
      'delayAnimation': _$DelayAnimationTypeEnumMap[instance.delayAnimation]!,
      'syncDelayAnimation': instance.syncDelayAnimation,
      'iconMap': instance.iconMap,
      'concurrencyLimit': instance.concurrencyLimit,
      'showHiddenItems': instance.showHiddenItems,
      'hideTimeoutProxies': instance.hideTimeoutProxies,
      'hasCustomizedStyle': instance.hasCustomizedStyle,
    };

const _$ProxiesTypeEnumMap = {ProxiesType.tab: 'tab', ProxiesType.list: 'list'};

const _$ProxiesSortTypeEnumMap = {
  ProxiesSortType.none: 'none',
  ProxiesSortType.delay: 'delay',
  ProxiesSortType.name: 'name',
};

const _$ProxiesLayoutEnumMap = {
  ProxiesLayout.loose: 'loose',
  ProxiesLayout.standard: 'standard',
  ProxiesLayout.tight: 'tight',
};

const _$ProxiesIconStyleEnumMap = {
  ProxiesIconStyle.standard: 'standard',
  ProxiesIconStyle.none: 'none',
  ProxiesIconStyle.icon: 'icon',
};

const _$ProxyCardTypeEnumMap = {
  ProxyCardType.expand: 'expand',
  ProxyCardType.shrink: 'shrink',
  ProxyCardType.min: 'min',
};

const _$DelayAnimationTypeEnumMap = {
  DelayAnimationType.none: 'none',
  DelayAnimationType.rotatingCircle: 'rotatingCircle',
  DelayAnimationType.pulse: 'pulse',
  DelayAnimationType.spinningLines: 'spinningLines',
  DelayAnimationType.threeInOut: 'threeInOut',
  DelayAnimationType.threeBounce: 'threeBounce',
  DelayAnimationType.circle: 'circle',
  DelayAnimationType.fadingCircle: 'fadingCircle',
  DelayAnimationType.fadingFour: 'fadingFour',
  DelayAnimationType.wave: 'wave',
  DelayAnimationType.doubleBounce: 'doubleBounce',
};

_TextScale _$TextScaleFromJson(Map<String, dynamic> json) => _TextScale(
  enable: json['enable'] as bool? ?? false,
  scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
);

Map<String, dynamic> _$TextScaleToJson(_TextScale instance) =>
    <String, dynamic>{'enable': instance.enable, 'scale': instance.scale};

_ThemeProps _$ThemePropsFromJson(Map<String, dynamic> json) => _ThemeProps(
  primaryColor: (json['primaryColor'] as num?)?.toInt(),
  primaryColors:
      (json['primaryColors'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      defaultPrimaryColors,
  themeMode:
      $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
      ThemeMode.system,
  schemeVariant:
      $enumDecodeNullable(
        _$DynamicSchemeVariantEnumMap,
        json['schemeVariant'],
      ) ??
      DynamicSchemeVariant.tonalSpot,
  colorSource:
      $enumDecodeNullable(_$ColorSourceEnumMap, json['colorSource']) ??
      ColorSource.fluxora,
  pureBlack: json['pureBlack'] as bool? ?? false,
  textScale: json['textScale'] == null
      ? const TextScale()
      : TextScale.fromJson(json['textScale'] as Map<String, dynamic>),
  useDarkIcon: json['useDarkIcon'] as bool? ?? false,
  appIconStyle: json['appIconStyle'] as String? ?? 'official',
  notificationIconStyle: json['notificationIconStyle'] as String? ?? 'flow',
  surfaceStyle:
      $enumDecodeNullable(
        _$FluxoraSurfaceStyleEnumMap,
        json['surfaceStyle'],
        unknownValue: FluxoraSurfaceStyle.classic,
      ) ??
      FluxoraSurfaceStyle.hybrid,
  motionStyle:
      $enumDecodeNullable(
        _$FluxoraMotionStyleEnumMap,
        json['motionStyle'],
        unknownValue: FluxoraMotionStyle.system,
      ) ??
      FluxoraMotionStyle.system,
  glassIntensity: (json['glassIntensity'] as num?)?.toDouble() ?? .55,
  glassClarity: (json['glassClarity'] as num?)?.toDouble() ?? .5,
  motionIntensity: (json['motionIntensity'] as num?)?.toDouble() ?? .5,
  launchAnimation: json['launchAnimation'] as bool? ?? true,
  autoHideNavigationBar: json['autoHideNavigationBar'] as bool? ?? false,
  backgroundImage: ThemeProps.readBackgroundImage(json['backgroundImage']),
  backgroundBlur: (json['backgroundBlur'] as num?)?.toDouble() ?? .25,
  backgroundShade: (json['backgroundShade'] as num?)?.toDouble() ?? .35,
  backgroundCardOpacity:
      (json['backgroundCardOpacity'] as num?)?.toDouble() ?? .82,
  useHarmonyFont: json['useHarmonyFont'] as bool? ?? false,
  invertTrayIcon: json['invertTrayIcon'] as bool? ?? false,
);

Map<String, dynamic> _$ThemePropsToJson(_ThemeProps instance) =>
    <String, dynamic>{
      'primaryColor': instance.primaryColor,
      'primaryColors': instance.primaryColors,
      'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
      'schemeVariant': _$DynamicSchemeVariantEnumMap[instance.schemeVariant]!,
      'colorSource': _$ColorSourceEnumMap[instance.colorSource]!,
      'pureBlack': instance.pureBlack,
      'textScale': instance.textScale,
      'useDarkIcon': instance.useDarkIcon,
      'appIconStyle': instance.appIconStyle,
      'notificationIconStyle': instance.notificationIconStyle,
      'surfaceStyle': _$FluxoraSurfaceStyleEnumMap[instance.surfaceStyle]!,
      'motionStyle': _$FluxoraMotionStyleEnumMap[instance.motionStyle]!,
      'glassIntensity': instance.glassIntensity,
      'glassClarity': instance.glassClarity,
      'motionIntensity': instance.motionIntensity,
      'launchAnimation': instance.launchAnimation,
      'autoHideNavigationBar': instance.autoHideNavigationBar,
      'backgroundImage': instance.backgroundImage,
      'backgroundBlur': instance.backgroundBlur,
      'backgroundShade': instance.backgroundShade,
      'backgroundCardOpacity': instance.backgroundCardOpacity,
      'useHarmonyFont': instance.useHarmonyFont,
      'invertTrayIcon': instance.invertTrayIcon,
    };

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};

const _$DynamicSchemeVariantEnumMap = {
  DynamicSchemeVariant.tonalSpot: 'tonalSpot',
  DynamicSchemeVariant.fidelity: 'fidelity',
  DynamicSchemeVariant.monochrome: 'monochrome',
  DynamicSchemeVariant.neutral: 'neutral',
  DynamicSchemeVariant.vibrant: 'vibrant',
  DynamicSchemeVariant.expressive: 'expressive',
  DynamicSchemeVariant.content: 'content',
  DynamicSchemeVariant.rainbow: 'rainbow',
  DynamicSchemeVariant.fruitSalad: 'fruitSalad',
};

const _$ColorSourceEnumMap = {
  ColorSource.fluxora: 'fluxora',
  ColorSource.system: 'system',
  ColorSource.custom: 'custom',
};

const _$FluxoraSurfaceStyleEnumMap = {
  FluxoraSurfaceStyle.classic: 'classic',
  FluxoraSurfaceStyle.hybrid: 'hybrid',
  FluxoraSurfaceStyle.liquid: 'liquid',
  FluxoraSurfaceStyle.reduced: 'reduced',
};

const _$FluxoraMotionStyleEnumMap = {
  FluxoraMotionStyle.system: 'system',
  FluxoraMotionStyle.fluid: 'fluid',
  FluxoraMotionStyle.depth: 'depth',
  FluxoraMotionStyle.off: 'off',
};

_ScriptProps _$ScriptPropsFromJson(Map<String, dynamic> json) => _ScriptProps(
  currentId: json['currentId'] as String?,
  scripts:
      (json['scripts'] as List<dynamic>?)
          ?.map((e) => Script.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ScriptPropsToJson(_ScriptProps instance) =>
    <String, dynamic>{
      'currentId': instance.currentId,
      'scripts': instance.scripts,
    };

_AggregateProfile _$AggregateProfileFromJson(Map<String, dynamic> json) =>
    _AggregateProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      profileId: json['profileId'] as String?,
      baseProfileId: json['baseProfileId'] as String?,
      memberIds:
          (json['memberIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      hideSourceProfiles: json['hideSourceProfiles'] as bool? ?? false,
      mode: $enumDecodeNullable(_$AggregateModeEnumMap, json['mode']),
      scriptTiming: $enumDecodeNullable(
        _$AggregateScriptTimingEnumMap,
        json['scriptTiming'],
      ),
      mergeNodes: json['mergeNodes'] as bool?,
      mergeGroups: json['mergeGroups'] as bool?,
      mergeRules: json['mergeRules'] as bool?,
      mergeRuleProviders: json['mergeRuleProviders'] as bool?,
      mergeMemberScripts: json['mergeMemberScripts'] as bool?,
      applyNodeOverrides: json['applyNodeOverrides'] as bool?,
      overrideData: json['overrideData'] == null
          ? null
          : OverrideData.fromJson(json['overrideData'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AggregateProfileToJson(_AggregateProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'profileId': instance.profileId,
      'baseProfileId': instance.baseProfileId,
      'memberIds': instance.memberIds,
      'hideSourceProfiles': instance.hideSourceProfiles,
      'mode': _$AggregateModeEnumMap[instance.mode],
      'scriptTiming': _$AggregateScriptTimingEnumMap[instance.scriptTiming],
      'mergeNodes': instance.mergeNodes,
      'mergeGroups': instance.mergeGroups,
      'mergeRules': instance.mergeRules,
      'mergeRuleProviders': instance.mergeRuleProviders,
      'mergeMemberScripts': instance.mergeMemberScripts,
      'applyNodeOverrides': instance.applyNodeOverrides,
      'overrideData': instance.overrideData,
    };

const _$AggregateModeEnumMap = {
  AggregateMode.nodePool: 'nodePool',
  AggregateMode.full: 'full',
  AggregateMode.custom: 'custom',
};

const _$AggregateScriptTimingEnumMap = {
  AggregateScriptTiming.before: 'before',
  AggregateScriptTiming.after: 'after',
};

_Config _$ConfigFromJson(Map<String, dynamic> json) => _Config(
  appSetting: json['appSetting'] == null
      ? defaultAppSettingProps
      : AppSettingProps.safeFromJson(
          json['appSetting'] as Map<String, Object?>?,
        ),
  profiles:
      (json['profiles'] as List<dynamic>?)
          ?.map((e) => Profile.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  hotKeyActions:
      (json['hotKeyActions'] as List<dynamic>?)
          ?.map((e) => HotKeyAction.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  aggregateMode:
      $enumDecodeNullable(_$AggregateModeEnumMap, json['aggregateMode']) ??
      AggregateMode.nodePool,
  aggregateScriptTiming:
      $enumDecodeNullable(
        _$AggregateScriptTimingEnumMap,
        json['aggregateScriptTiming'],
      ) ??
      AggregateScriptTiming.after,
  aggregateMergeNodes: json['aggregateMergeNodes'] as bool? ?? true,
  aggregateMergeGroups: json['aggregateMergeGroups'] as bool? ?? true,
  aggregateMergeRules: json['aggregateMergeRules'] as bool? ?? true,
  aggregateMergeRuleProviders:
      json['aggregateMergeRuleProviders'] as bool? ?? true,
  aggregateMergeMemberScripts:
      json['aggregateMergeMemberScripts'] as bool? ?? true,
  aggregateApplyNodeOverrides:
      json['aggregateApplyNodeOverrides'] as bool? ?? true,
  aggregateOverrideData: json['aggregateOverrideData'] == null
      ? const OverrideData()
      : OverrideData.fromJson(
          json['aggregateOverrideData'] as Map<String, dynamic>,
        ),
  aggregates:
      (json['aggregates'] as List<dynamic>?)
          ?.map((e) => AggregateProfile.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  currentAggregateId: json['currentAggregateId'] as String?,
  currentProfileId: json['currentProfileId'] as String?,
  overrideDns: json['overrideDns'] as bool? ?? false,
  overrideNtp: json['overrideNtp'] as bool? ?? false,
  overrideSniffer: json['overrideSniffer'] as bool? ?? false,
  overrideTunnel: json['overrideTunnel'] as bool? ?? false,
  overrideExperimental: json['overrideExperimental'] as bool? ?? false,
  overrideTestUrl: json['overrideTestUrl'] as bool? ?? true,
  dav: json['dav'] == null
      ? null
      : DAV.fromJson(json['dav'] as Map<String, dynamic>),
  networkProps: json['networkProps'] == null
      ? defaultNetworkProps
      : NetworkProps.fromJson(json['networkProps'] as Map<String, dynamic>?),
  vpnProps: json['vpnProps'] == null
      ? defaultVpnProps
      : VpnProps.safeFromJson(json['vpnProps'] as Map<String, Object?>?),
  themeProps: ThemeProps.safeFromJson(
    json['themeProps'] as Map<String, Object?>?,
  ),
  proxiesStyle: json['proxiesStyle'] == null
      ? defaultProxiesStyle
      : ProxiesStyle.fromJson(json['proxiesStyle'] as Map<String, dynamic>?),
  windowProps: json['windowProps'] == null
      ? defaultWindowProps
      : WindowProps.fromJson(json['windowProps'] as Map<String, dynamic>?),
  patchClashConfig: json['patchClashConfig'] == null
      ? defaultClashConfig
      : ClashConfig.safeFormJson(
          json['patchClashConfig'] as Map<String, Object?>?,
        ),
  scriptProps: json['scriptProps'] == null
      ? const ScriptProps()
      : ScriptProps.fromJson(json['scriptProps'] as Map<String, dynamic>),
  nodeExcludeFilter: json['nodeExcludeFilter'] as String? ?? '',
  healthCheckTimeout: (json['healthCheckTimeout'] as num?)?.toInt() ?? 5000,
);

Map<String, dynamic> _$ConfigToJson(_Config instance) => <String, dynamic>{
  'appSetting': instance.appSetting,
  'profiles': instance.profiles,
  'hotKeyActions': instance.hotKeyActions,
  'aggregateMode': _$AggregateModeEnumMap[instance.aggregateMode]!,
  'aggregateScriptTiming':
      _$AggregateScriptTimingEnumMap[instance.aggregateScriptTiming]!,
  'aggregateMergeNodes': instance.aggregateMergeNodes,
  'aggregateMergeGroups': instance.aggregateMergeGroups,
  'aggregateMergeRules': instance.aggregateMergeRules,
  'aggregateMergeRuleProviders': instance.aggregateMergeRuleProviders,
  'aggregateMergeMemberScripts': instance.aggregateMergeMemberScripts,
  'aggregateApplyNodeOverrides': instance.aggregateApplyNodeOverrides,
  'aggregateOverrideData': instance.aggregateOverrideData,
  'aggregates': instance.aggregates,
  'currentAggregateId': instance.currentAggregateId,
  'currentProfileId': instance.currentProfileId,
  'overrideDns': instance.overrideDns,
  'overrideNtp': instance.overrideNtp,
  'overrideSniffer': instance.overrideSniffer,
  'overrideTunnel': instance.overrideTunnel,
  'overrideExperimental': instance.overrideExperimental,
  'overrideTestUrl': instance.overrideTestUrl,
  'dav': instance.dav,
  'networkProps': instance.networkProps,
  'vpnProps': instance.vpnProps,
  'themeProps': instance.themeProps,
  'proxiesStyle': instance.proxiesStyle,
  'windowProps': instance.windowProps,
  'patchClashConfig': instance.patchClashConfig,
  'scriptProps': instance.scriptProps,
  'nodeExcludeFilter': instance.nodeExcludeFilter,
  'healthCheckTimeout': instance.healthCheckTimeout,
};
