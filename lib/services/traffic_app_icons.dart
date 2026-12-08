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
  final coreOS = os == 'macos' ? 'darwin' : os;
  final paths = os == 'windows' ? p.windows : p.posix;
  final result = <String, String>{};
  for (final metadata in connections) {
    final raw = metadata.processPath;
    if (metadata.uid < 0 || raw.contains('\x00') || !paths.isAbsolute(raw)) {
      continue;
    }
    // Icon lookup must not open a Windows UNC/device path or contact a server.
    if (os == 'windows' && !RegExp(r'^[A-Za-z]:[\\/]').hasMatch(raw)) {
      continue;
    }
    final path = paths.normalize(raw);
    final identityPath = os == 'windows' ? path.toLowerCase() : path;
    final key = sha256
        .convert(utf8.encode('$coreOS\x00${metadata.uid}\x00$identityPath'))
        .toString();
    if (keys.contains(key)) result[key] = path;
    if (result.length == keys.length) break;
  }
  return result;
}
