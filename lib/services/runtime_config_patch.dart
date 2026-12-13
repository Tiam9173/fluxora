/// Rebuilds a runtime config from its source while applying only the enabled
/// injectors. This keeps Chain and WARP cleanup independent in either order.
class RuntimeConfigPatch {
  final _states = Expando<_PatchState>();

  static dynamic _copy(dynamic value) => switch (value) {
    Map() => <String, dynamic>{
      for (final entry in value.entries)
        entry.key.toString(): _copy(entry.value),
    },
    List() => value.map(_copy).toList(),
    _ => value,
  };

  void apply(
    Map<String, dynamic> config, {
    required String owner,
    required void Function(Map<String, dynamic>)? inject,
  }) {
    final current = _states[config];
    if (current == null && inject == null) return;
    final state =
        current ?? _PatchState(Map<String, dynamic>.from(_copy(config) as Map));
    final patches = Map<String, void Function(Map<String, dynamic>)>.from(
      state.patches,
    );
    if (inject == null) {
      patches.remove(owner);
    } else {
      patches[owner] = inject;
    }

    final next = Map<String, dynamic>.from(_copy(state.source) as Map);
    // The generated chain topology must exist before WARP resolves its dialer
    // and selector dependencies, even if WARP was enabled first in the UI.
    for (final owner in const ['chain', 'warp']) {
      patches[owner]?.call(next);
    }
    for (final entry in patches.entries) {
      if (entry.key != 'chain' && entry.key != 'warp') entry.value(next);
    }
    config
      ..clear()
      ..addAll(next);
    _states[config] = patches.isEmpty
        ? null
        : _PatchState(state.source, patches);
  }
}

final runtimeConfigPatch = RuntimeConfigPatch();

class _PatchState {
  _PatchState(
    this.source, [
    Map<String, void Function(Map<String, dynamic>)>? patches,
  ]) : patches = patches ?? {};

  final Map<String, dynamic> source;
  final Map<String, void Function(Map<String, dynamic>)> patches;
}
