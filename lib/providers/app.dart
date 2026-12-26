import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/app.g.dart';

@riverpod
class RealTunEnable extends _$RealTunEnable with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.realTunEnable;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(realTunEnable: value);
  }
}

Log _safeLog(Log log) {
  final safe = redactLogText(log.payload);
  return safe == log.payload ? log : log.copyWith(payload: safe);
}

Uint8List encodeLogExport(List<Log> logs) =>
    utf8.encode(logs.map(_safeLog).join('\n'));

@Riverpod(keepAlive: true)
class Logs extends _$Logs with AutoDisposeNotifierMixin {
  final _pending = FixedList<Log>(maxLength);
  bool _flushScheduled = false;
  int _clearGeneration = 0;

  /// Identifies the log history generation before an asynchronous snapshot
  /// load. A clear invalidates snapshots that were already in flight.
  int get clearGeneration => _clearGeneration;

  @override
  FixedList<Log> build() {
    final logs = globalState.appState.logs;
    if (logs.length == 0) return logs;
    return FixedList(logs.maxLength, list: logs.list.map(_safeLog).toList());
  }

  void addLog(Log value) {
    // The write is deferred out of the current synchronous phase on purpose:
    // logging is driven from process-wide code (`commonPrint` →
    // `appController.addLog`) and can fire while a widget or provider is
    // building, where mutating a provider is not allowed.
    //
    // The container may be disposed before the queued write runs.
    _pending.add(_safeLog(value));
    if (_flushScheduled) return;
    _flushScheduled = true;
    Future.microtask(() {
      _flushScheduled = false;
      if (!ref.mounted) return;
      if (_pending.length == 0) return;
      final batch = _pending.list;
      _pending.clear();
      state = FixedList(state.maxLength, list: [...state.list, ...batch]);
    });
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(logs: value);
  }

  void clearLogs() {
    _clearGeneration++;
    _pending.clear();
    state = FixedList(maxLength);
  }

  /// Seeds the core history while retaining messages produced by the app.
  ///
  /// [clearGeneration] lets an asynchronous history reader reject a snapshot
  /// if the user cleared the log view while the read was in flight.
  void setLogs(List<Log> logs, {int? clearGeneration}) {
    final generation = clearGeneration ?? _clearGeneration;
    Future.microtask(() {
      if (!ref.mounted || generation != _clearGeneration) return;
      final merged = {
        ...logs.map(_safeLog),
        ...state.list.where((log) => log.category == 'APP'),
      }.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      state = FixedList(maxLength, list: merged);
    });
  }
}

// Search and filter providers for logs
final logsSearchProvider = StateProvider<String>((ref) => '');
final logsKeywordsProvider = StateProvider<List<String>>((ref) => []);
final logsCategoryFilterProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);
final logsModulesProvider = Provider.autoDispose<List<String>>((ref) {
  final modules =
      ref
          .watch(logsProvider.select((state) => state.list))
          .map((log) => log.category)
          .toSet()
        ..removeAll({'APP', 'CORE'});
  return modules.toList()..sort();
});

final filteredLogsProvider = Provider<List<Log>>((ref) {
  final logs = ref.watch(logsProvider.select((s) => s.list));
  final query = ref.watch(logsSearchProvider).toLowerCase();
  final keywords = ref
      .watch(logsKeywordsProvider)
      .map((word) => word.toLowerCase())
      .toList(growable: false);
  final category = ref.watch(logsCategoryFilterProvider);

  if (query.isEmpty && keywords.isEmpty && category == null) return logs;
  return logs.where((item) {
    if (category == 'CORE') {
      if (item.category == 'APP') return false;
    } else if (category != null && item.category != category) {
      return false;
    }
    if (query.isNotEmpty) {
      final matchesQuery =
          item.payload.toLowerCase().contains(query) ||
          item.logLevel.name.toLowerCase().contains(query) ||
          item.dateTime.toLowerCase().contains(query);
      if (!matchesQuery) return false;
    }
    if (keywords.isNotEmpty) {
      final itemStr = '${item.payload} ${item.logLevel.name} ${item.dateTime}'
          .toLowerCase();
      final matchesKeywords = keywords.every(
        (keyword) => itemStr.contains(keyword),
      );
      if (!matchesKeywords) return false;
    }
    return true;
  }).toList();
});

@Riverpod(keepAlive: true)
class Requests extends _$Requests with AutoDisposeNotifierMixin {
  final _pending = FixedList<TrackerInfo>(maxLength);
  bool _flushScheduled = false;

  @override
  FixedList<TrackerInfo> build() {
    return globalState.appState.requests;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(requests: value);
  }

  @override
  set value(FixedList<TrackerInfo> value) {
    // Profile switches replace the history through the shared notifier API.
    _pending.clear();
    super.value = value;
  }

  void addRequest(TrackerInfo value) {
    // Record close events even while the connection page is hidden.
    // Flush each synchronous burst once, keeping only the bounded history.
    _pending.add(value);
    if (_flushScheduled) return;
    _flushScheduled = true;
    Future.microtask(() {
      _flushScheduled = false;
      if (!ref.mounted) return;
      if (_pending.length == 0) return;
      final batch = _pending.list;
      _pending.clear();
      state = FixedList(state.maxLength, list: [...state.list, ...batch]);
    });
  }

  void clearRequests() {
    value = FixedList(maxLength);
  }
}

// Search and filter providers for requests
final requestsSearchProvider = StateProvider<String>((ref) => '');
final requestsKeywordsProvider = StateProvider<List<String>>((ref) => []);

final filteredRequestsProvider = Provider<List<TrackerInfo>>((ref) {
  final requests = ref.watch(requestsProvider.select((s) => s.list));
  final query = ref.watch(requestsSearchProvider).toLowerCase().trim();
  final keywords = ref.watch(requestsKeywordsProvider);

  return requests
      .where((item) => _trackerMatches(item, query, keywords))
      .toList();
});

bool _trackerMatches(TrackerInfo item, String query, List<String> keywords) {
  if (query.isNotEmpty) {
    final networkText = item.metadata.network.toLowerCase();
    final hostText = item.metadata.host.toLowerCase();
    final destinationIPText = item.metadata.destinationIP.toLowerCase();
    final processText = item.metadata.process.toLowerCase();
    final chainsText = item.chains.join('').toLowerCase();
    final matchesQuery =
        networkText.contains(query) ||
        hostText.contains(query) ||
        destinationIPText.contains(query) ||
        processText.contains(query) ||
        item.rule.toLowerCase().contains(query) ||
        item.rulePayload.toLowerCase().contains(query) ||
        chainsText.contains(query);
    if (!matchesQuery) return false;
  }
  if (keywords.isNotEmpty) {
    final chains = item.chains;
    final process = item.metadata.process;
    final matchesKeywords = {
      ...chains,
      process,
      item.rule,
      item.rulePayload,
    }.containsAll(keywords);
    if (!matchesKeywords) return false;
  }
  return true;
}

@Riverpod(keepAlive: true)
class Providers extends _$Providers with AutoDisposeNotifierMixin {
  @override
  List<ExternalProvider> build() {
    return globalState.appState.providers;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(providers: value);
  }

  void setProvider(ExternalProvider? provider) {
    if (provider == null) return;
    final index = state.indexWhere((item) => item.name == provider.name);
    if (index == -1) return;
    state = List.from(state)..[index] = provider;
  }
}

@riverpod
class Packages extends _$Packages with AutoDisposeNotifierMixin {
  @override
  List<Package> build() {
    return globalState.appState.packages;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(packages: value);
  }
}

@riverpod
class SystemBrightness extends _$SystemBrightness
    with AutoDisposeNotifierMixin {
  @override
  Brightness build() {
    return globalState.appState.brightness;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(brightness: value);
  }

  void setState(Brightness value) {
    state = value;
  }
}

@Riverpod(keepAlive: true)
class Traffics extends _$Traffics with AutoDisposeNotifierMixin {
  @override
  FixedList<Traffic> build() {
    return globalState.appState.traffics;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(traffics: value);
  }

  void addTraffic(Traffic value) {
    state = state.copyWith()..add(value);
  }

  void clear() {
    state = state.copyWith()..clear();
  }
}

@Riverpod(keepAlive: true)
class TotalTraffic extends _$TotalTraffic with AutoDisposeNotifierMixin {
  @override
  Traffic build() {
    return globalState.appState.totalTraffic;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(totalTraffic: value);
  }
}

@riverpod
class LocalIp extends _$LocalIp with AutoDisposeNotifierMixin {
  @override
  String? build() {
    return globalState.appState.localIp;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(localIp: value);
  }

  @override
  set state(String? value) {
    super.state = value;
    globalState.appState = globalState.appState.copyWith(localIp: state);
  }
}

/// item 6 — the LAN detail behind the "intranet IP" card.
///
/// `null` means "not looked up yet" (the card has never been opened, or the
/// lookup is in flight); an empty `NetworkInfo` means "looked up, found
/// nothing". The UI distinguishes the two: the first shows "…", the second "-".
@riverpod
class LocalNetwork extends _$LocalNetwork with AutoDisposeNotifierMixin {
  @override
  NetworkInfo? build() {
    return globalState.appState.localNetwork;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(localNetwork: value);
  }

  @override
  set state(NetworkInfo? value) {
    super.state = value;
    globalState.appState = globalState.appState.copyWith(localNetwork: state);
  }
}

@riverpod
class RunTime extends _$RunTime with AutoDisposeNotifierMixin {
  @override
  int? build() {
    return globalState.appState.runTime;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(runTime: value);
  }

  bool get isStart {
    return state != null;
  }
}

@riverpod
class ViewSize extends _$ViewSize with AutoDisposeNotifierMixin {
  @override
  Size build() {
    return globalState.appState.viewSize;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(viewSize: value);
  }

  ViewMode get viewMode => utils.getViewMode(state.width);

  bool get isMobileView => viewMode == ViewMode.mobile;
}

@riverpod
double viewWidth(Ref ref) {
  return ref.watch(viewSizeProvider).width;
}

@riverpod
ViewMode viewMode(Ref ref) {
  if (globalState.isAndroidTV) {
    return ViewMode.mobile;
  }
  return utils.getViewMode(ref.watch(viewWidthProvider));
}

@riverpod
bool isMobileView(Ref ref) {
  if (globalState.isAndroidTV) {
    return true;
  }
  return ref.watch(viewModeProvider) == ViewMode.mobile;
}

@riverpod
class Init extends _$Init with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.isInit;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(isInit: value);
  }
}

@riverpod
class CurrentPageLabel extends _$CurrentPageLabel
    with AutoDisposeNotifierMixin {
  @override
  PageLabel build() {
    return globalState.appState.pageLabel;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(pageLabel: value);
  }
}

@riverpod
class SortNum extends _$SortNum with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.sortNum;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(sortNum: value);
  }

  int add() => state++;
}

/// RC.7 — direction of the proxies page's delay sort.
///
/// Deliberately a **standalone, RAM-only** provider instead of a new field on
/// the Freezed `ProxiesStyleSetting` / `ProxiesTabState` models: adding a field
/// there would require regenerating the `.freezed.dart` sources, and the
/// direction is a view preference that does not need to survive a restart.
///
/// `false` = ascending (the existing behaviour), `true` = descending. Unknown /
/// failed delays sink to the end in **both** directions — see
/// `AppController._sortOfDelay`.
final delaySortDescendingProvider = NotifierProvider<DelaySortDescending, bool>(
  DelaySortDescending.new,
);

class DelaySortDescending extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void set(bool value) => state = value;
}

@riverpod
class CheckIpNum extends _$CheckIpNum with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.checkIpNum;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(checkIpNum: value);
  }

  int add() => state++;
}

@riverpod
class BackBlock extends _$BackBlock with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.backBlock;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(backBlock: value);
  }
}

@riverpod
class Loading extends _$Loading with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.loading;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(loading: value);
  }
}

@riverpod
class Version extends _$Version with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.version;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(version: value);
  }
}

@riverpod
class Groups extends _$Groups with AutoDisposeNotifierMixin {
  @override
  List<Group> build() {
    return globalState.appState.groups;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(groups: value);
  }
}

@riverpod
class DelayDataSource extends _$DelayDataSource with AutoDisposeNotifierMixin {
  @override
  DelayMap build() {
    // `appState` 是 late 字段，测试和早期启动阶段还没赋值。延迟数据是可选的
    // 辅助信息，读不到就当"还没有测过"，不能让整条排序链路因此报错。
    // LateError 是 Error 不是 Exception，必须用裸 catch。
    try {
      return globalState.appState.delayMap;
    } catch (_) {
      return const {};
    }
  }

  @override
  onUpdate(value) {
    try {
      globalState.appState = globalState.appState.copyWith(delayMap: value);
    } catch (_) {
      // 同上：还没初始化时无处可写，丢掉这次更新即可。
    }
  }

  void setDelay(Delay delay, {bool keepPreviousSuccess = false}) {
    final results = state[delay.url];
    final previous = results?[delay.name];
    if (previous == delay.value ||
        (keepPreviousSuccess &&
            (previous ?? 0) > 0 &&
            (delay.value ?? 0) <= 0)) {
      return;
    }
    setDelays([delay]);
  }

  /// Applies a group of manual probe updates with one copy per test URL and
  /// one provider notification. Single updates still use [setDelay].
  void setDelays(Iterable<Delay> delays) {
    final changed = <String, Map<String, int?>>{};
    for (final delay in delays) {
      final current = changed[delay.url] ?? state[delay.url];
      if (current?[delay.name] == delay.value) continue;
      changed.putIfAbsent(
        delay.url,
        () => Map<String, int?>.of(state[delay.url] ?? const {}),
      )[delay.name] = delay.value;
    }
    if (changed.isEmpty) return;
    state = {...state, ...changed};
  }
}

/// Provider to track if VPN was stopped by Smart Auto Stop feature.
/// This is used to show different notification content when smart-stopped.
@Riverpod(keepAlive: true)
class IsSmartStopped extends _$IsSmartStopped {
  @override
  bool build() {
    return false;
  }

  void set(bool value) {
    state = value;
  }
}

// Connections providers
final connectionsProvider = StateProvider<List<TrackerInfo>>((ref) => []);
final connectionsSearchProvider = StateProvider<String>(
  (ref) => '',
  dependencies: const [],
);
final connectionsKeywordsProvider = StateProvider<List<String>>(
  (ref) => [],
  dependencies: const [],
);
final connectionsSortProvider = StateProvider<ConnectionsSortType>(
  (ref) => ConnectionsSortType.creationTime,
);

final filteredConnectionsProvider = Provider<List<TrackerInfo>>((ref) {
  final connections = ref.watch(connectionsProvider);
  final query = ref.watch(connectionsSearchProvider).toLowerCase().trim();
  final keywords = ref.watch(connectionsKeywordsProvider);

  final filtered = connections
      .where((item) => _trackerMatches(item, query, keywords))
      .toList();

  final sortType = ref.watch(connectionsSortProvider);
  switch (sortType) {
    case ConnectionsSortType.realTimeSpeed:
      filtered.sort((a, b) {
        final aSpeed = (a.uploadSpeed ?? 0) + (a.downloadSpeed ?? 0);
        final bSpeed = (b.uploadSpeed ?? 0) + (b.downloadSpeed ?? 0);
        return bSpeed.compareTo(aSpeed);
      });
      break;
    case ConnectionsSortType.totalTraffic:
      filtered.sort((a, b) {
        final aTraffic = a.upload + a.download;
        final bTraffic = b.upload + b.download;
        return bTraffic.compareTo(aTraffic);
      });
      break;
    case ConnectionsSortType.creationTime:
      filtered.sort((a, b) => b.start.compareTo(a.start));
      break;
    case ConnectionsSortType.defaultSort:
      break;
  }
  return filtered;
}, dependencies: [connectionsSearchProvider, connectionsKeywordsProvider]);

final filteredConnectionHistoryProvider =
    Provider.autoDispose<List<TrackerInfo>>((ref) {
      final history = ref.watch(requestsProvider.select((state) => state.list));
      final query = ref.watch(connectionsSearchProvider).toLowerCase().trim();
      final keywords = ref.watch(connectionsKeywordsProvider);
      return history.reversed
          .where((item) => _trackerMatches(item, query, keywords))
          .toList();
    }, dependencies: [connectionsSearchProvider, connectionsKeywordsProvider]);
