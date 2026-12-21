import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/tun_readback.dart';
import 'package:fluxora/services/system_proxy_readback.dart';
import 'package:fluxora/views/dashboard/widgets/connection_details.dart';
import 'package:fluxora/views/dashboard/widgets/connection_presentation.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:fluxora/widgets/app_brand_icon.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// One route per navigator. Notification re-entry and repeated tray clicks must
// never stack panels or replace the app's original route.
Route<void>? _quickControlRoute;

void _closeQuickControlRoute() {
  final route = _quickControlRoute;
  if (route != null && route.isActive) route.navigator?.removeRoute(route);
  _quickControlRoute = null;
}

Future<void> dismissQuickControl() async {
  await quickControlWindow.dismiss();
  _closeQuickControlRoute();
}

Future<void> showQuickControl({bool fromTray = false}) async {
  if (globalState.isService) return;
  if (system.isDesktop && _quickControlRoute?.isActive != true) {
    final opened = fromTray
        ? await quickControlWindow.toggle()
        : await quickControlWindow.open(QuickControlPage.home);
    if (opened) return;
  }
  if (system.isDesktop) await window?.show();
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  final previous = _quickControlRoute;
  if (previous != null && previous.isActive) {
    if (fromTray && previous.isCurrent) previous.navigator?.pop();
    return;
  }
  var closing = false;
  late final DialogRoute<void> route;
  route = DialogRoute<void>(
    context: context,
    animationStyle: AnimationStyle(
      duration: FluxoraMotion.ofContext(context).base,
      reverseDuration: FluxoraMotion.ofContext(context).fast,
      curve: FluxoraMotion.standard,
      reverseCurve: FluxoraMotion.exit,
    ),
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 400,
        height: 660,
        child: QuickControlFloatingPanel(
          onClose: () {
            if (closing || !route.isActive) return;
            closing = true;
            if (route.isCurrent) {
              route.navigator?.pop();
            } else {
              route.navigator?.removeRoute(route);
            }
          },
        ),
      ),
    ),
  );
  _quickControlRoute = route;
  try {
    await Navigator.of(context).push(route);
  } finally {
    if (_quickControlRoute == route) _quickControlRoute = null;
  }
}

Future<void> showQuickControlSettings({bool fromTray = false}) async {
  if ((fromTray || quickControlWindow.active) &&
      await quickControlWindow.open(QuickControlPage.settings)) {
    return;
  }
  await dismissQuickControl();
  if (system.isDesktop) await window?.show();
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  await showExtend(
    context,
    props: const ExtendProps(maxWidth: 520),
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.quickControlSettings,
      body: const QuickControlSettings(),
    ),
  );
}

Future<void> showQuickControlDiagnostics({bool fromTray = false}) async {
  if ((fromTray || quickControlWindow.active) &&
      await quickControlWindow.open(QuickControlPage.diagnostics)) {
    return;
  }
  await dismissQuickControl();
  if (system.isDesktop) await window?.show();
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  final container = ProviderScope.containerOf(context, listen: false);
  final activity = container.read(quickActionActivityProvider);
  await showExtend(
    context,
    props: ConnectionDetails.sheetProps,
    builder: (_, type) => ConnectionDetails(
      type: type,
      actionUpdates: activity,
      presentation: (ref) => connectionPresentation(ref, error: activity.error),
      operationError: () =>
          activity.error ?? container.read(connectionOperationErrorProvider),
      onRestart: () => unawaited(
        container
            .read(quickActionsProvider)
            .perform('restart', globalState.appController.restartCore),
      ),
    ),
  );
}

Future<void> showQuickControlNodes({bool fromTray = false}) async {
  if ((fromTray || quickControlWindow.active) &&
      await quickControlWindow.open(QuickControlPage.nodes)) {
    return;
  }
  await dismissQuickControl();
  if (system.isDesktop) await window?.show();
  final context = globalState.navigatorKey.currentContext;
  if (context != null && context.mounted) showNotificationSwitchCard(context);
}

Future<bool> confirmQuickControlStop(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(appLocalizations.quickControlStopQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(appLocalizations.stop),
          ),
        ],
      ),
    ) ??
    false;

class QuickControlPanel extends ConsumerStatefulWidget {
  const QuickControlPanel({
    super.key,
    required this.onClose,
    this.onNavigate,
    this.onOpenApplication,
  });
  final VoidCallback onClose;
  final ValueChanged<QuickControlPage>? onNavigate;
  final Future<void> Function()? onOpenApplication;

  @override
  ConsumerState<QuickControlPanel> createState() => _QuickControlPanelState();
}

class _QuickControlPanelState extends ConsumerState<QuickControlPanel> {
  bool _openingApplication = false;
  String? _openApplicationError;

  Future<void> _openApplication() async {
    if (_openingApplication) return;
    setState(() {
      _openingApplication = true;
      _openApplicationError = null;
    });
    try {
      if (widget.onOpenApplication case final open?) {
        await open();
      } else {
        widget.onClose();
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _openApplicationError =
              '${appLocalizations.quickControlApplication}: '
              '${redactDiagnosticText(error.toString())}',
        );
      }
    } finally {
      if (mounted) setState(() => _openingApplication = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onClose = widget.onClose;
    final onNavigate = widget.onNavigate;
    void navigate(QuickControlPage page, VoidCallback fallback) =>
        onNavigate != null ? onNavigate(page) : fallback();
    final prefs = ref.watch(appSettingProvider.select((s) => s.quickControl));
    final status = ref.watch(quickControlStatusProvider);
    final activity = ref.watch(quickActionActivityProvider);
    final busy = ref.watch(quickControlBusyProvider);
    final target = ref.watch(connectionTargetProvider);
    final started = ref.watch(runTimeProvider.select((s) => s != null));
    final tunObserved = ref.watch(quickTunReadbackProvider);
    final proxyObserved = ref.watch(quickSystemProxyReadbackProvider);
    final proxyUnknown =
        started &&
        system.canSetSystemProxy &&
        (proxyObserved == null ||
            proxyObserved.actualState == SystemProxyActualState.unknown);
    final tunUnknown =
        started &&
        (tunObserved == null ||
            tunObserved.actualState == TunActualState.unknown);
    final selection = connectionSelection(ref);
    final colors = Theme.of(context).colorScheme;
    final motion = FluxoraMotion.ofContext(context);
    final error = ref.watch(connectionOperationErrorProvider) ?? activity.error;
    final cancelStart =
        target == true ||
        activity.pending == 'start' ||
        ref.watch(isRestartingCoreProvider);
    final canStop = cancelStart || started;
    final canOperate =
        (ref.watch(initProvider) &&
            target != false &&
            canStop &&
            activity.pending != 'stop') ||
        (!busy && (started || ref.watch(currentProfileProvider) != null));
    final statusColor = switch (status) {
      QuickControlStatus.connected => colors.tertiary,
      QuickControlStatus.failed || QuickControlStatus.limited => colors.error,
      _ => colors.primary,
    };
    final statusIcon = switch (status) {
      QuickControlStatus.connected => Icons.check_rounded,
      QuickControlStatus.failed ||
      QuickControlStatus.limited => Icons.priority_high_rounded,
      QuickControlStatus.suspended => Icons.pause_rounded,
      QuickControlStatus.stopped ||
      QuickControlStatus.noProfile => Icons.power_settings_new_rounded,
      _ => Icons.shield_outlined,
    };
    Widget action(IconData icon, String label, VoidCallback? callback) =>
        Expanded(
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: colors.surfaceContainerHighest.withValues(
                alpha: .55,
              ),
              foregroundColor: colors.onSurface,
              shape: const RoundedRectangleBorder(
                borderRadius: FluxoraRadius.compactCardAll,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 14),
            ),
            onPressed: callback,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Focus(
        autofocus: true,
        child: Material(
          color: colors.surface,
          borderRadius: FluxoraRadius.dialogAll,
          clipBehavior: Clip.antiAlias,
          child: GlassSurface(
            radius: FluxoraRadius.dialog,
            floating: true,
            child: Material(
              type: MaterialType.transparency,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Tooltip(
                            message: context.l10n.quickControlApplication,
                            child: Semantics(
                              button: true,
                              label: context.l10n.quickControlApplication,
                              enabled: !_openingApplication,
                              child: InkWell(
                                onTap: _openingApplication
                                    ? null
                                    : _openApplication,
                                borderRadius: FluxoraRadius.buttonAll,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 4,
                                    end: 8,
                                    top: 7,
                                    bottom: 7,
                                  ),
                                  child: Row(
                                    children: [
                                      const AppBrandIcon(size: 34),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          'Fluxora',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.quickControlSettings,
                          onPressed: () => navigate(
                            QuickControlPage.settings,
                            showQuickControlSettings,
                          ),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                        IconButton(
                          tooltip: context.l10n.close,
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    if (_openApplicationError case final openError?)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            openError,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.error),
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: .065),
                        borderRadius: FluxoraRadius.cardAll,
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: .35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              AnimatedContainer(
                                duration: motion.base,
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: .13),
                                  borderRadius: FluxoraRadius.compactCardAll,
                                ),
                                child: Icon(statusIcon, color: statusColor),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Semantics(
                                  liveRegion: true,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        quickControlStatusLabel(status),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if (prefs.showNode) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          quickMenuLabel(selection.name),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (prefs.showSpeed) ...[
                            const SizedBox(height: 18),
                            _QuickTraffic(started: started),
                          ],
                        ],
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: colors.error),
                        ),
                      ),
                    ],
                    if (prefs.showMode) ...[
                      const SizedBox(height: 18),
                      Text(
                        context.l10n.mode,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<Mode>(
                        segments: Mode.values
                            .map(
                              (mode) => ButtonSegment(
                                value: mode,
                                label: Text(Intl.message(mode.name)),
                              ),
                            )
                            .toList(),
                        selected: {selection.mode},
                        showSelectedIcon: false,
                        onSelectionChanged: busy
                            ? null
                            : (value) => ref
                                  .read(quickActionsProvider)
                                  .mode(value.first),
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.standard,
                        ),
                      ),
                    ],
                    if (system.isDesktop &&
                        (prefs.showSystemProxy || prefs.showTun)) ...[
                      const SizedBox(height: 10),
                      if (prefs.showSystemProxy && proxyUnknown)
                        CheckboxListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.systemProxy),
                          subtitle: Text(context.l10n.quickControlUnknown),
                          tristate: true,
                          value: null,
                          onChanged: busy
                              ? null
                              : (_) => ref
                                    .read(quickActionsProvider)
                                    .systemProxy(
                                      !ref
                                          .read(networkSettingProvider)
                                          .systemProxy,
                                    ),
                        )
                      else if (prefs.showSystemProxy)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.systemProxy),
                          subtitle: !system.canSetSystemProxy
                              ? Text(context.l10n.quickControlProxyUnavailable)
                              : !started
                              ? Text(context.l10n.controlNextStart)
                              : null,
                          value: !system.canSetSystemProxy
                              ? false
                              : started
                              ? proxyObserved?.actualState ==
                                    SystemProxyActualState.enabled
                              : ref.watch(
                                  networkSettingProvider.select(
                                    (s) => s.systemProxy,
                                  ),
                                ),
                          onChanged: !system.canSetSystemProxy || busy
                              ? null
                              : ref.read(quickActionsProvider).systemProxy,
                        ),
                      if (prefs.showTun && tunUnknown)
                        CheckboxListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.tun),
                          subtitle: Text(context.l10n.quickControlUnknown),
                          tristate: true,
                          value: null,
                          onChanged: busy
                              ? null
                              : (_) => ref
                                    .read(quickActionsProvider)
                                    .tun(!ref.read(realTunEnableProvider)),
                        )
                      else if (prefs.showTun)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.tun),
                          subtitle: started
                              ? null
                              : Text(context.l10n.controlNextStart),
                          value: started
                              ? tunObserved?.actualState ==
                                    TunActualState.enabled
                              : ref.watch(
                                  patchClashConfigProvider.select(
                                    (s) => s.tun.enable,
                                  ),
                                ),
                          onChanged: busy
                              ? null
                              : ref.read(quickActionsProvider).tun,
                        ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (prefs.showNode) ...[
                          action(
                            Icons.swap_horiz_rounded,
                            context.l10n.switchProxy,
                            busy || selection.group.isEmpty
                                ? null
                                : () => navigate(
                                    QuickControlPage.nodes,
                                    showQuickControlNodes,
                                  ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (prefs.showDiagnostics) ...[
                          action(
                            Icons.monitor_heart_outlined,
                            context.l10n.quickControlDiagnostics,
                            () => navigate(
                              QuickControlPage.diagnostics,
                              showQuickControlDiagnostics,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        action(
                          Icons.tune_rounded,
                          context.l10n.settings,
                          () => navigate(
                            QuickControlPage.settings,
                            showQuickControlSettings,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      key: const ValueKey('quick-control-power'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: !canOperate
                          ? null
                          : () async {
                              if (canStop &&
                                  prefs.confirmStop &&
                                  !cancelStart &&
                                  !await confirmQuickControlStop(context)) {
                                return;
                              }
                              if (context.mounted) {
                                await ref
                                    .read(quickActionsProvider)
                                    .connection(!canStop);
                              }
                            },
                      icon: Icon(
                        cancelStart
                            ? Icons.close_rounded
                            : Icons.power_settings_new_rounded,
                      ),
                      label: Text(
                        cancelStart
                            ? context.l10n.quickControlCancelStart
                            : canStop
                            ? context.l10n.stop
                            : context.l10n.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tray window has its own Overlay/Navigator for tooltips, dropdowns,
/// dialogs and detail routes. The main application keeps its own navigator.
class QuickControlFloatingPanel extends ConsumerStatefulWidget {
  const QuickControlFloatingPanel({
    super.key,
    this.controller,
    this.onClose,
    this.navigatorKey,
    this.compactHome = false,
  });
  final QuickControlWindow? controller;
  final VoidCallback? onClose;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool compactHome;

  @override
  ConsumerState<QuickControlFloatingPanel> createState() =>
      _QuickControlFloatingPanelState();
}

class _QuickControlFloatingPanelState
    extends ConsumerState<QuickControlFloatingPanel> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  QuickControlPage _page = QuickControlPage.home;
  QuickControlPage get page => widget.controller?.page ?? _page;
  GlobalKey<NavigatorState> get navigatorKey =>
      widget.controller?.navigatorKey ?? widget.navigatorKey ?? _navigatorKey;
  void navigate(QuickControlPage value) {
    if (widget.controller case final controller?) {
      controller.showPage(value);
    } else {
      setState(() => _page = value);
    }
  }

  void close() {
    if (widget.onClose case final callback?) {
      callback();
    } else {
      unawaited(widget.controller!.dismiss());
    }
  }

  Future<void> openApplication() async {
    if (system.isAndroid && globalState.cardOnlyMode.value) {
      final opened = await const MethodChannel(
        'vpn',
      ).invokeMethod<bool>('openApplication');
      if (opened != true) {
        throw StateError(appLocalizations.retry);
      }
      // Android switches the shared engine to the opaque Activity. Only its
      // host notification may reveal the app, not a frame in the old window.
      return;
    }
    if (system.isDesktop) await window?.show();
    // The independent panel stays available alongside the application.
    if (widget.controller == null && mounted) close();
  }

  void back() {
    final navigator = navigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator!.pop();
    } else {
      close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = ref.watch(quickActionActivityProvider);
    final homePanel = QuickControlPanel(
      onClose: close,
      onNavigate: navigate,
      onOpenApplication: openApplication,
    );
    void home() => navigate(QuickControlPage.home);
    Widget detail(QuickControlPage page) => switch (page) {
      QuickControlPage.settings => AdaptiveSheetScaffold(
        type: SheetType.page,
        title: context.l10n.quickControlSettings,
        body: QuickControlSettings(onShowControl: home),
      ),
      QuickControlPage.nodes => Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: Column(
          children: [
            Row(
              children: [
                BackButton(onPressed: home),
                const Spacer(),
                CloseButton(onPressed: close),
              ],
            ),
            Expanded(child: SwitchCard(embedded: true, onFinished: home)),
          ],
        ),
      ),
      QuickControlPage.diagnostics => ConnectionDetails(
        type: SheetType.page,
        actionUpdates: activity,
        presentation: (ref) =>
            connectionPresentation(ref, error: activity.error),
        operationError: () =>
            activity.error ?? ref.read(connectionOperationErrorProvider),
        onRestart: () => unawaited(
          ref
              .read(quickActionsProvider)
              .perform('restart', globalState.appController.restartCore),
        ),
      ),
      QuickControlPage.home => throw StateError('Home uses the control panel'),
    };
    return ClipRRect(
      borderRadius: FluxoraRadius.dialogAll,
      child: ScaffoldMessenger(
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): back},
          child: HeroControllerScope.none(
            child: Focus(
              autofocus: true,
              child: NavigatorPopHandler<void>(
                onPopWithResult: (_) => back(),
                child: Navigator(
                  key: navigatorKey,
                  pages: [
                    MaterialPage<void>(
                      key: const ValueKey(QuickControlPage.home),
                      child: widget.compactHome
                          ? Center(
                              child: GestureDetector(
                                onTap: () {},
                                child: homePanel,
                              ),
                            )
                          : homePanel,
                    ),
                    if (page != QuickControlPage.home)
                      MaterialPage<void>(
                        key: ValueKey(page),
                        child: GestureDetector(
                          onTap: () {},
                          child: detail(page),
                        ),
                      ),
                  ],
                  onDidRemovePage: (removed) {
                    if (removed.key == ValueKey(page)) home();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final mobileQuickControlNavigatorKey = GlobalKey<NavigatorState>();

/// Transparent Activity host. The main navigator stays mounted offstage so
/// controller contexts, preferences and the previous application page survive.
class MobileQuickControlHost extends StatelessWidget {
  const MobileQuickControlHost({
    super.key,
    required this.child,
    required this.onClose,
  });
  final Widget child;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: globalState.cardOnlyMode,
    builder: (context, active, _) => Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: active,
          child: TickerMode(enabled: !active, child: child),
        ),
        if (active)
          Material(
            color: Colors.transparent,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    12,
                    12,
                    MediaQuery.viewInsetsOf(context).bottom + 12,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 420,
                      height: 660,
                      // The host has already moved above the keyboard. Nested
                      // detail Scaffolds must not subtract its height again.
                      child: MediaQuery.removeViewInsets(
                        context: context,
                        removeBottom: true,
                        child: QuickControlFloatingPanel(
                          navigatorKey: mobileQuickControlNavigatorKey,
                          compactHome: true,
                          onClose: onClose,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _QuickTraffic extends ConsumerWidget {
  const _QuickTraffic({required this.started});
  final bool started;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final traffic = ref.watch(
      trafficsProvider.select((s) => s.list.lastOrNull),
    );
    final paused = ref.watch(isSmartStoppedProvider);
    Widget metric(IconData icon, String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    return RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: dashboardRefreshManager.tick1s,
        builder: (context, _, _) {
          final age = traffic == null
              ? null
              : DateTime.now().millisecondsSinceEpoch - traffic.id;
          final available =
              started && !paused && age != null && age >= 0 && age < 5000;
          return Row(
            children: [
              metric(
                Icons.south_rounded,
                context.l10n.download,
                available ? '${traffic!.down}/s' : '—',
              ),
              const SizedBox(width: 16),
              metric(
                Icons.north_rounded,
                context.l10n.upload,
                available ? '${traffic!.up}/s' : '—',
              ),
            ],
          );
        },
      ),
    );
  }
}

class QuickControlSettings extends ConsumerStatefulWidget {
  const QuickControlSettings({super.key, this.onShowControl});
  final VoidCallback? onShowControl;

  @override
  ConsumerState<QuickControlSettings> createState() =>
      _QuickControlSettingsState();
}

class _QuickControlSettingsState extends ConsumerState<QuickControlSettings> {
  bool _saving = false;
  Object? _saveError;

  Future<void> update(QuickControlPreferences value) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref.read(appSettingProvider.notifier).updateQuickControl(value);
    } catch (error) {
      if (mounted) {
        setState(() => _saveError = error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appSettingProvider.select((s) => s.quickControl));
    final rows = <(String, String, bool)>[
      ('showMode', context.l10n.quickControlShowMode, prefs.showMode),
      ('showNode', context.l10n.quickControlShowNode, prefs.showNode),
      if (system.isDesktop) ...[
        (
          'showSystemProxy',
          context.l10n.quickControlShowProxy,
          prefs.showSystemProxy,
        ),
        ('showTun', context.l10n.quickControlShowTun, prefs.showTun),
      ],
      (
        'showDiagnostics',
        context.l10n.quickControlShowDiagnostics,
        prefs.showDiagnostics,
      ),
      ('showSpeed', context.l10n.quickControlShowSpeed, prefs.showSpeed),
      if (system.isAndroid)
        (
          'tileLongPressQuickControl',
          context.l10n.quickControlTileLongPress,
          prefs.tileLongPressQuickControl,
        ),
      ('confirmStop', context.l10n.quickControlConfirmStop, prefs.confirmStop),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.tonalIcon(
          onPressed: widget.onShowControl ?? showQuickControl,
          icon: const Icon(Icons.space_dashboard_rounded),
          label: Text(context.l10n.quickControlTitle),
        ),
        const SizedBox(height: 16),
        GlassSurface(
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: rows
                  .map(
                    (row) => SwitchListTile.adaptive(
                      title: Text(row.$2),
                      subtitle: row.$1 == 'tileLongPressQuickControl'
                          ? Text(
                              context.l10n.quickControlTileLongPressDescription,
                            )
                          : null,
                      value: row.$3,
                      onChanged: _saving
                          ? null
                          : (value) => update(prefs.withValue(row.$1, value)),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        if (_saveError case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                redactDiagnosticText(error.formatError),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        if (system.isDesktop) ...[
          const SizedBox(height: 20),
          if (system.isLinux)
            Text(context.l10n.quickControlLinuxMenu)
          else ...[
            Text(
              context.l10n.leftClickBehavior,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey(prefs.primaryClick),
              initialValue: prefs.primaryClick?.name ?? '',
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(context.l10n.quickControlLegacyClick),
                ),
                DropdownMenuItem(
                  value: 'application',
                  child: Text(context.l10n.quickControlApplication),
                ),
                DropdownMenuItem(
                  value: 'menu',
                  child: Text(context.l10n.quickControlMenu),
                ),
                DropdownMenuItem(
                  value: 'controlCenter',
                  child: Text(context.l10n.quickControlTitle),
                ),
              ],
              onChanged: _saving
                  ? null
                  : (value) => update(prefs.withValue('primaryClick', value)),
            ),
            if (system.isMacOS)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(context.l10n.quickControlInApp),
              ),
          ],
        ],
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _saving
              ? null
              : () => update(const QuickControlPreferences()),
          icon: const Icon(Icons.restore_rounded),
          label: Text(context.l10n.quickControlRestore),
        ),
      ],
    );
  }
}
