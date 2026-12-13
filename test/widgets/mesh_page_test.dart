import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/models/mesh_status.dart';
import 'package:fluxora/views/mesh/mesh_page.dart';
import 'package:fluxora/common/common.dart';
import '../support/l10n_page_harness.dart';
import '../support/l10n_acceptance_fonts.dart';
import '../support/phase_acceptance.dart';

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
    await tester.tap(find.byTooltip(appLocalizations.refresh));
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.meshConnected), findsOneWidget);
    expect(find.text(appLocalizations.meshTimeout), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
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
      await tester.tap(find.text(appLocalizations.confirm));
      await tester.pumpAndSettle();
      // Real file I/O completes between frames; advance both the real event
      // loop and the widget test's microtask queue until the save finishes.
      for (var i = 0; i < 200 && !done.isCompleted; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      store.removeListener(changed);
      await tester.pumpAndSettle();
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
  testWidgets('mesh editor saves exact provider binding and keeps identity', (
    tester,
  ) async {
    final original = MeshNode.create('Home').copyWith(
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
    await tester.tap(find.text(appLocalizations.save).first);
    await tester.pumpAndSettle();
    expect(saved?.id, original.id);
    expect(saved?.bindings.single.provider, 'Subscription A');
    expect(saved?.protocolConfig['accept-routes'], false);
    expect(tester.takeException(), isNull);
  });
}
