import 'dart:async';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:fluxora/services/network_environment.dart';

import 'package:flutter/foundation.dart';

class DelayTestCoordinator extends ChangeNotifier {
  String? _testingGroupName;
  int _epoch = 0;

  String? get testingGroupName => _testingGroupName;

  bool get isTesting => _testingGroupName != null;

  bool isTestingGroup(String groupName) => _testingGroupName == groupName;

  void cancel() {
    _epoch++;
    if (!isTesting) return;
    _testingGroupName = null;
    notifyListeners();
  }

  Future<bool> run(String groupName, Future<void> Function() action) async {
    if (isTesting) {
      return false;
    }

    final epoch = _epoch;
    _testingGroupName = groupName;
    notifyListeners();
    try {
      await action();
      return epoch == _epoch;
    } finally {
      if (epoch == _epoch) {
        _testingGroupName = null;
        notifyListeners();
      }
    }
  }
}

final delayTestCoordinator = DelayTestCoordinator();

@immutable
class DelayTestTarget {
  final String name;
  final String url;
  final String? groupName;
  final String? profileId;
  final int? configGeneration;
  final int? groupGeneration;

  const DelayTestTarget({
    required this.name,
    required this.url,
    this.groupName,
    this.profileId,
    this.configGeneration,
    this.groupGeneration,
  });

  @override
  bool operator ==(Object other) {
    return other is DelayTestTarget &&
        other.name == name &&
        other.url == url &&
        other.groupName == groupName &&
        other.profileId == profileId &&
        other.configGeneration == configGeneration &&
        other.groupGeneration == groupGeneration;
  }

  @override
  int get hashCode => Object.hash(
    name,
    url,
    groupName,
    profileId,
    configGeneration,
    groupGeneration,
  );
}

class DelayTestRequestPool {
  final Map<DelayTestTarget, Future<Delay>> _pendingRequests = {};

  int get pendingCount => _pendingRequests.length;

  void clear() => _pendingRequests.clear();

  Future<Delay> run(DelayTestTarget target, Future<Delay> Function() action) {
    final pendingRequest = _pendingRequests[target];
    if (pendingRequest != null) {
      return pendingRequest;
    }

    final request = action();
    _pendingRequests[target] = request;
    return request.whenComplete(() {
      if (identical(_pendingRequests[target], request)) {
        _pendingRequests.remove(target);
      }
    });
  }
}

final _delayTestRequestPool = DelayTestRequestPool();

void cancelDelayTests() {
  delayTestCoordinator.cancel();
  _delayTestRequestPool.clear();
  delayHistory.reset();
}

double get listHeaderHeight {
  final measure = globalState.measure;
  return 20 + measure.titleMediumHeight + 4 + measure.bodyMediumHeight;
}

double getItemHeight(ProxyCardType proxyCardType) {
  final measure = globalState.measure;
  final baseHeight =
      16 + measure.bodyMediumHeight * 2 + measure.bodySmallHeight + 8 + 4;
  return switch (proxyCardType) {
    ProxyCardType.expand =>
      baseHeight - measure.bodySmallHeight + measure.labelSmallHeight * 2 + 4,
    ProxyCardType.shrink => baseHeight,
    ProxyCardType.min => baseHeight - measure.bodyMediumHeight,
  };
}

Future<void> proxyDelayTest(
  Proxy proxy, {
  String? testUrl,
  String? groupName,
  bool startup = false,
}) async {
  if (!isDelayTestableProxy(proxy)) return;
  try {
    final appController = globalState.appController;
    if (!appController.canTestProxyDelay) return;
    final state = appController.getProxyCardState(proxy.name);
    final url = appController.getRealTestUrl(
      state.testUrl.getSafeValue(testUrl ?? ''),
    );
    if (proxy.name.isEmpty) {
      return;
    }
    await _testProxyDelay(
      DelayTestTarget(
        name: proxy.name,
        url: url,
        groupName: groupName,
        profileId: appController.ref.read(currentProfileIdProvider),
        configGeneration: appController.delayConfigGeneration,
        groupGeneration: GroupTypeExtension.getGroupType(proxy.type) != null
            ? appController.groupDelayGeneration
            : null,
      ),
      startup: startup,
    );
    appController.addSortNum();
  } catch (e) {
    commonPrint.log('proxyDelayTest failed for ${proxy.name}: $e');
  }
}

Future<void> _testProxyDelay(
  DelayTestTarget target, {
  bool startup = false,
}) async {
  final appController = globalState.appController;
  bool isCurrent() =>
      appController.canTestProxyDelay &&
      appController.ref.read(currentProfileIdProvider) == target.profileId &&
      (target.configGeneration == null ||
          target.configGeneration == appController.delayConfigGeneration) &&
      (target.groupGeneration == null ||
          target.groupGeneration == appController.groupDelayGeneration);
  if (!isCurrent()) return;
  if (!startup) {
    appController.setDelay(Delay(url: target.url, name: target.name, value: 0));
  }
  final providers = appController.ref.read(providersProvider);
  final environment = networkEnvironment.ticket;
  final delay = await measureProxyDelay(
    target,
    onResult: (result) {
      if (!isCurrent() ||
          target.groupGeneration != null ||
          !identical(providers, appController.ref.read(providersProvider))) {
        return;
      }
      final historyKey = DelaySources(providers).key(
        profileId: target.profileId,
        generation: appController.delayConfigGeneration,
        name: target.name,
        url: target.url,
        group: target.groupName,
      );
      final observedAt = DateTime.now();
      final network = networkEnvironment.contextFor(environment);
      delayHistory.record(
        historyKey,
        result,
        now: observedAt,
        network: network,
      );
      unawaited(
        nodeQualityHistory.record(
          historyKey,
          result,
          now: observedAt,
          network: network,
          environment: environment,
        ),
      );
    },
  );
  if (isCurrent()) {
    appController.setDelay(delay, startup: startup);
  }
}

/// Share the Core request without claiming a manual test or reordering a list.
Future<Delay> measureProxyDelay(
  DelayTestTarget target, {
  void Function(Delay)? onResult,
}) => _delayTestRequestPool.run(target, () async {
  try {
    final Delay delay;
    if (target.groupName == null) {
      delay = await clashCore.getDelay(target.url, target.name);
    } else {
      final results = await clashCore.getDelays([
        (name: target.name, url: target.url, groupName: target.groupName),
      ], concurrency: 1);
      if (results.isEmpty) {
        return Delay(url: target.url, name: target.name, value: -1);
      }
      delay = results.first;
    }
    // Count the native request only once, even for overlapping taps.
    onResult?.call(delay);
    return delay.copyWith(url: target.url, name: target.name);
  } catch (e) {
    return Delay(url: target.url, name: target.name, value: -1);
  }
});

// Policy groups are testable paths, but are not ordinary chain-hop nodes.
bool isDelayTestableProxy(Proxy proxy) =>
    GroupTypeExtension.getGroupType(proxy.type) != null ||
    ChainProxyConfig.isSelectableProxy(name: proxy.name, type: proxy.type);

Future<void> delayTest(
  List<Proxy> proxies, {
  String? testUrl,
  String? groupName,
  Future<void> Function()? onDelayUpdated,
  bool useExactTargets = false,
  bool visibleOnly = false,
}) async {
  Future<void> runTest() async {
    final appController = globalState.appController;
    if (!appController.canTestProxyDelay) return;
    final profileId = appController.ref.read(currentProfileIdProvider);
    final configGeneration = appController.delayConfigGeneration;
    final groups = appController.getCurrentGroups();
    final sourceGroup = groups.getGroup(groupName ?? '');
    final groupGeneration = appController.groupDelayGeneration;
    final targets = <DelayTestTarget>{};
    final policies = <String>{};
    final testProxies = visibleOnly ? proxies : sourceGroup?.all ?? proxies;
    final defaultUrl = sourceGroup?.testUrl ?? testUrl ?? '';
    final resolvedUrl = appController.getRealTestUrl(defaultUrl);
    for (final proxy in testProxies) {
      if (proxy.name.isEmpty ||
          (!useExactTargets && !isDelayTestableProxy(proxy))) {
        continue;
      }
      var url = resolvedUrl;
      // Only policy groups can inherit a nested test URL. Avoid creating
      // per-node Riverpod subscriptions for every leaf in a large list.
      if (GroupTypeExtension.getGroupType(proxy.type) != null) {
        policies.add(proxy.name);
        if (!useExactTargets) {
          url = appController.getRealTestUrl(
            appController
                .getProxyCardState(proxy.name)
                .testUrl
                .getSafeValue(defaultUrl),
          );
        }
      }
      targets.add(DelayTestTarget(name: proxy.name, url: url));
    }
    if (targets.isEmpty) return;

    bool isCurrent() =>
        appController.canTestProxyDelay &&
        appController.delayConfigGeneration == configGeneration &&
        appController.ref.read(currentProfileIdProvider) == profileId;
    bool isCurrentTarget(DelayTestTarget target) =>
        !policies.contains(target.name) ||
        groupGeneration == appController.groupDelayGeneration;

    // Only reserve a slot when the batch would fill the native pool.
    final concurrency = globalState.config.proxiesStyle.concurrencyLimit.clamp(
      1,
      maxConcurrentDelayTests - 1,
    );
    final batchId = utils.id;
    final providers = appController.ref.read(providersProvider);
    final sources = DelaySources(providers);
    final visibleNames = proxies.map((proxy) => proxy.name).toSet();
    final ordered = targets.toList(growable: false);
    Future<void> callbacks = Future.value();
    void publish(List<Delay> updates) {
      if (updates.isEmpty || !isCurrent()) return;
      appController.setDelayBatch(batchId, updates);
      if (onDelayUpdated != null) {
        callbacks = callbacks
            .then((_) async {
              if (isCurrent()) await onDelayUpdated();
            })
            .catchError((Object error) {
              commonPrint.log(
                'Batch delay update failed: ${error.runtimeType}',
              );
            });
      }
    }

    appController.beginDelayBatch(batchId, targets);
    try {
      appController.setDelayBatch(batchId, [
        for (final target in ordered)
          if (visibleNames.contains(target.name))
            Delay(url: target.url, name: target.name, value: 0),
      ]);

      // Bound both the request and response on desktop's framed transport.
      var start = 0;
      while (start < ordered.length && isCurrent()) {
        var end = start;
        var budget = 256 * 1024;
        while (end < ordered.length && end - start < 1024) {
          final target = ordered[end];
          budget -=
              target.name.length + target.url.length + (groupName?.length ?? 0);
          if (budget < 0 && end > start) break;
          end++;
        }
        final chunk = ordered.sublist(start, end);
        final requestId = '$batchId:$start';
        final reported = <int>{};
        final listener = _BatchDelayProgressListener(requestId, (entries) {
          if (!isCurrent()) return;
          final updates = <Delay>[];
          for (final (index, value) in entries) {
            if (index < 0 || index >= chunk.length || !reported.add(index)) {
              continue;
            }
            final target = chunk[index];
            if (isCurrentTarget(target)) {
              updates.add(
                Delay(name: target.name, url: target.url, value: value),
              );
            }
          }
          publish(updates);
        });
        clashMessage.addListener(listener);
        List<Delay> results;
        final environment = networkEnvironment.ticket;
        try {
          results = await clashCore.getDelays(
            [
              for (final target in chunk)
                (name: target.name, url: target.url, groupName: groupName),
            ],
            concurrency: concurrency,
            batchId: requestId,
          );
        } catch (error) {
          commonPrint.log('Batch delay test failed: ${error.runtimeType}');
          results = const [];
        } finally {
          clashMessage.removeListener(listener);
        }
        if (!isCurrent()) return;
        final observedAt = DateTime.now();
        final network = networkEnvironment.contextFor(environment);
        // Progress frames lack the timeout flag. The final response includes
        // them again with their full result and is the only history source.
        if (identical(providers, appController.ref.read(providersProvider))) {
          final qualityResults = <({DelayHistoryKey? key, Delay result})>[];
          for (final result in results) {
            if (policies.contains(result.name) ||
                !appController.ownsDelayResult(batchId, result)) {
              continue;
            }
            final historyKey = sources.key(
              profileId: profileId,
              generation: configGeneration,
              name: result.name,
              url: result.url,
              group: groupName,
            );
            delayHistory.record(
              historyKey,
              result,
              now: observedAt,
              network: network,
            );
            qualityResults.add((key: historyKey, result: result));
          }
          if (qualityResults.isNotEmpty) {
            unawaited(
              nodeQualityHistory.recordBatch(
                qualityResults,
                now: observedAt,
                network: network,
                environment: environment,
              ),
            );
          }
        }
        publish([
          for (final (index, target) in chunk.indexed)
            if (isCurrentTarget(target) && !reported.contains(index))
              index < results.length
                  ? results[index]
                  : Delay(url: target.url, name: target.name, value: -1),
        ]);
        start = end;
      }
    } finally {
      appController.endDelayBatch(targets);
    }
    await callbacks;
    if (!isCurrent()) return;
    appController.addSortNum();
    if (!useExactTargets && !visibleOnly) {
      await appController.selectFastestForGroup(groupName ?? '');
    }
  }

  if (groupName == null || groupName.isEmpty) {
    await runTest();
    return;
  }
  await delayTestCoordinator.run(groupName, runTest);
}

class _BatchDelayProgressListener with AppMessageListener {
  final String requestId;
  final void Function(List<(int, int)>) onProgress;

  _BatchDelayProgressListener(this.requestId, this.onProgress);

  @override
  void onDelayBatch(String batchId, List<(int, int)> values) {
    if (batchId == requestId) onProgress(values);
  }
}

String? getSelectedNodeLocateNotice({
  required String? selectedName,
  required List<Proxy> sourceProxies,
  required List<Proxy> visibleProxies,
}) {
  if (selectedName == null || selectedName.isEmpty) {
    return appLocalizations.connectionNoSelection;
  }
  if (visibleProxies.any((proxy) => proxy.name == selectedName)) return null;
  if (sourceProxies.any((proxy) => proxy.name == selectedName)) {
    return appLocalizations.uiCurrentNodeNotInFilter;
  }
  return appLocalizations.uiCurrentNodeUnavailable;
}

double? getScrollToSelectedOffset({
  required String groupName,
  required List<Proxy> proxies,
}) {
  final appController = globalState.appController;
  final columns = appController.getProxiesColumns();
  final proxyCardType = globalState.config.proxiesStyle.cardType;
  final selectedProxyName = appController.getSelectedProxyName(groupName);
  final findSelectedIndex = proxies.indexWhere(
    (proxy) => proxy.name == selectedProxyName,
  );
  if (findSelectedIndex == -1) return null;
  final rows = (findSelectedIndex / columns).floor();
  return rows * getItemHeight(proxyCardType) + (rows - 1) * 8;
}
