import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/node_details.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';

import 'node_fixture.dart';

export 'node_fixture.dart';

final _importInputs = <int, String>{};

/// Prepare these outside a measured frame so fixture encoding is not timed.
void prepareNodeImportFixtures() {
  for (final count in [100, 1000, 5000]) {
    _importInputs[count] = NodeScaleFixture(count).yaml;
  }
}

/// Mirrors the current import button's synchronous parse on the UI isolate.
Future<int> runSingleNodeImport(int count) async {
  final input = _importInputs[count];
  if (input == null) {
    throw StateError('Call prepareNodeImportFixtures before frame sampling.');
  }
  final nodes = ManualProxyHelper.parseMultipleLinks(input);
  if (nodes.length != count) throw StateError('Lost imported nodes.');
  return nodes.length;
}

/// Runs only synchronous client computations against synthetic, in-memory data.
///
/// The caller must pass a controller/ref from its isolated ProviderScope. This
/// never initializes a controller, applies a profile, probes nodes or calls Core.
/// The Profile runner measures rendering separately from these timed sections.
Future<Map<String, Object?>> runNodeScaleBenchmarks({
  required AppController controller,
  required WidgetRef ref,
  int samples = 30,
}) async {
  if (samples < 1) throw ArgumentError.value(samples, 'samples');
  final previousGroups = ref.read(groupsProvider);
  final previousDelays = ref.read(delayDataSourceProvider);
  final previousProviders = ref.read(providersProvider);
  final previousProfiles = ref.read(profilesProvider);
  if (ref.read(currentProfileProvider) == null) {
    throw StateError('The fixture must have an active in-memory profile.');
  }
  final container = ProviderScope.containerOf(
    controller.context,
    listen: false,
  );
  final rows = <Map<String, Object?>>[];
  var checksum = 0;

  void measure(
    String operation,
    int count,
    int Function(int iteration) action, {
    Map<String, Object?> details = const {},
  }) {
    final raw = <int>[];
    for (var iteration = -3; iteration < samples; iteration++) {
      final watch = Stopwatch()..start();
      checksum += action(iteration + 3);
      watch.stop();
      if (iteration >= 0) raw.add(watch.elapsedMicroseconds);
    }
    rows.add({
      'operation': operation,
      'nodes': count,
      ...details,
      ...nodeSampleSummary(raw),
    });
  }

  try {
    for (final count in [100, 1000, 5000]) {
      final fixture = NodeScaleFixture(count);
      final json = fixture.json;
      final yaml = fixture.yaml;
      measure('subscription/json-import', count, (_) {
        final parsed = ManualProxyHelper.parseMultipleLinks(json);
        if (parsed.length != count) throw StateError('Lost imported nodes.');
        return parsed.length;
      });
      measure('subscription/yaml-import', count, (_) {
        final parsed = ManualProxyHelper.parseMultipleLinks(yaml);
        if (parsed.length != count) throw StateError('Lost imported nodes.');
        return parsed.length;
      });
      measure('config/decodeNodeConfig', count, (_) {
        return (decodeNodeConfig(yaml)['proxies'] as List).length;
      });
      final proxyJson = [
        for (final node in fixture.nodes)
          <String, Object?>{'name': node['name'], 'type': node['type']},
      ];
      measure('model/Proxy.fromJson', count, (_) {
        return proxyJson.map(Proxy.fromJson).toList().length;
      });
      final proxies = proxyJson.map(Proxy.fromJson).toList();
      final groups = [
        for (var i = 0; i < 4; i++)
          Group(
            name: 'Group-$i',
            type: GroupType.Selector,
            all: proxies,
            now: proxies.first.name,
          ),
      ];
      ref.read(groupsProvider.notifier).value = groups;
      final url = ref.read(
        getRealTestUrlProvider('https://benchmark.invalid/generate_204'),
      );
      final initialDelays = {
        for (var i = 0; i < count; i++)
          proxies[i].name: i % 17 == 0 ? -1 : (count - i) % 400 + 1,
      };
      ref.read(delayDataSourceProvider.notifier).value = {url: initialDelays};
      measure('sort/controller/name', count, (_) {
        final sorted = controller.getSortProxies(
          proxies: proxies,
          sortType: ProxiesSortType.name,
        );
        if (sorted.first.name != 'Node-00001') {
          throw StateError('Unexpected name order.');
        }
        return sorted.length;
      });
      measure('sort/controller/delay', count, (_) {
        return controller
            .getSortProxies(
              proxies: proxies,
              sortType: ProxiesSortType.delay,
              testUrl: url,
            )
            .length;
      });
      measure('strategy-group/current-selection', count, (iteration) {
        final groupName = 'Group-${(iteration + 1) % groups.length}';
        controller.updateCurrentGroupName(groupName);
        final selected = ref.read(currentProfileProvider)?.currentGroupName;
        if (selected != groupName) {
          throw StateError('The current group selection was not updated.');
        }
        return groupName.length;
      }, details: {'groups': groups.length, 'scope': 'in-memory UI selection'});

      // Invalidate the production provider rather than timing its cache hit.
      const query = 'node-000';
      measure('search/filterGroupsState', count, (_) {
        container.invalidate(filterGroupsStateProvider(query));
        return ref
            .read(filterGroupsStateProvider(query))
            .value
            .fold(0, (total, group) => total + group.all.length);
      });

      var groupNotifications = 0;
      var delayNotifications = 0;
      var providerNotifications = 0;
      final groupSubscription = container.listen(
        groupsProvider,
        (_, _) => groupNotifications++,
      );
      final delaySubscription = container.listen(
        delayDataSourceProvider,
        (_, _) => delayNotifications++,
      );
      final providerSubscription = container.listen(
        providersProvider,
        (_, _) => providerNotifications++,
      );
      final leafNotifications = List.filled(math.min(count, 20), 0);
      final leaves = [
        for (var i = 0; i < leafNotifications.length; i++)
          container.listen(
            getDelayProvider(proxyName: proxies[i].name, testUrl: url),
            (_, _) => leafNotifications[i]++,
          ),
      ];
      try {
        measure('delay/single-node-update', count, (iteration) {
          ref
              .read(delayDataSourceProvider.notifier)
              .setDelay(
                Delay(
                  url: url,
                  name: proxies.first.name,
                  value: 1000 + iteration,
                ),
              );
          // Force the selected leaf providers to consume the new snapshot.
          for (var i = 0; i < leafNotifications.length; i++) {
            ref.read(
              getDelayProvider(proxyName: proxies[i].name, testUrl: url),
            );
          }
          return 1;
        });
        rows.last['delay_notifications_including_warmups'] = delayNotifications;
        rows.last['group_notifications'] = groupNotifications;
        rows.last['visible_leaf_notifications'] = [...leafNotifications];
        delayNotifications = 0;
        leafNotifications.fillRange(0, leafNotifications.length, 0);
        measure('delay/batch-results-update', count, (iteration) {
          ref.read(delayDataSourceProvider.notifier).setDelays([
            for (var i = 0; i < count; i++)
              Delay(
                url: url,
                name: proxies[i].name,
                value: 2000 + iteration + i,
              ),
          ]);
          for (var i = 0; i < leafNotifications.length; i++) {
            ref.read(
              getDelayProvider(proxyName: proxies[i].name, testUrl: url),
            );
          }
          return count;
        });
        rows.last['delay_notifications_including_warmups'] = delayNotifications;
        rows.last['group_notifications'] = groupNotifications;
        rows.last['visible_leaf_notifications'] = [...leafNotifications];

        final providerJson = [
          for (var i = 0; i < 4; i++)
            <String, Object?>{
              'name': 'Provider-$i',
              'type': 'Proxy',
              'vehicle-type': 'HTTP',
              'count': count,
              'update-at': '2026-01-01T00:00:00Z',
              'proxies': proxyJson,
            },
        ];
        measure('model/ExternalProvider.fromJson', count, (_) {
          return providerJson.map(ExternalProvider.fromJson).toList().length;
        });
        final providers = providerJson.map(ExternalProvider.fromJson).toList();
        ref.read(providersProvider.notifier).value = providers;
        providerNotifications = 0;
        measure('provider/snapshot-update', count, (iteration) {
          ref
              .read(providersProvider.notifier)
              .setProvider(
                providers.first.copyWith(
                  updateAt: DateTime.utc(2026, 1, 1, 0, 0, iteration + 1),
                ),
              );
          return providers.length;
        }, details: {'providers': providers.length});
        rows.last['provider_notifications_including_warmups'] =
            providerNotifications;
      } finally {
        for (final leaf in leaves) {
          leaf.close();
        }
        groupSubscription.close();
        delaySubscription.close();
        providerSubscription.close();
      }
      await Future<void>.delayed(Duration.zero);
    }
  } finally {
    ref.read(groupsProvider.notifier).value = previousGroups;
    ref.read(delayDataSourceProvider.notifier).value = previousDelays;
    ref.read(providersProvider.notifier).value = previousProviders;
    ref.read(profilesProvider.notifier).value = previousProfiles;
  }
  return {
    'schema': 1,
    'mode': kProfileMode
        ? 'Flutter Profile/AOT client computation'
        : kReleaseMode
        ? 'Flutter Release/AOT client computation'
        : 'Flutter Debug/JIT, diagnostic only',
    'platform': Platform.operatingSystem,
    'dart': Platform.version,
    'warmups': 3,
    'checksum': checksum,
    'rows': rows,
    'boundaries': [
      'Synthetic nodes; no Core, network requests or real subscription.',
      'No frames, scrolling or strategy-switch rendering in these durations.',
      'Provider notifications count includes warmups and is not a Widget count.',
      'P99 is the nearest-rank statistic; inspect sample count and raw samples.',
    ],
    'fixture_bytes': [
      for (final count in [100, 1000, 5000])
        {
          'nodes': count,
          'json': utf8.encode(NodeScaleFixture(count).json).length,
          'yaml': utf8.encode(NodeScaleFixture(count).yaml).length,
        },
    ],
  };
}
