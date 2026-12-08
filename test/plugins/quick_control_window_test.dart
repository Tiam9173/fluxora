import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:window_manager/window_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const windowChannel = MethodChannel('window_manager');
  const trayChannel = MethodChannel('tray_manager');
  const nativeChannel = MethodChannel('fluxora/quick_control_window');
  const screenChannel = MethodChannel(
    'dev.leanflutter.plugins/screen_retriever',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late Map<String, double> bounds;
  late bool visible;
  late bool mixedDpi;
  late bool missingAnchor;
  late bool failResize;
  late bool failPin;
  late bool failClip;
  late bool resizable;
  late bool skipTaskbar;
  late bool focused;
  late double radius;
  late QuickControlWindow panel;
  var foreground = 0;
  var background = 0;
  setUp(() {
    System.platformOverride = 'windows';
    calls = [];
    bounds = {'x': 100, 'y': 80, 'width': 1000, 'height': 720};
    visible = false;
    mixedDpi = false;
    missingAnchor = false;
    failResize = false;
    failPin = false;
    failClip = false;
    resizable = true;
    skipTaskbar = true;
    focused = false;
    radius = 0;
    foreground = background = 0;
    panel = QuickControlWindow(
      onForeground: () async {
        foreground++;
      },
      onBackground: () async {
        background++;
      },
    );
    messenger.setMockMethodCallHandler(windowChannel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'isFocused':
          return focused;
        case 'focus':
          focused = true;
        case 'setSkipTaskbar':
          skipTaskbar = call.arguments['isSkipTaskbar'] as bool;
        case 'isResizable':
          return resizable;
        case 'setResizable':
          resizable = call.arguments['isResizable'] as bool;
        case 'setAlwaysOnTop':
          if (failPin) {
            failPin = false;
            throw PlatformException(code: 'pin-refused');
          }
        case 'isVisible':
          return visible;
        case 'isMinimized':
        case 'isFullScreen':
        case 'isMaximized':
        case 'isAlwaysOnTop':
          return false;
        case 'getBounds':
          return bounds;
        case 'setBounds':
          if (failResize) {
            failResize = false;
            throw PlatformException(code: 'resize-refused');
          }
          bounds = {
            for (final key in ['x', 'y', 'width', 'height'])
              key: (call.arguments[key] as num).toDouble(),
          };
        case 'show':
          visible = true;
          skipTaskbar = false;
        case 'hide':
          visible = false;
          focused = false;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(nativeChannel, (call) async {
      calls.add(call);
      if (failClip) {
        failClip = false;
        throw PlatformException(code: 'panel-region');
      }
      radius = call.arguments as double;
      return true;
    });
    messenger.setMockMethodCallHandler(
      trayChannel,
      (call) async => missingAnchor
          ? null
          : {'x': 1800.0, 'y': 1042.0, 'width': 24.0, 'height': 24.0},
    );
    messenger.setMockMethodCallHandler(
      screenChannel,
      (call) async => {
        'displays': [
          {
            'id': 'main',
            'size': {'width': 1920.0, 'height': 1080.0},
            'visiblePosition': {'dx': 0.0, 'dy': 0.0},
            'visibleSize': {'width': 1920.0, 'height': 1040.0},
            'scaleFactor': 1,
          },
          if (mixedDpi)
            {
              'id': 'other',
              'size': {'width': 1440.0, 'height': 900.0},
              'scaleFactor': 2,
            },
        ],
      },
    );
  });
  tearDown(() async {
    await panel.dismiss();
    panel.dispose();
    for (final channel in [
      windowChannel,
      trayChannel,
      screenChannel,
      nativeChannel,
    ]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
    System.platformOverride = null;
  });
  test(
    '100 openings restore original bounds and balance foreground hooks',
    () async {
      for (var i = 0; i < 100; i++) {
        expect(await panel.toggle(), isTrue);
        expect(panel.active, isTrue);
        expect(bounds['width'], 400);
        expect(resizable, isFalse);
        expect(radius, FluxoraRadius.dialog);
        expect(skipTaskbar, isTrue);
        expect(await panel.toggle(), isTrue);
        expect(panel.active, isFalse);
        expect(resizable, isTrue);
        expect(radius, 0);
        expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
      }
      expect(foreground, 100);
      expect(background, 100);
      expect(panel.ownsGeometry, isFalse);
    },
  );
  test(
    'opening a tray detail reuses the floating window without restoring the app',
    () async {
      expect(await panel.open(QuickControlPage.settings), isTrue);
      expect(panel.page, QuickControlPage.settings);
      final shows = calls.where((c) => c.method == 'show').length;
      expect(await panel.open(QuickControlPage.diagnostics), isTrue);
      expect(panel.page, QuickControlPage.diagnostics);
      expect(calls.where((c) => c.method == 'show').length, shows);
      expect(background, 0);
      panel.showPage(QuickControlPage.home);
      expect(panel.page, QuickControlPage.home);
      await panel.dismiss();
      expect(panel.page, QuickControlPage.home);
      expect(radius, 0);
    },
  );
  test('visible app, mixed DPI and missing anchor use app fallback', () async {
    visible = true;
    expect(await panel.toggle(), isFalse);
    visible = false;
    mixedDpi = true;
    expect(await panel.toggle(), isFalse);
    mixedDpi = false;
    missingAnchor = true;
    expect(await panel.toggle(), isFalse);
    expect(calls.where((c) => c.method == 'setBounds'), isEmpty);
  });
  test('failed placement restores geometry and allows recovery', () async {
    failResize = true;
    expect(await panel.toggle(), isFalse);
    expect(panel.active, isFalse);
    expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
    expect(await panel.toggle(), isTrue);
  });
  test('failed native clipping restores a reusable main window', () async {
    failClip = true;
    expect(await panel.toggle(), isFalse);
    expect(panel.active, isFalse);
    expect(panel.ownsGeometry, isFalse);
    expect(radius, 0);
    expect(resizable, isTrue);
    expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
    expect(await panel.toggle(), isTrue);
  });
  test(
    'one restore failure still restores bounds and retains retry state',
    () async {
      expect(await panel.toggle(), isTrue);
      failPin = true;
      await panel.dismiss();
      expect(panel.active, isFalse);
      expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
      expect(background, 1);
      expect(panel.ownsGeometry, isTrue);
      await panel.dismiss();
      expect(panel.ownsGeometry, isFalse);
      expect(background, 1);
    },
  );
  test('macOS and Linux never call unsupported popup placement', () async {
    for (final platform in ['macos', 'linux']) {
      System.platformOverride = platform;
      expect(await panel.toggle(), isFalse);
    }
    expect(calls, isEmpty);
  });
  test(
    'a stalled foreground refresh cannot lock tray or application entry',
    () async {
      panel.dispose();
      final refresh = Completer<void>();
      panel = QuickControlWindow(
        onForeground: () => refresh.future,
        onBackground: () async {},
      );
      final opening = panel.toggle();
      var opened = false;
      unawaited(opening.then((value) => opened = value));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final closing = panel.dismiss();
      var closed = false;
      unawaited(closing.then((_) => closed = true));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final responsive = opened && closed;
      // Release the fake read even on failure, so test teardown cannot hang.
      refresh.complete();
      await opening;
      await closing;
      expect(
        responsive,
        isTrue,
        reason: 'visibility changes must not wait for Core traffic requests',
      );
    },
  );
  test(
    'rapid clicks and late blur cannot hide an explicitly opened app',
    () async {
      Future<void> showApp() => panel.showApplication(() async {
        await windowManager.show();
        await windowManager.focus();
        await windowManager.setSkipTaskbar(false);
      });
      for (var i = 0; i < 20; i++) {
        await windowManager.hide();
        final openings = List.generate(8, (_) => panel.toggle());
        await Future.wait(openings);
        expect(panel.active, isTrue);
        expect(skipTaskbar, isTrue);
        // A queued stale blur from tray activation must yield to a main-window request.
        focused = false;
        panel.onWindowBlur();
        await showApp();
        panel.onWindowBlur();
        await Future<void>.delayed(Duration.zero);
        expect(panel.active, isFalse);
        expect(panel.ownsGeometry, isFalse);
        expect(visible, isTrue);
        expect(skipTaskbar, isFalse);
        expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
      }
    },
  );
}
