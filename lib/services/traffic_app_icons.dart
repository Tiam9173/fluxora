import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:fluxora/models/models.dart';
import 'package:path/path.dart' as p;

/// Optional read-only capability; paths are transient and never enter a ledger.
abstract interface class TrafficAppIconSource {
  Future<Map<String, String>> iconPaths(Set<String> keys);
}

/// Mirrors Core's existing process identity, including OS, UID and cleaned path.
/// A basename match alone could display another application's icon.
Map<String, String> trafficProcessIconPaths(
  Iterable<Metadata> connections,
  Set<String> keys,
  String os,
) {
  if (!{'windows', 'macos', 'linux'}.contains(os)) return {};
  final result = <String, String>{};
  for (final metadata in connections) {
    final key = trafficProcessIdentityKey(metadata, os);
    if (key != null && keys.contains(key)) {
      result[key] = (os == 'windows' ? p.windows : p.posix).normalize(
        metadata.processPath,
      );
    }
    if (result.length == keys.length) break;
  }
  return result;
}

/// Core's stable desktop traffic identity. Restrict Windows paths to local
/// drive paths so icon lookup and app association never follow a UNC/device path.
String? trafficProcessIdentityKey(Metadata metadata, String os) {
  if (!{'windows', 'macos', 'linux'}.contains(os) ||
      metadata.uid < 0 ||
      metadata.processPath.contains('\x00')) {
    return null;
  }
  final paths = os == 'windows' ? p.windows : p.posix;
  final raw = metadata.processPath;
  if (!paths.isAbsolute(raw) ||
      (os == 'windows' && !RegExp(r'^[A-Za-z]:[\\/]').hasMatch(raw))) {
    return null;
  }
  final path = paths.normalize(raw);
  final identityPath = os == 'windows' ? path.toLowerCase() : path;
  final coreOS = os == 'macos' ? 'darwin' : os;
  return sha256
      .convert(utf8.encode('$coreOS\x00${metadata.uid}\x00$identityPath'))
      .toString();
}
