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
import 'package:fluxora/clash/generated/clash_ffi.dart';
import 'package:fluxora/clash/lib.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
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
  bool rejectProvider = false;

  @override
  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
  }) async => jsonDecode(jsonEncode(profiles[id])) as Map<String, dynamic>;

  @override
  Future<String> invokeAction(String actionParams, {Duration? timeout}) async {
    final action = jsonDecode(actionParams) as Map<String, dynamic>;
    expect(action['method'], 'readProviderNodes');
    expect(timeout, const Duration(seconds: 22));
    reads.add(jsonDecode(action['data'] as String) as Map);
    return jsonEncode({
      'id': action['id'],
      'method': action['method'],
      'code': rejectProvider ? -1 : 0,
      'data': rejectProvider ? 'provider unavailable' : [_node],
    });
  }
}

class _Scripts extends Fake implements RustLibApi {
  @override
  Future<ScriptRun> crateApiScriptEvaluateScript({
    required String script,
    required String configJson,
    String? customOptions,
    required int token,
  }) async {
    final config = jsonDecode(configJson) as Map<String, dynamic>;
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
  late _ServiceCore serviceCore;
  final originalPaths = PathProviderPlatform.instance;
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    if (nativeScript.isEmpty) {
      RustLib.initMock(api: _Scripts());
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
    await globalState.getSetupParams(pathConfig: const ClashConfig());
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
    expect(serviceCore.reads.single['definition'], _provider);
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
    await globalState.getSetupParams(pathConfig: const ClashConfig());
    final output = loadYaml(
      await File(await appPath.configFilePath).readAsString(),
    );
    expect(
      (output['proxies'] as List).map((node) => node['name']),
      contains('[Member] HK'),
    );
    expect(serviceCore.reads, hasLength(1));
    expect(serviceCore.reads.single['definition'], _provider);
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
}
