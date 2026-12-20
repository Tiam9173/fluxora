import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/windows_network_fix.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/other_setting.dart';

import '../support/l10n_page_harness.dart';
import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  var status = NetworkFixStatus.off;
  final calls = <bool>[];

  Future<void> mount(
    WidgetTester tester,
    Future<int?> Function(bool) dispatch, {
    NetworkFixStatus initial = NetworkFixStatus.off,
  }) async {
    status = initial;
    calls.clear();
    await pumpL10nPage(
      tester,
      NetworkFixItem(
        readStatus: () => status,
        run: (enable) {
          calls.add(enable);
          return dispatch(enable);
        },
      ),
      locale: const Locale('zh', 'CN'),
      navigatorKey: globalState.navigatorKey,
      width: 720,
    );
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'declining confirmation or elevation never commits the preference',
    (tester) async {
      await mount(tester, (_) async => 1223);
      await tap(tester, find.byType(Switch));
      expect(
        find.textContaining(
          appLocalizations.networkFixConfirm,
          findRichText: true,
        ),
        findsOneWidget,
      );
      await captureL10nPage(tester, 'network-fix-confirm');
      await tap(tester, find.text(appLocalizations.cancel));
      expect(calls, isEmpty);
      await tap(tester, find.byType(Switch));
      await tap(tester, find.text(appLocalizations.confirm));
      expect(calls, [true]);
      expect(find.text(appLocalizations.networkFixDenied), findsOneWidget);
      expect(globalState.config.vpnProps.networkFix, isFalse);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    },
  );

  testWidgets('partial changes show recovery instead of a green switch', (
    tester,
  ) async {
    await mount(tester, (enable) async {
      status = enable ? NetworkFixStatus.recovery : NetworkFixStatus.off;
      return enable ? 0 : 4;
    });
    await tap(tester, find.byType(Switch));
    await tap(tester, find.text(appLocalizations.confirm));
    expect(globalState.config.vpnProps.networkFix, isFalse);
    expect(find.byType(Switch), findsNothing);
    expect(find.text(appLocalizations.networkFixRecovery), findsOneWidget);
    await captureL10nPage(tester, 'network-fix-recovery');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tap(tester, find.text(appLocalizations.restore));
    await tap(tester, find.text(appLocalizations.restore).last);
    expect(calls, [true, false]);
    expect(find.text(appLocalizations.networkFixExternal), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets(
    'waits for readback, avoids duplicate dispatch and respects drift',
    (tester) async {
      final reply = Completer<int>();
      await mount(tester, (_) => reply.future);
      await tap(tester, find.byType(Switch));
      await tap(tester, find.text(appLocalizations.confirm));
      expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
      expect(globalState.config.vpnProps.networkFix, isFalse);
      status = NetworkFixStatus.applied;
      reply.complete(0);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(globalState.config.vpnProps.networkFix, isTrue);
      await tap(tester, find.byType(Switch));
      status = NetworkFixStatus.noSnapshot;
      await tap(tester, find.text(appLocalizations.restore));
      expect(calls, [true]);
      expect(find.byType(Switch), findsNothing);
      expect(find.text(appLocalizations.networkFixNoSnapshot), findsOneWidget);
      expect(globalState.config.vpnProps.networkFix, isTrue);
      await tap(tester, find.text(appLocalizations.networkFixClearFlag));
      expect(globalState.config.vpnProps.networkFix, isFalse);
      expect(status, NetworkFixStatus.noSnapshot);
      expect(find.byType(Switch), findsNothing);
      expect(calls, [true]);
    },
  );
}
