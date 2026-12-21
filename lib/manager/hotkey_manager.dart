import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

final failedHotKeysProvider = StateProvider<Set<HotAction>>((ref) => const {});

class HotKeyManager extends ConsumerStatefulWidget {
  final Widget child;

  const HotKeyManager({super.key, required this.child});

  @override
  ConsumerState<HotKeyManager> createState() => _HotKeyManagerState();
}

class _HotKeyManagerState extends ConsumerState<HotKeyManager> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(hotKeyActionsProvider, (prev, next) {
      if (!hotKeyActionListEquality.equals(prev, next)) {
        final revision = ++_revision;
        _pending = _pending.then((_) => _updateHotKeys(next, revision));
      }
    }, fireImmediately: true);
  }

  Future<void> _handleHotKeyAction(HotAction action) async {
    switch (action) {
      case HotAction.mode:
        globalState.appController.updateMode();
      case HotAction.start:
        globalState.appController.updateStart();
      case HotAction.view:
        globalState.appController.updateVisible();
      case HotAction.proxy:
        globalState.appController.updateSystemProxy();
      case HotAction.tun:
        globalState.appController.updateTun();
    }
  }

  // Registration is process-wide. Serialize teardown and rebind, even if
  // the manager itself is replaced while native registration is pending.
  static Future<void> _pending = Future.value();
  int _revision = 0;

  Future<void> _updateHotKeys(List<HotKeyAction> actions, int revision) async {
    bool current() => mounted && revision == _revision;
    if (!current()) return;
    final active = actions.where(
      (a) =>
          a.key != null &&
          a.modifiers.isNotEmpty &&
          (a.action != HotAction.proxy || system.canSetSystemProxy),
    );
    final failed = <HotAction>{};
    try {
      await hotKeyManager.unregisterAll();
      for (final entry in active) {
        if (!current()) return;
        try {
          final hotKey = HotKey(
            key: PhysicalKeyboardKey(entry.key!),
            modifiers: entry.modifiers
                .map((m) => m.toHotKeyModifier())
                .toList(),
          );
          await hotKeyManager.register(
            hotKey,
            keyDownHandler: (_) {
              if (current()) unawaited(_handleHotKeyAction(entry.action));
            },
          );
        } catch (_) {
          failed.add(entry.action);
        }
      }
    } catch (_) {
      failed.addAll(active.map((e) => e.action));
    }
    if (current()) ref.read(failedHotKeysProvider.notifier).state = failed;
  }

  @override
  void dispose() {
    _pending = _pending.then((_) async {
      try {
        await hotKeyManager.unregisterAll();
      } catch (_) {
        commonPrint.log('Shortcut teardown unavailable');
      }
    });
    super.dispose();
  }

  Shortcuts _buildShortcuts(Widget child) {
    return Shortcuts(
      shortcuts: {
        if (!system.isMacOS)
          utils.controlSingleActivator(LogicalKeyboardKey.keyW):
              CloseWindowIntent(),
      },
      child: Actions(
        actions: {
          CloseWindowIntent: CallbackAction<CloseWindowIntent>(
            onInvoke: (_) => globalState.appController.handleBackOrExit(),
          ),
          DoNothingIntent: CallbackAction<DoNothingIntent>(
            onInvoke: (_) => null,
          ),
        },
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildShortcuts(widget.child);
  }
}
