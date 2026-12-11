import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/user_auth.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IntranetIP extends ConsumerWidget {
  const IntranetIP({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localIp = ref.watch(localIpProvider);
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        tint: context.colorScheme.secondary,
        info: Info(label: context.l10n.intranetIP, iconData: Icons.devices),
        onTap: _openLanSettings,
        child: Padding(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: globalState.measure.bodyMediumHeight + 2,
                child: TooltipText(
                  text: Text(
                    localIp == null
                        ? '—'
                        : localIp.isEmpty
                        ? context.l10n.noNetwork
                        : localIp,
                    style: context.textTheme.bodyMedium?.toLight.adjustSize(1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLanSettings() {
    // A dialog card, not a bottom sheet: this panel is read at a glance and
    // edited in place, and a sheet pushed everything to the bottom edge.
    globalState.showCommonDialog(
      child: CommonDialog(
        title: appLocalizations.intranetAndGateway,
        actions: [
          TextButton(
            onPressed: () => globalState.navigatorKey.currentState?.pop(),
            child: Text(appLocalizations.confirm),
          ),
        ],
        // The body is already a (shrink-wrapped) ListView; letting it scroll
        // itself avoids nesting two scrollables.
        overrideScroll: true,
        child: const _LanSettingsBody(),
      ),
    );
  }
}

/// Whether the gateway is worth opening in a browser.
///
/// A cellular interface has no reachable router page, and link-local /
/// carrier-grade-NAT / benchmark ranges are not real LAN gateways either.
/// Only RFC 1918 private ranges qualify.
bool canOpenGateway(String gateway, String networkType) {
  if (gateway.isEmpty || gateway == '0.0.0.0') return false;
  if (networkType.toLowerCase().contains('cellular')) return false;

  final parts = gateway.split('.');
  if (parts.length != 4) return false;
  final octets = parts.map(int.tryParse).toList();
  if (octets.any((o) => o == null || o < 0 || o > 255)) return false;

  final o1 = octets[0]!;
  final o2 = octets[1]!;
  // Loopback and link-local.
  if (o1 == 127 || (o1 == 169 && o2 == 254)) return false;
  // Carrier-grade NAT (RFC 6598) and benchmark (RFC 2544).
  if (o1 == 100 && o2 >= 64 && o2 <= 127) return false;
  if (o1 == 198 && (o2 == 18 || o2 == 19)) return false;

  return (o1 == 192 && o2 == 168) ||
      o1 == 10 ||
      (o1 == 172 && o2 >= 16 && o2 <= 31);
}

class _LanSettingsBody extends ConsumerStatefulWidget {
  const _LanSettingsBody();

  @override
  ConsumerState<_LanSettingsBody> createState() => _LanSettingsBodyState();
}

class _LanSettingsBodyState extends ConsumerState<_LanSettingsBody> {
  NetworkInfo? _fresh;
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads fresh values, then mirrors them into `AppState` so the next open
  /// shows the cached report instantly instead of a spinner.
  ///
  /// The write only happens while this sheet is still mounted, which keeps it
  /// off the auto-disposed notifier after the route is gone.
  Future<void> _load() async {
    NetworkInfo? info;
    try {
      info = await utils.getNetworkInfo().timeout(const Duration(seconds: 4));
    } on TimeoutException {
      commonPrint.log('Local network info lookup timed out');
    } catch (error) {
      commonPrint.log('Local network info lookup failed: $error');
    }
    if (!mounted) return;
    final freshInfo = info;
    final hasNetworkInfo =
        freshInfo != null &&
        (freshInfo.type.isNotEmpty ||
            freshInfo.interfaceName.isNotEmpty ||
            freshInfo.ip.isNotEmpty ||
            freshInfo.gateway.isNotEmpty ||
            freshInfo.dns.isNotEmpty);
    setState(() {
      _fresh = hasNetworkInfo ? freshInfo : null;
      _loadFailed = !hasNetworkInfo;
      _loading = false;
    });
    if (freshInfo != null && hasNetworkInfo) {
      ref.read(localNetworkProvider.notifier).value = freshInfo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cachedNetwork = ref.watch(localNetworkProvider);
    final network = _fresh ?? cachedNetwork;
    final clashConfig = ref.watch(
      patchClashConfigProvider.select(
        (state) => (
          allowLan: state.allowLan,
          mixedPort: state.mixedPort,
          authCount: state.authentication.length,
        ),
      ),
    );

    if (_loading && network == null) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final info = network ?? const NetworkInfo();
    final colorScheme = context.colorScheme;
    // `null` means the lookup has not landed yet; an empty report means it
    // landed and found nothing. The two read differently on purpose.
    const placeholder = '—';
    final host = info.ip.contains(':') ? '[${info.ip}]' : info.ip;
    final sharedAddress = '$host:${clashConfig.mixedPort}';

    return ListView(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      children: [
        if (_loadFailed)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _loading = true;
                  _loadFailed = false;
                });
                _load();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.l10n.retry),
            ),
          ),
        DialogSectionTitle(context.l10n.network),
        _buildRow(
          icon: _networkIcon(info.type),
          label: context.l10n.networkType,
          value: switch (info.type) {
            '' => placeholder,
            'Ethernet' => context.l10n.uiNetworkEthernet,
            'Cellular' => context.l10n.uiNetworkCellular,
            _ => info.type,
          },
        ),
        _buildRow(
          icon: Icons.lan_rounded,
          label: context.l10n.networkInterface,
          value: info.interfaceName.isEmpty ? placeholder : info.interfaceName,
        ),
        _buildRow(
          icon: Icons.devices_rounded,
          label: context.l10n.intranetIP,
          value: info.ip.isEmpty ? placeholder : info.ip,
          action: info.ip.isEmpty
              ? null
              : IconButton(
                  iconSize: 15,
                  visualDensity: VisualDensity.compact,
                  tooltip: context.l10n.copy,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: info.ip));
                    if (context.mounted) {
                      context.showNotifier(context.l10n.copySuccess);
                    }
                  },
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
        ),
        _buildRow(
          icon: Icons.router_rounded,
          label: context.l10n.defaultGateway,
          value: info.gateway.isEmpty ? placeholder : info.gateway,
          action:
              info.gateway.isEmpty || !canOpenGateway(info.gateway, info.type)
              ? null
              : IconButton(
                  iconSize: 15,
                  visualDensity: VisualDensity.compact,
                  tooltip: context.l10n.openGateway,
                  onPressed: () =>
                      globalState.openUrl('http://${info.gateway}'),
                  icon: Icon(
                    Icons.open_in_new_rounded,
                    size: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
        ),
        _buildRow(
          icon: Icons.dns_rounded,
          label: context.l10n.systemDns,
          value: info.dns.isEmpty ? placeholder : info.dns.join(', '),
        ),
        DialogSectionTitle(context.l10n.allowLan),
        _buildLanTile(clashConfig.allowLan),
        // Real editing, not a link to nowhere: the same credential dialog the
        // core settings use, so a change here is the change there.
        if (clashConfig.allowLan)
          InkWell(
            onTap: () =>
                globalState.showCommonDialog(child: const UserAuthDialog()),
            child: _buildRow(
              icon: Icons.key_rounded,
              label: context.l10n.userAuth,
              value: clashConfig.authCount == 0
                  ? '—'
                  : '${clashConfig.authCount}',
              action: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (clashConfig.allowLan && info.ip.isNotEmpty)
          _buildRow(
            icon: Icons.share_rounded,
            label: context.l10n.lanShareAddress,
            value: sharedAddress,
            action: IconButton(
              iconSize: 15,
              visualDensity: VisualDensity.compact,
              tooltip: context.l10n.copy,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: sharedAddress));
                if (context.mounted) {
                  context.showNotifier(context.l10n.copySuccess);
                }
              },
              icon: Icon(
                Icons.copy_rounded,
                size: 15,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  /// LAN sharing is a switch here rather than a status pill that navigates away:
  /// the address right below it is the reason to turn it on, so the two belong
  /// in one place.
  Widget _buildLanTile(bool allowLan) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            Icons.lan_rounded,
            size: 18,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              appLocalizations.allowLan,
              style: const TextStyle(
                fontSize: FluxoraFontSize.compact,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: allowLan,
            onChanged: (value) {
              ref
                  .read(patchClashConfigProvider.notifier)
                  .updateState((state) => state.copyWith(allowLan: value));
              globalState.appController.updateClashConfigDebounce();
            },
          ),
        ],
      ),
    );
  }

  /// Transport icon for the header strip; unknown types keep the generic one.
  IconData _networkIcon(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('wifi') || lower.contains('wi-fi')) {
      return Icons.wifi_rounded;
    }
    if (lower.contains('ethernet')) return Icons.lan_rounded;
    if (lower.contains('cellular') || lower.contains('mobile')) {
      return Icons.signal_cellular_alt_rounded;
    }
    return Icons.devices_rounded;
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
    Widget? action,
  }) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: FluxoraFontSize.compact,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
