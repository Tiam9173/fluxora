import 'package:fluxora/models/models.dart';

/// Interprets one snapshot only. Never fills historical hops from a group's
/// current selection: it may already have changed since the connection opened.
class ConnectionPath {
  ConnectionPath(TrackerInfo info, {Set<String> knownGroups = const {}})
    : observed = List.unmodifiable(info.chains.reversed),
      groups = List.unmodifiable(
        info.chains.reversed.where(knownGroups.contains),
      ),
      terminal = _terminal(info, knownGroups);

  // Mihomo NewConn appends the outbound first, then each wrapping group appends
  // itself (adapter/outbound/base.go and outboundgroup/{selector,urltest}.go).
  // This records selection, not every physical hop or the public egress IP.
  final List<String> observed;
  final List<String> groups;
  final String? terminal;

  bool get direct => terminal == 'DIRECT';
  bool get rejected => terminal == 'REJECT' || terminal == 'REJECT-DROP';

  static String? _terminal(TrackerInfo info, Set<String> knownGroups) {
    if (info.chains.isEmpty) return null;
    final first = info.chains.first.trim();
    if (first.isEmpty || knownGroups.contains(first)) return null;
    if (first == 'DIRECT' || first == 'REJECT' || first == 'REJECT-DROP') {
      return first;
    }
    // A singleton hop can be a historical policy group that is absent now.
    // Keep it unknown until the same-time configuration can identify it.
    if (info.chains.length == 1) return null;
    return info.chains.first;
  }
}
