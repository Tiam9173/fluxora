import 'package:fluxora/common/common.dart';
import 'package:fluxora/manager/app_manager.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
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
  void updateGroupsDebounce() {}
  @override
  void savePreferencesDebounce() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);

  testWidgets(
    'initial and restored tile choices reach Android without a VPN action',
    (tester) async {
      resetPhaseAcceptance();
      System.platformOverride = 'android';
      final calls = <MethodCall>[];
      const channel = MethodChannel('vpn');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        if (call.method == 'setTileLongPressQuickControl') return true;
        if (call.method == 'isCardOnlyLaunch') return false;
        return null;
      });
      const appChannel = MethodChannel('app');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        appChannel,
        (_) async => true,
      );
      addTearDown(() {
        System.platformOverride = null;
        dashboardRefreshManager.stop();
        for (final c in [channel, appChannel]) {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            c,
            null,
          );
        }
      });
      late WidgetRef viewRef;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: globalState.navigatorKey,
            home: Consumer(
              builder: (context, ref, _) {
                viewRef = ref;
                globalState.appController = _Controller(context, ref);
                return const AppStateManager(child: SizedBox());
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      viewRef
          .read(appSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              quickControl: const QuickControlPreferences(
                tileLongPressQuickControl: false,
              ),
            ),
          );
      await tester.pumpAndSettle();
      expect(
        calls
            .where((c) => c.method == 'setTileLongPressQuickControl')
            .map((c) => c.arguments),
        [true, false],
      );
      expect(
        calls.where(
          (c) => ['start', 'stop', 'openApplication'].contains(c.method),
        ),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
}
