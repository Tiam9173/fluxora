import 'dart:convert';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';

class _Controller extends RecordingAppController {
  _Controller(super.context, super.ref);

  @override
  void updateGroupsDebounce() => calls.add('groups');

  @override
  void applyProfileDebounce({bool silence = false}) =>
      calls.add(silence ? 'rules' : 'interactive');
}

class _Transport extends Fake implements ClashHandlerInterface {
  _Transport(this.provider, this.accept);

  ExternalProvider provider;
  final bool accept;

  @override
  String getExternalProvider(String name) => jsonEncode(provider.toJson());

  @override
  Future<String> updateExternalProvider(String name) async {
    if (accept) {
      provider = provider.copyWith(
        updateAt: provider.updateAt.add(const Duration(seconds: 1)),
      );
    }
    return '';
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final (type, accept, actions) in [
    ('Rule', true, ['groups', 'rules']),
    ('Rule', false, <String>[]),
    ('Proxy', true, ['groups']),
    ('Proxy', false, <String>[]),
  ]) {
    testWidgets('$type accepted=$accept refreshes only confirmed data', (
      tester,
    ) async {
      final source = ExternalProvider(
        name: 'sample',
        type: type,
        vehicleType: 'HTTP',
        count: 1,
        updateAt: DateTime.utc(2026),
      );
      final original = clashCore.clashInterface;
      final transport = _Transport(source, accept);
      clashCore.clashInterface = transport;
      addTearDown(() => clashCore.clashInterface = original);
      globalState.appState = globalState.appState.copyWith(providers: [source]);

      late _Controller controller;
      await pumpPhasePage(
        tester,
        Consumer(
          builder: (context, ref, _) {
            controller = _Controller(context, ref);
            globalState.appController = controller;
            return ProviderItem(provider: source);
          },
        ),
      );
      await tester.tap(find.byIcon(Icons.sync));
      await tester.pump();
      expect(controller.calls, actions);
      expect(globalState.appState.providers.single, transport.provider);
      expect(tester.takeException(), isNull);
    });
  }
}
