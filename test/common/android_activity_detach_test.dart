import 'package:fluxora/common/android.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Controller extends AppController {
  _Controller(super.context, super.ref);
  int saved = 0;
  int exited = 0;

  @override
  Future<void> savePreferences() async => saved++;

  @override
  Future<void> handleExit() async => exited++;
}

void main() {
  for (final finishing in [false, true]) {
    testWidgets(
      'Activity detach finishing=$finishing preserves the VPN owner',
      (tester) async {
        late _Controller controller;
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                controller = _Controller(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        );
        await Android().init();
        const codec = StandardMethodCodec();
        Object? error;
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'app',
          codec.encodeMethodCall(MethodCall('exit', finishing)),
          (reply) {
            try {
              codec.decodeEnvelope(reply!);
            } catch (e) {
              error = e;
            }
          },
        );
        expect(error, isNull);
        expect(
          controller.exited,
          0,
          reason: 'Recents removal is not an explicit VPN disconnect',
        );
        expect(controller.saved, 1);
        app.onExit = null;
      },
    );
  }
}
