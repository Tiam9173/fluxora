import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/android_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/application_setting.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Config previousConfig;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  setUp(() {
    previousConfig = globalState.config;
    globalState.config = previousConfig.copyWith(
      appSetting: previousConfig.appSetting.copyWith(hidden: false),
    );
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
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
    messenger.setMockMethodCallHandler(channel, null);
    globalState.config = previousConfig;
  });

  Widget scene() => ProviderScope(
    child: AndroidManager(
      child: MaterialApp(
        home: Builder(
          builder: (context) {
            globalState.theme = CommonTheme.of(context, 1);
            globalState.measure = Measure.of(context, 1);
            return const Scaffold(body: HiddenItem());
          },
        ),
      ),
    ),
  );

  testWidgets('applies recent-task visibility through Android', (tester) async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });

    await tester.pumpWidget(scene());
    await tester.pumpAndSettle();
    calls.clear();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'updateExcludeFromRecents');
    expect((calls.single.arguments as Map)['value'], isTrue);
    expect(globalState.config.appSetting.hidden, isTrue);
  });

  testWidgets('rolls back when Android cannot apply the setting', (
    tester,
  ) async {
    final appliedValues = <bool>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final value = (call.arguments as Map)['value'] as bool;
      appliedValues.add(value);
      return !value;
    });

    await tester.pumpWidget(scene());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(globalState.config.appSetting.hidden, isFalse);
    expect(find.text(appLocalizations.syncFailed), findsOneWidget);
    expect(appliedValues, [false, true, false]);
  });
}
