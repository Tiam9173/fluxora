import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/manager/tray_manager.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';
import '../support/quick_control_view.dart';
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

  for (final minimized in [false, true]) {
    testWidgets(
      'menu restores the application without tearing down the panel, minimized=$minimized',
      (tester) async {
        System.platformOverride = 'windows';
        globalState.isExiting = true;
        final messenger = tester.binding.defaultBinaryMessenger;
        const windowChannel = MethodChannel('window_manager');
        const trayChannel = MethodChannel('tray_manager');
        const panelChannel = MethodChannel('fluxora/quick_control_window');
        quickControlWindow.testView = QuickControlTestView(tester.view);
        final calls = <String>[];
        final menuGate = Completer<void>();
        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(
            quickControl: const QuickControlPreferences(
              primaryClick: QuickControlClick.controlCenter,
            ),
          ),
        );
        int? showId;
        var visible = false;
        var panelVisible = false;
        messenger.setMockMethodCallHandler(windowChannel, (call) async {
          calls.add(call.method);
          if (call.method == 'isMinimized') return minimized;
          if (call.method == 'isVisible') return visible;
          if (call.method == 'show') visible = true;
          if (call.method == 'hide') visible = false;
          return null;
        });
        messenger.setMockMethodCallHandler(panelChannel, (call) async {
          switch (call.method) {
            case 'placement':
              return quickControlPlacement;
            case 'show':
              panelVisible = true;
              return 17;
            case 'hide':
              panelVisible = false;
              return true;
          }
          throw MissingPluginException();
        });
        messenger.setMockMethodCallHandler(trayChannel, (call) async {
          if (call.method == 'setContextMenu') {
            final items = call.arguments['menu']['items'] as List;
            showId =
                items.singleWhere((item) => item['key'] == 'show-app')['id']
                    as int;
          }
          if (call.method == 'popUpContextMenu') {
            calls.add('menu');
            await menuGate.future;
          }
          return null;
        });
        addTearDown(() async {
          if (!menuGate.isCompleted) menuGate.complete();
          await quickControlWindow.dismiss();
          quickControlWindow.testView = null;
          globalState.isExiting = false;
          globalState.handleForeground();
          render?.resume();
          dashboardRefreshManager.stop();
          globalState.stopUpdateTasks();
          for (final channel in [windowChannel, trayChannel, panelChannel]) {
            messenger.setMockMethodCallHandler(channel, null);
          }
          System.platformOverride = null;
        });
        late WidgetRef viewRef;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  viewRef = ref;
                  globalState.appController = _Controller(context, ref);
                  return const TrayManager(child: SizedBox());
                },
              ),
            ),
          ),
        );
        final source = Tray();
        addTearDown(source.dispose);
        await source.update(
          trayState: viewRef.read(trayStateProvider),
          force: true,
          silent: true,
        );
        expect(showId, isNotNull);
        Future<void> event(String name, [Object? arguments]) async {
          final done = Completer<void>();
          messenger.handlePlatformMessage(
            trayChannel.name,
            const StandardMethodCodec().encodeMethodCall(
              MethodCall(name, arguments),
            ),
            (_) => done.complete(),
          );
          await done.future;
        }

        Future<void> rightClick() => event('onTrayIconRightMouseDown');
        await event('onTrayIconMouseDown');
        await tester.pump();
        expect(visible, isFalse);
        expect(panelVisible, isTrue);
        await rightClick();
        await rightClick();
        await tester.pump();
        expect(calls.where((m) => m == 'menu'), hasLength(1));
        expect(quickControlWindow.active, isTrue);
        expect(panelVisible, isTrue);
        // While the native menu is open, queue a change in the number of
        // items. Windows must deliver the selected ID before onMenuClose.
        await event('onMenuOpen');
        final selectedId = showId;
        viewRef
            .read(appSettingProvider.notifier)
            .updateState(
              (s) => s.copyWith(
                quickControl: s.quickControl.withValue('showMode', false),
              ),
            );
        await source.update(
          trayState: viewRef.read(trayStateProvider),
          force: true,
          silent: true,
        );
        expect(showId, selectedId);
        final saved = Completer<void>();
        final closing = window!.hide(beforeHide: () => saved.future);
        await event('onTrayMenuItemClick', {'id': selectedId});
        await event('onMenuClose');
        expect(showId, isNot(selectedId));
        menuGate.complete();
        await tester.pump(Duration.zero);
        saved.complete();
        await closing;
        expect(visible, isTrue);
        expect(panelVisible, isTrue);
        if (minimized) expect(calls, containsAllInOrder(['restore', 'show']));
        expect(calls, containsAllInOrder(['show', 'focus', 'setSkipTaskbar']));
        await rightClick();
        await tester.pump();
        expect(calls.where((m) => m == 'menu'), hasLength(2));
        await quickControlWindow.dismiss();
        expect(visible, isTrue);
        expect(panelVisible, isFalse);
        expect(calls, isNot(contains('setBounds')));
        expect(calls, isNot(contains('hide')));
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
