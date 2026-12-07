import 'package:fluxora/common/diagnostic_redaction.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:synchronized/synchronized.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/quick_control.dart';

import 'common.dart';

Rect quickPanelBounds(Rect anchor, Rect workArea, Size size) {
  const inset = 8.0;
  final width = math.min(size.width, math.max(1.0, workArea.width - 2 * inset));
  final height = math.min(
    size.height,
    math.max(1.0, workArea.height - 2 * inset),
  );
  final left = (anchor.right - width).clamp(
    workArea.left + inset,
    workArea.right - width - inset,
  );
  final preferredTop = anchor.center.dy > workArea.center.dy
      ? anchor.top - height - inset
      : anchor.bottom + inset;
  final top = preferredTop.clamp(
    workArea.top + inset,
    workArea.bottom - height - inset,
  );
  return Rect.fromLTWH(left, top, width, height);
}

/// Reuses the existing Flutter window/engine only while the main window is
/// hidden. Its geometry is restored before any app route is opened. macOS and
/// Linux use the in-app panel: no unverified NSPanel/Wayland positioning.
class QuickControlWindow extends ChangeNotifier with WindowListener {
  QuickControlWindow({this.onForeground, this.onBackground});
  // Injectable application hooks let window tests avoid all real Core work.
  final Future<void> Function()? onForeground;
  final Future<void> Function()? onBackground;
  final _lock = Lock();
  Rect? _savedBounds;
  bool _savedPinned = false;
  bool _savedMaximized = false;
  bool _active = false;
  bool _transitioning = false;
  bool get active => _active;
  bool get ownsGeometry => _active || _transitioning || _savedBounds != null;

  Future<bool> toggle() => _lock.synchronized(() async {
    if (!system.isWindows) return false;
    if (_active) {
      await _dismiss();
      return true;
    }
    if (_savedBounds != null) {
      await _dismiss();
      if (_savedBounds != null) return false;
    }
    if ((await windowManager.isVisible() &&
            !await windowManager.isMinimized()) ||
        await windowManager.isFullScreen()) {
      return false;
    }
    try {
      final anchor = await trayManager.getBounds();
      if (anchor == null || anchor.isEmpty) return false;
      final displays = await screenRetriever.getAllDisplays();
      // The installed plugins use window-relative logical coordinates. Mixed
      // monitor scaling cannot safely anchor a shared window; use app fallback.
      if (displays.map((d) => d.scaleFactor).toSet().length > 1) return false;
      final areas = displays
          .where((d) => d.visiblePosition != null)
          .map((d) => d.visiblePosition! & (d.visibleSize ?? d.size))
          .toList();
      if (areas.isEmpty) return false;
      final area = areas
          .where((r) => r.inflate(80).contains(anchor.center))
          .firstOrNull;
      if (area == null || area.width < 336 || area.height < 400) return false;
      final bounds = await windowManager.getBounds();
      final pinned = await windowManager.isAlwaysOnTop();
      final maximized = await windowManager.isMaximized();
      _savedBounds = bounds;
      _savedPinned = pinned;
      _savedMaximized = maximized;
      _transitioning = true;
      if (_savedMaximized) await windowManager.unmaximize();
      if (await windowManager.isMinimized()) await windowManager.restore();
      _active = true;
      notifyListeners();
      windowManager.addListener(this);
      await windowManager.setMinimumSize(const Size(320, 360));
      await windowManager.setBounds(
        quickPanelBounds(anchor, area, const Size(400, 660)),
      );
      await windowManager.setAlwaysOnTop(true);
      await windowManager.setSkipTaskbar(true);
      if (onForeground == null) {
        globalState.handleForeground();
        render?.resume();
      }
      await windowManager.show();
      await windowManager.focus();
      if (onForeground != null) {
        await onForeground!();
      } else {
        await globalState.resumeForegroundUpdates();
      }
      return true;
    } catch (error) {
      commonPrint.log(
        'Quick control window: ${redactDiagnosticText(error.toString())}',
      );
      try {
        await _dismiss();
      } catch (restoreError) {
        commonPrint.log(
          'Quick control restore: ${redactDiagnosticText(restoreError.toString())}',
        );
      }
      return false;
    } finally {
      _transitioning = false;
    }
  });

  Future<void> dismiss() => _lock.synchronized(_dismiss);

  Future<void> _dismiss() async {
    if (_savedBounds == null) return;
    _transitioning = true;
    windowManager.removeListener(this);
    var restored = true;
    Future<void> restore(Future<void> Function() operation) async {
      try {
        await operation();
      } catch (error) {
        restored = false;
        commonPrint.log(
          'Quick control restore: ${redactDiagnosticText(error.toString())}',
        );
      }
    }

    try {
      // A refused native operation must not skip the remaining restoration.
      // Keep the snapshot until all geometry operations acknowledge it.
      await restore(windowManager.hide);
      await restore(() => windowManager.setAlwaysOnTop(_savedPinned));
      await restore(() => windowManager.setBounds(_savedBounds!));
      await restore(() => windowManager.setMinimumSize(const Size(372, 492)));
      if (_savedMaximized) await restore(windowManager.maximize);
      if (_active) {
        await restore(onBackground ?? globalState.handleBackground);
      }
    } finally {
      if (restored) _savedBounds = null;
      _active = false;
      notifyListeners();
      _transitioning = false;
    }
  }

  @override
  void onWindowBlur() {
    if (_active && !_transitioning) {
      unawaited(
        dismiss().catchError((Object error) {
          commonPrint.log(
            'Quick control dismiss: ${redactDiagnosticText(error.toString())}',
          );
        }),
      );
    }
  }
}

final quickControlWindow = QuickControlWindow();

class QuickControlWindowHost extends StatelessWidget {
  const QuickControlWindowHost({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: quickControlWindow,
    builder: (context, _) => Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: quickControlWindow.active,
          child: TickerMode(enabled: !quickControlWindow.active, child: child),
        ),
        if (quickControlWindow.active)
          Material(
            color: Theme.of(context).colorScheme.surface,
            child: QuickControlPanel(
              onClose: () => unawaited(quickControlWindow.dismiss()),
            ),
          ),
      ],
    ),
  );
}
