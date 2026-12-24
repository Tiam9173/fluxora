import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/network_environment.dart';
import 'package:fluxora/services/network_environment.dart';
import 'package:fluxora/views/network_environment/network_environment_page.dart';

void main() {
  Widget buildApp(
    NetworkEnvironmentHistory history, {
    Locale locale = const Locale('en'),
    double width = 390,
  }) => MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.delegate.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, 900)),
      child: Scaffold(body: NetworkEnvironmentPage(history: history)),
    ),
  );

  testWidgets('network environment page loads its content in all locales', (
    tester,
  ) async {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    for (final locale in AppLocalizations.delegate.supportedLocales) {
      await tester.pumpWidget(buildApp(history, locale: locale));
      await tester.pumpAndSettle();
      expect(
        find.text(
          AppLocalizations.of(
            tester.element(find.byType(NetworkEnvironmentPage)),
          ).r28Overview,
        ),
        findsOneWidget,
      );
      expect(find.byType(NetworkEnvironmentPage), findsOneWidget);
    }
  });

  testWidgets('timeline shows the reported network transition', (tester) async {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);
    history.observeAccess(const [NetworkAccess.wifi]);
    history.observeAccess(const [NetworkAccess.mobile]);

    await tester.pumpWidget(buildApp(history));
    await tester.pumpAndSettle();

    final l = AppLocalizations.of(
      tester.element(find.byType(NetworkEnvironmentPage)),
    );
    await tester.scrollUntilVisible(
      find.text(l.r28Timeline),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l.r28NetworkChange), findsWidgets);
    expect(find.text(l.r28Wifi), findsWidgets);
    expect(find.text(l.r28Mobile), findsWidgets);
    expect(find.text(l.r28Caution), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('${l.r28EvidenceSource}: ${l.r28SourceConnectivity}'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('${l.r28EvidenceSource}: ${l.r28SourceConnectivity}'),
      findsOneWidget,
    );
    expect(
      find.text('${l.r28EvidenceLevel}: ${l.r28SystemReported}'),
      findsOneWidget,
    );
  });

  testWidgets('safe report preview explains its redaction boundary', (
    tester,
  ) async {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);
    history.observeAccess(const [NetworkAccess.wifi]);

    await tester.pumpWidget(buildApp(history));
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(
      tester.element(find.byType(NetworkEnvironmentPage)),
    );
    await tester.scrollUntilVisible(
      find.byTooltip(l.safeReport),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip(l.safeReport));
    await tester.pumpAndSettle();

    expect(find.text(l.r28SafeReport), findsOneWidget);
    expect(find.textContaining('No additional probes.'), findsOneWidget);
  });

  testWidgets('page can enter and exit repeatedly without stale updates', (
    tester,
  ) async {
    final history = NetworkEnvironmentHistory();
    addTearDown(history.dispose);

    for (var i = 0; i < 30; i++) {
      await tester.pumpWidget(buildApp(history, width: i.isEven ? 320 : 390));
      history.observeAccess([
        i.isEven ? NetworkAccess.wifi : NetworkAccess.mobile,
      ]);
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
}
