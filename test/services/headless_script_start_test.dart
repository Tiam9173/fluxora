import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:code_forge/code_forge.dart';
import 'package:code_forge/src/rust/frb_generated.dart' show RustLibApi;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/startup_cancellation.dart';
import 'package:fluxora/clash/generated/clash_ffi.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/aether_wg_node.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/widgets.dart';
import 'package:yaml/yaml.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _node = {
  'name': 'HK',
  'type': 'trojan',
  'server': 'tls.example.test',
  'port': 443,
  'password': 'fixture',
  'sni': 'tls.example.test',
  'skip-cert-verify': false,
};
const _provider = {
  'type': 'http',
  'url': 'https://example.invalid/provider',
  'path': './provider.yaml',
};
const _script = '''function main(c) {
  if (!c.proxies || !c.proxies.length) throw new Error('no proxy nodes');
  c.proxies = c.proxies.map(n => ({...n, name: 'Renamed ' + n.name}));
  c['proxy-groups'] = [{name: 'Select', type: 'select', proxies: c.proxies.map(n => n.name)}];
  c.rules = ['MATCH,Select'];
  c['script-ran'] = true;
  return c;
}''';

class _Paths extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _Bindings extends Fake implements ClashFFI {}

class _ServiceCore extends ClashLibHandler {
  _ServiceCore() : super.withBindings(_Bindings());
  final profiles = <String, Map<String, dynamic>>{};
  final reads = <Map>[];
  List<Map<String, dynamic>> nodes = [_node];
  bool rejectProvider = false;
  bool rejectInit = false;
  String? initializedHome;

  @override
  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
  }) async => jsonDecode(jsonEncode(profiles[id])) as Map<String, dynamic>;

  @override
  Future<String> invokeAction(String actionParams, {Duration? timeout}) async {
    final action = jsonDecode(actionParams) as Map<String, dynamic>;
    if (action['method'] == 'initClash') {
      initializedHome =
          (jsonDecode(action['data'] as String) as Map)['home-dir'] as String?;
      return jsonEncode({...action, 'code': 0, 'data': !rejectInit});
    }
    expect(action['method'], 'readProviderNodes');
    expect(timeout, const Duration(seconds: 22));
    reads.add(jsonDecode(action['data'] as String) as Map);
    return jsonEncode({
      'id': action['id'],
      'method': action['method'],
      'code': rejectProvider ? -1 : 0,
      'data': rejectProvider ? 'provider unavailable' : nodes,
    });
  }
}

class _Scripts extends Fake implements RustLibApi {
  int calls = 0;
  @override
  Future<ScriptRun> crateApiScriptEvaluateScript({
    required String script,
    required String configJson,
    String? customOptions,
    required int token,
  }) async {
    calls++;
    final config = jsonDecode(configJson) as Map<String, dynamic>;
    if (script.contains('provider-aware')) {
      config['script-ran'] = true;
      return ScriptRun(config: jsonEncode(config), logs: [], elapsedMs: 0);
    }
    final nodes = config['proxies'] as List? ?? [];
    if (nodes.isEmpty) throw StateError('no proxy nodes');
    config['proxies'] = [
      for (final node in nodes)
        {...node as Map, 'name': 'Renamed ${node['name']}'},
    ];
    config['proxy-groups'] = [
      {
        'name': 'Select',
        'type': 'select',
        'proxies': [for (final node in config['proxies']) node['name']],
      },
    ];
    config['rules'] = ['MATCH,Select'];
    config['script-ran'] = true;
    return ScriptRun(config: jsonEncode(config), logs: [], elapsedMs: 0);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const nativeScript = String.fromEnvironment('SCRIPT_DLL');
  final scripts = _Scripts();
  late _ServiceCore serviceCore;
  final originalPaths = PathProviderPlatform.instance;
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    if (nativeScript.isEmpty) {
      RustLib.initMock(api: scripts);
    } else {
      await RustLib.init(externalLibrary: ExternalLibrary.open(nativeScript));
    }
    await AppLocalizations.load(const Locale('en'));
    await preferences.sharedPreferencesCompleter.future;
  });
  tearDownAll(() {
    RustLib.dispose();
    PathProviderPlatform.instance = originalPaths;
  });
  setUp(() {
    scripts.calls = 0;
    // Do not initialize clashCore or an AppController before this cold start.
    System.platformOverride = 'android';
    globalState.isService = true;
    serviceCore = _ServiceCore();
    ClashLibHandler.instanceOverride = serviceCore;
    serviceCore.profiles['cold-start'] = {
      'proxies': [_node],
      'proxy-groups': [
        {
          'name': 'Select',
          'type': 'select',
          'proxies': ['HK'],
        },
      ],
      'rule': ['MATCH,Select'],
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('app'),
          (_) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), (call) async {
          expect(call.method, 'getPrivateDnsServerName');
          return '';
        });
    globalState.config = const Config(
      themeProps: ThemeProps(),
      currentProfileId: 'cold-start',
      profiles: [
        Profile(
          id: 'cold-start',
          label: 'Cold start',
          autoUpdateDuration: Duration(days: 1),
        ),
      ],
      scriptProps: ScriptProps(
        currentId: 'cold-start',
        scripts: [
          Script(id: 'cold-start', label: 'Cold start', content: _script),
        ],
      ),
    );
  });
  tearDown(() {
    System.platformOverride = null;
    globalState.isService = false;
    ClashLibHandler.instanceOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('app'), null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('service'), null);
  });

  test('setup reports Aether nodes to the carrier start path', () async {
    final aether = AetherWgNode.create('Local Aether');
    serviceCore.profiles['cold-start'] = {
      'proxies': [aether],
      'proxy-groups': [
        {
          'name': 'Select',
          'type': 'select',
          'proxies': [aether['name']],
        },
      ],
      'rule': ['MATCH,Select'],
    };
    var hasCarrier = false;

    await globalState.getSetupParams(
      pathConfig: const ClashConfig(),
      onCarrierNodes: (value) => hasCarrier = value,
    );

    expect(hasCarrier, isTrue);
  });

  for (final scriptMode in ['off', 'flatten', 'provider-aware']) {
    final scripted = scriptMode != 'off';
    for (final route in ['chain', 'warp', 'both']) {
      test(
        'provider node selection applies $route with script=$scriptMode',
        () async {
          final temp = await Directory.systemTemp.createTemp(
            'provider_routes_',
          );
          final priorChain = chainProxyManager.config;
          final priorWarp = warpManager.config;
          ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
          WarpManager.configFilePathOverride = '${temp.path}/warp.json';
          addTearDown(() async {
            ChainProxyManager.coreRunningOverride = null;
            ChainProxyManager.coreConfigReloadOverride = null;
            await chainProxyManager.updateConfig(
              (_) => priorChain,
              reloadCore: false,
            );
            await warpManager.updateConfig((_) => priorWarp, reloadCore: false);
            ChainProxyManager.configFilePathOverride = null;
            WarpManager.configFilePathOverride = null;
            await temp.delete(recursive: true);
          });
          serviceCore.nodes = [
            _node,
            {..._node, 'name': 'Exit'},
          ];
          serviceCore.profiles['cold-start'] = {
            'proxy-providers': {'remote': _provider},
            'proxy-groups': [
              {
                'name': 'Select',
                'type': 'select',
                'use': ['remote'],
              },
            ],
            'rule': ['MATCH,Select'],
          };
          globalState.config = globalState.config.copyWith(
            scriptProps: scriptMode == 'provider-aware'
                ? const ScriptProps(
                    currentId: 'aware',
                    scripts: [
                      Script(
                        id: 'aware',
                        label: 'provider-aware',
                        content:
                            'function main(c) { /* provider-aware */ c["script-ran"] = true; return c; }',
                      ),
                    ],
                  )
                : globalState.config.scriptProps,
            profiles: [
              globalState.config.profiles.single.copyWith(
                useScriptOverride: scripted,
              ),
            ],
          );
          final entry = scriptMode == 'flatten' ? 'Renamed HK' : 'HK';
          final exit = scriptMode == 'flatten' ? 'Renamed Exit' : 'Exit';
          await chainProxyManager.updateConfig(
            (_) => ChainProxyConfig(
              enable: route != 'warp',
              hop1Node: entry,
              hop2Node: exit,
            ),
            reloadCore: false,
          );
          await warpManager.updateConfig(
            (_) => WarpConfig(
              enable: route != 'chain',
              privateKey: base64Encode(List.filled(32, 1)),
              routingMode: WarpRoutingMode.warpOverProxy,
              defaultDialerProxy: entry,
            ),
            reloadCore: false,
          );
          await globalState.getSetupParams(
            pathConfig: const ClashConfig(),
            preferCachedProviderNodes: true,
          );
          final output = loadYaml(
            await File(await appPath.configFilePath).readAsString(),
          );
          final names = {
            'DIRECT',
            'REJECT',
            for (final p in [...?output['proxies'], ...?output['proxy-groups']])
              p['name'],
          };
          for (final proxy in output['proxies'] as List) {
            if (proxy['dialer-proxy'] case final String dialer) {
              expect(
                names,
                contains(dialer),
                reason: 'Core must resolve the selected provider hop',
              );
            }
          }
          if (route != 'chain') {
            final warp = (output['proxies'] as List).firstWhere(
              (p) => p['type'] == 'wireguard',
            );
            expect(warp['dialer-proxy'], entry);
          }
          if (scripted) {
            expect(output['script-ran'], true);
          }
          if (scriptMode == 'flatten') {
            expect(output['proxy-providers'], anyOf(isNull, isEmpty));
          } else {
            expect(
              output['proxy-providers']['remote']['url'],
              _provider['url'],
            );
            expect(
              serviceCore.profiles['cold-start']!.containsKey('proxies'),
              false,
            );
          }
          expect(serviceCore.reads, hasLength(1));
          expect(serviceCore.reads.single['prefer-cache'], true);
          if (route == 'warp') return;
          final appliedPath = await appPath.configFilePath;
          final beforeRejected = await File(appliedPath).readAsString();
          var reloads = 0;
          Future<void> reload() async {
            reloads++;
            await globalState.getSetupParams(
              pathConfig: const ClashConfig(),
              preferCachedProviderNodes: true,
            );
          }

          // Exercise the real persistence/reload transaction with isolated
          // provider data. A stale selection must restore the selected route.
          ChainProxyManager.coreRunningOverride = true;
          ChainProxyManager.coreConfigReloadOverride = reload;
          await expectLater(
            chainProxyManager.setFrontHopAt(0, 'Missing'),
            throwsFormatException,
          );
          expect(chainProxyManager.config.effectiveHop1, entry);
          expect(
            jsonDecode(
              await File('${temp.path}/chain.json').readAsString(),
            )['hop1Node'],
            entry,
          );
          expect(reloads, 2);
          expect(await File(appliedPath).readAsString(), beforeRejected);
        },
      );
    }
  }

  test(
    'inactive route drafts do not resolve stale saved provider hops',
    () async {
      final temp = await Directory.systemTemp.createTemp('provider_draft_');
      final priorChain = chainProxyManager.config;
      final priorWarp = warpManager.config;
      ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
      WarpManager.configFilePathOverride = '${temp.path}/warp.json';
      addTearDown(() async {
        await chainProxyManager.updateConfig(
          (_) => priorChain,
          reloadCore: false,
        );
        await warpManager.updateConfig((_) => priorWarp, reloadCore: false);
        ChainProxyManager.configFilePathOverride = null;
        WarpManager.configFilePathOverride = null;
        await temp.delete(recursive: true);
      });
      globalState.config = globalState.config.copyWith(
        profiles: [
          globalState.config.profiles.single.copyWith(useScriptOverride: false),
        ],
      );
      serviceCore.profiles['cold-start']!['proxy-providers'] = {
        'remote': _provider,
      };
      await chainProxyManager.updateConfig(
        (_) => const ChainProxyConfig(enable: true, hop1Node: 'Stale draft'),
        reloadCore: false,
      );
      await warpManager.updateConfig(
        (_) =>
            const WarpConfig(enable: true, defaultDialerProxy: 'Stale draft'),
        reloadCore: false,
      );
      await globalState.getSetupParams(
        pathConfig: const ClashConfig(),
        preferCachedProviderNodes: true,
      );
      expect(serviceCore.reads, isEmpty);
    },
  );

  test(
    'quick start initializes home before expanding a scripted provider',
    () async {
      final home = await appPath.homeDirPath;
      final marker = StateError('configuration preparation reached');
      await expectLater(
        serviceCore.quickStart(InitParams(homeDir: home, version: 1), () async {
          expect(serviceCore.initializedHome, home);
          throw marker;
        }, globalState.getCoreState()),
        throwsA(same(marker)),
      );
    },
  );

  test(
    'cancelled headless preparation never enters native quick start',
    () async {
      final cancellation = Completer<void>();
      await expectLater(
        serviceCore.quickStart(
          InitParams(homeDir: await appPath.homeDirPath, version: 1),
          () async {
            cancellation.complete();
            return SetupParams(
              selectedMap: {},
              testUrl: '',
              overrideTestUrl: false,
            );
          },
          globalState.getCoreState(),
          cancellation: cancellation,
        ),
        throwsA(isA<StartupCancelled>()),
      );
    },
  );

  test(
    'failed initialization never reads or replaces a configuration',
    () async {
      serviceCore.rejectInit = true;
      var prepared = false;
      await expectLater(
        serviceCore.quickStart(
          InitParams(homeDir: await appPath.homeDirPath, version: 1),
          () async {
            prepared = true;
            throw StateError('unexpected preparation');
          },
          globalState.getCoreState(),
        ),
        throwsA(isA<StateError>()),
      );
      expect(prepared, false);
      expect(serviceCore.reads, isEmpty);
    },
  );

  test(
    'cold service evaluates a script without creating the UI bridge',
    () async {
      expect(globalState.hasAppController, isFalse);
      final output = await globalState.handleEvaluate({
        'proxies': [_node],
      }, rethrowScriptErrors: true);
      expect(output['script-ran'], isTrue);
      expect(globalState.hasAppController, isFalse);
    },
  );

  for (final scripted in [false, true]) {
    test('cold setup writes inline config, script=$scripted', () async {
      globalState.config = globalState.config.copyWith(
        profiles: [
          globalState.config.profiles.single.copyWith(
            useScriptOverride: scripted,
          ),
        ],
      );
      await globalState.getSetupParams(pathConfig: const ClashConfig());
      final output = loadYaml(
        await File(await appPath.configFilePath).readAsString(),
      );
      expect(output['script-ran'], scripted ? true : null);
      expect(output['proxies'].single['name'], scripted ? 'Renamed HK' : 'HK');
      expect(output['proxies'].single['server'], _node['server']);
      expect(output['proxies'].single['sni'], _node['sni']);
      expect(output['proxies'].single['skip-cert-verify'], false);
      expect(serviceCore.reads, isEmpty);
    });
  }

  test('cold scripted provider uses the service transport', () async {
    serviceCore.profiles['cold-start'] = {
      'proxy-providers': {'remote': _provider},
      'proxy-groups': [
        {
          'name': 'Select',
          'type': 'select',
          'use': ['remote'],
        },
      ],
      'rule': ['MATCH,Select'],
    };
    await globalState.getSetupParams(
      pathConfig: const ClashConfig(),
      preferCachedProviderNodes: true,
    );
    final output = loadYaml(
      await File(await appPath.configFilePath).readAsString(),
    );
    expect(output['script-ran'], true);
    expect(output['proxies'].single['name'], 'Renamed HK');
    expect(output['proxies'].single['server'], _node['server']);
    expect(output['proxies'].single['sni'], _node['sni']);
    expect(output['proxies'].single['skip-cert-verify'], false);
    expect(output['proxy-groups'].single['proxies'], ['Renamed HK']);
    expect(serviceCore.reads, hasLength(1));
    expect(serviceCore.reads.single['prefer-cache'], true);
    expect(serviceCore.reads.single['definition'], {
      ..._provider,
      'path': await appPath.getProvidersFilePath(
        'cold-start',
        'proxies',
        _provider['url']!,
      ),
    });
    serviceCore.reads.clear();
    await globalState.getSetupParams(pathConfig: const ClashConfig());
    expect(serviceCore.reads.single['type'], 'http');
    expect(serviceCore.reads.single.containsKey('prefer-cache'), false);
  });

  test('provider failure preserves the previous running config', () async {
    serviceCore.rejectProvider = true;
    serviceCore.profiles['cold-start'] = {
      'proxy-providers': {'remote': _provider},
    };
    final running = File(await appPath.configFilePath);
    await running.parent.create(recursive: true);
    await running.writeAsString('previous running config');
    await expectLater(
      globalState.getSetupParams(pathConfig: const ClashConfig()),
      throwsA(isA<StateError>()),
    );
    expect(await running.readAsString(), 'previous running config');
  });

  test('cold aggregate materializes provider members without a UI', () async {
    final member = globalState.config.profiles.single.copyWith(
      id: 'member',
      label: 'Member',
    );
    await (await member.getFile()).writeAsString('provider member fixture');
    serviceCore.profiles['member'] = {
      'proxy-providers': {'remote': _provider},
      'proxy-groups': [
        {
          'name': 'Remote',
          'type': 'select',
          'use': ['remote'],
        },
      ],
      'rule': ['MATCH,Remote'],
    };
    globalState.config = globalState.config
        .copyWith(
          profiles: [...globalState.config.profiles, member],
          scriptProps: const ScriptProps(),
          aggregates: const [
            AggregateProfile(
              id: 'combined',
              name: 'Combined',
              baseProfileId: 'cold-start',
              memberIds: ['member'],
              mode: AggregateMode.full,
            ),
          ],
        )
        .withAggregateProfiles();
    globalState.config = globalState.config.copyWith(
      currentProfileId: globalState.config.aggregates.single.profileId,
    );
    await globalState.getSetupParams(
      pathConfig: const ClashConfig(),
      preferCachedProviderNodes: true,
    );
    final output = loadYaml(
      await File(await appPath.configFilePath).readAsString(),
    );
    expect(
      (output['proxies'] as List).map((node) => node['name']),
      contains('[Member] HK'),
    );
    expect(serviceCore.reads, hasLength(1));
    expect(serviceCore.reads.single['definition'], {
      ..._provider,
      'path': await appPath.getProvidersFilePath(
        'member',
        'proxies',
        _provider['url']!,
      ),
    });
    expect(serviceCore.reads.single['prefer-cache'], true);
    expect(globalState.hasAppController, false);
  });

  test('cold setup remaps script-renamed selections without a UI', () async {
    globalState.config = globalState.config.copyWith(
      profiles: [
        globalState.config.profiles.single.copyWith(
          selectedMap: {'Select': '[Source] HK'},
        ),
      ],
    );
    final params = await globalState.getSetupParams(
      pathConfig: const ClashConfig(),
    );
    expect(params.selectedMap['Select'], 'Renamed HK');
    expect(globalState.hasAppController, false);
  });

  for (final (mode, scripted) in [
    (AggregateMode.nodePool, false),
    (AggregateMode.nodePool, true),
    (AggregateMode.custom, true),
    (AggregateMode.full, true),
  ]) {
    test(
      'aggregate runs one script on every node, mode=$mode script=$scripted',
      () async {
        final base = globalState.config.profiles.single.copyWith(
          useScriptOverride: scripted,
        );
        final member = base.copyWith(
          id: 'pool-member',
          label: 'Member',
          useScriptOverride: true,
          scriptId: 'cold-start',
        );
        final file = await member.getFile();
        await file.writeAsString('original member subscription');
        if (mode != AggregateMode.nodePool) {
          serviceCore.profiles[base.id] = {
            'proxy-providers': {'base': _provider},
            'proxy-groups': [
              {
                'name': 'Select',
                'type': 'select',
                'use': ['base'],
              },
            ],
            'rule': ['MATCH,Select'],
          };
        }
        serviceCore.profiles[member.id] = {
          'proxies': [
            {..._node, 'name': 'US'},
          ],
          'proxy-groups': [
            {
              'name': 'Other',
              'type': 'select',
              'proxies': ['US'],
            },
          ],
          'rule': ['MATCH,Other'],
        };
        globalState.config = globalState.config
            .copyWith(
              profiles: [base, member],
              aggregates: [
                AggregateProfile(
                  id: 'pool',
                  name: 'Pool',
                  baseProfileId: base.id,
                  memberIds: [member.id],
                  mode: mode,
                  scriptTiming: AggregateScriptTiming.before,
                  mergeMemberScripts: true,
                ),
              ],
            )
            .withAggregateProfiles();
        globalState.config = globalState.config.copyWith(
          currentProfileId: globalState.config.aggregates.single.profileId,
        );
        await globalState.getSetupParams(
          pathConfig: const ClashConfig(),
          preferCachedProviderNodes: true,
        );
        final output = loadYaml(
          await File(await appPath.configFilePath).readAsString(),
        );
        expect(output['proxy-groups'], hasLength(1));
        expect(output['proxy-groups'][0]['name'], 'Select');
        expect(
          output['proxy-groups'][0]['proxies'],
          scripted
              ? ['Renamed HK', 'Renamed [Member] US']
              : ['HK', '[Member] US'],
        );
        expect(output['rules'], contains('MATCH,Select'));
        expect(output['rules'], isNot(contains('MATCH,Other')));
        expect(output['proxies'], hasLength(2));
        if (nativeScript.isEmpty) expect(scripts.calls, scripted ? 1 : 0);
        expect(await file.readAsString(), 'original member subscription');
        expect(globalState.config.profiles.first, base);
      },
    );
  }

  test('node pool keeps only groups required by member dialers', () async {
    final base = globalState.config.profiles.single;
    final member = base.copyWith(id: 'dialer-member', label: 'Member');
    await (await member.getFile()).writeAsString('dialer subscription');
    serviceCore.profiles[member.id] = {
      'proxies': [
        {..._node, 'name': 'Exit', 'dialer-proxy': 'Transit'},
        {..._node, 'name': 'Entry'},
      ],
      'proxy-groups': [
        {
          'name': 'Transit',
          'type': 'select',
          'proxies': ['Auto'],
        },
        {
          'name': 'Auto',
          'type': 'url-test',
          'proxies': ['Entry'],
          'url': 'https://example.test/204',
        },
        {
          'name': 'Unused',
          'type': 'select',
          'proxies': ['Exit'],
        },
      ],
    };
    globalState.config = globalState.config
        .copyWith(
          profiles: [base, member],
          scriptProps: const ScriptProps(),
          aggregates: [
            AggregateProfile(
              id: 'dialer-pool',
              name: 'Pool',
              baseProfileId: base.id,
              memberIds: [member.id],
            ),
          ],
        )
        .withAggregateProfiles();
    globalState.config = globalState.config.copyWith(
      currentProfileId: globalState.config.aggregates.single.profileId,
    );
    await globalState.getSetupParams(pathConfig: const ClashConfig());
    final output = loadYaml(
      await File(await appPath.configFilePath).readAsString(),
    );
    final nodes = output['proxies'] as List;
    final groups = output['proxy-groups'] as List;
    expect(
      nodes.singleWhere((n) => n['name'] == '[Member] Exit')['dialer-proxy'],
      '[Member] Transit',
    );
    expect(groups.map((g) => g['name']), [
      'Select',
      '[Member] Transit',
      '[Member] Auto',
    ]);
    expect(groups[1]['proxies'], ['[Member] Auto']);
    expect(groups[2]['proxies'], ['[Member] Entry']);
  });

  test(
    'provider base filters members and leaves independent subscriptions intact',
    () async {
      final base = globalState.config.profiles.single;
      final member = base.copyWith(
        id: 'filtered-member',
        label: 'HK Source',
        joinAggregate: true,
      );
      await (await member.getFile()).writeAsString('filtered subscription');
      serviceCore.profiles[base.id] = {
        'proxy-providers': {'base': _provider},
        'proxy-groups': [
          {'name': 'All', 'type': 'select', 'include-all': true},
          {
            'name': 'US',
            'type': 'url-test',
            'use': ['base'],
            'filter': '^US',
            'exclude-filter': 'HK',
            'url': 'https://example.test/204',
          },
        ],
        'rule': ['MATCH,All'],
      };
      serviceCore.profiles[member.id] = {
        'proxies': [
          {..._node, 'name': 'US'},
        ],
        'proxy-groups': [
          {
            'name': 'Own',
            'type': 'select',
            'proxies': ['US'],
          },
        ],
        'rule': ['MATCH,Own'],
      };
      globalState.config = globalState.config
          .copyWith(
            profiles: [base.copyWith(useScriptOverride: false), member],
            scriptProps: const ScriptProps(),
            aggregates: [
              AggregateProfile(
                id: 'filtered-pool',
                name: 'Pool',
                baseProfileId: base.id,
                memberIds: [member.id],
              ),
            ],
          )
          .withAggregateProfiles();
      globalState.config = globalState.config.copyWith(
        currentProfileId: globalState.config.aggregates.single.profileId,
      );
      await globalState.getSetupParams(
        pathConfig: const ClashConfig(),
        preferCachedProviderNodes: true,
      );
      final output = loadYaml(
        await File(await appPath.configFilePath).readAsString(),
      );
      expect(output['proxy-groups'][0]['proxies'], ['HK', '[HK Source] US']);
      expect(output['proxy-groups'][1]['proxies'], ['[HK Source] US']);
      expect(output['proxy-groups'][1]['exclude-filter'], isNull);
      expect(output['proxy-providers'], isNull);
      expect(output['rules'], contains('MATCH,All'));
      expect(
        serviceCore.reads.single['definition']['path'],
        await appPath.getProvidersFilePath(
          base.id,
          'proxies',
          _provider['url']!,
        ),
      );
      globalState.config = globalState.config.copyWith(
        currentProfileId: member.id,
        scriptProps: const ScriptProps(
          currentId: 'cold-start',
          scripts: [
            Script(id: 'cold-start', label: 'Cold start', content: _script),
          ],
        ),
      );
      await globalState.getSetupParams(pathConfig: const ClashConfig());
      final independent = loadYaml(
        await File(await appPath.configFilePath).readAsString(),
      );
      expect(independent['proxies'].single['name'], 'Renamed US');
      expect(independent['proxy-groups'].length, 1);
    },
  );

  for (final mode in [AggregateMode.nodePool, AggregateMode.custom]) {
    test(
      'aggregate with no members still gives every base provider node to its script: $mode',
      () async {
        final base = globalState.config.profiles.single;
        serviceCore.profiles[base.id] = {
          'proxies': [
            {..._node, 'name': 'Inline'},
          ],
          'proxy-providers': {'base': _provider},
          'proxy-groups': [
            {'name': 'Select', 'type': 'select', 'include-all': true},
          ],
          'rule': ['MATCH,Select'],
        };
        globalState.config = globalState.config
            .copyWith(
              aggregates: [
                AggregateProfile(
                  id: 'only-base',
                  name: 'Only base',
                  baseProfileId: base.id,
                  mode: mode,
                ),
              ],
            )
            .withAggregateProfiles();
        globalState.config = globalState.config.copyWith(
          currentProfileId: globalState.config.aggregates.single.profileId,
        );
        await globalState.getSetupParams(
          pathConfig: const ClashConfig(),
          preferCachedProviderNodes: true,
        );
        final output = loadYaml(
          await File(await appPath.configFilePath).readAsString(),
        );
        expect((output['proxies'] as List).map((node) => node['name']), [
          'Renamed Inline',
          'Renamed HK',
        ]);
        expect(serviceCore.reads, hasLength(1));
        if (nativeScript.isEmpty) expect(scripts.calls, 1);
      },
    );
  }
}
