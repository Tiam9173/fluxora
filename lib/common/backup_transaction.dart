import 'dart:io';
import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart';

import 'backup_archive.dart';
import 'atomic_file.dart';
import 'profile_recovery.dart';
import '../models/node_cleanup.dart';

String manualSourceFile(String id) {
  if (id.isEmpty || id.contains(RegExp(r'[/\\]'))) {
    throw const BackupValidationException('Invalid manual source identity.');
  }
  return 'manual_proxies_$id.json';
}

Future<List> _readManual(File file) async {
  if (!await file.exists()) return const [];
  if (await file.length() <= backupMaxEntryBytes) {
    try {
      final rows = jsonDecode(await file.readAsString());
      if (rows is List) return rows;
    } on FormatException {
      // Never include parser excerpts in a backup error.
    }
  }
  throw const BackupValidationException('Invalid local manual node data.');
}

/// Record only offsets into the archived YAML. Orphaned and ambiguous
/// sources stay local and are reported in the preview.
Future<({List<int> slots, int omitted})> backupManualSources(
  String root,
  String id,
  List<int>? yaml,
) async {
  final file = File(await backupTargetPath(root, manualSourceFile(id)));
  final stored = await _readManual(file);
  if (stored.isEmpty) return (slots: const <int>[], omitted: 0);
  final warnings = yamlWarningCallback;
  try {
    yamlWarningCallback = (_, [span]) {};
    if (yaml == null) return (slots: const <int>[], omitted: stored.length);
    if (loadYaml(utf8.decode(yaml)) case {'proxies': List proxies}) {
      final slots = manualSourceSlots(stored, proxies);
      return (slots: slots, omitted: stored.length - slots.length);
    }
  } on FormatException {
    // An opaque profile cannot be used to vouch for manual records.
  } finally {
    yamlWarningCallback = warnings;
  }
  return (slots: const <int>[], omitted: stored.length);
}

/// Never overwrite a different local source during a compatible merge.
Future<({Map<String, List<int>> writes, int conflicts, String fingerprint})>
planManualRestore(
  String root,
  Map<String, List<Map<String, dynamic>>> sources,
  ProfileRecoveryPlan plan,
) async {
  final writes = <String, List<int>>{};
  // Omitted manual nodes are intentionally absent from the exported archive.
  // Bind confirmation to their actual content without adding it to the ZIP.
  final originals = <String, String>{};
  var conflicts = 0;
  for (final entry in sources.entries) {
    final name = manualSourceFile(plan.targetId(entry.key)!);
    final file = File(await backupTargetPath(root, name));
    final local = await _readManual(file);
    originals[name] = sha256.convert(utf8.encode(jsonEncode(local))).toString();
    if (nodeConfigEquality.equals(local, entry.value)) continue;
    if (local.isNotEmpty) conflicts++;
    writes[name] = utf8.encode(jsonEncode(entry.value));
  }
  return (
    writes: writes,
    conflicts: conflicts,
    fingerprint: jsonEncode(originals),
  );
}

/// Checks existing ancestors as well as the lexical path. A safe ZIP name must
/// never traverse a pre-existing junction or symlink in the destination.
Future<String> backupTargetPath(String root, String name) async {
  final safeName = safeBackupPath(name);
  final base = p.normalize(p.absolute(root));
  final baseType = await FileSystemEntity.type(base, followLinks: false);
  final resolvedBase = baseType == FileSystemEntityType.directory
      ? p.normalize(await Directory(base).resolveSymbolicLinks())
      : base;
  final target = p.normalize(p.join(base, safeName));
  if (!p.isWithin(base, target)) {
    throw const BackupValidationException(
      'Restore path leaves the data directory.',
    );
  }
  var current = base;
  for (final part in ['', ...safeName.split('/')]) {
    if (part.isNotEmpty) current = p.join(current, part);
    final type = await FileSystemEntity.type(current, followLinks: false);
    if (type == FileSystemEntityType.link) {
      throw const BackupValidationException(
        'Restore destination contains a symbolic link.',
      );
    }
    if (type != FileSystemEntityType.notFound) {
      final resolved = type == FileSystemEntityType.directory
          ? await Directory(current).resolveSymbolicLinks()
          : await File(current).resolveSymbolicLinks();
      final expected = p.normalize(
        p.join(resolvedBase, p.relative(current, from: base)),
      );
      if (!p.equals(p.normalize(resolved), expected)) {
        throw const BackupValidationException(
          'Restore destination contains a redirected path.',
        );
      }
    }
    if (current != target &&
        type != FileSystemEntityType.directory &&
        type != FileSystemEntityType.notFound) {
      throw const BackupValidationException(
        'Restore destination is not a directory.',
      );
    }
  }
  return target;
}

Future<void> writeBackupBytes(File file, List<int> bytes) async {
  await writeBytesAtomically(file, bytes, ownerOnly: true);
}

/// A scoped rollback snapshot. Only the supplied application-owned roots are
/// touched; preferences and in-memory managers are restored by [rollbackState].
/// Keep the snapshot if rollback fails so recovery material is not destroyed.
class BackupTransaction {
  BackupTransaction(this.root, this.paths);
  final String root;
  final List<String> paths;

  Future<T> run<T>(
    Future<T> Function() action, {
    required Future<void> Function() rollbackState,
    Map<String, Object?> recoveryState = const {},
  }) async {
    final originals = <String, List<int>>{};
    final existingDirectories = <String>{};
    var total = 0;
    for (final name in paths) {
      final target = await backupTargetPath(root, name);
      final type = await FileSystemEntity.type(target, followLinks: false);
      final entities = type == FileSystemEntityType.directory
          ? await Directory(
              target,
            ).list(recursive: true, followLinks: false).toList()
          : type == FileSystemEntityType.file
          ? <FileSystemEntity>[File(target)]
          : <FileSystemEntity>[];
      if (type == FileSystemEntityType.directory) existingDirectories.add(name);
      for (final entity in entities) {
        final relative = p
            .relative(entity.path, from: root)
            .replaceAll('\\', '/');
        await backupTargetPath(root, relative);
        if (entity is Directory) existingDirectories.add(relative);
        if (entity is File) {
          total += await entity.length();
          if (total > backupMaxExpandedBytes) {
            throw const BackupValidationException(
              'Local restore snapshot exceeds 256 MiB.',
            );
          }
          originals[relative] = await entity.readAsBytes();
        }
      }
    }
    // The flushed snapshot survives a failed rollback. Its scope excludes
    // runtime sockets, helper credentials and unrelated application files.
    final snapshot = await Directory(root).createTemp('.restore-rollback-');
    restrictOwnerAccess(snapshot.path, directory: true);
    await File(
      p.join(snapshot.path, 'recovery-state.json'),
    ).writeAsString(jsonEncode(recoveryState), flush: true);
    for (final entry in originals.entries) {
      final file = File(p.join(snapshot.path, entry.key));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(entry.value, flush: true);
    }
    var keepSnapshot = false;
    try {
      return await action();
    } catch (_) {
      var rollbackFailed = false;
      try {
        await rollbackState();
      } catch (_) {
        rollbackFailed = true;
      }
      try {
        for (final name in paths) {
          final target = await backupTargetPath(root, name);
          final type = await FileSystemEntity.type(target, followLinks: false);
          if (type == FileSystemEntityType.directory) {
            final entities = await Directory(
              target,
            ).list(recursive: true, followLinks: false).toList();
            for (final entity in entities.whereType<File>()) {
              final relative = p
                  .relative(entity.path, from: root)
                  .replaceAll('\\', '/');
              await backupTargetPath(root, relative);
              if (!originals.containsKey(relative)) await entity.delete();
            }
            final directories = entities.whereType<Directory>().toList()
              ..sort((a, b) => b.path.length.compareTo(a.path.length));
            for (final directory in directories) {
              final relative = p
                  .relative(directory.path, from: root)
                  .replaceAll('\\', '/');
              if (!existingDirectories.contains(relative) &&
                  await directory.list().isEmpty) {
                await directory.delete();
              }
            }
            if (!existingDirectories.contains(name) &&
                await Directory(target).list().isEmpty) {
              await Directory(target).delete();
            }
          } else if (type == FileSystemEntityType.file &&
              !originals.containsKey(name)) {
            await File(target).delete();
          }
        }
        for (final entry in originals.entries) {
          await writeBackupBytes(
            File(await backupTargetPath(root, entry.key)),
            entry.value,
          );
        }
      } catch (_) {
        rollbackFailed = true;
      }
      if (rollbackFailed) {
        keepSnapshot = true;
        throw const BackupValidationException(
          'Restore failed and rollback could not finish. The recovery snapshot was retained in the data directory.',
        );
      }
      throw const BackupValidationException(
        'Restore failed. Previous files and settings were restored.',
      );
    } finally {
      if (!keepSnapshot) {
        try {
          await snapshot.delete(recursive: true);
        } on FileSystemException {
          // Retaining a local recovery snapshot must not turn an already
          // committed restore into an error before its state is published.
        }
      }
    }
  }
}
