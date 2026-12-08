import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/views/proxies/node_details_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await NodeOverrideStore.instance.ensureLoaded();
  });
  tearDown(() => NodeOverrideStore.instance.clear('audit', 'Node'));

  Future<void> openEditor(WidgetTester tester, Map<String, dynamic> raw) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNodeEditDialog(
                context,
                profileId: 'audit',
                proxyName: 'Node',
                raw: raw,
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );

  Future<void> save(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(appLocalizations.nodeDetailSave));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('editing a second field preserves earlier node overrides', (
    tester,
  ) async {
    await tester.runAsync(
      () => NodeOverrideStore.instance.setOverride('audit', 'Node', {
        'port': 8443,
      }),
    );
    await openEditor(tester, {
      'name': 'Node',
      'type': 'trojan',
      'server': 'old.invalid',
      'port': 8443,
    });
    await tester.enterText(field('server'), 'new.invalid');
    await save(tester);
    expect(NodeOverrideStore.instance.overridesFor('audit', 'Node'), {
      'port': 8443,
      'server': 'new.invalid',
    });
  });

  testWidgets('node edits retain boolean types', (tester) async {
    await openEditor(tester, {'name': 'Node', 'type': 'trojan', 'udp': true});
    await tester.enterText(field('udp'), 'false');
    await save(tester);
    expect(
      NodeOverrideStore.instance.overridesFor('audit', 'Node')?['udp'],
      false,
    );
  });

  testWidgets('node editor masks secrets on entry', (tester) async {
    await openEditor(tester, {
      'name': 'Node',
      'type': 'trojan',
      'password': 'synthetic-only',
    });
    expect(tester.widget<TextField>(field('password')).obscureText, isTrue);
    await tester.tap(find.text(appLocalizations.nodeDetailCancel));
    await tester.pumpAndSettle();
  });

  testWidgets('invalid scalar remains editable without saving', (tester) async {
    await openEditor(tester, {'name': 'Node', 'type': 'trojan', 'port': 443});
    await tester.enterText(field('port'), 'not-a-port');
    await tester.tap(find.text(appLocalizations.nodeDetailSave));
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    expect(NodeOverrideStore.instance.overridesFor('audit', 'Node'), isNull);
    expect(
      tester.widget<TextField>(field('port')).controller!.text,
      'not-a-port',
    );
    await tester.tap(find.text(appLocalizations.nodeDetailCancel));
    await tester.pumpAndSettle();
  });
}
