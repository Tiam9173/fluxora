import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

typedef ConnectionPresentation = ({
  FluxoraStatusKind kind,
  String label,
  String value,
});

ConnectionPresentation connectionPresentation(
  WidgetRef ref, {
  bool busy = false,
  bool? requestedStart,
  String? error,
}) {
  final state = ref.watch(startButtonSelectorStateProvider);
  final target = ref.watch(connectionTargetProvider);
  final restarting = ref.watch(isRestartingCoreProvider);
  final started = ref.watch(runTimeProvider.select((value) => value != null));
  final suspended = ref.watch(isSmartStoppedProvider);
  final check = ref.watch(connectionCheckProvider);
  final applied = ref.watch(systemProxyAppliedProvider);
  final wantsProxy = ref.watch(
    networkSettingProvider.select((s) => s.systemProxy),
  );
  final localOnly = ref.watch(desktopLocalProxyOnlyProvider);
  error ??= ref.watch(connectionOperationErrorProvider);
  if (!state.isInit) {
    if (error != null && !busy) {
      return (
        kind: FluxoraStatusKind.error,
        label: appLocalizations.connectionOperationFailed,
        value: appLocalizations.retry,
      );
    }
    return (
      kind: FluxoraStatusKind.connecting,
      label: appLocalizations.init,
      value: '',
    );
  }
  if (target != null || busy) {
    return (
      kind: FluxoraStatusKind.connecting,
      label: (target ?? requestedStart) == true
          ? appLocalizations.startVpn
          : appLocalizations.stopVpn,
      value: '',
    );
  }
  if (restarting) {
    return (
      kind: FluxoraStatusKind.connecting,
      label: appLocalizations.restartCoreTitle,
      value: '',
    );
  }
  if (error != null) {
    return (
      kind: FluxoraStatusKind.error,
      label: appLocalizations.connectionOperationFailed,
      value: appLocalizations.connectionOpenDetails,
    );
  }
  if (suspended) {
    return (
      kind: FluxoraStatusKind.disconnected,
      label: appLocalizations.coreSuspended,
      value: appLocalizations.serviceReady,
    );
  }
  if (!state.hasProfile) {
    return (
      kind: FluxoraStatusKind.warning,
      label: appLocalizations.checkOrAddProfile,
      value: '',
    );
  }
  if (!started) {
    return (
      kind: FluxoraStatusKind.disconnected,
      label: appLocalizations.connectionDisconnected,
      value: '',
    );
  }
  if (system.canSetSystemProxy && wantsProxy && applied == false) {
    return (
      kind: FluxoraStatusKind.warning,
      label: appLocalizations.connectionLimited,
      value: appLocalizations.systemProxyMismatchOn,
    );
  }
  if (system.canSetSystemProxy && wantsProxy && applied == null) {
    return (
      kind: FluxoraStatusKind.connecting,
      label: appLocalizations.startVpn,
      value: appLocalizations.systemProxy,
    );
  }
  if (ref.watch(patchClashConfigProvider.select((s) => s.tun.enable)) &&
      !ref.watch(realTunEnableProvider)) {
    return (
      kind: FluxoraStatusKind.connecting,
      label: appLocalizations.startVpn,
      value: appLocalizations.tun,
    );
  }
  if (localOnly) {
    return (
      kind: FluxoraStatusKind.unknown,
      label: appLocalizations.localProxyOnly,
      value: appLocalizations.serviceRunning,
    );
  }
  return switch (check) {
    ConnectionCheck.untested => (
      kind: FluxoraStatusKind.unknown,
      label: appLocalizations.serviceRunning,
      value: appLocalizations.connectionAwaitingCheck,
    ),
    ConnectionCheck.checking => (
      kind: FluxoraStatusKind.connecting,
      label: appLocalizations.checking,
      value: appLocalizations.serviceRunning,
    ),
    ConnectionCheck.reachable => (
      kind: FluxoraStatusKind.connected,
      label: appLocalizations.connectionConnected,
      value: appLocalizations.connectionPathVerified,
    ),
    ConnectionCheck.limited => (
      kind: FluxoraStatusKind.warning,
      label: appLocalizations.connectionLimited,
      value: appLocalizations.checkError,
    ),
  };
}

typedef ConnectionSelection = ({
  String group,
  String name,
  String leaf,
  Mode mode,
});

ConnectionSelection connectionSelection(WidgetRef ref) {
  final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
  final started = ref.watch(runTimeProvider.select((value) => value != null));
  if (started) {
    final path = ref.watch(runtimeOutboundProvider);
    final leaf = mode == Mode.direct ? 'DIRECT' : path?.proxy.name ?? '';
    return (
      group: path?.group ?? '',
      name: leaf.isEmpty
          ? appLocalizations.runtimeRoutePending
          : leaf == 'DIRECT'
          ? Intl.message(Mode.direct.name)
          : leaf,
      leaf: leaf,
      mode: mode,
    );
  }
  final profile = ref.watch(currentProfileProvider);
  final groups = ref.watch(groupsProvider);
  final group = activeProxyGroup(
    mode: mode,
    groups: groups,
    preferredName: profile?.currentGroupName,
  );
  // Keep the saved selection visible while core metadata is still loading,
  // but never resurrect GLOBAL in rule mode or a removed group after loading.
  final savedGroup = mode == Mode.global
      ? GroupName.GLOBAL.name
      : profile?.currentGroupName ?? '';
  final groupName =
      group?.name ??
      (groups.isEmpty && isProxyGroupInMode(savedGroup, mode)
          ? savedGroup
          : '');
  final saved = ref.watch(
    selectedMapProvider.select((map) => map[groupName] ?? ''),
  );
  final active = group?.realNow ?? '';
  final name = mode == Mode.direct ? 'DIRECT' : saved.getSafeValue(active);
  final leaf = name.isEmpty
      ? ''
      : ref.watch(getProxyCardStateProvider(name)).proxyName;
  return (
    group: mode == Mode.direct ? '' : groupName,
    name: name.isEmpty
        ? appLocalizations.connectionNoSelection
        : name == 'DIRECT'
        ? Intl.message(Mode.direct.name)
        : name,
    leaf: leaf,
    mode: mode,
  );
}

/// The compact card and advanced details must refer to the same sample.
/// URL paths and query parameters can contain credentials.
class ConnectionLatency extends ConsumerWidget {
  const ConnectionLatency({super.key, required this.builder});

  final Widget Function(String label, String description, int? tier) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(runTimeProvider.select((v) => v != null));
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final path = ref.watch(runtimeOutboundProvider);
    final useIp =
        !running || mode == Mode.direct || path?.proxy.name == 'DIRECT';
    final sample = ref.watch(runtimeDelayProvider);
    final testing = ref.watch(runtimeDelayTestingProvider);
    final l = context.l10n;
    if (useIp) {
      return ValueListenableBuilder<NetworkDetectionState>(
        valueListenable: detectionState.state,
        builder: (context, state, _) {
          final info = state.ipInfo;
          final ms = info?.probeDurationMs;
          final at = info?.observedAt ?? state.checkedAt;
          final description = [
            l.runtimeIpDelay,
            if (state.isLoading) l.checking,
            if (state.isStale) l.connectionStale,
            if (at != null && ms != null) DateFormat.Hms().format(at.toLocal()),
          ].join(' · ');
          return builder(
            connectionProbeDelayLabel(ms),
            description,
            ms == 0 ? 1 : ms,
          );
        },
      );
    }
    final host = path == null ? null : Uri.tryParse(path.url)?.host;
    final description = [
      l.runtimeHopDelay,
      if (host != null && host.isNotEmpty) host,
      if (path == null)
        l.runtimeRoutePending
      else if (testing)
        l.checking
      else if (sample == null)
        l.connectionUntested,
      if (sample != null) ...[
        if (DateTime.now().difference(sample.at) >= const Duration(minutes: 1))
          l.connectionStale,
        DateFormat.Hms().format(sample.at.toLocal()),
      ],
    ].join(' · ');
    final ms = sample?.ms ?? (testing ? 0 : null);
    return builder(
      ms == null && sample != null ? l.checkError : connectionDelayLabel(ms),
      description,
      ms,
    );
  }
}

String connectionDelayLabel(int? delay) => delay == null
    ? '—'
    : delay == 0
    ? appLocalizations.checking
    : delay < 0
    ? appLocalizations.timeoutLabel
    : '$delay ms';

/// Labels an elapsed public-IP probe. Unlike proxy-node delay, zero is a
/// valid local measurement and must not be rendered as "checking".
String connectionProbeDelayLabel(int? delay) => delay == null
    ? '—'
    : delay < 0
    ? appLocalizations.timeoutLabel
    : '$delay ms';

String connectionRunTime(int? timeStamp) {
  if (timeStamp == null) return '—';

  final diff = timeStamp / 1000;
  int inHours = (diff / 3600).floor();
  int inMinutes = (diff / 60 % 60).floor();
  int inSeconds = (diff % 60).floor();

  // Limit maximum display to 999:59:59
  if (inHours > 999) {
    inHours = 999;
    inMinutes = 59;
    inSeconds = 59;
  }

  // If less than 100 hours, show 2 digits; otherwise 3
  final hourStr = inHours < 100
      ? inHours.toString().padLeft(2, '0')
      : inHours.toString().padLeft(3, '0');

  return '$hourStr:${inMinutes.toString().padLeft(2, '0')}:${inSeconds.toString().padLeft(2, '0')}';
}

/// Reference artwork rendered with static gradients; no backdrop text refraction.
class ConnectionGlass extends CustomPainter {
  const ConnectionGlass(this.scheme, this.material, {this.prominent = true});
  final ColorScheme scheme;
  final FluxoraMaterial material;
  final bool prominent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect.deflate(.5),
      const Radius.circular(FluxoraRadius.card),
    );
    if (!material.blurEnabled) {
      canvas.drawRRect(shape, Paint()..color = material.fill(scheme));
      return;
    }
    final dark = scheme.brightness == Brightness.dark;
    final opacity = material.liquid ? .98 - .48 * material.clarity : 1.0;
    final colors = dark
        ? [
            Color.lerp(scheme.primaryContainer, FluxoraColors.brandSeed, .22)!,
            Color.lerp(
              scheme.surfaceContainerLow,
              scheme.secondaryContainer,
              .65,
            )!,
            Color.lerp(
              scheme.tertiaryContainer,
              FluxoraColors.flowViolet,
              .27,
            )!,
          ]
        : [
            Color.lerp(
              scheme.surfaceContainerLow,
              scheme.secondaryContainer,
              .18,
            )!,
            Color.lerp(
              scheme.surfaceContainerLow,
              scheme.primaryContainer,
              .66,
            )!,
            Color.lerp(
              scheme.surfaceContainerLow,
              scheme.tertiaryContainer,
              .5,
            )!,
          ];
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors
              .map(
                (c) => Color.lerp(
                  scheme.surfaceContainer,
                  c,
                  prominent
                      ? 1
                      : dark
                      ? .68
                      : .35,
                )!.withValues(alpha: opacity),
              )
              .toList(),
          stops: const [0, .58, 1],
        ).createShader(rect),
    );
    // A static curved reflection and edge light, without sampling background text.
    final reflection = Path()
      ..moveTo(size.width * .79, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * .37, size.height)
      ..cubicTo(
        size.width * .48,
        size.height * .55,
        size.width * .49,
        size.height * .22,
        size.width * .79,
        0,
      )
      ..close();
    canvas.drawPath(
      reflection,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            (dark ? scheme.tertiary : Colors.white).withValues(
              alpha: prominent ? .16 : .035,
            ),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(1, 1),
          radius: 1.2,
          colors: [
            FluxoraColors.flowViolet.withValues(
              alpha: dark ? (prominent ? .26 : .06) : .035,
            ),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
    canvas.restore();
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (dark ? scheme.primary : Colors.white).withValues(
              alpha: dark ? (prominent ? .6 : .28) : .96,
            ),
            scheme.primary.withValues(alpha: .08),
            (dark ? scheme.tertiary : Colors.white).withValues(
              alpha: dark ? (prominent ? .65 : .2) : .75,
            ),
          ],
          stops: const [0, .56, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(ConnectionGlass oldDelegate) =>
      oldDelegate.scheme != scheme ||
      oldDelegate.material != material ||
      oldDelegate.prominent != prominent;
}

/// Only interaction feedback is local; service state stays in the providers.
