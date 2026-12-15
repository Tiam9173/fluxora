import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/quick_control_window.dart';
import '../support/quick_control_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const windowChannel = MethodChannel('window_manager');
  const nativeChannel = MethodChannel('fluxora/quick_control_window');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late QuickControlWindow panel;
  late List<MethodCall> calls;
  late List<String> mainCalls;
  late int foreground;
  late int background;
  late List<double>? placement;
  late int id;
  late bool failShow;
  late bool failHide;

  setUp(() {
    System.platformOverride = 'windows';
    calls = [];
    mainCalls = [];
    foreground = 0;
    background = 0;
    failShow = failHide = false;
    placement = quickControlPlacement;
    id = 17;
    panel =
        QuickControlWindow(
            onForeground: () async {
              foreground++;
            },
            onBackground: () async {
              background++;
            },
          )
          ..testView = QuickControlTestView(
            TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!,
          );
    messenger.setMockMethodCallHandler(windowChannel, (call) async {
      mainCalls.add(call.method);
      return null;
    });
    messenger.setMockMethodCallHandler(nativeChannel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'placement' => placement,
        'show' when failShow => throw PlatformException(code: 'panel-window'),
        'show' => id,
        'hide' => !failHide,
        _ => throw MissingPluginException(),
      };
    });
  });

  tearDown(() async {
    failHide = false;
    await panel.dismiss();
    panel.dispose();
    messenger.setMockMethodCallHandler(windowChannel, null);
    messenger.setMockMethodCallHandler(nativeChannel, null);
    System.platformOverride = null;
    expect(
      mainCalls,
      isEmpty,
      reason: 'the panel never mutates the main window',
    );
  });

  test('100 open/close cycles do not touch the main HWND or taskbar', () async {
    for (var i = 0; i < 100; i++) {
      expect(await panel.toggle(), isTrue);
      expect(panel.view, same(panel.testView));
      expect(await panel.toggle(), isTrue);
      expect(panel.active, isFalse);
    }
    expect(foreground, 100);
    expect(background, 100);
    expect(calls.where((c) => c.method == 'hide'), hasLength(100));
  });

  test('switching pages reuses the view and close clears its routes', () async {
    expect(await panel.open(QuickControlPage.settings), isTrue);
    expect(panel.page, QuickControlPage.settings);
    expect(await panel.open(QuickControlPage.diagnostics), isTrue);
    expect(panel.page, QuickControlPage.diagnostics);
    expect(calls.where((c) => c.method == 'show'), hasLength(1));
    expect(background, 0);
    await panel.dismiss();
    expect(panel.page, QuickControlPage.home);
  });

  test(
    'placement uses the tray monitor scale and signed physical coordinates',
    () async {
      placement = [1.5, -100, 780, -80, 800, -1280, 0, 0, 780];
      expect(await panel.toggle(), isTrue);
      expect(calls.last.arguments, containsPair('x', -720));
      expect(calls.last.arguments, containsPair('width', 600));
      expect(calls.last.arguments, containsPair('height', 990));
      expect(calls.last.arguments, containsPair('y', 168));
    },
  );

  test(
    'unusable placement or native failure leaves the main window intact',
    () async {
      placement = null;
      expect(await panel.toggle(), isFalse);
      placement = quickControlPlacement;
      failShow = true;
      expect(await panel.toggle(), isFalse);
      expect(panel.active, isFalse);
      failShow = false;
      expect(await panel.toggle(), isTrue);
    },
  );

  test('a native response can never mount the primary view twice', () async {
    id = TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .implicitView!
        .viewId;
    expect(await panel.toggle(), isFalse);
    expect(panel.active, isFalse);
    expect(calls.last.method, 'hide');
    expect(foreground, 0);
  });

  testWidgets(
    'a missing secondary view times out and closes the empty native window',
    (tester) async {
      id = 117;
      final open = panel.toggle();
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(await open, isFalse);
      expect(panel.active, isFalse);
      expect(calls.last.method, 'hide');
    },
  );

  test('failed hide retains the controller for retry', () async {
    expect(await panel.toggle(), isTrue);
    failHide = true;
    await expectLater(panel.dismiss(), throwsStateError);
    expect(panel.active, isTrue);
    expect(background, 0);
    failHide = false;
    await panel.dismiss();
    expect(panel.active, isFalse);
    expect(background, 1);
  });

  test(
    'Linux and macOS use native placement without borrowing the main window',
    () async {
      for (final platform in ['linux', 'macos']) {
        System.platformOverride = platform;
        expect(await panel.toggle(), isTrue);
        expect(calls.single.method, 'show');
        await panel.dismiss();
        calls.clear();
      }
    },
  );

  test(
    'opening does not wait for a slow Core refresh and rapid clicks coalesce',
    () async {
      final refresh = Completer<void>();
      final slow = QuickControlWindow(
        onForeground: () => refresh.future,
        onBackground: () async {},
      )..testView = panel.testView;
      final openings = List.generate(8, (_) => slow.toggle());
      expect(await Future.wait(openings), everyElement(isTrue));
      expect(calls.where((c) => c.method == 'show'), hasLength(1));
      await slow.dismiss().timeout(const Duration(seconds: 1));
      expect(slow.active, isFalse);
      refresh.complete();
      slow.dispose();
    },
  );
}
