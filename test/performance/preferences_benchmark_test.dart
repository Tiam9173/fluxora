// Opt in with --dart-define=PREFERENCES_BENCH=true.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/constant.dart';
import 'package:fluxora/common/preferences.dart';
import 'package:fluxora/common/portable_prefs_store.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'configuration codec responsiveness',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = (await preferences.sharedPreferencesCompleter.future)!;
      final rows = <Map<String, Object>>[];
      Future<void> sample(
        String label,
        int bytes,
        Future<void> Function() run,
      ) async {
        await run();
        final gaps = <int>[];
        final clock = Stopwatch()..start();
        var previous = 0;
        final timer = Timer.periodic(const Duration(milliseconds: 1), (_) {
          final now = clock.elapsedMicroseconds;
          gaps.add(now - previous);
          previous = now;
        });
        final elapsed = Stopwatch()..start();
        for (var i = 0; i < 12; i++) {
          await run();
          await Future<void>.delayed(Duration.zero);
        }
        elapsed.stop();
        await Future<void>.delayed(const Duration(milliseconds: 10));
        timer.cancel();
        gaps.sort();
        rows.add({
          'operation': label,
          'json_bytes': bytes,
          'mean_operation_us': elapsed.elapsedMicroseconds ~/ 12,
          'max_event_loop_gap_us': gaps.last,
          'p95_event_loop_gap_us': gaps[(gaps.length * .95).floor()],
        });
      }

      for (final count in [1, 20, 100, 500]) {
        final config = Config(
          themeProps: const ThemeProps(),
          profiles: [
            for (var i = 0; i < count; i++)
              Profile(
                id: '$i',
                label: '订阅 $i',
                url: 'https://example.invalid/$i',
                autoUpdateDuration: const Duration(hours: 24),
                selectedMap: {
                  for (var j = 0; j < 200; j++) '策略组 $j': '节点 $i/$j',
                },
              ),
          ],
        );
        final encoded = jsonEncode(config);
        final bytes = utf8.encode(encoded).length;
        await store.setString(configKey, encoded);
        for (final offload in [false, true, true, false]) {
          await sample('encode/$offload', bytes, () async {
            final result = offload
                ? await compute(jsonEncode, config)
                : jsonEncode(config);
            expect(result, encoded);
          });
          await sample('decode/$offload', bytes, () async {
            final result = offload
                ? await compute(jsonDecode, encoded)
                : jsonDecode(encoded);
            final restored = Config.compatibleFromJson(
              result as Map<String, dynamic>,
            );
            expect(restored.profiles.length, count);
          });
        }
        await sample('save/production', bytes, () async {
          expect(await preferences.saveConfig(config), isTrue);
        });
        var revision = 0;
        await sample('save/changed', bytes, () async {
          expect(
            await preferences.saveConfig(
              config.copyWith(currentProfileId: 'revision-${revision++}'),
            ),
            isTrue,
          );
        });
        await sample('load/production', bytes, () async {
          expect((await preferences.getConfig())!.profiles.length, count);
        });
        final portable = PortablePrefsStore(
          File('build/performance/prefs-bench-$count.json'),
        );
        await sample('save/portable-store', bytes, () async {
          expect(
            await portable.setValue('String', 'flutter.$configKey', encoded),
            isTrue,
          );
        });
      }
      final output = File('build/performance/preferences-benchmark.json');
      await output.parent.create(recursive: true);
      await output.writeAsString(
        const JsonEncoder.withIndent('  ').convert(rows),
      );
      // ignore: avoid_print
      print(jsonEncode(rows));
    },
    skip: !const bool.fromEnvironment('PREFERENCES_BENCH'),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
