import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluxora/common/utils.dart';
import 'package:fluxora/models/common.dart';

/// Keys are per revision. A replacement cannot overwrite the previous password
/// before both secure storage and the preferences update have succeeded.
class DavCredentials {
  const DavCredentials({
    this.storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        storageNamespace: 'FluxoraWebDAV',
        resetOnError: false,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.unlocked_this_device,
      ),
      mOptions: MacOsOptions(usesDataProtectionKeychain: false),
    ),
  });

  final FlutterSecureStorage storage;

  static bool validAddress(String address) {
    final uri = Uri.tryParse(address);
    return uri != null &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment;
  }

  static String _key(String id) {
    if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) {
      throw const DavCredentialException();
    }
    return 'fluxora.webdav.$id';
  }

  Future<DAV> resolve(DAV dav) async =>
      await _read(dav) ?? (throw const DavCredentialException());

  // Only an absent record permits explicit reauthorization. A corrupt,
  // inaccessible or mismatched key must never be retired.
  Future<DAV?> _read(DAV dav) async {
    final ref = dav.credentialRef;
    if (ref == null) return dav;
    try {
      final data = await storage.read(key: _key(ref));
      if (data == null && !await storage.containsKey(key: _key(ref))) {
        return null;
      }
      if (data == null) throw const DavCredentialException();
      if (jsonDecode(data) case [final uri, final user, String password]) {
        if (uri == dav.uri && user == dav.user && password.isNotEmpty) {
          return dav.copyWith(password: password, credentialRef: null);
        }
      }
    } catch (_) {
      // The platform error itself can include private account details.
    }
    throw const DavCredentialException();
  }

  Future<DAV> _stage(DAV input) async {
    if (!validAddress(input.uri) || input.password.isEmpty) {
      throw const DavCredentialException();
    }
    final id = utils.uuidV4;
    final key = _key(id);
    try {
      await storage.write(
        key: key,
        value: jsonEncode([input.uri, input.user, input.password]),
      );
      final next = input.copyWith(password: '', credentialRef: id);
      if (await resolve(next) == input) return next;
    } catch (_) {
      // A failed readback never publishes this reference.
    }
    await _discard(key);
    throw const DavCredentialException();
  }

  Future<void> _discard(String key) async {
    try {
      await storage.delete(key: key);
    } catch (_) {
      throw const DavCredentialException();
    }
  }

  /// [persist] returns false only if the old binding has been confirmed.
  /// An interrupted write with unknown outcome must retain both versions.
  Future<DAV?> replace({
    required DAV? previous,
    required DAV? input,
    required bool protect,
    required Future<bool> Function(DAV?) persist,
  }) async {
    String? retired;
    if (previous?.credentialRef != null) {
      if (input != null && !protect) throw const DavCredentialException();
      if (await _read(previous!) != null) retired = previous.credentialRef;
    }
    final next = input == null || !protect ? input : await _stage(input);
    if (!await persist(next)) {
      if (next?.credentialRef case final id?) await _discard(_key(id));
      throw StateError('WebDAV settings not saved');
    }
    if (retired != null) {
      try {
        await _discard(_key(retired));
      } on DavCredentialException {
        throw const DavCleanupException();
      }
    }
    return next;
  }
}

/// The new binding is already durable. Retrying the original edit is unsafe.
class DavCleanupException implements Exception {
  const DavCleanupException();
}

class DavCredentialException implements Exception {
  const DavCredentialException();
}
