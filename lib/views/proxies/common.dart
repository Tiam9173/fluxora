import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';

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
  final String? profileId;
  final int? configGeneration;
  final int? groupGeneration;

  const DelayTestTarget({
    required this.name,
    required this.url,
    this.profileId,
    this.configGeneration,
    this.groupGeneration,
  });

  @override
  bool operator ==(Object other) {
    return other is DelayTestTarget &&
        other.name == name &&
        other.url == url &&
        other.profileId == profileId &&
        other.configGeneration == configGeneration &&
        other.groupGeneration == groupGeneration;
  }

  @override
  int get hashCode =>
      Object.hash(name, url, profileId, configGeneration, groupGeneration);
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
  List<Delay>? deferredUpdates,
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
    appController.setDelay(
      Delay(url: target.url, name: target.name, value: 0),
      deferredUpdates: deferredUpdates,
    );
  }
  final delay = await _delayTestRequestPool.run(target, () async {
    try {
      final delay = await clashCore.getDelay(target.url, target.name);
      return delay.copyWith(url: target.url, name: target.name);
    } catch (e) {
      return Delay(url: target.url, name: target.name, value: -1);
    }
  });
  if (isCurrent()) {
    appController.setDelay(
      delay,
      startup: startup,
      deferredUpdates: deferredUpdates,
    );
  }
}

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
}) async {
  Future<void> runTest() async {
    final appController = globalState.appController;
    if (!appController.canTestProxyDelay) return;
    final profileId = appController.ref.read(currentProfileIdProvider);
    final configGeneration = appController.delayConfigGeneration;
    final groups = appController.getCurrentGroups();
    final sourceGroup = groups.getGroup(groupName ?? '');
    final targets = <DelayTestTarget>{};
    for (final proxy in sourceGroup?.all ?? proxies) {
      if (useExactTargets) {
        if (proxy.name.isNotEmpty) {
          targets.add(
            DelayTestTarget(
              name: proxy.name,
              url: appController.getRealTestUrl(testUrl ?? ''),
              profileId: profileId,
              configGeneration: configGeneration,
              groupGeneration:
                  GroupTypeExtension.getGroupType(proxy.type) != null
                  ? appController.groupDelayGeneration
                  : null,
            ),
          );
        }
        continue;
      }
      if (!isDelayTestableProxy(proxy)) {
        continue;
      }
      final state = appController.getProxyCardState(proxy.name);
      final url = appController.getRealTestUrl(
        state.testUrl.getSafeValue(sourceGroup?.testUrl ?? testUrl ?? ''),
      );
      if (proxy.name.isEmpty) continue;
      targets.add(
        DelayTestTarget(
          name: proxy.name,
          url: url,
          profileId: profileId,
          configGeneration: configGeneration,
          groupGeneration: GroupTypeExtension.getGroupType(proxy.type) != null
              ? appController.groupDelayGeneration
              : null,
        ),
      );
    }
    final concurrencyLimit = globalState.config.proxiesStyle.concurrencyLimit
        .clamp(1, maxConcurrentDelayTests);
    // Keep the proxy list responsive during large batches while limiting the
    // number of full DelayMap copies and provider rebuilds.
    final updateBatchSize = concurrencyLimit.clamp(1, 32);
    // Keep in-flight and result updates in one queue. Separate queues can
    // publish a newer result before its in-flight update, leaving a stale 0.
    final pendingUpdates = <Delay>[];
    void flushPendingUpdates() {
      if (pendingUpdates.isEmpty) return;
      appController.setDelayBatch(List<Delay>.of(pendingUpdates));
      pendingUpdates.clear();
    }

    // Deduplicate the same path and URL; groups retain their own measurements.
    final delayTasks = targets.map((target) {
      return () async {
        try {
          final request = _testProxyDelay(
            target,
            deferredUpdates: pendingUpdates,
          );
          if (pendingUpdates.length >= updateBatchSize) {
            flushPendingUpdates();
          }
          await request;
          if (pendingUpdates.length >= updateBatchSize) {
            flushPendingUpdates();
          }
          await onDelayUpdated?.call();
        } catch (e) {
          commonPrint.log('Delay task failed for ${target.name}: $e');
        }
      };
    }).toList();

    var nextTask = 0;
    Future<void> runWorker() async {
      while (appController.canTestProxyDelay &&
          appController.ref.read(currentProfileIdProvider) == profileId &&
          appController.delayConfigGeneration == configGeneration) {
        if (nextTask >= delayTasks.length) return;
        final task = delayTasks[nextTask++];
        await task();
      }
    }

    final workers = List.generate(concurrencyLimit, (_) => runWorker());
    flushPendingUpdates();
    await Future.wait(workers);
    final sameProfile =
        appController.ref.read(currentProfileIdProvider) == profileId;
    final sameGeneration =
        appController.delayConfigGeneration == configGeneration;
    if (sameProfile && sameGeneration) {
      flushPendingUpdates();
    }
    if (!appController.canTestProxyDelay || !sameProfile || !sameGeneration) {
      return;
    }
    appController.addSortNum();
    // A `url-test` group would otherwise keep whatever the core picked at its
    // last interval tick, which is what makes "自动选择" feel dead right after
    // a speed test. Push the winner we just measured.
    if (!useExactTargets) {
      await appController.selectFastestForGroup(groupName ?? '');
    }
  }

  if (groupName == null || groupName.isEmpty) {
    await runTest();
    return;
  }
  await delayTestCoordinator.run(groupName, runTest);
}

double getScrollToSelectedOffset({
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
  final selectedIndex = findSelectedIndex != -1 ? findSelectedIndex : 0;
  final rows = (selectedIndex / columns).floor();
  return rows * getItemHeight(proxyCardType) + (rows - 1) * 8;
}
