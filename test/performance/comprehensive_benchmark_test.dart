// Bounded, opt-in host benchmarks. These measure production data operations,
// not release UI frame times: FLUXORA_COMPREHENSIVE_BENCH=1 flutter test ...
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/providers/state.dart' as state_providers;
import 'package:fluxora/state.dart';

List<TrackerInfo> _decodeConnectionSnapshot(String encoded) {
  final snapshot = jsonDecode(encoded) as Map<String, dynamic>;
  final connections = snapshot['connections'] as List? ?? const [];
  return connections
      .map((item) => TrackerInfo.fromJson(item as Map<String, Object?>))
      .toList(growable: false);
}

int _countConnectionSnapshot(String encoded) {
  final snapshot = jsonDecode(encoded) as Map<String, dynamic>;
  return (snapshot['connections'] as List?)?.length ?? 0;
}

class _ConnectionSnapshotInterface implements ClashHandlerInterface {
  _ConnectionSnapshotInterface(this.encoded, this.count);

  final String encoded;
  final int count;

  @override
  bool get hasLiveProcess => true;

  @override
  Future<String> getConnections() async => encoded;

  @override
  Future<int> getConnectionCount() async => count;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected Core operation: ${invocation.memberName}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'bounded comprehensive production workloads',
    () async {
      final rows = <Map<String, Object?>>[];
      Future<void> sample(
        String name,
        int size,
        Future<int> Function() run,
        int expected, {
        int warmups = 3,
        int measurements = 15,
      }) async {
        final cold = Stopwatch()..start();
        final first = await run();
        cold.stop();
        expect(first, expected);
        for (var i = 0; i < warmups; i++) {
          expect(await run(), expected);
        }
        final times = <int>[];
        for (var i = 0; i < measurements; i++) {
          final watch = Stopwatch()..start();
          final value = await run();
          watch.stop();
          expect(value, expected);
          times.add(watch.elapsedMicroseconds);
        }
        times.sort();
        final row = <String, Object?>{
          'operation': name,
          'size': size,
          'samples': times.length,
          'cold_us': cold.elapsedMicroseconds,
          'p50_us': times[times.length ~/ 2],
          'p95_us': times[(times.length * .95).ceil() - 1],
          'max_us': times.last,
          'samples_us': times,
        };
        rows.add(row);
        // ignore: avoid_print
        print(jsonEncode(row));
      }

      for (final count in [100, 500, 1000, 5000]) {
        Map<String, dynamic> config(bool changed) => {
          'proxies': [
            for (var i = 0; i < count; i++)
              {
                'name': 'node-$i',
                'type': 'ss',
                'server': 'host-$i.example.test',
                'port': changed && i < 300 ? 8443 : 443,
                'cipher': 'aes-128-gcm',
                'password': 'synthetic-credential-$i',
              },
          ],
          'proxy-groups': [
            {
              'name': 'Main',
              'type': 'select',
              'proxies': [for (var i = 0; i < count; i++) 'node-$i'],
            },
          ],
          'rules': ['MATCH,Main'],
        };
        final before = config(false), after = config(true);
        final encoded = jsonEncode(before);
        await sample(
          'config-diff',
          count,
          () async => diffConfigs(before, after).totalChanges,
          math.min(300, count),
        );
        await sample(
          'config-diff-unchanged',
          count,
          () async => diffConfigs(before, before).totalChanges,
          0,
        );
        await sample(
          'config-preflight',
          count,
          () async => preflightConfig(encoded).errorCount,
          0,
        );
        final baseRules = [
          for (var i = 0; i < count; i++) 'DOMAIN,base$i.example.test,DIRECT',
          'MATCH,DIRECT',
        ];
        final member = AggregateMemberConfig(
          profile: const Profile(
            id: 'bench',
            label: 'bench',
            autoUpdateDuration: Duration.zero,
          ),
          alias: 'bench',
          config: {
            'rules': [
              for (var i = 0; i < count; i++)
                'DOMAIN,base$i.example.test,DIRECT',
              for (var i = 0; i < count; i++)
                'DOMAIN,member$i.example.test,DIRECT',
              for (var i = 0; i < count; i++)
                'DOMAIN,member$i.example.test,DIRECT',
            ],
          },
        );
        await sample('aggregate-rules', count, () async {
          final raw = <String, dynamic>{'rules': List<String>.of(baseRules)};
          await mergeAggregateMembers(
            raw,
            [member],
            resolveRuleProviderPath: (_, _) async => null,
            log: (_) {},
          );
          final result = raw['rules'] as List;
          if (result.last != 'MATCH,DIRECT') {
            throw StateError('Rule order changed');
          }
          return result.length;
        }, count * 2 + 1);
      }

      for (final count in [100, 250, 500, 1000, 5000]) {
        globalState.appState = AppState(
          viewSize: Size.zero,
          brightness: Brightness.dark,
          version: 1,
          requests: FixedList(maxLength),
          logs: FixedList(maxLength),
          traffics: FixedList(30),
          totalTraffic: Traffic(),
          systemUiOverlayStyle: const SystemUiOverlayStyle(),
        );
        final container = ProviderContainer();
        var notifications = 0;
        container.listen(delayDataSourceProvider, (_, _) => notifications++);
        final delaySource = container.read(delayDataSourceProvider.notifier);
        var generation = 1;
        try {
          // The intentionally quadratic single-result path is measured only
          // through 1,000 nodes; repeating it at 5,000 made the benchmark
          // allocate several GB without adding useful production evidence.
          if (count <= 1000) {
            await sample(
              'delay-map-single-update',
              count,
              () async {
                final valueBase = generation++ * count;
                for (var i = 0; i < count; i++) {
                  delaySource.setDelay(
                    Delay(
                      url: 'https://fixture.invalid/204',
                      name: 'node-$i',
                      value: valueBase + i,
                    ),
                  );
                }
                final result = container.read(delayDataSourceProvider);
                if (result['https://fixture.invalid/204']?.length != count) {
                  throw StateError('Delay results were lost');
                }
                return count;
              },
              count,
              warmups: 2,
              measurements: 5,
            );
            rows.last['notifications'] = notifications;
          }
          await sample(
            'delay-map-chunks-32',
            count,
            () async {
              final valueBase = generation++ * count;
              final updates = [
                for (var i = 0; i < count; i++)
                  Delay(
                    url: 'https://fixture.invalid/204',
                    name: 'node-$i',
                    value: valueBase + i,
                  ),
              ];
              for (var start = 0; start < count; start += 32) {
                delaySource.setDelays(updates.skip(start).take(32));
              }
              final result = container.read(delayDataSourceProvider);
              if (result['https://fixture.invalid/204']?.length != count) {
                throw StateError('Delay results were lost');
              }
              return count;
            },
            count,
            warmups: 2,
            measurements: 5,
          );
          rows.last['notifications'] = notifications;
          await sample(
            'delay-map-bulk-update',
            count,
            () async {
              final valueBase = generation++ * count;
              delaySource.setDelays([
                for (var i = 0; i < count; i++)
                  Delay(
                    url: 'https://fixture.invalid/204',
                    name: 'node-$i',
                    value: valueBase + i,
                  ),
              ]);
              final result = container.read(delayDataSourceProvider);
              if (result['https://fixture.invalid/204']?.length != count) {
                throw StateError('Delay results were lost');
              }
              return count;
            },
            count,
            warmups: 2,
            measurements: 5,
          );
          rows.last['notifications'] = notifications;
        } finally {
          container.dispose();
        }
      }

      for (final count in [100, 250, 500, 1000, 5000]) {
        final nodes = [
          for (var i = 0; i < count; i++) Proxy(name: 'node-$i', type: 'ss'),
        ];
        final group = Group(
          type: GroupType.Selector,
          name: 'Main',
          now: 'node-0',
          all: nodes,
          testUrl: 'https://fixture.invalid/204',
        );
        const testUrl = 'https://fixture.invalid/204';
        if (count <= 1000) {
          await sample(
            'hide-timeout-single-result-rebuild',
            count,
            () async {
              DelayMap delays = const {};
              for (var i = 0; i < count; i++) {
                delays = {
                  ...delays,
                  testUrl: {...?delays[testUrl], 'node-$i': 50},
                };
                final visible = state_providers.computeHideTimeout(
                  groups: [group],
                  allGroups: [group],
                  delayMap: delays,
                  selectedMap: const {},
                  defaultTestUrl: testUrl,
                );
                if (visible.single.all.length != count) {
                  throw StateError('A reachable proxy was hidden');
                }
              }
              return count;
            },
            count,
            warmups: 0,
            measurements: 3,
          );
        }
        await sample(
          'hide-timeout-chunks-32-rebuild',
          count,
          () async {
            DelayMap delays = const {};
            for (var start = 0; start < count; start += 32) {
              final results = <String, int?>{
                for (var i = start; i < math.min(start + 32, count); i++)
                  'node-$i': 50,
              };
              delays = {
                ...delays,
                testUrl: {...?delays[testUrl], ...results},
              };
              final visible = state_providers.computeHideTimeout(
                groups: [group],
                allGroups: [group],
                delayMap: delays,
                selectedMap: const {},
                defaultTestUrl: testUrl,
              );
              if (visible.single.all.length != count) {
                throw StateError('A reachable proxy was hidden');
              }
            }
            return count;
          },
          count,
          warmups: 0,
          measurements: 3,
        );
      }

      final previousConfig = globalState.config;
      final previousAppState = globalState.appState;
      const delayUrl = 'https://fixture.invalid/204';
      try {
        globalState.config = const Config(
          themeProps: ThemeProps(),
          overrideTestUrl: true,
          appSetting: AppSettingProps(testUrl: delayUrl),
          proxiesStyle: ProxiesStyle(hideTimeoutProxies: true),
        );
        for (final count in [100, 500, 1000, 5000]) {
          final group = Group(
            type: GroupType.Selector,
            name: 'Main',
            now: 'node-0',
            all: [
              for (var i = 0; i < count; i++)
                Proxy(name: 'node-$i', type: 'ss'),
            ],
            testUrl: delayUrl,
          );
          globalState.appState = AppState(
            viewSize: Size.zero,
            brightness: Brightness.dark,
            version: 1,
            requests: FixedList(maxLength),
            logs: FixedList(maxLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          ).copyWith(groups: [group]);
          final container = ProviderContainer();
          try {
            container
                .read(proxiesStyleSettingProvider.notifier)
                .updateState(
                  (state) => state.copyWith(hideTimeoutProxies: true),
                );
            final subscription = container.listen(
              state_providers.visibleGroupsStateProvider,
              (_, _) {},
            );
            try {
              final delaySource = container.read(
                delayDataSourceProvider.notifier,
              );
              await sample(
                'visible-groups-indexed-delay-chunks-32',
                count,
                () async {
                  delaySource.value = {};
                  for (var start = 0; start < count; start += 32) {
                    delaySource.setDelays([
                      for (var i = start; i < math.min(start + 32, count); i++)
                        Delay(url: delayUrl, name: 'node-$i', value: 50),
                    ]);
                    final visible = container
                        .read(state_providers.visibleGroupsStateProvider)
                        .value
                        .single
                        .all
                        .length;
                    if (visible != count) {
                      throw StateError('A reachable proxy was hidden');
                    }
                  }
                  return count;
                },
                count,
                warmups: 1,
                measurements: 5,
              );
            } finally {
              subscription.close();
            }
          } finally {
            container.dispose();
          }
        }
        for (final count in [100, 500, 1000, 5000]) {
          final group = Group(
            type: GroupType.Selector,
            name: 'Main',
            now: 'node-0',
            all: [
              for (var i = 0; i < count; i++)
                Proxy(name: 'node-$i', type: 'ss'),
            ],
            testUrl: delayUrl,
          );
          globalState.appState = AppState(
            viewSize: Size.zero,
            brightness: Brightness.dark,
            version: 1,
            requests: FixedList(maxLength),
            logs: FixedList(maxLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          ).copyWith(groups: [group]);
          final container = ProviderContainer();
          try {
            final delaySource = container.read(
              delayDataSourceProvider.notifier,
            );
            await sample(
              'visible-groups-reindexed-delay-chunks-32',
              count,
              () async {
                delaySource.value = {};
                for (var start = 0; start < count; start += 32) {
                  delaySource.setDelays([
                    for (var i = start; i < math.min(start + 32, count); i++)
                      Delay(url: delayUrl, name: 'node-$i', value: 50),
                  ]);
                  final visible = state_providers.computeHideTimeout(
                    groups: [group],
                    allGroups: [group],
                    delayMap: container.read(delayDataSourceProvider),
                    selectedMap: container.read(
                      state_providers.selectedMapProvider,
                    ),
                    defaultTestUrl: delayUrl,
                    overrideTestUrl: true,
                  );
                  if (visible.single.all.length != count) {
                    throw StateError('A reachable proxy was hidden');
                  }
                }
                return count;
              },
              count,
              warmups: 1,
              measurements: 5,
            );
          } finally {
            container.dispose();
          }
        }
      } finally {
        globalState.config = previousConfig;
        globalState.appState = previousAppState;
      }

      for (final count in [256, 2048]) {
        final events = [
          for (var i = 0; i < count; i++)
            TrackerInfo(
              id: '$i',
              start: DateTime.utc(2026),
              metadata: const Metadata(),
              chains: const ['DIRECT'],
              rule: 'MATCH',
              rulePayload: '',
            ),
        ];
        final publications = <int>[];
        await sample('connection-history-burst', count, () async {
          globalState.appState = AppState(
            viewSize: Size.zero,
            brightness: Brightness.dark,
            version: 1,
            requests: FixedList(maxLength),
            logs: FixedList(maxLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          );
          final container = ProviderContainer();
          var updates = 0;
          container.listen(requestsProvider, (_, _) => updates++);
          final requests = container.read(requestsProvider.notifier);
          for (final event in events) {
            requests.addRequest(event);
          }
          await Future<void>.delayed(Duration.zero);
          final result = container.read(requestsProvider).list;
          if (result.first.id != '${count - math.min(count, maxLength)}' ||
              result.last.id != '${count - 1}') {
            throw StateError('History lost');
          }
          publications.add(updates);
          container.dispose();
          return result.length;
        }, math.min(count, maxLength));
        rows.last['notifications'] = publications;
      }

      final previousLogAppState = globalState.appState;
      try {
        for (final count in [100, 500, 1000, 5000, 10000]) {
          globalState.appState = AppState(
            viewSize: Size.zero,
            brightness: Brightness.dark,
            version: 1,
            requests: FixedList(maxLength),
            logs: FixedList(maxLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          );
          final container = ProviderContainer();
          final events = [
            for (var i = 0; i < count; i++)
              Log(
                logLevel: LogLevel.info,
                payload: '[APP] synthetic-entry-$i',
                dateTime: '2026-12-18T00:00:00Z',
              ),
          ];
          var notifications = 0;
          container.listen(logsProvider, (_, _) => notifications++);
          final logs = container.read(logsProvider.notifier);
          final retained = math.min(count, maxLength);
          try {
            var batchNotifications = 0;
            await sample(
              'logs-batched-ingest',
              count,
              () async {
                logs.clearLogs();
                final before = notifications;
                for (final event in events) {
                  logs.addLog(event);
                }
                await Future<void>.delayed(Duration.zero);
                batchNotifications = notifications - before;
                final result = container.read(logsProvider).list;
                if (result.length != retained ||
                    result.last.payload !=
                        '[APP] synthetic-entry-${count - 1}') {
                  throw StateError(
                    'Log history exceeded its bound or lost its newest row',
                  );
                }
                return result.length;
              },
              retained,
              warmups: 1,
              measurements: 5,
            );
            rows.last['notifications_per_batch'] = batchNotifications;

            var query = 0;
            await sample(
              'logs-filter-retained-window',
              count,
              () async {
                final index = count - 1 - query++ % retained;
                container.read(logsSearchProvider.notifier).state =
                    'synthetic-entry-$index';
                final result = container.read(filteredLogsProvider);
                if (result.length != 1 ||
                    result.single.payload != '[APP] synthetic-entry-$index') {
                  throw StateError('Log filtering returned an unexpected row');
                }
                return result.length;
              },
              1,
              warmups: 2,
              measurements: 7,
            );
          } finally {
            container.dispose();
          }
        }
      } finally {
        globalState.appState = previousLogAppState;
      }

      for (final count in [100, 500, 1000, 5000]) {
        final liveConnections = [
          for (var i = 0; i < count; i++)
            TrackerInfo(
              id: '$i',
              upload: i * 17,
              download: (count - i) * 23,
              start: DateTime.utc(2026).add(Duration(seconds: i)),
              metadata: Metadata(process: 'worker-$i'),
              chains: const ['DIRECT'],
              rule: 'MATCH',
              rulePayload: 'fixture-$i',
              uploadSpeed: i % 1024,
              downloadSpeed: (count - i) % 1024,
            ),
        ];
        final container = ProviderContainer();
        container.read(connectionsSortProvider.notifier).state =
            ConnectionsSortType.realTimeSpeed;
        container.read(connectionsSearchProvider.notifier).state = 'worker-';
        var refresh = 0;
        try {
          await sample('connections-refresh-filter-sort', count, () async {
            // A fresh snapshot mirrors Core polling and invalidates the
            // computed list without requiring a live Core or network.
            container.read(connectionsProvider.notifier).state =
                List<TrackerInfo>.of(liveConnections);
            final result = container.read(filteredConnectionsProvider);
            refresh++;
            if (result.length != count) {
              throw StateError('A matching connection was lost');
            }
            return result.length;
          }, count);
          rows.last['refreshes'] = refresh;
        } finally {
          container.dispose();
        }
      }

      for (final count in [100, 500, 1000, 5000]) {
        final encoded = jsonEncode({
          'connections': [
            for (var i = 0; i < count; i++)
              {
                'id': 'connection-$i',
                'upload': i * 1024,
                'download': i * 2048,
                'start': '2026-12-17T00:00:00Z',
                'metadata': {
                  'network': 'tcp',
                  'sourceIP': '10.0.0.2',
                  'sourcePort': '54321',
                  'destinationIP': '192.0.2.1',
                  'destinationPort': '443',
                  'host': 'node-$i.example.test',
                  'process': 'fixture-$i',
                },
                'chains': ['proxy', 'direct'],
                'rule': 'MATCH',
                'rulePayload': 'fixture',
              },
          ],
        });
        final payloadBytes = encoded.length;
        final originalInterface = clashCore.clashInterface;
        clashCore.clashInterface = _ConnectionSnapshotInterface(encoded, count);
        try {
          await sample(
            'connections-count-flutter-wrapper',
            count,
            () => clashCore.getConnectionCount(),
            count,
            warmups: 2,
            measurements: 7,
          );
          rows.last['payload_bytes'] = payloadBytes;
        } finally {
          clashCore.clashInterface = originalInterface;
        }
        await sample(
          'connections-snapshot-decode-main',
          count,
          () async => _decodeConnectionSnapshot(encoded).length,
          count,
          warmups: 2,
          measurements: 7,
        );
        rows.last['payload_bytes'] = payloadBytes;
        await sample(
          'connections-snapshot-decode-isolate',
          count,
          () async => (await Isolate.run(
            () => _decodeConnectionSnapshot(encoded),
          )).length,
          count,
          warmups: 2,
          measurements: 7,
        );
        rows.last['payload_bytes'] = payloadBytes;
        await sample(
          'connections-count-snapshot-decode-main',
          count,
          () async => _countConnectionSnapshot(encoded),
          count,
          warmups: 2,
          measurements: 7,
        );
        rows.last['payload_bytes'] = payloadBytes;
        await sample(
          'connections-count-snapshot-decode-isolate',
          count,
          () async => Isolate.run(() => _countConnectionSnapshot(encoded)),
          count,
          warmups: 2,
          measurements: 7,
        );
        rows.last['payload_bytes'] = payloadBytes;
      }

      final directory = await Directory.systemTemp.createTemp('fluxora_perf_');
      try {
        final file = File('${directory.path}/preferences.json');
        final store = PortablePrefsStore(file);
        final value = List.filled(512 * 1024, 'x').join();
        var revision = 0;
        await sample('portable-write-flushed', value.length, () async {
          final next = '$value${revision++}';
          if (!await store.setValue('String', 'flutter.fixture', next)) {
            throw StateError('Write failed');
          }
          final restored = jsonDecode(await file.readAsString()) as Map;
          return restored['flutter.fixture'] == next ? 1 : 0;
        }, 1);
      } finally {
        await directory.delete(recursive: true);
      }
      final label = Platform.environment['FLUXORA_BENCH_LABEL'] ?? 'sample';
      if (!RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(label)) {
        throw ArgumentError(label);
      }
      final outputPath = Platform.environment['FLUXORA_BENCH_OUTPUT'];
      final file = File(outputPath ?? 'build/comprehensive/$label.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'mode': 'Flutter test host JIT; not release frame timing',
          'dart': Platform.version,
          'platform': Platform.operatingSystem,
          'rss_at_end_bytes': ProcessInfo.currentRss,
          'rows': rows,
        }),
      );
    },
    skip: Platform.environment['FLUXORA_COMPREHENSIVE_BENCH'] != '1',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
