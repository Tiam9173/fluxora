// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettingProps {

 String? get locale;@JsonKey(fromJson: QuickControlPreferences.fromJson) QuickControlPreferences get quickControl;@JsonKey(fromJson: dashboardWidgetsSafeFromJson) List<DashboardWidget> get dashboardWidgets;@JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson) List<DashboardWidget> get mobileDashboardWidgets;@JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson) List<DashboardWidget> get desktopDashboardWidgets;@JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson) Map<String, String> get dashboardWidgetLayouts;@JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson) List<MediaPlatform> get pinnedMediaPlatforms; bool get mediaUnlockExtraDetails; bool get mediaUnlockRefreshOnNodeChange; bool get mediaUnlockColorfulIcons; bool get onlyStatisticsProxy; bool get autoLaunch; bool get silentLaunch; bool get smartDelayLaunch; bool get autoRun; bool get openLogs; bool get closeConnections; String get testUrl; String get networkDetectionUrl; Set<String> get networkInfoFields; bool get ipReputationEnabled;/// P1 — keep a config even when some rule providers could not be fetched.
///
/// Off by default: any non-empty `setupConfig` message is fatal, which is
/// what the project has always done. On, a message that consists *only* of
/// rule-provider warnings is downgraded to a notice and the rest of the
/// config still applies. Anything unrecognised stays fatal either way.
 bool get tolerateRuleProviderErrors;/// Which IP-reputation rows the detail view shows.
///
/// Empty means **not customised yet** — the view then shows every field, so
/// nobody's display changes until they go and pick. Once non-empty it is the
/// exact list, so a user can hide everything.
 Set<String> get ipReputationFields; bool get showStartSwitch; bool get enableNavBarHapticFeedback; bool get autoCheckUpdate; bool get showLabel; bool get disclaimerAccepted; bool get minimizeOnExit; bool get hidden; bool get developerMode; bool get enableHighRefreshRate; RecoveryStrategy get recoveryStrategy; bool get enableHighPriority;
/// Create a copy of AppSettingProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingPropsCopyWith<AppSettingProps> get copyWith => _$AppSettingPropsCopyWithImpl<AppSettingProps>(this as AppSettingProps, _$identity);

  /// Serializes this AppSettingProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSettingProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettingProps&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.quickControl, _this.quickControl) || other.quickControl == _this.quickControl)&&const DeepCollectionEquality().equals(other.dashboardWidgets, _this.dashboardWidgets)&&const DeepCollectionEquality().equals(other.mobileDashboardWidgets, _this.mobileDashboardWidgets)&&const DeepCollectionEquality().equals(other.desktopDashboardWidgets, _this.desktopDashboardWidgets)&&const DeepCollectionEquality().equals(other.dashboardWidgetLayouts, _this.dashboardWidgetLayouts)&&const DeepCollectionEquality().equals(other.pinnedMediaPlatforms, _this.pinnedMediaPlatforms)&&(identical(other.mediaUnlockExtraDetails, _this.mediaUnlockExtraDetails) || other.mediaUnlockExtraDetails == _this.mediaUnlockExtraDetails)&&(identical(other.mediaUnlockRefreshOnNodeChange, _this.mediaUnlockRefreshOnNodeChange) || other.mediaUnlockRefreshOnNodeChange == _this.mediaUnlockRefreshOnNodeChange)&&(identical(other.mediaUnlockColorfulIcons, _this.mediaUnlockColorfulIcons) || other.mediaUnlockColorfulIcons == _this.mediaUnlockColorfulIcons)&&(identical(other.onlyStatisticsProxy, _this.onlyStatisticsProxy) || other.onlyStatisticsProxy == _this.onlyStatisticsProxy)&&(identical(other.autoLaunch, _this.autoLaunch) || other.autoLaunch == _this.autoLaunch)&&(identical(other.silentLaunch, _this.silentLaunch) || other.silentLaunch == _this.silentLaunch)&&(identical(other.smartDelayLaunch, _this.smartDelayLaunch) || other.smartDelayLaunch == _this.smartDelayLaunch)&&(identical(other.autoRun, _this.autoRun) || other.autoRun == _this.autoRun)&&(identical(other.openLogs, _this.openLogs) || other.openLogs == _this.openLogs)&&(identical(other.closeConnections, _this.closeConnections) || other.closeConnections == _this.closeConnections)&&(identical(other.testUrl, _this.testUrl) || other.testUrl == _this.testUrl)&&(identical(other.networkDetectionUrl, _this.networkDetectionUrl) || other.networkDetectionUrl == _this.networkDetectionUrl)&&const DeepCollectionEquality().equals(other.networkInfoFields, _this.networkInfoFields)&&(identical(other.ipReputationEnabled, _this.ipReputationEnabled) || other.ipReputationEnabled == _this.ipReputationEnabled)&&(identical(other.tolerateRuleProviderErrors, _this.tolerateRuleProviderErrors) || other.tolerateRuleProviderErrors == _this.tolerateRuleProviderErrors)&&const DeepCollectionEquality().equals(other.ipReputationFields, _this.ipReputationFields)&&(identical(other.showStartSwitch, _this.showStartSwitch) || other.showStartSwitch == _this.showStartSwitch)&&(identical(other.enableNavBarHapticFeedback, _this.enableNavBarHapticFeedback) || other.enableNavBarHapticFeedback == _this.enableNavBarHapticFeedback)&&(identical(other.autoCheckUpdate, _this.autoCheckUpdate) || other.autoCheckUpdate == _this.autoCheckUpdate)&&(identical(other.showLabel, _this.showLabel) || other.showLabel == _this.showLabel)&&(identical(other.disclaimerAccepted, _this.disclaimerAccepted) || other.disclaimerAccepted == _this.disclaimerAccepted)&&(identical(other.minimizeOnExit, _this.minimizeOnExit) || other.minimizeOnExit == _this.minimizeOnExit)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.developerMode, _this.developerMode) || other.developerMode == _this.developerMode)&&(identical(other.enableHighRefreshRate, _this.enableHighRefreshRate) || other.enableHighRefreshRate == _this.enableHighRefreshRate)&&(identical(other.recoveryStrategy, _this.recoveryStrategy) || other.recoveryStrategy == _this.recoveryStrategy)&&(identical(other.enableHighPriority, _this.enableHighPriority) || other.enableHighPriority == _this.enableHighPriority));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSettingProps;
  return Object.hashAll([runtimeType,_this.locale,_this.quickControl,const DeepCollectionEquality().hash(_this.dashboardWidgets),const DeepCollectionEquality().hash(_this.mobileDashboardWidgets),const DeepCollectionEquality().hash(_this.desktopDashboardWidgets),const DeepCollectionEquality().hash(_this.dashboardWidgetLayouts),const DeepCollectionEquality().hash(_this.pinnedMediaPlatforms),_this.mediaUnlockExtraDetails,_this.mediaUnlockRefreshOnNodeChange,_this.mediaUnlockColorfulIcons,_this.onlyStatisticsProxy,_this.autoLaunch,_this.silentLaunch,_this.smartDelayLaunch,_this.autoRun,_this.openLogs,_this.closeConnections,_this.testUrl,_this.networkDetectionUrl,const DeepCollectionEquality().hash(_this.networkInfoFields),_this.ipReputationEnabled,_this.tolerateRuleProviderErrors,const DeepCollectionEquality().hash(_this.ipReputationFields),_this.showStartSwitch,_this.enableNavBarHapticFeedback,_this.autoCheckUpdate,_this.showLabel,_this.disclaimerAccepted,_this.minimizeOnExit,_this.hidden,_this.developerMode,_this.enableHighRefreshRate,_this.recoveryStrategy,_this.enableHighPriority]);
}

@override
String toString() {
  final _this = this as AppSettingProps;
  return 'AppSettingProps(locale: ${_this.locale}, quickControl: ${_this.quickControl}, dashboardWidgets: ${_this.dashboardWidgets}, mobileDashboardWidgets: ${_this.mobileDashboardWidgets}, desktopDashboardWidgets: ${_this.desktopDashboardWidgets}, dashboardWidgetLayouts: ${_this.dashboardWidgetLayouts}, pinnedMediaPlatforms: ${_this.pinnedMediaPlatforms}, mediaUnlockExtraDetails: ${_this.mediaUnlockExtraDetails}, mediaUnlockRefreshOnNodeChange: ${_this.mediaUnlockRefreshOnNodeChange}, mediaUnlockColorfulIcons: ${_this.mediaUnlockColorfulIcons}, onlyStatisticsProxy: ${_this.onlyStatisticsProxy}, autoLaunch: ${_this.autoLaunch}, silentLaunch: ${_this.silentLaunch}, smartDelayLaunch: ${_this.smartDelayLaunch}, autoRun: ${_this.autoRun}, openLogs: ${_this.openLogs}, closeConnections: ${_this.closeConnections}, testUrl: ${_this.testUrl}, networkDetectionUrl: ${_this.networkDetectionUrl}, networkInfoFields: ${_this.networkInfoFields}, ipReputationEnabled: ${_this.ipReputationEnabled}, tolerateRuleProviderErrors: ${_this.tolerateRuleProviderErrors}, ipReputationFields: ${_this.ipReputationFields}, showStartSwitch: ${_this.showStartSwitch}, enableNavBarHapticFeedback: ${_this.enableNavBarHapticFeedback}, autoCheckUpdate: ${_this.autoCheckUpdate}, showLabel: ${_this.showLabel}, disclaimerAccepted: ${_this.disclaimerAccepted}, minimizeOnExit: ${_this.minimizeOnExit}, hidden: ${_this.hidden}, developerMode: ${_this.developerMode}, enableHighRefreshRate: ${_this.enableHighRefreshRate}, recoveryStrategy: ${_this.recoveryStrategy}, enableHighPriority: ${_this.enableHighPriority})';
}


}

/// @nodoc
abstract mixin class $AppSettingPropsCopyWith<$Res>  {
  factory $AppSettingPropsCopyWith(AppSettingProps value, $Res Function(AppSettingProps) _then) = _$AppSettingPropsCopyWithImpl;
@useResult
$Res call({
 String? locale,@JsonKey(fromJson: QuickControlPreferences.fromJson) QuickControlPreferences quickControl,@JsonKey(fromJson: dashboardWidgetsSafeFromJson) List<DashboardWidget> dashboardWidgets,@JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson) List<DashboardWidget> mobileDashboardWidgets,@JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson) List<DashboardWidget> desktopDashboardWidgets,@JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson) Map<String, String> dashboardWidgetLayouts,@JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson) List<MediaPlatform> pinnedMediaPlatforms, bool mediaUnlockExtraDetails, bool mediaUnlockRefreshOnNodeChange, bool mediaUnlockColorfulIcons, bool onlyStatisticsProxy, bool autoLaunch, bool silentLaunch, bool smartDelayLaunch, bool autoRun, bool openLogs, bool closeConnections, String testUrl, String networkDetectionUrl, Set<String> networkInfoFields, bool ipReputationEnabled, bool tolerateRuleProviderErrors, Set<String> ipReputationFields, bool showStartSwitch, bool enableNavBarHapticFeedback, bool autoCheckUpdate, bool showLabel, bool disclaimerAccepted, bool minimizeOnExit, bool hidden, bool developerMode, bool enableHighRefreshRate, RecoveryStrategy recoveryStrategy, bool enableHighPriority
});




}
/// @nodoc
class _$AppSettingPropsCopyWithImpl<$Res>
    implements $AppSettingPropsCopyWith<$Res> {
  _$AppSettingPropsCopyWithImpl(this._self, this._then);

  final AppSettingProps _self;
  final $Res Function(AppSettingProps) _then;

/// Create a copy of AppSettingProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? locale = freezed,Object? quickControl = null,Object? dashboardWidgets = null,Object? mobileDashboardWidgets = null,Object? desktopDashboardWidgets = null,Object? dashboardWidgetLayouts = null,Object? pinnedMediaPlatforms = null,Object? mediaUnlockExtraDetails = null,Object? mediaUnlockRefreshOnNodeChange = null,Object? mediaUnlockColorfulIcons = null,Object? onlyStatisticsProxy = null,Object? autoLaunch = null,Object? silentLaunch = null,Object? smartDelayLaunch = null,Object? autoRun = null,Object? openLogs = null,Object? closeConnections = null,Object? testUrl = null,Object? networkDetectionUrl = null,Object? networkInfoFields = null,Object? ipReputationEnabled = null,Object? tolerateRuleProviderErrors = null,Object? ipReputationFields = null,Object? showStartSwitch = null,Object? enableNavBarHapticFeedback = null,Object? autoCheckUpdate = null,Object? showLabel = null,Object? disclaimerAccepted = null,Object? minimizeOnExit = null,Object? hidden = null,Object? developerMode = null,Object? enableHighRefreshRate = null,Object? recoveryStrategy = null,Object? enableHighPriority = null,}) {
  return _then(AppSettingProps(
locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,quickControl: null == quickControl ? _self.quickControl : quickControl // ignore: cast_nullable_to_non_nullable
as QuickControlPreferences,dashboardWidgets: null == dashboardWidgets ? _self.dashboardWidgets : dashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,mobileDashboardWidgets: null == mobileDashboardWidgets ? _self.mobileDashboardWidgets : mobileDashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,desktopDashboardWidgets: null == desktopDashboardWidgets ? _self.desktopDashboardWidgets : desktopDashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,dashboardWidgetLayouts: null == dashboardWidgetLayouts ? _self.dashboardWidgetLayouts : dashboardWidgetLayouts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,pinnedMediaPlatforms: null == pinnedMediaPlatforms ? _self.pinnedMediaPlatforms : pinnedMediaPlatforms // ignore: cast_nullable_to_non_nullable
as List<MediaPlatform>,mediaUnlockExtraDetails: null == mediaUnlockExtraDetails ? _self.mediaUnlockExtraDetails : mediaUnlockExtraDetails // ignore: cast_nullable_to_non_nullable
as bool,mediaUnlockRefreshOnNodeChange: null == mediaUnlockRefreshOnNodeChange ? _self.mediaUnlockRefreshOnNodeChange : mediaUnlockRefreshOnNodeChange // ignore: cast_nullable_to_non_nullable
as bool,mediaUnlockColorfulIcons: null == mediaUnlockColorfulIcons ? _self.mediaUnlockColorfulIcons : mediaUnlockColorfulIcons // ignore: cast_nullable_to_non_nullable
as bool,onlyStatisticsProxy: null == onlyStatisticsProxy ? _self.onlyStatisticsProxy : onlyStatisticsProxy // ignore: cast_nullable_to_non_nullable
as bool,autoLaunch: null == autoLaunch ? _self.autoLaunch : autoLaunch // ignore: cast_nullable_to_non_nullable
as bool,silentLaunch: null == silentLaunch ? _self.silentLaunch : silentLaunch // ignore: cast_nullable_to_non_nullable
as bool,smartDelayLaunch: null == smartDelayLaunch ? _self.smartDelayLaunch : smartDelayLaunch // ignore: cast_nullable_to_non_nullable
as bool,autoRun: null == autoRun ? _self.autoRun : autoRun // ignore: cast_nullable_to_non_nullable
as bool,openLogs: null == openLogs ? _self.openLogs : openLogs // ignore: cast_nullable_to_non_nullable
as bool,closeConnections: null == closeConnections ? _self.closeConnections : closeConnections // ignore: cast_nullable_to_non_nullable
as bool,testUrl: null == testUrl ? _self.testUrl : testUrl // ignore: cast_nullable_to_non_nullable
as String,networkDetectionUrl: null == networkDetectionUrl ? _self.networkDetectionUrl : networkDetectionUrl // ignore: cast_nullable_to_non_nullable
as String,networkInfoFields: null == networkInfoFields ? _self.networkInfoFields : networkInfoFields // ignore: cast_nullable_to_non_nullable
as Set<String>,ipReputationEnabled: null == ipReputationEnabled ? _self.ipReputationEnabled : ipReputationEnabled // ignore: cast_nullable_to_non_nullable
as bool,tolerateRuleProviderErrors: null == tolerateRuleProviderErrors ? _self.tolerateRuleProviderErrors : tolerateRuleProviderErrors // ignore: cast_nullable_to_non_nullable
as bool,ipReputationFields: null == ipReputationFields ? _self.ipReputationFields : ipReputationFields // ignore: cast_nullable_to_non_nullable
as Set<String>,showStartSwitch: null == showStartSwitch ? _self.showStartSwitch : showStartSwitch // ignore: cast_nullable_to_non_nullable
as bool,enableNavBarHapticFeedback: null == enableNavBarHapticFeedback ? _self.enableNavBarHapticFeedback : enableNavBarHapticFeedback // ignore: cast_nullable_to_non_nullable
as bool,autoCheckUpdate: null == autoCheckUpdate ? _self.autoCheckUpdate : autoCheckUpdate // ignore: cast_nullable_to_non_nullable
as bool,showLabel: null == showLabel ? _self.showLabel : showLabel // ignore: cast_nullable_to_non_nullable
as bool,disclaimerAccepted: null == disclaimerAccepted ? _self.disclaimerAccepted : disclaimerAccepted // ignore: cast_nullable_to_non_nullable
as bool,minimizeOnExit: null == minimizeOnExit ? _self.minimizeOnExit : minimizeOnExit // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,developerMode: null == developerMode ? _self.developerMode : developerMode // ignore: cast_nullable_to_non_nullable
as bool,enableHighRefreshRate: null == enableHighRefreshRate ? _self.enableHighRefreshRate : enableHighRefreshRate // ignore: cast_nullable_to_non_nullable
as bool,recoveryStrategy: null == recoveryStrategy ? _self.recoveryStrategy : recoveryStrategy // ignore: cast_nullable_to_non_nullable
as RecoveryStrategy,enableHighPriority: null == enableHighPriority ? _self.enableHighPriority : enableHighPriority // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettingProps].
extension AppSettingPropsPatterns on AppSettingProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettingProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettingProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettingProps value)  $default,){
final _that = this;
switch (_that) {
case _AppSettingProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettingProps value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettingProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? locale, @JsonKey(fromJson: QuickControlPreferences.fromJson)  QuickControlPreferences quickControl, @JsonKey(fromJson: dashboardWidgetsSafeFromJson)  List<DashboardWidget> dashboardWidgets, @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)  List<DashboardWidget> mobileDashboardWidgets, @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)  List<DashboardWidget> desktopDashboardWidgets, @JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson)  Map<String, String> dashboardWidgetLayouts, @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)  List<MediaPlatform> pinnedMediaPlatforms,  bool mediaUnlockExtraDetails,  bool mediaUnlockRefreshOnNodeChange,  bool mediaUnlockColorfulIcons,  bool onlyStatisticsProxy,  bool autoLaunch,  bool silentLaunch,  bool smartDelayLaunch,  bool autoRun,  bool openLogs,  bool closeConnections,  String testUrl,  String networkDetectionUrl,  Set<String> networkInfoFields,  bool ipReputationEnabled,  bool tolerateRuleProviderErrors,  Set<String> ipReputationFields,  bool showStartSwitch,  bool enableNavBarHapticFeedback,  bool autoCheckUpdate,  bool showLabel,  bool disclaimerAccepted,  bool minimizeOnExit,  bool hidden,  bool developerMode,  bool enableHighRefreshRate,  RecoveryStrategy recoveryStrategy,  bool enableHighPriority)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettingProps() when $default != null:
return $default(_that.locale,_that.quickControl,_that.dashboardWidgets,_that.mobileDashboardWidgets,_that.desktopDashboardWidgets,_that.dashboardWidgetLayouts,_that.pinnedMediaPlatforms,_that.mediaUnlockExtraDetails,_that.mediaUnlockRefreshOnNodeChange,_that.mediaUnlockColorfulIcons,_that.onlyStatisticsProxy,_that.autoLaunch,_that.silentLaunch,_that.smartDelayLaunch,_that.autoRun,_that.openLogs,_that.closeConnections,_that.testUrl,_that.networkDetectionUrl,_that.networkInfoFields,_that.ipReputationEnabled,_that.tolerateRuleProviderErrors,_that.ipReputationFields,_that.showStartSwitch,_that.enableNavBarHapticFeedback,_that.autoCheckUpdate,_that.showLabel,_that.disclaimerAccepted,_that.minimizeOnExit,_that.hidden,_that.developerMode,_that.enableHighRefreshRate,_that.recoveryStrategy,_that.enableHighPriority);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? locale, @JsonKey(fromJson: QuickControlPreferences.fromJson)  QuickControlPreferences quickControl, @JsonKey(fromJson: dashboardWidgetsSafeFromJson)  List<DashboardWidget> dashboardWidgets, @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)  List<DashboardWidget> mobileDashboardWidgets, @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)  List<DashboardWidget> desktopDashboardWidgets, @JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson)  Map<String, String> dashboardWidgetLayouts, @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)  List<MediaPlatform> pinnedMediaPlatforms,  bool mediaUnlockExtraDetails,  bool mediaUnlockRefreshOnNodeChange,  bool mediaUnlockColorfulIcons,  bool onlyStatisticsProxy,  bool autoLaunch,  bool silentLaunch,  bool smartDelayLaunch,  bool autoRun,  bool openLogs,  bool closeConnections,  String testUrl,  String networkDetectionUrl,  Set<String> networkInfoFields,  bool ipReputationEnabled,  bool tolerateRuleProviderErrors,  Set<String> ipReputationFields,  bool showStartSwitch,  bool enableNavBarHapticFeedback,  bool autoCheckUpdate,  bool showLabel,  bool disclaimerAccepted,  bool minimizeOnExit,  bool hidden,  bool developerMode,  bool enableHighRefreshRate,  RecoveryStrategy recoveryStrategy,  bool enableHighPriority)  $default,) {final _that = this;
switch (_that) {
case _AppSettingProps():
return $default(_that.locale,_that.quickControl,_that.dashboardWidgets,_that.mobileDashboardWidgets,_that.desktopDashboardWidgets,_that.dashboardWidgetLayouts,_that.pinnedMediaPlatforms,_that.mediaUnlockExtraDetails,_that.mediaUnlockRefreshOnNodeChange,_that.mediaUnlockColorfulIcons,_that.onlyStatisticsProxy,_that.autoLaunch,_that.silentLaunch,_that.smartDelayLaunch,_that.autoRun,_that.openLogs,_that.closeConnections,_that.testUrl,_that.networkDetectionUrl,_that.networkInfoFields,_that.ipReputationEnabled,_that.tolerateRuleProviderErrors,_that.ipReputationFields,_that.showStartSwitch,_that.enableNavBarHapticFeedback,_that.autoCheckUpdate,_that.showLabel,_that.disclaimerAccepted,_that.minimizeOnExit,_that.hidden,_that.developerMode,_that.enableHighRefreshRate,_that.recoveryStrategy,_that.enableHighPriority);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? locale, @JsonKey(fromJson: QuickControlPreferences.fromJson)  QuickControlPreferences quickControl, @JsonKey(fromJson: dashboardWidgetsSafeFromJson)  List<DashboardWidget> dashboardWidgets, @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)  List<DashboardWidget> mobileDashboardWidgets, @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)  List<DashboardWidget> desktopDashboardWidgets, @JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson)  Map<String, String> dashboardWidgetLayouts, @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)  List<MediaPlatform> pinnedMediaPlatforms,  bool mediaUnlockExtraDetails,  bool mediaUnlockRefreshOnNodeChange,  bool mediaUnlockColorfulIcons,  bool onlyStatisticsProxy,  bool autoLaunch,  bool silentLaunch,  bool smartDelayLaunch,  bool autoRun,  bool openLogs,  bool closeConnections,  String testUrl,  String networkDetectionUrl,  Set<String> networkInfoFields,  bool ipReputationEnabled,  bool tolerateRuleProviderErrors,  Set<String> ipReputationFields,  bool showStartSwitch,  bool enableNavBarHapticFeedback,  bool autoCheckUpdate,  bool showLabel,  bool disclaimerAccepted,  bool minimizeOnExit,  bool hidden,  bool developerMode,  bool enableHighRefreshRate,  RecoveryStrategy recoveryStrategy,  bool enableHighPriority)?  $default,) {final _that = this;
switch (_that) {
case _AppSettingProps() when $default != null:
return $default(_that.locale,_that.quickControl,_that.dashboardWidgets,_that.mobileDashboardWidgets,_that.desktopDashboardWidgets,_that.dashboardWidgetLayouts,_that.pinnedMediaPlatforms,_that.mediaUnlockExtraDetails,_that.mediaUnlockRefreshOnNodeChange,_that.mediaUnlockColorfulIcons,_that.onlyStatisticsProxy,_that.autoLaunch,_that.silentLaunch,_that.smartDelayLaunch,_that.autoRun,_that.openLogs,_that.closeConnections,_that.testUrl,_that.networkDetectionUrl,_that.networkInfoFields,_that.ipReputationEnabled,_that.tolerateRuleProviderErrors,_that.ipReputationFields,_that.showStartSwitch,_that.enableNavBarHapticFeedback,_that.autoCheckUpdate,_that.showLabel,_that.disclaimerAccepted,_that.minimizeOnExit,_that.hidden,_that.developerMode,_that.enableHighRefreshRate,_that.recoveryStrategy,_that.enableHighPriority);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettingProps implements AppSettingProps {
  const _AppSettingProps({this.locale, @JsonKey(fromJson: QuickControlPreferences.fromJson) this.quickControl = const QuickControlPreferences(), @JsonKey(fromJson: dashboardWidgetsSafeFromJson)  List<DashboardWidget> dashboardWidgets = defaultDashboardWidgets, @JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson)  List<DashboardWidget> mobileDashboardWidgets = defaultAndroidDashboardWidgets, @JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson)  List<DashboardWidget> desktopDashboardWidgets = defaultDashboardWidgets, @JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson)  Map<String, String> dashboardWidgetLayouts = const <String, String>{}, @JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson)  List<MediaPlatform> pinnedMediaPlatforms = defaultPinnedMediaPlatforms, this.mediaUnlockExtraDetails = false, this.mediaUnlockRefreshOnNodeChange = true, this.mediaUnlockColorfulIcons = true, this.onlyStatisticsProxy = true, this.autoLaunch = false, this.silentLaunch = false, this.smartDelayLaunch = false, this.autoRun = false, this.openLogs = true, this.closeConnections = true, this.testUrl = defaultTestUrl, this.networkDetectionUrl = defaultNetworkDetectionUrl,  Set<String> networkInfoFields = const {'country', 'region', 'isp', 'asn', 'domain'}, this.ipReputationEnabled = false, this.tolerateRuleProviderErrors = false,  Set<String> ipReputationFields = const <String>{}, this.showStartSwitch = false, this.enableNavBarHapticFeedback = true, this.autoCheckUpdate = true, this.showLabel = true, this.disclaimerAccepted = false, this.minimizeOnExit = true, this.hidden = false, this.developerMode = false, this.enableHighRefreshRate = false, this.recoveryStrategy = RecoveryStrategy.compatible, this.enableHighPriority = false}): _dashboardWidgets = dashboardWidgets,_mobileDashboardWidgets = mobileDashboardWidgets,_desktopDashboardWidgets = desktopDashboardWidgets,_dashboardWidgetLayouts = dashboardWidgetLayouts,_pinnedMediaPlatforms = pinnedMediaPlatforms,_networkInfoFields = networkInfoFields,_ipReputationFields = ipReputationFields;
  factory _AppSettingProps.fromJson(Map<String, dynamic> json) => _$AppSettingPropsFromJson(json);

@override final  String? locale;
@override@JsonKey(fromJson: QuickControlPreferences.fromJson) final  QuickControlPreferences quickControl;
 final  List<DashboardWidget> _dashboardWidgets;
@override@JsonKey(fromJson: dashboardWidgetsSafeFromJson) List<DashboardWidget> get dashboardWidgets {
  if (_dashboardWidgets is EqualUnmodifiableListView) return _dashboardWidgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dashboardWidgets);
}

 final  List<DashboardWidget> _mobileDashboardWidgets;
@override@JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson) List<DashboardWidget> get mobileDashboardWidgets {
  if (_mobileDashboardWidgets is EqualUnmodifiableListView) return _mobileDashboardWidgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mobileDashboardWidgets);
}

 final  List<DashboardWidget> _desktopDashboardWidgets;
@override@JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson) List<DashboardWidget> get desktopDashboardWidgets {
  if (_desktopDashboardWidgets is EqualUnmodifiableListView) return _desktopDashboardWidgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_desktopDashboardWidgets);
}

 final  Map<String, String> _dashboardWidgetLayouts;
@override@JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson) Map<String, String> get dashboardWidgetLayouts {
  if (_dashboardWidgetLayouts is EqualUnmodifiableMapView) return _dashboardWidgetLayouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_dashboardWidgetLayouts);
}

 final  List<MediaPlatform> _pinnedMediaPlatforms;
@override@JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson) List<MediaPlatform> get pinnedMediaPlatforms {
  if (_pinnedMediaPlatforms is EqualUnmodifiableListView) return _pinnedMediaPlatforms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pinnedMediaPlatforms);
}

@override@JsonKey() final  bool mediaUnlockExtraDetails;
@override@JsonKey() final  bool mediaUnlockRefreshOnNodeChange;
@override@JsonKey() final  bool mediaUnlockColorfulIcons;
@override@JsonKey() final  bool onlyStatisticsProxy;
@override@JsonKey() final  bool autoLaunch;
@override@JsonKey() final  bool silentLaunch;
@override@JsonKey() final  bool smartDelayLaunch;
@override@JsonKey() final  bool autoRun;
@override@JsonKey() final  bool openLogs;
@override@JsonKey() final  bool closeConnections;
@override@JsonKey() final  String testUrl;
@override@JsonKey() final  String networkDetectionUrl;
 final  Set<String> _networkInfoFields;
@override@JsonKey() Set<String> get networkInfoFields {
  if (_networkInfoFields is EqualUnmodifiableSetView) return _networkInfoFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_networkInfoFields);
}

@override@JsonKey() final  bool ipReputationEnabled;
/// P1 — keep a config even when some rule providers could not be fetched.
///
/// Off by default: any non-empty `setupConfig` message is fatal, which is
/// what the project has always done. On, a message that consists *only* of
/// rule-provider warnings is downgraded to a notice and the rest of the
/// config still applies. Anything unrecognised stays fatal either way.
@override@JsonKey() final  bool tolerateRuleProviderErrors;
/// Which IP-reputation rows the detail view shows.
///
/// Empty means **not customised yet** — the view then shows every field, so
/// nobody's display changes until they go and pick. Once non-empty it is the
/// exact list, so a user can hide everything.
 final  Set<String> _ipReputationFields;
/// Which IP-reputation rows the detail view shows.
///
/// Empty means **not customised yet** — the view then shows every field, so
/// nobody's display changes until they go and pick. Once non-empty it is the
/// exact list, so a user can hide everything.
@override@JsonKey() Set<String> get ipReputationFields {
  if (_ipReputationFields is EqualUnmodifiableSetView) return _ipReputationFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ipReputationFields);
}

@override@JsonKey() final  bool showStartSwitch;
@override@JsonKey() final  bool enableNavBarHapticFeedback;
@override@JsonKey() final  bool autoCheckUpdate;
@override@JsonKey() final  bool showLabel;
@override@JsonKey() final  bool disclaimerAccepted;
@override@JsonKey() final  bool minimizeOnExit;
@override@JsonKey() final  bool hidden;
@override@JsonKey() final  bool developerMode;
@override@JsonKey() final  bool enableHighRefreshRate;
@override@JsonKey() final  RecoveryStrategy recoveryStrategy;
@override@JsonKey() final  bool enableHighPriority;

/// Create a copy of AppSettingProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingPropsCopyWith<_AppSettingProps> get copyWith => __$AppSettingPropsCopyWithImpl<_AppSettingProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingPropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettingProps&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.quickControl, quickControl) || other.quickControl == quickControl)&&const DeepCollectionEquality().equals(other.dashboardWidgets, _dashboardWidgets)&&const DeepCollectionEquality().equals(other.mobileDashboardWidgets, _mobileDashboardWidgets)&&const DeepCollectionEquality().equals(other.desktopDashboardWidgets, _desktopDashboardWidgets)&&const DeepCollectionEquality().equals(other.dashboardWidgetLayouts, _dashboardWidgetLayouts)&&const DeepCollectionEquality().equals(other.pinnedMediaPlatforms, _pinnedMediaPlatforms)&&(identical(other.mediaUnlockExtraDetails, mediaUnlockExtraDetails) || other.mediaUnlockExtraDetails == mediaUnlockExtraDetails)&&(identical(other.mediaUnlockRefreshOnNodeChange, mediaUnlockRefreshOnNodeChange) || other.mediaUnlockRefreshOnNodeChange == mediaUnlockRefreshOnNodeChange)&&(identical(other.mediaUnlockColorfulIcons, mediaUnlockColorfulIcons) || other.mediaUnlockColorfulIcons == mediaUnlockColorfulIcons)&&(identical(other.onlyStatisticsProxy, onlyStatisticsProxy) || other.onlyStatisticsProxy == onlyStatisticsProxy)&&(identical(other.autoLaunch, autoLaunch) || other.autoLaunch == autoLaunch)&&(identical(other.silentLaunch, silentLaunch) || other.silentLaunch == silentLaunch)&&(identical(other.smartDelayLaunch, smartDelayLaunch) || other.smartDelayLaunch == smartDelayLaunch)&&(identical(other.autoRun, autoRun) || other.autoRun == autoRun)&&(identical(other.openLogs, openLogs) || other.openLogs == openLogs)&&(identical(other.closeConnections, closeConnections) || other.closeConnections == closeConnections)&&(identical(other.testUrl, testUrl) || other.testUrl == testUrl)&&(identical(other.networkDetectionUrl, networkDetectionUrl) || other.networkDetectionUrl == networkDetectionUrl)&&const DeepCollectionEquality().equals(other.networkInfoFields, _networkInfoFields)&&(identical(other.ipReputationEnabled, ipReputationEnabled) || other.ipReputationEnabled == ipReputationEnabled)&&(identical(other.tolerateRuleProviderErrors, tolerateRuleProviderErrors) || other.tolerateRuleProviderErrors == tolerateRuleProviderErrors)&&const DeepCollectionEquality().equals(other.ipReputationFields, _ipReputationFields)&&(identical(other.showStartSwitch, showStartSwitch) || other.showStartSwitch == showStartSwitch)&&(identical(other.enableNavBarHapticFeedback, enableNavBarHapticFeedback) || other.enableNavBarHapticFeedback == enableNavBarHapticFeedback)&&(identical(other.autoCheckUpdate, autoCheckUpdate) || other.autoCheckUpdate == autoCheckUpdate)&&(identical(other.showLabel, showLabel) || other.showLabel == showLabel)&&(identical(other.disclaimerAccepted, disclaimerAccepted) || other.disclaimerAccepted == disclaimerAccepted)&&(identical(other.minimizeOnExit, minimizeOnExit) || other.minimizeOnExit == minimizeOnExit)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.developerMode, developerMode) || other.developerMode == developerMode)&&(identical(other.enableHighRefreshRate, enableHighRefreshRate) || other.enableHighRefreshRate == enableHighRefreshRate)&&(identical(other.recoveryStrategy, recoveryStrategy) || other.recoveryStrategy == recoveryStrategy)&&(identical(other.enableHighPriority, enableHighPriority) || other.enableHighPriority == enableHighPriority));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,locale,quickControl,const DeepCollectionEquality().hash(_dashboardWidgets),const DeepCollectionEquality().hash(_mobileDashboardWidgets),const DeepCollectionEquality().hash(_desktopDashboardWidgets),const DeepCollectionEquality().hash(_dashboardWidgetLayouts),const DeepCollectionEquality().hash(_pinnedMediaPlatforms),mediaUnlockExtraDetails,mediaUnlockRefreshOnNodeChange,mediaUnlockColorfulIcons,onlyStatisticsProxy,autoLaunch,silentLaunch,smartDelayLaunch,autoRun,openLogs,closeConnections,testUrl,networkDetectionUrl,const DeepCollectionEquality().hash(_networkInfoFields),ipReputationEnabled,tolerateRuleProviderErrors,const DeepCollectionEquality().hash(_ipReputationFields),showStartSwitch,enableNavBarHapticFeedback,autoCheckUpdate,showLabel,disclaimerAccepted,minimizeOnExit,hidden,developerMode,enableHighRefreshRate,recoveryStrategy,enableHighPriority]);
}

@override
String toString() {
    return 'AppSettingProps(locale: $locale, quickControl: $quickControl, dashboardWidgets: $dashboardWidgets, mobileDashboardWidgets: $mobileDashboardWidgets, desktopDashboardWidgets: $desktopDashboardWidgets, dashboardWidgetLayouts: $dashboardWidgetLayouts, pinnedMediaPlatforms: $pinnedMediaPlatforms, mediaUnlockExtraDetails: $mediaUnlockExtraDetails, mediaUnlockRefreshOnNodeChange: $mediaUnlockRefreshOnNodeChange, mediaUnlockColorfulIcons: $mediaUnlockColorfulIcons, onlyStatisticsProxy: $onlyStatisticsProxy, autoLaunch: $autoLaunch, silentLaunch: $silentLaunch, smartDelayLaunch: $smartDelayLaunch, autoRun: $autoRun, openLogs: $openLogs, closeConnections: $closeConnections, testUrl: $testUrl, networkDetectionUrl: $networkDetectionUrl, networkInfoFields: $networkInfoFields, ipReputationEnabled: $ipReputationEnabled, tolerateRuleProviderErrors: $tolerateRuleProviderErrors, ipReputationFields: $ipReputationFields, showStartSwitch: $showStartSwitch, enableNavBarHapticFeedback: $enableNavBarHapticFeedback, autoCheckUpdate: $autoCheckUpdate, showLabel: $showLabel, disclaimerAccepted: $disclaimerAccepted, minimizeOnExit: $minimizeOnExit, hidden: $hidden, developerMode: $developerMode, enableHighRefreshRate: $enableHighRefreshRate, recoveryStrategy: $recoveryStrategy, enableHighPriority: $enableHighPriority)';
}


}

/// @nodoc
abstract mixin class _$AppSettingPropsCopyWith<$Res> implements $AppSettingPropsCopyWith<$Res> {
  factory _$AppSettingPropsCopyWith(_AppSettingProps value, $Res Function(_AppSettingProps) _then) = __$AppSettingPropsCopyWithImpl;
@override @useResult
$Res call({
 String? locale,@JsonKey(fromJson: QuickControlPreferences.fromJson) QuickControlPreferences quickControl,@JsonKey(fromJson: dashboardWidgetsSafeFromJson) List<DashboardWidget> dashboardWidgets,@JsonKey(fromJson: mobileDashboardWidgetsSafeFromJson) List<DashboardWidget> mobileDashboardWidgets,@JsonKey(fromJson: desktopDashboardWidgetsSafeFromJson) List<DashboardWidget> desktopDashboardWidgets,@JsonKey(fromJson: dashboardWidgetLayoutsSafeFromJson) Map<String, String> dashboardWidgetLayouts,@JsonKey(fromJson: pinnedMediaPlatformsSafeFromJson) List<MediaPlatform> pinnedMediaPlatforms, bool mediaUnlockExtraDetails, bool mediaUnlockRefreshOnNodeChange, bool mediaUnlockColorfulIcons, bool onlyStatisticsProxy, bool autoLaunch, bool silentLaunch, bool smartDelayLaunch, bool autoRun, bool openLogs, bool closeConnections, String testUrl, String networkDetectionUrl, Set<String> networkInfoFields, bool ipReputationEnabled, bool tolerateRuleProviderErrors, Set<String> ipReputationFields, bool showStartSwitch, bool enableNavBarHapticFeedback, bool autoCheckUpdate, bool showLabel, bool disclaimerAccepted, bool minimizeOnExit, bool hidden, bool developerMode, bool enableHighRefreshRate, RecoveryStrategy recoveryStrategy, bool enableHighPriority
});




}
/// @nodoc
class __$AppSettingPropsCopyWithImpl<$Res>
    implements _$AppSettingPropsCopyWith<$Res> {
  __$AppSettingPropsCopyWithImpl(this._self, this._then);

  final _AppSettingProps _self;
  final $Res Function(_AppSettingProps) _then;

/// Create a copy of AppSettingProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? locale = freezed,Object? quickControl = null,Object? dashboardWidgets = null,Object? mobileDashboardWidgets = null,Object? desktopDashboardWidgets = null,Object? dashboardWidgetLayouts = null,Object? pinnedMediaPlatforms = null,Object? mediaUnlockExtraDetails = null,Object? mediaUnlockRefreshOnNodeChange = null,Object? mediaUnlockColorfulIcons = null,Object? onlyStatisticsProxy = null,Object? autoLaunch = null,Object? silentLaunch = null,Object? smartDelayLaunch = null,Object? autoRun = null,Object? openLogs = null,Object? closeConnections = null,Object? testUrl = null,Object? networkDetectionUrl = null,Object? networkInfoFields = null,Object? ipReputationEnabled = null,Object? tolerateRuleProviderErrors = null,Object? ipReputationFields = null,Object? showStartSwitch = null,Object? enableNavBarHapticFeedback = null,Object? autoCheckUpdate = null,Object? showLabel = null,Object? disclaimerAccepted = null,Object? minimizeOnExit = null,Object? hidden = null,Object? developerMode = null,Object? enableHighRefreshRate = null,Object? recoveryStrategy = null,Object? enableHighPriority = null,}) {
  return _then(_AppSettingProps(
locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,quickControl: null == quickControl ? _self.quickControl : quickControl // ignore: cast_nullable_to_non_nullable
as QuickControlPreferences,dashboardWidgets: null == dashboardWidgets ? _self._dashboardWidgets : dashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,mobileDashboardWidgets: null == mobileDashboardWidgets ? _self._mobileDashboardWidgets : mobileDashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,desktopDashboardWidgets: null == desktopDashboardWidgets ? _self._desktopDashboardWidgets : desktopDashboardWidgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidget>,dashboardWidgetLayouts: null == dashboardWidgetLayouts ? _self._dashboardWidgetLayouts : dashboardWidgetLayouts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,pinnedMediaPlatforms: null == pinnedMediaPlatforms ? _self._pinnedMediaPlatforms : pinnedMediaPlatforms // ignore: cast_nullable_to_non_nullable
as List<MediaPlatform>,mediaUnlockExtraDetails: null == mediaUnlockExtraDetails ? _self.mediaUnlockExtraDetails : mediaUnlockExtraDetails // ignore: cast_nullable_to_non_nullable
as bool,mediaUnlockRefreshOnNodeChange: null == mediaUnlockRefreshOnNodeChange ? _self.mediaUnlockRefreshOnNodeChange : mediaUnlockRefreshOnNodeChange // ignore: cast_nullable_to_non_nullable
as bool,mediaUnlockColorfulIcons: null == mediaUnlockColorfulIcons ? _self.mediaUnlockColorfulIcons : mediaUnlockColorfulIcons // ignore: cast_nullable_to_non_nullable
as bool,onlyStatisticsProxy: null == onlyStatisticsProxy ? _self.onlyStatisticsProxy : onlyStatisticsProxy // ignore: cast_nullable_to_non_nullable
as bool,autoLaunch: null == autoLaunch ? _self.autoLaunch : autoLaunch // ignore: cast_nullable_to_non_nullable
as bool,silentLaunch: null == silentLaunch ? _self.silentLaunch : silentLaunch // ignore: cast_nullable_to_non_nullable
as bool,smartDelayLaunch: null == smartDelayLaunch ? _self.smartDelayLaunch : smartDelayLaunch // ignore: cast_nullable_to_non_nullable
as bool,autoRun: null == autoRun ? _self.autoRun : autoRun // ignore: cast_nullable_to_non_nullable
as bool,openLogs: null == openLogs ? _self.openLogs : openLogs // ignore: cast_nullable_to_non_nullable
as bool,closeConnections: null == closeConnections ? _self.closeConnections : closeConnections // ignore: cast_nullable_to_non_nullable
as bool,testUrl: null == testUrl ? _self.testUrl : testUrl // ignore: cast_nullable_to_non_nullable
as String,networkDetectionUrl: null == networkDetectionUrl ? _self.networkDetectionUrl : networkDetectionUrl // ignore: cast_nullable_to_non_nullable
as String,networkInfoFields: null == networkInfoFields ? _self._networkInfoFields : networkInfoFields // ignore: cast_nullable_to_non_nullable
as Set<String>,ipReputationEnabled: null == ipReputationEnabled ? _self.ipReputationEnabled : ipReputationEnabled // ignore: cast_nullable_to_non_nullable
as bool,tolerateRuleProviderErrors: null == tolerateRuleProviderErrors ? _self.tolerateRuleProviderErrors : tolerateRuleProviderErrors // ignore: cast_nullable_to_non_nullable
as bool,ipReputationFields: null == ipReputationFields ? _self._ipReputationFields : ipReputationFields // ignore: cast_nullable_to_non_nullable
as Set<String>,showStartSwitch: null == showStartSwitch ? _self.showStartSwitch : showStartSwitch // ignore: cast_nullable_to_non_nullable
as bool,enableNavBarHapticFeedback: null == enableNavBarHapticFeedback ? _self.enableNavBarHapticFeedback : enableNavBarHapticFeedback // ignore: cast_nullable_to_non_nullable
as bool,autoCheckUpdate: null == autoCheckUpdate ? _self.autoCheckUpdate : autoCheckUpdate // ignore: cast_nullable_to_non_nullable
as bool,showLabel: null == showLabel ? _self.showLabel : showLabel // ignore: cast_nullable_to_non_nullable
as bool,disclaimerAccepted: null == disclaimerAccepted ? _self.disclaimerAccepted : disclaimerAccepted // ignore: cast_nullable_to_non_nullable
as bool,minimizeOnExit: null == minimizeOnExit ? _self.minimizeOnExit : minimizeOnExit // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,developerMode: null == developerMode ? _self.developerMode : developerMode // ignore: cast_nullable_to_non_nullable
as bool,enableHighRefreshRate: null == enableHighRefreshRate ? _self.enableHighRefreshRate : enableHighRefreshRate // ignore: cast_nullable_to_non_nullable
as bool,recoveryStrategy: null == recoveryStrategy ? _self.recoveryStrategy : recoveryStrategy // ignore: cast_nullable_to_non_nullable
as RecoveryStrategy,enableHighPriority: null == enableHighPriority ? _self.enableHighPriority : enableHighPriority // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AccessControl {

 bool get enable; AccessControlMode get mode; List<String> get acceptList; List<String> get rejectList; List<String> get manualList;@JsonKey(unknownEnumValue: AccessSortType.none) AccessSortType get sort; bool get isFilterSystemApp; bool get isFilterNonInternetApp;
/// Create a copy of AccessControl
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessControlCopyWith<AccessControl> get copyWith => _$AccessControlCopyWithImpl<AccessControl>(this as AccessControl, _$identity);

  /// Serializes this AccessControl to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccessControl;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessControl&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.acceptList, _this.acceptList)&&const DeepCollectionEquality().equals(other.rejectList, _this.rejectList)&&const DeepCollectionEquality().equals(other.manualList, _this.manualList)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.isFilterSystemApp, _this.isFilterSystemApp) || other.isFilterSystemApp == _this.isFilterSystemApp)&&(identical(other.isFilterNonInternetApp, _this.isFilterNonInternetApp) || other.isFilterNonInternetApp == _this.isFilterNonInternetApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccessControl;
  return Object.hash(runtimeType,_this.enable,_this.mode,const DeepCollectionEquality().hash(_this.acceptList),const DeepCollectionEquality().hash(_this.rejectList),const DeepCollectionEquality().hash(_this.manualList),_this.sort,_this.isFilterSystemApp,_this.isFilterNonInternetApp);
}

@override
String toString() {
  final _this = this as AccessControl;
  return 'AccessControl(enable: ${_this.enable}, mode: ${_this.mode}, acceptList: ${_this.acceptList}, rejectList: ${_this.rejectList}, manualList: ${_this.manualList}, sort: ${_this.sort}, isFilterSystemApp: ${_this.isFilterSystemApp}, isFilterNonInternetApp: ${_this.isFilterNonInternetApp})';
}


}

/// @nodoc
abstract mixin class $AccessControlCopyWith<$Res>  {
  factory $AccessControlCopyWith(AccessControl value, $Res Function(AccessControl) _then) = _$AccessControlCopyWithImpl;
@useResult
$Res call({
 bool enable, AccessControlMode mode, List<String> acceptList, List<String> rejectList, List<String> manualList,@JsonKey(unknownEnumValue: AccessSortType.none) AccessSortType sort, bool isFilterSystemApp, bool isFilterNonInternetApp
});




}
/// @nodoc
class _$AccessControlCopyWithImpl<$Res>
    implements $AccessControlCopyWith<$Res> {
  _$AccessControlCopyWithImpl(this._self, this._then);

  final AccessControl _self;
  final $Res Function(AccessControl) _then;

/// Create a copy of AccessControl
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? mode = null,Object? acceptList = null,Object? rejectList = null,Object? manualList = null,Object? sort = null,Object? isFilterSystemApp = null,Object? isFilterNonInternetApp = null,}) {
  return _then(AccessControl(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AccessControlMode,acceptList: null == acceptList ? _self.acceptList : acceptList // ignore: cast_nullable_to_non_nullable
as List<String>,rejectList: null == rejectList ? _self.rejectList : rejectList // ignore: cast_nullable_to_non_nullable
as List<String>,manualList: null == manualList ? _self.manualList : manualList // ignore: cast_nullable_to_non_nullable
as List<String>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AccessSortType,isFilterSystemApp: null == isFilterSystemApp ? _self.isFilterSystemApp : isFilterSystemApp // ignore: cast_nullable_to_non_nullable
as bool,isFilterNonInternetApp: null == isFilterNonInternetApp ? _self.isFilterNonInternetApp : isFilterNonInternetApp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AccessControl].
extension AccessControlPatterns on AccessControl {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessControl value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessControl() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessControl value)  $default,){
final _that = this;
switch (_that) {
case _AccessControl():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessControl value)?  $default,){
final _that = this;
switch (_that) {
case _AccessControl() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable,  AccessControlMode mode,  List<String> acceptList,  List<String> rejectList,  List<String> manualList, @JsonKey(unknownEnumValue: AccessSortType.none)  AccessSortType sort,  bool isFilterSystemApp,  bool isFilterNonInternetApp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessControl() when $default != null:
return $default(_that.enable,_that.mode,_that.acceptList,_that.rejectList,_that.manualList,_that.sort,_that.isFilterSystemApp,_that.isFilterNonInternetApp);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable,  AccessControlMode mode,  List<String> acceptList,  List<String> rejectList,  List<String> manualList, @JsonKey(unknownEnumValue: AccessSortType.none)  AccessSortType sort,  bool isFilterSystemApp,  bool isFilterNonInternetApp)  $default,) {final _that = this;
switch (_that) {
case _AccessControl():
return $default(_that.enable,_that.mode,_that.acceptList,_that.rejectList,_that.manualList,_that.sort,_that.isFilterSystemApp,_that.isFilterNonInternetApp);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable,  AccessControlMode mode,  List<String> acceptList,  List<String> rejectList,  List<String> manualList, @JsonKey(unknownEnumValue: AccessSortType.none)  AccessSortType sort,  bool isFilterSystemApp,  bool isFilterNonInternetApp)?  $default,) {final _that = this;
switch (_that) {
case _AccessControl() when $default != null:
return $default(_that.enable,_that.mode,_that.acceptList,_that.rejectList,_that.manualList,_that.sort,_that.isFilterSystemApp,_that.isFilterNonInternetApp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccessControl implements AccessControl {
  const _AccessControl({this.enable = false, this.mode = AccessControlMode.rejectSelected,  List<String> acceptList = const [],  List<String> rejectList = const [],  List<String> manualList = const [], @JsonKey(unknownEnumValue: AccessSortType.none) this.sort = AccessSortType.none, this.isFilterSystemApp = false, this.isFilterNonInternetApp = false}): _acceptList = acceptList,_rejectList = rejectList,_manualList = manualList;
  factory _AccessControl.fromJson(Map<String, dynamic> json) => _$AccessControlFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey() final  AccessControlMode mode;
 final  List<String> _acceptList;
@override@JsonKey() List<String> get acceptList {
  if (_acceptList is EqualUnmodifiableListView) return _acceptList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acceptList);
}

 final  List<String> _rejectList;
@override@JsonKey() List<String> get rejectList {
  if (_rejectList is EqualUnmodifiableListView) return _rejectList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rejectList);
}

 final  List<String> _manualList;
@override@JsonKey() List<String> get manualList {
  if (_manualList is EqualUnmodifiableListView) return _manualList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_manualList);
}

@override@JsonKey(unknownEnumValue: AccessSortType.none) final  AccessSortType sort;
@override@JsonKey() final  bool isFilterSystemApp;
@override@JsonKey() final  bool isFilterNonInternetApp;

/// Create a copy of AccessControl
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessControlCopyWith<_AccessControl> get copyWith => __$AccessControlCopyWithImpl<_AccessControl>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccessControlToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessControl&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.acceptList, _acceptList)&&const DeepCollectionEquality().equals(other.rejectList, _rejectList)&&const DeepCollectionEquality().equals(other.manualList, _manualList)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.isFilterSystemApp, isFilterSystemApp) || other.isFilterSystemApp == isFilterSystemApp)&&(identical(other.isFilterNonInternetApp, isFilterNonInternetApp) || other.isFilterNonInternetApp == isFilterNonInternetApp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enable,mode,const DeepCollectionEquality().hash(_acceptList),const DeepCollectionEquality().hash(_rejectList),const DeepCollectionEquality().hash(_manualList),sort,isFilterSystemApp,isFilterNonInternetApp);
}

@override
String toString() {
    return 'AccessControl(enable: $enable, mode: $mode, acceptList: $acceptList, rejectList: $rejectList, manualList: $manualList, sort: $sort, isFilterSystemApp: $isFilterSystemApp, isFilterNonInternetApp: $isFilterNonInternetApp)';
}


}

/// @nodoc
abstract mixin class _$AccessControlCopyWith<$Res> implements $AccessControlCopyWith<$Res> {
  factory _$AccessControlCopyWith(_AccessControl value, $Res Function(_AccessControl) _then) = __$AccessControlCopyWithImpl;
@override @useResult
$Res call({
 bool enable, AccessControlMode mode, List<String> acceptList, List<String> rejectList, List<String> manualList,@JsonKey(unknownEnumValue: AccessSortType.none) AccessSortType sort, bool isFilterSystemApp, bool isFilterNonInternetApp
});




}
/// @nodoc
class __$AccessControlCopyWithImpl<$Res>
    implements _$AccessControlCopyWith<$Res> {
  __$AccessControlCopyWithImpl(this._self, this._then);

  final _AccessControl _self;
  final $Res Function(_AccessControl) _then;

/// Create a copy of AccessControl
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? mode = null,Object? acceptList = null,Object? rejectList = null,Object? manualList = null,Object? sort = null,Object? isFilterSystemApp = null,Object? isFilterNonInternetApp = null,}) {
  return _then(_AccessControl(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AccessControlMode,acceptList: null == acceptList ? _self._acceptList : acceptList // ignore: cast_nullable_to_non_nullable
as List<String>,rejectList: null == rejectList ? _self._rejectList : rejectList // ignore: cast_nullable_to_non_nullable
as List<String>,manualList: null == manualList ? _self._manualList : manualList // ignore: cast_nullable_to_non_nullable
as List<String>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AccessSortType,isFilterSystemApp: null == isFilterSystemApp ? _self.isFilterSystemApp : isFilterSystemApp // ignore: cast_nullable_to_non_nullable
as bool,isFilterNonInternetApp: null == isFilterNonInternetApp ? _self.isFilterNonInternetApp : isFilterNonInternetApp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$WindowProps {

 double get width; double get height; double? get top; double? get left; bool get isPinned;
/// Create a copy of WindowProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WindowPropsCopyWith<WindowProps> get copyWith => _$WindowPropsCopyWithImpl<WindowProps>(this as WindowProps, _$identity);

  /// Serializes this WindowProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WindowProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WindowProps&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.top, _this.top) || other.top == _this.top)&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WindowProps;
  return Object.hash(runtimeType,_this.width,_this.height,_this.top,_this.left,_this.isPinned);
}

@override
String toString() {
  final _this = this as WindowProps;
  return 'WindowProps(width: ${_this.width}, height: ${_this.height}, top: ${_this.top}, left: ${_this.left}, isPinned: ${_this.isPinned})';
}


}

/// @nodoc
abstract mixin class $WindowPropsCopyWith<$Res>  {
  factory $WindowPropsCopyWith(WindowProps value, $Res Function(WindowProps) _then) = _$WindowPropsCopyWithImpl;
@useResult
$Res call({
 double width, double height, double? top, double? left, bool isPinned
});




}
/// @nodoc
class _$WindowPropsCopyWithImpl<$Res>
    implements $WindowPropsCopyWith<$Res> {
  _$WindowPropsCopyWithImpl(this._self, this._then);

  final WindowProps _self;
  final $Res Function(WindowProps) _then;

/// Create a copy of WindowProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? top = freezed,Object? left = freezed,Object? isPinned = null,}) {
  return _then(WindowProps(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double?,left: freezed == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WindowProps].
extension WindowPropsPatterns on WindowProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WindowProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WindowProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WindowProps value)  $default,){
final _that = this;
switch (_that) {
case _WindowProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WindowProps value)?  $default,){
final _that = this;
switch (_that) {
case _WindowProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double width,  double height,  double? top,  double? left,  bool isPinned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WindowProps() when $default != null:
return $default(_that.width,_that.height,_that.top,_that.left,_that.isPinned);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double width,  double height,  double? top,  double? left,  bool isPinned)  $default,) {final _that = this;
switch (_that) {
case _WindowProps():
return $default(_that.width,_that.height,_that.top,_that.left,_that.isPinned);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double width,  double height,  double? top,  double? left,  bool isPinned)?  $default,) {final _that = this;
switch (_that) {
case _WindowProps() when $default != null:
return $default(_that.width,_that.height,_that.top,_that.left,_that.isPinned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WindowProps implements WindowProps {
  const _WindowProps({this.width = 910, this.height = 620, this.top, this.left, this.isPinned = false});
  factory _WindowProps.fromJson(Map<String, dynamic> json) => _$WindowPropsFromJson(json);

@override@JsonKey() final  double width;
@override@JsonKey() final  double height;
@override final  double? top;
@override final  double? left;
@override@JsonKey() final  bool isPinned;

/// Create a copy of WindowProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WindowPropsCopyWith<_WindowProps> get copyWith => __$WindowPropsCopyWithImpl<_WindowProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WindowPropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WindowProps&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.top, top) || other.top == top)&&(identical(other.left, left) || other.left == left)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,width,height,top,left,isPinned);
}

@override
String toString() {
    return 'WindowProps(width: $width, height: $height, top: $top, left: $left, isPinned: $isPinned)';
}


}

/// @nodoc
abstract mixin class _$WindowPropsCopyWith<$Res> implements $WindowPropsCopyWith<$Res> {
  factory _$WindowPropsCopyWith(_WindowProps value, $Res Function(_WindowProps) _then) = __$WindowPropsCopyWithImpl;
@override @useResult
$Res call({
 double width, double height, double? top, double? left, bool isPinned
});




}
/// @nodoc
class __$WindowPropsCopyWithImpl<$Res>
    implements _$WindowPropsCopyWith<$Res> {
  __$WindowPropsCopyWithImpl(this._self, this._then);

  final _WindowProps _self;
  final $Res Function(_WindowProps) _then;

/// Create a copy of WindowProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? top = freezed,Object? left = freezed,Object? isPinned = null,}) {
  return _then(_WindowProps(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,top: freezed == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double?,left: freezed == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$VpnProps {

 bool get enable; bool get systemProxy; bool get allowBypass; bool get bypassPrivateRoute; bool get dozeSuspend; bool get smartAutoStop; String get smartAutoStopNetworks; bool get storeFix; bool get networkFix; bool get disableQuic; bool get highPriorityNotification; bool get networkSpeedNotification; bool get notificationShowProfile; bool get notificationShowNode; bool get excludeChina;/// item 6 (Bettbox 1.19.3) — reject loopback traffic aimed at our own
/// listener ports, so a misrouted packet cannot loop back into the proxy.
/// Off by default, matching upstream.
 bool get loopbackProtection;/// item 6 — when the configured mixed proxy port is taken at cold start,
/// start on the next free port for this session instead of failing.
/// Disabled by default; when enabled, the alternative is a core that may
/// not start if another process already owns this port.
 bool get portFallback;/// 控制器端口（默认 9090）被占用时，本次会话换一个端口。
///
/// 和 [portFallback] 分开：混合端口是给"上网"用的，控制器端口只服务于
/// App 自己和通知栏卡片，有人希望前者自动避让、后者保持固定便于调试。
/// 默认关闭，避免未明确开启时改变本机控制器地址。
 bool get controllerPortFallback;/// 端口被占用、本次会话改用其他端口时，是否弹一条提示。
///
/// 默认关：避让本身是为了"别让内核起不来"，属于静默修好的行为；每次冷启动
/// 都弹一条对普通用户只是噪声。真正需要它的是排查「LAN 分享地址为什么连
/// 不上」的人——所以开关放在开发者选项里，而不是常规设置。
 bool get portFallbackNotice; bool get trayEnhancement; TrayClickBehavior get trayLeftClickBehavior; TrayClickBehavior get trayRightClickBehavior; bool get enableTraySpeed; bool get alwaysShowTitleBar; bool get quickResponse; AccessControl get accessControl;
/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VpnPropsCopyWith<VpnProps> get copyWith => _$VpnPropsCopyWithImpl<VpnProps>(this as VpnProps, _$identity);

  /// Serializes this VpnProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VpnProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VpnProps&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.systemProxy, _this.systemProxy) || other.systemProxy == _this.systemProxy)&&(identical(other.allowBypass, _this.allowBypass) || other.allowBypass == _this.allowBypass)&&(identical(other.bypassPrivateRoute, _this.bypassPrivateRoute) || other.bypassPrivateRoute == _this.bypassPrivateRoute)&&(identical(other.dozeSuspend, _this.dozeSuspend) || other.dozeSuspend == _this.dozeSuspend)&&(identical(other.smartAutoStop, _this.smartAutoStop) || other.smartAutoStop == _this.smartAutoStop)&&(identical(other.smartAutoStopNetworks, _this.smartAutoStopNetworks) || other.smartAutoStopNetworks == _this.smartAutoStopNetworks)&&(identical(other.storeFix, _this.storeFix) || other.storeFix == _this.storeFix)&&(identical(other.networkFix, _this.networkFix) || other.networkFix == _this.networkFix)&&(identical(other.disableQuic, _this.disableQuic) || other.disableQuic == _this.disableQuic)&&(identical(other.highPriorityNotification, _this.highPriorityNotification) || other.highPriorityNotification == _this.highPriorityNotification)&&(identical(other.networkSpeedNotification, _this.networkSpeedNotification) || other.networkSpeedNotification == _this.networkSpeedNotification)&&(identical(other.notificationShowProfile, _this.notificationShowProfile) || other.notificationShowProfile == _this.notificationShowProfile)&&(identical(other.notificationShowNode, _this.notificationShowNode) || other.notificationShowNode == _this.notificationShowNode)&&(identical(other.excludeChina, _this.excludeChina) || other.excludeChina == _this.excludeChina)&&(identical(other.loopbackProtection, _this.loopbackProtection) || other.loopbackProtection == _this.loopbackProtection)&&(identical(other.portFallback, _this.portFallback) || other.portFallback == _this.portFallback)&&(identical(other.controllerPortFallback, _this.controllerPortFallback) || other.controllerPortFallback == _this.controllerPortFallback)&&(identical(other.portFallbackNotice, _this.portFallbackNotice) || other.portFallbackNotice == _this.portFallbackNotice)&&(identical(other.trayEnhancement, _this.trayEnhancement) || other.trayEnhancement == _this.trayEnhancement)&&(identical(other.trayLeftClickBehavior, _this.trayLeftClickBehavior) || other.trayLeftClickBehavior == _this.trayLeftClickBehavior)&&(identical(other.trayRightClickBehavior, _this.trayRightClickBehavior) || other.trayRightClickBehavior == _this.trayRightClickBehavior)&&(identical(other.enableTraySpeed, _this.enableTraySpeed) || other.enableTraySpeed == _this.enableTraySpeed)&&(identical(other.alwaysShowTitleBar, _this.alwaysShowTitleBar) || other.alwaysShowTitleBar == _this.alwaysShowTitleBar)&&(identical(other.quickResponse, _this.quickResponse) || other.quickResponse == _this.quickResponse)&&(identical(other.accessControl, _this.accessControl) || other.accessControl == _this.accessControl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VpnProps;
  return Object.hashAll([runtimeType,_this.enable,_this.systemProxy,_this.allowBypass,_this.bypassPrivateRoute,_this.dozeSuspend,_this.smartAutoStop,_this.smartAutoStopNetworks,_this.storeFix,_this.networkFix,_this.disableQuic,_this.highPriorityNotification,_this.networkSpeedNotification,_this.notificationShowProfile,_this.notificationShowNode,_this.excludeChina,_this.loopbackProtection,_this.portFallback,_this.controllerPortFallback,_this.portFallbackNotice,_this.trayEnhancement,_this.trayLeftClickBehavior,_this.trayRightClickBehavior,_this.enableTraySpeed,_this.alwaysShowTitleBar,_this.quickResponse,_this.accessControl]);
}

@override
String toString() {
  final _this = this as VpnProps;
  return 'VpnProps(enable: ${_this.enable}, systemProxy: ${_this.systemProxy}, allowBypass: ${_this.allowBypass}, bypassPrivateRoute: ${_this.bypassPrivateRoute}, dozeSuspend: ${_this.dozeSuspend}, smartAutoStop: ${_this.smartAutoStop}, smartAutoStopNetworks: ${_this.smartAutoStopNetworks}, storeFix: ${_this.storeFix}, networkFix: ${_this.networkFix}, disableQuic: ${_this.disableQuic}, highPriorityNotification: ${_this.highPriorityNotification}, networkSpeedNotification: ${_this.networkSpeedNotification}, notificationShowProfile: ${_this.notificationShowProfile}, notificationShowNode: ${_this.notificationShowNode}, excludeChina: ${_this.excludeChina}, loopbackProtection: ${_this.loopbackProtection}, portFallback: ${_this.portFallback}, controllerPortFallback: ${_this.controllerPortFallback}, portFallbackNotice: ${_this.portFallbackNotice}, trayEnhancement: ${_this.trayEnhancement}, trayLeftClickBehavior: ${_this.trayLeftClickBehavior}, trayRightClickBehavior: ${_this.trayRightClickBehavior}, enableTraySpeed: ${_this.enableTraySpeed}, alwaysShowTitleBar: ${_this.alwaysShowTitleBar}, quickResponse: ${_this.quickResponse}, accessControl: ${_this.accessControl})';
}


}

/// @nodoc
abstract mixin class $VpnPropsCopyWith<$Res>  {
  factory $VpnPropsCopyWith(VpnProps value, $Res Function(VpnProps) _then) = _$VpnPropsCopyWithImpl;
@useResult
$Res call({
 bool enable, bool systemProxy, bool allowBypass, bool bypassPrivateRoute, bool dozeSuspend, bool smartAutoStop, String smartAutoStopNetworks, bool storeFix, bool networkFix, bool disableQuic, bool highPriorityNotification, bool networkSpeedNotification, bool notificationShowProfile, bool notificationShowNode, bool excludeChina, bool loopbackProtection, bool portFallback, bool controllerPortFallback, bool portFallbackNotice, bool trayEnhancement, TrayClickBehavior trayLeftClickBehavior, TrayClickBehavior trayRightClickBehavior, bool enableTraySpeed, bool alwaysShowTitleBar, bool quickResponse, AccessControl accessControl
});


$AccessControlCopyWith<$Res> get accessControl;

}
/// @nodoc
class _$VpnPropsCopyWithImpl<$Res>
    implements $VpnPropsCopyWith<$Res> {
  _$VpnPropsCopyWithImpl(this._self, this._then);

  final VpnProps _self;
  final $Res Function(VpnProps) _then;

/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? systemProxy = null,Object? allowBypass = null,Object? bypassPrivateRoute = null,Object? dozeSuspend = null,Object? smartAutoStop = null,Object? smartAutoStopNetworks = null,Object? storeFix = null,Object? networkFix = null,Object? disableQuic = null,Object? highPriorityNotification = null,Object? networkSpeedNotification = null,Object? notificationShowProfile = null,Object? notificationShowNode = null,Object? excludeChina = null,Object? loopbackProtection = null,Object? portFallback = null,Object? controllerPortFallback = null,Object? portFallbackNotice = null,Object? trayEnhancement = null,Object? trayLeftClickBehavior = null,Object? trayRightClickBehavior = null,Object? enableTraySpeed = null,Object? alwaysShowTitleBar = null,Object? quickResponse = null,Object? accessControl = null,}) {
  return _then(VpnProps(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,systemProxy: null == systemProxy ? _self.systemProxy : systemProxy // ignore: cast_nullable_to_non_nullable
as bool,allowBypass: null == allowBypass ? _self.allowBypass : allowBypass // ignore: cast_nullable_to_non_nullable
as bool,bypassPrivateRoute: null == bypassPrivateRoute ? _self.bypassPrivateRoute : bypassPrivateRoute // ignore: cast_nullable_to_non_nullable
as bool,dozeSuspend: null == dozeSuspend ? _self.dozeSuspend : dozeSuspend // ignore: cast_nullable_to_non_nullable
as bool,smartAutoStop: null == smartAutoStop ? _self.smartAutoStop : smartAutoStop // ignore: cast_nullable_to_non_nullable
as bool,smartAutoStopNetworks: null == smartAutoStopNetworks ? _self.smartAutoStopNetworks : smartAutoStopNetworks // ignore: cast_nullable_to_non_nullable
as String,storeFix: null == storeFix ? _self.storeFix : storeFix // ignore: cast_nullable_to_non_nullable
as bool,networkFix: null == networkFix ? _self.networkFix : networkFix // ignore: cast_nullable_to_non_nullable
as bool,disableQuic: null == disableQuic ? _self.disableQuic : disableQuic // ignore: cast_nullable_to_non_nullable
as bool,highPriorityNotification: null == highPriorityNotification ? _self.highPriorityNotification : highPriorityNotification // ignore: cast_nullable_to_non_nullable
as bool,networkSpeedNotification: null == networkSpeedNotification ? _self.networkSpeedNotification : networkSpeedNotification // ignore: cast_nullable_to_non_nullable
as bool,notificationShowProfile: null == notificationShowProfile ? _self.notificationShowProfile : notificationShowProfile // ignore: cast_nullable_to_non_nullable
as bool,notificationShowNode: null == notificationShowNode ? _self.notificationShowNode : notificationShowNode // ignore: cast_nullable_to_non_nullable
as bool,excludeChina: null == excludeChina ? _self.excludeChina : excludeChina // ignore: cast_nullable_to_non_nullable
as bool,loopbackProtection: null == loopbackProtection ? _self.loopbackProtection : loopbackProtection // ignore: cast_nullable_to_non_nullable
as bool,portFallback: null == portFallback ? _self.portFallback : portFallback // ignore: cast_nullable_to_non_nullable
as bool,controllerPortFallback: null == controllerPortFallback ? _self.controllerPortFallback : controllerPortFallback // ignore: cast_nullable_to_non_nullable
as bool,portFallbackNotice: null == portFallbackNotice ? _self.portFallbackNotice : portFallbackNotice // ignore: cast_nullable_to_non_nullable
as bool,trayEnhancement: null == trayEnhancement ? _self.trayEnhancement : trayEnhancement // ignore: cast_nullable_to_non_nullable
as bool,trayLeftClickBehavior: null == trayLeftClickBehavior ? _self.trayLeftClickBehavior : trayLeftClickBehavior // ignore: cast_nullable_to_non_nullable
as TrayClickBehavior,trayRightClickBehavior: null == trayRightClickBehavior ? _self.trayRightClickBehavior : trayRightClickBehavior // ignore: cast_nullable_to_non_nullable
as TrayClickBehavior,enableTraySpeed: null == enableTraySpeed ? _self.enableTraySpeed : enableTraySpeed // ignore: cast_nullable_to_non_nullable
as bool,alwaysShowTitleBar: null == alwaysShowTitleBar ? _self.alwaysShowTitleBar : alwaysShowTitleBar // ignore: cast_nullable_to_non_nullable
as bool,quickResponse: null == quickResponse ? _self.quickResponse : quickResponse // ignore: cast_nullable_to_non_nullable
as bool,accessControl: null == accessControl ? _self.accessControl : accessControl // ignore: cast_nullable_to_non_nullable
as AccessControl,
  ));
}
/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessControlCopyWith<$Res> get accessControl {
  
  return $AccessControlCopyWith<$Res>(_self.accessControl, (value) {
    return _then(_self.copyWith(accessControl: value));
  });
}
}


/// Adds pattern-matching-related methods to [VpnProps].
extension VpnPropsPatterns on VpnProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VpnProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VpnProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VpnProps value)  $default,){
final _that = this;
switch (_that) {
case _VpnProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VpnProps value)?  $default,){
final _that = this;
switch (_that) {
case _VpnProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable,  bool systemProxy,  bool allowBypass,  bool bypassPrivateRoute,  bool dozeSuspend,  bool smartAutoStop,  String smartAutoStopNetworks,  bool storeFix,  bool networkFix,  bool disableQuic,  bool highPriorityNotification,  bool networkSpeedNotification,  bool notificationShowProfile,  bool notificationShowNode,  bool excludeChina,  bool loopbackProtection,  bool portFallback,  bool controllerPortFallback,  bool portFallbackNotice,  bool trayEnhancement,  TrayClickBehavior trayLeftClickBehavior,  TrayClickBehavior trayRightClickBehavior,  bool enableTraySpeed,  bool alwaysShowTitleBar,  bool quickResponse,  AccessControl accessControl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VpnProps() when $default != null:
return $default(_that.enable,_that.systemProxy,_that.allowBypass,_that.bypassPrivateRoute,_that.dozeSuspend,_that.smartAutoStop,_that.smartAutoStopNetworks,_that.storeFix,_that.networkFix,_that.disableQuic,_that.highPriorityNotification,_that.networkSpeedNotification,_that.notificationShowProfile,_that.notificationShowNode,_that.excludeChina,_that.loopbackProtection,_that.portFallback,_that.controllerPortFallback,_that.portFallbackNotice,_that.trayEnhancement,_that.trayLeftClickBehavior,_that.trayRightClickBehavior,_that.enableTraySpeed,_that.alwaysShowTitleBar,_that.quickResponse,_that.accessControl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable,  bool systemProxy,  bool allowBypass,  bool bypassPrivateRoute,  bool dozeSuspend,  bool smartAutoStop,  String smartAutoStopNetworks,  bool storeFix,  bool networkFix,  bool disableQuic,  bool highPriorityNotification,  bool networkSpeedNotification,  bool notificationShowProfile,  bool notificationShowNode,  bool excludeChina,  bool loopbackProtection,  bool portFallback,  bool controllerPortFallback,  bool portFallbackNotice,  bool trayEnhancement,  TrayClickBehavior trayLeftClickBehavior,  TrayClickBehavior trayRightClickBehavior,  bool enableTraySpeed,  bool alwaysShowTitleBar,  bool quickResponse,  AccessControl accessControl)  $default,) {final _that = this;
switch (_that) {
case _VpnProps():
return $default(_that.enable,_that.systemProxy,_that.allowBypass,_that.bypassPrivateRoute,_that.dozeSuspend,_that.smartAutoStop,_that.smartAutoStopNetworks,_that.storeFix,_that.networkFix,_that.disableQuic,_that.highPriorityNotification,_that.networkSpeedNotification,_that.notificationShowProfile,_that.notificationShowNode,_that.excludeChina,_that.loopbackProtection,_that.portFallback,_that.controllerPortFallback,_that.portFallbackNotice,_that.trayEnhancement,_that.trayLeftClickBehavior,_that.trayRightClickBehavior,_that.enableTraySpeed,_that.alwaysShowTitleBar,_that.quickResponse,_that.accessControl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable,  bool systemProxy,  bool allowBypass,  bool bypassPrivateRoute,  bool dozeSuspend,  bool smartAutoStop,  String smartAutoStopNetworks,  bool storeFix,  bool networkFix,  bool disableQuic,  bool highPriorityNotification,  bool networkSpeedNotification,  bool notificationShowProfile,  bool notificationShowNode,  bool excludeChina,  bool loopbackProtection,  bool portFallback,  bool controllerPortFallback,  bool portFallbackNotice,  bool trayEnhancement,  TrayClickBehavior trayLeftClickBehavior,  TrayClickBehavior trayRightClickBehavior,  bool enableTraySpeed,  bool alwaysShowTitleBar,  bool quickResponse,  AccessControl accessControl)?  $default,) {final _that = this;
switch (_that) {
case _VpnProps() when $default != null:
return $default(_that.enable,_that.systemProxy,_that.allowBypass,_that.bypassPrivateRoute,_that.dozeSuspend,_that.smartAutoStop,_that.smartAutoStopNetworks,_that.storeFix,_that.networkFix,_that.disableQuic,_that.highPriorityNotification,_that.networkSpeedNotification,_that.notificationShowProfile,_that.notificationShowNode,_that.excludeChina,_that.loopbackProtection,_that.portFallback,_that.controllerPortFallback,_that.portFallbackNotice,_that.trayEnhancement,_that.trayLeftClickBehavior,_that.trayRightClickBehavior,_that.enableTraySpeed,_that.alwaysShowTitleBar,_that.quickResponse,_that.accessControl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VpnProps implements VpnProps {
  const _VpnProps({this.enable = true, this.systemProxy = false, this.allowBypass = false, this.bypassPrivateRoute = true, this.dozeSuspend = true, this.smartAutoStop = false, this.smartAutoStopNetworks = '', this.storeFix = false, this.networkFix = false, this.disableQuic = false, this.highPriorityNotification = false, this.networkSpeedNotification = true, this.notificationShowProfile = true, this.notificationShowNode = false, this.excludeChina = false, this.loopbackProtection = false, this.portFallback = false, this.controllerPortFallback = false, this.portFallbackNotice = false, this.trayEnhancement = false, this.trayLeftClickBehavior = TrayClickBehavior.showPanel, this.trayRightClickBehavior = TrayClickBehavior.showMenu, this.enableTraySpeed = false, this.alwaysShowTitleBar = true, this.quickResponse = true, this.accessControl = defaultAccessControl});
  factory _VpnProps.fromJson(Map<String, dynamic> json) => _$VpnPropsFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey() final  bool systemProxy;
@override@JsonKey() final  bool allowBypass;
@override@JsonKey() final  bool bypassPrivateRoute;
@override@JsonKey() final  bool dozeSuspend;
@override@JsonKey() final  bool smartAutoStop;
@override@JsonKey() final  String smartAutoStopNetworks;
@override@JsonKey() final  bool storeFix;
@override@JsonKey() final  bool networkFix;
@override@JsonKey() final  bool disableQuic;
@override@JsonKey() final  bool highPriorityNotification;
@override@JsonKey() final  bool networkSpeedNotification;
@override@JsonKey() final  bool notificationShowProfile;
@override@JsonKey() final  bool notificationShowNode;
@override@JsonKey() final  bool excludeChina;
/// item 6 (Bettbox 1.19.3) — reject loopback traffic aimed at our own
/// listener ports, so a misrouted packet cannot loop back into the proxy.
/// Off by default, matching upstream.
@override@JsonKey() final  bool loopbackProtection;
/// item 6 — when the configured mixed proxy port is taken at cold start,
/// start on the next free port for this session instead of failing.
/// Disabled by default; when enabled, the alternative is a core that may
/// not start if another process already owns this port.
@override@JsonKey() final  bool portFallback;
/// 控制器端口（默认 9090）被占用时，本次会话换一个端口。
///
/// 和 [portFallback] 分开：混合端口是给"上网"用的，控制器端口只服务于
/// App 自己和通知栏卡片，有人希望前者自动避让、后者保持固定便于调试。
/// 默认关闭，避免未明确开启时改变本机控制器地址。
@override@JsonKey() final  bool controllerPortFallback;
/// 端口被占用、本次会话改用其他端口时，是否弹一条提示。
///
/// 默认关：避让本身是为了"别让内核起不来"，属于静默修好的行为；每次冷启动
/// 都弹一条对普通用户只是噪声。真正需要它的是排查「LAN 分享地址为什么连
/// 不上」的人——所以开关放在开发者选项里，而不是常规设置。
@override@JsonKey() final  bool portFallbackNotice;
@override@JsonKey() final  bool trayEnhancement;
@override@JsonKey() final  TrayClickBehavior trayLeftClickBehavior;
@override@JsonKey() final  TrayClickBehavior trayRightClickBehavior;
@override@JsonKey() final  bool enableTraySpeed;
@override@JsonKey() final  bool alwaysShowTitleBar;
@override@JsonKey() final  bool quickResponse;
@override@JsonKey() final  AccessControl accessControl;

/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VpnPropsCopyWith<_VpnProps> get copyWith => __$VpnPropsCopyWithImpl<_VpnProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VpnPropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VpnProps&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.systemProxy, systemProxy) || other.systemProxy == systemProxy)&&(identical(other.allowBypass, allowBypass) || other.allowBypass == allowBypass)&&(identical(other.bypassPrivateRoute, bypassPrivateRoute) || other.bypassPrivateRoute == bypassPrivateRoute)&&(identical(other.dozeSuspend, dozeSuspend) || other.dozeSuspend == dozeSuspend)&&(identical(other.smartAutoStop, smartAutoStop) || other.smartAutoStop == smartAutoStop)&&(identical(other.smartAutoStopNetworks, smartAutoStopNetworks) || other.smartAutoStopNetworks == smartAutoStopNetworks)&&(identical(other.storeFix, storeFix) || other.storeFix == storeFix)&&(identical(other.networkFix, networkFix) || other.networkFix == networkFix)&&(identical(other.disableQuic, disableQuic) || other.disableQuic == disableQuic)&&(identical(other.highPriorityNotification, highPriorityNotification) || other.highPriorityNotification == highPriorityNotification)&&(identical(other.networkSpeedNotification, networkSpeedNotification) || other.networkSpeedNotification == networkSpeedNotification)&&(identical(other.notificationShowProfile, notificationShowProfile) || other.notificationShowProfile == notificationShowProfile)&&(identical(other.notificationShowNode, notificationShowNode) || other.notificationShowNode == notificationShowNode)&&(identical(other.excludeChina, excludeChina) || other.excludeChina == excludeChina)&&(identical(other.loopbackProtection, loopbackProtection) || other.loopbackProtection == loopbackProtection)&&(identical(other.portFallback, portFallback) || other.portFallback == portFallback)&&(identical(other.controllerPortFallback, controllerPortFallback) || other.controllerPortFallback == controllerPortFallback)&&(identical(other.portFallbackNotice, portFallbackNotice) || other.portFallbackNotice == portFallbackNotice)&&(identical(other.trayEnhancement, trayEnhancement) || other.trayEnhancement == trayEnhancement)&&(identical(other.trayLeftClickBehavior, trayLeftClickBehavior) || other.trayLeftClickBehavior == trayLeftClickBehavior)&&(identical(other.trayRightClickBehavior, trayRightClickBehavior) || other.trayRightClickBehavior == trayRightClickBehavior)&&(identical(other.enableTraySpeed, enableTraySpeed) || other.enableTraySpeed == enableTraySpeed)&&(identical(other.alwaysShowTitleBar, alwaysShowTitleBar) || other.alwaysShowTitleBar == alwaysShowTitleBar)&&(identical(other.quickResponse, quickResponse) || other.quickResponse == quickResponse)&&(identical(other.accessControl, accessControl) || other.accessControl == accessControl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,enable,systemProxy,allowBypass,bypassPrivateRoute,dozeSuspend,smartAutoStop,smartAutoStopNetworks,storeFix,networkFix,disableQuic,highPriorityNotification,networkSpeedNotification,notificationShowProfile,notificationShowNode,excludeChina,loopbackProtection,portFallback,controllerPortFallback,portFallbackNotice,trayEnhancement,trayLeftClickBehavior,trayRightClickBehavior,enableTraySpeed,alwaysShowTitleBar,quickResponse,accessControl]);
}

@override
String toString() {
    return 'VpnProps(enable: $enable, systemProxy: $systemProxy, allowBypass: $allowBypass, bypassPrivateRoute: $bypassPrivateRoute, dozeSuspend: $dozeSuspend, smartAutoStop: $smartAutoStop, smartAutoStopNetworks: $smartAutoStopNetworks, storeFix: $storeFix, networkFix: $networkFix, disableQuic: $disableQuic, highPriorityNotification: $highPriorityNotification, networkSpeedNotification: $networkSpeedNotification, notificationShowProfile: $notificationShowProfile, notificationShowNode: $notificationShowNode, excludeChina: $excludeChina, loopbackProtection: $loopbackProtection, portFallback: $portFallback, controllerPortFallback: $controllerPortFallback, portFallbackNotice: $portFallbackNotice, trayEnhancement: $trayEnhancement, trayLeftClickBehavior: $trayLeftClickBehavior, trayRightClickBehavior: $trayRightClickBehavior, enableTraySpeed: $enableTraySpeed, alwaysShowTitleBar: $alwaysShowTitleBar, quickResponse: $quickResponse, accessControl: $accessControl)';
}


}

/// @nodoc
abstract mixin class _$VpnPropsCopyWith<$Res> implements $VpnPropsCopyWith<$Res> {
  factory _$VpnPropsCopyWith(_VpnProps value, $Res Function(_VpnProps) _then) = __$VpnPropsCopyWithImpl;
@override @useResult
$Res call({
 bool enable, bool systemProxy, bool allowBypass, bool bypassPrivateRoute, bool dozeSuspend, bool smartAutoStop, String smartAutoStopNetworks, bool storeFix, bool networkFix, bool disableQuic, bool highPriorityNotification, bool networkSpeedNotification, bool notificationShowProfile, bool notificationShowNode, bool excludeChina, bool loopbackProtection, bool portFallback, bool controllerPortFallback, bool portFallbackNotice, bool trayEnhancement, TrayClickBehavior trayLeftClickBehavior, TrayClickBehavior trayRightClickBehavior, bool enableTraySpeed, bool alwaysShowTitleBar, bool quickResponse, AccessControl accessControl
});


@override $AccessControlCopyWith<$Res> get accessControl;

}
/// @nodoc
class __$VpnPropsCopyWithImpl<$Res>
    implements _$VpnPropsCopyWith<$Res> {
  __$VpnPropsCopyWithImpl(this._self, this._then);

  final _VpnProps _self;
  final $Res Function(_VpnProps) _then;

/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? systemProxy = null,Object? allowBypass = null,Object? bypassPrivateRoute = null,Object? dozeSuspend = null,Object? smartAutoStop = null,Object? smartAutoStopNetworks = null,Object? storeFix = null,Object? networkFix = null,Object? disableQuic = null,Object? highPriorityNotification = null,Object? networkSpeedNotification = null,Object? notificationShowProfile = null,Object? notificationShowNode = null,Object? excludeChina = null,Object? loopbackProtection = null,Object? portFallback = null,Object? controllerPortFallback = null,Object? portFallbackNotice = null,Object? trayEnhancement = null,Object? trayLeftClickBehavior = null,Object? trayRightClickBehavior = null,Object? enableTraySpeed = null,Object? alwaysShowTitleBar = null,Object? quickResponse = null,Object? accessControl = null,}) {
  return _then(_VpnProps(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,systemProxy: null == systemProxy ? _self.systemProxy : systemProxy // ignore: cast_nullable_to_non_nullable
as bool,allowBypass: null == allowBypass ? _self.allowBypass : allowBypass // ignore: cast_nullable_to_non_nullable
as bool,bypassPrivateRoute: null == bypassPrivateRoute ? _self.bypassPrivateRoute : bypassPrivateRoute // ignore: cast_nullable_to_non_nullable
as bool,dozeSuspend: null == dozeSuspend ? _self.dozeSuspend : dozeSuspend // ignore: cast_nullable_to_non_nullable
as bool,smartAutoStop: null == smartAutoStop ? _self.smartAutoStop : smartAutoStop // ignore: cast_nullable_to_non_nullable
as bool,smartAutoStopNetworks: null == smartAutoStopNetworks ? _self.smartAutoStopNetworks : smartAutoStopNetworks // ignore: cast_nullable_to_non_nullable
as String,storeFix: null == storeFix ? _self.storeFix : storeFix // ignore: cast_nullable_to_non_nullable
as bool,networkFix: null == networkFix ? _self.networkFix : networkFix // ignore: cast_nullable_to_non_nullable
as bool,disableQuic: null == disableQuic ? _self.disableQuic : disableQuic // ignore: cast_nullable_to_non_nullable
as bool,highPriorityNotification: null == highPriorityNotification ? _self.highPriorityNotification : highPriorityNotification // ignore: cast_nullable_to_non_nullable
as bool,networkSpeedNotification: null == networkSpeedNotification ? _self.networkSpeedNotification : networkSpeedNotification // ignore: cast_nullable_to_non_nullable
as bool,notificationShowProfile: null == notificationShowProfile ? _self.notificationShowProfile : notificationShowProfile // ignore: cast_nullable_to_non_nullable
as bool,notificationShowNode: null == notificationShowNode ? _self.notificationShowNode : notificationShowNode // ignore: cast_nullable_to_non_nullable
as bool,excludeChina: null == excludeChina ? _self.excludeChina : excludeChina // ignore: cast_nullable_to_non_nullable
as bool,loopbackProtection: null == loopbackProtection ? _self.loopbackProtection : loopbackProtection // ignore: cast_nullable_to_non_nullable
as bool,portFallback: null == portFallback ? _self.portFallback : portFallback // ignore: cast_nullable_to_non_nullable
as bool,controllerPortFallback: null == controllerPortFallback ? _self.controllerPortFallback : controllerPortFallback // ignore: cast_nullable_to_non_nullable
as bool,portFallbackNotice: null == portFallbackNotice ? _self.portFallbackNotice : portFallbackNotice // ignore: cast_nullable_to_non_nullable
as bool,trayEnhancement: null == trayEnhancement ? _self.trayEnhancement : trayEnhancement // ignore: cast_nullable_to_non_nullable
as bool,trayLeftClickBehavior: null == trayLeftClickBehavior ? _self.trayLeftClickBehavior : trayLeftClickBehavior // ignore: cast_nullable_to_non_nullable
as TrayClickBehavior,trayRightClickBehavior: null == trayRightClickBehavior ? _self.trayRightClickBehavior : trayRightClickBehavior // ignore: cast_nullable_to_non_nullable
as TrayClickBehavior,enableTraySpeed: null == enableTraySpeed ? _self.enableTraySpeed : enableTraySpeed // ignore: cast_nullable_to_non_nullable
as bool,alwaysShowTitleBar: null == alwaysShowTitleBar ? _self.alwaysShowTitleBar : alwaysShowTitleBar // ignore: cast_nullable_to_non_nullable
as bool,quickResponse: null == quickResponse ? _self.quickResponse : quickResponse // ignore: cast_nullable_to_non_nullable
as bool,accessControl: null == accessControl ? _self.accessControl : accessControl // ignore: cast_nullable_to_non_nullable
as AccessControl,
  ));
}

/// Create a copy of VpnProps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessControlCopyWith<$Res> get accessControl {
  
  return $AccessControlCopyWith<$Res>(_self.accessControl, (value) {
    return _then(_self.copyWith(accessControl: value));
  });
}
}


/// @nodoc
mixin _$NetworkProps {

 bool get systemProxy; List<String> get bypassDomain; bool get bypassPrivateRoute; List<String> get bypassPrivateRouteAddress; bool get autoSetSystemDns;
/// Create a copy of NetworkProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkPropsCopyWith<NetworkProps> get copyWith => _$NetworkPropsCopyWithImpl<NetworkProps>(this as NetworkProps, _$identity);

  /// Serializes this NetworkProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NetworkProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkProps&&(identical(other.systemProxy, _this.systemProxy) || other.systemProxy == _this.systemProxy)&&const DeepCollectionEquality().equals(other.bypassDomain, _this.bypassDomain)&&(identical(other.bypassPrivateRoute, _this.bypassPrivateRoute) || other.bypassPrivateRoute == _this.bypassPrivateRoute)&&const DeepCollectionEquality().equals(other.bypassPrivateRouteAddress, _this.bypassPrivateRouteAddress)&&(identical(other.autoSetSystemDns, _this.autoSetSystemDns) || other.autoSetSystemDns == _this.autoSetSystemDns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NetworkProps;
  return Object.hash(runtimeType,_this.systemProxy,const DeepCollectionEquality().hash(_this.bypassDomain),_this.bypassPrivateRoute,const DeepCollectionEquality().hash(_this.bypassPrivateRouteAddress),_this.autoSetSystemDns);
}

@override
String toString() {
  final _this = this as NetworkProps;
  return 'NetworkProps(systemProxy: ${_this.systemProxy}, bypassDomain: ${_this.bypassDomain}, bypassPrivateRoute: ${_this.bypassPrivateRoute}, bypassPrivateRouteAddress: ${_this.bypassPrivateRouteAddress}, autoSetSystemDns: ${_this.autoSetSystemDns})';
}


}

/// @nodoc
abstract mixin class $NetworkPropsCopyWith<$Res>  {
  factory $NetworkPropsCopyWith(NetworkProps value, $Res Function(NetworkProps) _then) = _$NetworkPropsCopyWithImpl;
@useResult
$Res call({
 bool systemProxy, List<String> bypassDomain, bool bypassPrivateRoute, List<String> bypassPrivateRouteAddress, bool autoSetSystemDns
});




}
/// @nodoc
class _$NetworkPropsCopyWithImpl<$Res>
    implements $NetworkPropsCopyWith<$Res> {
  _$NetworkPropsCopyWithImpl(this._self, this._then);

  final NetworkProps _self;
  final $Res Function(NetworkProps) _then;

/// Create a copy of NetworkProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? systemProxy = null,Object? bypassDomain = null,Object? bypassPrivateRoute = null,Object? bypassPrivateRouteAddress = null,Object? autoSetSystemDns = null,}) {
  return _then(NetworkProps(
systemProxy: null == systemProxy ? _self.systemProxy : systemProxy // ignore: cast_nullable_to_non_nullable
as bool,bypassDomain: null == bypassDomain ? _self.bypassDomain : bypassDomain // ignore: cast_nullable_to_non_nullable
as List<String>,bypassPrivateRoute: null == bypassPrivateRoute ? _self.bypassPrivateRoute : bypassPrivateRoute // ignore: cast_nullable_to_non_nullable
as bool,bypassPrivateRouteAddress: null == bypassPrivateRouteAddress ? _self.bypassPrivateRouteAddress : bypassPrivateRouteAddress // ignore: cast_nullable_to_non_nullable
as List<String>,autoSetSystemDns: null == autoSetSystemDns ? _self.autoSetSystemDns : autoSetSystemDns // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NetworkProps].
extension NetworkPropsPatterns on NetworkProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NetworkProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NetworkProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NetworkProps value)  $default,){
final _that = this;
switch (_that) {
case _NetworkProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NetworkProps value)?  $default,){
final _that = this;
switch (_that) {
case _NetworkProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool systemProxy,  List<String> bypassDomain,  bool bypassPrivateRoute,  List<String> bypassPrivateRouteAddress,  bool autoSetSystemDns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NetworkProps() when $default != null:
return $default(_that.systemProxy,_that.bypassDomain,_that.bypassPrivateRoute,_that.bypassPrivateRouteAddress,_that.autoSetSystemDns);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool systemProxy,  List<String> bypassDomain,  bool bypassPrivateRoute,  List<String> bypassPrivateRouteAddress,  bool autoSetSystemDns)  $default,) {final _that = this;
switch (_that) {
case _NetworkProps():
return $default(_that.systemProxy,_that.bypassDomain,_that.bypassPrivateRoute,_that.bypassPrivateRouteAddress,_that.autoSetSystemDns);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool systemProxy,  List<String> bypassDomain,  bool bypassPrivateRoute,  List<String> bypassPrivateRouteAddress,  bool autoSetSystemDns)?  $default,) {final _that = this;
switch (_that) {
case _NetworkProps() when $default != null:
return $default(_that.systemProxy,_that.bypassDomain,_that.bypassPrivateRoute,_that.bypassPrivateRouteAddress,_that.autoSetSystemDns);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NetworkProps implements NetworkProps {
  const _NetworkProps({this.systemProxy = false,  List<String> bypassDomain = defaultBypassDomain, this.bypassPrivateRoute = true,  List<String> bypassPrivateRouteAddress = const [], this.autoSetSystemDns = true}): _bypassDomain = bypassDomain,_bypassPrivateRouteAddress = bypassPrivateRouteAddress;
  factory _NetworkProps.fromJson(Map<String, dynamic> json) => _$NetworkPropsFromJson(json);

@override@JsonKey() final  bool systemProxy;
 final  List<String> _bypassDomain;
@override@JsonKey() List<String> get bypassDomain {
  if (_bypassDomain is EqualUnmodifiableListView) return _bypassDomain;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bypassDomain);
}

@override@JsonKey() final  bool bypassPrivateRoute;
 final  List<String> _bypassPrivateRouteAddress;
@override@JsonKey() List<String> get bypassPrivateRouteAddress {
  if (_bypassPrivateRouteAddress is EqualUnmodifiableListView) return _bypassPrivateRouteAddress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bypassPrivateRouteAddress);
}

@override@JsonKey() final  bool autoSetSystemDns;

/// Create a copy of NetworkProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NetworkPropsCopyWith<_NetworkProps> get copyWith => __$NetworkPropsCopyWithImpl<_NetworkProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NetworkPropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NetworkProps&&(identical(other.systemProxy, systemProxy) || other.systemProxy == systemProxy)&&const DeepCollectionEquality().equals(other.bypassDomain, _bypassDomain)&&(identical(other.bypassPrivateRoute, bypassPrivateRoute) || other.bypassPrivateRoute == bypassPrivateRoute)&&const DeepCollectionEquality().equals(other.bypassPrivateRouteAddress, _bypassPrivateRouteAddress)&&(identical(other.autoSetSystemDns, autoSetSystemDns) || other.autoSetSystemDns == autoSetSystemDns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,systemProxy,const DeepCollectionEquality().hash(_bypassDomain),bypassPrivateRoute,const DeepCollectionEquality().hash(_bypassPrivateRouteAddress),autoSetSystemDns);
}

@override
String toString() {
    return 'NetworkProps(systemProxy: $systemProxy, bypassDomain: $bypassDomain, bypassPrivateRoute: $bypassPrivateRoute, bypassPrivateRouteAddress: $bypassPrivateRouteAddress, autoSetSystemDns: $autoSetSystemDns)';
}


}

/// @nodoc
abstract mixin class _$NetworkPropsCopyWith<$Res> implements $NetworkPropsCopyWith<$Res> {
  factory _$NetworkPropsCopyWith(_NetworkProps value, $Res Function(_NetworkProps) _then) = __$NetworkPropsCopyWithImpl;
@override @useResult
$Res call({
 bool systemProxy, List<String> bypassDomain, bool bypassPrivateRoute, List<String> bypassPrivateRouteAddress, bool autoSetSystemDns
});




}
/// @nodoc
class __$NetworkPropsCopyWithImpl<$Res>
    implements _$NetworkPropsCopyWith<$Res> {
  __$NetworkPropsCopyWithImpl(this._self, this._then);

  final _NetworkProps _self;
  final $Res Function(_NetworkProps) _then;

/// Create a copy of NetworkProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? systemProxy = null,Object? bypassDomain = null,Object? bypassPrivateRoute = null,Object? bypassPrivateRouteAddress = null,Object? autoSetSystemDns = null,}) {
  return _then(_NetworkProps(
systemProxy: null == systemProxy ? _self.systemProxy : systemProxy // ignore: cast_nullable_to_non_nullable
as bool,bypassDomain: null == bypassDomain ? _self._bypassDomain : bypassDomain // ignore: cast_nullable_to_non_nullable
as List<String>,bypassPrivateRoute: null == bypassPrivateRoute ? _self.bypassPrivateRoute : bypassPrivateRoute // ignore: cast_nullable_to_non_nullable
as bool,bypassPrivateRouteAddress: null == bypassPrivateRouteAddress ? _self._bypassPrivateRouteAddress : bypassPrivateRouteAddress // ignore: cast_nullable_to_non_nullable
as List<String>,autoSetSystemDns: null == autoSetSystemDns ? _self.autoSetSystemDns : autoSetSystemDns // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ProxiesStyle {

 ProxiesType get type; ProxiesSortType get sortType; ProxiesLayout get layout; ProxiesIconStyle get iconStyle; ProxyCardType get cardType; DelayAnimationType get delayAnimation;/// item 6 (Bettbox 1.19.4) — show the chosen delay animation on other pages
/// too, instead of the plain spinner.
///
/// On by default, matching upstream. Turning it off, or leaving the animation
/// at `none`, restores the previous spinner everywhere.
 bool get syncDelayAnimation; Map<String, String> get iconMap; int get concurrencyLimit; bool get showHiddenItems; bool get hideTimeoutProxies; bool get hasCustomizedStyle;
/// Create a copy of ProxiesStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProxiesStyleCopyWith<ProxiesStyle> get copyWith => _$ProxiesStyleCopyWithImpl<ProxiesStyle>(this as ProxiesStyle, _$identity);

  /// Serializes this ProxiesStyle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProxiesStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProxiesStyle&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.sortType, _this.sortType) || other.sortType == _this.sortType)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.iconStyle, _this.iconStyle) || other.iconStyle == _this.iconStyle)&&(identical(other.cardType, _this.cardType) || other.cardType == _this.cardType)&&(identical(other.delayAnimation, _this.delayAnimation) || other.delayAnimation == _this.delayAnimation)&&(identical(other.syncDelayAnimation, _this.syncDelayAnimation) || other.syncDelayAnimation == _this.syncDelayAnimation)&&const DeepCollectionEquality().equals(other.iconMap, _this.iconMap)&&(identical(other.concurrencyLimit, _this.concurrencyLimit) || other.concurrencyLimit == _this.concurrencyLimit)&&(identical(other.showHiddenItems, _this.showHiddenItems) || other.showHiddenItems == _this.showHiddenItems)&&(identical(other.hideTimeoutProxies, _this.hideTimeoutProxies) || other.hideTimeoutProxies == _this.hideTimeoutProxies)&&(identical(other.hasCustomizedStyle, _this.hasCustomizedStyle) || other.hasCustomizedStyle == _this.hasCustomizedStyle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProxiesStyle;
  return Object.hash(runtimeType,_this.type,_this.sortType,_this.layout,_this.iconStyle,_this.cardType,_this.delayAnimation,_this.syncDelayAnimation,const DeepCollectionEquality().hash(_this.iconMap),_this.concurrencyLimit,_this.showHiddenItems,_this.hideTimeoutProxies,_this.hasCustomizedStyle);
}

@override
String toString() {
  final _this = this as ProxiesStyle;
  return 'ProxiesStyle(type: ${_this.type}, sortType: ${_this.sortType}, layout: ${_this.layout}, iconStyle: ${_this.iconStyle}, cardType: ${_this.cardType}, delayAnimation: ${_this.delayAnimation}, syncDelayAnimation: ${_this.syncDelayAnimation}, iconMap: ${_this.iconMap}, concurrencyLimit: ${_this.concurrencyLimit}, showHiddenItems: ${_this.showHiddenItems}, hideTimeoutProxies: ${_this.hideTimeoutProxies}, hasCustomizedStyle: ${_this.hasCustomizedStyle})';
}


}

/// @nodoc
abstract mixin class $ProxiesStyleCopyWith<$Res>  {
  factory $ProxiesStyleCopyWith(ProxiesStyle value, $Res Function(ProxiesStyle) _then) = _$ProxiesStyleCopyWithImpl;
@useResult
$Res call({
 ProxiesType type, ProxiesSortType sortType, ProxiesLayout layout, ProxiesIconStyle iconStyle, ProxyCardType cardType, DelayAnimationType delayAnimation, bool syncDelayAnimation, Map<String, String> iconMap, int concurrencyLimit, bool showHiddenItems, bool hideTimeoutProxies, bool hasCustomizedStyle
});




}
/// @nodoc
class _$ProxiesStyleCopyWithImpl<$Res>
    implements $ProxiesStyleCopyWith<$Res> {
  _$ProxiesStyleCopyWithImpl(this._self, this._then);

  final ProxiesStyle _self;
  final $Res Function(ProxiesStyle) _then;

/// Create a copy of ProxiesStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? sortType = null,Object? layout = null,Object? iconStyle = null,Object? cardType = null,Object? delayAnimation = null,Object? syncDelayAnimation = null,Object? iconMap = null,Object? concurrencyLimit = null,Object? showHiddenItems = null,Object? hideTimeoutProxies = null,Object? hasCustomizedStyle = null,}) {
  return _then(ProxiesStyle(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProxiesType,sortType: null == sortType ? _self.sortType : sortType // ignore: cast_nullable_to_non_nullable
as ProxiesSortType,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as ProxiesLayout,iconStyle: null == iconStyle ? _self.iconStyle : iconStyle // ignore: cast_nullable_to_non_nullable
as ProxiesIconStyle,cardType: null == cardType ? _self.cardType : cardType // ignore: cast_nullable_to_non_nullable
as ProxyCardType,delayAnimation: null == delayAnimation ? _self.delayAnimation : delayAnimation // ignore: cast_nullable_to_non_nullable
as DelayAnimationType,syncDelayAnimation: null == syncDelayAnimation ? _self.syncDelayAnimation : syncDelayAnimation // ignore: cast_nullable_to_non_nullable
as bool,iconMap: null == iconMap ? _self.iconMap : iconMap // ignore: cast_nullable_to_non_nullable
as Map<String, String>,concurrencyLimit: null == concurrencyLimit ? _self.concurrencyLimit : concurrencyLimit // ignore: cast_nullable_to_non_nullable
as int,showHiddenItems: null == showHiddenItems ? _self.showHiddenItems : showHiddenItems // ignore: cast_nullable_to_non_nullable
as bool,hideTimeoutProxies: null == hideTimeoutProxies ? _self.hideTimeoutProxies : hideTimeoutProxies // ignore: cast_nullable_to_non_nullable
as bool,hasCustomizedStyle: null == hasCustomizedStyle ? _self.hasCustomizedStyle : hasCustomizedStyle // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProxiesStyle].
extension ProxiesStylePatterns on ProxiesStyle {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProxiesStyle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProxiesStyle() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProxiesStyle value)  $default,){
final _that = this;
switch (_that) {
case _ProxiesStyle():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProxiesStyle value)?  $default,){
final _that = this;
switch (_that) {
case _ProxiesStyle() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProxiesType type,  ProxiesSortType sortType,  ProxiesLayout layout,  ProxiesIconStyle iconStyle,  ProxyCardType cardType,  DelayAnimationType delayAnimation,  bool syncDelayAnimation,  Map<String, String> iconMap,  int concurrencyLimit,  bool showHiddenItems,  bool hideTimeoutProxies,  bool hasCustomizedStyle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProxiesStyle() when $default != null:
return $default(_that.type,_that.sortType,_that.layout,_that.iconStyle,_that.cardType,_that.delayAnimation,_that.syncDelayAnimation,_that.iconMap,_that.concurrencyLimit,_that.showHiddenItems,_that.hideTimeoutProxies,_that.hasCustomizedStyle);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProxiesType type,  ProxiesSortType sortType,  ProxiesLayout layout,  ProxiesIconStyle iconStyle,  ProxyCardType cardType,  DelayAnimationType delayAnimation,  bool syncDelayAnimation,  Map<String, String> iconMap,  int concurrencyLimit,  bool showHiddenItems,  bool hideTimeoutProxies,  bool hasCustomizedStyle)  $default,) {final _that = this;
switch (_that) {
case _ProxiesStyle():
return $default(_that.type,_that.sortType,_that.layout,_that.iconStyle,_that.cardType,_that.delayAnimation,_that.syncDelayAnimation,_that.iconMap,_that.concurrencyLimit,_that.showHiddenItems,_that.hideTimeoutProxies,_that.hasCustomizedStyle);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProxiesType type,  ProxiesSortType sortType,  ProxiesLayout layout,  ProxiesIconStyle iconStyle,  ProxyCardType cardType,  DelayAnimationType delayAnimation,  bool syncDelayAnimation,  Map<String, String> iconMap,  int concurrencyLimit,  bool showHiddenItems,  bool hideTimeoutProxies,  bool hasCustomizedStyle)?  $default,) {final _that = this;
switch (_that) {
case _ProxiesStyle() when $default != null:
return $default(_that.type,_that.sortType,_that.layout,_that.iconStyle,_that.cardType,_that.delayAnimation,_that.syncDelayAnimation,_that.iconMap,_that.concurrencyLimit,_that.showHiddenItems,_that.hideTimeoutProxies,_that.hasCustomizedStyle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProxiesStyle implements ProxiesStyle {
  const _ProxiesStyle({this.type = ProxiesType.tab, this.sortType = ProxiesSortType.none, this.layout = ProxiesLayout.standard, this.iconStyle = ProxiesIconStyle.none, this.cardType = ProxyCardType.shrink, this.delayAnimation = DelayAnimationType.none, this.syncDelayAnimation = true,  Map<String, String> iconMap = const {}, this.concurrencyLimit = 250, this.showHiddenItems = false, this.hideTimeoutProxies = false, this.hasCustomizedStyle = false}): _iconMap = iconMap;
  factory _ProxiesStyle.fromJson(Map<String, dynamic> json) => _$ProxiesStyleFromJson(json);

@override@JsonKey() final  ProxiesType type;
@override@JsonKey() final  ProxiesSortType sortType;
@override@JsonKey() final  ProxiesLayout layout;
@override@JsonKey() final  ProxiesIconStyle iconStyle;
@override@JsonKey() final  ProxyCardType cardType;
@override@JsonKey() final  DelayAnimationType delayAnimation;
/// item 6 (Bettbox 1.19.4) — show the chosen delay animation on other pages
/// too, instead of the plain spinner.
///
/// On by default, matching upstream. Turning it off, or leaving the animation
/// at `none`, restores the previous spinner everywhere.
@override@JsonKey() final  bool syncDelayAnimation;
 final  Map<String, String> _iconMap;
@override@JsonKey() Map<String, String> get iconMap {
  if (_iconMap is EqualUnmodifiableMapView) return _iconMap;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_iconMap);
}

@override@JsonKey() final  int concurrencyLimit;
@override@JsonKey() final  bool showHiddenItems;
@override@JsonKey() final  bool hideTimeoutProxies;
@override@JsonKey() final  bool hasCustomizedStyle;

/// Create a copy of ProxiesStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProxiesStyleCopyWith<_ProxiesStyle> get copyWith => __$ProxiesStyleCopyWithImpl<_ProxiesStyle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProxiesStyleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProxiesStyle&&(identical(other.type, type) || other.type == type)&&(identical(other.sortType, sortType) || other.sortType == sortType)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.iconStyle, iconStyle) || other.iconStyle == iconStyle)&&(identical(other.cardType, cardType) || other.cardType == cardType)&&(identical(other.delayAnimation, delayAnimation) || other.delayAnimation == delayAnimation)&&(identical(other.syncDelayAnimation, syncDelayAnimation) || other.syncDelayAnimation == syncDelayAnimation)&&const DeepCollectionEquality().equals(other.iconMap, _iconMap)&&(identical(other.concurrencyLimit, concurrencyLimit) || other.concurrencyLimit == concurrencyLimit)&&(identical(other.showHiddenItems, showHiddenItems) || other.showHiddenItems == showHiddenItems)&&(identical(other.hideTimeoutProxies, hideTimeoutProxies) || other.hideTimeoutProxies == hideTimeoutProxies)&&(identical(other.hasCustomizedStyle, hasCustomizedStyle) || other.hasCustomizedStyle == hasCustomizedStyle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,sortType,layout,iconStyle,cardType,delayAnimation,syncDelayAnimation,const DeepCollectionEquality().hash(_iconMap),concurrencyLimit,showHiddenItems,hideTimeoutProxies,hasCustomizedStyle);
}

@override
String toString() {
    return 'ProxiesStyle(type: $type, sortType: $sortType, layout: $layout, iconStyle: $iconStyle, cardType: $cardType, delayAnimation: $delayAnimation, syncDelayAnimation: $syncDelayAnimation, iconMap: $iconMap, concurrencyLimit: $concurrencyLimit, showHiddenItems: $showHiddenItems, hideTimeoutProxies: $hideTimeoutProxies, hasCustomizedStyle: $hasCustomizedStyle)';
}


}

/// @nodoc
abstract mixin class _$ProxiesStyleCopyWith<$Res> implements $ProxiesStyleCopyWith<$Res> {
  factory _$ProxiesStyleCopyWith(_ProxiesStyle value, $Res Function(_ProxiesStyle) _then) = __$ProxiesStyleCopyWithImpl;
@override @useResult
$Res call({
 ProxiesType type, ProxiesSortType sortType, ProxiesLayout layout, ProxiesIconStyle iconStyle, ProxyCardType cardType, DelayAnimationType delayAnimation, bool syncDelayAnimation, Map<String, String> iconMap, int concurrencyLimit, bool showHiddenItems, bool hideTimeoutProxies, bool hasCustomizedStyle
});




}
/// @nodoc
class __$ProxiesStyleCopyWithImpl<$Res>
    implements _$ProxiesStyleCopyWith<$Res> {
  __$ProxiesStyleCopyWithImpl(this._self, this._then);

  final _ProxiesStyle _self;
  final $Res Function(_ProxiesStyle) _then;

/// Create a copy of ProxiesStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? sortType = null,Object? layout = null,Object? iconStyle = null,Object? cardType = null,Object? delayAnimation = null,Object? syncDelayAnimation = null,Object? iconMap = null,Object? concurrencyLimit = null,Object? showHiddenItems = null,Object? hideTimeoutProxies = null,Object? hasCustomizedStyle = null,}) {
  return _then(_ProxiesStyle(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProxiesType,sortType: null == sortType ? _self.sortType : sortType // ignore: cast_nullable_to_non_nullable
as ProxiesSortType,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as ProxiesLayout,iconStyle: null == iconStyle ? _self.iconStyle : iconStyle // ignore: cast_nullable_to_non_nullable
as ProxiesIconStyle,cardType: null == cardType ? _self.cardType : cardType // ignore: cast_nullable_to_non_nullable
as ProxyCardType,delayAnimation: null == delayAnimation ? _self.delayAnimation : delayAnimation // ignore: cast_nullable_to_non_nullable
as DelayAnimationType,syncDelayAnimation: null == syncDelayAnimation ? _self.syncDelayAnimation : syncDelayAnimation // ignore: cast_nullable_to_non_nullable
as bool,iconMap: null == iconMap ? _self._iconMap : iconMap // ignore: cast_nullable_to_non_nullable
as Map<String, String>,concurrencyLimit: null == concurrencyLimit ? _self.concurrencyLimit : concurrencyLimit // ignore: cast_nullable_to_non_nullable
as int,showHiddenItems: null == showHiddenItems ? _self.showHiddenItems : showHiddenItems // ignore: cast_nullable_to_non_nullable
as bool,hideTimeoutProxies: null == hideTimeoutProxies ? _self.hideTimeoutProxies : hideTimeoutProxies // ignore: cast_nullable_to_non_nullable
as bool,hasCustomizedStyle: null == hasCustomizedStyle ? _self.hasCustomizedStyle : hasCustomizedStyle // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TextScale {

 bool get enable; double get scale;
/// Create a copy of TextScale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextScaleCopyWith<TextScale> get copyWith => _$TextScaleCopyWithImpl<TextScale>(this as TextScale, _$identity);

  /// Serializes this TextScale to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TextScale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextScale&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.scale, _this.scale) || other.scale == _this.scale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TextScale;
  return Object.hash(runtimeType,_this.enable,_this.scale);
}

@override
String toString() {
  final _this = this as TextScale;
  return 'TextScale(enable: ${_this.enable}, scale: ${_this.scale})';
}


}

/// @nodoc
abstract mixin class $TextScaleCopyWith<$Res>  {
  factory $TextScaleCopyWith(TextScale value, $Res Function(TextScale) _then) = _$TextScaleCopyWithImpl;
@useResult
$Res call({
 bool enable, double scale
});




}
/// @nodoc
class _$TextScaleCopyWithImpl<$Res>
    implements $TextScaleCopyWith<$Res> {
  _$TextScaleCopyWithImpl(this._self, this._then);

  final TextScale _self;
  final $Res Function(TextScale) _then;

/// Create a copy of TextScale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? scale = null,}) {
  return _then(TextScale(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TextScale].
extension TextScalePatterns on TextScale {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TextScale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TextScale() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TextScale value)  $default,){
final _that = this;
switch (_that) {
case _TextScale():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TextScale value)?  $default,){
final _that = this;
switch (_that) {
case _TextScale() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable,  double scale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TextScale() when $default != null:
return $default(_that.enable,_that.scale);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable,  double scale)  $default,) {final _that = this;
switch (_that) {
case _TextScale():
return $default(_that.enable,_that.scale);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable,  double scale)?  $default,) {final _that = this;
switch (_that) {
case _TextScale() when $default != null:
return $default(_that.enable,_that.scale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TextScale implements TextScale {
  const _TextScale({this.enable = false, this.scale = 1.0});
  factory _TextScale.fromJson(Map<String, dynamic> json) => _$TextScaleFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey() final  double scale;

/// Create a copy of TextScale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TextScaleCopyWith<_TextScale> get copyWith => __$TextScaleCopyWithImpl<_TextScale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextScaleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TextScale&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.scale, scale) || other.scale == scale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enable,scale);
}

@override
String toString() {
    return 'TextScale(enable: $enable, scale: $scale)';
}


}

/// @nodoc
abstract mixin class _$TextScaleCopyWith<$Res> implements $TextScaleCopyWith<$Res> {
  factory _$TextScaleCopyWith(_TextScale value, $Res Function(_TextScale) _then) = __$TextScaleCopyWithImpl;
@override @useResult
$Res call({
 bool enable, double scale
});




}
/// @nodoc
class __$TextScaleCopyWithImpl<$Res>
    implements _$TextScaleCopyWith<$Res> {
  __$TextScaleCopyWithImpl(this._self, this._then);

  final _TextScale _self;
  final $Res Function(_TextScale) _then;

/// Create a copy of TextScale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? scale = null,}) {
  return _then(_TextScale(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ThemeProps {

 int? get primaryColor; List<int> get primaryColors; ThemeMode get themeMode; DynamicSchemeVariant get schemeVariant;/// Which colour source seeds the `ColorScheme` (D4.2 §5.2).
///
/// Defaults to [ColorSource.fluxora] so the brand stays in charge — and so
/// configs written before this field existed keep working: `@Default`
/// applies whenever the key is absent from JSON.
 ColorSource get colorSource; bool get pureBlack; TextScale get textScale; bool get useDarkIcon; String get appIconStyle; String get notificationIconStyle;@JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic) FluxoraSurfaceStyle get surfaceStyle;@JsonKey(unknownEnumValue: FluxoraMotionStyle.system) FluxoraMotionStyle get motionStyle; double get glassIntensity; double get glassClarity; double get motionIntensity; bool get launchAnimation; bool get autoHideNavigationBar;@JsonKey(fromJson: ThemeProps.readBackgroundImage) String? get backgroundImage; double get backgroundBlur; double get backgroundShade; double get backgroundCardOpacity; bool get useHarmonyFont; bool get invertTrayIcon;
/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThemePropsCopyWith<ThemeProps> get copyWith => _$ThemePropsCopyWithImpl<ThemeProps>(this as ThemeProps, _$identity);

  /// Serializes this ThemeProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ThemeProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThemeProps&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&const DeepCollectionEquality().equals(other.primaryColors, _this.primaryColors)&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.schemeVariant, _this.schemeVariant) || other.schemeVariant == _this.schemeVariant)&&(identical(other.colorSource, _this.colorSource) || other.colorSource == _this.colorSource)&&(identical(other.pureBlack, _this.pureBlack) || other.pureBlack == _this.pureBlack)&&(identical(other.textScale, _this.textScale) || other.textScale == _this.textScale)&&(identical(other.useDarkIcon, _this.useDarkIcon) || other.useDarkIcon == _this.useDarkIcon)&&(identical(other.appIconStyle, _this.appIconStyle) || other.appIconStyle == _this.appIconStyle)&&(identical(other.notificationIconStyle, _this.notificationIconStyle) || other.notificationIconStyle == _this.notificationIconStyle)&&(identical(other.surfaceStyle, _this.surfaceStyle) || other.surfaceStyle == _this.surfaceStyle)&&(identical(other.motionStyle, _this.motionStyle) || other.motionStyle == _this.motionStyle)&&(identical(other.glassIntensity, _this.glassIntensity) || other.glassIntensity == _this.glassIntensity)&&(identical(other.glassClarity, _this.glassClarity) || other.glassClarity == _this.glassClarity)&&(identical(other.motionIntensity, _this.motionIntensity) || other.motionIntensity == _this.motionIntensity)&&(identical(other.launchAnimation, _this.launchAnimation) || other.launchAnimation == _this.launchAnimation)&&(identical(other.autoHideNavigationBar, _this.autoHideNavigationBar) || other.autoHideNavigationBar == _this.autoHideNavigationBar)&&(identical(other.backgroundImage, _this.backgroundImage) || other.backgroundImage == _this.backgroundImage)&&(identical(other.backgroundBlur, _this.backgroundBlur) || other.backgroundBlur == _this.backgroundBlur)&&(identical(other.backgroundShade, _this.backgroundShade) || other.backgroundShade == _this.backgroundShade)&&(identical(other.backgroundCardOpacity, _this.backgroundCardOpacity) || other.backgroundCardOpacity == _this.backgroundCardOpacity)&&(identical(other.useHarmonyFont, _this.useHarmonyFont) || other.useHarmonyFont == _this.useHarmonyFont)&&(identical(other.invertTrayIcon, _this.invertTrayIcon) || other.invertTrayIcon == _this.invertTrayIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ThemeProps;
  return Object.hashAll([runtimeType,_this.primaryColor,const DeepCollectionEquality().hash(_this.primaryColors),_this.themeMode,_this.schemeVariant,_this.colorSource,_this.pureBlack,_this.textScale,_this.useDarkIcon,_this.appIconStyle,_this.notificationIconStyle,_this.surfaceStyle,_this.motionStyle,_this.glassIntensity,_this.glassClarity,_this.motionIntensity,_this.launchAnimation,_this.autoHideNavigationBar,_this.backgroundImage,_this.backgroundBlur,_this.backgroundShade,_this.backgroundCardOpacity,_this.useHarmonyFont,_this.invertTrayIcon]);
}

@override
String toString() {
  final _this = this as ThemeProps;
  return 'ThemeProps(primaryColor: ${_this.primaryColor}, primaryColors: ${_this.primaryColors}, themeMode: ${_this.themeMode}, schemeVariant: ${_this.schemeVariant}, colorSource: ${_this.colorSource}, pureBlack: ${_this.pureBlack}, textScale: ${_this.textScale}, useDarkIcon: ${_this.useDarkIcon}, appIconStyle: ${_this.appIconStyle}, notificationIconStyle: ${_this.notificationIconStyle}, surfaceStyle: ${_this.surfaceStyle}, motionStyle: ${_this.motionStyle}, glassIntensity: ${_this.glassIntensity}, glassClarity: ${_this.glassClarity}, motionIntensity: ${_this.motionIntensity}, launchAnimation: ${_this.launchAnimation}, autoHideNavigationBar: ${_this.autoHideNavigationBar}, backgroundImage: ${_this.backgroundImage}, backgroundBlur: ${_this.backgroundBlur}, backgroundShade: ${_this.backgroundShade}, backgroundCardOpacity: ${_this.backgroundCardOpacity}, useHarmonyFont: ${_this.useHarmonyFont}, invertTrayIcon: ${_this.invertTrayIcon})';
}


}

/// @nodoc
abstract mixin class $ThemePropsCopyWith<$Res>  {
  factory $ThemePropsCopyWith(ThemeProps value, $Res Function(ThemeProps) _then) = _$ThemePropsCopyWithImpl;
@useResult
$Res call({
 int? primaryColor, List<int> primaryColors, ThemeMode themeMode, DynamicSchemeVariant schemeVariant, ColorSource colorSource, bool pureBlack, TextScale textScale, bool useDarkIcon, String appIconStyle, String notificationIconStyle,@JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic) FluxoraSurfaceStyle surfaceStyle,@JsonKey(unknownEnumValue: FluxoraMotionStyle.system) FluxoraMotionStyle motionStyle, double glassIntensity, double glassClarity, double motionIntensity, bool launchAnimation, bool autoHideNavigationBar,@JsonKey(fromJson: ThemeProps.readBackgroundImage) String? backgroundImage, double backgroundBlur, double backgroundShade, double backgroundCardOpacity, bool useHarmonyFont, bool invertTrayIcon
});


$TextScaleCopyWith<$Res> get textScale;

}
/// @nodoc
class _$ThemePropsCopyWithImpl<$Res>
    implements $ThemePropsCopyWith<$Res> {
  _$ThemePropsCopyWithImpl(this._self, this._then);

  final ThemeProps _self;
  final $Res Function(ThemeProps) _then;

/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? primaryColor = freezed,Object? primaryColors = null,Object? themeMode = null,Object? schemeVariant = null,Object? colorSource = null,Object? pureBlack = null,Object? textScale = null,Object? useDarkIcon = null,Object? appIconStyle = null,Object? notificationIconStyle = null,Object? surfaceStyle = null,Object? motionStyle = null,Object? glassIntensity = null,Object? glassClarity = null,Object? motionIntensity = null,Object? launchAnimation = null,Object? autoHideNavigationBar = null,Object? backgroundImage = freezed,Object? backgroundBlur = null,Object? backgroundShade = null,Object? backgroundCardOpacity = null,Object? useHarmonyFont = null,Object? invertTrayIcon = null,}) {
  return _then(ThemeProps(
primaryColor: freezed == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as int?,primaryColors: null == primaryColors ? _self.primaryColors : primaryColors // ignore: cast_nullable_to_non_nullable
as List<int>,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,schemeVariant: null == schemeVariant ? _self.schemeVariant : schemeVariant // ignore: cast_nullable_to_non_nullable
as DynamicSchemeVariant,colorSource: null == colorSource ? _self.colorSource : colorSource // ignore: cast_nullable_to_non_nullable
as ColorSource,pureBlack: null == pureBlack ? _self.pureBlack : pureBlack // ignore: cast_nullable_to_non_nullable
as bool,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as TextScale,useDarkIcon: null == useDarkIcon ? _self.useDarkIcon : useDarkIcon // ignore: cast_nullable_to_non_nullable
as bool,appIconStyle: null == appIconStyle ? _self.appIconStyle : appIconStyle // ignore: cast_nullable_to_non_nullable
as String,notificationIconStyle: null == notificationIconStyle ? _self.notificationIconStyle : notificationIconStyle // ignore: cast_nullable_to_non_nullable
as String,surfaceStyle: null == surfaceStyle ? _self.surfaceStyle : surfaceStyle // ignore: cast_nullable_to_non_nullable
as FluxoraSurfaceStyle,motionStyle: null == motionStyle ? _self.motionStyle : motionStyle // ignore: cast_nullable_to_non_nullable
as FluxoraMotionStyle,glassIntensity: null == glassIntensity ? _self.glassIntensity : glassIntensity // ignore: cast_nullable_to_non_nullable
as double,glassClarity: null == glassClarity ? _self.glassClarity : glassClarity // ignore: cast_nullable_to_non_nullable
as double,motionIntensity: null == motionIntensity ? _self.motionIntensity : motionIntensity // ignore: cast_nullable_to_non_nullable
as double,launchAnimation: null == launchAnimation ? _self.launchAnimation : launchAnimation // ignore: cast_nullable_to_non_nullable
as bool,autoHideNavigationBar: null == autoHideNavigationBar ? _self.autoHideNavigationBar : autoHideNavigationBar // ignore: cast_nullable_to_non_nullable
as bool,backgroundImage: freezed == backgroundImage ? _self.backgroundImage : backgroundImage // ignore: cast_nullable_to_non_nullable
as String?,backgroundBlur: null == backgroundBlur ? _self.backgroundBlur : backgroundBlur // ignore: cast_nullable_to_non_nullable
as double,backgroundShade: null == backgroundShade ? _self.backgroundShade : backgroundShade // ignore: cast_nullable_to_non_nullable
as double,backgroundCardOpacity: null == backgroundCardOpacity ? _self.backgroundCardOpacity : backgroundCardOpacity // ignore: cast_nullable_to_non_nullable
as double,useHarmonyFont: null == useHarmonyFont ? _self.useHarmonyFont : useHarmonyFont // ignore: cast_nullable_to_non_nullable
as bool,invertTrayIcon: null == invertTrayIcon ? _self.invertTrayIcon : invertTrayIcon // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextScaleCopyWith<$Res> get textScale {
  
  return $TextScaleCopyWith<$Res>(_self.textScale, (value) {
    return _then(_self.copyWith(textScale: value));
  });
}
}


/// Adds pattern-matching-related methods to [ThemeProps].
extension ThemePropsPatterns on ThemeProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ThemeProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ThemeProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ThemeProps value)  $default,){
final _that = this;
switch (_that) {
case _ThemeProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ThemeProps value)?  $default,){
final _that = this;
switch (_that) {
case _ThemeProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? primaryColor,  List<int> primaryColors,  ThemeMode themeMode,  DynamicSchemeVariant schemeVariant,  ColorSource colorSource,  bool pureBlack,  TextScale textScale,  bool useDarkIcon,  String appIconStyle,  String notificationIconStyle, @JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic)  FluxoraSurfaceStyle surfaceStyle, @JsonKey(unknownEnumValue: FluxoraMotionStyle.system)  FluxoraMotionStyle motionStyle,  double glassIntensity,  double glassClarity,  double motionIntensity,  bool launchAnimation,  bool autoHideNavigationBar, @JsonKey(fromJson: ThemeProps.readBackgroundImage)  String? backgroundImage,  double backgroundBlur,  double backgroundShade,  double backgroundCardOpacity,  bool useHarmonyFont,  bool invertTrayIcon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ThemeProps() when $default != null:
return $default(_that.primaryColor,_that.primaryColors,_that.themeMode,_that.schemeVariant,_that.colorSource,_that.pureBlack,_that.textScale,_that.useDarkIcon,_that.appIconStyle,_that.notificationIconStyle,_that.surfaceStyle,_that.motionStyle,_that.glassIntensity,_that.glassClarity,_that.motionIntensity,_that.launchAnimation,_that.autoHideNavigationBar,_that.backgroundImage,_that.backgroundBlur,_that.backgroundShade,_that.backgroundCardOpacity,_that.useHarmonyFont,_that.invertTrayIcon);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? primaryColor,  List<int> primaryColors,  ThemeMode themeMode,  DynamicSchemeVariant schemeVariant,  ColorSource colorSource,  bool pureBlack,  TextScale textScale,  bool useDarkIcon,  String appIconStyle,  String notificationIconStyle, @JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic)  FluxoraSurfaceStyle surfaceStyle, @JsonKey(unknownEnumValue: FluxoraMotionStyle.system)  FluxoraMotionStyle motionStyle,  double glassIntensity,  double glassClarity,  double motionIntensity,  bool launchAnimation,  bool autoHideNavigationBar, @JsonKey(fromJson: ThemeProps.readBackgroundImage)  String? backgroundImage,  double backgroundBlur,  double backgroundShade,  double backgroundCardOpacity,  bool useHarmonyFont,  bool invertTrayIcon)  $default,) {final _that = this;
switch (_that) {
case _ThemeProps():
return $default(_that.primaryColor,_that.primaryColors,_that.themeMode,_that.schemeVariant,_that.colorSource,_that.pureBlack,_that.textScale,_that.useDarkIcon,_that.appIconStyle,_that.notificationIconStyle,_that.surfaceStyle,_that.motionStyle,_that.glassIntensity,_that.glassClarity,_that.motionIntensity,_that.launchAnimation,_that.autoHideNavigationBar,_that.backgroundImage,_that.backgroundBlur,_that.backgroundShade,_that.backgroundCardOpacity,_that.useHarmonyFont,_that.invertTrayIcon);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? primaryColor,  List<int> primaryColors,  ThemeMode themeMode,  DynamicSchemeVariant schemeVariant,  ColorSource colorSource,  bool pureBlack,  TextScale textScale,  bool useDarkIcon,  String appIconStyle,  String notificationIconStyle, @JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic)  FluxoraSurfaceStyle surfaceStyle, @JsonKey(unknownEnumValue: FluxoraMotionStyle.system)  FluxoraMotionStyle motionStyle,  double glassIntensity,  double glassClarity,  double motionIntensity,  bool launchAnimation,  bool autoHideNavigationBar, @JsonKey(fromJson: ThemeProps.readBackgroundImage)  String? backgroundImage,  double backgroundBlur,  double backgroundShade,  double backgroundCardOpacity,  bool useHarmonyFont,  bool invertTrayIcon)?  $default,) {final _that = this;
switch (_that) {
case _ThemeProps() when $default != null:
return $default(_that.primaryColor,_that.primaryColors,_that.themeMode,_that.schemeVariant,_that.colorSource,_that.pureBlack,_that.textScale,_that.useDarkIcon,_that.appIconStyle,_that.notificationIconStyle,_that.surfaceStyle,_that.motionStyle,_that.glassIntensity,_that.glassClarity,_that.motionIntensity,_that.launchAnimation,_that.autoHideNavigationBar,_that.backgroundImage,_that.backgroundBlur,_that.backgroundShade,_that.backgroundCardOpacity,_that.useHarmonyFont,_that.invertTrayIcon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ThemeProps implements ThemeProps {
  const _ThemeProps({this.primaryColor,  List<int> primaryColors = defaultPrimaryColors, this.themeMode = ThemeMode.system, this.schemeVariant = DynamicSchemeVariant.tonalSpot, this.colorSource = ColorSource.fluxora, this.pureBlack = false, this.textScale = const TextScale(), this.useDarkIcon = false, this.appIconStyle = 'official', this.notificationIconStyle = 'flow', @JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic) this.surfaceStyle = FluxoraSurfaceStyle.hybrid, @JsonKey(unknownEnumValue: FluxoraMotionStyle.system) this.motionStyle = FluxoraMotionStyle.system, this.glassIntensity = .55, this.glassClarity = .5, this.motionIntensity = .5, this.launchAnimation = true, this.autoHideNavigationBar = false, @JsonKey(fromJson: ThemeProps.readBackgroundImage) this.backgroundImage, this.backgroundBlur = .25, this.backgroundShade = .35, this.backgroundCardOpacity = .82, this.useHarmonyFont = false, this.invertTrayIcon = false}): _primaryColors = primaryColors;
  factory _ThemeProps.fromJson(Map<String, dynamic> json) => _$ThemePropsFromJson(json);

@override final  int? primaryColor;
 final  List<int> _primaryColors;
@override@JsonKey() List<int> get primaryColors {
  if (_primaryColors is EqualUnmodifiableListView) return _primaryColors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_primaryColors);
}

@override@JsonKey() final  ThemeMode themeMode;
@override@JsonKey() final  DynamicSchemeVariant schemeVariant;
/// Which colour source seeds the `ColorScheme` (D4.2 §5.2).
///
/// Defaults to [ColorSource.fluxora] so the brand stays in charge — and so
/// configs written before this field existed keep working: `@Default`
/// applies whenever the key is absent from JSON.
@override@JsonKey() final  ColorSource colorSource;
@override@JsonKey() final  bool pureBlack;
@override@JsonKey() final  TextScale textScale;
@override@JsonKey() final  bool useDarkIcon;
@override@JsonKey() final  String appIconStyle;
@override@JsonKey() final  String notificationIconStyle;
@override@JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic) final  FluxoraSurfaceStyle surfaceStyle;
@override@JsonKey(unknownEnumValue: FluxoraMotionStyle.system) final  FluxoraMotionStyle motionStyle;
@override@JsonKey() final  double glassIntensity;
@override@JsonKey() final  double glassClarity;
@override@JsonKey() final  double motionIntensity;
@override@JsonKey() final  bool launchAnimation;
@override@JsonKey() final  bool autoHideNavigationBar;
@override@JsonKey(fromJson: ThemeProps.readBackgroundImage) final  String? backgroundImage;
@override@JsonKey() final  double backgroundBlur;
@override@JsonKey() final  double backgroundShade;
@override@JsonKey() final  double backgroundCardOpacity;
@override@JsonKey() final  bool useHarmonyFont;
@override@JsonKey() final  bool invertTrayIcon;

/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ThemePropsCopyWith<_ThemeProps> get copyWith => __$ThemePropsCopyWithImpl<_ThemeProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ThemePropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ThemeProps&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&const DeepCollectionEquality().equals(other.primaryColors, _primaryColors)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.schemeVariant, schemeVariant) || other.schemeVariant == schemeVariant)&&(identical(other.colorSource, colorSource) || other.colorSource == colorSource)&&(identical(other.pureBlack, pureBlack) || other.pureBlack == pureBlack)&&(identical(other.textScale, textScale) || other.textScale == textScale)&&(identical(other.useDarkIcon, useDarkIcon) || other.useDarkIcon == useDarkIcon)&&(identical(other.appIconStyle, appIconStyle) || other.appIconStyle == appIconStyle)&&(identical(other.notificationIconStyle, notificationIconStyle) || other.notificationIconStyle == notificationIconStyle)&&(identical(other.surfaceStyle, surfaceStyle) || other.surfaceStyle == surfaceStyle)&&(identical(other.motionStyle, motionStyle) || other.motionStyle == motionStyle)&&(identical(other.glassIntensity, glassIntensity) || other.glassIntensity == glassIntensity)&&(identical(other.glassClarity, glassClarity) || other.glassClarity == glassClarity)&&(identical(other.motionIntensity, motionIntensity) || other.motionIntensity == motionIntensity)&&(identical(other.launchAnimation, launchAnimation) || other.launchAnimation == launchAnimation)&&(identical(other.autoHideNavigationBar, autoHideNavigationBar) || other.autoHideNavigationBar == autoHideNavigationBar)&&(identical(other.backgroundImage, backgroundImage) || other.backgroundImage == backgroundImage)&&(identical(other.backgroundBlur, backgroundBlur) || other.backgroundBlur == backgroundBlur)&&(identical(other.backgroundShade, backgroundShade) || other.backgroundShade == backgroundShade)&&(identical(other.backgroundCardOpacity, backgroundCardOpacity) || other.backgroundCardOpacity == backgroundCardOpacity)&&(identical(other.useHarmonyFont, useHarmonyFont) || other.useHarmonyFont == useHarmonyFont)&&(identical(other.invertTrayIcon, invertTrayIcon) || other.invertTrayIcon == invertTrayIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,primaryColor,const DeepCollectionEquality().hash(_primaryColors),themeMode,schemeVariant,colorSource,pureBlack,textScale,useDarkIcon,appIconStyle,notificationIconStyle,surfaceStyle,motionStyle,glassIntensity,glassClarity,motionIntensity,launchAnimation,autoHideNavigationBar,backgroundImage,backgroundBlur,backgroundShade,backgroundCardOpacity,useHarmonyFont,invertTrayIcon]);
}

@override
String toString() {
    return 'ThemeProps(primaryColor: $primaryColor, primaryColors: $primaryColors, themeMode: $themeMode, schemeVariant: $schemeVariant, colorSource: $colorSource, pureBlack: $pureBlack, textScale: $textScale, useDarkIcon: $useDarkIcon, appIconStyle: $appIconStyle, notificationIconStyle: $notificationIconStyle, surfaceStyle: $surfaceStyle, motionStyle: $motionStyle, glassIntensity: $glassIntensity, glassClarity: $glassClarity, motionIntensity: $motionIntensity, launchAnimation: $launchAnimation, autoHideNavigationBar: $autoHideNavigationBar, backgroundImage: $backgroundImage, backgroundBlur: $backgroundBlur, backgroundShade: $backgroundShade, backgroundCardOpacity: $backgroundCardOpacity, useHarmonyFont: $useHarmonyFont, invertTrayIcon: $invertTrayIcon)';
}


}

/// @nodoc
abstract mixin class _$ThemePropsCopyWith<$Res> implements $ThemePropsCopyWith<$Res> {
  factory _$ThemePropsCopyWith(_ThemeProps value, $Res Function(_ThemeProps) _then) = __$ThemePropsCopyWithImpl;
@override @useResult
$Res call({
 int? primaryColor, List<int> primaryColors, ThemeMode themeMode, DynamicSchemeVariant schemeVariant, ColorSource colorSource, bool pureBlack, TextScale textScale, bool useDarkIcon, String appIconStyle, String notificationIconStyle,@JsonKey(unknownEnumValue: FluxoraSurfaceStyle.classic) FluxoraSurfaceStyle surfaceStyle,@JsonKey(unknownEnumValue: FluxoraMotionStyle.system) FluxoraMotionStyle motionStyle, double glassIntensity, double glassClarity, double motionIntensity, bool launchAnimation, bool autoHideNavigationBar,@JsonKey(fromJson: ThemeProps.readBackgroundImage) String? backgroundImage, double backgroundBlur, double backgroundShade, double backgroundCardOpacity, bool useHarmonyFont, bool invertTrayIcon
});


@override $TextScaleCopyWith<$Res> get textScale;

}
/// @nodoc
class __$ThemePropsCopyWithImpl<$Res>
    implements _$ThemePropsCopyWith<$Res> {
  __$ThemePropsCopyWithImpl(this._self, this._then);

  final _ThemeProps _self;
  final $Res Function(_ThemeProps) _then;

/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? primaryColor = freezed,Object? primaryColors = null,Object? themeMode = null,Object? schemeVariant = null,Object? colorSource = null,Object? pureBlack = null,Object? textScale = null,Object? useDarkIcon = null,Object? appIconStyle = null,Object? notificationIconStyle = null,Object? surfaceStyle = null,Object? motionStyle = null,Object? glassIntensity = null,Object? glassClarity = null,Object? motionIntensity = null,Object? launchAnimation = null,Object? autoHideNavigationBar = null,Object? backgroundImage = freezed,Object? backgroundBlur = null,Object? backgroundShade = null,Object? backgroundCardOpacity = null,Object? useHarmonyFont = null,Object? invertTrayIcon = null,}) {
  return _then(_ThemeProps(
primaryColor: freezed == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as int?,primaryColors: null == primaryColors ? _self._primaryColors : primaryColors // ignore: cast_nullable_to_non_nullable
as List<int>,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,schemeVariant: null == schemeVariant ? _self.schemeVariant : schemeVariant // ignore: cast_nullable_to_non_nullable
as DynamicSchemeVariant,colorSource: null == colorSource ? _self.colorSource : colorSource // ignore: cast_nullable_to_non_nullable
as ColorSource,pureBlack: null == pureBlack ? _self.pureBlack : pureBlack // ignore: cast_nullable_to_non_nullable
as bool,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as TextScale,useDarkIcon: null == useDarkIcon ? _self.useDarkIcon : useDarkIcon // ignore: cast_nullable_to_non_nullable
as bool,appIconStyle: null == appIconStyle ? _self.appIconStyle : appIconStyle // ignore: cast_nullable_to_non_nullable
as String,notificationIconStyle: null == notificationIconStyle ? _self.notificationIconStyle : notificationIconStyle // ignore: cast_nullable_to_non_nullable
as String,surfaceStyle: null == surfaceStyle ? _self.surfaceStyle : surfaceStyle // ignore: cast_nullable_to_non_nullable
as FluxoraSurfaceStyle,motionStyle: null == motionStyle ? _self.motionStyle : motionStyle // ignore: cast_nullable_to_non_nullable
as FluxoraMotionStyle,glassIntensity: null == glassIntensity ? _self.glassIntensity : glassIntensity // ignore: cast_nullable_to_non_nullable
as double,glassClarity: null == glassClarity ? _self.glassClarity : glassClarity // ignore: cast_nullable_to_non_nullable
as double,motionIntensity: null == motionIntensity ? _self.motionIntensity : motionIntensity // ignore: cast_nullable_to_non_nullable
as double,launchAnimation: null == launchAnimation ? _self.launchAnimation : launchAnimation // ignore: cast_nullable_to_non_nullable
as bool,autoHideNavigationBar: null == autoHideNavigationBar ? _self.autoHideNavigationBar : autoHideNavigationBar // ignore: cast_nullable_to_non_nullable
as bool,backgroundImage: freezed == backgroundImage ? _self.backgroundImage : backgroundImage // ignore: cast_nullable_to_non_nullable
as String?,backgroundBlur: null == backgroundBlur ? _self.backgroundBlur : backgroundBlur // ignore: cast_nullable_to_non_nullable
as double,backgroundShade: null == backgroundShade ? _self.backgroundShade : backgroundShade // ignore: cast_nullable_to_non_nullable
as double,backgroundCardOpacity: null == backgroundCardOpacity ? _self.backgroundCardOpacity : backgroundCardOpacity // ignore: cast_nullable_to_non_nullable
as double,useHarmonyFont: null == useHarmonyFont ? _self.useHarmonyFont : useHarmonyFont // ignore: cast_nullable_to_non_nullable
as bool,invertTrayIcon: null == invertTrayIcon ? _self.invertTrayIcon : invertTrayIcon // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ThemeProps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextScaleCopyWith<$Res> get textScale {
  
  return $TextScaleCopyWith<$Res>(_self.textScale, (value) {
    return _then(_self.copyWith(textScale: value));
  });
}
}


/// @nodoc
mixin _$ScriptProps {

 String? get currentId; List<Script> get scripts;
/// Create a copy of ScriptProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScriptPropsCopyWith<ScriptProps> get copyWith => _$ScriptPropsCopyWithImpl<ScriptProps>(this as ScriptProps, _$identity);

  /// Serializes this ScriptProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScriptProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScriptProps&&(identical(other.currentId, _this.currentId) || other.currentId == _this.currentId)&&const DeepCollectionEquality().equals(other.scripts, _this.scripts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScriptProps;
  return Object.hash(runtimeType,_this.currentId,const DeepCollectionEquality().hash(_this.scripts));
}

@override
String toString() {
  final _this = this as ScriptProps;
  return 'ScriptProps(currentId: ${_this.currentId}, scripts: ${_this.scripts})';
}


}

/// @nodoc
abstract mixin class $ScriptPropsCopyWith<$Res>  {
  factory $ScriptPropsCopyWith(ScriptProps value, $Res Function(ScriptProps) _then) = _$ScriptPropsCopyWithImpl;
@useResult
$Res call({
 String? currentId, List<Script> scripts
});




}
/// @nodoc
class _$ScriptPropsCopyWithImpl<$Res>
    implements $ScriptPropsCopyWith<$Res> {
  _$ScriptPropsCopyWithImpl(this._self, this._then);

  final ScriptProps _self;
  final $Res Function(ScriptProps) _then;

/// Create a copy of ScriptProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentId = freezed,Object? scripts = null,}) {
  return _then(ScriptProps(
currentId: freezed == currentId ? _self.currentId : currentId // ignore: cast_nullable_to_non_nullable
as String?,scripts: null == scripts ? _self.scripts : scripts // ignore: cast_nullable_to_non_nullable
as List<Script>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScriptProps].
extension ScriptPropsPatterns on ScriptProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScriptProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScriptProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScriptProps value)  $default,){
final _that = this;
switch (_that) {
case _ScriptProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScriptProps value)?  $default,){
final _that = this;
switch (_that) {
case _ScriptProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? currentId,  List<Script> scripts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScriptProps() when $default != null:
return $default(_that.currentId,_that.scripts);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? currentId,  List<Script> scripts)  $default,) {final _that = this;
switch (_that) {
case _ScriptProps():
return $default(_that.currentId,_that.scripts);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? currentId,  List<Script> scripts)?  $default,) {final _that = this;
switch (_that) {
case _ScriptProps() when $default != null:
return $default(_that.currentId,_that.scripts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScriptProps implements ScriptProps {
  const _ScriptProps({this.currentId,  List<Script> scripts = const []}): _scripts = scripts;
  factory _ScriptProps.fromJson(Map<String, dynamic> json) => _$ScriptPropsFromJson(json);

@override final  String? currentId;
 final  List<Script> _scripts;
@override@JsonKey() List<Script> get scripts {
  if (_scripts is EqualUnmodifiableListView) return _scripts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scripts);
}


/// Create a copy of ScriptProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScriptPropsCopyWith<_ScriptProps> get copyWith => __$ScriptPropsCopyWithImpl<_ScriptProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScriptPropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScriptProps&&(identical(other.currentId, currentId) || other.currentId == currentId)&&const DeepCollectionEquality().equals(other.scripts, _scripts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentId,const DeepCollectionEquality().hash(_scripts));
}

@override
String toString() {
    return 'ScriptProps(currentId: $currentId, scripts: $scripts)';
}


}

/// @nodoc
abstract mixin class _$ScriptPropsCopyWith<$Res> implements $ScriptPropsCopyWith<$Res> {
  factory _$ScriptPropsCopyWith(_ScriptProps value, $Res Function(_ScriptProps) _then) = __$ScriptPropsCopyWithImpl;
@override @useResult
$Res call({
 String? currentId, List<Script> scripts
});




}
/// @nodoc
class __$ScriptPropsCopyWithImpl<$Res>
    implements _$ScriptPropsCopyWith<$Res> {
  __$ScriptPropsCopyWithImpl(this._self, this._then);

  final _ScriptProps _self;
  final $Res Function(_ScriptProps) _then;

/// Create a copy of ScriptProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentId = freezed,Object? scripts = null,}) {
  return _then(_ScriptProps(
currentId: freezed == currentId ? _self.currentId : currentId // ignore: cast_nullable_to_non_nullable
as String?,scripts: null == scripts ? _self._scripts : scripts // ignore: cast_nullable_to_non_nullable
as List<Script>,
  ));
}


}


/// @nodoc
mixin _$AggregateProfile {

 String get id; String get name; String? get profileId; String? get baseProfileId; List<String> get memberIds; bool get hideSourceProfiles; AggregateMode? get mode; AggregateScriptTiming? get scriptTiming; bool? get mergeNodes; bool? get mergeGroups; bool? get mergeRules; bool? get mergeRuleProviders; bool? get mergeMemberScripts; bool? get applyNodeOverrides; OverrideData? get overrideData;
/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AggregateProfileCopyWith<AggregateProfile> get copyWith => _$AggregateProfileCopyWithImpl<AggregateProfile>(this as AggregateProfile, _$identity);

  /// Serializes this AggregateProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AggregateProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AggregateProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.baseProfileId, _this.baseProfileId) || other.baseProfileId == _this.baseProfileId)&&const DeepCollectionEquality().equals(other.memberIds, _this.memberIds)&&(identical(other.hideSourceProfiles, _this.hideSourceProfiles) || other.hideSourceProfiles == _this.hideSourceProfiles)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.scriptTiming, _this.scriptTiming) || other.scriptTiming == _this.scriptTiming)&&(identical(other.mergeNodes, _this.mergeNodes) || other.mergeNodes == _this.mergeNodes)&&(identical(other.mergeGroups, _this.mergeGroups) || other.mergeGroups == _this.mergeGroups)&&(identical(other.mergeRules, _this.mergeRules) || other.mergeRules == _this.mergeRules)&&(identical(other.mergeRuleProviders, _this.mergeRuleProviders) || other.mergeRuleProviders == _this.mergeRuleProviders)&&(identical(other.mergeMemberScripts, _this.mergeMemberScripts) || other.mergeMemberScripts == _this.mergeMemberScripts)&&(identical(other.applyNodeOverrides, _this.applyNodeOverrides) || other.applyNodeOverrides == _this.applyNodeOverrides)&&(identical(other.overrideData, _this.overrideData) || other.overrideData == _this.overrideData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AggregateProfile;
  return Object.hash(runtimeType,_this.id,_this.name,_this.profileId,_this.baseProfileId,const DeepCollectionEquality().hash(_this.memberIds),_this.hideSourceProfiles,_this.mode,_this.scriptTiming,_this.mergeNodes,_this.mergeGroups,_this.mergeRules,_this.mergeRuleProviders,_this.mergeMemberScripts,_this.applyNodeOverrides,_this.overrideData);
}

@override
String toString() {
  final _this = this as AggregateProfile;
  return 'AggregateProfile(id: ${_this.id}, name: ${_this.name}, profileId: ${_this.profileId}, baseProfileId: ${_this.baseProfileId}, memberIds: ${_this.memberIds}, hideSourceProfiles: ${_this.hideSourceProfiles}, mode: ${_this.mode}, scriptTiming: ${_this.scriptTiming}, mergeNodes: ${_this.mergeNodes}, mergeGroups: ${_this.mergeGroups}, mergeRules: ${_this.mergeRules}, mergeRuleProviders: ${_this.mergeRuleProviders}, mergeMemberScripts: ${_this.mergeMemberScripts}, applyNodeOverrides: ${_this.applyNodeOverrides}, overrideData: ${_this.overrideData})';
}


}

/// @nodoc
abstract mixin class $AggregateProfileCopyWith<$Res>  {
  factory $AggregateProfileCopyWith(AggregateProfile value, $Res Function(AggregateProfile) _then) = _$AggregateProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? profileId, String? baseProfileId, List<String> memberIds, bool hideSourceProfiles, AggregateMode? mode, AggregateScriptTiming? scriptTiming, bool? mergeNodes, bool? mergeGroups, bool? mergeRules, bool? mergeRuleProviders, bool? mergeMemberScripts, bool? applyNodeOverrides, OverrideData? overrideData
});


$OverrideDataCopyWith<$Res>? get overrideData;

}
/// @nodoc
class _$AggregateProfileCopyWithImpl<$Res>
    implements $AggregateProfileCopyWith<$Res> {
  _$AggregateProfileCopyWithImpl(this._self, this._then);

  final AggregateProfile _self;
  final $Res Function(AggregateProfile) _then;

/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? profileId = freezed,Object? baseProfileId = freezed,Object? memberIds = null,Object? hideSourceProfiles = null,Object? mode = freezed,Object? scriptTiming = freezed,Object? mergeNodes = freezed,Object? mergeGroups = freezed,Object? mergeRules = freezed,Object? mergeRuleProviders = freezed,Object? mergeMemberScripts = freezed,Object? applyNodeOverrides = freezed,Object? overrideData = freezed,}) {
  return _then(AggregateProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,baseProfileId: freezed == baseProfileId ? _self.baseProfileId : baseProfileId // ignore: cast_nullable_to_non_nullable
as String?,memberIds: null == memberIds ? _self.memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,hideSourceProfiles: null == hideSourceProfiles ? _self.hideSourceProfiles : hideSourceProfiles // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AggregateMode?,scriptTiming: freezed == scriptTiming ? _self.scriptTiming : scriptTiming // ignore: cast_nullable_to_non_nullable
as AggregateScriptTiming?,mergeNodes: freezed == mergeNodes ? _self.mergeNodes : mergeNodes // ignore: cast_nullable_to_non_nullable
as bool?,mergeGroups: freezed == mergeGroups ? _self.mergeGroups : mergeGroups // ignore: cast_nullable_to_non_nullable
as bool?,mergeRules: freezed == mergeRules ? _self.mergeRules : mergeRules // ignore: cast_nullable_to_non_nullable
as bool?,mergeRuleProviders: freezed == mergeRuleProviders ? _self.mergeRuleProviders : mergeRuleProviders // ignore: cast_nullable_to_non_nullable
as bool?,mergeMemberScripts: freezed == mergeMemberScripts ? _self.mergeMemberScripts : mergeMemberScripts // ignore: cast_nullable_to_non_nullable
as bool?,applyNodeOverrides: freezed == applyNodeOverrides ? _self.applyNodeOverrides : applyNodeOverrides // ignore: cast_nullable_to_non_nullable
as bool?,overrideData: freezed == overrideData ? _self.overrideData : overrideData // ignore: cast_nullable_to_non_nullable
as OverrideData?,
  ));
}
/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverrideDataCopyWith<$Res>? get overrideData {
    if (_self.overrideData == null) {
    return null;
  }

  return $OverrideDataCopyWith<$Res>(_self.overrideData!, (value) {
    return _then(_self.copyWith(overrideData: value));
  });
}
}


/// Adds pattern-matching-related methods to [AggregateProfile].
extension AggregateProfilePatterns on AggregateProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AggregateProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AggregateProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AggregateProfile value)  $default,){
final _that = this;
switch (_that) {
case _AggregateProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AggregateProfile value)?  $default,){
final _that = this;
switch (_that) {
case _AggregateProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? profileId,  String? baseProfileId,  List<String> memberIds,  bool hideSourceProfiles,  AggregateMode? mode,  AggregateScriptTiming? scriptTiming,  bool? mergeNodes,  bool? mergeGroups,  bool? mergeRules,  bool? mergeRuleProviders,  bool? mergeMemberScripts,  bool? applyNodeOverrides,  OverrideData? overrideData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AggregateProfile() when $default != null:
return $default(_that.id,_that.name,_that.profileId,_that.baseProfileId,_that.memberIds,_that.hideSourceProfiles,_that.mode,_that.scriptTiming,_that.mergeNodes,_that.mergeGroups,_that.mergeRules,_that.mergeRuleProviders,_that.mergeMemberScripts,_that.applyNodeOverrides,_that.overrideData);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? profileId,  String? baseProfileId,  List<String> memberIds,  bool hideSourceProfiles,  AggregateMode? mode,  AggregateScriptTiming? scriptTiming,  bool? mergeNodes,  bool? mergeGroups,  bool? mergeRules,  bool? mergeRuleProviders,  bool? mergeMemberScripts,  bool? applyNodeOverrides,  OverrideData? overrideData)  $default,) {final _that = this;
switch (_that) {
case _AggregateProfile():
return $default(_that.id,_that.name,_that.profileId,_that.baseProfileId,_that.memberIds,_that.hideSourceProfiles,_that.mode,_that.scriptTiming,_that.mergeNodes,_that.mergeGroups,_that.mergeRules,_that.mergeRuleProviders,_that.mergeMemberScripts,_that.applyNodeOverrides,_that.overrideData);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? profileId,  String? baseProfileId,  List<String> memberIds,  bool hideSourceProfiles,  AggregateMode? mode,  AggregateScriptTiming? scriptTiming,  bool? mergeNodes,  bool? mergeGroups,  bool? mergeRules,  bool? mergeRuleProviders,  bool? mergeMemberScripts,  bool? applyNodeOverrides,  OverrideData? overrideData)?  $default,) {final _that = this;
switch (_that) {
case _AggregateProfile() when $default != null:
return $default(_that.id,_that.name,_that.profileId,_that.baseProfileId,_that.memberIds,_that.hideSourceProfiles,_that.mode,_that.scriptTiming,_that.mergeNodes,_that.mergeGroups,_that.mergeRules,_that.mergeRuleProviders,_that.mergeMemberScripts,_that.applyNodeOverrides,_that.overrideData);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AggregateProfile implements AggregateProfile {
  const _AggregateProfile({required this.id, required this.name, this.profileId, this.baseProfileId,  List<String> memberIds = const [], this.hideSourceProfiles = false, this.mode, this.scriptTiming, this.mergeNodes, this.mergeGroups, this.mergeRules, this.mergeRuleProviders, this.mergeMemberScripts, this.applyNodeOverrides, this.overrideData}): _memberIds = memberIds;
  factory _AggregateProfile.fromJson(Map<String, dynamic> json) => _$AggregateProfileFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? profileId;
@override final  String? baseProfileId;
 final  List<String> _memberIds;
@override@JsonKey() List<String> get memberIds {
  if (_memberIds is EqualUnmodifiableListView) return _memberIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberIds);
}

@override@JsonKey() final  bool hideSourceProfiles;
@override final  AggregateMode? mode;
@override final  AggregateScriptTiming? scriptTiming;
@override final  bool? mergeNodes;
@override final  bool? mergeGroups;
@override final  bool? mergeRules;
@override final  bool? mergeRuleProviders;
@override final  bool? mergeMemberScripts;
@override final  bool? applyNodeOverrides;
@override final  OverrideData? overrideData;

/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AggregateProfileCopyWith<_AggregateProfile> get copyWith => __$AggregateProfileCopyWithImpl<_AggregateProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AggregateProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AggregateProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.baseProfileId, baseProfileId) || other.baseProfileId == baseProfileId)&&const DeepCollectionEquality().equals(other.memberIds, _memberIds)&&(identical(other.hideSourceProfiles, hideSourceProfiles) || other.hideSourceProfiles == hideSourceProfiles)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.scriptTiming, scriptTiming) || other.scriptTiming == scriptTiming)&&(identical(other.mergeNodes, mergeNodes) || other.mergeNodes == mergeNodes)&&(identical(other.mergeGroups, mergeGroups) || other.mergeGroups == mergeGroups)&&(identical(other.mergeRules, mergeRules) || other.mergeRules == mergeRules)&&(identical(other.mergeRuleProviders, mergeRuleProviders) || other.mergeRuleProviders == mergeRuleProviders)&&(identical(other.mergeMemberScripts, mergeMemberScripts) || other.mergeMemberScripts == mergeMemberScripts)&&(identical(other.applyNodeOverrides, applyNodeOverrides) || other.applyNodeOverrides == applyNodeOverrides)&&(identical(other.overrideData, overrideData) || other.overrideData == overrideData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,profileId,baseProfileId,const DeepCollectionEquality().hash(_memberIds),hideSourceProfiles,mode,scriptTiming,mergeNodes,mergeGroups,mergeRules,mergeRuleProviders,mergeMemberScripts,applyNodeOverrides,overrideData);
}

@override
String toString() {
    return 'AggregateProfile(id: $id, name: $name, profileId: $profileId, baseProfileId: $baseProfileId, memberIds: $memberIds, hideSourceProfiles: $hideSourceProfiles, mode: $mode, scriptTiming: $scriptTiming, mergeNodes: $mergeNodes, mergeGroups: $mergeGroups, mergeRules: $mergeRules, mergeRuleProviders: $mergeRuleProviders, mergeMemberScripts: $mergeMemberScripts, applyNodeOverrides: $applyNodeOverrides, overrideData: $overrideData)';
}


}

/// @nodoc
abstract mixin class _$AggregateProfileCopyWith<$Res> implements $AggregateProfileCopyWith<$Res> {
  factory _$AggregateProfileCopyWith(_AggregateProfile value, $Res Function(_AggregateProfile) _then) = __$AggregateProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? profileId, String? baseProfileId, List<String> memberIds, bool hideSourceProfiles, AggregateMode? mode, AggregateScriptTiming? scriptTiming, bool? mergeNodes, bool? mergeGroups, bool? mergeRules, bool? mergeRuleProviders, bool? mergeMemberScripts, bool? applyNodeOverrides, OverrideData? overrideData
});


@override $OverrideDataCopyWith<$Res>? get overrideData;

}
/// @nodoc
class __$AggregateProfileCopyWithImpl<$Res>
    implements _$AggregateProfileCopyWith<$Res> {
  __$AggregateProfileCopyWithImpl(this._self, this._then);

  final _AggregateProfile _self;
  final $Res Function(_AggregateProfile) _then;

/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? profileId = freezed,Object? baseProfileId = freezed,Object? memberIds = null,Object? hideSourceProfiles = null,Object? mode = freezed,Object? scriptTiming = freezed,Object? mergeNodes = freezed,Object? mergeGroups = freezed,Object? mergeRules = freezed,Object? mergeRuleProviders = freezed,Object? mergeMemberScripts = freezed,Object? applyNodeOverrides = freezed,Object? overrideData = freezed,}) {
  return _then(_AggregateProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,baseProfileId: freezed == baseProfileId ? _self.baseProfileId : baseProfileId // ignore: cast_nullable_to_non_nullable
as String?,memberIds: null == memberIds ? _self._memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,hideSourceProfiles: null == hideSourceProfiles ? _self.hideSourceProfiles : hideSourceProfiles // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AggregateMode?,scriptTiming: freezed == scriptTiming ? _self.scriptTiming : scriptTiming // ignore: cast_nullable_to_non_nullable
as AggregateScriptTiming?,mergeNodes: freezed == mergeNodes ? _self.mergeNodes : mergeNodes // ignore: cast_nullable_to_non_nullable
as bool?,mergeGroups: freezed == mergeGroups ? _self.mergeGroups : mergeGroups // ignore: cast_nullable_to_non_nullable
as bool?,mergeRules: freezed == mergeRules ? _self.mergeRules : mergeRules // ignore: cast_nullable_to_non_nullable
as bool?,mergeRuleProviders: freezed == mergeRuleProviders ? _self.mergeRuleProviders : mergeRuleProviders // ignore: cast_nullable_to_non_nullable
as bool?,mergeMemberScripts: freezed == mergeMemberScripts ? _self.mergeMemberScripts : mergeMemberScripts // ignore: cast_nullable_to_non_nullable
as bool?,applyNodeOverrides: freezed == applyNodeOverrides ? _self.applyNodeOverrides : applyNodeOverrides // ignore: cast_nullable_to_non_nullable
as bool?,overrideData: freezed == overrideData ? _self.overrideData : overrideData // ignore: cast_nullable_to_non_nullable
as OverrideData?,
  ));
}

/// Create a copy of AggregateProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverrideDataCopyWith<$Res>? get overrideData {
    if (_self.overrideData == null) {
    return null;
  }

  return $OverrideDataCopyWith<$Res>(_self.overrideData!, (value) {
    return _then(_self.copyWith(overrideData: value));
  });
}
}


/// @nodoc
mixin _$Config {

@JsonKey(fromJson: AppSettingProps.safeFromJson) AppSettingProps get appSetting; List<Profile> get profiles; List<HotKeyAction> get hotKeyActions; AggregateMode get aggregateMode; AggregateScriptTiming get aggregateScriptTiming; bool get aggregateMergeNodes; bool get aggregateMergeGroups; bool get aggregateMergeRules; bool get aggregateMergeRuleProviders; bool get aggregateMergeMemberScripts; bool get aggregateApplyNodeOverrides; OverrideData get aggregateOverrideData; List<AggregateProfile> get aggregates; String? get currentAggregateId; String? get currentProfileId; bool get overrideDns; bool get overrideNtp; bool get overrideSniffer; bool get overrideTunnel; bool get overrideExperimental; bool get overrideTestUrl; DAV? get dav; NetworkProps get networkProps;@JsonKey(fromJson: VpnProps.safeFromJson) VpnProps get vpnProps;@JsonKey(fromJson: ThemeProps.safeFromJson) ThemeProps get themeProps; ProxiesStyle get proxiesStyle; WindowProps get windowProps;@JsonKey(fromJson: ClashConfig.safeFormJson) ClashConfig get patchClashConfig; ScriptProps get scriptProps; String get nodeExcludeFilter; int get healthCheckTimeout;
/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfigCopyWith<Config> get copyWith => _$ConfigCopyWithImpl<Config>(this as Config, _$identity);

  /// Serializes this Config to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Config;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Config&&(identical(other.appSetting, _this.appSetting) || other.appSetting == _this.appSetting)&&const DeepCollectionEquality().equals(other.profiles, _this.profiles)&&const DeepCollectionEquality().equals(other.hotKeyActions, _this.hotKeyActions)&&(identical(other.aggregateMode, _this.aggregateMode) || other.aggregateMode == _this.aggregateMode)&&(identical(other.aggregateScriptTiming, _this.aggregateScriptTiming) || other.aggregateScriptTiming == _this.aggregateScriptTiming)&&(identical(other.aggregateMergeNodes, _this.aggregateMergeNodes) || other.aggregateMergeNodes == _this.aggregateMergeNodes)&&(identical(other.aggregateMergeGroups, _this.aggregateMergeGroups) || other.aggregateMergeGroups == _this.aggregateMergeGroups)&&(identical(other.aggregateMergeRules, _this.aggregateMergeRules) || other.aggregateMergeRules == _this.aggregateMergeRules)&&(identical(other.aggregateMergeRuleProviders, _this.aggregateMergeRuleProviders) || other.aggregateMergeRuleProviders == _this.aggregateMergeRuleProviders)&&(identical(other.aggregateMergeMemberScripts, _this.aggregateMergeMemberScripts) || other.aggregateMergeMemberScripts == _this.aggregateMergeMemberScripts)&&(identical(other.aggregateApplyNodeOverrides, _this.aggregateApplyNodeOverrides) || other.aggregateApplyNodeOverrides == _this.aggregateApplyNodeOverrides)&&(identical(other.aggregateOverrideData, _this.aggregateOverrideData) || other.aggregateOverrideData == _this.aggregateOverrideData)&&const DeepCollectionEquality().equals(other.aggregates, _this.aggregates)&&(identical(other.currentAggregateId, _this.currentAggregateId) || other.currentAggregateId == _this.currentAggregateId)&&(identical(other.currentProfileId, _this.currentProfileId) || other.currentProfileId == _this.currentProfileId)&&(identical(other.overrideDns, _this.overrideDns) || other.overrideDns == _this.overrideDns)&&(identical(other.overrideNtp, _this.overrideNtp) || other.overrideNtp == _this.overrideNtp)&&(identical(other.overrideSniffer, _this.overrideSniffer) || other.overrideSniffer == _this.overrideSniffer)&&(identical(other.overrideTunnel, _this.overrideTunnel) || other.overrideTunnel == _this.overrideTunnel)&&(identical(other.overrideExperimental, _this.overrideExperimental) || other.overrideExperimental == _this.overrideExperimental)&&(identical(other.overrideTestUrl, _this.overrideTestUrl) || other.overrideTestUrl == _this.overrideTestUrl)&&(identical(other.dav, _this.dav) || other.dav == _this.dav)&&(identical(other.networkProps, _this.networkProps) || other.networkProps == _this.networkProps)&&(identical(other.vpnProps, _this.vpnProps) || other.vpnProps == _this.vpnProps)&&(identical(other.themeProps, _this.themeProps) || other.themeProps == _this.themeProps)&&(identical(other.proxiesStyle, _this.proxiesStyle) || other.proxiesStyle == _this.proxiesStyle)&&(identical(other.windowProps, _this.windowProps) || other.windowProps == _this.windowProps)&&(identical(other.patchClashConfig, _this.patchClashConfig) || other.patchClashConfig == _this.patchClashConfig)&&(identical(other.scriptProps, _this.scriptProps) || other.scriptProps == _this.scriptProps)&&(identical(other.nodeExcludeFilter, _this.nodeExcludeFilter) || other.nodeExcludeFilter == _this.nodeExcludeFilter)&&(identical(other.healthCheckTimeout, _this.healthCheckTimeout) || other.healthCheckTimeout == _this.healthCheckTimeout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Config;
  return Object.hashAll([runtimeType,_this.appSetting,const DeepCollectionEquality().hash(_this.profiles),const DeepCollectionEquality().hash(_this.hotKeyActions),_this.aggregateMode,_this.aggregateScriptTiming,_this.aggregateMergeNodes,_this.aggregateMergeGroups,_this.aggregateMergeRules,_this.aggregateMergeRuleProviders,_this.aggregateMergeMemberScripts,_this.aggregateApplyNodeOverrides,_this.aggregateOverrideData,const DeepCollectionEquality().hash(_this.aggregates),_this.currentAggregateId,_this.currentProfileId,_this.overrideDns,_this.overrideNtp,_this.overrideSniffer,_this.overrideTunnel,_this.overrideExperimental,_this.overrideTestUrl,_this.dav,_this.networkProps,_this.vpnProps,_this.themeProps,_this.proxiesStyle,_this.windowProps,_this.patchClashConfig,_this.scriptProps,_this.nodeExcludeFilter,_this.healthCheckTimeout]);
}

@override
String toString() {
  final _this = this as Config;
  return 'Config(appSetting: ${_this.appSetting}, profiles: ${_this.profiles}, hotKeyActions: ${_this.hotKeyActions}, aggregateMode: ${_this.aggregateMode}, aggregateScriptTiming: ${_this.aggregateScriptTiming}, aggregateMergeNodes: ${_this.aggregateMergeNodes}, aggregateMergeGroups: ${_this.aggregateMergeGroups}, aggregateMergeRules: ${_this.aggregateMergeRules}, aggregateMergeRuleProviders: ${_this.aggregateMergeRuleProviders}, aggregateMergeMemberScripts: ${_this.aggregateMergeMemberScripts}, aggregateApplyNodeOverrides: ${_this.aggregateApplyNodeOverrides}, aggregateOverrideData: ${_this.aggregateOverrideData}, aggregates: ${_this.aggregates}, currentAggregateId: ${_this.currentAggregateId}, currentProfileId: ${_this.currentProfileId}, overrideDns: ${_this.overrideDns}, overrideNtp: ${_this.overrideNtp}, overrideSniffer: ${_this.overrideSniffer}, overrideTunnel: ${_this.overrideTunnel}, overrideExperimental: ${_this.overrideExperimental}, overrideTestUrl: ${_this.overrideTestUrl}, dav: ${_this.dav}, networkProps: ${_this.networkProps}, vpnProps: ${_this.vpnProps}, themeProps: ${_this.themeProps}, proxiesStyle: ${_this.proxiesStyle}, windowProps: ${_this.windowProps}, patchClashConfig: ${_this.patchClashConfig}, scriptProps: ${_this.scriptProps}, nodeExcludeFilter: ${_this.nodeExcludeFilter}, healthCheckTimeout: ${_this.healthCheckTimeout})';
}


}

/// @nodoc
abstract mixin class $ConfigCopyWith<$Res>  {
  factory $ConfigCopyWith(Config value, $Res Function(Config) _then) = _$ConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: AppSettingProps.safeFromJson) AppSettingProps appSetting, List<Profile> profiles, List<HotKeyAction> hotKeyActions, AggregateMode aggregateMode, AggregateScriptTiming aggregateScriptTiming, bool aggregateMergeNodes, bool aggregateMergeGroups, bool aggregateMergeRules, bool aggregateMergeRuleProviders, bool aggregateMergeMemberScripts, bool aggregateApplyNodeOverrides, OverrideData aggregateOverrideData, List<AggregateProfile> aggregates, String? currentAggregateId, String? currentProfileId, bool overrideDns, bool overrideNtp, bool overrideSniffer, bool overrideTunnel, bool overrideExperimental, bool overrideTestUrl, DAV? dav, NetworkProps networkProps,@JsonKey(fromJson: VpnProps.safeFromJson) VpnProps vpnProps,@JsonKey(fromJson: ThemeProps.safeFromJson) ThemeProps themeProps, ProxiesStyle proxiesStyle, WindowProps windowProps,@JsonKey(fromJson: ClashConfig.safeFormJson) ClashConfig patchClashConfig, ScriptProps scriptProps, String nodeExcludeFilter, int healthCheckTimeout
});


$AppSettingPropsCopyWith<$Res> get appSetting;$OverrideDataCopyWith<$Res> get aggregateOverrideData;$DAVCopyWith<$Res>? get dav;$NetworkPropsCopyWith<$Res> get networkProps;$VpnPropsCopyWith<$Res> get vpnProps;$ThemePropsCopyWith<$Res> get themeProps;$ProxiesStyleCopyWith<$Res> get proxiesStyle;$WindowPropsCopyWith<$Res> get windowProps;$ClashConfigCopyWith<$Res> get patchClashConfig;$ScriptPropsCopyWith<$Res> get scriptProps;

}
/// @nodoc
class _$ConfigCopyWithImpl<$Res>
    implements $ConfigCopyWith<$Res> {
  _$ConfigCopyWithImpl(this._self, this._then);

  final Config _self;
  final $Res Function(Config) _then;

/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appSetting = null,Object? profiles = null,Object? hotKeyActions = null,Object? aggregateMode = null,Object? aggregateScriptTiming = null,Object? aggregateMergeNodes = null,Object? aggregateMergeGroups = null,Object? aggregateMergeRules = null,Object? aggregateMergeRuleProviders = null,Object? aggregateMergeMemberScripts = null,Object? aggregateApplyNodeOverrides = null,Object? aggregateOverrideData = null,Object? aggregates = null,Object? currentAggregateId = freezed,Object? currentProfileId = freezed,Object? overrideDns = null,Object? overrideNtp = null,Object? overrideSniffer = null,Object? overrideTunnel = null,Object? overrideExperimental = null,Object? overrideTestUrl = null,Object? dav = freezed,Object? networkProps = null,Object? vpnProps = null,Object? themeProps = null,Object? proxiesStyle = null,Object? windowProps = null,Object? patchClashConfig = null,Object? scriptProps = null,Object? nodeExcludeFilter = null,Object? healthCheckTimeout = null,}) {
  return _then(Config(
appSetting: null == appSetting ? _self.appSetting : appSetting // ignore: cast_nullable_to_non_nullable
as AppSettingProps,profiles: null == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<Profile>,hotKeyActions: null == hotKeyActions ? _self.hotKeyActions : hotKeyActions // ignore: cast_nullable_to_non_nullable
as List<HotKeyAction>,aggregateMode: null == aggregateMode ? _self.aggregateMode : aggregateMode // ignore: cast_nullable_to_non_nullable
as AggregateMode,aggregateScriptTiming: null == aggregateScriptTiming ? _self.aggregateScriptTiming : aggregateScriptTiming // ignore: cast_nullable_to_non_nullable
as AggregateScriptTiming,aggregateMergeNodes: null == aggregateMergeNodes ? _self.aggregateMergeNodes : aggregateMergeNodes // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeGroups: null == aggregateMergeGroups ? _self.aggregateMergeGroups : aggregateMergeGroups // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeRules: null == aggregateMergeRules ? _self.aggregateMergeRules : aggregateMergeRules // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeRuleProviders: null == aggregateMergeRuleProviders ? _self.aggregateMergeRuleProviders : aggregateMergeRuleProviders // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeMemberScripts: null == aggregateMergeMemberScripts ? _self.aggregateMergeMemberScripts : aggregateMergeMemberScripts // ignore: cast_nullable_to_non_nullable
as bool,aggregateApplyNodeOverrides: null == aggregateApplyNodeOverrides ? _self.aggregateApplyNodeOverrides : aggregateApplyNodeOverrides // ignore: cast_nullable_to_non_nullable
as bool,aggregateOverrideData: null == aggregateOverrideData ? _self.aggregateOverrideData : aggregateOverrideData // ignore: cast_nullable_to_non_nullable
as OverrideData,aggregates: null == aggregates ? _self.aggregates : aggregates // ignore: cast_nullable_to_non_nullable
as List<AggregateProfile>,currentAggregateId: freezed == currentAggregateId ? _self.currentAggregateId : currentAggregateId // ignore: cast_nullable_to_non_nullable
as String?,currentProfileId: freezed == currentProfileId ? _self.currentProfileId : currentProfileId // ignore: cast_nullable_to_non_nullable
as String?,overrideDns: null == overrideDns ? _self.overrideDns : overrideDns // ignore: cast_nullable_to_non_nullable
as bool,overrideNtp: null == overrideNtp ? _self.overrideNtp : overrideNtp // ignore: cast_nullable_to_non_nullable
as bool,overrideSniffer: null == overrideSniffer ? _self.overrideSniffer : overrideSniffer // ignore: cast_nullable_to_non_nullable
as bool,overrideTunnel: null == overrideTunnel ? _self.overrideTunnel : overrideTunnel // ignore: cast_nullable_to_non_nullable
as bool,overrideExperimental: null == overrideExperimental ? _self.overrideExperimental : overrideExperimental // ignore: cast_nullable_to_non_nullable
as bool,overrideTestUrl: null == overrideTestUrl ? _self.overrideTestUrl : overrideTestUrl // ignore: cast_nullable_to_non_nullable
as bool,dav: freezed == dav ? _self.dav : dav // ignore: cast_nullable_to_non_nullable
as DAV?,networkProps: null == networkProps ? _self.networkProps : networkProps // ignore: cast_nullable_to_non_nullable
as NetworkProps,vpnProps: null == vpnProps ? _self.vpnProps : vpnProps // ignore: cast_nullable_to_non_nullable
as VpnProps,themeProps: null == themeProps ? _self.themeProps : themeProps // ignore: cast_nullable_to_non_nullable
as ThemeProps,proxiesStyle: null == proxiesStyle ? _self.proxiesStyle : proxiesStyle // ignore: cast_nullable_to_non_nullable
as ProxiesStyle,windowProps: null == windowProps ? _self.windowProps : windowProps // ignore: cast_nullable_to_non_nullable
as WindowProps,patchClashConfig: null == patchClashConfig ? _self.patchClashConfig : patchClashConfig // ignore: cast_nullable_to_non_nullable
as ClashConfig,scriptProps: null == scriptProps ? _self.scriptProps : scriptProps // ignore: cast_nullable_to_non_nullable
as ScriptProps,nodeExcludeFilter: null == nodeExcludeFilter ? _self.nodeExcludeFilter : nodeExcludeFilter // ignore: cast_nullable_to_non_nullable
as String,healthCheckTimeout: null == healthCheckTimeout ? _self.healthCheckTimeout : healthCheckTimeout // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppSettingPropsCopyWith<$Res> get appSetting {
  
  return $AppSettingPropsCopyWith<$Res>(_self.appSetting, (value) {
    return _then(_self.copyWith(appSetting: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverrideDataCopyWith<$Res> get aggregateOverrideData {
  
  return $OverrideDataCopyWith<$Res>(_self.aggregateOverrideData, (value) {
    return _then(_self.copyWith(aggregateOverrideData: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DAVCopyWith<$Res>? get dav {
    if (_self.dav == null) {
    return null;
  }

  return $DAVCopyWith<$Res>(_self.dav!, (value) {
    return _then(_self.copyWith(dav: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkPropsCopyWith<$Res> get networkProps {
  
  return $NetworkPropsCopyWith<$Res>(_self.networkProps, (value) {
    return _then(_self.copyWith(networkProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VpnPropsCopyWith<$Res> get vpnProps {
  
  return $VpnPropsCopyWith<$Res>(_self.vpnProps, (value) {
    return _then(_self.copyWith(vpnProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ThemePropsCopyWith<$Res> get themeProps {
  
  return $ThemePropsCopyWith<$Res>(_self.themeProps, (value) {
    return _then(_self.copyWith(themeProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProxiesStyleCopyWith<$Res> get proxiesStyle {
  
  return $ProxiesStyleCopyWith<$Res>(_self.proxiesStyle, (value) {
    return _then(_self.copyWith(proxiesStyle: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindowPropsCopyWith<$Res> get windowProps {
  
  return $WindowPropsCopyWith<$Res>(_self.windowProps, (value) {
    return _then(_self.copyWith(windowProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClashConfigCopyWith<$Res> get patchClashConfig {
  
  return $ClashConfigCopyWith<$Res>(_self.patchClashConfig, (value) {
    return _then(_self.copyWith(patchClashConfig: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScriptPropsCopyWith<$Res> get scriptProps {
  
  return $ScriptPropsCopyWith<$Res>(_self.scriptProps, (value) {
    return _then(_self.copyWith(scriptProps: value));
  });
}
}


/// Adds pattern-matching-related methods to [Config].
extension ConfigPatterns on Config {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Config value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Config() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Config value)  $default,){
final _that = this;
switch (_that) {
case _Config():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Config value)?  $default,){
final _that = this;
switch (_that) {
case _Config() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: AppSettingProps.safeFromJson)  AppSettingProps appSetting,  List<Profile> profiles,  List<HotKeyAction> hotKeyActions,  AggregateMode aggregateMode,  AggregateScriptTiming aggregateScriptTiming,  bool aggregateMergeNodes,  bool aggregateMergeGroups,  bool aggregateMergeRules,  bool aggregateMergeRuleProviders,  bool aggregateMergeMemberScripts,  bool aggregateApplyNodeOverrides,  OverrideData aggregateOverrideData,  List<AggregateProfile> aggregates,  String? currentAggregateId,  String? currentProfileId,  bool overrideDns,  bool overrideNtp,  bool overrideSniffer,  bool overrideTunnel,  bool overrideExperimental,  bool overrideTestUrl,  DAV? dav,  NetworkProps networkProps, @JsonKey(fromJson: VpnProps.safeFromJson)  VpnProps vpnProps, @JsonKey(fromJson: ThemeProps.safeFromJson)  ThemeProps themeProps,  ProxiesStyle proxiesStyle,  WindowProps windowProps, @JsonKey(fromJson: ClashConfig.safeFormJson)  ClashConfig patchClashConfig,  ScriptProps scriptProps,  String nodeExcludeFilter,  int healthCheckTimeout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Config() when $default != null:
return $default(_that.appSetting,_that.profiles,_that.hotKeyActions,_that.aggregateMode,_that.aggregateScriptTiming,_that.aggregateMergeNodes,_that.aggregateMergeGroups,_that.aggregateMergeRules,_that.aggregateMergeRuleProviders,_that.aggregateMergeMemberScripts,_that.aggregateApplyNodeOverrides,_that.aggregateOverrideData,_that.aggregates,_that.currentAggregateId,_that.currentProfileId,_that.overrideDns,_that.overrideNtp,_that.overrideSniffer,_that.overrideTunnel,_that.overrideExperimental,_that.overrideTestUrl,_that.dav,_that.networkProps,_that.vpnProps,_that.themeProps,_that.proxiesStyle,_that.windowProps,_that.patchClashConfig,_that.scriptProps,_that.nodeExcludeFilter,_that.healthCheckTimeout);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: AppSettingProps.safeFromJson)  AppSettingProps appSetting,  List<Profile> profiles,  List<HotKeyAction> hotKeyActions,  AggregateMode aggregateMode,  AggregateScriptTiming aggregateScriptTiming,  bool aggregateMergeNodes,  bool aggregateMergeGroups,  bool aggregateMergeRules,  bool aggregateMergeRuleProviders,  bool aggregateMergeMemberScripts,  bool aggregateApplyNodeOverrides,  OverrideData aggregateOverrideData,  List<AggregateProfile> aggregates,  String? currentAggregateId,  String? currentProfileId,  bool overrideDns,  bool overrideNtp,  bool overrideSniffer,  bool overrideTunnel,  bool overrideExperimental,  bool overrideTestUrl,  DAV? dav,  NetworkProps networkProps, @JsonKey(fromJson: VpnProps.safeFromJson)  VpnProps vpnProps, @JsonKey(fromJson: ThemeProps.safeFromJson)  ThemeProps themeProps,  ProxiesStyle proxiesStyle,  WindowProps windowProps, @JsonKey(fromJson: ClashConfig.safeFormJson)  ClashConfig patchClashConfig,  ScriptProps scriptProps,  String nodeExcludeFilter,  int healthCheckTimeout)  $default,) {final _that = this;
switch (_that) {
case _Config():
return $default(_that.appSetting,_that.profiles,_that.hotKeyActions,_that.aggregateMode,_that.aggregateScriptTiming,_that.aggregateMergeNodes,_that.aggregateMergeGroups,_that.aggregateMergeRules,_that.aggregateMergeRuleProviders,_that.aggregateMergeMemberScripts,_that.aggregateApplyNodeOverrides,_that.aggregateOverrideData,_that.aggregates,_that.currentAggregateId,_that.currentProfileId,_that.overrideDns,_that.overrideNtp,_that.overrideSniffer,_that.overrideTunnel,_that.overrideExperimental,_that.overrideTestUrl,_that.dav,_that.networkProps,_that.vpnProps,_that.themeProps,_that.proxiesStyle,_that.windowProps,_that.patchClashConfig,_that.scriptProps,_that.nodeExcludeFilter,_that.healthCheckTimeout);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: AppSettingProps.safeFromJson)  AppSettingProps appSetting,  List<Profile> profiles,  List<HotKeyAction> hotKeyActions,  AggregateMode aggregateMode,  AggregateScriptTiming aggregateScriptTiming,  bool aggregateMergeNodes,  bool aggregateMergeGroups,  bool aggregateMergeRules,  bool aggregateMergeRuleProviders,  bool aggregateMergeMemberScripts,  bool aggregateApplyNodeOverrides,  OverrideData aggregateOverrideData,  List<AggregateProfile> aggregates,  String? currentAggregateId,  String? currentProfileId,  bool overrideDns,  bool overrideNtp,  bool overrideSniffer,  bool overrideTunnel,  bool overrideExperimental,  bool overrideTestUrl,  DAV? dav,  NetworkProps networkProps, @JsonKey(fromJson: VpnProps.safeFromJson)  VpnProps vpnProps, @JsonKey(fromJson: ThemeProps.safeFromJson)  ThemeProps themeProps,  ProxiesStyle proxiesStyle,  WindowProps windowProps, @JsonKey(fromJson: ClashConfig.safeFormJson)  ClashConfig patchClashConfig,  ScriptProps scriptProps,  String nodeExcludeFilter,  int healthCheckTimeout)?  $default,) {final _that = this;
switch (_that) {
case _Config() when $default != null:
return $default(_that.appSetting,_that.profiles,_that.hotKeyActions,_that.aggregateMode,_that.aggregateScriptTiming,_that.aggregateMergeNodes,_that.aggregateMergeGroups,_that.aggregateMergeRules,_that.aggregateMergeRuleProviders,_that.aggregateMergeMemberScripts,_that.aggregateApplyNodeOverrides,_that.aggregateOverrideData,_that.aggregates,_that.currentAggregateId,_that.currentProfileId,_that.overrideDns,_that.overrideNtp,_that.overrideSniffer,_that.overrideTunnel,_that.overrideExperimental,_that.overrideTestUrl,_that.dav,_that.networkProps,_that.vpnProps,_that.themeProps,_that.proxiesStyle,_that.windowProps,_that.patchClashConfig,_that.scriptProps,_that.nodeExcludeFilter,_that.healthCheckTimeout);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Config implements Config {
  const _Config({@JsonKey(fromJson: AppSettingProps.safeFromJson) this.appSetting = defaultAppSettingProps,  List<Profile> profiles = const [],  List<HotKeyAction> hotKeyActions = const [], this.aggregateMode = AggregateMode.nodePool, this.aggregateScriptTiming = AggregateScriptTiming.after, this.aggregateMergeNodes = true, this.aggregateMergeGroups = true, this.aggregateMergeRules = true, this.aggregateMergeRuleProviders = true, this.aggregateMergeMemberScripts = true, this.aggregateApplyNodeOverrides = true, this.aggregateOverrideData = const OverrideData(),  List<AggregateProfile> aggregates = const [], this.currentAggregateId, this.currentProfileId, this.overrideDns = false, this.overrideNtp = false, this.overrideSniffer = false, this.overrideTunnel = false, this.overrideExperimental = false, this.overrideTestUrl = true, this.dav, this.networkProps = defaultNetworkProps, @JsonKey(fromJson: VpnProps.safeFromJson) this.vpnProps = defaultVpnProps, @JsonKey(fromJson: ThemeProps.safeFromJson) required this.themeProps, this.proxiesStyle = defaultProxiesStyle, this.windowProps = defaultWindowProps, @JsonKey(fromJson: ClashConfig.safeFormJson) this.patchClashConfig = defaultClashConfig, this.scriptProps = const ScriptProps(), this.nodeExcludeFilter = '', this.healthCheckTimeout = 5000}): _profiles = profiles,_hotKeyActions = hotKeyActions,_aggregates = aggregates;
  factory _Config.fromJson(Map<String, dynamic> json) => _$ConfigFromJson(json);

@override@JsonKey(fromJson: AppSettingProps.safeFromJson) final  AppSettingProps appSetting;
 final  List<Profile> _profiles;
@override@JsonKey() List<Profile> get profiles {
  if (_profiles is EqualUnmodifiableListView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profiles);
}

 final  List<HotKeyAction> _hotKeyActions;
@override@JsonKey() List<HotKeyAction> get hotKeyActions {
  if (_hotKeyActions is EqualUnmodifiableListView) return _hotKeyActions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hotKeyActions);
}

@override@JsonKey() final  AggregateMode aggregateMode;
@override@JsonKey() final  AggregateScriptTiming aggregateScriptTiming;
@override@JsonKey() final  bool aggregateMergeNodes;
@override@JsonKey() final  bool aggregateMergeGroups;
@override@JsonKey() final  bool aggregateMergeRules;
@override@JsonKey() final  bool aggregateMergeRuleProviders;
@override@JsonKey() final  bool aggregateMergeMemberScripts;
@override@JsonKey() final  bool aggregateApplyNodeOverrides;
@override@JsonKey() final  OverrideData aggregateOverrideData;
 final  List<AggregateProfile> _aggregates;
@override@JsonKey() List<AggregateProfile> get aggregates {
  if (_aggregates is EqualUnmodifiableListView) return _aggregates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aggregates);
}

@override final  String? currentAggregateId;
@override final  String? currentProfileId;
@override@JsonKey() final  bool overrideDns;
@override@JsonKey() final  bool overrideNtp;
@override@JsonKey() final  bool overrideSniffer;
@override@JsonKey() final  bool overrideTunnel;
@override@JsonKey() final  bool overrideExperimental;
@override@JsonKey() final  bool overrideTestUrl;
@override final  DAV? dav;
@override@JsonKey() final  NetworkProps networkProps;
@override@JsonKey(fromJson: VpnProps.safeFromJson) final  VpnProps vpnProps;
@override@JsonKey(fromJson: ThemeProps.safeFromJson) final  ThemeProps themeProps;
@override@JsonKey() final  ProxiesStyle proxiesStyle;
@override@JsonKey() final  WindowProps windowProps;
@override@JsonKey(fromJson: ClashConfig.safeFormJson) final  ClashConfig patchClashConfig;
@override@JsonKey() final  ScriptProps scriptProps;
@override@JsonKey() final  String nodeExcludeFilter;
@override@JsonKey() final  int healthCheckTimeout;

/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConfigCopyWith<_Config> get copyWith => __$ConfigCopyWithImpl<_Config>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Config&&(identical(other.appSetting, appSetting) || other.appSetting == appSetting)&&const DeepCollectionEquality().equals(other.profiles, _profiles)&&const DeepCollectionEquality().equals(other.hotKeyActions, _hotKeyActions)&&(identical(other.aggregateMode, aggregateMode) || other.aggregateMode == aggregateMode)&&(identical(other.aggregateScriptTiming, aggregateScriptTiming) || other.aggregateScriptTiming == aggregateScriptTiming)&&(identical(other.aggregateMergeNodes, aggregateMergeNodes) || other.aggregateMergeNodes == aggregateMergeNodes)&&(identical(other.aggregateMergeGroups, aggregateMergeGroups) || other.aggregateMergeGroups == aggregateMergeGroups)&&(identical(other.aggregateMergeRules, aggregateMergeRules) || other.aggregateMergeRules == aggregateMergeRules)&&(identical(other.aggregateMergeRuleProviders, aggregateMergeRuleProviders) || other.aggregateMergeRuleProviders == aggregateMergeRuleProviders)&&(identical(other.aggregateMergeMemberScripts, aggregateMergeMemberScripts) || other.aggregateMergeMemberScripts == aggregateMergeMemberScripts)&&(identical(other.aggregateApplyNodeOverrides, aggregateApplyNodeOverrides) || other.aggregateApplyNodeOverrides == aggregateApplyNodeOverrides)&&(identical(other.aggregateOverrideData, aggregateOverrideData) || other.aggregateOverrideData == aggregateOverrideData)&&const DeepCollectionEquality().equals(other.aggregates, _aggregates)&&(identical(other.currentAggregateId, currentAggregateId) || other.currentAggregateId == currentAggregateId)&&(identical(other.currentProfileId, currentProfileId) || other.currentProfileId == currentProfileId)&&(identical(other.overrideDns, overrideDns) || other.overrideDns == overrideDns)&&(identical(other.overrideNtp, overrideNtp) || other.overrideNtp == overrideNtp)&&(identical(other.overrideSniffer, overrideSniffer) || other.overrideSniffer == overrideSniffer)&&(identical(other.overrideTunnel, overrideTunnel) || other.overrideTunnel == overrideTunnel)&&(identical(other.overrideExperimental, overrideExperimental) || other.overrideExperimental == overrideExperimental)&&(identical(other.overrideTestUrl, overrideTestUrl) || other.overrideTestUrl == overrideTestUrl)&&(identical(other.dav, dav) || other.dav == dav)&&(identical(other.networkProps, networkProps) || other.networkProps == networkProps)&&(identical(other.vpnProps, vpnProps) || other.vpnProps == vpnProps)&&(identical(other.themeProps, themeProps) || other.themeProps == themeProps)&&(identical(other.proxiesStyle, proxiesStyle) || other.proxiesStyle == proxiesStyle)&&(identical(other.windowProps, windowProps) || other.windowProps == windowProps)&&(identical(other.patchClashConfig, patchClashConfig) || other.patchClashConfig == patchClashConfig)&&(identical(other.scriptProps, scriptProps) || other.scriptProps == scriptProps)&&(identical(other.nodeExcludeFilter, nodeExcludeFilter) || other.nodeExcludeFilter == nodeExcludeFilter)&&(identical(other.healthCheckTimeout, healthCheckTimeout) || other.healthCheckTimeout == healthCheckTimeout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,appSetting,const DeepCollectionEquality().hash(_profiles),const DeepCollectionEquality().hash(_hotKeyActions),aggregateMode,aggregateScriptTiming,aggregateMergeNodes,aggregateMergeGroups,aggregateMergeRules,aggregateMergeRuleProviders,aggregateMergeMemberScripts,aggregateApplyNodeOverrides,aggregateOverrideData,const DeepCollectionEquality().hash(_aggregates),currentAggregateId,currentProfileId,overrideDns,overrideNtp,overrideSniffer,overrideTunnel,overrideExperimental,overrideTestUrl,dav,networkProps,vpnProps,themeProps,proxiesStyle,windowProps,patchClashConfig,scriptProps,nodeExcludeFilter,healthCheckTimeout]);
}

@override
String toString() {
    return 'Config(appSetting: $appSetting, profiles: $profiles, hotKeyActions: $hotKeyActions, aggregateMode: $aggregateMode, aggregateScriptTiming: $aggregateScriptTiming, aggregateMergeNodes: $aggregateMergeNodes, aggregateMergeGroups: $aggregateMergeGroups, aggregateMergeRules: $aggregateMergeRules, aggregateMergeRuleProviders: $aggregateMergeRuleProviders, aggregateMergeMemberScripts: $aggregateMergeMemberScripts, aggregateApplyNodeOverrides: $aggregateApplyNodeOverrides, aggregateOverrideData: $aggregateOverrideData, aggregates: $aggregates, currentAggregateId: $currentAggregateId, currentProfileId: $currentProfileId, overrideDns: $overrideDns, overrideNtp: $overrideNtp, overrideSniffer: $overrideSniffer, overrideTunnel: $overrideTunnel, overrideExperimental: $overrideExperimental, overrideTestUrl: $overrideTestUrl, dav: $dav, networkProps: $networkProps, vpnProps: $vpnProps, themeProps: $themeProps, proxiesStyle: $proxiesStyle, windowProps: $windowProps, patchClashConfig: $patchClashConfig, scriptProps: $scriptProps, nodeExcludeFilter: $nodeExcludeFilter, healthCheckTimeout: $healthCheckTimeout)';
}


}

/// @nodoc
abstract mixin class _$ConfigCopyWith<$Res> implements $ConfigCopyWith<$Res> {
  factory _$ConfigCopyWith(_Config value, $Res Function(_Config) _then) = __$ConfigCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: AppSettingProps.safeFromJson) AppSettingProps appSetting, List<Profile> profiles, List<HotKeyAction> hotKeyActions, AggregateMode aggregateMode, AggregateScriptTiming aggregateScriptTiming, bool aggregateMergeNodes, bool aggregateMergeGroups, bool aggregateMergeRules, bool aggregateMergeRuleProviders, bool aggregateMergeMemberScripts, bool aggregateApplyNodeOverrides, OverrideData aggregateOverrideData, List<AggregateProfile> aggregates, String? currentAggregateId, String? currentProfileId, bool overrideDns, bool overrideNtp, bool overrideSniffer, bool overrideTunnel, bool overrideExperimental, bool overrideTestUrl, DAV? dav, NetworkProps networkProps,@JsonKey(fromJson: VpnProps.safeFromJson) VpnProps vpnProps,@JsonKey(fromJson: ThemeProps.safeFromJson) ThemeProps themeProps, ProxiesStyle proxiesStyle, WindowProps windowProps,@JsonKey(fromJson: ClashConfig.safeFormJson) ClashConfig patchClashConfig, ScriptProps scriptProps, String nodeExcludeFilter, int healthCheckTimeout
});


@override $AppSettingPropsCopyWith<$Res> get appSetting;@override $OverrideDataCopyWith<$Res> get aggregateOverrideData;@override $DAVCopyWith<$Res>? get dav;@override $NetworkPropsCopyWith<$Res> get networkProps;@override $VpnPropsCopyWith<$Res> get vpnProps;@override $ThemePropsCopyWith<$Res> get themeProps;@override $ProxiesStyleCopyWith<$Res> get proxiesStyle;@override $WindowPropsCopyWith<$Res> get windowProps;@override $ClashConfigCopyWith<$Res> get patchClashConfig;@override $ScriptPropsCopyWith<$Res> get scriptProps;

}
/// @nodoc
class __$ConfigCopyWithImpl<$Res>
    implements _$ConfigCopyWith<$Res> {
  __$ConfigCopyWithImpl(this._self, this._then);

  final _Config _self;
  final $Res Function(_Config) _then;

/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appSetting = null,Object? profiles = null,Object? hotKeyActions = null,Object? aggregateMode = null,Object? aggregateScriptTiming = null,Object? aggregateMergeNodes = null,Object? aggregateMergeGroups = null,Object? aggregateMergeRules = null,Object? aggregateMergeRuleProviders = null,Object? aggregateMergeMemberScripts = null,Object? aggregateApplyNodeOverrides = null,Object? aggregateOverrideData = null,Object? aggregates = null,Object? currentAggregateId = freezed,Object? currentProfileId = freezed,Object? overrideDns = null,Object? overrideNtp = null,Object? overrideSniffer = null,Object? overrideTunnel = null,Object? overrideExperimental = null,Object? overrideTestUrl = null,Object? dav = freezed,Object? networkProps = null,Object? vpnProps = null,Object? themeProps = null,Object? proxiesStyle = null,Object? windowProps = null,Object? patchClashConfig = null,Object? scriptProps = null,Object? nodeExcludeFilter = null,Object? healthCheckTimeout = null,}) {
  return _then(_Config(
appSetting: null == appSetting ? _self.appSetting : appSetting // ignore: cast_nullable_to_non_nullable
as AppSettingProps,profiles: null == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<Profile>,hotKeyActions: null == hotKeyActions ? _self._hotKeyActions : hotKeyActions // ignore: cast_nullable_to_non_nullable
as List<HotKeyAction>,aggregateMode: null == aggregateMode ? _self.aggregateMode : aggregateMode // ignore: cast_nullable_to_non_nullable
as AggregateMode,aggregateScriptTiming: null == aggregateScriptTiming ? _self.aggregateScriptTiming : aggregateScriptTiming // ignore: cast_nullable_to_non_nullable
as AggregateScriptTiming,aggregateMergeNodes: null == aggregateMergeNodes ? _self.aggregateMergeNodes : aggregateMergeNodes // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeGroups: null == aggregateMergeGroups ? _self.aggregateMergeGroups : aggregateMergeGroups // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeRules: null == aggregateMergeRules ? _self.aggregateMergeRules : aggregateMergeRules // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeRuleProviders: null == aggregateMergeRuleProviders ? _self.aggregateMergeRuleProviders : aggregateMergeRuleProviders // ignore: cast_nullable_to_non_nullable
as bool,aggregateMergeMemberScripts: null == aggregateMergeMemberScripts ? _self.aggregateMergeMemberScripts : aggregateMergeMemberScripts // ignore: cast_nullable_to_non_nullable
as bool,aggregateApplyNodeOverrides: null == aggregateApplyNodeOverrides ? _self.aggregateApplyNodeOverrides : aggregateApplyNodeOverrides // ignore: cast_nullable_to_non_nullable
as bool,aggregateOverrideData: null == aggregateOverrideData ? _self.aggregateOverrideData : aggregateOverrideData // ignore: cast_nullable_to_non_nullable
as OverrideData,aggregates: null == aggregates ? _self._aggregates : aggregates // ignore: cast_nullable_to_non_nullable
as List<AggregateProfile>,currentAggregateId: freezed == currentAggregateId ? _self.currentAggregateId : currentAggregateId // ignore: cast_nullable_to_non_nullable
as String?,currentProfileId: freezed == currentProfileId ? _self.currentProfileId : currentProfileId // ignore: cast_nullable_to_non_nullable
as String?,overrideDns: null == overrideDns ? _self.overrideDns : overrideDns // ignore: cast_nullable_to_non_nullable
as bool,overrideNtp: null == overrideNtp ? _self.overrideNtp : overrideNtp // ignore: cast_nullable_to_non_nullable
as bool,overrideSniffer: null == overrideSniffer ? _self.overrideSniffer : overrideSniffer // ignore: cast_nullable_to_non_nullable
as bool,overrideTunnel: null == overrideTunnel ? _self.overrideTunnel : overrideTunnel // ignore: cast_nullable_to_non_nullable
as bool,overrideExperimental: null == overrideExperimental ? _self.overrideExperimental : overrideExperimental // ignore: cast_nullable_to_non_nullable
as bool,overrideTestUrl: null == overrideTestUrl ? _self.overrideTestUrl : overrideTestUrl // ignore: cast_nullable_to_non_nullable
as bool,dav: freezed == dav ? _self.dav : dav // ignore: cast_nullable_to_non_nullable
as DAV?,networkProps: null == networkProps ? _self.networkProps : networkProps // ignore: cast_nullable_to_non_nullable
as NetworkProps,vpnProps: null == vpnProps ? _self.vpnProps : vpnProps // ignore: cast_nullable_to_non_nullable
as VpnProps,themeProps: null == themeProps ? _self.themeProps : themeProps // ignore: cast_nullable_to_non_nullable
as ThemeProps,proxiesStyle: null == proxiesStyle ? _self.proxiesStyle : proxiesStyle // ignore: cast_nullable_to_non_nullable
as ProxiesStyle,windowProps: null == windowProps ? _self.windowProps : windowProps // ignore: cast_nullable_to_non_nullable
as WindowProps,patchClashConfig: null == patchClashConfig ? _self.patchClashConfig : patchClashConfig // ignore: cast_nullable_to_non_nullable
as ClashConfig,scriptProps: null == scriptProps ? _self.scriptProps : scriptProps // ignore: cast_nullable_to_non_nullable
as ScriptProps,nodeExcludeFilter: null == nodeExcludeFilter ? _self.nodeExcludeFilter : nodeExcludeFilter // ignore: cast_nullable_to_non_nullable
as String,healthCheckTimeout: null == healthCheckTimeout ? _self.healthCheckTimeout : healthCheckTimeout // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppSettingPropsCopyWith<$Res> get appSetting {
  
  return $AppSettingPropsCopyWith<$Res>(_self.appSetting, (value) {
    return _then(_self.copyWith(appSetting: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverrideDataCopyWith<$Res> get aggregateOverrideData {
  
  return $OverrideDataCopyWith<$Res>(_self.aggregateOverrideData, (value) {
    return _then(_self.copyWith(aggregateOverrideData: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DAVCopyWith<$Res>? get dav {
    if (_self.dav == null) {
    return null;
  }

  return $DAVCopyWith<$Res>(_self.dav!, (value) {
    return _then(_self.copyWith(dav: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkPropsCopyWith<$Res> get networkProps {
  
  return $NetworkPropsCopyWith<$Res>(_self.networkProps, (value) {
    return _then(_self.copyWith(networkProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VpnPropsCopyWith<$Res> get vpnProps {
  
  return $VpnPropsCopyWith<$Res>(_self.vpnProps, (value) {
    return _then(_self.copyWith(vpnProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ThemePropsCopyWith<$Res> get themeProps {
  
  return $ThemePropsCopyWith<$Res>(_self.themeProps, (value) {
    return _then(_self.copyWith(themeProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProxiesStyleCopyWith<$Res> get proxiesStyle {
  
  return $ProxiesStyleCopyWith<$Res>(_self.proxiesStyle, (value) {
    return _then(_self.copyWith(proxiesStyle: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindowPropsCopyWith<$Res> get windowProps {
  
  return $WindowPropsCopyWith<$Res>(_self.windowProps, (value) {
    return _then(_self.copyWith(windowProps: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClashConfigCopyWith<$Res> get patchClashConfig {
  
  return $ClashConfigCopyWith<$Res>(_self.patchClashConfig, (value) {
    return _then(_self.copyWith(patchClashConfig: value));
  });
}/// Create a copy of Config
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScriptPropsCopyWith<$Res> get scriptProps {
  
  return $ScriptPropsCopyWith<$Res>(_self.scriptProps, (value) {
    return _then(_self.copyWith(scriptProps: value));
  });
}
}

// dart format on
