import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/message.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/delay_history.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/state.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/common.dart';
import '../../common/support/helper_path_fixture.dart';

class _DelayCore extends Fake implements ClashHandlerInterface {
  final requests = <String>[];
  final paramsLog = <Map<String, dynamic>>[];
  final batches = <List<String>>[];
  final pendingBatches = <Completer<String>>[];
  final pendingResponses = <String>[];
  bool completeImmediately = false;

  @override
  Future<String> asyncTestDelay(String url, String proxyName) {
    requests.add(proxyName);
    return Future.value(
      jsonEncode(Delay(url: url, name: proxyName, value: 20)),
    );
  }

  @override
  Future<String> asyncTestDelays(String params, Duration timeout) {
    final decoded = jsonDecode(params) as Map<String, dynamic>;
    paramsLog.add(decoded);
    final targets = (decoded['targets'] as List).cast<Map<String, dynamic>>();
    final names = targets.map((target) => target['name'] as String).toList();
    requests.addAll(names);
    batches.add(names);
    final response = jsonEncode([
      for (final target in targets)
        Delay(
          url: target['url'] as String,
          name: target['name'] as String,
          value: names.length == 1 ? 12 : 20,
        ),
    ]);
    if (completeImmediately || names.length == 1) {
      return Future.value(response);
    }
    final result = Completer<String>();
    pendingBatches.add(result);
    pendingResponses.add(response);
    return result.future;
  }

  void finishAll() {
    for (var index = 0; index < pendingBatches.length; index++) {
      final batch = pendingBatches[index];
      if (batch.isCompleted) continue;
      batch.complete(pendingResponses[index]);
    }
  }

  void progress(String id, int index, int value) {
    clashMessage.controller.add({
      'type': 'delayBatch',
      'data': {
        'batchId': id,
        'values': [
          [index, value],
        ],
      },
    });
  }
}

void main() {
  useHelperPathFixture();
  setUpAll(() => ClashService.skipTransportForTest = true);
  const nodes = [
    Proxy(name: 'slow', type: 'vless'),
    Proxy(name: 'fast', type: 'vless'),
    Proxy(name: 'third', type: 'vless'),
    Proxy(name: 'fourth', type: 'vless'),
  ];

  late _DelayCore core;
  late WidgetRef ref;

  Future<void> setupBatch(
    WidgetTester tester, {
    bool initialized = true,
  }) async {
    globalState.appState = AppState(
      viewSize: Size.zero,
      brightness: Brightness.dark,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final oldConfig = globalState.config;
    globalState.config = oldConfig.copyWith(
      currentProfileId: 'original',
      proxiesStyle: const ProxiesStyle(concurrencyLimit: 2),
    );
    delayHistory.reset();
    core = _DelayCore();
    final original = clashCore.clashInterface;
    clashCore.clashInterface = core;
    addTearDown(() {
      globalState.config = oldConfig;
      clashCore.clashInterface = original;
    });
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, widgetRef, _) {
            ref = widgetRef;
            globalState.appController = AppController(context, ref);
            ref.watch(currentProfileIdProvider);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    ref.read(initProvider.notifier).value = initialized;
  }

  testWidgets('dispatches a bounded Core batch and applies all results', (
    tester,
  ) async {
    await setupBatch(tester);
    var callbacks = 0;
    final finished = delayTest(nodes, onDelayUpdated: () async => callbacks++);
    try {
      expect(core.batches, [
        ['slow', 'fast', 'third', 'fourth'],
      ]);
      expect(core.paramsLog.single['concurrency'], 2);
      expect(
        ref.read(delayDataSourceProvider).values.single.values,
        everyElement(0),
      );
      clashMessage.controller.add({
        'type': 'delay',
        'data': jsonDecode(
          jsonEncode(
            Delay(
              url: globalState.appController.getRealTestUrl(''),
              name: 'slow',
              value: 20,
            ),
          ),
        ),
      });
      final id = core.paramsLog.single['batchId'] as String;
      core.progress('old-batch', 0, 99);
      await tester.pump();
      expect(callbacks, 0);
      expect(ref.read(delayDataSourceProvider).values.single['slow'], 0);
      core.progress(id, 0, 20);
      core.progress(id, 0, 20);
      await tester.pump();
      expect(ref.read(delayDataSourceProvider).values.single['slow'], 20);
      expect(ref.read(delayDataSourceProvider).values.single['third'], 0);
      expect(
        callbacks,
        1,
        reason: 'Core progress updates the UI incrementally',
      );
    } finally {
      core.finishAll();
      await finished;
    }
    expect(core.requests, ['slow', 'fast', 'third', 'fourth']);
    expect(
      callbacks,
      2,
      reason: 'one callback per frame, including the final frame',
    );
    final measured = delayHistory.read(
      DelaySources(const []).key(
        profileId: 'original',
        generation: globalState.appController.delayConfigGeneration,
        name: 'slow',
        url: globalState.appController.getRealTestUrl(''),
        group: null,
      )!,
    );
    expect(
      measured.samples.single.ms,
      20,
      reason: 'progress and final result refer to the same request',
    );
    final results = ref.read(delayDataSourceProvider).values.single;
    expect(results.keys, containsAll(['slow', 'fast', 'third', 'fourth']));
    expect(results.values, everyElement(20));
  });

  testWidgets('does not dispatch delay probes before app initialization', (
    tester,
  ) async {
    await setupBatch(tester, initialized: false);
    core.completeImmediately = true;

    await delayTest(nodes);

    expect(core.requests, isEmpty);
    expect(ref.read(delayDataSourceProvider), isEmpty);
  });

  testWidgets('batch retries a hidden node and shows it only after success', (
    tester,
  ) async {
    await setupBatch(tester);
    const group = Group(
      type: GroupType.Selector,
      name: 'test group',
      now: 'slow',
      all: [
        Proxy(name: 'slow', type: 'vless'),
        Proxy(name: 'fast', type: 'vless'),
      ],
      testUrl: 'https://fixture.invalid/204',
    );
    ref.read(groupsProvider.notifier).value = [group];
    ref
        .read(proxiesStyleSettingProvider.notifier)
        .updateState((state) => state.copyWith(hideTimeoutProxies: true));
    final url = globalState.appController.getRealTestUrl(group.testUrl);
    globalState.appController.setDelay(
      Delay(url: url, name: 'fast', value: -1),
    );
    List<Proxy> shown() =>
        ref.read(visibleGroupsStateProvider).value.single.all;
    expect(shown().map((node) => node.name), ['slow']);
    final done = delayTest(
      shown(),
      groupName: group.name,
      testUrl: group.testUrl,
    );
    try {
      expect(core.requests, ['slow', 'fast']);
      expect(shown().map((node) => node.name), ['slow']);
    } finally {
      core.finishAll();
      await done;
    }
    expect(shown().map((node) => node.name), ['slow', 'fast']);
  });

  testWidgets('search batch uses only the visible proxy subset', (
    tester,
  ) async {
    await setupBatch(tester);
    const group = Group(
      type: GroupType.Selector,
      name: 'search group',
      now: 'fast',
      all: nodes,
      testUrl: 'https://fixture.invalid/204',
    );
    ref.read(groupsProvider.notifier).value = [group];
    final done = delayTest(
      [nodes[1]],
      groupName: group.name,
      testUrl: group.testUrl,
      visibleOnly: true,
    );
    try {
      expect(core.batches, [
        ['fast'],
      ]);
      expect(core.paramsLog.single['targets'].single['group-name'], group.name);
    } finally {
      core.finishAll();
      await done;
    }
  });

  testWidgets('manual node probe completes while the group batch is running', (
    tester,
  ) async {
    await setupBatch(tester);
    const group = Group(
      type: GroupType.Selector,
      name: 'manual group',
      now: 'slow',
      all: nodes,
      testUrl: 'https://fixture.invalid/204',
    );
    ref.read(groupsProvider.notifier).value = [group];
    final bulk = delayTest(
      nodes,
      groupName: group.name,
      testUrl: group.testUrl,
    );
    try {
      expect(delayTestCoordinator.isTesting, isTrue);
      await proxyDelayTest(
        nodes.first,
        testUrl: group.testUrl,
        groupName: group.name,
      );
      expect(core.batches, [
        ['slow', 'fast', 'third', 'fourth'],
        ['slow'],
      ]);
      expect(delayTestCoordinator.isTesting, isTrue);
      core.progress(core.paramsLog.first['batchId'], 0, 20);
      await tester.pump();
      expect(
        ref.read(getDelayProvider(proxyName: 'slow', testUrl: group.testUrl)),
        12,
      );
    } finally {
      core.finishAll();
      await bulk;
    }
    final measured = delayHistory.read(
      DelaySources(const []).key(
        profileId: 'original',
        generation: globalState.appController.delayConfigGeneration,
        name: 'slow',
        url: globalState.appController.getRealTestUrl(group.testUrl),
        group: group.name,
      )!,
    );
    expect(
      measured.samples.single.ms,
      12,
      reason: 'a late batch cannot replace the individual result',
    );
    expect(
      ref.read(getDelayProvider(proxyName: 'slow', testUrl: group.testUrl)),
      12,
      reason: 'the older batch must not overwrite the individual retest',
    );
  });

  testWidgets('profile changes do not publish stale batch results', (
    tester,
  ) async {
    await setupBatch(tester);
    var updates = 0;
    final finished = delayTest(nodes, onDelayUpdated: () async => updates++);
    ref.read(currentProfileIdProvider.notifier).value = 'new';
    core.progress(core.paramsLog.single['batchId'], 0, 99);
    await tester.pump();
    core.finishAll();
    await finished;
    expect(updates, 0);
    expect(
      delayHistory
          .read(
            DelaySources(const []).key(
              profileId: 'original',
              generation: globalState.appController.delayConfigGeneration,
              name: 'slow',
              url: globalState.appController.getRealTestUrl(''),
              group: null,
            )!,
          )
          .samples,
      isEmpty,
    );
    final results = ref.read(delayDataSourceProvider).values.single;
    expect(results.values, everyElement(0));
  });

  testWidgets('retiring a controller releases the old group test immediately', (
    tester,
  ) async {
    await setupBatch(tester);
    final old = delayTest(nodes, groupName: 'old');
    try {
      expect(delayTestCoordinator.testingGroupName, 'old');
      globalState.appController.dispose();
      globalState.appController = AppController(
        globalState.appController.context,
        ref,
      );
      expect(delayTestCoordinator.isTesting, false);
      final next = delayTest(nodes.skip(2).toList(), groupName: 'new');
      expect(core.batches, [
        ['slow', 'fast', 'third', 'fourth'],
        ['third', 'fourth'],
      ]);
      expect(delayTestCoordinator.testingGroupName, 'new');
      core.finishAll();
      await old;
      await next;
      expect(delayTestCoordinator.isTesting, false);
    } finally {
      core.finishAll();
      await old;
    }
  });

  testWidgets(
    'manual probes do not measure the previous profile during apply',
    (tester) async {
      await setupBatch(tester);
      core.completeImmediately = true;
      for (final target in <bool?>[null, true, false]) {
        ref.read(isRestartingCoreProvider.notifier).state = target == null;
        ref.read(connectionTargetProvider.notifier).state = target;
        await delayTest(nodes, groupName: 'switching');
        await proxyDelayTest(nodes.first);
        expect(core.requests, isEmpty);
        expect(ref.read(delayDataSourceProvider), isEmpty);
        expect(delayTestCoordinator.isTesting, false);
      }
      ref.read(isRestartingCoreProvider.notifier).state = false;
      ref.read(connectionTargetProvider.notifier).state = null;
      await proxyDelayTest(nodes.first);
      expect(core.requests, ['slow']);
    },
  );
}
