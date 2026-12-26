import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/models/core.dart' as api;
import 'package:fluxora/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/models/mesh_status.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/mesh/mesh_page.dart';
import 'package:fluxora/views/profiles/add_profile.dart';
import 'package:fluxora/views/profiles/profile_nodes_view.dart';
import 'package:fluxora/views/tools.dart';
import 'package:fluxora/widgets/fluxora/fluxora_latency_badge.dart';
import 'package:fluxora/common/common.dart';
import '../support/l10n_page_harness.dart';
import '../support/l10n_acceptance_fonts.dart';
import '../support/phase_acceptance.dart';

class _FrontCore extends ClashHandlerInterface {
  final tested = <(String, String)>[];
  Completer<void>? hold;
  @override
  bool hasLiveProcess = true;

  @override
  void sendMessage(String message) {
    final action = api.Action.fromJson(jsonDecode(message));
    final body = jsonDecode(action.data as String) as Map;
    expect(body.containsKey('proxy-name'), isFalse);
    final hop = body['hop'] as Map;
    final name = hop['name'] as String;
    final provider = hop['provider'] as String;
    tested.add((name, provider));
    final value = switch (provider) {
      '星海网络' => name == '东京 01' ? 62 : 65535,
      '东亚专线' => 108,
      'Rejected' || 'Timeout' => -1,
      _ => 35,
    };
    scheduleMicrotask(() async {
      await hold?.future;
      await handleResult(
        api.ActionResult(
          id: action.id,
          method: action.method,
          data: jsonEncode(
            api.Delay(
              name: name,
              url: body['test-url'],
              value: value,
              timedOut: provider == 'Timeout' ? true : null,
            ),
          ),
        ),
      );
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });
  setUp(resetPhaseAcceptance);
  Future<(Directory, MeshManager, MeshNode)> createStore(
    WidgetTester tester,
  ) async {
    final root = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('mesh-ui-'),
    ))!;
    final store = MeshManager(root: () async => root.path);
    final node = MeshNode.create('Home').copyWith(
      enabled: true,
      bindings: [
        const MeshBinding(profileId: 'p', groups: ['Home']),
      ],
    );
    await tester.runAsync(() => store.update((_) => [node], apply: false));
    addTearDown(() async {
      store.dispose();
      await root.delete(recursive: true);
    });
    return (root, store, node);
  }

  Future<void> finishLoad(WidgetTester tester, MeshManager store) async {
    await tester.pump();
    await tester.runAsync(() => store.init());
    await tester.pumpAndSettle();
  }

  testWidgets('Mesh navigation opens one page and offers the first profile', (
    tester,
  ) async {
    await tester.runAsync(() => meshManager.init());
    await pumpL10nPage(
      tester,
      const ToolsView(),
      locale: const Locale('zh', 'CN'),
      brightness: Brightness.dark,
      scale: 1.05,
    );
    final l = appLocalizations;
    await tester.ensureVisible(find.text(l.uiConnectionRouting));
    await tester.pumpAndSettle();
    await captureL10nPage(tester, 'mesh-entry-mobile');
    await tester.tap(find.text(l.meshTitle));
    await finishLoad(tester, meshManager);
    expect(find.byType(MeshPage), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text(l.checkOrAddProfile), findsOneWidget);
    expect(find.byTooltip(l.meshCreate), findsNothing);
    await captureL10nPage(tester, 'mesh-no-profile');
    await tester.tap(find.text(l.addProfile));
    await tester.pumpAndSettle();
    expect(find.byType(AddProfileView), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ToolsView), findsOneWidget);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    for (final keyword in ['tailscale', 'EASYTIER', 'ZeroTier']) {
      await tester.enterText(find.byType(TextField), keyword);
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text(l.meshTitle), findsOneWidget);
    }
    await tester.tap(find.text(l.meshTitle));
    await finishLoad(tester, meshManager);
    expect(find.byType(MeshPage), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Mesh navigation preserves the profile behind the overflow menu',
    (tester) async {
      await tester.runAsync(() => meshManager.init());
      const profile = Profile(
        id: 'other',
        label: 'Studio',
        autoUpdateDuration: Duration.zero,
      );
      ProfileNodesView.proxiesOverrideForTest = const [
        {'name': 'Local', 'type': 'direct'},
      ];
      addTearDown(() => ProfileNodesView.proxiesOverrideForTest = null);
      globalState.config = globalState.config.copyWith(profiles: [profile]);
      await pumpL10nPage(
        tester,
        const ProfileNodesView(profile: profile),
        locale: const Locale('zh', 'CN'),
        width: 360,
        scale: 1.1,
      );
      expect(find.byTooltip(appLocalizations.meshTitle), findsNothing);
      await captureL10nPage(tester, 'mesh-nodes-toolbar');
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.meshTitle));
      await finishLoad(tester, meshManager);
      expect(
        tester.widget<MeshPage>(find.byType(MeshPage)).profileId,
        profile.id,
      );
      expect(find.text(appLocalizations.meshCreate), findsOneWidget);
      await captureL10nPage(tester, 'mesh-first-node');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ProfileNodesView), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.nodeExport));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(appLocalizations.nodeSelectAll));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_vert), findsNothing);
      await tester.tap(find.byTooltip(appLocalizations.cancel));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  Future<void> finishWrite(
    WidgetTester tester,
    MeshManager store,
    int generation,
  ) async {
    // File callbacks run on the real event loop, their continuations in the
    // test zone. Let both advance until commit or rollback has finished.
    final timer = Stopwatch()..start();
    await tester.pump();
    while (store.busy || store.generation == generation) {
      if (timer.elapsed > const Duration(seconds: 10)) {
        fail(
          'Mesh write did not settle (busy=${store.busy}, '
          'generation=${store.generation}, previous=$generation)',
        );
      }
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    expect(store.busy, isFalse);
    expect(store.generation, greaterThan(generation));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Mesh directory searches and keeps profile defaults and edit order',
    (tester) async {
      final (_, store, original) = await createStore(tester);
      final office = MeshNode.create('Office', type: MeshProtocol.zerotier);
      await tester.runAsync(
        () => store.update((nodes) => [...nodes, office], apply: false),
      );
      globalState.config = globalState.config.copyWith(
        currentProfileId: 'work',
      );
      final loads = <String>[];
      await pumpL10nPage(
        tester,
        MeshPage(
          manager: store,
          profiles: const {'p': 'Home', 'work': 'Work'},
          loadChoices: (id) async {
            loads.add(id);
            return (
              groups: ['Home'],
              fronts: <({String name, String provider})>[],
            );
          },
          command: (op, {id = '', revision = ''}) async =>
              MeshStatus(id: id, protocols: const ['tailscale', 'zerotier']),
        ),
        width: 360,
        locale: const Locale('zh', 'CN'),
        brightness: Brightness.dark,
        scale: 1.1,
        settle: false,
      );
      await finishLoad(tester, store);
      await captureL10nPage(tester, 'mesh-list-mobile');
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      for (final query in ['ZEROtier', 'offi', 'unknown']) {
        await tester.enterText(find.byType(TextField), query);
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsNothing);
        expect(
          find.text(query == 'unknown' ? appLocalizations.noData : 'Office'),
          findsOneWidget,
        );
      }
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(appLocalizations.meshCreate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mesh-add-tailscale')));
      await tester.pumpAndSettle();
      expect(loads, ['work']);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.edit));
      await tester.pumpAndSettle();
      expect(loads, ['work', 'p']);
      await tester.enterText(find.byType(TextField).first, 'Renamed');
      final generation = store.generation;
      await tester.tap(find.text(appLocalizations.save).first);
      await finishWrite(tester, store, generation);
      expect(store.nodes.map((node) => node.id), [original.id, office.id]);
      expect(store.nodes.first.displayName, 'Renamed');
      expect(store.nodes.first.bindings.single.profileId, 'p');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Mesh directory repeated copies have distinct names and independent identities',
    (tester) async {
      final (_, store, original) = await createStore(tester);
      final longName = '📍' * 64;
      await tester.runAsync(
        () => store.update(
          (nodes) => [original.copyWith(displayName: longName)],
          apply: false,
        ),
      );
      await pumpL10nPage(
        tester,
        MeshDetail(
          node: store.nodes.single,
          store: store,
          command: (op, {id = '', revision = ''}) async => MeshStatus(id: id),
          onEdit: () {},
        ),
      );
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        final generation = store.generation;
        await tester.tap(find.text(appLocalizations.meshDuplicate));
        await finishWrite(tester, store, generation);
      }
      expect(store.nodes.map((n) => n.id).toSet(), hasLength(3));
      expect(store.nodes.map((n) => n.displayName).toSet(), hasLength(3));
      expect(
        store.nodes
            .skip(1)
            .every(
              (n) =>
                  !n.enabled &&
                  !n.hasCredential &&
                  !n.displayName.contains('�'),
            ),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('large device list is lazy and hidden pages stop polling', (
    tester,
  ) async {
    final (_, store, node) = await createStore(tester);
    var polls = 0;
    final devices = List.generate(
      2000,
      (i) => MeshDevice(id: '$i', name: 'Device $i', ips: ['100.64.1.1']),
    );
    Future<MeshStatus> command(
      String op, {
      String id = '',
      String revision = '',
    }) async {
      polls++;
      return MeshStatus(
        id: id,
        revision: 'r',
        state: 'connected',
        supported: true,
        devices: devices,
      );
    }

    final elapsed = Stopwatch()..start();
    await pumpL10nPage(
      tester,
      MeshDetail(node: node, store: store, command: command, onEdit: () {}),
      settle: false,
    );
    await tester.pumpAndSettle();
    elapsed.stop();
    final built = find.byType(ListTile).evaluate().length;
    expect(built, lessThan(20));
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -1200),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ListTile).evaluate().length, lessThan(40));
    final before = polls;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 6));
    expect(polls, before);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(polls, greaterThan(before));
    // Debug renderer measurement, not device FPS or a real Tailnet benchmark.
    debugPrint(
      'MESH_UI_MEASUREMENT devices=2000 built=$built firstRenderUs=${elapsed.elapsedMicroseconds}',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel prevents an old login URL from reaching the page', (
    tester,
  ) async {
    final (_, store, node) = await createStore(tester);
    final pending = Completer<MeshStatus>();
    final calls = <String>[];
    Future<MeshStatus> command(
      String op, {
      String id = '',
      String revision = '',
    }) async {
      calls.add(op);
      if (op == 'login') return pending.future;
      return MeshStatus(id: id, revision: 'r', supported: true);
    }

    await pumpL10nPage(
      tester,
      MeshDetail(node: node, store: store, command: command, onEdit: () {}),
    );
    await tester.tap(find.text(appLocalizations.meshLogin));
    await tester.pump();
    expect(calls, contains('login'));
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pumpAndSettle();
    pending.complete(
      const MeshStatus(
        state: 'needsLogin',
        loginUrl: 'https://fixture.invalid/old',
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, contains('cancel'));
    expect(find.text(appLocalizations.meshOpenLogin), findsNothing);
    await captureL10nPage(tester, 'mesh-cancelled-mobile');
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
  Future<MeshChoices> choices(String id) async => (
    groups: ['Home', 'Work'],
    fronts: [(name: 'Entry', provider: 'Subscription A')],
  );
  testWidgets('failed status has a visible manual retry and can recover', (
    tester,
  ) async {
    final (_, store, node) = await createStore(tester);
    var failing = true;
    Future<MeshStatus> command(
      String op, {
      String id = '',
      String revision = '',
    }) async => MeshStatus(
      id: id,
      revision: 'r',
      supported: true,
      state: failing ? 'failed' : 'connected',
      error: failing ? 'timeout' : '',
    );
    await pumpL10nPage(
      tester,
      MeshDetail(node: node, store: store, command: command, onEdit: () {}),
      width: 390,
      brightness: Brightness.dark,
    );
    expect(find.text(appLocalizations.meshTimeout), findsOneWidget);
    await captureL10nPage(tester, 'mesh-failed-mobile');
    failing = false;
    await tester.tap(find.text(appLocalizations.retry));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.meshConnected), findsOneWidget);
    expect(find.text(appLocalizations.meshTimeout), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
  testWidgets('retrying a failed delete never enables a disabled node', (
    tester,
  ) async {
    final (root, _, node) = await createStore(tester);
    final store = MeshManager(
      root: () async => root.path,
      apply: () async {
        throw StateError('apply rejected');
      },
    );
    addTearDown(store.dispose);
    await tester.runAsync(
      () => store.update((_) => [node.copyWith(enabled: false)], apply: false),
    );
    final ops = <String>[];
    await pumpL10nPage(
      tester,
      MeshDetail(
        node: store.nodes.single,
        store: store,
        onEdit: () {},
        command: (op, {id = '', revision = ''}) async {
          ops.add(op);
          return const MeshStatus(protocols: ['tailscale']);
        },
      ),
    );
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.delete));
    await tester.pumpAndSettle();
    final generation = store.generation;
    await tester.tap(find.text(appLocalizations.confirm));
    await finishWrite(tester, store, generation);
    expect(find.text(appLocalizations.retry), findsOneWidget);
    await tester.tap(find.text(appLocalizations.retry));
    await tester.pumpAndSettle();
    expect(ops, isEmpty);
    expect(find.text(appLocalizations.meshConfirmDelete), findsOneWidget);
    expect(store.nodes.single.enabled, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a stale editor cannot bring back a reset identity', (
    tester,
  ) async {
    final (_, store, node) = await createStore(tester);
    await pumpL10nPage(
      tester,
      MeshPage(
        manager: store,
        profiles: const {'p': 'Home'},
        loadChoices: choices,
        command: (op, {id = '', revision = ''}) async =>
            MeshStatus(id: id, revision: 'r', supported: true),
      ),
      width: 1200,
      settle: false,
    );
    await tester.runAsync(() => store.init());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(appLocalizations.edit));
    await tester.pumpAndSettle();
    final replacement = node.newIdentity();
    await tester.runAsync(
      () => store.update((_) => [replacement], apply: false),
    );
    await tester.tap(find.text(appLocalizations.save).first);
    await tester.pump();
    for (
      var i = 0;
      i < 200 &&
          find.byType(MeshEditor).evaluate().isNotEmpty &&
          find.text(appLocalizations.meshOperationFailed).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(store.nodes.map((n) => n.id), [replacement.id]);
    expect(find.byType(MeshEditor), findsOneWidget);
    expect(find.text(appLocalizations.meshOperationFailed), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final reset in [false, true]) {
    testWidgets('mobile ${reset ? 'reset' : 'delete'} returns to the list', (
      tester,
    ) async {
      final (_, store, node) = await createStore(tester);
      await pumpL10nPage(
        tester,
        MeshPage(
          manager: store,
          profiles: const {'p': 'Home'},
          loadChoices: choices,
          command: (op, {id = '', revision = ''}) async =>
              MeshStatus(id: id, revision: 'r', supported: true),
        ),
        width: 390,
        settle: false,
      );
      await tester.runAsync(() => store.init());
      await tester.pumpAndSettle();
      await tester.tap(find.text(node.displayName));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(reset ? appLocalizations.meshReset : appLocalizations.delete),
      );
      await tester.pumpAndSettle();
      final done = Completer<void>();
      void changed() {
        if (!store.busy && !done.isCompleted) done.complete();
      }

      store.addListener(changed);
      final generation = store.generation;
      await tester.tap(find.text(appLocalizations.confirm));
      await finishWrite(tester, store, generation);
      store.removeListener(changed);
      expect(done.isCompleted, true);
      expect(find.byType(MeshDetail), findsNothing);
      if (reset) {
        expect(store.nodes.single.id, isNot(node.id));
        expect(store.nodes.single.enabled, false);
        expect(find.text(node.displayName), findsOneWidget);
      } else {
        expect(store.nodes, isEmpty);
        expect(find.text(appLocalizations.meshEmpty), findsOneWidget);
        await captureL10nPage(tester, 'mesh-empty-mobile');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
  for (final locale in acceptanceLocales) {
    for (final wide in [false, true]) {
      testWidgets(
        'mesh ${locale.toLanguageTag()} ${wide ? 'desktop' : 'mobile'}',
        (tester) async {
          final root = (await tester.runAsync(
            () => Directory.systemTemp.createTemp('mesh-page-'),
          ))!;
          final store = MeshManager(root: () async => root.path);
          final node = MeshNode.create('Tailnet · Home Office').copyWith(
            enabled: true,
            bindings: [
              const MeshBinding(profileId: 'p', groups: ['Home']),
            ],
          );
          await tester.runAsync(
            () => store.update((_) => [node], apply: false),
          );
          final calls = <String>[];
          Future<MeshStatus> command(
            String op, {
            String id = '',
            String revision = '',
          }) async {
            calls.add(op);
            return MeshStatus(
              id: id,
              revision: 'revision-a',
              supported: true,
              state: 'connected',
              network: 'Development Tailnet',
              name: 'Fluxora',
              ips: ['100.64.1.2'],
              devices: [
                const MeshDevice(
                  id: 'one',
                  name: 'Office workstation with a long device name',
                  ips: ['100.64.1.3'],
                  online: true,
                  exitNode: true,
                ),
                const MeshDevice(
                  id: 'two',
                  name: 'Travel laptop',
                  ips: ['100.64.1.4'],
                ),
              ],
            );
          }

          await pumpL10nPage(
            tester,
            MeshPage(
              manager: store,
              profiles: const {'p': 'Home'},
              loadChoices: choices,
              command: command,
            ),
            locale: locale,
            width: wide ? 1180 : 390,
            brightness: wide ? Brightness.light : Brightness.dark,
            scale: 1.15,
            settle: false,
          );
          await tester.runAsync(() async {
            await store.init();
          });
          await tester.pumpAndSettle();
          if (!wide) {
            await tester.tap(find.text(node.displayName));
            await tester.pumpAndSettle();
          }
          await captureL10nPage(
            tester,
            'mesh-${locale.toLanguageTag()}-${wide ? 'desktop' : 'mobile'}',
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Development Tailnet'), findsOneWidget);
          expect(calls.where((c) => c != 'status'), isEmpty);
          await tester.pumpWidget(const SizedBox.shrink());
          store.dispose();
          await tester.runAsync(() => root.delete(recursive: true));
        },
      );
    }
  }
  Future<void> openPicker(WidgetTester tester, String field) async {
    final target = find.byKey(ValueKey('mesh-$field'));
    if (target.evaluate().isEmpty) {
      await tester.dragUntilVisible(
        target,
        find.byType(ListView).last,
        const Offset(0, -200),
      );
    }
    if (target.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('mesh editor skips deleted profiles and preserves bindings', (
    tester,
  ) async {
    var node = MeshNode.create('Office').copyWith(
      bindings: [
        const MeshBinding(profileId: 'deleted', groups: ['Archive']),
        const MeshBinding(profileId: 'work', groups: ['Work']),
      ],
    );
    final loads = <String>[];
    await pumpL10nPage(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<MeshNode>(
            MaterialPageRoute(
              builder: (_) => MeshEditor(
                node: node,
                profiles: const {'home': 'Personal', 'work': 'Office profile'},
                loadChoices: (id) {
                  loads.add(id);
                  return choices(id);
                },
                onSave: (updated) async {
                  node = updated;
                },
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(loads, ['work']);
    await tester.enterText(find.byType(TextField).first, 'Renamed');
    await tester.tap(find.text(appLocalizations.save).first);
    await tester.pumpAndSettle();
    expect(node.displayName, 'Renamed');
    expect(node.bindings.map((b) => b.profileId), ['deleted', 'work']);
    expect(node.bindings.first.groups, ['Archive']);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(loads, ['work', 'work']);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Archive'), findsNothing);
    expect(node.bindings.last.groups, ['Work']);
  });
  testWidgets('mesh editor saves exact provider binding and keeps identity', (
    tester,
  ) async {
    final original = MeshNode.create('Home').copyWith(
      protocolConfig: const {
        'advertise-tags': ['tag:existing'],
      },
      bindings: [
        const MeshBinding(
          profileId: 'p',
          groups: ['Home'],
          front: 'Entry',
          provider: 'Subscription A',
        ),
      ],
    );
    MeshNode? saved;
    await pumpL10nPage(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            saved = await Navigator.of(context).push<MeshNode>(
              MaterialPageRoute(
                builder: (_) => MeshEditor(
                  node: original,
                  profiles: const {'p': 'Home'},
                  loadChoices: choices,
                ),
              ),
            );
          },
          child: const Text('Open'),
        ),
      ),
      width: 390,
      scale: 1.3,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Entry · Subscription A'), findsOneWidget);
    await captureL10nPage(tester, 'mesh-editor-mobile');
    final tagsField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == appLocalizations.meshAdvertiseTags,
    );
    await tester.enterText(tagsField, 'tag:infra, tag:admin');
    await tester.tap(find.text(appLocalizations.save).first);
    await tester.pumpAndSettle();
    expect(saved?.id, original.id);
    expect(saved?.bindings.single.provider, 'Subscription A');
    expect(saved?.protocolConfig['accept-routes'], false);
    expect(saved?.protocolConfig['advertise-tags'], ['tag:infra', 'tag:admin']);
    expect(tester.takeException(), isNull);
  });
  for (final wide in [false, true]) {
    final layout = wide ? 'desktop' : 'mobile';
    testWidgets('mesh pickers preserve per-profile selections on $layout', (
      tester,
    ) async {
      final previous = clashCore.clashInterface;
      final core = _FrontCore();
      clashCore.clashInterface = core;
      addTearDown(() => clashCore.clashInterface = previous);
      globalState.config = globalState.config.copyWith(
        currentProfileId: 'work',
      );
      globalState.appState = globalState.appState.copyWith(isInit: true);
      final original = MeshNode.create('工作室内网').copyWith(
        protocolConfig: {'hostname': 'studio-laptop'},
        bindings: const [
          MeshBinding(profileId: 'work', groups: ['办公协作']),
          MeshBinding(
            profileId: 'home',
            groups: ['家庭影音'],
            front: '东京 01',
            provider: '东亚专线',
          ),
        ],
      );
      MeshNode? saved;
      await pumpL10nPage(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<MeshNode>(
              MaterialPageRoute(
                builder: (_) => MeshEditor(
                  node: original,
                  profiles: const {
                    'work': '工作室 · 日常',
                    'home': '家庭网络',
                    'travel': '出差专用',
                    'test': '开发与测试',
                  },
                  loadChoices: (id) async => (
                    groups: id == 'work'
                        ? [
                            '办公协作',
                            '媒体服务',
                            '开发工具',
                            '云端同步',
                            '国际资讯',
                            for (var i = 1; i <= 1000; i++) '项目组 $i',
                            '实验室',
                          ]
                        : ['家庭影音'],
                    fronts: [
                      (name: '东京 01', provider: '星海网络'),
                      (name: '东京 01', provider: '东亚专线'),
                      (name: '新加坡 02', provider: '星海网络'),
                      (name: '香港 03', provider: ''),
                      (name: '办公协作', provider: ''),
                      (name: '办公协作', provider: '工作室专线'),
                      (name: '开发工具', provider: ''),
                    ],
                  ),
                  onSave: (node) async {
                    saved = node;
                  },
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
        locale: const Locale('zh', 'CN'),
        width: wide ? 1180 : 390,
        brightness: wide ? Brightness.light : Brightness.dark,
        scale: 1.1,
      );
      Future<void> tap(String label) async {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      final search = find.byKey(const ValueKey('choice-picker-search'));
      await tap('Open');
      expect(find.text('媒体服务'), findsNothing);
      await openPicker(tester, 'groups');
      expect(find.text('实验室'), findsNothing);
      await tap('媒体服务');
      await captureL10nPage(tester, 'mesh-groups-$layout');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('办公协作'), findsOneWidget);
      await openPicker(tester, 'groups');
      await tester.enterText(search, '实验');
      await tester.pumpAndSettle();
      await tap('实验室');
      await tap(appLocalizations.confirm);
      await openPicker(tester, 'front');
      final speed = find.byKey(const ValueKey('hop-delay-test'));
      expect(core.tested, isEmpty);
      await tester.longPress(find.text('东京 01').first);
      await tester.pumpAndSettle();
      expect(core.tested, [('东京 01', '星海网络')]);
      expect(find.text('62 ms'), findsOneWidget);
      await tester.tap(speed);
      await tester.pumpAndSettle();
      expect(core.tested, hasLength(7));
      expect(core.tested, isNot(contains(('办公协作', ''))));
      expect(find.text('62 ms'), findsOneWidget);
      expect(find.text('108 ms'), findsOneWidget);
      expect(find.text(appLocalizations.timeoutLabel), findsOneWidget);
      expect(
        globalState.appController.ref.read(delayDataSourceProvider),
        isEmpty,
      );
      await captureL10nPage(tester, 'mesh-front-$layout');
      expect(find.text('东京 01'), findsNWidgets(2));
      expect(find.text('办公协作'), findsOneWidget);
      expect(find.text('工作室专线'), findsOneWidget);
      await tap('开发工具');
      await openPicker(tester, 'groups');
      await tester.enterText(search, '开发工具');
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.noData), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await openPicker(tester, 'front');
      await tester.enterText(search, '东亚专线');
      await tester.pumpAndSettle();
      expect(find.text('东京 01'), findsOneWidget);
      await tester.tap(speed);
      await tester.pumpAndSettle();
      expect(core.tested, hasLength(8));
      expect(core.tested.last, ('东京 01', '东亚专线'));
      await tap('108 ms');
      expect(core.tested, hasLength(9));
      await tap('东京 01');
      await captureL10nPage(tester, 'mesh-bindings-$layout');
      await openPicker(tester, 'profile');
      await captureL10nPage(tester, 'mesh-profile-$layout');
      await tap('出差专用');
      await openPicker(tester, 'front');
      expect(search, findsNothing);
      expect(find.text('东京 01'), findsNothing);
      await openPicker(tester, 'profile');
      await tap('家庭网络');
      expect(find.text('家庭影音'), findsOneWidget);
      await openPicker(tester, 'front');
      expect(tester.widget<IconButton>(speed).onPressed, isNull);
      await tester.longPress(find.text('东京 01').first);
      await tester.pumpAndSettle();
      expect(core.tested, hasLength(9));
      await tap(appLocalizations.meshNoFront);
      await openPicker(tester, 'profile');
      await tap('工作室 · 日常');
      expect(find.text('东京 01 · 东亚专线'), findsOneWidget);
      await tester.tap(find.text(appLocalizations.save).first);
      await tester.pumpAndSettle();
      expect(saved!.bindings, hasLength(2));
      final work = saved!.bindings.singleWhere((b) => b.profileId == 'work');
      final home = saved!.bindings.singleWhere((b) => b.profileId == 'home');
      expect(work.groups, ['办公协作', '实验室']);
      expect((work.front, work.provider), ('东京 01', '东亚专线'));
      expect(home.groups, ['家庭影音']);
      expect((home.front, home.provider), ('', ''));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mesh pickers stop stale probes and distinguish errors', (
    tester,
  ) async {
    final previous = clashCore.clashInterface;
    final core = _FrontCore();
    clashCore.clashInterface = core;
    addTearDown(() => clashCore.clashInterface = previous);
    globalState.config = globalState.config.copyWith(
      currentProfileId: 'work',
      profiles: const [Profile(id: 'work', autoUpdateDuration: Duration.zero)],
      proxiesStyle: globalState.config.proxiesStyle.copyWith(
        concurrencyLimit: 1,
      ),
    );
    globalState.appState = globalState.appState.copyWith(isInit: true);
    await pumpL10nPage(
      tester,
      MeshEditor(
        node: MeshNode.create('Office').copyWith(
          bindings: const [
            MeshBinding(profileId: 'work', groups: ['Work']),
          ],
        ),
        profiles: const {'work': 'Office'},
        loadChoices: (_) async => (
          groups: ['Work'],
          fronts: [
            for (final source in ['Online', 'Rejected', 'Timeout'])
              (name: 'Entry', provider: source),
          ],
        ),
      ),
    );
    await openPicker(tester, 'front');
    final batch = find.byKey(const ValueKey('hop-delay-test'));
    await tester.tap(batch);
    await tester.pumpAndSettle();
    expect(find.text('35 ms'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FluxoraLatencyBadge),
        matching: find.text(appLocalizations.timeoutLabel),
      ),
      findsOneWidget,
    );
    expect(
      find.byTooltip(appLocalizations.uiErrorSpeedTestUnavailable),
      findsOneWidget,
    );
    final controller = globalState.appController;
    controller.updateCurrentSelectedMap('Routing', 'Other');
    await tester.pumpAndSettle();
    expect(find.text('35 ms'), findsNothing);
    core.hold = Completer<void>();
    await tester.tap(batch);
    await tester.pump();
    expect(core.tested, hasLength(4));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    core.hold!.complete();
    await tester.pumpAndSettle();
    expect(core.tested, hasLength(4));
    expect(core.callbackCompleterMap, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mesh pickers repair missing bindings on a narrow RTL screen', (
    tester,
  ) async {
    final node = MeshNode.create('Office').copyWith(
      bindings: const [
        MeshBinding(
          profileId: 'work',
          groups: ['Old group', 'Work'],
          front: 'Entry',
          provider: 'Subscription B',
        ),
      ],
    );
    MeshNode? saved;
    await pumpL10nPage(
      tester,
      MeshEditor(
        node: node,
        profiles: const {'work': 'A long profile name for the office network'},
        loadChoices: choices,
        onSave: (updated) async => saved = updated,
      ),
      width: 320,
      scale: 1.5,
      locale: const Locale('fa'),
    );
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final l = appLocalizations;
    await openPicker(tester, 'groups');
    expect(find.text(l.domainUnavailable), findsOneWidget);
    await tester.tap(find.text('Old group'));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('choice-picker-search'));
    await tester.enterText(search, 'missing');
    tester.view.viewInsets = const FakeViewPadding(bottom: 326);
    await tester.pumpAndSettle();
    expect(find.text(l.noData), findsOneWidget);
    expect(tester.getBottomRight(find.text(l.confirm)).dy, lessThan(314));
    await tester.tap(find.byTooltip(l.uiClearSearch));
    await tester.pumpAndSettle();
    await captureL10nPage(tester, 'mesh-groups-rtl-keyboard');
    await tester.tap(find.text(l.confirm));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await openPicker(tester, 'front');
    expect(find.textContaining('Subscription B · '), findsOneWidget);
    await captureL10nPage(tester, 'mesh-front-rtl-missing');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.save).first);
    await tester.pumpAndSettle();
    expect(saved, isNull);
    expect(find.text(l.meshBindingInvalid), findsOneWidget);
    await openPicker(tester, 'front');
    await tester.tap(find.text('Subscription A'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 1100));
    await tester.pumpAndSettle();
    expect(find.text(l.meshBindingInvalid), findsNothing);
    await tester.tap(find.text(l.save).hitTestable().first);
    await tester.pumpAndSettle();
    expect(saved?.bindings.single.groups, ['Work']);
    expect(saved?.bindings.single.provider, 'Subscription A');
    expect(tester.takeException(), isNull);
  });

  test('control payload tracks capabilities, generation and route changes', () {
    final payload = {
      'protocol': 'zerotier',
      'protocols': ['easytier', 'zerotier'],
      'routes': ['10.22.0.0/16'],
      'runtimeReady': true,
      'generation': 3,
    };
    final status = MeshStatus.fromJson(payload);
    expect(status.protocols, contains('easytier'));
    expect(status.protocol, 'zerotier');
    expect(status.routes, ['10.22.0.0/16']);
    expect(status.runtimeReady, isTrue);
    expect(
      status.sameAs(MeshStatus.fromJson({...payload, 'generation': 2})),
      isFalse,
    );
    expect(
      status.sameAs(MeshStatus.fromJson({...payload, 'routes': []})),
      isFalse,
    );
  });

  for (final type in [MeshProtocol.easytier, MeshProtocol.zerotier]) {
    final easy = type == MeshProtocol.easytier;
    final config = easy
        ? <String, dynamic>{
            'network-name': 'Studio',
            'peers': ['tcp://192.0.2.1:11010'],
            'network-secret': 'synthetic-test-input',
          }
        : <String, dynamic>{'network': '1234567890abcdef'};
    for (final wide in [false, true]) {
      final layout = wide ? 'desktop' : 'mobile';
      testWidgets(
        '${type.name} $layout creates from protocol picker, validates and binds',
        (tester) async {
          final (_, store, _) = await createStore(tester);
          await pumpL10nPage(
            tester,
            MeshPage(
              manager: store,
              profiles: const {'p': 'Studio'},
              loadChoices: choices,
              command: (op, {id = '', revision = ''}) async => MeshStatus(
                id: id,
                supported: true,
                revision: 'r',
                protocols: const ['tailscale', 'easytier', 'zerotier'],
              ),
            ),
            width: wide ? 1180 : 390,
            scale: 1.1,
            brightness: wide ? Brightness.light : Brightness.dark,
            locale: const Locale('zh', 'CN'),
            settle: false,
          );
          await tester.runAsync(() => store.init());
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(appLocalizations.meshCreate));
          await tester.pumpAndSettle();
          await captureL10nPage(tester, 'mesh-choose-$layout');
          await tester.tap(find.byKey(ValueKey('mesh-add-${type.name}')));
          await tester.pumpAndSettle();
          expect(find.byType(MeshEditor), findsOneWidget);
          expect(find.text(appLocalizations.meshAuthKey), findsNothing);
          Finder field(String label) => find.byWidgetPredicate(
            (widget) =>
                widget is TextField && widget.decoration?.labelText == label,
          );
          await openPicker(tester, 'groups');
          await tester.tap(find.text('Home').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text(appLocalizations.confirm));
          await tester.pumpAndSettle();
          await tester.tap(find.text(appLocalizations.save).first);
          await tester.pumpAndSettle();
          expect(
            find.text(
              easy
                  ? appLocalizations.meshEasyInvalid
                  : appLocalizations.meshZeroInvalid,
            ),
            findsOneWidget,
          );
          if (easy) {
            await tester.enterText(
              field(appLocalizations.meshNetworkName),
              'Studio',
            );
            await tester.enterText(
              field(appLocalizations.meshPeer),
              'tcp://192.0.2.1:11010',
            );
            final secret = field(appLocalizations.meshNetworkSecret);
            final input = tester.widget<TextField>(secret);
            expect(input.obscureText, isTrue);
            expect(input.enableSuggestions, isFalse);
            expect(input.enableIMEPersonalizedLearning, isFalse);
            await tester.enterText(secret, 'synthetic-test-input');
          } else {
            await tester.enterText(
              field(appLocalizations.meshNetworkId),
              '1234567890ABCDEF',
            );
          }
          final generation = store.generation;
          await tester.tap(find.text(appLocalizations.save).first);
          await finishWrite(tester, store, generation);
          expect(store.nodes.length, 2);
          final saved = store.nodes.last;
          expect(saved.type, type);
          expect(saved.enabled, isFalse);
          expect(saved.bindings.single.groups, ['Home']);
          expect(saved.protocolConfig.containsKey('network-secret'), isFalse);
          if (easy) {
            expect(saved.hasCredential, isTrue);
          } else {
            expect(saved.protocolConfig['network'], '1234567890abcdef');
          }
          if (!wide) {
            await tester.tap(find.text(saved.displayName));
            await tester.pumpAndSettle();
          }
          await tester.tap(find.byType(PopupMenuButton<String>));
          await tester.pumpAndSettle();
          await tester.tap(find.text(appLocalizations.edit));
          await tester.pumpAndSettle();
          if (easy) {
            final key = tester.widget<TextField>(
              field(appLocalizations.meshNetworkSecret),
            );
            expect(key.controller!.text, isEmpty);
            expect(find.text(appLocalizations.meshKeepKey), findsOneWidget);
          }
          await captureL10nPage(tester, '${type.name}-editor-$layout');
          final handled = await tester.binding.handlePopRoute();
          expect(handled, isTrue);
          await tester.pumpAndSettle();
          expect(find.byType(MeshEditor), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
      for (final locale in acceptanceLocales) {
        testWidgets(
          '${type.name} $layout ${locale.toLanguageTag()} operation states',
          (tester) async {
            final (_, store, tailnet) = await createStore(tester);
            final node = MeshNode.create(easy ? 'Studio' : 'Office', type: type)
                .copyWith(
                  bindings: tailnet.bindings,
                  enabled: true,
                  protocolConfig: config,
                );
            await tester.runAsync(
              () => store.update(
                (_) => [
                  node,
                  tailnet.copyWith(enabled: false),
                  MeshNode.create(
                    easy ? 'Office' : 'Studio',
                    type: easy ? MeshProtocol.zerotier : MeshProtocol.easytier,
                  ).copyWith(
                    protocolConfig: easy
                        ? {'network': '1234567890abcdef'}
                        : {
                            'network-name': 'Studio',
                            'peers': ['tcp://192.0.2.1:11010'],
                          },
                  ),
                ],
                apply: false,
              ),
            );
            var state = 'disconnected';
            final calls = <String>[];
            Future<MeshStatus> command(
              String op, {
              String id = '',
              String revision = '',
            }) async {
              calls.add(op);
              if (op != 'status') expect(revision, 'r');
              if (op == 'start') state = easy ? 'connecting' : 'needsApproval';
              if (op == 'cancel') state = 'disconnected';
              return MeshStatus(
                protocol: type.name,
                id: id,
                revision: 'r',
                supported: true,
                state: state,
                runtimeReady: state != 'disconnected',
                network: easy ? 'Studio LAN' : '1234567890abcdef',
                name: easy ? 'Fluxora' : '0123456789',
                ips: state == 'connected' ? const ['10.22.0.7'] : const [],
                routes: state == 'connected' && !easy
                    ? const ['10.22.0.0/16']
                    : const [],
                devices: state == 'connected'
                    ? const [
                        MeshDevice(
                          id: '1',
                          name: 'Studio Mac',
                          online: true,
                          ips: ['10.22.0.8'],
                        ),
                        MeshDevice(id: '2', name: 'Tablet'),
                      ]
                    : const [],
              );
            }

            await pumpL10nPage(
              tester,
              MeshPage(
                manager: store,
                profiles: const {'p': 'Home'},
                loadChoices: choices,
                command: command,
              ),
              locale: locale,
              width: wide ? 1180 : 390,
              scale: 1.2,
              brightness: wide ? Brightness.light : Brightness.dark,
              settle: false,
            );
            await tester.runAsync(() => store.init());
            await tester.pumpAndSettle();
            if (!wide) {
              await tester.tap(find.text(node.displayName));
              await tester.pumpAndSettle();
            }
            expect(find.text(appLocalizations.meshLogin), findsNothing);
            expect(find.text(appLocalizations.meshLogout), findsNothing);
            await tester.tap(
              find.text(
                easy ? appLocalizations.start : appLocalizations.meshJoin,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              find.text(
                easy
                    ? appLocalizations.meshWaitingPeer
                    : appLocalizations.meshApproval,
              ),
              findsOneWidget,
            );
            expect(find.text(appLocalizations.meshJoined), findsNothing);
            if (locale == const Locale('zh', 'CN')) {
              await captureL10nPage(tester, '${type.name}-waiting-$layout');
            }
            if (!easy) {
              state = 'denied';
              await tester.pump(const Duration(seconds: 6));
              await tester.pumpAndSettle();
              expect(find.text(appLocalizations.meshDenied), findsOneWidget);
              expect(find.text(appLocalizations.meshJoined), findsNothing);
            }
            state = 'connected';
            await tester.pump(const Duration(seconds: 6));
            await tester.pumpAndSettle();
            expect(find.text(appLocalizations.meshJoined), findsOneWidget);
            if (!easy) {
              await tester.tap(find.text(appLocalizations.meshNetworkRoutes));
              await tester.pumpAndSettle();
              expect(find.text('10.22.0.0/16'), findsOneWidget);
            }
            await captureL10nPage(
              tester,
              '${type.name}-${locale.toLanguageTag()}-$layout',
            );
            await tester.tap(
              find.text(
                easy ? appLocalizations.stop : appLocalizations.meshLeave,
              ),
            );
            await tester.pumpAndSettle();
            expect(calls.where((op) => op != 'status'), ['start', 'cancel']);
            expect(
              find.text(appLocalizations.meshDisconnected),
              findsOneWidget,
            );
            expect(find.text('Studio Mac'), findsNothing);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
  }
  testWidgets(
    'a login link from a retired generation is discarded before opening',
    (tester) async {
      final (_, store, node) = await createStore(tester);
      var generation = 1;
      Future<MeshStatus> command(
        String op, {
        String id = '',
        String revision = '',
      }) async => MeshStatus(
        id: id,
        revision: 'r',
        generation: generation,
        supported: true,
        protocol: 'tailscale',
        state: 'needsLogin',
        loginUrl: 'https://example.invalid/fixture',
      );
      await pumpL10nPage(
        tester,
        MeshDetail(node: node, store: store, command: command, onEdit: () {}),
      );
      generation++;
      await tester.tap(find.text(appLocalizations.meshOpenLogin));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.meshOpenLogin), findsNothing);
      expect(find.text(appLocalizations.meshBindingInvalid), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'activation refuses a missing protocol before changing the active node',
    (tester) async {
      final (_, store, active) = await createStore(tester);
      final inactive = MeshNode.create('Office', type: MeshProtocol.zerotier)
          .copyWith(
            protocolConfig: const {'network': '1234567890abcdef'},
            bindings: active.bindings,
          );
      await tester.runAsync(
        () => store.update((nodes) => [...nodes, inactive], apply: false),
      );
      final ops = <String>[];
      await pumpL10nPage(
        tester,
        MeshDetail(
          node: inactive,
          store: store,
          onEdit: () {},
          command: (op, {id = '', revision = ''}) async {
            ops.add(op);
            return const MeshStatus(protocols: ['tailscale']);
          },
        ),
      );
      await tester.pump(const Duration(seconds: 20));
      expect(ops, isEmpty);
      await tester.tap(find.text(appLocalizations.meshEnabled));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.meshUnsupported), findsOneWidget);
      expect(store.nodes.where((n) => n.enabled).single.id, active.id);
      expect(ops, ['capabilities']);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'secure storage failure stays in editor, retries with no credential on route result',
    (tester) async {
      final (_, _, original) = await createStore(tester);
      final savedKey = original.copyWith(credentialRef: utils.uuidV4);
      var attempts = 0;
      MeshNode? result;
      await pumpL10nPage(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<MeshNode>(
                MaterialPageRoute(
                  builder: (_) => MeshEditor(
                    node: savedKey,
                    profiles: const {'p': 'Home'},
                    loadChoices: choices,
                    onSave: (node) async {
                      attempts++;
                      expect(node.protocolConfig['auth-key'], '');
                      if (attempts == 1) throw const MeshCredentialException();
                    },
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.meshKeepKey), findsOneWidget);
      await tester.tap(find.text(appLocalizations.meshClearKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.save).first);
      await tester.pumpAndSettle();
      expect(find.byType(MeshEditor), findsOneWidget);
      expect(find.text(appLocalizations.meshCredentialError), findsOneWidget);
      expect(result, isNull);
      await tester.tap(find.text(appLocalizations.retry));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(result?.protocolConfig.containsKey('auth-key'), isFalse);
      expect(find.byType(MeshEditor), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
