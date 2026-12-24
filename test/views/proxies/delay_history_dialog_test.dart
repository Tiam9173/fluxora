import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/node_quality_history.dart';
import 'package:fluxora/views/proxies/node_details_dialog.dart';

import '../../support/render_capture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const output = String.fromEnvironment('NODE_AUDIT_OUTPUT');
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    if (output.isNotEmpty) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    }
  });
  for (final (size, brightness, scale) in [
    (const Size(320, 720), Brightness.dark, 1.35),
    (const Size(390, 844), Brightness.light, 1.0),
    (const Size(1180, 820), Brightness.dark, 1.0),
    (const Size(1480, 900), Brightness.light, 1.15),
  ]) {
    testWidgets(
      'node details show only this target, update and clear history $size',
      (tester) async {
        const target = (
          profileId: 'profile',
          generation: 1,
          sourceId: null,
          provider: null,
          revision: null,
          group: null,
          name: 'node',
          url: 'https://fixture.invalid/test',
        );
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(delayHistory.reset);
        final qualityHistory = _MemoryNodeQualityHistory();
        addTearDown(qualityHistory.dispose);
        await qualityHistory.seed(
          Delay(name: target.name, url: target.url, value: 47),
        );
        void sample(int v) => delayHistory.record(
          target,
          Delay(name: target.name, url: target.url, value: v, timedOut: v < 0),
        );
        sample(35);
        sample(-1);
        sample(43);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: const [Locale('zh', 'CN')],
            localizationsDelegates: const [
              AppLocalizationDelegate(),
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: fluxoraMaterialTheme(
              ThemeData(fontFamily: 'HarmonyOS_Sans', brightness: brightness),
              FluxoraSurfaceStyle.hybrid,
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: RepaintBoundary(
                key: const ValueKey('history'),
                child: child!,
              ),
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showNodeDetailsDialog(
                    context,
                    proxyName: '节点 · 旅行与办公的长名称 / Example',
                    protocol: 'VLESS',
                    sourceConfig: const {
                      'server': 'node.example.invalid',
                      'port': 443,
                    },
                    historyKey: target,
                    qualityHistory: qualityHistory,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.textContaining('43 ms'), findsOneWidget);
        expect(find.text(appLocalizations.nodeQualityHistory), findsOneWidget);
        sample(39);
        await tester.pumpAndSettle();
        expect(find.textContaining('39 ms'), findsOneWidget);
        final qualityHistoryTile = find.widgetWithText(
          ExpansionTile,
          appLocalizations.nodeQualityHistory,
        );
        await tester.tap(qualityHistoryTile);
        await tester.pumpAndSettle();
        expect(find.text('${appLocalizations.success} 1'), findsOneWidget);
        if (output.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('history')),
            '$output/delay-history-${size.width.toInt()}.png',
          );
        }
        final qualityClear = find.descendant(
          of: qualityHistoryTile,
          matching: find.widgetWithText(TextButton, appLocalizations.clear),
        );
        await tester.ensureVisible(qualityClear);
        await tester.tap(qualityClear);
        await tester.pumpAndSettle();
        expect((await qualityHistory.read(target)).samples, isEmpty);
        await qualityHistory.seed(
          Delay(name: target.name, url: target.url, value: 55),
        );
        qualityHistory.failClear = true;
        await tester.pumpAndSettle();
        await tester.tap(qualityHistoryTile);
        await tester.pumpAndSettle();
        await tester.ensureVisible(qualityClear);
        await tester.tap(qualityClear);
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.uiError), findsOneWidget);
        expect((await qualityHistory.read(target)).median, 55);
        final sessionHistoryTile = find.widgetWithText(
          ExpansionTile,
          appLocalizations.nodeDelayHistory,
        );
        await tester.tap(sessionHistoryTile);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('${appLocalizations.nodeDelayMedian} 39 ms'),
          findsOneWidget,
        );
        expect(find.textContaining('fixture.invalid'), findsNothing);
        expect(tester.takeException(), isNull);
        final sessionHistoryClear = find.descendant(
          of: sessionHistoryTile,
          matching: find.widgetWithText(TextButton, appLocalizations.clear),
        );
        await tester.ensureVisible(sessionHistoryClear);
        await tester.tap(sessionHistoryClear);
        await tester.pumpAndSettle();
        expect(delayHistory.read(target).samples, isEmpty);
        expect(find.text(appLocalizations.nodeDelayEmpty), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _MemoryNodeQualityHistory extends NodeQualityHistory {
  _MemoryNodeQualityHistory() : super(filePathOverride: 'unused');

  final _updates = StreamController<void>.broadcast();
  DelaySummary _current = DelaySummary(const []);
  bool failClear = false;

  @override
  Stream<void> get changes => _updates.stream;

  Future<void> seed(Delay result) async {
    _current = DelaySummary([
      ..._current.samples,
      (
        at: DateTime.now(),
        ms: result.value,
        timedOut: result.timedOut == true,
        network: NetworkContext.unknown,
      ),
    ]);
    _updates.add(null);
  }

  @override
  Future<DelaySummary> read(DelayHistoryKey key, {DateTime? now}) async =>
      _current;

  @override
  Future<void> clear(DelayHistoryKey key) async {
    if (failClear) throw StateError('synthetic storage failure');
    _current = DelaySummary(const []);
    _updates.add(null);
  }

  @override
  void dispose() {
    _updates.close();
    super.dispose();
  }
}
