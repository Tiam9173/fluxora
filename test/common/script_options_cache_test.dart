import 'dart:io';

import 'package:code_forge/code_forge.dart' show RustLib;
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/js_runtime_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const dll = String.fromEnvironment('SCRIPT_DLL');
  final available = dll.isNotEmpty && File(dll).existsSync();
  setUpAll(() async {
    if (available) {
      await RustLib.init(externalLibrary: ExternalLibrary.open(dll));
    }
  });

  const first = 'const ruleOptionsEnable = {Aa: true};';
  const second = 'const ruleOptionsEnable = {BB: true};';
  setUp(() {
    JavaScriptRuntimeManager.invalidateCachedOptions(first);
    JavaScriptRuntimeManager.invalidateCachedOptions(second);
  });

  test(
    'different contents with the same legacy hash have independent options',
    () async {
      final a = await JavaScriptRuntimeManager.extractScriptOptions(first);
      final b = await JavaScriptRuntimeManager.extractScriptOptions(second);
      expect(a['options'], {'Aa': true});
      expect(b['options'], {'BB': true});
      expect(await JavaScriptRuntimeManager.extractScriptOptions(first), a);
      expect(await JavaScriptRuntimeManager.extractScriptOptions(second), b);
      JavaScriptRuntimeManager.invalidateCachedOptions(first);
      expect(
        await JavaScriptRuntimeManager.extractScriptOptions(second),
        same(b),
      );
    },
    skip: !available,
  );

  test(
    'edited content invalidates options while unrelated entries remain',
    () async {
      const edited = 'const ruleOptionsEnable = {Aa: false};';
      final original = await JavaScriptRuntimeManager.extractScriptOptions(
        first,
      );
      final changed = await JavaScriptRuntimeManager.extractScriptOptions(
        edited,
      );
      expect(changed['options'], {'Aa': false});
      expect(
        await JavaScriptRuntimeManager.extractScriptOptions(first),
        same(original),
      );
    },
    skip: !available,
  );

  test('cache remains bounded and retains recently read options', () async {
    final a = await JavaScriptRuntimeManager.extractScriptOptions(first);
    final b = await JavaScriptRuntimeManager.extractScriptOptions(second);
    for (var i = 0; i < 16; i++) {
      await JavaScriptRuntimeManager.extractScriptOptions(
        'const ruleOptionsEnable = {fixture$i: true};',
      );
      expect(
        await JavaScriptRuntimeManager.extractScriptOptions(first),
        same(a),
      );
    }
    final reloaded = await JavaScriptRuntimeManager.extractScriptOptions(
      second,
    );
    expect(reloaded, b);
    expect(reloaded, isNot(same(b)));
  }, skip: !available);
}
