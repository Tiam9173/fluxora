import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/manager/tray_manager.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';

class _Controller extends RecordingAppController {
  _Controller(super.context, super.ref);

  @override
  Future<void> updateTray([
    bool focus = false,
    bool silent = false,
    bool force = false,
  ]) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final blurFirst in [false, true]) {
    testWidgets(
      'tray menu waits for popup dismissal and coalesces clicks blur=$blurFirst',
      (tester) async {
        System.platformOverride = 'windows';
        final messenger = tester.binding.defaultBinaryMessenger;
        const windowChannel = MethodChannel('window_manager');
        const trayChannel = MethodChannel('tray_manager');
        const screenChannel = MethodChannel(
          'dev.leanflutter.plugins/screen_retriever',
        );
        const panelChannel = MethodChannel('fluxora/quick_control_window');
        const originalBounds = {
          'x': 100.0,
          'y': 80.0,
          'width': 1000.0,
          'height': 720.0,
        };
        var bounds = originalBounds;
        var visible = false;
        var focused = false;
        final calls = <String>[];
        Completer<void>? hideGate;
        final menuGate = Completer<void>();
        final menus = <({bool visible, bool panelActive, Map bounds})>[];
        messenger.setMockMethodCallHandler(windowChannel, (call) async {
          calls.add(call.method);
          switch (call.method) {
            case 'isVisible':
              return visible;
            case 'isFocused':
              return focused;
            case 'isResizable':
              return true;
            case 'isMinimized':
            case 'isMaximized':
            case 'isFullScreen':
            case 'isAlwaysOnTop':
              return false;
            case 'getBounds':
              return bounds;
            case 'setBounds':
              bounds = {
                for (final key in originalBounds.keys)
                  key: (call.arguments[key] as num).toDouble(),
              };
            case 'show':
              visible = true;
            case 'focus':
              focused = true;
            case 'hide':
              await hideGate?.future;
              visible = focused = false;
          }
          return null;
        });
        messenger.setMockMethodCallHandler(panelChannel, (_) async => true);
        messenger.setMockMethodCallHandler(trayChannel, (call) async {
          if (call.method == 'getBounds') {
            return {'x': 1800.0, 'y': 1042.0, 'width': 24.0, 'height': 24.0};
          }
          if (call.method == 'popUpContextMenu') {
            calls.add('menu');
            menus.add((
              visible: visible,
              panelActive: quickControlWindow.active,
              bounds: Map.of(bounds),
            ));
            await menuGate.future;
          }
          return null;
        });
        messenger.setMockMethodCallHandler(
          screenChannel,
          (_) async => {
            'displays': [
              {
                'id': 'main',
                'size': {'width': 1920.0, 'height': 1080.0},
                'visiblePosition': {'dx': 0.0, 'dy': 0.0},
                'visibleSize': {'width': 1920.0, 'height': 1040.0},
                'scaleFactor': 1,
              },
            ],
          },
        );
        addTearDown(() async {
          if (hideGate != null && !hideGate.isCompleted) hideGate.complete();
          if (!menuGate.isCompleted) menuGate.complete();
          await quickControlWindow.dismiss();
          globalState.handleForeground();
          render?.resume();
          dashboardRefreshManager.stop();
          globalState.stopUpdateTasks();
          for (final channel in [
            windowChannel,
            trayChannel,
            screenChannel,
            panelChannel,
          ]) {
            messenger.setMockMethodCallHandler(channel, null);
          }
          System.platformOverride = null;
        });
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  globalState.appController = _Controller(context, ref);
                  return const TrayManager(child: SizedBox());
                },
              ),
            ),
          ),
        );
        expect(await quickControlWindow.toggle(), isTrue);
        expect(visible, isTrue);
        calls.clear();
        hideGate = Completer<void>();
        if (blurFirst) {
          focused = false;
          quickControlWindow.onWindowBlur();
        }
        Future<void> rightClick() async {
          final done = Completer<void>();
          messenger.handlePlatformMessage(
            trayChannel.name,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('onTrayIconRightMouseDown'),
            ),
            (_) => done.complete(),
          );
          await done.future;
        }

        await rightClick();
        await rightClick();
        await tester.pump();
        final menusBeforeHide = List.of(menus);
        hideGate.complete();
        await tester.pump();
        menuGate.complete();
        await tester.pump();
        expect(
          menusBeforeHide,
          isEmpty,
          reason: 'native menu must wait for hidden HWND',
        );
        expect(menus, hasLength(1));
        expect(menus.single.visible, isFalse);
        expect(menus.single.panelActive, isFalse);
        expect(menus.single.bounds, originalBounds);
        expect(calls.indexOf('menu'), greaterThan(calls.indexOf('setBounds')));
        expect(calls, isNot(contains('show')));
        expect(quickControlWindow.ownsGeometry, isFalse);
        await rightClick();
        await tester.pump();
        expect(
          menus,
          hasLength(2),
          reason: 'the menu can reopen after closing',
        );
        expect(menus.last.visible, isFalse);
        expect(await quickControlWindow.toggle(), isTrue);
        expect(visible, isTrue);
        await quickControlWindow.dismiss();
        globalState.handleForeground();
        render?.resume();
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
