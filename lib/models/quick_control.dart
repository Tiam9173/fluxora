import 'package:flutter/foundation.dart';

enum QuickControlClick { application, menu, controlCenter }

/// Display preferences only. Never changes the connection configuration.
@immutable
class QuickControlPreferences {
  const QuickControlPreferences({
    this.showMode = true,
    this.showNode = true,
    this.showSystemProxy = true,
    this.showTun = true,
    this.showDiagnostics = true,
    this.showSpeed = true,
    this.confirmStop = false,
    this.tileLongPressQuickControl = true,
    this.primaryClick,
  });

  final bool showMode, showNode, showSystemProxy, showTun;
  final bool showDiagnostics, showSpeed, confirmStop;
  final bool tileLongPressQuickControl;
  // null preserves the older platform/VpnProps click behaviour.
  final QuickControlClick? primaryClick;

  static QuickControlPreferences fromJson(Object? value) {
    if (value is! Map) return const QuickControlPreferences();
    bool flag(String key, bool fallback) =>
        value[key] is bool ? value[key] as bool : fallback;
    return QuickControlPreferences(
      showMode: flag('showMode', true),
      showNode: flag('showNode', true),
      showSystemProxy: flag('showSystemProxy', true),
      showTun: flag('showTun', true),
      showDiagnostics: flag('showDiagnostics', true),
      showSpeed: flag('showSpeed', true),
      confirmStop: flag('confirmStop', false),
      tileLongPressQuickControl: flag('tileLongPressQuickControl', true),
      primaryClick: QuickControlClick.values
          .where((e) => e.name == value['primaryClick'])
          .firstOrNull,
    );
  }

  Map<String, Object?> toJson() => {
    'showMode': showMode,
    'showNode': showNode,
    'showSystemProxy': showSystemProxy,
    'showTun': showTun,
    'showDiagnostics': showDiagnostics,
    'showSpeed': showSpeed,
    'confirmStop': confirmStop,
    'tileLongPressQuickControl': tileLongPressQuickControl,
    'primaryClick': primaryClick?.name,
  };

  QuickControlPreferences withValue(String key, Object? value) =>
      fromJson({...toJson(), key: value});

  @override
  bool operator ==(Object other) =>
      other is QuickControlPreferences && mapEquals(toJson(), other.toJson());
  @override
  int get hashCode => Object.hashAll(toJson().values);
}
