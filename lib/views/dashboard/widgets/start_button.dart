import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/connection_timezone.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/views/profiles/add_profile.dart';
import 'package:fluxora/views/proxies/common.dart' show isDelayTestableProxy;
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'connection_details.dart';
import 'connection_presentation.dart';
import 'network_detection.dart';

/// A single token-driven entrance; reduced motion renders the final state.
class _HeroEntrance extends StatefulWidget {
  const _HeroEntrance({required this.child});

  final Widget child;

  @override
  State<_HeroEntrance> createState() => _HeroEntranceState();
}

class _HeroEntranceState extends State<_HeroEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  /// Runs the entrance exactly once, even if dependencies are rebuilt.
  bool _played = false;

  FluxoraMotionSet get _motion => FluxoraMotion.ofContext(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = _motion;
    _controller.duration = motion.base;
    if (motion.reduceMotion) {
      _played = true;
      _controller.value = 1;
    } else if (!_played) {
      _played = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion;
    return AnimatedBuilder(
      animation: _controller,
      // `child` is threaded through so the Hero subtree is never rebuilt by the
      // entrance animation.
      child: widget.child,
      builder: (context, child) {
        final t = motion.reduceMotion ? 1.0 : _controller.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            // Starts 4 px low and lifts to its resting place.
            offset: Offset(0, motion.enterOffset.dy * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

class StartButton extends ConsumerStatefulWidget {
  const StartButton({super.key});

  @override
  ConsumerState<StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends ConsumerState<StartButton> {
  final _actionUpdates = ValueNotifier<int>(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = dashboardRefreshManager.tick1s;
    tick.removeListener(_refreshLatency);
    if (TickerMode.valuesOf(context).enabled) tick.addListener(_refreshLatency);
  }

  void _refreshLatency() {
    if (!mounted || _testingLatency || ref.read(runTimeProvider) == null) {
      return;
    }
    unawaited(globalState.appController.refreshDashboardDelay());
  }

  void _updateAction(VoidCallback update) {
    if (!mounted) return;
    setState(update);
    _actionUpdates.value++;
  }

  @override
  void dispose() {
    dashboardRefreshManager.tick1s.removeListener(_refreshLatency);
    _actionUpdates.dispose();
    super.dispose();
  }

  /// Restarts the core without touching the profile or the selected node.
  /// The shared controller preserves the session state and user's restart mode.
  Future<void> _handleRestartCore() async {
    if (ref.read(connectionTargetProvider) != null ||
        ref.read(isRestartingCoreProvider)) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassAlertDialog(
        title: Text(appLocalizations.restartCore),
        content: Text(appLocalizations.restartCoreTip),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(appLocalizations.confirm),
          ),
        ],
      ),
    );
    // A notification or tray action may have started a transition while the
    // confirmation was open; do not queue another restart behind that intent.
    if (!mounted ||
        confirmed != true ||
        ref.read(connectionTargetProvider) != null ||
        ref.read(isRestartingCoreProvider)) {
      return;
    }
    try {
      await globalState.appController.restartCore();
    } catch (e) {
      if (!mounted) return;
      // Success is already visible in the status row.
      context.showSnackBar(redactDiagnosticText(e.formatError));
    }
  }

  bool _isDisabled = false;
  bool? _requestedStart;
  bool _testingLatency = false;

  Future<void> _retryInitialization() async {
    if (_isDisabled) return;
    _updateAction(() {
      _isDisabled = true;
      _operationError = null;
    });
    try {
      await globalState.appController.init(retry: true);
    } catch (error) {
      if (mounted) {
        context.showSnackBar(redactDiagnosticText(error.formatError));
      }
    } finally {
      if (mounted) _updateAction(() => _isDisabled = false);
    }
  }

  Future<void> _testLatency() async {
    if (_testingLatency) return;
    setState(() => _testingLatency = true);
    try {
      await globalState.appController.testCurrentProxyDelay(dashboard: true);
    } finally {
      if (mounted) setState(() => _testingLatency = false);
    }
  }

  void _handleStart({bool forceStart = false}) async {
    if (_isDisabled) return;
    final isStart = ref.read(runTimeProvider) != null;
    if (forceStart && isStart) return;
    final newState = !isStart;
    _updateAction(() {
      _isDisabled = true;
      _requestedStart = newState;
      _operationError = null;
    });

    try {
      await globalState.appController.updateStatus(newState);
    } catch (e) {
      final message = redactDiagnosticText(e.formatError);
      commonPrint.log('updateStatus failed: $message');
      // The primary action used to fail silently: the optimistic toggle was
      // rolled back in `finally`, so the card simply snapped back with no
      // explanation. The sibling restart path already reports failures through
      // a snackbar, and this is the more important of the two — a user who
      // taps "connect" and sees nothing happen has no way to tell a failure
      // from a missed tap.
      if (mounted) {
        _updateAction(() => _operationError = message);
        context.showSnackBar(message);
      }
    } finally {
      if (mounted) {
        _updateAction(() {
          _isDisabled = false;
          _requestedStart = null;
        });
      }
    }
  }

  Future<void> _handleLongPress() async {
    final isStart = ref.read(runTimeProvider) != null;
    if (!isStart) return;

    final result = await globalState.showCommonDialog<bool>(
      child: CommonDialog(
        title: appLocalizations.restartCoreTitle,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(true);
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Text(appLocalizations.restartCoreDesc),
      ),
    );

    if (result == true) {
      // `showNotifier(success)` must only run after a successful restart; an
      // unhandled throw here would also leave the user with no feedback at all.
      try {
        await globalState.appController.restartCore();
        globalState.showNotifier(appLocalizations.success);
      } catch (e) {
        commonPrint.log(
          'restartCore failed: ${redactDiagnosticText(e.formatError)}',
        );
        if (!mounted) return;
        context.showSnackBar(redactDiagnosticText(e.formatError));
      }
    }
  }

  void _handleShowAddProfile() {
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: AddProfileView(context: context),
          title: appLocalizations.add,
        );
      },
    );
  }

  String? _operationError;

  void _showDetails() {
    // A probe normally prewarms this database. Only use the synchronous
    // fallback when the current result actually carries an IANA zone.
    final timezone = detectionState.state.value.ipInfo?.timezone;
    if (timezone?.contains('/') == true ||
        timezone == 'UTC' ||
        timezone == 'Etc/UTC') {
      ensureConnectionTimeZones();
    }
    showExtend(
      context,
      props: ConnectionDetails.sheetProps,
      builder: (_, type) => ConnectionDetails(
        type: type,
        actionUpdates: _actionUpdates,
        presentation: (ref) => connectionPresentation(
          ref,
          busy: _isDisabled,
          requestedStart: _requestedStart,
          error: _operationError,
        ),
        operationError: () => _operationError,
        onRestart: _handleRestartCore,
      ),
    );
  }

  void _refreshIp() => detectionState.manualRefresh();

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionTargetProvider, (_, next) {
      if (next != null && _operationError != null) {
        _updateAction(() => _operationError = null);
      }
    });
    final state = ref.watch(startButtonSelectorStateProvider);
    final target = ref.watch(connectionTargetProvider);
    final restarting = ref.watch(isRestartingCoreProvider);
    final suspended = ref.watch(isSmartStoppedProvider);
    final running = ref.watch(runTimeProvider.select((value) => value != null));
    final initializationFailed =
        !state.isInit && ref.watch(connectionOperationErrorProvider) != null;
    final busy =
        (!state.isInit && !initializationFailed) ||
        target != null ||
        _isDisabled ||
        restarting;
    final canPress = !busy && !suspended;
    final selection = connectionSelection(ref);
    final path = ref.watch(runtimeOutboundProvider);
    final runtimeDelay = ref.watch(runtimeDelayProvider);
    final runtimeDelayTesting = ref.watch(runtimeDelayTestingProvider);
    final useProbeDelay =
        !running || selection.mode == Mode.direct || selection.leaf == 'DIRECT';
    final canTest =
        !busy &&
        !suspended &&
        !_testingLatency &&
        path != null &&
        path.canProbe &&
        isDelayTestableProxy(path.proxy);
    final hero = connectionPresentation(
      ref,
      busy: _isDisabled,
      requestedStart: _requestedStart,
      error: _operationError,
    );
    final scheme = context.colorScheme;
    final material = FluxoraMaterial.of(context);
    final motion = FluxoraMotion.ofContext(context);
    final cancel =
        target == true || (restarting && state.isInit && target != false);
    final action = canPress
        ? (initializationFailed
              ? _retryInitialization
              : state.hasProfile
              ? _handleStart
              : _handleShowAddProfile)
        : null;
    return _HeroEntrance(
      child: LayoutBuilder(
        builder: (context, box) {
          final textScale = MediaQuery.textScalerOf(context);
          final largeText = textScale.scale(14) > 19;
          final compact = box.maxWidth < 320 || largeText;
          final padding = box.maxWidth < 320 ? 14.0 : FluxoraSpacing.lg;
          return FluxoraCard(
            key: const ValueKey('connection-card'),
            filled: !material.liquid,
            padding: EdgeInsets.zero,
            child: CustomPaint(
              painter: ConnectionGlass(scheme, material),
              child: animatedSizeForMotion(
                context,
                Padding(
                  padding: EdgeInsets.fromLTRB(padding, 12, padding, 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.l10n.connectionStatus,
                                  style: context.textTheme.labelMedium
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Semantics(
                                  liveRegion: true,
                                  child: Row(
                                    children: [
                                      ExcludeSemantics(
                                        child:
                                            hero.kind ==
                                                FluxoraStatusKind.disconnected
                                            ? Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: scheme.primary
                                                        .withValues(alpha: .72),
                                                    width: 2.5,
                                                  ),
                                                ),
                                              )
                                            : FluxoraStatus(
                                                status: hero.kind,
                                                showLabel: false,
                                                dotSize: 8,
                                              ),
                                      ),
                                      const SizedBox(width: FluxoraSpacing.sm),
                                      Expanded(
                                        child: AnimatedDefaultTextStyle(
                                          duration: motion.fast,
                                          style: context.textTheme.titleLarge!
                                              .copyWith(
                                                fontSize: 21,
                                                fontWeight: FontWeight.w700,
                                                color: scheme.onSurface,
                                              ),
                                          child: Text(
                                            hero.label,
                                            key: const ValueKey(
                                              'connection-status',
                                            ),
                                            maxLines: largeText ? null : 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: FluxoraSpacing.md),
                          RepaintBoundary(
                            child: _ConnectionPower(
                              busy: busy,
                              status: hero.kind,
                              tooltip: cancel
                                  ? context.l10n.cancel
                                  : initializationFailed
                                  ? context.l10n.retry
                                  : !state.hasProfile && state.isInit
                                  ? context.l10n.checkOrAddProfile
                                  : running
                                  ? context.l10n.stop
                                  : context.l10n.start,
                              icon: cancel
                                  ? Icons.close_rounded
                                  : initializationFailed
                                  ? Icons.refresh_rounded
                                  : !state.hasProfile && state.isInit
                                  ? Icons.add_rounded
                                  : Icons.power_settings_new_rounded,
                              onPressed: cancel
                                  ? () => globalState.appController
                                        .updateStatus(false)
                                        .catchError(
                                          (Object error) => globalState
                                              .showNotifier(error.formatError),
                                        )
                                  : action,
                              onLongPress: canPress && running
                                  ? _handleLongPress
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Tooltip(
                              message: selection.name,
                              child: InkWell(
                                key: const ValueKey('connection-node-picker'),
                                borderRadius: FluxoraRadius.smAll,
                                onTap: busy || !state.isInit
                                    ? null
                                    : !state.hasProfile
                                    ? _handleShowAddProfile
                                    : () => showNotificationSwitchCard(
                                        context,
                                        initialGroupName: path?.group,
                                        onStart: () =>
                                            _handleStart(forceStart: true),
                                      ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.dns_rounded,
                                        size: 18,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: FluxoraSpacing.sm),
                                      Expanded(
                                        child: EmojiText(
                                          selection.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.textTheme.bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (!compact) ...[
                            const SizedBox(width: FluxoraSpacing.sm),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    scheme.primary.withValues(alpha: .21),
                                    scheme.primary.withValues(alpha: .08),
                                  ],
                                ),
                                border: Border.all(
                                  color: scheme.primary.withValues(alpha: .18),
                                ),
                                borderRadius: BorderRadius.circular(
                                  FluxoraRadius.full,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.layers_outlined,
                                      size: 16,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      Intl.message(selection.mode.name),
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(color: scheme.primary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: context.l10n.switchProxy,
                            onPressed: busy
                                ? null
                                : !state.hasProfile
                                ? _handleShowAddProfile
                                : () => showNotificationSwitchCard(
                                    context,
                                    onStart: () =>
                                        _handleStart(forceStart: true),
                                  ),
                            icon: const Icon(
                              Icons.expand_more_rounded,
                              size: 18,
                            ),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        height: 1,
                        color: scheme.outlineVariant.withValues(alpha: .45),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: [
                            ValueListenableBuilder<NetworkDetectionState>(
                              valueListenable: detectionState.state,
                              builder: (context, detection, _) {
                                final delay = useProbeDelay
                                    ? detection.ipInfo?.probeDurationMs
                                    : runtimeDelay?.ms ??
                                          (runtimeDelayTesting ? 0 : null);
                                final tierDelay = useProbeDelay && delay == 0
                                    ? 1
                                    : delay;
                                final delayColor = FluxoraLatencyBadge.colorOf(
                                  context,
                                  FluxoraLatencyBadge.tierOf(tierDelay),
                                );
                                return Tooltip(
                                  message:
                                      '${context.l10n.delay} · ${context.l10n.startTest}',
                                  child: TextButton(
                                    key: const ValueKey('connection-latency'),
                                    onPressed: canTest ? _testLatency : null,
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      foregroundColor: delayColor,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.signal_cellular_alt_rounded,
                                          size: 16,
                                          color: delayColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          useProbeDelay
                                              ? connectionProbeDelayLabel(delay)
                                              : connectionDelayLabel(delay),
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(color: delayColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ConnectionIpLabel(onTap: _refreshIp),
                            ),
                            const SizedBox(width: 4),
                            TextButton.icon(
                              key: const ValueKey('connection-details'),
                              onPressed: _showDetails,
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                              ),
                              iconAlignment: IconAlignment.end,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              label: Text(context.l10n.details),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConnectionPower extends StatefulWidget {
  const _ConnectionPower({
    required this.status,
    required this.busy,
    required this.tooltip,
    required this.icon,
    this.onPressed,
    this.onLongPress,
  });
  final FluxoraStatusKind status;
  final bool busy;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  @override
  State<_ConnectionPower> createState() => _ConnectionPowerState();
}

class _ConnectionPowerState extends State<_ConnectionPower> {
  bool _pressed = false;
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final material = FluxoraMaterial.of(context);
    final motion = FluxoraMotion.ofContext(context);
    final dark = scheme.brightness == Brightness.dark;
    final accent = widget.status == FluxoraStatusKind.error
        ? (dark ? scheme.errorContainer : scheme.error)
        : Color.lerp(
            FluxoraColors.brandSeed,
            dark ? scheme.inversePrimary : scheme.primary,
            .3,
          )!;
    const foreground = Colors.white;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: widget.onPressed != null,
        label: widget.tooltip,
        child: AnimatedScale(
          scale: _pressed && !motion.reduceMotion ? .96 : 1,
          duration: motion.fast,
          child: AnimatedContainer(
            duration: motion.fast,
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary.withValues(alpha: .06),
                  scheme.primary.withValues(alpha: .25),
                ],
              ),
              border: Border.all(
                color: _focus
                    ? scheme.onSurface
                    : scheme.primary.withValues(alpha: _hover ? .7 : .24),
                width: _focus ? 2 : 1,
              ),
              boxShadow: material.blurEnabled
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: .24),
                        blurRadius: 16,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Ink(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: foreground.withValues(alpha: .62),
                    width: .8,
                  ),
                  gradient: RadialGradient(
                    center: const Alignment(0, -.28),
                    radius: .7,
                    colors: [
                      Color.lerp(accent, FluxoraColors.flowViolet, .25)!,
                      accent,
                      Color.lerp(accent, foreground, .48)!,
                    ],
                    stops: const [0, .58, 1],
                  ),
                ),
                child: InkResponse(
                  key: const ValueKey('connection-power'),
                  onTap: widget.onPressed,
                  onLongPress: widget.onLongPress,
                  onHighlightChanged: (value) =>
                      setState(() => _pressed = value),
                  onHover: (value) => setState(() => _hover = value),
                  onFocusChange: (value) => setState(() => _focus = value),
                  customBorder: const CircleBorder(),
                  containedInkWell: true,
                  child: ExcludeSemantics(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (material.blurEnabled)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    center: const Alignment(-.2, -1),
                                    radius: .9,
                                    colors: [
                                      foreground.withValues(alpha: .46),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Icon(
                          widget.icon,
                          size: 28,
                          color: foreground.withValues(
                            alpha: widget.onPressed == null && !widget.busy
                                ? .55
                                : 1,
                          ),
                        ),
                        if (widget.busy)
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: CircularProgressIndicator(
                                value:
                                    motion.reduceMotion ||
                                        material.style ==
                                            FluxoraSurfaceStyle.reduced
                                    ? .65
                                    : null,
                                strokeWidth: 1.5,
                                color: foreground.withValues(alpha: .7),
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
        ),
      ),
    );
  }
}
