import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/services/mesh_config.dart';
import 'package:fluxora/services/mesh_credentials.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import '../support/temp_dir_cleanup.dart';

class _FailOnceCredentials extends MeshCredentials {
  var deletes = 0;
  @override
  Future<void> delete(String ref) async {
    if (++deletes == 1) throw const MeshCredentialException();
    await super.delete(ref);
  }
}

class _DelayedCredentials extends MeshCredentials {
  final readStarted = Completer<void>();
  final release = Completer<void>();
  @override
  Future<String> read(MeshNode node) async {
    readStarted.complete();
    await release.future;
    return super.read(node);
  }
}

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('mesh-credential-');
  });
  tearDown(() => deleteTempDirWithRetry(root));

  const marker = 'synthetic-mesh-test-value';
  const peer = 'tcp://127.0.0.1:40001';
  const binding = MeshBinding(
    profileId: 'local',
    groups: ['home', 'work'],
    front: 'fixed',
    provider: 'exact',
  );

  MeshNode build(MeshProtocol type) =>
      MeshNode.create('local', type: type).copyWith(
        enabled: true,
        bindings: [binding],
        protocolConfig: switch (type) {
          MeshProtocol.tailscale => {'auth-key': marker},
          MeshProtocol.easytier => {
            'network-name': 'test',
            'network-secret': marker,
            'peers': [peer],
          },
          MeshProtocol.zerotier => {'network': 'a123456789abcdef'},
        },
      );
  for (final type in MeshProtocol.values) {
    test(
      '${type.name} local ref, reload, provider isolation, copy and reset',
      () async {
        final store = MeshManager(root: () async => root.path);
        final raw = build(type);
        expect(jsonEncode(raw.toJson()), isNot(contains(marker)));
        await store.update((_) => [raw]);
        final n = store.nodes.single;
        expect(n.hasCredential, isTrue);
        expect(n.protocolConfig.containsKey(n.credentialField), isFalse);
        await store.update(
          (items) => [items.single.copyWith(displayName: 'renamed')],
        );
        final restart = MeshManager(root: () async => root.path);
        await restart.init();
        final loaded = restart.nodes.single;
        expect(loaded.credentialRef, n.credentialRef);
        final launch = await restart.activation(n.id);
        if (type == MeshProtocol.zerotier) {
          expect(base64Decode(launch['credential']!).length, 32);
        } else {
          expect(launch['credential'] == marker, isTrue);
        }
        final archive = jsonEncode(store.backup());
        expect(archive, isNot(contains(marker)));
        expect(archive, isNot(contains(n.credentialRef)));
        final recovered = MeshManager.importBackup(
          jsonDecode(archive),
          (id) => id,
        ).single;
        expect(recovered.enabled || recovered.hasCredential, isFalse);
        expect(recovered.id, isNot(n.id));
        final config = <String, dynamic>{
          'proxies': [
            {'name': 'fixed', 'type': 'ss'},
          ],
          'proxy-providers': {
            'exact': {'type': 'inline'},
          },
          'proxy-groups': [
            for (final name in ['home', 'work', 'other'])
              {
                'name': name,
                'type': 'select',
                'proxies': ['fixed'],
              },
          ],
        };
        for (var i = 0; i < 2; i++) {
          await applyMeshConfig(
            config,
            restart.nodes,
            'local',
            (_) async => [
              {'name': 'fixed', 'type': 'ss'},
            ],
          );
          final proxy = (config['proxies'] as List).last as Map;
          expect(proxy['type'], type.name);
          expect(proxy['mesh-credential-ref'], n.credentialRef);
          expect(proxy['dialer-proxy'], '${n.outboundName}:front');
          expect(jsonEncode(config), isNot(contains(launch['credential']!)));
          final groups = config['proxy-groups'] as List;
          expect(groups.last['empty-fallback'], 'REJECT');
          expect(groups.last['use'], ['exact']);
          for (final g in groups.take(2)) {
            expect(
              (g['proxies'] as List).where((v) => v == n.outboundName).length,
              1,
            );
          }
          expect(groups[2]['proxies'], ['fixed']);
        }
        final copy = loaded.newIdentity();
        expect(copy.hasCredential, isFalse);
        await restart.update((_) => [copy]);
        await expectLater(
          restart.credentials.read(loaded),
          throwsA(isA<MeshCredentialException>()),
        );
        await expectLater(
          restart.activation(copy.id),
          throwsA(isA<MeshCredentialException>()),
        );
        await for (final file in Directory('${root.path}/mesh').list()) {
          if (file is File) {
            expect(
              (await file.readAsString()).contains(launch['credential']!),
              isFalse,
            );
          }
        }
      },
    );
  }
  test(
    'legacy plaintext and crash recovery copies migrate before publication',
    () async {
      final store = MeshManager(root: () async => root.path);
      final raw = build(MeshProtocol.tailscale);
      final legacy = jsonEncode({
        'version': 1,
        'nodes': [
          {...raw.toJson(), 'protocolConfig': raw.protocolConfig},
        ],
      });
      final path = await store.filePath;
      await File(path).parent.create(recursive: true);
      for (final ext in ['', '.bak', '.1.tmp']) {
        await File(path + ext).writeAsString(legacy);
      }
      await store.init();
      expect((await store.activation(raw.id))['credential'] == marker, isTrue);
      for (final ext in ['', '.bak', '.1.tmp']) {
        expect(
          (await File(path + ext).readAsString()).contains(marker),
          isFalse,
        );
      }
      final original = store.nodes.single;
      await store.retireAuthKey(raw.id, original.credentialRef);
      expect(
        (await store.activation(raw.id)).containsKey('credential'),
        isFalse,
      );
      await expectLater(
        store.credentials.read(original),
        throwsA(isA<MeshCredentialException>()),
      );
    },
  );
  test(
    'failed apply reverts vault version, successful replacement retires only prior key',
    () async {
      var calls = 0;
      final store = MeshManager(
        root: () async => root.path,
        apply: () async {
          if (++calls == 2) throw StateError('fixture');
        },
      );
      await store.update((_) => [build(MeshProtocol.tailscale)]);
      final old = store.nodes.single;
      final next = old.copyWith(
        protocolConfig: {'auth-key': 'changed-synthetic'},
      );
      await expectLater(store.update((_) => [next]), throwsStateError);
      final recovered = MeshManager(root: () async => root.path);
      await recovered.init();
      expect(
        (await recovered.activation(old.id))['credential'] == marker,
        isTrue,
      );
      await store.update((_) => [next]);
      await store.retireAuthKey(old.id, old.credentialRef);
      expect(
        (await store.activation(old.id))['credential'] == 'changed-synthetic',
        isTrue,
      );
      await expectLater(
        store.credentials.read(old),
        throwsA(isA<MeshCredentialException>()),
      );
    },
  );
  test(
    'retired keys stay retired after restarting and backup recovery',
    () async {
      final store = MeshManager(root: () async => root.path);
      await store.update((_) => [build(MeshProtocol.tailscale)]);
      final old = store.nodes.single;
      await store.retireAuthKey(old.id, old.credentialRef);
      expect(store.cleanupPending, isFalse);
      for (final corrupt in [false, true]) {
        if (corrupt) await File(await store.filePath).writeAsString('{');
        final restart = MeshManager(root: () async => root.path);
        await restart.init();
        expect(restart.nodes.single.hasCredential, isFalse);
        expect(restart.cleanupPending, isFalse);
      }
    },
  );

  test('failed key retirement stays pending until durable cleanup', () async {
    final vault = _FailOnceCredentials();
    MeshManager open() =>
        MeshManager(root: () async => root.path, credentials: vault);
    final store = open();
    await store.update((_) => [build(MeshProtocol.tailscale)]);
    final old = store.nodes.single;
    await store.update(
      (_) => [
        old.copyWith(protocolConfig: {'auth-key': ''}),
      ],
      apply: false,
    );
    expect(store.cleanupPending, isTrue);
    final restart = open();
    await restart.init();
    expect(restart.cleanupPending, isTrue);
    await restart.cleanupRetired();
    expect(restart.cleanupPending, isFalse);
    await expectLater(vault.read(old), throwsA(isA<MeshCredentialException>()));
    final recovered = open();
    await recovered.init();
    expect(recovered.cleanupPending, isFalse);
    expect(vault.deletes, 2);
  });

  test('old platform read cannot activate a replacement generation', () async {
    final vault = _DelayedCredentials();
    final store = MeshManager(root: () async => root.path, credentials: vault);
    await store.update((_) => [build(MeshProtocol.easytier)]);
    final pending = store.activation(store.nodes.single.id);
    await vault.readStarted.future;
    await store.update((items) => [items.single.copyWith(enabled: false)]);
    vault.release.complete();
    await expectLater(pending, throwsA(isA<MeshCredentialException>()));
  });
  test('truncated recovery file does not block valid primary', () async {
    final store = MeshManager(root: () async => root.path);
    await store.update((_) => [build(MeshProtocol.easytier)]);
    final tmp = File('${await store.filePath}.1.tmp');
    await tmp.writeAsBytes([0xe4, 0xb8]);
    final restart = MeshManager(root: () async => root.path);
    await restart.init();
    expect(restart.nodes.single.id, store.nodes.single.id);
    expect((await tmp.readAsString()).contains(marker), isFalse);
  });

  test('a queued enable cannot rotate a newly created ZeroTier key', () async {
    final store = MeshManager(root: () async => root.path);
    final stale = build(MeshProtocol.zerotier);
    await store.update((_) => [stale.copyWith(enabled: false)]);
    final first = store.update((_) => [stale]);
    final second = store.update((_) => [stale]);
    await first;
    final saved = store.nodes.single;
    await expectLater(second, throwsA(isA<MeshCredentialException>()));
    expect(store.nodes.single.credentialRef == saved.credentialRef, isTrue);
    expect((await store.credentials.read(saved)).isNotEmpty, isTrue);
  });

  for (final operation in ['replace', 'reject', 'delete', 'logout']) {
    test(
      'recovery only restores the committed version after $operation',
      () async {
        var calls = 0;
        final store = MeshManager(
          root: () async => root.path,
          apply: () async {
            if (++calls == 2 && operation == 'reject') {
              throw StateError('fixture');
            }
          },
        );
        await store.update((_) => [build(MeshProtocol.tailscale)]);
        final old = store.nodes.single;
        if (operation == 'logout') {
          await store.retireAuthKey(old.id, old.credentialRef);
        } else {
          final update = store.update(
            (nodes) => [
              if (operation != 'delete')
                nodes.single.copyWith(
                  protocolConfig: {'auth-key': 'changed-synthetic'},
                ),
            ],
          );
          if (operation == 'reject') {
            await expectLater(update, throwsStateError);
          } else {
            await update;
          }
        }
        await File(await store.filePath).writeAsString('invalid');
        final restart = MeshManager(root: () async => root.path);
        await restart.init();
        expect(restart.nodes.length, store.nodes.length);
        if (operation != 'delete') {
          final value = (await restart.activation(old.id))['credential'];
          expect(
            value ==
                switch (operation) {
                  'logout' => null,
                  'reject' => marker,
                  _ => 'changed-synthetic',
                },
            isTrue,
          );
        }
      },
    );
  }
  test(
    'invalid network, implicit or ambiguous peer, missing secret and redirected identity are rejected',
    () async {
      final easy = build(MeshProtocol.easytier);
      for (final peers in [
        [peer, peer],
        ['udp://127.0.0.1:1'],
        ['tcp://example.invalid:123'],
        ['tcp://0.0.0.0:1'],
        ['tcp://127.0.0.1:65536'],
        [],
      ]) {
        expect(
          () => easy.copyWith(
            protocolConfig: {...easy.publicConfig, 'peers': peers},
          ),
          throwsFormatException,
        );
      }
      for (final id in [
        '0000000000000001',
        'ff12345678901234',
        '123',
        'ac123456789abcde0',
      ]) {
        expect(
          () => build(
            MeshProtocol.zerotier,
          ).copyWith(protocolConfig: {'network': id}),
          throwsFormatException,
        );
      }
      final store = MeshManager(root: () async => root.path);
      await expectLater(
        store.update((_) => [easy.copyWith(protocolConfig: easy.publicConfig)]),
        throwsA(isA<MeshCredentialException>()),
      );
      await store.update((_) => [easy]);
      final current = store.nodes.single;
      await expectLater(
        store.update(
          (_) => [
            current.newIdentity().copyWith(
              credentialRef: current.credentialRef,
            ),
          ],
        ),
        throwsA(isA<MeshCredentialException>()),
      );
      expect(store.nodes.single.id, easy.id);
    },
  );
  test('diagnostic text redacts mesh secrets', () {
    for (final key in [
      'credential',
      'auth-key',
      'identity-secret',
      'network-secret',
    ]) {
      expect(
        redactDiagnosticText(jsonEncode({key: marker})).contains(marker),
        isFalse,
      );
    }
  });
}
