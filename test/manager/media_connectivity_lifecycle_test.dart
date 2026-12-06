import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/app_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';

import '../support/phase_acceptance.dart' show resetPhaseAcceptance;

class _Controller extends AppController {
  _Controller(super.context, super.ref);

  @override
  void updateGroupsDebounce() {}

  @override
  void savePreferencesDebounce() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'route and network events clear service results without dashboard checks',
    (tester) async {
      resetPhaseAcceptance();
      System.platformOverride = 'ios';
      addTearDown(() {
        System.platformOverride = null;
        mediaUnlockState.invalidate();
        dashboardRefreshManager.stop();
      });
      globalState.config = globalState.config.copyWith(
        appSetting: globalState.config.appSetting.copyWith(
          mobileDashboardWidgets: [],
          desktopDashboardWidgets: [],
        ),
      );
      late WidgetRef ref;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Consumer(
              builder: (context, widgetRef, _) {
                ref = widgetRef;
                globalState.appController = _Controller(context, ref);
                return const AppStateManager(child: SizedBox());
              },
            ),
          ),
        ),
      );
      void seed() {
        mediaUnlockState.state.value = const MediaUnlockState(
          results: {
            MediaPlatform.openai: MediaUnlockResult(
              platform: MediaPlatform.openai,
              status: MediaUnlockStatus.unlocked,
            ),
          },
        );
      }

      seed();
      ref
          .read(patchClashConfigProvider.notifier)
          .updateState((s) => s.copyWith(mode: Mode.direct));
      await tester.pump();
      expect(mediaUnlockState.state.value.results, isEmpty);
      seed();
      ref.read(runTimeProvider.notifier).value = 1000;
      await tester.pump();
      expect(mediaUnlockState.state.value.results, isEmpty);
      seed();
      ref.read(checkIpNumProvider.notifier).add();
      await tester.pump();
      expect(mediaUnlockState.state.value.results, isEmpty);
      expect(mediaUnlockState.state.value.testingPlatforms, isEmpty);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
}
