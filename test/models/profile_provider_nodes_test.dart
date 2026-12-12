import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:yaml/yaml.dart';

import '../support/manual_profile_fixture.dart';

class _ProviderCore extends Fake implements ClashHandlerInterface {
  final requests = <Map<String, dynamic>>[];
  bool fail = false;

  @override
  Future<String> validateConfig(String content, {String? ageSecretKey}) async {
    final config = loadYaml(content) as Map;
    final providers = config['proxy-providers'] as Map? ?? const {};
    for (final group in (config['proxy-groups'] as List).whereType<Map>()) {
      if ((group['proxies'] as List? ?? []).isNotEmpty &&
          providers.containsKey(group['name'])) {
        return 'Duplicate provider name';
      }
      for (final name in group['use'] as List? ?? []) {
        if (!providers.containsKey(name)) return 'Missing provider';
      }
    }
    return '';
  }

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.readProviderNodes);
    final request = jsonDecode(data as String) as Map<String, dynamic>;
    requests.add(request);
    if (fail) throw StateError('Provider node read timed out');
    return Result.success([
          {
            'name': 'Provider node',
            'type': 'trojan',
            'server': 'provider.example.invalid',
            'port': 443,
            'password': 'synthetic',
            'sni': 'tls.example.invalid',
          },
        ])
        as T;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ManualProfileFixture fixture;
  late _ProviderCore core;
  setUp(() async {
    fixture = ManualProfileFixture('provider-node-management');
    await fixture.init();
    await fixture.seed(0);
    core = _ProviderCore();
    clashCore.clashInterface = core;
  });
  tearDown(() async {
    System.platformOverride = null;
    await fixture.dispose();
  });

  Future<void> seed({bool mixed = false}) => fixture.configFile.writeAsString(
    jsonEncode({
      if (mixed)
        'proxies': [
          {
            'name': 'Manual node',
            'type': 'socks5',
            'server': 'localhost',
            'port': 1080,
          },
        ],
      'proxy-providers': {
        'Subscription': {
          'type': 'http',
          'url': 'https://fixture.invalid/subscription',
          'path': './original-provider.yaml',
        },
      },
      'proxy-groups': [
        {
          'name': 'Select',
          'type': 'select',
          'use': ['Subscription'],
        },
      ],
      'rules': ['MATCH,Select'],
    }),
  );

  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    test(
      'provider-only nodes load without activating a profile: $platform',
      () async {
        System.platformOverride = platform;
        await seed();
        final before = await fixture.configFile.readAsString();
        final nodes = await ManualProxyHelper.getProfileProxies(
          fixture.profile,
        );
        expect(nodes.map((node) => node['name']), ['Provider node']);
        expect(nodes.single['sni'], 'tls.example.invalid');
        expect(core.requests.single['prefer-cache'], true);
        expect(
          (core.requests.single['definition'] as Map)['path'],
          await appPath.getProvidersFilePath(
            fixture.profile.id,
            'proxies',
            'https://fixture.invalid/subscription',
          ),
        );
        expect(await fixture.configFile.readAsString(), before);
      },
    );
  }

  test('manual nodes do not hide provider nodes', () async {
    await seed(mixed: true);
    final nodes = await ManualProxyHelper.getProfileProxies(fixture.profile);
    expect(nodes.map((node) => node['name']), ['Manual node', 'Provider node']);
  });

  test('provider read failure is not an empty subscription', () async {
    await seed();
    core.fail = true;
    await expectLater(
      ManualProxyHelper.getProfileProxies(fixture.profile),
      throwsStateError,
    );
  });

  test('malformed subscription is not an empty subscription', () async {
    await fixture.configFile.writeAsString('proxies: [broken');
    await expectLater(
      ManualProxyHelper.getProfileProxies(fixture.profile),
      throwsA(anything),
    );
  });

  test(
    'same-name provider nodes preserve independent source identity',
    () async {
      await seed();
      final config = jsonDecode(await fixture.configFile.readAsString()) as Map;
      config['proxy-providers']['Other'] = {'type': 'inline', 'payload': []};
      await fixture.configFile.writeAsString(jsonEncode(config));
      final nodes = await ManualProxyHelper.getProfileNodes(fixture.profile);
      expect(nodes.map((node) => node.name), [
        'Provider node',
        'Provider node',
      ]);
      expect(nodes.map((node) => node.key).toSet(), hasLength(2));
      expect(nodes.every((node) => !node.isEditable), isTrue);
    },
  );

  for (final type in ['http', 'inline']) {
    test(
      'adding a manual node preserves a same-name $type provider and group',
      () async {
        await seed();
        final config =
            jsonDecode(await fixture.configFile.readAsString()) as Map;
        config['proxy-groups'][0]['name'] = 'Subscription';
        config['rules'] = ['MATCH,Subscription'];
        if (type == 'inline') {
          config['proxy-providers']['Subscription'] = {
            'type': 'inline',
            'payload': [
              {
                'name': 'Provider node',
                'type': 'socks5',
                'server': '127.0.0.1',
                'port': 1081,
              },
            ],
          };
        }
        final original = jsonEncode(config);
        await fixture.configFile.writeAsString(original);
        const manual = {
          'name': 'Manual node',
          'type': 'socks5',
          'server': 'localhost',
          'port': 1080,
        };
        await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          manual,
        ]);
        final saved = loadYaml(await fixture.configFile.readAsString()) as Map;
        final group = (saved['proxy-groups'] as List).single as Map;
        final providers = saved['proxy-providers'] as Map;
        expect(group['name'], 'Subscription');
        expect(group['proxies'], ['Manual node']);
        expect(providers.containsKey(group['name']), isFalse);
        expect(
          providers[(group['use'] as List).single],
          config['proxy-providers']['Subscription'],
        );
        expect(saved['rules'], ['MATCH,Subscription']);
        final nodes = await ManualProxyHelper.getProfileNodes(fixture.profile);
        expect(nodes.map((node) => node.name), [
          'Manual node',
          'Provider node',
        ]);
        expect(nodes.first.isEditable, isTrue);
        expect(await fixture.readStore(), [manual]);

        await fixture.configFile.writeAsString(original);
        await ManualProxyHelper.restoreManualProxies(fixture.profile);
        final restored = loadYaml(await fixture.configFile.readAsString());
        expect(restored, saved);
        const output = String.fromEnvironment('PROVIDER_NODE_FIXTURE_OUTPUT');
        if (type == 'inline' && output.isNotEmpty) {
          await Directory(output).create(recursive: true);
          await File(
            '$output/manual-provider.json',
          ).writeAsString(jsonEncode(saved));
        }
      },
    );
  }
}
