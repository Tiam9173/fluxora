import 'package:fluxora/common/common.dart';

/// Fluxora-managed Aether/WireGuard outbound nodes.
///
/// The stable ID selects a local Aether identity directory. It is an internal
/// implementation field and must not be exposed as a share-link parameter.
abstract final class AetherWgNode {
  static const type = 'aether-wg';
  static const idField = 'fluxora-id';

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-4[0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
  static final _controls = RegExp(r'[\x00-\x1f\x7f-\x9f]');

  static bool isType(Object? value) => value == type;

  static bool valid(Map node) {
    final name = node['name'];
    final id = node[idField];
    return node.keys.every(const {'name', 'type', idField}.contains) &&
        isType(node['type']) &&
        name is String &&
        name.trim().isNotEmpty &&
        !_controls.hasMatch(name) &&
        id is String &&
        _uuid.hasMatch(id);
  }

  /// Creates a new local identity for a user-created node.
  static Map<String, dynamic> create(String name) => {
    'name': name.trim(),
    'type': type,
    idField: utils.uuidV4,
  };

  /// Imports the portable node settings but deliberately gives them a new
  /// local identity, even if the source contains a Fluxora ID.
  static Map<String, dynamic>? fromImport(Map node) {
    final name = node['name'];
    if (!isType(node['type']) ||
        name is! String ||
        name.trim().isEmpty ||
        _controls.hasMatch(name) ||
        node.keys.any(
          (key) => !const {'name', 'type', idField}.contains(key),
        )) {
      return null;
    }
    return create(name);
  }
}
