import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/connections_count.dart';
import '../../support/test_localizations.dart';

class _ConnectionsCore extends Fake implements ClashHandlerInterface {
  int requests = 0;
  int count = 12;
  Completer<int>? pending;

  @override
  Future<int> getConnectionCount() {
    requests++;
    return pending?.future ?? Future.value(count);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashHandlerInterface previousCore;
  late _ConnectionsCore core;
  late ProviderContainer container;

  setUpAll(() async => AppLocalizations.load(const Locale('en')));
  setUp(() {
    previousCore = clashCore.clashInterface;
    core = _ConnectionsCore();
    clashCore.clashInterface = core;
    container = ProviderContainer();
    globalState.appState = AppState(
      viewSize: const Size(390, 844),
      brightness: Brightness.dark,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });
  tearDown(() {
    dashboardRefreshManager.stop();
    container.dispose();
    clashCore.clashInterface = previousCore;
  });

  Widget scene() => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: testLocale,
      supportedLocales: testSupportedLocales,
      localizationsDelegates: testLocalizationsDelegates,
      home: Builder(
        builder: (context) {
          globalState.theme = CommonTheme.of(context, 1);
          globalState.measure = Measure.of(context, 1);
          return const Scaffold(body: ConnectionsCount());
        },
      ),
    ),
  );

  testWidgets('polls only while Core is running', (tester) async {
    await tester.pumpWidget(scene());
    await tester.pump();
    dashboardRefreshManager.tick2s.value++;
    await tester.pump();
    expect(core.requests, 0);

    container.read(runTimeProvider.notifier).state = 1;
    await tester.pump();
    await tester.pump();
    expect(core.requests, 1);
    expect(find.text('12'), findsOneWidget);

    core.count = 23;
    dashboardRefreshManager.tick2s.value++;
    await tester.pump();
    await tester.pumpAndSettle();
    expect(core.requests, 2);
    expect(find.text('23'), findsOneWidget);

    container.read(runTimeProvider.notifier).state = null;
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    dashboardRefreshManager.tick2s.value++;
    await tester.pump();
    expect(core.requests, 2);
  });

  testWidgets('a late response after stop cannot restore stale count', (
    tester,
  ) async {
    core.pending = Completer<int>();
    await tester.pumpWidget(scene());
    container.read(runTimeProvider.notifier).state = 1;
    await tester.pump();
    await tester.pump();
    expect(core.requests, 1);

    container.read(runTimeProvider.notifier).state = null;
    await tester.pump();
    core.pending!.complete(99);
    await tester.pump();
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    expect(core.requests, 1);
  });
}
