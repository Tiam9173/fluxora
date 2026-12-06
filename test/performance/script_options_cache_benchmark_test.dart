import 'dart:convert';
import 'dart:io';

import 'package:code_forge/code_forge.dart' show RustLib;
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/js_runtime_manager.dart';

// Warm-cache comparison with the exact pre-benchmark polynomial key. The native
// extraction is real but outside timing; these are not app/Release startup data.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const enabled = bool.fromEnvironment('SCRIPT_CACHE_BENCHMARK');
  const dll = String.fromEnvironment('SCRIPT_DLL');
  test('script option cache warm lookup benchmark', () async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(dll));
    final results = <Map<String, Object>>[];
    for (final size in [32 * 1024, 256 * 1024, 1024 * 1024]) {
      final script =
          'const ruleOptionsEnable = {fixture: true};/*${'x' * size}*/';
      final expected = await JavaScriptRuntimeManager.extractScriptOptions(
        script,
      );
      final legacy = <String, Map<String, dynamic>>{
        _legacyKey(script): expected,
      };
      Future<Map<String, dynamic>> before() async {
        final key = _legacyKey(script);
        final result = legacy[key]!;
        legacy.remove(key);
        legacy[key] = result;
        return result;
      }

      Future<Map<String, dynamic>> after() =>
          JavaScriptRuntimeManager.extractScriptOptions(script);
      for (var i = 0; i < 20; i++) {
        expect(await before(), same(expected));
        expect(await after(), same(expected));
      }
      final oldSamples = <double>[];
      final newSamples = <double>[];
      Future<double> measure(
        Future<Map<String, dynamic>> Function() read,
      ) async {
        final watch = Stopwatch()..start();
        for (var i = 0; i < 100; i++) {
          if (!identical(await read(), expected)) fail('cache miss');
        }
        return watch.elapsedMicroseconds / 100;
      }

      for (var run = 0; run < 5; run++) {
        // Alternate ordering to reduce warm-up/order bias.
        if (run.isEven) {
          oldSamples.add(await measure(before));
          newSamples.add(await measure(after));
        } else {
          newSamples.add(await measure(after));
          oldSamples.add(await measure(before));
        }
      }
      Map<String, Object> stats(List<double> values) {
        final sorted = [...values]..sort();
        return {'samples_us': values, 'p50_us': sorted[2], 'p95_us': sorted[4]};
      }

      results.add({
        'script_bytes': utf8.encode(script).length,
        'samples': 5,
        'lookups_per_sample': 100,
        'before': stats(oldSamples),
        'after': stats(newSamples),
      });
      JavaScriptRuntimeManager.invalidateCachedOptions(script);
    }
    final report = {
      'platform': Platform.operatingSystem,
      'dart': Platform.version,
      'mode': 'flutter_test JIT; same machine; warm cache; synthetic script',
      'results': results,
    };
    final output = Platform.environment['FLUXORA_CACHE_BENCHMARK_OUTPUT'];
    if (output != null) {
      File(
        output,
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
    }
    // ignore: avoid_print
    print(jsonEncode(report));
  }, skip: !enabled || dll.isEmpty || !File(dll).existsSync());
}

String _legacyKey(String content) {
  final bytes = utf8.encode(content);
  return '${bytes.length}_${bytes.fold<int>(0, (p, b) => (p * 31 + b) & 0x7fffffff)}';
}
