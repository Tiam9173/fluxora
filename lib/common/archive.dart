import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart';

import 'backup_archive.dart';
import 'backup_transaction.dart';

extension ArchiveExt on Archive {
  Future<void> addDirectoryToArchive(String dirPath, String parentPath) async {
    final dir = Directory(dirPath);
    final entities = await dir.list(recursive: false).toList();
    for (final entity in entities) {
      final relativePath = relative(entity.path, from: parentPath).replaceAll('\\', '/');
      if (entity is File) {
        final data = await entity.readAsBytes();
        final archiveFile = ArchiveFile(relativePath, data.length, data);
        addFile(archiveFile);
      } else if (entity is Directory) {
        await addDirectoryToArchive(entity.path, parentPath);
      }
    }
  }

  void add<T>(String name, T raw) {
    final data = json.encode(raw);
    final bytes = utf8.encode(data);
    addFile(ArchiveFile(name, bytes.length, bytes));
  }
}

Future<void> restoreBackupFiles(
  Iterable<ArchiveFile> profiles,
  String homeDirPath,
) async {
  final entries = profiles.toList();
  final targets = <String, String>{};
  for (final profile in entries) {
    if (profile.isSymbolicLink) {
      throw const BackupValidationException('Symbolic links cannot be restored.');
    }
    if (!profile.isFile) continue;
    final name = safeBackupPath(profile.name);
    if (targets.containsKey(name.toLowerCase())) {
      throw const BackupValidationException('Duplicate restore destination.');
    }
    targets[name.toLowerCase()] = await backupTargetPath(homeDirPath, name);
  }
  for (final profile in entries.where((entry) => entry.isFile)) {
    final name = safeBackupPath(profile.name).toLowerCase();
    await writeBackupBytes(File(targets[name]!), profile.content);
  }
}

