import 'dart:async';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_status_dialog.dart';

class MemoryInfo extends ConsumerStatefulWidget {
  const MemoryInfo({super.key});

  @override
  ConsumerState<MemoryInfo> createState() => _MemoryInfoState();
}

class _MemoryInfoState extends ConsumerState<MemoryInfo> {
  late final VoidCallback _tickListener;
  // Cache last memory value to avoid showing 0 on rebuild
  static TrafficValue _lastMemoryValue = TrafficValue(value: 0);
  TrafficValue _memoryValue = _lastMemoryValue;
  Timer? _initTimer;
  ProviderSubscription<bool>? _runtimeSubscription;
  bool _isCoreRunning = false;
  bool _isPolling = false;
  int _requestGeneration = 0;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _tickListener = _updateMemory;
    _isCoreRunning = ref.read(runTimeProvider) != null;
    _runtimeSubscription = ref.listenManual<bool>(
      runTimeProvider.select((value) => value != null),
      (_, isRunning) => _setCoreRunning(isRunning),
    );
    if (_isCoreRunning) _startPolling();
  }

  int _initialAttempts = 0;

  Future<void> _retryUpdateMemory() async {
    if (!mounted) return;
    if (!_isCoreRunning) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    await _updateMemory();
    if (!mounted ||
        !_isCoreRunning ||
        _memoryValue.value > 0 ||
        ++_initialAttempts >= 5) {
      return;
    }
    _initTimer = Timer(const Duration(milliseconds: 500), _retryUpdateMemory);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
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
      _initialAttempts = 0;
      _startPolling();
      return;
    }
    _initTimer?.cancel();
    _initTimer = null;
    if (_isPolling) {
      dashboardRefreshManager.tick2s.removeListener(_tickListener);
      _isPolling = false;
    }
  }

  void _startPolling() {
    if (!mounted || _isPolling || !_isCoreRunning) return;
    _isPolling = true;
    dashboardRefreshManager.tick2s.addListener(_tickListener);
    // Get immediately on first open, otherwise delay 1000ms.
    _initTimer = Timer(
      _lastMemoryValue.value == 0
          ? Duration.zero
          : const Duration(milliseconds: 1000),
      _lastMemoryValue.value == 0 ? _retryUpdateMemory : _updateMemory,
    );
  }

  Future<void> _updateMemory() async {
    if (!mounted) return;
    if (!_isCoreRunning) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    if (_isUpdating) return;
    _isUpdating = true;
    final generation = _requestGeneration;

    try {
      final memoryValue = await clashCore.getMemory();
      // Update only if valid (non-zero)
      if (memoryValue > 0) {
        final adjustedValue = memoryValue;

        if (mounted && _isCoreRunning && generation == _requestGeneration) {
          setState(() {
            _memoryValue = TrafficValue(value: adjustedValue);
            _lastMemoryValue = _memoryValue; // Cache latest valid value
          });
        }
      }
      // If 0, keep last valid value
    } catch (e) {
      // Ignore error, keep current value
    } finally {
      _isUpdating = false;
    }
  }

  Future<void> _showMemoryInfoDialog(BuildContext context) async {
    await globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: appLocalizations.memoryInfo,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Text(appLocalizations.memoryInfoDesc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(1),
      child: CommonCard(
        onPressed: () => showCoreStatusDialog(context),
        onLongPress: () async {
          // Show confirmation dialog
          final result = await globalState.showCommonDialog<bool>(
            child: CommonDialog(
              title: context.l10n.forceGCTitle,
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop(false);
                  },
                  child: Text(context.l10n.cancel),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop(true);
                  },
                  child: Text(context.l10n.confirm),
                ),
              ],
              child: Text(context.l10n.forceGCDesc),
            ),
          );

          // Execute force GC after user confirms
          if (result == true) {
            await clashCore.requestGc(forceFreeOSMemory: true);
            if (context.mounted) globalState.showNotifier(context.l10n.success);
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: globalState.measure.titleMediumHeight + 16,
              padding: baseInfoEdgeInsets.copyWith(bottom: 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  const SectionIcon(Icons.memory_rounded, size: 24),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child: TooltipText(
                      text: Text(
                        context.l10n.memoryInfo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  AspectRatio(
                    aspectRatio: 1,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showMemoryInfoDialog(context),
                      icon: Icon(
                        size: 16.ap,
                        Icons.info_outline,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: baseInfoEdgeInsets.copyWith(top: 0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: globalState.measure.bodyMediumHeight + 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          _memoryValue.showValue,
                          style: context.textTheme.bodyMedium?.toLight
                              .adjustSize(1),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _memoryValue.showUnit,
                          style: context.textTheme.bodyMedium?.toLight
                              .adjustSize(1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
