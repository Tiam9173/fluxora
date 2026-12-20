import 'dart:async';
import 'dart:convert';
import 'package:fluxora/services/mesh_credentials.dart';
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
    this.credentials = const MeshCredentials(),
    Future<void> Function()? apply,
    Future<bool> Function(String id)? removeIdentity,
  }) : _root = root ?? (() => appPath.homeDirPath),
       _apply = apply,
       _removeIdentity = removeIdentity;
  final Future<String> Function() _root;
  final Future<void> Function()? _apply;
  final Future<bool> Function(String id)? _removeIdentity;
  final MeshCredentials credentials;
  Set<String> _retiredKeys = {};
  Set<String> _retired = {};

  /// Recheck the generation after the platform channel returns, before
  /// dispatch to the live Core. Status and stop never call the vault.
  Future<Map<String, String>> activation(String id) async {
    final node = _nodes.where((n) => n.id == id && n.enabled).firstOrNull;
    if (node == null || busy) throw const MeshCredentialException();
    final version = generation;
    final value = node.hasCredential ? await credentials.read(node) : null;
    if (busy ||
        generation != version ||
        (value == null && node.type != MeshProtocol.tailscale)) {
      throw const MeshCredentialException();
    }
    return {
      'protocol': node.type.name,
      'credential': ?value,
      if (node.hasCredential) 'credentialRef': node.credentialRef,
    };
  }

  Future<void> retireAuthKey(String id, String ref) async {
    if (ref.isEmpty) return;
    await update(
      (nodes) => [
        for (final n in nodes)
          if (n.type == MeshProtocol.tailscale &&
              n.id == id &&
              n.credentialRef == ref)
            n.copyWith(protocolConfig: {...n.publicConfig, 'auth-key': ''})
          else
            n,
      ],
    );
  }

  Future<void> _discardKeys(Set<String> keys) async {
    for (final key in keys.toList()) {
      try {
        await credentials.delete(key);
        keys.remove(key);
      } catch (_) {
        _retiredKeys.add(key);
      }
    }
  }

  bool get cleanupPending => _retired.isNotEmpty || _retiredKeys.isNotEmpty;
  Future<void>? _initialization;
  Future<void> _queue = Future.value();
  List<MeshNode> _nodes = const [];
  List<MeshNode> get nodes => _nodes;
  bool busy = false;
  int generation = 0;

  Future<String> get filePath async =>
      p.join(await _root(), 'mesh', 'nodes.json');
  Future<AtomicConfigStorage> _storage() async {
    final root = await _root();
    // The platform may reach the app directory through a system alias (for
    // example Android /data/data or macOS /var). Validate from the app boundary,
    // including recovery files, without rejecting its system-owned ancestors.
    final path = await backupTargetPath(root, 'mesh/nodes.json');
    final directory = Directory(p.dirname(path));
    if (await directory.exists()) {
      await for (final entry in directory.list(followLinks: false)) {
        if (p.basename(entry.path).startsWith('nodes.json')) {
          await backupTargetPath(root, 'mesh/${p.basename(entry.path)}');
        }
      }
    }
    return AtomicConfigStorage(path);
  }

  // A deletion preview must not run credential migrations or promote a backup.
  // If only recovery files exist, defer cleanup until normal Mesh initialization.
  Future<Set<String>> frontReferences(String profileId) async {
    var records = _nodes;
    if (records.isEmpty) {
      final file = File((await _storage()).filePath);
      if (!await file.exists()) {
        if (await file.parent.exists() &&
            await file.parent
                .list(followLinks: false)
                .any(
                  (entry) => p.basename(entry.path).startsWith('nodes.json.'),
                )) {
          throw const FormatException('Mesh store requires recovery');
        }
        return {};
      }
      records = _decodeNodes(jsonDecode(await file.readAsString()) as Map);
    }
    return {
      for (final node in records)
        for (final binding in node.bindings)
          if (binding.profileId == profileId) binding.front,
    };
  }

  static List<MeshNode> _decodeNodes(Map data) {
    if (data['version'] != 1) {
      throw const FormatException('Unsupported mesh store version');
    }
    final nodes = [
      for (final node in data['nodes'] as List)
        MeshNode.fromJson(Map<String, dynamic>.from(node as Map)),
    ];
    _validate(nodes);
    return nodes;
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
    final nodes = _decodeNodes(data);
    final retired = Set<String>.from(data['retired'] as List? ?? []);
    if (retired.any((id) => !MeshNode.validId.hasMatch(id))) {
      throw const FormatException('Invalid retired mesh identity');
    }
    _retired = retired.difference(nodes.map((n) => n.id).toSet());
    _retiredKeys = Set<String>.from(data['retiredKeys'] as List? ?? []);
    if (_retiredKeys.any(
      (key) =>
          !MeshCredentials.validKey(key) ||
          nodes.any((n) => MeshCredentials.key(n) == key),
    )) {
      throw const FormatException('Invalid retired credential');
    }
    final staged = <String>{};
    late List<MeshNode> protected;
    try {
      protected = [
        for (final node in nodes) await credentials.protect(node, staged),
      ];
      if (nodes.any((n) => n.protocolConfig.containsKey(n.credentialField)) ||
          staged.isNotEmpty) {
        // Never copy a legacy plaintext primary into a new .bak.
        await writeTextAtomically(
          File(storage.filePath),
          jsonEncode(_encode(protected, _retired)),
          ownerOnly: true,
        );
      }
    } catch (_) {
      await _discardKeys(staged);
      rethrow;
    }
    // Upgrade recovery copies left by older releases or interrupted migrations.
    final directory = Directory(p.dirname(storage.filePath));
    await for (final entry in directory.list(followLinks: false)) {
      final name = p.basename(entry.path);
      if (entry is! File ||
          !(name == 'nodes.json.bak' ||
              (name.startsWith('nodes.json.') && name.endsWith('.tmp')))) {
        continue;
      }
      final text = utf8.decode(await entry.readAsBytes(), allowMalformed: true);
      if (text.contains('"auth-key"') ||
          text.contains('"network-secret"') ||
          text.contains('\uFFFD')) {
        await writeTextAtomically(
          entry,
          jsonEncode(_encode(protected, _retired)),
          ownerOnly: true,
        );
      }
    }
    _nodes = List.unmodifiable(protected);
    notifyListeners();
  }

  static void _validate(List<MeshNode> nodes) {
    if (nodes.map((n) => n.id).toSet().length != nodes.length ||
        nodes.where((n) => n.enabled).length > 1) {
      throw const FormatException(
        'Only one active local mesh network is supported',
      );
    }
  }

  Future<void> update(
    List<MeshNode> Function(List<MeshNode>) change, {
    bool apply = true,
  }) {
    if (apply && identical(this, meshManager) && globalState.hasAppController) {
      return globalState.appController.withMeshTransaction(
        () => _enqueueUpdate(change, apply: true),
      );
    }
    return _enqueueUpdate(change, apply: apply);
  }

  Future<void> _enqueueUpdate(
    List<MeshNode> Function(List<MeshNode>) change, {
    required bool apply,
  }) {
    final result = _queue.then((_) async {
      await init();
      busy = true;
      notifyListeners();
      final previous = _nodes;
      final previousRetired = _retired;
      final previousKeys = {..._retiredKeys};
      final staged = <String>{};
      bool published = false;
      try {
        final candidates = change(previous);
        _validate(candidates);
        final originals = {for (final node in previous) node.id: node};
        final prepared = <MeshNode>[];
        for (final node in candidates) {
          final old = originals[node.id];
          if ((old != null && old.type != node.type) ||
              node.credentialRef != (old?.credentialRef ?? '')) {
            throw const MeshCredentialException();
          }
          prepared.add(await credentials.protect(node, staged));
        }
        final next = List<MeshNode>.unmodifiable(prepared);
        final kept = next
            .where((n) => n.hasCredential)
            .map(MeshCredentials.key)
            .toSet();
        _retiredKeys = {
          ...previousKeys,
          ...previous.where((n) => n.hasCredential).map(MeshCredentials.key),
        }.difference(kept);
        final storage = await _storage();
        await Directory(p.dirname(storage.filePath)).create(recursive: true);
        restrictOwnerAccess(p.dirname(storage.filePath), directory: true);
        final ids = next.map((n) => n.id).toSet();
        final retired = {
          ..._retired,
          ...previous.map((n) => n.id),
        }.difference(ids);
        final snapshot = _encode(next, retired);
        await storage.save(snapshot);
        published = true;
        _nodes = next;
        _retired = retired;
        generation++;
        try {
          if (apply) await _apply?.call();
          // Never let recovery resurrect an identity or credential that is
          // about to be retired. Keep the previous keys until both writes succeed.
          await writeTextAtomically(
            File('${storage.filePath}.bak'),
            jsonEncode(snapshot),
            ownerOnly: true,
          );
        } catch (error, stack) {
          _nodes = previous;
          _retired = previousRetired;
          _retiredKeys = previousKeys;
          generation++;
          // AtomicConfigStorage.save would copy the rejected candidate to
          // .bak. The last committed backup is already the correct version.
          await writeTextAtomically(
            File(storage.filePath),
            jsonEncode(_encode(previous, previousRetired)),
            ownerOnly: true,
          );
          published = false;
          if (apply) await _apply?.call();
          Error.throwWithStackTrace(error, stack);
        }
        await _cleanupRetired(removeIdentities: apply);
      } catch (_) {
        if (!published) {
          _retiredKeys = previousKeys;
          await _discardKeys(staged);
        }
        rethrow;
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
    if (_retiredKeys.isNotEmpty) 'retiredKeys': _retiredKeys.toList(),
  };

  /// Explicit deletions survive a crash and are retried after a successful
  /// Core apply. A stopped/unavailable Core is never started for cleanup.
  Future<void> cleanupRetired() {
    if (!cleanupPending) return Future.value();
    final result = _queue.then((_) => _cleanupRetired());
    _queue = result;
    return result;
  }

  Future<void> _cleanupRetired({bool removeIdentities = true}) async {
    if (!cleanupPending) return;
    final previousKeys = {..._retiredKeys};
    await _discardKeys(_retiredKeys);
    final remaining = {..._retired};
    try {
      if (removeIdentities && _removeIdentity != null) {
        for (final id in _retired) {
          if (!_nodes.any((n) => n.id == id) && await _removeIdentity(id)) {
            remaining.remove(id);
          }
        }
      }
      if (remaining.length != _retired.length ||
          previousKeys.length != _retiredKeys.length) {
        final storage = await _storage();
        final snapshot = _encode(_nodes, remaining);
        await storage.save(snapshot);
        await writeTextAtomically(
          File('${storage.filePath}.bak'),
          jsonEncode(snapshot),
          ownerOnly: true,
        );
        _retired = remaining;
        notifyListeners();
      }
    } catch (_) {
      _retiredKeys = previousKeys;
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
