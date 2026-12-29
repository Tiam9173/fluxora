import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/provider_route_nodes.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/mesh/mesh_page.dart' show loadMeshChoices;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../support/temp_dir_cleanup.dart';

const _chain = ChainProxyConfig(
  enable: true,
  hop1Node: 'Entry',
  hop2Node: 'Exit',
  injectionGroupsByProfile: {
    'aggregate': [
      'CDN',
      'Media',
      'Hidden',
      'Auto',
      'Pinned',
      'Dialer',
      'Entry',
      'Missing',
    ],
    'base': [],
  },
);
const _warp = WarpConfig(
  enable: true,
  privateKey: 'fixture',
  defaultDialerProxy: 'Entry',
  injectionGroupsByProfile: {
    'aggregate': ['Media', 'Hidden', 'Auto', 'Pinned', 'Missing', '🔗 链式代理'],
    'base': [],
  },
);

Map<String, dynamic> _fixture() => {
  'proxies': [
    for (final name in ['Front', 'Exit'])
      {'name': name, 'type': 'socks5', 'server': '127.0.0.1', 'port': 9},
  ],
  'proxy-groups': [
    for (final name in [
      'Main',
      'GLOBAL',
      'Media',
      'CDN',
      'Hidden',
      'Auto',
      'Pinned',
      'Dialer',
      'Entry',
    ])
      {
        'name': name,
        'type': name == 'Auto' ? 'url-test' : 'select',
        if (name == 'Hidden') 'hidden': true,
        if (name == 'Pinned') fixedProviderNodeKey: true,
        'proxies': [if (name == 'Entry') 'Dialer' else 'Front'],
      },
    {'name': 'Wildcard', 'type': 'select', 'include-all': true},
  ],
  'rule': ['MATCH,Main'],
};

Map _group(Map raw, String name) =>
    (raw['proxy-groups'] as List).firstWhere((g) => g['name'] == name);

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;

  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _Core extends Fake implements ClashHandlerInterface {
  Map<String, dynamic> config = _fixture();
  final List<(Completer<void>, Completer<Result>)> getConfigGates = [];

  @override
  bool get hasLiveProcess => true;

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    if (getConfigGates.isNotEmpty) {
      final (started, result) = getConfigGates.removeAt(0);
      if (!started.isCompleted) started.complete();
      return result.future;
    }
    return Result.success(jsonDecode(jsonEncode(config)));
  }
}

class _SelectorController extends AppController {
  _SelectorController(super.context, super.ref);
  final changes = <Map<String, String>>[];

  @override
  Future<bool> changeProxiesBatch(Map<String, String> groupToProxyMap) async {
    changes.add(groupToProxyMap);
    ref.read(groupsProvider.notifier).value = [
      for (final group in ref.read(groupsProvider))
        group.copyWith(now: groupToProxyMap[group.name] ?? group.now),
    ];
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final exit = ChainProxyConfig.exitProbeName('Exit');

  test(
    'explicit targets survive round trips and never broaden for a missing target',
    () {
      final chain = ChainProxyConfig.fromJson(
        jsonDecode(jsonEncode(_chain.toJson())),
      );
      final warp = WarpConfig.fromJson(jsonDecode(jsonEncode(_warp.toJson())));
      expect(
        chain.copyWith(enable: false).injectionGroupsByProfile,
        _chain.injectionGroupsByProfile,
      );
      expect(
        warp.copyWith(enable: false).injectionGroupsByProfile,
        _warp.injectionGroupsByProfile,
      );
      final raw = _fixture();
      chain.applyToClashConfig(raw, profileId: 'aggregate');
      expect(
        _group(raw, 'Media')['proxies'],
        containsAll([exit, chain.dedicatedGroupName]),
      );
      expect(_group(raw, 'CDN')['proxies'], contains(exit));
      expect(_group(raw, 'GLOBAL')['proxies'], contains(exit));
      for (final name in [
        'Main',
        'Hidden',
        'Auto',
        'Pinned',
        'Entry',
        'Dialer',
      ]) {
        expect(
          _group(raw, name)['proxies'],
          isNot(contains(exit)),
          reason: name,
        );
      }
      final wildcard = _group(raw, 'Wildcard');
      expect(wildcard.containsKey('include-all'), isFalse);
      final snapshot = raw['proxy-providers'][wildcard['use'].single];
      expect(
        (snapshot['payload'] as List).map((p) => p['name']),
        unorderedEquals(['Front', 'Exit']),
      );
      chain.applyToClashConfig(raw, profileId: 'base');
      expect(_group(raw, 'Media')['proxies'], ['Front']);
      expect(_group(raw, 'GLOBAL')['proxies'], contains(exit));
      chain
          .copyWith(
            injectionGroupsByProfile: const {
              'aggregate': ['Deleted'],
            },
          )
          .applyToClashConfig(raw, profileId: 'aggregate');
      expect(_group(raw, 'Main')['proxies'], ['Front']);
      expect(_group(raw, 'Media')['proxies'], ['Front']);
      chain.applyToClashConfig(raw, profileId: 'legacy');
      expect(_group(raw, 'Main')['proxies'], contains(exit));
      expect(_group(raw, 'CDN')['proxies'], ['Front']);
      chain
          .copyWith(autoInjectGroups: false)
          .applyToClashConfig(raw, profileId: 'aggregate');
      expect(_group(raw, 'Media')['proxies'], ['Front']);
    },
  );

  for (final mode in WarpRoutingMode.values) {
    test(
      'WARP $mode uses only original selectors during either injector replay order',
      () {
        for (final warpFirst in [true, false]) {
          final raw = _fixture();
          final warp = _warp.copyWith(routingMode: mode);
          if (warpFirst) warp.applyToClashConfig(raw, profileId: 'aggregate');
          _chain.applyToClashConfig(raw, profileId: 'aggregate');
          if (!warpFirst) warp.applyToClashConfig(raw, profileId: 'aggregate');
          expect(
            _group(raw, 'Media')['proxies'],
            containsAll([exit, warp.proxyName]),
          );
          expect(_group(raw, 'GLOBAL')['proxies'], contains(warp.proxyName));
          for (final name in [
            'Main',
            'Hidden',
            'Auto',
            'Pinned',
            _chain.dedicatedGroupName,
          ]) {
            expect(
              _group(raw, name)['proxies'],
              isNot(contains(warp.proxyName)),
              reason: name,
            );
          }
          warp.applyToClashConfig(raw, profileId: 'base');
          expect(
            _group(raw, 'Media')['proxies'],
            isNot(contains(warp.proxyName)),
          );
          expect(_group(raw, 'Media')['proxies'], contains(exit));
          warp.applyToClashConfig(raw, profileId: 'legacy');
          expect(_group(raw, 'Main')['proxies'], contains(warp.proxyName));
        }
      },
    );
  }

  test(
    'targeted provider groups keep their original default across WARP replay',
    () {
      for (final dedicated in [true, false]) {
        final raw = _fixture();
        raw['proxy-providers'] = {
          'Provider': {'type': 'inline', 'payload': []},
          'Provider · 订阅默认': {'type': 'inline', 'payload': []},
        };
        (raw['proxy-groups'] as List).add({
          'name': 'Provider',
          'type': 'select',
          'use': ['Provider'],
          'filter': '^HK',
          'default-selected': 'HK 2',
        });
        _chain
            .copyWith(
              createDedicatedGroup: dedicated,
              injectionGroupsByProfile: const {
                'aggregate': ['Provider', 'Wildcard'],
              },
            )
            .applyToClashConfig(raw, profileId: 'aggregate');
        void checkDefaults() {
          for (final name in ['Provider', 'Wildcard']) {
            final group = _group(raw, name);
            final members = group['proxies'] as List;
            expect(members, contains(exit));
            expect(members.first, isNot(exit));
            expect(members.first, isNot(_chain.dedicatedGroupName));
            expect(members.first, isNot('Provider · 订阅默认'));
            final original = _group(raw, members.first);
            expect(original['hidden'], isTrue);
            expect(original['use'], group['use']);
            expect(original['proxies'] ?? [], isEmpty);
            if (name == 'Provider') {
              expect(original['filter'], '^HK');
              expect(original['default-selected'], 'HK 2');
              expect(original['use'], isNot(contains('Provider')));
            }
          }
        }

        checkDefaults();
        _warp.applyToClashConfig(raw, profileId: 'legacy');
        checkDefaults();
        expect(_group(raw, 'Provider')['proxies'], contains(_warp.proxyName));
      }
    },
  );

  test(
    'default WARP hop does not duplicate static nodes via wildcard snapshots',
    () {
      for (final chain in [false, true]) {
        final raw = _fixture();
        const source = '🔗快照·User provider';
        raw['proxy-providers'] = {
          source: {'type': 'inline', 'payload': []},
        };
        if (chain) _chain.applyToClashConfig(raw, profileId: 'aggregate');
        _warp
            .copyWith(defaultDialerProxy: '')
            .applyToClashConfig(raw, profileId: 'aggregate');
        final hop = _group(raw, WarpConfig.warpHopGroupName);
        expect(hop['use'], [source]);
        expect(
          hop['proxies'],
          unorderedEquals(['Front', 'Exit', if (chain) exit]),
        );
        final wildcard = _group(raw, 'Wildcard');
        expect(wildcard['use'], contains(source));
        expect(
          raw['proxy-providers'][wildcard['use'].first]['payload'],
          hasLength(2),
        );
      }
    },
  );

  test('selected WARP and chain dialer dependencies stay excluded', () {
    for (final implicit in [false, true]) {
      final raw = _fixture();
      if (implicit) raw['proxies'].last['dialer-proxy'] = 'Dialer';
      const explicit = {
        'aggregate': ['Entry', 'Dialer', 'Media'],
      };
      final hop = implicit ? '' : 'Entry';
      _chain
          .copyWith(hop1Node: hop, injectionGroupsByProfile: explicit)
          .applyToClashConfig(raw, profileId: 'aggregate');
      _warp
          .copyWith(defaultDialerProxy: hop, injectionGroupsByProfile: explicit)
          .applyToClashConfig(raw, profileId: 'aggregate');
      expect(_group(raw, 'Dialer')['proxies'], ['Front']);
      expect(
        _group(raw, 'Media')['proxies'],
        containsAll([exit, _warp.proxyName]),
      );
    }
  });
  test(
    'a frozen wildcard with no members rejects unless the source chose its own fallback',
    () {
      for (final chain in [true, false]) {
        final raw = _fixture();
        (raw['proxy-groups'] as List).add({
          'name': 'No providers',
          'type': 'select',
          'include-all-providers': true,
        });
        _group(raw, 'Wildcard')['empty-fallback'] = 'REJECT-DROP';
        if (chain) {
          _chain.applyToClashConfig(raw, profileId: 'aggregate');
        } else {
          _warp.applyToClashConfig(raw, profileId: 'aggregate');
        }
        expect(_group(raw, 'No providers')['proxies'], ['REJECT']);
        expect(_group(raw, 'Wildcard')['empty-fallback'], 'REJECT-DROP');
      }
    },
  );

  group('application path', () {
    late Directory temp;
    late ClashHandlerInterface original;
    late PathProviderPlatform originalPaths;
    late _Core fakeCore;
    const base = Profile(id: 'base', autoUpdateDuration: Duration.zero);
    const aggregate = Profile(
      id: 'aggregate',
      autoUpdateDuration: Duration.zero,
      currentGroupName: 'Main',
      selectedMap: {'GLOBAL': 'Main'},
    );
    setUp(() async {
      temp = await Directory.systemTemp.createTemp('fluxora_selection_');
      originalPaths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _Paths();
      original = clashCore.clashInterface;
      fakeCore = _Core();
      clashCore.clashInterface = fakeCore;
      globalState.config = const Config(
        themeProps: ThemeProps(),
        currentProfileId: 'aggregate',
        profiles: [base, aggregate],
        aggregates: [
          AggregateProfile(
            id: 'agg',
            name: 'Aggregate',
            profileId: 'aggregate',
            baseProfileId: 'base',
          ),
        ],
        patchClashConfig: ClashConfig(mode: Mode.rule),
      );
      ChainProxyManager.configFilePathOverride = '${temp.path}/chain.json';
      WarpManager.configFilePathOverride = '${temp.path}/warp.json';
      ChainProxyManager.coreRunningOverride = true;
      ChainProxyManager.coreConfigReloadOverride = () async {};
      WarpManager.coreConfigReloadOverride = () async {};
      await chainProxyManager.updateConfig((_) => _chain, reloadCore: false);
      await warpManager.updateConfig((_) => _warp, reloadCore: false);
    });
    tearDown(() async {
      PathProviderPlatform.instance = originalPaths;
      clashCore.clashInterface = original;
      ChainProxyManager.configFilePathOverride = null;
      WarpManager.configFilePathOverride = null;
      ChainProxyManager.coreRunningOverride = null;
      ChainProxyManager.coreConfigReloadOverride = null;
      WarpManager.coreConfigReloadOverride = null;
      await deleteTempDirWithRetry(temp);
    });

    test(
      'generated aggregate does not rebind a missing source selection',
      () async {
        const member = Profile(
          id: 'other-member',
          aggregateAlias: 'B',
          autoUpdateDuration: Duration.zero,
        );
        final file = File(await appPath.getProfilePath(member.id));
        await file.create(recursive: true);
        final selected = aggregate.copyWith(selectedMap: {'Main': '[A] Front'});
        globalState.config = globalState.config.copyWith(
          profiles: [base, selected, member],
          aggregates: [
            globalState.config.aggregates.single.copyWith(
              memberIds: [member.id],
            ),
          ],
        );
        Map<String, String>? remapped;
        final raw = await globalState.patchRawConfig(
          patchConfig: globalState.config.patchClashConfig,
          profile: selected,
          includeMesh: false,
          forInjectionPicker: false,
          deferControllerPreferences: (_) {},
          onSelectionRemapped: (value) => remapped = value,
        );

        expect(
          (raw['proxies'] as List).map((proxy) => proxy['name']),
          contains('[B] Front'),
        );
        expect(remapped, isNotNull, reason: 'selection callback must run');
        expect(remapped, selected.selectedMap);
      },
    );

    test(
      'aggregate preview compares against the last applied bytes on every request',
      () async {
        var member = const Profile(
          id: 'preview-member',
          aggregateAlias: 'A',
          autoUpdateDuration: Duration.zero,
        );
        await File(
          await appPath.getProfilePath(member.id),
        ).create(recursive: true);
        globalState.config = globalState.config.copyWith(
          profiles: [base, aggregate, member],
          aggregates: [
            globalState.config.aggregates.single.copyWith(
              memberIds: [member.id],
            ),
          ],
        );

        final oldSummary = globalState.lastAggregateConfigSummary;
        final oldDiff = globalState.lastAggregateConfigDiff;
        final oldReport = globalState.lastAggregateMergeReport;
        final first = await globalState.previewAggregate(aggregate);
        expect(first.baselineAvailable, isFalse);
        expect(
          identical(globalState.lastAggregateConfigSummary, oldSummary),
          isTrue,
        );
        expect(identical(globalState.lastAggregateConfigDiff, oldDiff), isTrue);
        expect(
          identical(globalState.lastAggregateMergeReport, oldReport),
          isTrue,
        );
        final baselineYaml = await encodeCompactYamlTask(first.config);
        final running = File(await appPath.configFilePath);
        await running.writeAsString(baselineYaml);
        final trace = ConfigTrace()..written(baselineYaml);
        globalState.lastAppliedConfig = trace.accepted('aggregate', 0);

        member = member.copyWith(aggregateAlias: 'B');
        globalState.config = globalState.config.copyWith(
          profiles: [base, aggregate, member],
        );
        final second = await globalState.previewAggregate(aggregate);
        final third = await globalState.previewAggregate(aggregate);
        expect(second.baselineAvailable, isTrue);
        expect(second.diff, isNotNull);
        expect(second.diff!.addedNodes, greaterThan(0));
        expect(second.diff!.removedNodes, greaterThan(0));
        expect(third.diff, isNotNull);
        expect(third.diff!.addedNodes, second.diff!.addedNodes);
        expect(third.diff!.removedNodes, second.diff!.removedNodes);
      },
    );

    test(
      'incomplete provider input suppresses deterministic aggregate removal',
      () async {
        const member = Profile(
          id: 'provider-member',
          aggregateAlias: 'A',
          autoUpdateDuration: Duration.zero,
        );
        final memberFile = File(await appPath.getProfilePath(member.id));
        await memberFile.create(recursive: true);
        globalState.config = globalState.config.copyWith(
          profiles: [base, aggregate, member],
          aggregates: [
            globalState.config.aggregates.single.copyWith(
              memberIds: [member.id],
            ),
          ],
        );
        final oldApplied = globalState.lastAppliedConfig;
        addTearDown(() => globalState.lastAppliedConfig = oldApplied);
        globalState.lastAppliedConfig = null;

        final initial = await globalState.previewAggregate(aggregate);
        final baseline =
            jsonDecode(jsonEncode(initial.config)) as Map<String, dynamic>;
        (baseline['proxies'] as List).add({
          'name': '[A] Cached provider node',
          'type': 'socks5',
          'server': '127.0.0.1',
          'port': 9,
        });
        final baselineYaml = await encodeCompactYamlTask(baseline);
        await File(await appPath.configFilePath).writeAsString(baselineYaml);
        globalState.lastAppliedConfig = (ConfigTrace()..written(baselineYaml))
            .accepted('aggregate', 0);

        fakeCore.config = {
          ..._fixture(),
          'proxy-providers': {
            'remote': {
              'type': 'http',
              'url': 'https://example.invalid/provider.yaml',
            },
          },
        };
        final preview = await globalState.previewAggregate(aggregate);

        expect(preview.limited, isTrue);
        expect(
          preview.providerReadStatuses,
          contains(ProviderReadStatus.missing),
        );
        expect(preview.diff, isNotNull);
        expect(preview.diff!.comparable, isFalse);

        final stableBaselineYaml = await encodeCompactYamlTask(initial.config);
        await File(
          await appPath.configFilePath,
        ).writeAsString(stableBaselineYaml);
        globalState.lastAppliedConfig =
            (ConfigTrace()..written(stableBaselineYaml)).accepted(
              'aggregate',
              0,
            );
        final noChangePreview = await globalState.previewAggregate(aggregate);
        expect(noChangePreview.diff, isNotNull);
        expect(noChangePreview.diff!.comparable, isFalse);
      },
    );

    test('missing aggregate member suppresses deterministic removal', () async {
      const member = Profile(
        id: 'missing-member',
        aggregateAlias: 'A',
        autoUpdateDuration: Duration.zero,
      );
      final memberFile = File(await appPath.getProfilePath(member.id));
      await memberFile.create(recursive: true);
      globalState.config = globalState.config.copyWith(
        profiles: [base, aggregate, member],
        aggregates: [
          globalState.config.aggregates.single.copyWith(memberIds: [member.id]),
        ],
      );
      final initial = await globalState.previewAggregate(aggregate);
      final baselineYaml = await encodeCompactYamlTask(initial.config);
      await File(await appPath.configFilePath).writeAsString(baselineYaml);
      globalState.lastAppliedConfig = (ConfigTrace()..written(baselineYaml))
          .accepted('aggregate', 0);
      await memberFile.delete();

      final preview = await globalState.previewAggregate(aggregate);

      expect(preview.limited, isTrue);
      expect(
        preview.providerReadStatuses,
        contains(ProviderReadStatus.missing),
      );
      expect(preview.diff, isNotNull);
      expect(preview.diff!.comparable, isFalse);
    });

    test(
      'overlapping production previews keep request-local results when reordered',
      () async {
        final oldApplied = globalState.lastAppliedConfig;
        final oldSummary = globalState.lastAggregateConfigSummary;
        final oldDiff = globalState.lastAggregateConfigDiff;
        addTearDown(() {
          globalState.lastAppliedConfig = oldApplied;
          globalState.lastAggregateConfigSummary = oldSummary;
          globalState.lastAggregateConfigDiff = oldDiff;
        });
        globalState.lastAppliedConfig = null;

        for (var round = 0; round < 20; round++) {
          final aStarted = Completer<void>();
          final bStarted = Completer<void>();
          final aResult = Completer<Result>();
          final bResult = Completer<Result>();
          fakeCore.getConfigGates
            ..add((aStarted, aResult))
            ..add((bStarted, bResult));
          final requestA = globalState.previewAggregate(aggregate);
          await aStarted.future;
          final requestB = globalState.previewAggregate(aggregate);
          await bStarted.future;

          final configB = _fixture();
          (configB['proxies'] as List).add({
            'name': 'request-$round-B',
            'type': 'direct',
          });
          bResult.complete(Result.success(configB));
          final previewB = await requestB;

          final configA = _fixture();
          (configA['proxies'] as List).add({
            'name': 'request-$round-A',
            'type': 'direct',
          });
          aResult.complete(Result.success(configA));
          final previewA = await requestA;

          final namesA = (previewA.config['proxies'] as List)
              .whereType<Map>()
              .map((node) => node['name'])
              .toSet();
          final namesB = (previewB.config['proxies'] as List)
              .whereType<Map>()
              .map((node) => node['name'])
              .toSet();
          expect(namesA, contains('request-$round-A'));
          expect(namesA, isNot(contains('request-$round-B')));
          expect(namesB, contains('request-$round-B'));
          expect(namesB, isNot(contains('request-$round-A')));
          expect(
            identical(globalState.lastAggregateConfigSummary, oldSummary),
            isTrue,
          );
          expect(
            identical(globalState.lastAggregateConfigDiff, oldDiff),
            isTrue,
          );
        }
      },
    );

    test(
      'preview skips stale dialers and active config uses aggregate ID instead of its base',
      () async {
        Future<Map<String, dynamic>> render(
          Profile profile, {
          bool preview = false,
        }) => globalState.patchRawConfig(
          patchConfig: globalState.config.patchClashConfig,
          profile: profile,
          includeMesh: false,
          forInjectionPicker: preview,
        );
        await chainProxyManager.updateConfig(
          (c) => c.copyWith(hop1Node: 'Missing'),
          reloadCore: false,
        );
        final preview = await render(aggregate, preview: true);
        expect(_group(preview, 'Media')['proxies'], ['Front']);
        expect(preview, isNot(contains('secret')));
        await chainProxyManager.updateConfig((_) => _chain, reloadCore: false);
        expect(
          _group(await render(aggregate), 'Media')['proxies'],
          containsAll([exit, _warp.proxyName]),
        );
        expect(_group(await render(base), 'Media')['proxies'], ['Front']);
      },
    );

    test(
      'mesh choices omit generated defaults and duplicate snapshots',
      () async {
        await chainProxyManager.setInjectionGroups('aggregate', ['Wildcard']);
        final choices = await loadMeshChoices('aggregate');
        expect(choices.groups, contains('Wildcard'));
        expect(
          choices.groups.where((g) => g.startsWith('Wildcard ·')),
          isEmpty,
        );
        expect(
          choices.fronts.where((f) => f.name == 'Front').single.provider,
          '',
        );
      },
    );

    test(
      'generated selector targets survive language and alias changes',
      () async {
        const member = Profile(
          id: 'member',
          label: 'Lab',
          autoUpdateDuration: Duration.zero,
        );
        final file = File(await appPath.getProfilePath(member.id));
        await file.create(recursive: true, exclusive: true);
        final config = globalState.config;
        final plan = config.aggregates.single.copyWith(
          mode: AggregateMode.custom,
          mergeNodes: false,
          mergeGroups: false,
          memberIds: [member.id],
        );
        globalState.config = config.copyWith(
          profiles: [base, aggregate, member],
          aggregates: [plan],
        );
        const delegate = FluxoraLocalizationDelegate();
        await delegate.load(const Locale('en'));
        addTearDown(() => delegate.load(const Locale('en')));
        final labels = <String, String>{};
        await globalState.patchRawConfig(
          patchConfig: config.patchClashConfig,
          profile: aggregate,
          forInjectionPicker: true,
          aggregateLabels: labels,
        );
        expect(
          labels.values,
          unorderedEquals(['Lab nodes', 'Aggregate nodes']),
        );
        for (final save in [
          chainProxyManager.setInjectionGroups,
          warpManager.setInjectionGroups,
        ]) {
          await save(aggregate.id, labels.keys.toList());
        }
        await delegate.load(const Locale('zh', 'CN'));
        globalState.config = globalState.config.copyWith(
          profiles: [
            base,
            aggregate,
            member.copyWith(aggregateAlias: '办公'),
          ],
        );
        Future<Map<String, dynamic>> render() => globalState.patchRawConfig(
          patchConfig: config.patchClashConfig,
          profile: aggregate,
          includeMesh: false,
        );
        final raw = await render();
        for (final name in ['办公 节点', '聚合节点']) {
          expect(
            _group(raw, name)['proxies'],
            containsAll([exit, _warp.proxyName]),
          );
        }
        expect(_group(raw, 'Media')['proxies'], ['Front']);
        globalState.config = config;
        final removed = await render();
        expect(_group(removed, 'Media')['proxies'], ['Front']);
        expect(_group(removed, 'Main')['proxies'], ['Front']);
      },
    );

    test(
      'queued changes preserve other profiles and a rejected apply rolls back on disk',
      () async {
        for (final entry in [
          (
            save: chainProxyManager.setInjectionGroups,
            file: 'chain',
            reject: () {
              ChainProxyManager.coreConfigReloadOverride = () async {
                if (chainProxyManager.config.injectionGroupsByProfile['base']
                        ?.contains('Rejected') ==
                    true) {
                  throw StateError('rejected');
                }
              };
            },
          ),
          (
            save: warpManager.setInjectionGroups,
            file: 'warp',
            reject: () {
              WarpManager.coreConfigReloadOverride = () async {
                if (warpManager.config.injectionGroupsByProfile['base']
                        ?.contains('Rejected') ==
                    true) {
                  throw StateError('rejected');
                }
              };
            },
          ),
        ]) {
          final list = ['Media', 'Media'];
          final first = entry.save('base', list);
          list.clear();
          await Future.wait([first, entry.save('aggregate', null)]);
          entry.reject();
          await expectLater(entry.save('base', ['Rejected']), throwsStateError);
          final persisted = jsonDecode(
            await File('${temp.path}/${entry.file}.json').readAsString(),
          );
          expect(persisted['injectionGroupsByProfile'], {
            'base': ['Media'],
          });
        }
      },
    );

    testWidgets(
      'enabling a chain selects one chosen group outside the main view',
      (tester) async {
        globalState.appState = AppState(
          viewSize: const Size(900, 800),
          brightness: Brightness.light,
          groups: [
            for (final name in ['Main', 'Media', 'CDN'])
              Group(
                name: name,
                type: GroupType.Selector,
                all: [
                  if (name != 'Main')
                    Proxy(name: _chain.dedicatedGroupName, type: 'Selector'),
                ],
              ),
          ],
          requests: FixedList(10),
          version: 1,
          logs: FixedList(10),
          traffics: FixedList(10),
          totalTraffic: Traffic(),
          systemUiOverlayStyle: const SystemUiOverlayStyle(),
        );
        late _SelectorController controller;
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                controller = _SelectorController(context, ref);
                globalState.appController = controller;
                return const SizedBox();
              },
            ),
          ),
        );
        final ok = await tester.runAsync(() async {
          await chainProxyManager.setEnable(false);
          return chainProxyManager.setEnable(true);
        });
        expect(ok, isTrue);
        expect(controller.changes, [
          {'CDN': _chain.dedicatedGroupName},
        ]);
      },
    );
  });
}
