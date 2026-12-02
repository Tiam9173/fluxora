import 'package:fluxora/models/models.dart';

/// Interprets one snapshot only. Never fills historical hops from a group's
/// current selection: it may already have changed since the connection opened.
class ConnectionPath {
  ConnectionPath(TrackerInfo info, {Set<String> knownGroups = const {}})
    : observed = List.unmodifiable(info.chains.reversed),
      groups = List.unmodifiable(
        info.chains.reversed.where(knownGroups.contains),
      ),
      terminal =
          info.chains.isEmpty ||
              info.chains.first.trim().isEmpty ||
              knownGroups.contains(info.chains.first)
          ? null
          : info.chains.first;

  // Mihomo NewConn appends the outbound first, then each wrapping group appends
  // itself (adapter/outbound/base.go and outboundgroup/{selector,urltest}.go).
  // This records selection, not every physical hop or the public egress IP.
  final List<String> observed;
  final List<String> groups;
  final String? terminal;

  bool get direct => terminal == 'DIRECT';
  bool get rejected => terminal == 'REJECT' || terminal == 'REJECT-DROP';
}
