import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:synchronized/synchronized.dart';

part 'generated/config.g.dart';

final scriptOptionsAvailableProvider = FutureProvider.autoDispose
    .family<bool, Script>((ref, script) async {
      return (await script.refreshCompatibility()).isCompatibleWithFluxora;
    });

@riverpod
class AppSetting extends _$AppSetting with AutoDisposeNotifierMixin {
  @override
  AppSettingProps build() {
    return globalState.config.appSetting;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(appSetting: value);
  }

  void updateState(AppSettingProps Function(AppSettingProps state) builder) {
    state = builder(state).copyWith(minimizeOnExit: true);
  }

  Future<void> updateQuickControl(QuickControlPreferences value) async {
    final keepAlive = ref.keepAlive();
    final previous = state.quickControl;
    final changesTile =
        system.isAndroid &&
        previous.tileLongPressQuickControl != value.tileLongPressQuickControl;
    var nativeSaved = false;
    try {
      if (changesTile) {
        // The native entry also runs when the Flutter engine is not alive.
        await Vpn().setTileLongPressQuickControl(
          value.tileLongPressQuickControl,
        );
        nativeSaved = true;
      }
      updateState((s) => s.copyWith(quickControl: value));
      if (changesTile && !await preferences.saveConfig(globalState.config)) {
        throw StateError('Unable to save quick control settings');
      }
    } catch (_) {
      if (nativeSaved) {
        // Keep the native cold-start choice and backed-up Flutter preference
        // consistent when either write fails. Preserve unrelated settings.
        updateState((s) => s.copyWith(quickControl: previous));
        try {
          await Vpn().setTileLongPressQuickControl(
            previous.tileLongPressQuickControl,
          );
          if (!await preferences.saveConfig(globalState.config)) {
            commonPrint.log(
              'Quick control settings rollback could not be saved.',
            );
          }
        } catch (rollbackError) {
          commonPrint.log(
            'Quick control settings rollback failed: $rollbackError',
          );
        }
      }
      rethrow;
    } finally {
      keepAlive.close();
    }
  }
}

@riverpod
class WindowSetting extends _$WindowSetting with AutoDisposeNotifierMixin {
  @override
  WindowProps build() {
    return globalState.config.windowProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(windowProps: value);
  }

  void updateState(WindowProps Function(WindowProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class VpnSetting extends _$VpnSetting with AutoDisposeNotifierMixin {
  @override
  VpnProps build() {
    return globalState.config.vpnProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(vpnProps: value);
  }

  void updateState(VpnProps Function(VpnProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class NetworkSetting extends _$NetworkSetting with AutoDisposeNotifierMixin {
  @override
  NetworkProps build() {
    return globalState.config.networkProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(networkProps: value);
  }

  void updateState(NetworkProps Function(NetworkProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class ThemeSetting extends _$ThemeSetting with AutoDisposeNotifierMixin {
  @override
  ThemeProps build() {
    return globalState.config.themeProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(themeProps: value);
  }

  void updateState(ThemeProps Function(ThemeProps state) builder) {
    state = builder(state);
  }

  Future<void> saveBackground(ThemeProps next) async {
    final keepAlive = ref.keepAlive();
    ThemeProps apply(ThemeProps value) => value.copyWith(
      backgroundImage: next.backgroundImage,
      backgroundBlur: next.backgroundBlur,
      backgroundShade: next.backgroundShade,
      backgroundCardOpacity: next.backgroundCardOpacity,
    );
    try {
      // Publish only persisted settings, so leaving this page during I/O is safe.
      final candidate = globalState.config.copyWith(themeProps: apply(state));
      if (!await preferences.saveConfig(candidate)) {
        throw StateError('Cannot save background settings');
      }
      state = apply(state);
    } catch (_) {
      // SharedPreferences can update its cache even when the write fails.
      try {
        if (!await preferences.saveConfig(globalState.config)) {
          commonPrint.log('Background settings rollback could not be saved.');
        }
      } catch (_) {
        commonPrint.log('Background settings rollback could not be saved.');
      }
      rethrow;
    } finally {
      keepAlive.close();
    }
  }
}

@riverpod
class Profiles extends _$Profiles with AutoDisposeNotifierMixin {
  @override
  List<Profile> build() {
    return globalState.config.profiles;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      profiles: value,
      aggregates: [
        for (final aggregate in globalState.config.aggregates)
          aggregate.copyWith(
            name:
                value.getProfile(aggregate.profileId)?.label ?? aggregate.name,
          ),
      ],
    );
  }

  String? _getLabel(String? label, String id) {
    final realLabel = label ?? id;
    final hasDup =
        state.indexWhere(
          (element) => element.label == realLabel && element.id != id,
        ) !=
        -1;
    if (hasDup) {
      return _getLabel(utils.getOverwriteLabel(realLabel), id);
    } else {
      return label;
    }
  }

  void setProfile(Profile profile) {
    final List<Profile> profilesTemp = List.from(state);
    final index = profilesTemp.indexWhere(
      (element) => element.id == profile.id,
    );
    final updateProfile = profile.copyWith(
      label: _getLabel(profile.label, profile.id),
    );
    if (index == -1) {
      profilesTemp.add(updateProfile);
    } else {
      profilesTemp[index] = updateProfile;
    }
    state = profilesTemp;
  }

  void updateProfile(
    String profileId,
    Profile Function(Profile profile) builder,
  ) {
    final List<Profile> profilesTemp = List.from(state);
    final index = profilesTemp.indexWhere((element) => element.id == profileId);
    if (index != -1) {
      profilesTemp[index] = builder(profilesTemp[index]);
    }
    state = profilesTemp;
  }

  void deleteProfileById(String id) {
    state = state.where((element) => element.id != id).toList();
  }
}

@riverpod
class CurrentProfileId extends _$CurrentProfileId
    with AutoDisposeNotifierMixin {
  @override
  String? build() {
    return globalState.config.currentProfileId;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      currentProfileId: value,
      currentAggregateId: globalState.config.aggregateForProfile(value)?.id,
    );
  }
}

@riverpod
class AppDAVSetting extends _$AppDAVSetting with AutoDisposeNotifierMixin {
  @override
  DAV? build() {
    return globalState.config.dav;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(dav: value);
  }

  void updateState(DAV? Function(DAV? state) builder) {
    state = builder(state);
  }
}

@riverpod
class OverrideDns extends _$OverrideDns with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideDns;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideDns: value);
  }
}

@riverpod
class OverrideTestUrl extends _$OverrideTestUrl with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideTestUrl;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideTestUrl: value);
  }
}

@riverpod
class OverrideNtp extends _$OverrideNtp with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideNtp;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideNtp: value);
  }
}

@riverpod
class OverrideSniffer extends _$OverrideSniffer with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideSniffer;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideSniffer: value);
  }
}

@riverpod
class OverrideTunnel extends _$OverrideTunnel with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideTunnel;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideTunnel: value);
  }
}

@riverpod
class OverrideExperimental extends _$OverrideExperimental
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideExperimental;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      overrideExperimental: value,
    );
  }
}

@riverpod
class HotKeyActions extends _$HotKeyActions with AutoDisposeNotifierMixin {
  @override
  List<HotKeyAction> build() {
    return globalState.config.hotKeyActions;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(hotKeyActions: value);
  }
}

@riverpod
class ProxiesStyleSetting extends _$ProxiesStyleSetting
    with AutoDisposeNotifierMixin {
  @override
  ProxiesStyle build() {
    return globalState.config.proxiesStyle;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(proxiesStyle: value);
  }

  void updateState(ProxiesStyle Function(ProxiesStyle state) builder) {
    state = builder(state);
  }
}

enum ScriptSyncResult { updated, unchanged, rejected, failed }

@riverpod
class ScriptState extends _$ScriptState with AutoDisposeNotifierMixin {
  final _syncing = <String, Future<ScriptSyncResult>>{};
  final _writes = Lock();

  @override
  ScriptProps build() {
    return globalState.config.scriptProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(scriptProps: value);
  }

  void setScript(Script script) {
    final list = List<Script>.from(state.scripts);
    final index = list.indexWhere((item) => item.id == script.id);
    if (index != -1) {
      list[index] = script;
    } else {
      list.add(script);
    }
    state = state.copyWith(scripts: list);
  }

  Future<void> setId(String id) async {
    state = state.copyWith(currentId: state.currentId != id ? id : null);
    final selected = state.currentScript;
    if (!await preferences.saveConfig(globalState.config)) {
      throw StateError('Failed to save script selection');
    }
    if (selected == null || selected.compatible) return;
    final checked = await selected.refreshCompatibility();
    if (ref.mounted &&
        !identical(checked, selected) &&
        state.scripts.contains(selected)) {
      setScript(checked);
    }
  }

  Future<void> del(String label) => _writes.synchronized(() async {
    final removed = state.scripts
        .where((item) => item.label == label)
        .firstOrNull;
    if (removed == null) return;
    try {
      await removed.deleteContent();
    } catch (e) {
      commonPrint.log('Failed to delete script file: ${e.runtimeType}');
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      scripts: state.scripts.where((s) => s.id != removed.id).toList(),
      currentId: state.currentId == removed.id ? null : state.currentId,
    );
  });

  Future<Script> saveEdited(
    Script draft,
    String content, {
    required bool create,
  }) => _writes.synchronized(() async {
    final current = state.scripts.where((s) => s.id == draft.id).firstOrNull;
    if ((current == null) != create ||
        state.scripts.any((s) => s.id != draft.id && s.label == draft.label)) {
      throw StateError(appLocalizations.syncFailed);
    }
    final previous = await current?.readContent();
    final saved = await draft.writeContent(content);
    if (previous != null && previous != content) {
      JavaScriptRuntimeManager.invalidateCachedOptions(previous);
    }
    if (ref.mounted) setScript(saved);
    return saved;
  });

  bool isExits(String label) {
    return state.scripts.indexWhere((item) => item.label == label) != -1;
  }

  String getAvailableLabel(String baseLabel) {
    if (!isExits(baseLabel)) {
      return baseLabel;
    }
    var i = 1;
    while (isExits('$baseLabel$i')) {
      i++;
    }
    return '$baseLabel$i';
  }

  Future<ScriptSyncResult> syncScript(
    String id, {
    Future<List<int>> Function(String url)? download,
  }) => _syncing.putIfAbsent(
    id,
    () => _syncScript(id, download).whenComplete(() {
      _syncing.remove(id);
    }),
  );

  Future<ScriptSyncResult> _syncScript(
    String id,
    Future<List<int>> Function(String url)? download,
  ) async {
    final keepAlive = ref.keepAlive();
    try {
      final script = state.scripts.firstWhere((item) => item.id == id);
      final url = script.url;
      if (url == null || url.isEmpty) return ScriptSyncResult.failed;
      final bytes = download != null
          ? await download(url)
          : (await request.getFileResponseForUrl(url)).data as List<int>;
      final String source;
      try {
        source = utf8.decode(bytes);
      } on FormatException {
        return ScriptSyncResult.rejected;
      }
      if (!JavaScriptRuntimeManager.looksLikeScript(source)) {
        return ScriptSyncResult.rejected;
      }
      // Keep the download outside the short edit/delete critical section.
      return await _writes.synchronized(() async {
        if (!ref.mounted || !state.scripts.contains(script)) {
          return ScriptSyncResult.failed;
        }
        final oldContent = await script.readContent();
        if (oldContent == source) return ScriptSyncResult.unchanged;
        final saved = await script.writeContent(source);
        JavaScriptRuntimeManager.invalidateCachedOptions(oldContent);
        if (!ref.mounted) return ScriptSyncResult.failed;
        final latest = state.scripts.where((s) => s.id == id).firstOrNull;
        if (latest == null) return ScriptSyncResult.failed;
        setScript(saved.copyWith(customOptions: latest.customOptions));
        return ScriptSyncResult.updated;
      });
    } catch (_) {
      // Transport errors may contain the complete script URL and credentials.
      return ScriptSyncResult.failed;
    } finally {
      keepAlive.close();
    }
  }
}

@riverpod
class PatchClashConfig extends _$PatchClashConfig
    with AutoDisposeNotifierMixin {
  @override
  ClashConfig build() {
    return globalState.config.patchClashConfig;
  }

  void updateState(ClashConfig? Function(ClashConfig state) builder) {
    final newState = builder(state);
    if (newState == null) {
      return;
    }
    state = newState.dns != state.dns && newState.dns.configurationVersion == 0
        ? newState.copyWith(
            dns: Dns.fromJson(
              newState.dns.toCoreJson(),
            ).copyWith(configurationVersion: 1),
          )
        : newState;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(patchClashConfig: value);
  }
}

@riverpod
class NodeExcludeFilter extends _$NodeExcludeFilter
    with AutoDisposeNotifierMixin {
  @override
  String build() {
    return globalState.config.nodeExcludeFilter;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(nodeExcludeFilter: value);
  }

  void updateState(String Function(String state) builder) {
    state = builder(state);
  }
}

@riverpod
class HealthCheckTimeout extends _$HealthCheckTimeout
    with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.config.healthCheckTimeout;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(healthCheckTimeout: value);
  }

  void updateState(int Function(int state) builder) {
    state = builder(state);
  }
}
