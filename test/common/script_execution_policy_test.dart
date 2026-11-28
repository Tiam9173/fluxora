import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart' show Locale;
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  Future<Map<String, dynamic>> evaluate({bool rethrowScriptErrors = false}) {
    return globalState.handleEvaluate(
      <String, dynamic>{'proxies': <dynamic>[]},
      profile: Profile.normal(label: 'fixture'),
      script: const Script(id: 'fixture', label: 'empty script', content: ' '),
      rethrowScriptErrors: rethrowScriptErrors,
    );
  }

  test('keeps the existing fallback for non-startup script previews', () async {
    final config = <String, dynamic>{'proxies': <dynamic>[]};

    final result = await globalState.handleEvaluate(
      config,
      profile: Profile.normal(label: 'fixture'),
      script: const Script(id: 'fixture', label: 'empty script', content: ' '),
    );

    expect(result, same(config));
  });

  test(
    'stops service config generation when its enabled script fails',
    () async {
      await expectLater(evaluate(rethrowScriptErrors: true), throwsStateError);
    },
  );
}
