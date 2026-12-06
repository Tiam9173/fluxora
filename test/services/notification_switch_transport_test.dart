import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/plugins/notification_switch_transport.dart';

void main() {
  test(
    'notification rejects inactive selections after a mode change',
    () async {
      for (final mode in ['rule', 'direct']) {
        var changed = false;
        final handle = switchCardHandler((raw) async {
          final action = jsonDecode(raw) as Map;
          if (action['method'] == 'changeProxy') changed = true;
          return jsonEncode({
            'code': 0,
            'data': action['method'] == 'getMode' ? mode : '',
          });
        });
        await expectLater(
          handle(
            const MethodCall('select', {'group': 'GLOBAL', 'node': 'node'}),
          ),
          throwsA(isA<PlatformException>()),
        );
        expect(changed, isFalse);
      }
    },
  );

  test(
    'notification does not guess a routing mode before core is ready',
    () async {
      final handle = switchCardHandler(
        (raw) async => jsonEncode({'code': 0, 'data': ''}),
      );
      await expectLater(
        handle(const MethodCall('groups')),
        throwsA(isA<PlatformException>()),
      );
    },
  );

  for (final scenario in [
    ('rule', ['Z main', 'A auto']),
    ('global', ['GLOBAL', 'Z main', 'A auto']),
    ('direct', <String>[]),
  ]) {
    test(
      'notification groups follow configuration order in ${scenario.$1}',
      () async {
        final handle = switchCardHandler((raw) async {
          final action = jsonDecode(raw) as Map;
          return jsonEncode({
            'code': 0,
            'data': switch (action['method']) {
              'getMode' => scenario.$1,
              'getProxies' => {
                'A auto': {
                  'name': 'A auto',
                  'type': 'URLTest',
                  'all': ['node'],
                },
                'Hidden': {
                  'name': 'Hidden',
                  'type': 'Selector',
                  'hidden': true,
                  'all': ['node'],
                },
                'GLOBAL': {
                  'name': 'GLOBAL',
                  'type': 'Selector',
                  'all': [
                    'DIRECT',
                    'Z main',
                    'Hidden',
                    'A auto',
                    'Z main',
                    'node',
                  ],
                },
                'Z main': {
                  'name': 'Z main',
                  'type': 'Selector',
                  'all': ['A auto', 'node'],
                },
                'node': {'name': 'node', 'type': 'VLESS'},
                'DIRECT': {'name': 'DIRECT', 'type': 'Direct'},
              },
              'getExternalProviders' => '[]',
              _ => throw StateError('unexpected action'),
            },
          });
        });
        final result = jsonDecode(
          await handle(const MethodCall('groups')) as String,
        );
        expect(result['mode'], scenario.$1);
        expect(result['groupNames'], scenario.$2);
        // Mode filtering must not remove nested group/node data from the snapshot.
        expect(result['proxies']['Z main']['all'], ['A auto', 'node']);
        if (scenario.$1 != 'direct') {
          final expanded = jsonDecode(
            await handle(const MethodCall('groups', {'show-hidden': 'true'}))
                as String,
          );
          expect(expanded['groupNames'], [
            if (scenario.$1 == 'global') 'GLOBAL',
            'Z main',
            'Hidden',
            'A auto',
          ]);
        }
      },
    );
  }

  test(
    'duplicate provider names do not display another source history',
    () async {
      final handle = switchCardHandler((raw) async {
        final action = jsonDecode(raw) as Map;
        return jsonEncode({
          'code': 0,
          'data': switch (action['method']) {
            'getMode' => 'rule',
            'getProxies' => {
              'Group': {
                'all': ['same'],
              },
            },
            'getExternalProviders' => jsonEncode([
              {
                'proxies': [
                  {
                    'name': 'same',
                    'history': [
                      {'delay': 22},
                    ],
                  },
                ],
              },
              {
                'proxies': [
                  {
                    'name': 'same',
                    'history': [
                      {'delay': 900},
                    ],
                  },
                ],
              },
            ]),
            _ => throw StateError('unexpected action'),
          },
        });
      });
      final result = jsonDecode(
        await handle(const MethodCall('groups')) as String,
      );
      expect(result['proxies']['same']['history'], isEmpty);
      expect(result['proxies']['Group']['all'], ['same']);
    },
  );

  test(
    'notification test respects the configured application timeout',
    () async {
      final handle = switchCardHandler((raw) async {
        final action = jsonDecode(raw) as Map;
        expect(jsonDecode(action['data'] as String)['timeout'], 20000);
        return jsonEncode({
          'code': 0,
          'data': jsonEncode({
            'name': 'node',
            'value': -1,
            'url': 'https://fixture.invalid',
          }),
        });
      }, testTimeoutMillis: () => 20000);
      expect(
        await handle(
          const MethodCall('delay', {
            'node': 'node',
            'url': 'https://fixture.invalid',
          }),
        ),
        -1,
      );
    },
  );

  test(
    'notification card uses internal actions with exact node names',
    () async {
      final actions = <Map<String, dynamic>>[];
      final handle = switchCardHandler((raw) async {
        final action = jsonDecode(raw) as Map<String, dynamic>;
        actions.add(action);
        return jsonEncode({
          'code': 0,
          'data': switch (action['method']) {
            'getMode' => 'rule',
            'getProxies' => {
              'group': {
                'all': ['节点 A+ B'],
              },
            },
            'getExternalProviders' =>
              '[{"proxies":[{"name":"节点 A+ B","history":[{"delay":28}]}]}]',
            'asyncTestDelay' =>
              '{"name":"节点 A+ B","url":"https://fixture.invalid","value":28}',
            _ => '',
          },
        });
      });
      const group = {'group': '测试 / 策略'};
      const selection = {...group, 'node': '节点 A+ B'};
      final snapshot = jsonDecode(
        (await handle(const MethodCall('groups'))) as String,
      );
      expect(snapshot['proxies'], {
        'group': {
          'all': ['节点 A+ B'],
        },
        '节点 A+ B': {
          'name': '节点 A+ B',
          'history': [
            {'delay': 28},
          ],
        },
      });
      expect(await handle(const MethodCall('select', selection)), isNull);
      expect(await handle(const MethodCall('unlock', group)), isNull);
      expect(
        await handle(
          const MethodCall('delay', {
            'node': '节点 A+ B',
            'group': '测试 / 策略',
            'url': 'https://fixture.invalid',
          }),
        ),
        28,
      );
      expect(actions.map((action) => action['method']), [
        'getMode',
        'getProxies',
        'getExternalProviders',
        'getMode',
        'changeProxy',
        'getMode',
        'changeProxy',
        'asyncTestDelay',
      ]);
      expect(jsonDecode(actions[4]['data'] as String), {
        'group-name': '测试 / 策略',
        'proxy-name': '节点 A+ B',
        'persist': true,
      });
      expect(jsonDecode(actions[6]['data'] as String)['proxy-name'], '');
      expect(jsonDecode(actions[7]['data'] as String)['timeout'], 10000);
      expect(jsonDecode(actions[7]['data'] as String)['group-name'], '测试 / 策略');
      await expectLater(
        handle(const MethodCall('shutdown')),
        throwsA(isA<MissingPluginException>()),
      );
      await expectLater(
        handle(const MethodCall('select', group)),
        throwsA(isA<PlatformException>()),
      );
      expect(actions, hasLength(8));
    },
  );
}
