import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';

import '../support/recording_app_controller.dart';

class _NotificationController extends RecordingAppController {
  _NotificationController(super.context, super.ref);

  int resets = 0;
  Object? resetError;

  @override
  Future<void> restartCore() async {
    resets++;
    if (resetError case final error?) {
      throw error;
    }
  }
}

void main() {
  testWidgets('notification reset waits for UI and is consumed exactly once', (
    tester,
  ) async {
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 1,
      viewSize: Size.zero,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    const channel = MethodChannel('vpn');
    String? pending = 'reset';
    var cardOnly = false;
    Completer<bool>? delayedHost;
    final methods = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      methods.add(call.method);
      if (call.method == 'isCardOnlyLaunch') {
        return delayedHost?.future ?? cardOnly;
      }
      if (call.method == 'consumePendingNotificationAction') {
        final action = pending;
        pending = null;
        return action;
      }
      return null;
    });
    addTearDown(() {
      globalState.isService = false;
      globalState.cardOnlyMode.value = false;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });

    // A headless engine has no AppController. It must leave the request for UI.
    globalState.isService = true;
    final listener = Vpn();
    await listener.consumePendingNotificationAction();
    expect(pending, 'reset');
    expect(methods, isEmpty);

    globalState.isService = false;
    late _NotificationController controller;
    late WidgetRef widgetRef;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          home: Consumer(
            builder: (context, ref, _) {
              widgetRef = ref;
              controller = _NotificationController(context, ref);
              globalState.appController = controller;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await listener.consumePendingNotificationAction();
    expect(pending, 'reset', reason: 'Core initialization has not finished');
    expect(controller.resets, 0);
    widgetRef.read(initProvider.notifier).value = true;
    await Future.wait([
      listener.consumePendingNotificationAction(),
      listener.consumePendingNotificationAction(),
    ]);
    expect(controller.resets, 1);
    expect(pending, isNull);
    expect(methods, isNot(contains('start')));
    expect(methods, isNot(contains('stop')));

    // A failed user action remains a failure; consuming the request must not
    // silently retry a core restart or invent a successful connection.
    final failure = StateError('restart rejected');
    controller.resetError = failure;
    pending = 'reset';
    await expectLater(
      listener.consumePendingNotificationAction(),
      throwsA(same(failure)),
    );
    await listener.consumePendingNotificationAction();
    expect(controller.resets, 2);
    expect(pending, isNull);

    // Initialization and resume read the same native host; repeated reads must
    // not consume card mode or open a second dialog on the hidden main page.
    cardOnly = true;
    await listener.consumePendingNotificationAction();
    await listener.consumePendingNotificationAction();
    expect(globalState.cardOnlyMode.value, isTrue);

    // A native host-change event is newer than an in-flight reply. Otherwise a
    // late read can reveal the main app inside a transparent control Activity.
    delayedHost = Completer<bool>();
    final oldRead = listener.consumePendingNotificationAction();
    await tester.pump();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'vpn',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('quickControlModeChanged', true),
      ),
      (_) {},
    );
    delayedHost.complete(false);
    await oldRead;
    expect(globalState.cardOnlyMode.value, isTrue);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'vpn',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('quickControlModeChanged', false),
      ),
      (_) {},
    );
    expect(globalState.cardOnlyMode.value, isFalse);
    expect(methods, isNot(contains('start')));
    expect(methods, isNot(contains('stop')));
    await tester.pumpWidget(const SizedBox());
  });
}
