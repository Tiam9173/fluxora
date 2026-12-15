import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluxora/common/utils.dart';
import 'package:fluxora/models/mesh_node.dart';

/// The identifier includes the owner and an immutable version, so a failed
/// replacement cannot overwrite the last working key.
class MeshCredentials {
  const MeshCredentials();
  static const _vault = FlutterSecureStorage(
    aOptions: AndroidOptions(
      storageNamespace: 'FluxoraMesh',
      resetOnError: false,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  static String key(MeshNode node) => [
    'fluxora',
    'mesh',
    node.type.name,
    node.id,
    node.credentialRef,
  ].join('.');

  static bool validKey(String key) {
    final parts = key.split('.');
    return parts.length == 5 &&
        parts[0] == 'fluxora' &&
        parts[1] == 'mesh' &&
        MeshProtocol.values.any((t) => t.name == parts[2]) &&
        MeshNode.validId.hasMatch(parts[3]) &&
        MeshNode.validId.hasMatch(parts[4]);
  }

  Future<MeshNode> protect(MeshNode node, Set<String> staged) async {
    String? value = node.protocolConfig[node.credentialField] as String?;
    if (node.type == MeshProtocol.zerotier &&
        node.enabled &&
        !node.hasCredential) {
      final random = Random.secure();
      value = base64Encode(List.generate(32, (_) => random.nextInt(256)));
    }
    if (value == null) {
      if (node.type == MeshProtocol.easytier &&
          node.enabled &&
          !node.hasCredential) {
        throw const MeshCredentialException();
      }
      return node;
    }
    if (value.trim().isEmpty &&
        node.enabled &&
        node.type == MeshProtocol.easytier) {
      throw const MeshCredentialException();
    }
    final next = node.copyWith(
      protocolConfig: node.publicConfig,
      credentialRef: value.trim().isEmpty ? '' : utils.uuidV4,
    );
    if (next.hasCredential) {
      final ref = key(next);
      staged.add(ref);
      try {
        await _vault.write(key: ref, value: value);
        if (await _vault.read(key: ref) != value) {
          throw const MeshCredentialException();
        }
      } catch (_) {
        throw const MeshCredentialException();
      }
    }
    return next;
  }

  Future<String> read(MeshNode node) async {
    try {
      final value = await _vault.read(key: key(node));
      if (value == null || value.isEmpty) throw const MeshCredentialException();
      return value;
    } catch (_) {
      throw const MeshCredentialException();
    }
  }

  Future<void> delete(String ref) => _vault.delete(key: ref);
}
