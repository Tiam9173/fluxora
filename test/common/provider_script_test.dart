import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/aggregate_merge.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/models/models.dart';

void main() {
  test('provider read status keeps parse and transport failures distinct', () {
    expect(
      providerReadStatusForError(const FormatException('bad yaml')),
      ProviderReadStatus.parseFailure,
    );
    expect(
      providerReadStatusForError(StateError('offline')),
      ProviderReadStatus.unreadable,
    );
  });

  test(
    'provider groups retain their source scope during aggregate merge',
    () async {
      final source = <String, dynamic>{
        'proxies': [
          {'name': 'Local', 'type': 'direct'},
        ],
        'proxy-providers': {
          'first': {
            'type': 'inline',
            'payload': [
              {'name': 'HK', 'type': 'trojan'},
              {'name': 'US', 'type': 'ss'},
            ],
          },
          'second': {
            'type': 'inline',
            'payload': [
              {'name': 'HK', 'type': 'ss'},
            ],
          },
        },
        'proxy-groups': [
          {
            'name': 'One',
            'type': 'select',
            'use': ['first'],
            'filter': r'(?i)^hk$',
          },
          {
            'name': 'Two',
            'type': 'select',
            'use': ['second'],
            'proxies': ['DIRECT'],
          },
          {
            'name': 'All',
            'type': 'url-test',
            'include-all-providers': true,
            'exclude-filter': r'^US$',
          },
          {'name': 'Inline', 'type': 'select', 'include-all-proxies': true},
        ],
        'rules': ['MATCH,One'],
      };
      final output = await materializeProviderNodes(
        source,
        (definition) async =>
            (definition['payload'] as List).cast<Map<String, dynamic>>(),
        flattenGroups: true,
      );
      final groups = output['proxy-groups'] as List;
      expect(groups[0]['proxies'], ['HK']);
      expect(groups[1]['proxies'], ['DIRECT', 'HK[second]']);
      expect(groups[2]['proxies'], ['HK', 'HK[second]']);
      expect(groups[3]['proxies'], ['Local']);
      expect(output.containsKey('proxy-providers'), false);
      expect((source['proxy-groups'] as List).first['use'], ['first']);
      final aggregate = <String, dynamic>{'proxy-groups': [], 'rules': []};
      await mergeAggregateMembers(aggregate, [
        AggregateMemberConfig(
          profile: const Profile(
            id: 'provider-member',
            autoUpdateDuration: Duration.zero,
          ),
          config: output,
          alias: 'Member',
        ),
      ], resolveRuleProviderPath: (_, _) async => null);
      final merged = aggregate['proxy-groups'] as List;
      expect(merged[0]['proxies'], ['[Member] HK']);
      expect(merged[1]['proxies'], ['DIRECT', '[Member] HK[second]']);
      expect(merged[2]['proxies'], ['[Member] HK', '[Member] HK[second]']);
      expect(aggregate['rules'], ['MATCH,[Member] One']);
      expect(
        merged.any(
          (g) => g.containsKey('use') || g.containsKey('include-all-providers'),
        ),
        false,
      );
    },
  );

  test(
    'snapshot refresh preserves the source and does not reuse old nodes',
    () async {
      final source = <String, dynamic>{
        'proxy-providers': {
          'remote': {'type': 'http'},
        },
      };
      var version = 0;
      Future<List<Map<String, dynamic>>> load(Map _) async => [
        {'name': 'node-${++version}'},
      ];
      final first = await materializeProviderNodes(
        source,
        load,
        flattenGroups: true,
      );
      final second = await materializeProviderNodes(
        source,
        load,
        flattenGroups: true,
      );
      expect((first['proxies'] as List).single['name'], 'node-1');
      expect((second['proxies'] as List).single['name'], 'node-2');
      expect(source.containsKey('proxies'), false);
    },
  );

  test(
    'provider materialization reads in bounded parallel batches and preserves order',
    () async {
      const count = 8;
      final providers = <String, Map<String, String>>{
        for (var i = 0; i < count; i++)
          'provider-$i': {'type': 'http', 'marker': '$i'},
      };
      final gates = List.generate(count, (_) => Completer<void>());
      final started = List.generate(count, (_) => Completer<void>());
      var active = 0;
      var maxActive = 0;
      final loading = materializeProviderNodes(
        {
          'proxy-providers': providers,
          'proxy-groups': [
            {'name': 'All', 'type': 'select', 'use': providers.keys.toList()},
          ],
        },
        (definition) async {
          final index = int.parse((definition['marker'] as String?) ?? '0');
          active++;
          if (active > maxActive) maxActive = active;
          started[index].complete();
          await gates[index].future;
          active--;
          return [
            {'name': 'node-$index', 'type': 'socks5'},
          ];
        },
        flattenGroups: true,
      );

      // The first four providers start together; the next batch waits until
      // those reads finish, bounding outbound work while reducing cold-read
      // latency from serial sum to the slowest read in each batch.
      await Future.wait(started.take(4).map((event) => event.future));
      expect(started.skip(4).every((event) => !event.isCompleted), isTrue);
      for (final i in [3, 1, 0, 2]) {
        gates[i].complete();
      }
      await Future.wait(started.skip(4).map((event) => event.future));
      for (final i in [7, 5, 6, 4]) {
        gates[i].complete();
      }

      final output = await loading;
      expect(maxActive, 4);
      final orderedNames = [for (var i = 0; i < count; i++) 'node-$i'];
      expect(
        (output['proxies'] as List).map((node) => node['name']),
        orderedNames,
      );
      expect((output['proxy-groups'] as List).single['proxies'], orderedNames);
    },
  );

  test(
    'provider materialization returns on first read failure in a batch',
    () async {
      final slowRead = Completer<void>();
      final slowReadStarted = Completer<void>();
      final source = <String, dynamic>{
        'proxy-providers': {
          'slow': {'type': 'http', 'marker': 'slow'},
          'failed': {'type': 'http', 'marker': 'failed'},
        },
      };
      final loading = materializeProviderNodes(source, (definition) async {
        if (definition['marker'] == 'slow') {
          slowReadStarted.complete();
          await slowRead.future;
          return [
            {'name': 'late-node'},
          ];
        }
        throw StateError('offline');
      });

      await slowReadStarted.future;
      try {
        await expectLater(
          loading.timeout(const Duration(seconds: 1)),
          throwsStateError,
        );
      } finally {
        slowRead.complete();
      }
      await Future<void>.delayed(Duration.zero);
      expect(source.containsKey('proxies'), isFalse);
    },
  );

  test(
    'provider input preserves source, TLS identity and chain references',
    () async {
      final source = <String, dynamic>{
        'proxies': [
          {'name': 'entry', 'type': 'direct'},
        ],
        'proxy-providers': {
          'source': {'type': 'inline'},
        },
      };
      final output = await materializeProviderNodes(
        source,
        (_) async => [
          {'name': 'entry', 'type': 'socks5', 'server': 'entry.example.test'},
          {
            'name': 'exit',
            'type': 'trojan',
            'server': 'tls.example.test',
            'sni': 'tls.example.test',
            'dialer-proxy': 'entry',
            'skip-cert-verify': false,
          },
        ],
      );
      final nodes = output['proxies'] as List;
      expect(nodes.map((node) => node['name']), [
        'entry',
        'entry[source]',
        'exit',
      ]);
      expect(nodes.last['dialer-proxy'], 'entry[source]');
      expect(nodes.last['server'], 'tls.example.test');
      expect(nodes.last['sni'], 'tls.example.test');
      expect(nodes.last['skip-cert-verify'], false);
      expect(source['proxies'], hasLength(1));
      expect(output['proxy-providers'], source['proxy-providers']);
    },
  );

  test('provider-aware scripts run once without downloading', () async {
    var calls = 0;
    final source = <String, dynamic>{
      'proxy-providers': {
        'source': {'type': 'http'},
      },
    };
    final output = await evaluateProviderScript(source, (input) async {
      calls++;
      return input;
    }, (_) async => throw StateError('unexpected download'));
    expect(output, source);
    expect(calls, 1);
  });

  test(
    'missing-inline-node scripts can use provider-only subscriptions',
    () async {
      var calls = 0;
      final output = await evaluateProviderScript(
        {
          'proxy-providers': {
            'source': {'type': 'http'},
          },
        },
        (input) async {
          calls++;
          if (input['proxies'] == null) throw StateError('配置文件中未找到任何代理节点');
          return {
            'proxies': input['proxies'],
            'rules': ['MATCH,PROXY'],
          };
        },
        (_) async => [
          {'name': 'node', 'type': 'socks5', 'server': 'fixture.invalid'},
        ],
      );
      expect(calls, 2);
      expect(output['proxies'], hasLength(1));
    },
  );

  test(
    'the Mihomo script provider error with guidance retries provider-only input',
    () async {
      var calls = 0;
      var reads = 0;
      final output = await evaluateProviderScript(
        {
          'proxy-providers': {
            'source': {'type': 'http'},
          },
        },
        (input) async {
          calls++;
          if (input['proxies'] == null) {
            throw StateError(
              'JS Script Error: runtime @984:15: '
              '配置文件中未找到任何代理节点，请使用机场提供的配置文件进行覆写',
            );
          }
          return {'proxies': input['proxies']};
        },
        (_) async {
          reads++;
          return [
            {'name': 'node', 'type': 'socks5', 'server': 'fixture.invalid'},
          ];
        },
      );

      expect(calls, 2);
      expect(reads, 1);
      expect(output['proxies'], hasLength(1));
    },
  );

  test('syntax errors do not trigger downloads or execute twice', () async {
    await expectLater(
      evaluateProviderScript(
        {
          'proxy-providers': {
            'source': {'type': 'http'},
          },
        },
        (_) async => throw const FormatException('unexpected token'),
        (_) async => throw StateError('unexpected download'),
      ),
      throwsFormatException,
    );
  });

  test(
    'ordinary errors mentioning proxies do not trigger provider retries',
    () async {
      var evaluations = 0;
      var reads = 0;
      await expectLater(
        evaluateProviderScript(
          {
            'proxy-providers': {
              'source': {'type': 'http'},
            },
          },
          (_) async {
            evaluations++;
            throw StateError(
              'HTTP request failed: no proxies returned by endpoint',
            );
          },
          (_) async {
            reads++;
            return const [];
          },
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'HTTP request failed: no proxies returned by endpoint',
          ),
        ),
      );
      expect(evaluations, 1);
      expect(reads, 0);
    },
  );

  test(
    'the fixed redacted missing-node diagnostic still retries once',
    () async {
      var evaluations = 0;
      var reads = 0;
      final output = await evaluateProviderScript(
        {
          'proxy-providers': {
            'source': {'type': 'http'},
          },
        },
        (input) async {
          evaluations++;
          if (evaluations == 1) {
            throw StateError('JS Script Error: runtime: no proxy nodes');
          }
          return input;
        },
        (_) async {
          reads++;
          return [
            {'name': 'fixture', 'type': 'socks5', 'server': 'fixture.invalid'},
          ];
        },
      );
      expect(evaluations, 2);
      expect(reads, 1);
      expect((output['proxies'] as List).single['name'], 'fixture');
    },
  );

  test(
    'duplicate renamed provider nodes fail before corrupting references',
    () async {
      await expectLater(
        materializeProviderNodes(
          {
            'proxy-providers': {
              'source': {'type': 'inline'},
            },
          },
          (_) async => [
            {'name': 'same'},
            {'name': 'same'},
          ],
        ),
        throwsFormatException,
      );
    },
  );

  test('a failed provider does not publish a partial snapshot', () async {
    final source = <String, dynamic>{
      'proxy-providers': {
        'first': {'type': 'inline'},
        'second': {'type': 'http'},
      },
    };
    var calls = 0;
    await expectLater(
      materializeProviderNodes(source, (_) async {
        if (++calls == 2) throw StateError('offline');
        return [
          {'name': 'first'},
        ];
      }),
      throwsStateError,
    );
    expect(source.containsKey('proxies'), false);
  });
}
