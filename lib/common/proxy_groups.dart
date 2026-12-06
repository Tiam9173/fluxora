import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/common.dart';

/// GLOBAL.all carries configuration order; JSON object key order does not.
List<String> orderedProxyGroupNames(Map proxies) {
  final global = proxies[GroupName.GLOBAL.name];
  if (global is! Map || global['all'] is! List) return const [];
  return <String>{
    GroupName.GLOBAL.name,
    for (final name in global['all'] as List)
      if (name is String &&
          proxies[name] is Map &&
          GroupTypeExtension.valueList.contains(proxies[name]['type']))
        name,
  }.toList();
}

bool isProxyGroupInMode(String name, Mode mode) => switch (mode) {
  Mode.direct => false,
  // GLOBAL may select a policy group, whose children remain configurable.
  Mode.global => true,
  Mode.rule => name != GroupName.GLOBAL.name,
};

List<Group> getVisibleGroups({
  required Mode mode,
  required List<Group> groups,
  required bool showHiddenItems,
}) => groups
    .where((g) => isProxyGroupInMode(g.name, mode))
    .where((g) => showHiddenItems || g.hidden != true)
    .toList();

/// Resolve presentation only; never changes the user's routing or selection.
Group? activeProxyGroup({
  required Mode mode,
  required List<Group> groups,
  String? preferredName,
}) {
  if (mode == Mode.direct) return null;
  if (mode == Mode.global) return groups.getGroup(GroupName.GLOBAL.name);
  if (preferredName != null && isProxyGroupInMode(preferredName, mode)) {
    final preferred = groups.getGroup(preferredName);
    if (preferred != null) return preferred;
  }
  for (final group in groups) {
    if (isProxyGroupInMode(group.name, mode) && group.hidden != true) {
      return group;
    }
  }
  return null;
}
