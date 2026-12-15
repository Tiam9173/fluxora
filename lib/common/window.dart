import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:fluxora/common/common.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:synchronized/synchronized.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class Window {
  Future<void> init() async {
    final props = globalState.config.windowProps;
    if (system.isWindows) {
      protocol.register('clash');
      protocol.register('clashmeta');
      protocol.register('fluxora');
    }
    await windowManager.ensureInitialized();
    const minimumSize = Size(372, 492);
    WindowOptions windowOptions = WindowOptions(
      size: Size(props.width, math.max(props.height, minimumSize.height)),
      minimumSize: minimumSize,
    );
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setAlwaysOnTop(props.isPinned);
    if (!system.isMacOS) {
      final left = props.left;
      final top = props.top;
      if (left == null || top == null || (left == 0 && top == 0)) {
        await windowManager.setAlignment(Alignment.center);
      } else {
        bool isPositionValid = false;
        try {
          final displays = await screenRetriever.getAllDisplays();
          isPositionValid = displays.any((display) {
            final pos = display.visiblePosition;
            final size = display.visibleSize ?? display.size;
            if (pos == null) return false;
            return Rect.fromLTWH(
              pos.dx,
              pos.dy,
              size.width,
              size.height,
            ).contains(Offset(left, top));
          });
        } catch (_) {}
        if (isPositionValid) {
          await windowManager.setPosition(Offset(left, top));
        } else {
          await windowManager.setAlignment(Alignment.center);
        }
      }
    }
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setPreventClose(true);
    });
  }

  void updateMacOSBrightness(Brightness brightness) {}

  final _visibility = Lock();

  int _showRevision = 0;

  Future<void> show() {
    _showRevision++;
    return _visibility.synchronized(() async {
      globalState.handleForeground();
      render?.resume();
      await windowManager.show();
      await windowManager.focus();
      if (!system.isMacOS) {
        await windowManager.setSkipTaskbar(false);
      }
      unawaited(
        Future<void>(() async {
          await globalState.resumeForegroundUpdates();
          await globalState.appController.syncWakelockIfNeeded();
        }).catchError((Object error) {
          commonPrint.log('Window foreground refresh failed: $error');
        }),
      );
    });
  }

  Future<bool> get isVisible async {
    return await windowManager.isVisible();
  }

  Future<bool> get isMinimized async {
    return await windowManager.isMinimized();
  }

  Future<void> close() async {
    try {
      await trayManager.destroy();
      commonPrint.log('The tray icon has been destroyed.');
    } catch (e) {
      commonPrint.log('Failed to destroy the tray icon: $e');
    }

    exit(0);
  }

  Future<void> hide({Future<void> Function()? beforeHide}) async {
    final revision = _showRevision;
    if (beforeHide != null) await beforeHide();
    await _visibility.synchronized(() async {
      // A newer tray click takes precedence over a pending preference write.
      if (revision != _showRevision) return;
      await windowManager.hide();
      if (!system.isMacOS) {
        await windowManager.setSkipTaskbar(true);
      }
      await globalState.handleBackground();
    });
  }
}

final window = system.isDesktop ? Window() : null;
