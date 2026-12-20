import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/backup_transaction.dart';
import 'package:fluxora/common/constant.dart';
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/core.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

enum ProviderUpdateError { unsupported, rejected, unverified, interrupted }

/// The Core side-load action writes the cache itself. Its empty reply is also
/// possible on rejection or timeout, so never prewrite the destination in Dart.
class ProviderUpdates {
  ProviderUpdates(this.core, {this.home});

  final ClashCore core;
  final String? home;
  final _locks = <String, Lock>{};

  Future<ExternalProvider> run(
    ExternalProvider source, {
    required bool Function() isCurrent,
    List<int>? upload,
    String? filename,
  }) async {
    final path = source.path;
    final key = path == null || path.isEmpty ? source.name : p.normalize(path);
    final lock = _locks.putIfAbsent(key, Lock.new);
    try {
      return await lock.synchronized(() async {
        if (!isCurrent()) throw ProviderUpdateError.unverified;
        if (upload != null) {
          return _import(source, upload, filename, isCurrent);
        }

        final before = await _read(source);
        if (!isCurrent()) throw ProviderUpdateError.unverified;
        final error = await core.updateExternalProvider(
          providerName: source.name,
        );
        if (error.isNotEmpty) throw ProviderUpdateError.rejected;
        final current = await _read(source);
        if (!isCurrent() ||
            current.updateAt == before.updateAt &&
                current.count == before.count) {
          throw ProviderUpdateError.unverified;
        }
        return current;
      });
    } on ProviderUpdateError {
      rethrow;
    } catch (_) {
      // IPC and filesystem errors may include URLs, paths or content excerpts.
      throw ProviderUpdateError.unverified;
    } finally {
      if (!lock.locked) _locks.remove(key);
    }
  }

  Future<ExternalProvider> _read(ExternalProvider source) async {
    final value = await core.getExternalProvider(source.name);
    if (value == null ||
        value.name != source.name ||
        value.path != source.path ||
        value.type != source.type ||
        value.vehicleType != source.vehicleType) {
      throw ProviderUpdateError.unverified;
    }
    return value;
  }

  String _text(List<int> bytes) {
    try {
      final text = utf8.decode(bytes);
      final trimmed = text.trimLeft();
      if (!text.contains('\x00') &&
          trimmed.isNotEmpty &&
          !trimmed.startsWith('MRS\x01') &&
          !trimmed.startsWith('<')) {
        // Dart strips the BOM, but the disk receipt must match byte-for-byte.
        return bytes.first == 0xef &&
                bytes.length >= 3 &&
                bytes[1] == 0xbb &&
                bytes[2] == 0xbf
            ? '\ufeff$text'
            : text;
      }
    } on FormatException {
      throw ProviderUpdateError.unsupported;
    }
    throw ProviderUpdateError.unsupported;
  }

  Future<ExternalProvider> _import(
    ExternalProvider source,
    List<int> bytes,
    String? filename,
    bool Function() isCurrent,
  ) async {
    final path = source.path;
    // Core X can read Rule providers but its side-load contract only accepts
    // proxy providers. Remote rule refresh above still uses the update API.
    if (source.type != 'Proxy' ||
        path == null ||
        !p.isAbsolute(path) ||
        path.toLowerCase().endsWith('.mrs') ||
        (filename?.toLowerCase().endsWith('.mrs') ?? false) ||
        !const {'HTTP', 'File'}.contains(source.vehicleType)) {
      throw ProviderUpdateError.unsupported;
    }
    final data = _text(bytes);
    final root = home ?? await appPath.homeDirPath;
    final name = p.split(p.relative(path, from: root)).join('/');
    if (!name.startsWith('$profilesDirectoryName/providers/') &&
        !name.startsWith('$profilesDirectoryName/rule-provider-cache/')) {
      throw ProviderUpdateError.unsupported;
    }
    final target = File(await backupTargetPath(root, name));
    if (!p.equals(target.path, path)) throw ProviderUpdateError.unsupported;
    final before = await _read(source);
    final previous = await target.exists() ? await target.readAsBytes() : null;
    final key = sha256.convert(utf8.encode(name));
    final snapshot = File(
      await backupTargetPath(root, '.provider-recovery/$key'),
    );
    if (await snapshot.exists() &&
        !listEquals(await snapshot.readAsBytes(), previous)) {
      // A terminated app left an unconfirmed write. Preserve both versions,
      // notify once, and allow an explicit retry without replaying stale bytes.
      final retained = await snapshot.parent.createTemp('interrupted-');
      await snapshot.rename(p.join(retained.path, '$key'));
      throw ProviderUpdateError.interrupted;
    }
    if (previous == null && before.count != 0) {
      throw ProviderUpdateError.unsupported;
    }
    final oldText = previous == null ? null : _text(previous);
    if (previous != null) {
      await writeBytesAtomically(snapshot, previous, ownerOnly: true);
    }
    // The automatic updater may run independently while staging the snapshot.
    final latest = await _read(source);
    if (latest.updateAt != before.updateAt ||
        latest.count != before.count ||
        !listEquals(
          await target.exists() ? await target.readAsBytes() : null,
          previous,
        ) ||
        !isCurrent()) {
      throw ProviderUpdateError.unverified;
    }

    late final ExternalProvider current;
    try {
      final message = await core.sideLoadExternalProvider(
        providerName: source.name,
        data: data,
      );
      if (message.isNotEmpty) throw ProviderUpdateError.rejected;
      current = await _read(source);
      if (current.updateAt == before.updateAt ||
          !listEquals(await target.readAsBytes(), bytes) ||
          !isCurrent()) {
        throw ProviderUpdateError.unverified;
      }
    } catch (_) {
      if (!isCurrent() || previous == null || oldText == null) {
        throw ProviderUpdateError.unverified;
      }
      final disk = await target.readAsBytes();
      final rollbackBefore = await _read(source);
      final changedDisk = !listEquals(disk, previous);
      final changedCore =
          rollbackBefore.updateAt != before.updateAt ||
          rollbackBefore.count != before.count;
      if (changedDisk || changedCore) {
        // Core may have partially written this candidate. Never compensate a
        // different writer, or direct an old payload at a newly selected source.
        // A truncated write does not advance Core's update clock. Once
        // advanced, even a matching prefix could be another writer's version.
        if (changedDisk &&
            (changedCore
                ? !listEquals(disk, bytes)
                : disk.length > bytes.length ||
                      !listEquals(disk, bytes.sublist(0, disk.length)))) {
          throw ProviderUpdateError.unverified;
        }
        if (!listEquals(await target.readAsBytes(), disk) || !isCurrent()) {
          throw ProviderUpdateError.unverified;
        }
        final error = await core.sideLoadExternalProvider(
          providerName: source.name,
          data: oldText,
        );
        final restored = await _read(source);
        if (error.isNotEmpty ||
            !isCurrent() ||
            restored.updateAt == rollbackBefore.updateAt ||
            restored.count != before.count) {
          throw ProviderUpdateError.unverified;
        }
        // A same-hash Core update touches the timestamp but does not rewrite
        // the file. Repair only bytes still known to belong to this operation.
        final after = await target.readAsBytes();
        if (changedDisk && isCurrent() && listEquals(after, disk)) {
          await writeBytesAtomically(
            File(await backupTargetPath(root, name)),
            previous,
            ownerOnly: true,
          );
        }
        if (!isCurrent() || !listEquals(await target.readAsBytes(), previous)) {
          throw ProviderUpdateError.unverified;
        }
      }
      await snapshot.delete();
      throw ProviderUpdateError.rejected;
    }
    if (previous != null) await snapshot.delete();
    return current;
  }
}
