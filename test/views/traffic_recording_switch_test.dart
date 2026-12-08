import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/services/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';

import '../support/phase_acceptance.dart';
import '../support/traffic_fixture.dart';

class _ControlledRepository extends FixtureTrafficRepository {
  Completer<void>? save;
  bool fail = false;
  int attempts = 0;

  @override
  Future<TrafficSnapshot> change(
    String action, {
    bool? enabled,
    String? key,
  }) async {
    attempts++;
    await save?.future;
    if (fail) throw StateError('storage_write_failed');
    return super.change(action, enabled: enabled, key: key);
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  final control = find.byKey(const ValueKey('traffic-recording-switch'));
  SwitchListTile toggle(WidgetTester tester) => tester.widget(control);
  Widget page(FixtureTrafficRepository repository) => Column(
    children: [
      const Material(child: Text('DEMO_DATA · Flutter render')),
      Expanded(child: TrafficInsightsView(repository: repository)),
    ],
  );

  testWidgets('legacy history defaults off and survives enable and disable', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository()..data.remove('enabled');
    final history = repo.data['global'];
    final apps = repo.data['apps'];
    await pumpPhasePage(tester, page(repo), size: const Size(900, 900));
    await tester.pumpAndSettle();
    expect(toggle(tester).value, isFalse);
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(repo.data['enabled'], isTrue);
    expect(repo.actions, ['recording']);
    expect(control, findsNothing);
    await tester.tap(find.byTooltip('统计选项'));
    await tester.pumpAndSettle();
    expect(toggle(tester).value, isTrue);
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(toggle(tester).value, isFalse);
    expect(repo.data['global'], same(history));
    expect(repo.data['apps'], same(apps));
    expect(repo.data['appsEnabled'], isTrue);
    expect(
      tester
          .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, '按应用记录'))
          .onChanged,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('failed save retains switch and rapid taps send one command', (
    tester,
  ) async {
    final repo = _ControlledRepository()
      ..save = Completer<void>()
      ..fail = true;
    await pumpPhasePage(tester, page(repo), size: const Size(390, 844));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('统计选项'));
    await tester.pumpAndSettle();
    await tester.tap(control);
    await tester.pump();
    expect(toggle(tester).onChanged, isNull);
    expect(find.textContaining('离线仅查看历史'), findsNothing);
    await tester.tap(control);
    await tester.pump();
    expect(repo.attempts, 1);
    repo.save!.complete();
    await tester.pumpAndSettle();
    expect(toggle(tester).value, isTrue);
    expect(toggle(tester).onChanged, isNotNull);
    expect(find.text('设置未保存，请重试。'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'recording_save_failed');
    repo.fail = false;
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(toggle(tester).value, isFalse);
    expect(find.text('设置未保存，请重试。'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('offline history stays read-only without starting a service', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository(online: false)
      ..data['enabled'] = false;
    await pumpPhasePage(tester, page(repo));
    await tester.pumpAndSettle();
    expect(toggle(tester).onChanged, isNull);
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(repo.actions, isEmpty);
    await tester.tap(find.byTooltip('统计选项'));
    await tester.pumpAndSettle();
    expect(toggle(tester).onChanged, isNull);
    expect(find.textContaining('离线仅查看历史'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('disabled statistics stop polling and enabling resumes refresh', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository()..data['enabled'] = false;
    await pumpPhasePage(tester, page(repo));
    await tester.pumpAndSettle();
    final reads = repo.reads;
    await tester.pump(const Duration(seconds: 31));
    expect(repo.reads, reads);
    await tester.tap(control);
    await tester.pumpAndSettle();
    final enabledReads = repo.reads;
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(repo.reads, greaterThan(enabledReads));
    await tester.pumpWidget(const SizedBox());
    final disposedReads = repo.reads;
    await tester.pump(const Duration(seconds: 20));
    expect(repo.reads, disposedReads);
  });

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('default-off ${platform.name} ${brightness.name}', (
        tester,
      ) async {
        final repo = FixtureTrafficRepository(empty: true, apps: false)
          ..data.remove('enabled');
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        await pumpPhasePage(
          tester,
          page(repo),
          size: mobile ? const Size(390, 844) : const Size(960, 760),
          platform: platform,
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(toggle(tester).value, isFalse);
        expect(toggle(tester).onChanged, isNotNull);
        expect(tester.takeException(), isNull);
        if (platform == TargetPlatform.windows ||
            platform == TargetPlatform.android) {
          await capturePhasePage(
            tester,
            'recording_${platform.name}_${brightness.name}_off',
          );
        }
        await tester.tap(find.byTooltip('统计选项'));
        await tester.pumpAndSettle();
        expect(toggle(tester).value, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('switch remains usable at 320px and 200 percent text', (
    tester,
  ) async {
    final repo = FixtureTrafficRepository(empty: true, apps: false)
      ..data.remove('enabled');
    await pumpPhasePage(
      tester,
      page(repo),
      size: const Size(320, 640),
      scale: 2,
      platform: TargetPlatform.android,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'recording_android_large_text');
    await tester.tap(
      find.descendant(of: control, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    expect(repo.data['enabled'], isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
