import 'dart:io';
import 'dart:convert';

import 'package:path/path.dart' as p;

import 'backup_archive.dart';
import 'atomic_file.dart';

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
  await writeBytesAtomically(file, bytes);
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
