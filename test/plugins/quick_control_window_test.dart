import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/quick_control_window.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const windowChannel = MethodChannel('window_manager');
  const trayChannel = MethodChannel('tray_manager');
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
        case 'hide':
          visible = false;
      }
      return null;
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
    for (final channel in [windowChannel, trayChannel, screenChannel]) {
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
        expect(await panel.toggle(), isTrue);
        expect(panel.active, isFalse);
        expect(bounds, {'x': 100, 'y': 80, 'width': 1000, 'height': 720});
      }
      expect(foreground, 100);
      expect(background, 100);
      expect(panel.ownsGeometry, isFalse);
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
}
