import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/mesh_node.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/common/backup_transaction.dart';
import 'package:fluxora/common/atomic_file.dart';

/// Local records are independent of subscriptions and runtime YAML. A failed
/// save/apply keeps the previous in-memory and on-disk generation.
class MeshManager extends ChangeNotifier {
  MeshManager({
    Future<String> Function()? root,
    Future<void> Function()? apply,
    Future<bool> Function(String id)? removeIdentity,
  }) : _root = root ?? (() => appPath.homeDirPath),
       _apply = apply,
       _removeIdentity = removeIdentity;
  final Future<String> Function() _root;
  final Future<void> Function()? _apply;
  final Future<bool> Function(String id)? _removeIdentity;
  Set<String> _retired = {};
  bool get cleanupPending => _retired.isNotEmpty;
  Future<void>? _initialization;
  Future<void> _queue = Future.value();
  List<MeshNode> _nodes = const [];
  List<MeshNode> get nodes => _nodes;
  bool busy = false;
  int generation = 0;

  Future<String> get filePath async =>
      p.join(await _root(), 'mesh', 'nodes.json');
  Future<AtomicConfigStorage> _storage() async {
    final path = await filePath;
    await backupTargetPath(await _root(), 'mesh/nodes.json');
    // Refuse redirected stores, including existing backup/recovery files.
    var part = p.dirname(path);
    while (true) {
      if (await FileSystemEntity.type(part, followLinks: false) ==
          FileSystemEntityType.link) {
        throw const FileSystemException(
          'Mesh storage cannot use symbolic links',
        );
      }
      final parent = p.dirname(part);
      if (parent == part) break;
      part = parent;
    }
    final directory = Directory(p.dirname(path));
    if (await directory.exists()) {
      await for (final entry in directory.list(followLinks: false)) {
        if (p.basename(entry.path).startsWith('nodes.json') && entry is Link) {
          throw const FileSystemException(
            'Mesh storage cannot use symbolic links',
          );
        }
        if (p.basename(entry.path).startsWith('nodes.json')) {
          await backupTargetPath(
            await _root(),
            'mesh/${p.basename(entry.path)}',
          );
        }
      }
    }
    return AtomicConfigStorage(path);
  }

  Future<void> init() =>
      _initialization ??= _load().onError((Object error, StackTrace stack) {
        _initialization = null;
        Error.throwWithStackTrace(error, stack);
      });
  Future<void> _load() async {
    final storage = await _storage();
    final data = await storage.load();
    if (data == null) {
      if (await File(storage.filePath).exists()) {
        throw const FormatException('Mesh store is unreadable');
      }
      return;
    }
    if (data['version'] != 1) {
      throw const FormatException('Unsupported mesh store version');
    }
    final nodes = [
      for (final node in data['nodes'] as List)
        MeshNode.fromJson(Map<String, dynamic>.from(node as Map)),
    ];
    _validate(nodes);
    final retired = Set<String>.from(data['retired'] as List? ?? []);
    if (retired.any((id) => !MeshNode.validId.hasMatch(id))) {
      throw const FormatException('Invalid retired mesh identity');
    }
    _retired = retired.difference(nodes.map((n) => n.id).toSet());
    _nodes = List.unmodifiable(nodes);
    notifyListeners();
  }

  static void _validate(List<MeshNode> nodes) {
    if (nodes.map((n) => n.id).toSet().length != nodes.length ||
        nodes.where((n) => n.enabled).length > 1) {
      throw const FormatException('Only one active local Tailnet is supported');
    }
  }

  Future<void> update(
    List<MeshNode> Function(List<MeshNode>) change, {
    bool apply = true,
  }) {
    final result = _queue.then((_) async {
      await init();
      busy = true;
      notifyListeners();
      final previous = _nodes;
      final previousRetired = _retired;
      try {
        final next = List<MeshNode>.unmodifiable(change(previous));
        _validate(next);
        final storage = await _storage();
        await Directory(p.dirname(storage.filePath)).create(recursive: true);
        restrictOwnerAccess(p.dirname(storage.filePath), directory: true);
        final ids = next.map((n) => n.id).toSet();
        final retired = {
          ..._retired,
          ...previous.map((n) => n.id),
        }.difference(ids);
        await storage.save(_encode(next, retired));
        _nodes = next;
        _retired = retired;
        generation++;
        try {
          if (apply) await _apply?.call();
        } catch (error, stack) {
          _nodes = previous;
          _retired = previousRetired;
          generation++;
          await storage.save(_encode(previous, previousRetired));
          if (apply) await _apply?.call();
          Error.throwWithStackTrace(error, stack);
        }
        if (apply) await _cleanupRetired();
      } finally {
        busy = false;
        notifyListeners();
      }
    });
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Map<String, dynamic> _encode(List<MeshNode> nodes, Set<String> retired) => {
    'version': 1,
    'nodes': nodes.map((n) => n.toJson()).toList(),
    if (retired.isNotEmpty) 'retired': retired.toList(),
  };

  /// Explicit deletions survive a crash and are retried after a successful
  /// Core apply. A stopped/unavailable Core is never started for cleanup.
  Future<void> cleanupRetired() {
    if (_retired.isEmpty || _removeIdentity == null) return Future.value();
    final result = _queue.then((_) => _cleanupRetired());
    _queue = result;
    return result;
  }

  Future<void> _cleanupRetired() async {
    if (_retired.isEmpty || _removeIdentity == null) return;
    final remaining = {..._retired};
    try {
      for (final id in _retired) {
        if (!_nodes.any((n) => n.id == id) && await _removeIdentity(id)) {
          remaining.remove(id);
        }
      }
      if (remaining.length != _retired.length) {
        await (await _storage()).save(_encode(_nodes, remaining));
        _retired = remaining;
        notifyListeners();
      }
    } catch (_) {
      // Preserve the durable request; lease contention and an unavailable Core
      // are retriable, and must not resurrect a deleted node.
    }
  }

  List<Map<String, dynamic>> backup() =>
      nodes.map((n) => n.toJson(backup: true)).toList();

  static List<MeshNode> importBackup(
    Object data,
    String? Function(String) mapProfile,
  ) {
    if (data is! List) throw const FormatException('Invalid mesh backup');
    return [for (final value in data) _restoreNode(value, mapProfile)];
  }

  static MeshNode _restoreNode(
    Object? value,
    String? Function(String) mapProfile,
  ) {
    final source = MeshNode.fromJson(
      Map<String, dynamic>.from(value as Map),
    ).newIdentity();
    return source.copyWith(
      bindings: [
        for (final b in source.bindings)
          if (mapProfile(b.profileId) case final String id)
            MeshBinding(
              profileId: id,
              groups: b.groups,
              front: b.front,
              provider: b.provider,
            ),
      ],
    );
  }
}

final meshManager = MeshManager(
  removeIdentity: (id) async {
    if (!clashCore.hasLiveProcess) return false;
    return (await clashCore.meshControl('forget', id: id)).error.isEmpty;
  },
  apply: () async {
    if (clashCore.hasLiveProcess) {
      await globalState.appController.setupClashConfig(strict: true);
    }
  },
);
