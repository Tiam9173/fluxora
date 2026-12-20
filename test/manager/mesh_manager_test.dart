import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('mesh-store-');
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });
  test(
    'cleanup preview never promotes a recovery file or initializes Mesh',
    () async {
      final store = MeshManager(root: () async => root.path);
      addTearDown(store.dispose);
      expect(await store.frontReferences('profile'), isEmpty);
      final primary = File(await store.filePath);
      expect(await primary.parent.exists(), isFalse);
      await primary.parent.create(recursive: true);
      const data = '{"version":1,"nodes":[]}';
      final backup = await File('${primary.path}.bak').writeAsString(data);
      await expectLater(
        store.frontReferences('profile'),
        throwsFormatException,
      );
      expect(await primary.exists(), isFalse);
      expect(await backup.readAsString(), data);
      await primary.writeAsString('invalid');
      await expectLater(
        store.frontReferences('profile'),
        throwsFormatException,
      );
      expect(await primary.readAsString(), 'invalid');
      expect(store.nodes, isEmpty);
    },
  );

  test(
    'system ancestor aliases allow empty load, save and identity reload',
    () async {
      final physical = await Directory(
        p.join(root.path, 'user', '0'),
      ).create(recursive: true);
      final alias = await Link(p.join(root.path, 'data')).create(physical.path);
      final home = await Directory(
        p.join(alias.path, 'app', 'files'),
      ).create(recursive: true);
      final store = MeshManager(root: () async => home.path);
      addTearDown(store.dispose);
      await store.init();
      expect(store.nodes, isEmpty);
      expect(await Directory(p.join(home.path, 'mesh')).exists(), false);
      final node = MeshNode.create('Home');
      await store.update((_) => [node], apply: false);
      final restored = MeshManager(root: home.resolveSymbolicLinks);
      addTearDown(restored.dispose);
      await restored.init();
      expect(restored.nodes.single.id, node.id);
      expect(
        await Directory(p.join(home.path, 'mesh', 'identities')).exists(),
        false,
      );
    },
  );
  for (final target in [
    'mesh',
    'mesh/nodes.json',
    'mesh/nodes.json.bak',
    'mesh/nodes.json.1.tmp',
  ]) {
    test(
      'system alias still rejects redirected $target and allows recovery',
      () async {
        final physical = await Directory(
          p.join(root.path, 'user', '0'),
        ).create(recursive: true);
        final alias = await Link(
          p.join(root.path, 'data'),
        ).create(physical.path);
        final home = await Directory(
          p.join(alias.path, 'app', 'files'),
        ).create(recursive: true);
        final outside = await Directory(p.join(root.path, 'outside')).create();
        final sentinel = await File(
          p.join(outside.path, 'sentinel'),
        ).writeAsString('untouched');
        final link = Link(p.join(home.path, target));
        await Directory(p.dirname(link.path)).create(recursive: true);
        await link.create(target == 'mesh' ? outside.path : sentinel.path);
        final store = MeshManager(root: () async => home.path);
        addTearDown(store.dispose);
        await expectLater(
          store.init(),
          throwsA(isA<BackupValidationException>()),
        );
        expect(await sentinel.readAsString(), 'untouched');
        await link.delete();
        await store.init();
        expect(store.nodes, isEmpty);
        await store.update((_) => [MeshNode.create('Safe')], apply: false);
        expect(store.nodes.single.displayName, 'Safe');
        expect(await sentinel.readAsString(), 'untouched');
      },
    );
  }
  test(
    'successful initialization is shared across repeated config preparation',
    () async {
      var reads = 0;
      final store = MeshManager(
        root: () async {
          reads++;
          return root.path;
        },
      );
      addTearDown(store.dispose);
      await Future.wait(List.generate(50, (_) => store.init()));
      await store.init();
      expect(reads, 1);
      expect(await Directory(p.join(root.path, 'mesh')).exists(), false);
    },
  );
  test('validated nodes own immutable copies of routes and bindings', () {
    final routes = ['10.20.0.0/16'];
    final groups = ['Home'];
    final node = MeshNode.create('Home').copyWith(
      protocolConfig: {'accept-routes': true, 'mesh-subnets': routes},
      bindings: [MeshBinding(profileId: 'p', groups: groups)],
    );
    routes.add('0.0.0.0/0');
    groups.clear();
    expect(node.protocolConfig['mesh-subnets'], ['10.20.0.0/16']);
    expect(node.bindings.single.groups, ['Home']);
    expect(
      () => (node.protocolConfig['mesh-subnets'] as List).clear(),
      throwsUnsupportedError,
    );
    expect(() => node.bindings.single.groups.clear(), throwsUnsupportedError);
    for (final auth in ['file:/private/key', 'key\nother', 'key\r']) {
      expect(
        () => node.copyWith(protocolConfig: {'auth-key': auth}),
        throwsFormatException,
      );
    }
  });
  test(
    'reset and delete retain cleanup intent while Core is unavailable',
    () async {
      var available = false;
      final removed = <String>[];
      Future<bool> remove(String id) async {
        if (!available) return false;
        removed.add(id);
        return true;
      }

      final store = MeshManager(
        root: () async => root.path,
        removeIdentity: remove,
      );
      final original = MeshNode.create('Home');
      await store.update((_) => [original]);
      final replacement = original.newIdentity();
      await store.update((_) => [replacement]);
      expect(store.cleanupPending, true);
      expect(removed, isEmpty);
      final restored = MeshManager(
        root: () async => root.path,
        removeIdentity: remove,
      );
      await restored.init();
      available = true;
      await restored.cleanupRetired();
      expect(removed, [original.id]);
      expect(restored.nodes.single.id, replacement.id);
      expect(restored.cleanupPending, false);
      await restored.update((_) => []);
      expect(removed, [original.id, replacement.id]);
    },
  );
  test(
    'rename and reload preserve identity, copy and reset create a new identity',
    () async {
      final store = MeshManager(root: () async => root.path);
      final node = MeshNode.create(
        'Home',
      ).copyWith(protocolConfig: {'auth-key': 'test-secret'});
      await store.update((_) => [node]);
      await store.update(
        (nodes) => [nodes.single.copyWith(displayName: 'Work')],
      );
      final restored = MeshManager(root: () async => root.path);
      await restored.init();
      expect(restored.nodes.single.id, node.id);
      expect(restored.nodes.single.outboundName, node.outboundName);
      final copy = node.newIdentity();
      expect(copy.id, isNot(node.id));
      expect(copy.enabled, false);
      expect(copy.protocolConfig.containsKey('auth-key'), false);
      expect(store.backup().toString(), isNot(contains('test-secret')));
      expect(await Directory('${root.path}/mesh/identities').exists(), false);
    },
  );
  test('apply failure restores memory and durable generation', () async {
    var calls = 0;
    final store = MeshManager(
      root: () async => root.path,
      apply: () async {
        if (++calls == 2) throw StateError('fixture');
      },
    );
    final node = MeshNode.create('Home');
    await store.update((_) => [node]);
    await expectLater(
      store.update((_) => [node.copyWith(displayName: 'Rejected')]),
      throwsStateError,
    );
    expect(store.nodes.single.displayName, 'Home');
    final restored = MeshManager(root: () async => root.path);
    await restored.init();
    expect(restored.nodes.single.displayName, 'Home');
    expect(calls, 3);
  });
  test(
    'write failure does not publish candidate and queued writes retain both records',
    () async {
      final store = MeshManager(root: () async => root.path);
      final one = MeshNode.create('One'), two = MeshNode.create('Two');
      await Future.wait([
        store.update((nodes) => [...nodes, one]),
        store.update((nodes) => [...nodes, two]),
      ]);
      expect(store.nodes.length, 2);
      final broken = File('${root.path}/blocked');
      await broken.writeAsString('fixture');
      final invalid = MeshManager(root: () async => broken.path);
      await expectLater(
        invalid.update((_) => [one]),
        throwsA(isA<BackupValidationException>()),
      );
      expect(invalid.nodes, isEmpty);
    },
  );
  test(
    'reject duplicate IDs, concurrent Tailnets, traversal and arbitrary protocol fields',
    () async {
      final store = MeshManager(root: () async => root.path);
      final a = MeshNode.create('A').copyWith(enabled: true);
      final b = MeshNode.create('B').copyWith(enabled: true);
      await expectLater(store.update((_) => [a, a]), throwsFormatException);
      await expectLater(store.update((_) => [a, b]), throwsFormatException);
      expect(
        () => MeshNode(id: '../outside', displayName: 'Bad'),
        throwsFormatException,
      );
      expect(
        () => a.copyWith(protocolConfig: {'state-dir': '../outside'}),
        throwsFormatException,
      );
      expect(
        () => a.copyWith(protocolConfig: {'exit-node': 'auto:any'}),
        throwsFormatException,
      );
      expect(
        () => a.copyWith(
          protocolConfig: {'control-url': 'http://unsafe.invalid'},
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'backup restore creates fresh disabled identities and remaps exact subscriptions',
    () async {
      final original = MeshNode.create('Original').copyWith(
        enabled: true,
        protocolConfig: {'auth-key': 'sensitive'},
        bindings: [
          const MeshBinding(profileId: 'old', groups: ['Home']),
        ],
      );
      final restored = MeshManager.importBackup([
        original.toJson(),
      ], (id) => id == 'old' ? 'new' : null).single;
      expect(restored.id, isNot(original.id));
      expect(restored.enabled, false);
      expect(restored.protocolConfig.containsKey('auth-key'), false);
      expect(restored.bindings.single.profileId, 'new');
      expect(restored.bindings.single.groups, ['Home']);
    },
  );
}
