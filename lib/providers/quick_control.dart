import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/services/system_proxy_readback.dart';

import 'providers.dart';

/// Tracks an awaited UI command, never the VPN/service lifecycle. Survives
/// closing the panel; Controller remains the sole owner of start/stop intents.
class QuickActionActivity extends ChangeNotifier {
  String? pending;
  String? error;
  int _revision = 0;
  bool _disposed = false;

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<bool> run(
    String name,
    Future<void> Function() action, {
    bool cancelStart = false,
  }) async {
    if (pending != null &&
        !(name == 'stop' && cancelStart && pending != 'stop')) {
      return false;
    }
    final revision = ++_revision;
    pending = name;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (failure) {
      if (!_disposed && revision == _revision) {
        error = redactDiagnosticText(failure.toString());
      }
      return false;
    } finally {
      if (!_disposed && revision == _revision) {
        pending = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final quickActionActivityProvider = ChangeNotifierProvider<QuickActionActivity>(
  (ref) {
    final activity = QuickActionActivity();
    ref.listen(connectionTargetProvider, (_, next) {
      if (next != null) activity.clearError();
    });
    return activity;
  },
);

final quickTunReadbackProvider = Provider<TunReadback?>((ref) {
  final source = TunReadbackService.instance.lastReadback;
  void changed() => ref.invalidateSelf();
  source.addListener(changed);
  ref.onDispose(() => source.removeListener(changed));
  return source.value;
});

final quickSystemProxyReadbackProvider = Provider<SystemProxyReadback?>((ref) {
  final source = SystemProxyReadbackService.instance.lastReadback;
  void changed() => ref.invalidateSelf();
  source.addListener(changed);
  ref.onDispose(() => source.removeListener(changed));
  return source.value;
});

enum QuickControlStatus {
  initializing,
  noProfile,
  stopped,
  starting,
  stopping,
  restarting,
  suspended,
  running,
  connected,
  limited,
  failed,
}

final quickControlStatusProvider = Provider<QuickControlStatus>((ref) {
  if (!ref.watch(initProvider)) return QuickControlStatus.initializing;
  final target = ref.watch(connectionTargetProvider);
  if (target != null) {
    return target ? QuickControlStatus.starting : QuickControlStatus.stopping;
  }
  if (ref.watch(isRestartingCoreProvider)) return QuickControlStatus.restarting;
  if (ref.watch(connectionOperationErrorProvider) != null ||
      ref.watch(quickActionActivityProvider).error != null) {
    return QuickControlStatus.failed;
  }
  if (ref.watch(isSmartStoppedProvider)) return QuickControlStatus.suspended;
  if (ref.watch(currentProfileProvider) == null) {
    return QuickControlStatus.noProfile;
  }
  if (ref.watch(runTimeProvider) == null) return QuickControlStatus.stopped;
  final wantsProxy = ref.watch(
    networkSettingProvider.select((s) => s.systemProxy),
  );
  final applied = ref.watch(systemProxyAppliedProvider);
  final wantsTun = ref.watch(
    patchClashConfigProvider.select((s) => s.tun.enable),
  );
  if ((wantsProxy && system.canSetSystemProxy && applied == false) ||
      (wantsTun && !ref.watch(realTunEnableProvider))) {
    return QuickControlStatus.limited;
  }
  return switch (ref.watch(connectionCheckProvider)) {
    ConnectionCheck.reachable => QuickControlStatus.connected,
    ConnectionCheck.limited => QuickControlStatus.limited,
    _ => QuickControlStatus.running,
  };
});

String quickControlStatusLabel(QuickControlStatus status) => switch (status) {
  QuickControlStatus.initializing => appLocalizations.init,
  QuickControlStatus.noProfile => appLocalizations.checkOrAddProfile,
  QuickControlStatus.stopped => appLocalizations.connectionDisconnected,
  QuickControlStatus.starting => appLocalizations.startVpn,
  QuickControlStatus.stopping => appLocalizations.stopVpn,
  QuickControlStatus.restarting => appLocalizations.restartCoreTitle,
  QuickControlStatus.suspended => appLocalizations.coreSuspended,
  QuickControlStatus.running => appLocalizations.serviceRunning,
  QuickControlStatus.connected => appLocalizations.connectionConnected,
  QuickControlStatus.limited => appLocalizations.connectionLimited,
  QuickControlStatus.failed => appLocalizations.connectionOperationFailed,
};

final quickControlBusyProvider = Provider<bool>(
  (ref) =>
      !ref.watch(initProvider) ||
      ref.watch(connectionTargetProvider) != null ||
      ref.watch(isRestartingCoreProvider) ||
      ref.watch(quickActionActivityProvider).pending != null,
);

final quickActionsProvider = Provider<QuickActions>(QuickActions.new);

class QuickActions {
  QuickActions(this.ref);
  final Ref ref;

  Future<bool> connection(bool start) {
    final target = ref.read(connectionTargetProvider);
    final cancelStart =
        !start &&
        target != false &&
        (target == true ||
            ref.read(runTimeProvider) != null ||
            ref.read(isRestartingCoreProvider));
    if (!ref.read(initProvider) ||
        (ref.read(quickControlBusyProvider) && !cancelStart)) {
      return Future.value(false);
    }
    return ref
        .read(quickActionActivityProvider)
        .run(
          start ? 'start' : 'stop',
          () => globalState.appController.updateStatus(start),
          cancelStart: cancelStart,
        );
  }

  Future<bool> perform(String name, Future<void> Function() action) {
    if (ref.read(quickControlBusyProvider)) return Future.value(false);
    return ref.read(quickActionActivityProvider).run(name, action);
  }

  Future<bool> mode(Mode mode) => perform(
    'mode',
    () => globalState.appController.changeMode(mode, reportFailure: true),
  );

  Future<bool> node(String group, String node) => perform(
    'node',
    () => globalState.appController.changeProxy(
      groupName: group,
      proxyName: node,
    ),
  );

  Future<bool> systemProxy(bool enabled) => perform('systemProxy', () async {
    if (!system.canSetSystemProxy) {
      throw UnsupportedError(appLocalizations.quickControlProxyUnavailable);
    }
    await globalState.appController.setSystemProxy(enabled);
    if (ref.read(runTimeProvider) == null) return;
    final observed = SystemProxyReadbackService.instance.lastReadback.value;
    if (observed == null ||
        !observed.matchesDesired(
          desiredEnabled: enabled,
          desiredPort: ref.read(effectiveMixedPortProvider),
        )) {
      throw StateError(appLocalizations.quickControlUnconfirmed);
    }
  });

  Future<bool> tun(bool enabled) => perform('tun', () async {
    await globalState.appController.setTunEnabled(enabled);
    if (ref.read(runTimeProvider) == null) return;
    final observed = TunReadbackService.instance.lastReadback.value;
    if (observed?.actualState !=
        (enabled ? TunActualState.enabled : TunActualState.disabled)) {
      throw StateError(appLocalizations.quickControlUnconfirmed);
    }
  });
}

/// At most eight entries, including the user's current selection, in source
/// order. No sorting/probing thousands of nodes when opening the system menu.
List<Proxy> quickControlNodes(Group group, String selected, {int limit = 8}) {
  if (limit <= 0) return const [];
  final current = group.all.where((p) => p.name == selected).firstOrNull;
  final result = <Proxy>[];
  if (current != null) result.add(current);
  final seen = <String>{if (current != null) current.name};
  for (final proxy in group.all) {
    if (result.length >= limit) break;
    if (seen.add(proxy.name)) result.add(proxy);
  }
  return result;
}

String quickMenuLabel(String text) => redactDiagnosticText(
  text,
).replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').characters.take(72).toString();
