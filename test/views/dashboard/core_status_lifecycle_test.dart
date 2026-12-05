import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/views/dashboard/widgets/core_status_dialog.dart';

import '../../support/phase_acceptance.dart';

class _StatusCore extends Fake implements ClashHandlerInterface {
  bool live = true;
  final requests = <Completer<String>>[];

  @override
  bool get hasLiveProcess => live;

  @override
  Future<String> getCoreStatus() {
    final result = Completer<String>();
    requests.add(result);
    return result.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface previous;
  late _StatusCore core;
  setUpAll(initializePhaseAcceptance);
  setUp(() {
    resetPhaseAcceptance();
    previous = clashCore.clashInterface;
    core = _StatusCore();
    clashCore.clashInterface = core;
  });
  tearDown(() => clashCore.clashInterface = previous);

  testWidgets('slow status reads never overlap or continue after closing', (
    tester,
  ) async {
    await pumpPhasePage(tester, const CoreStatusDialog());
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    expect(core.requests, hasLength(1));
    await tester.pump(const Duration(seconds: 5));
    expect(core.requests, hasLength(1));
    core.requests.single.complete('{"goroutines":123}');
    await tester.pump();
    await tester.pump();
    expect(find.text('123'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(core.requests, hasLength(2));
    await tester.pumpWidget(const SizedBox());
    core.requests.last.complete('{}');
    await tester.pump(const Duration(seconds: 5));
    expect(core.requests, hasLength(2));
  });

  testWidgets('background status reads pause and resume without a burst', (
    tester,
  ) async {
    await pumpPhasePage(tester, const CoreStatusDialog());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    core.requests.single.complete('{}');
    await tester.pump(const Duration(seconds: 5));
    expect(core.requests, hasLength(1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(core.requests, hasLength(2));
    await tester.pump(const Duration(seconds: 5));
    expect(core.requests, hasLength(2));
    core.requests.last.complete('{}');
    await tester.pump();
  });

  testWidgets('opening status does not start a stopped core', (tester) async {
    core.live = false;
    await pumpPhasePage(tester, const CoreStatusDialog());
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pump(const Duration(seconds: 3));
    expect(core.requests, isEmpty);
    core.live = true;
    await tester.pump(const Duration(seconds: 1));
    expect(core.requests, hasLength(1));
    core.requests.single.complete('{}');
    await tester.pump();
  });

  testWidgets('a failed read can recover on the next poll', (tester) async {
    await pumpPhasePage(tester, const CoreStatusDialog());
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    core.requests.single.completeError(StateError('temporary IPC failure'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(core.requests, hasLength(2));
    core.requests.last.complete('{"goroutines":321}');
    await tester.pump();
    await tester.pump();
    expect(find.text('321'), findsOneWidget);
  });
}
