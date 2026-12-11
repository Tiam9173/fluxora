import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/dns.dart';

import '../support/l10n_page_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('service');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  var privateDnsReads = 0;

  setUp(() {
    privateDnsReads = 0;
    globalState.appState = AppState(
      viewSize: const Size(390, 960),
      brightness: Brightness.light,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getPrivateDnsServerName') {
        privateDnsReads++;
        return 'private.example';
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('DNS settings no longer shows the Android Private DNS row', (
    tester,
  ) async {
    await pumpL10nPage(
      tester,
      const DnsListView(),
      locale: const Locale('zh', 'CN'),
      width: 390,
      scale: 1,
    );

    expect(find.text('Android 私人 DNS'), findsNothing);
    expect(find.byType(OverrideItem), findsOneWidget);
    expect(privateDnsReads, 0);
    expect(tester.takeException(), isNull);
  });
}
