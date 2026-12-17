import 'dart:async';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/connection/connections.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectionsCount extends ConsumerStatefulWidget {
  const ConnectionsCount({super.key});

  @override
  ConsumerState<ConnectionsCount> createState() => _ConnectionsCountState();
}

class _ConnectionsCountState extends ConsumerState<ConnectionsCount> {
  int _count = 0;
  late final VoidCallback _tickListener;
  ProviderSubscription<bool>? _runtimeSubscription;
  bool _isCoreRunning = false;
  bool _isPolling = false;
  bool _isUpdating = false;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _tickListener = _updateConnections;
    _isCoreRunning = ref.read(runTimeProvider) != null;
    _runtimeSubscription = ref.listenManual<bool>(
      runTimeProvider.select((value) => value != null),
      (_, isRunning) => _setCoreRunning(isRunning),
    );
    if (_isCoreRunning) _startPolling();
  }

  @override
  void dispose() {
    _runtimeSubscription?.close();
    if (_isPolling) {
      dashboardRefreshManager.tick2s.removeListener(_tickListener);
    }
    super.dispose();
  }

  void _setCoreRunning(bool isRunning) {
    if (_isCoreRunning == isRunning) return;
    _requestGeneration++;
    _isCoreRunning = isRunning;
    if (isRunning) {
      _startPolling();
      return;
    }
    if (_isPolling) {
      dashboardRefreshManager.tick2s.removeListener(_tickListener);
      _isPolling = false;
    }
    if (mounted && _count != 0) {
      setState(() => _count = 0);
    }
  }

  void _startPolling() {
    if (!mounted || _isPolling || !_isCoreRunning) return;
    _isPolling = true;
    dashboardRefreshManager.tick2s.addListener(_tickListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isCoreRunning) unawaited(_updateConnections());
    });
  }

  Future<void> _updateConnections() async {
    if (!mounted || !_isCoreRunning || !TickerMode.valuesOf(context).enabled) {
      return;
    }
    if (_isUpdating) return;
    _isUpdating = true;
    final generation = _requestGeneration;

    try {
      final count = await clashCore.getConnectionCount();
      if (mounted &&
          _isCoreRunning &&
          generation == _requestGeneration &&
          _count != count) {
        setState(() {
          _count = count;
        });
      }
    } catch (e) {
      // Ignore error, keep current value
    } finally {
      _isUpdating = false;
      if (mounted && _isCoreRunning && generation != _requestGeneration) {
        unawaited(_updateConnections());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        info: Info(iconData: Icons.ballot, label: context.l10n.connection),
        onTap: () {
          showExtend(
            context,
            builder: (_, type) {
              return const ConnectionsView(respectCurrentPage: false);
            },
          );
        },
        child: Padding(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // Monospaced so the figure does not jitter while it ticks.
                Text(
                  '$_count',
                  style: FluxoraTypography.numericTitle.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: FluxoraSpacing.xs),
                Text(
                  context.l10n.connections,
                  style: FluxoraTypography.label.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
