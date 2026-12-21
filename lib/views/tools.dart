import 'dart:async';
import 'package:fluxora/views/quick_control.dart';
import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/about.dart';
import 'package:fluxora/views/app_icons.dart';
import 'package:fluxora/views/access.dart';
import 'package:fluxora/views/application_setting.dart';
import 'package:fluxora/views/config/config.dart';
import 'package:fluxora/views/config/config_icon.dart';
import 'package:fluxora/views/config/dns.dart';
import 'package:fluxora/views/config/experimental.dart';
import 'package:fluxora/views/config/general.dart';
import 'package:fluxora/views/config/network.dart';
import 'package:fluxora/views/config/ntp.dart';
import 'package:fluxora/views/config/sniffer.dart';
import 'package:fluxora/views/config/tunnel.dart';
import 'package:fluxora/views/connection/requests_connections.dart';
import 'package:fluxora/views/hotkey.dart';
import 'package:fluxora/views/mesh/mesh_page.dart';
import 'package:fluxora/views/other_setting.dart';
import 'package:fluxora/views/proxies/chain_proxy_view.dart';
import 'package:fluxora/views/proxies/warp_view.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' show dirname, join;

import 'backup_and_recovery.dart';
import 'developer.dart';
import 'dns_queries.dart';
import 'theme.dart';

class _SearchItem {
  final String title;
  final String? subtitle;
  final String category;
  final Widget? leading;
  final void Function(BuildContext context, WidgetRef ref) onTap;

  const _SearchItem({
    required this.title,
    this.subtitle,
    required this.category,
    this.leading,
    required this.onTap,
  });
}

class _GeneralListView extends StatelessWidget {
  const _GeneralListView();

  @override
  Widget build(BuildContext context) {
    return generateListView(generalItems);
  }
}

class ToolsView extends ConsumerStatefulWidget {
  const ToolsView({super.key});

  @override
  ConsumerState<ToolsView> createState() => _ToolViewState();
}

class _ToolViewState extends ConsumerState<ToolsView> {
  Widget _buildNavigationPage(NavigationItem navigationItem) {
    if (navigationItem.label == PageLabel.connections) {
      // 合并页面后从工具箱点进来要落在「连接」那一栏，而不是默认的请求栏。
      return const RequestsConnectionsView(startOnConnections: true);
    }
    return navigationItem.builder(context);
  }

  Widget _buildNavigationMenuItem(NavigationItem navigationItem) {
    return ListItem.next(
      leading: _SettingsIcon.child(navigationItem.icon),
      title: Text(Intl.message(navigationItem.label.name)),
      subtitle: navigationItem.description != null
          ? Text(Intl.message(navigationItem.description!))
          : null,
      delegate: NextDelegate(
        title: Intl.message(navigationItem.label.name),
        builder: (_) => _buildNavigationPage(navigationItem),
        wrap: false,
      ),
    );
  }

  Widget _buildModernSection(
    BuildContext context, {
    required String title,
    required List<Widget> items,
    String? id,
  }) {
    return Padding(
      key: id == null ? null : ValueKey(id),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListHeader(
            title: title,
            padding: const EdgeInsets.only(left: 8, bottom: 8),
          ),
          CommonCard(
            type: CommonCardType.plain,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i != items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colorScheme.outlineVariant.withValues(
                        alpha:
                            context.colorScheme.brightness == Brightness.light
                            ? 0.6
                            : 0.45,
                      ),
                      indent: 16,
                      endIndent: 16,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _query = '';
  List<_SearchItem>? _cachedSearchItems;
  String _cachedMoreItemsKey = '';
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchTimer?.cancel();
    if (query.isEmpty) {
      if (_query.isNotEmpty || _cachedSearchItems != null) {
        setState(() {
          _query = '';
          _cachedSearchItems = null;
          _cachedMoreItemsKey = '';
        });
      }
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() {
        _query = query.toLowerCase();
      });
    });
  }

  String _moreItemsKey(List<NavigationItem> items) {
    return items
        .map((item) => '${item.label.name}\x00${item.description ?? ''}')
        .join('\x01');
  }

  List<_SearchItem> _getSearchItems(List<NavigationItem> moreItems) {
    if (_query.isEmpty) {
      return const [];
    }
    final key = _moreItemsKey(moreItems);
    if (_cachedSearchItems != null && _cachedMoreItemsKey == key) {
      return _cachedSearchItems!;
    }
    _cachedMoreItemsKey = key;
    _cachedSearchItems = _buildSearchItems(moreItems);
    return _cachedSearchItems!;
  }

  void _pushPage(BuildContext context, String title, Widget page) {
    showExtend(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: title,
        body: page,
        actions: page is DnsListView
            ? [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: FluxoraActionCapsule(
                    children: [
                      const DnsConfigEditorButton(),
                      if (type != SheetType.page) const CloseButton(),
                    ],
                  ),
                ),
              ]
            : const [],
      ),
    );
  }

  List<_SearchItem> _buildSearchItems(List<NavigationItem> moreItems) {
    final items = <_SearchItem>[];
    final settingsCategory = appLocalizations.settings;
    final configCategory = '$settingsCategory/${appLocalizations.basicConfig}';
    final themeCategory = '$settingsCategory/${appLocalizations.theme}';
    final backupCategory =
        '$settingsCategory/${appLocalizations.backupAndRecovery}';
    final appCategory = '$settingsCategory/${appLocalizations.application}';
    final otherCategory = appLocalizations.other;
    final otherSettingsCategory =
        '$settingsCategory/${appLocalizations.otherSettings}';

    for (final item in moreItems) {
      items.add(
        _SearchItem(
          title: Intl.message(item.label.name),
          subtitle: item.description != null
              ? Intl.message(item.description!)
              : null,
          category: appLocalizations.more,
          leading: _SettingsIcon.child(item.icon),
          onTap: (context, _) => _pushPage(
            context,
            Intl.message(item.label.name),
            _buildNavigationPage(item),
          ),
        ),
      );
    }

    items.addAll([
      _SearchItem(
        title: appLocalizations.quickControlTitle,
        category: settingsCategory,
        onTap: (_, _) => showQuickControl(),
      ),
      _SearchItem(
        title: appLocalizations.quickControlSettings,
        category: settingsCategory,
        onTap: (_, _) => showQuickControlSettings(),
      ),
      _SearchItem(
        title: context.l10n.uiDNSQuery,
        subtitle: 'DNS · A · AAAA · CNAME · TXT · MX · NS',
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.manage_search_outlined),
        onTap: (context, _) =>
            _pushPage(context, context.l10n.uiDNSQuery, const DnsQueriesView()),
      ),
      _SearchItem(
        title: appLocalizations.language,
        subtitle: appLocalizations.language,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.language_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.language, const _LocaleItem()),
      ),
      _SearchItem(
        title: appLocalizations.theme,
        subtitle: appLocalizations.themeDesc,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.palette_outlined),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.backupAndRecovery,
        subtitle: appLocalizations.backupAndRecoveryDesc,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.cloud_sync_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: 'WARP',
        subtitle: 'Cloudflare WARP',
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.cloud_outlined),
        onTap: (context, _) => _pushPage(context, 'WARP', const WarpView()),
      ),
      _SearchItem(
        title: appLocalizations.chainProxy,
        subtitle: appLocalizations.chainProxyDesc,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.alt_route),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.chainProxy,
          const ChainProxyView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.meshTitle,
        subtitle: MeshPage.protocolNames,
        category: appLocalizations.uiConnectionRouting,
        leading: const _SettingsIcon(Icons.hub_outlined),
        onTap: (context, _) => MeshPage.open(context),
      ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.hotkeyManagement,
          subtitle: appLocalizations.hotkeyManagementDesc,
          category: settingsCategory,
          leading: const _SettingsIcon(Icons.keyboard_outlined),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.hotkeyManagement,
            const HotKeyView(),
          ),
        ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.loopback,
          subtitle: appLocalizations.loopbackDesc,
          category: settingsCategory,
          leading: const _SettingsIcon(Icons.lock_outline_rounded),
          onTap: (context, _) {
            windows?.runas(
              '"${join(dirname(Platform.resolvedExecutable), "FluxoraLoopbackManager.exe")}"',
              '',
              showWindow: true,
            );
          },
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.accessControl,
          subtitle: appLocalizations.accessControlDesc,
          category: settingsCategory,
          leading: const _SettingsIcon(Icons.view_list),
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.appAccessControl,
            const AccessView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.basicConfig,
        subtitle: appLocalizations.basicConfigDesc,
        category: settingsCategory,
        leading: CoreConfigIcon.general,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.otherSettings,
        subtitle: appLocalizations.otherSettingsDesc,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.settings_suggest_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.application,
        subtitle: appLocalizations.applicationDesc,
        category: settingsCategory,
        leading: const _SettingsIcon(Icons.settings_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disclaimer,
        category: otherCategory,
        leading: const _SettingsIcon(Icons.gavel),
        onTap: (context, _) async {
          final accepted = await globalState.appController.showDisclaimer();
          if (!accepted) {
            globalState.appController.handleExit();
          }
        },
      ),
      _SearchItem(
        title: appLocalizations.about,
        category: otherCategory,
        leading: const _SettingsIcon(Icons.info_outline_rounded),
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.about, const AboutView()),
      ),
      _SearchItem(
        title: appLocalizations.developerMode,
        category: otherCategory,
        leading: const _SettingsIcon(Icons.developer_board_outlined),
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.developerMode,
          const DeveloperView(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.themeMode,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.themeColor,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.pureBlackMode,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appLocalizations.harmonyFont,
        subtitle: appLocalizations.harmonyFontDesc,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
      _SearchItem(
        title: appIconsTitle(context),
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appIconsTitle(context), const AppIconsView()),
      ),
      if (system.isWindows)
        _SearchItem(
          title: appLocalizations.trayIconInvert,
          subtitle: appLocalizations.trayIconInvertDesc,
          category: themeCategory,
          onTap: (context, _) =>
              _pushPage(context, appLocalizations.theme, const ThemeView()),
        ),
      _SearchItem(
        title: appLocalizations.textScale,
        category: themeCategory,
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.theme, const ThemeView()),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.remote,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.local,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.recoveryStrategy,
        category: backupCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.backupAndRecovery,
          const BackupAndRecovery(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.autoLaunch,
        subtitle: appLocalizations.autoLaunchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.silentLaunch,
        subtitle: appLocalizations.silentLaunchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.autoRun,
        subtitle: appLocalizations.autoRunDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.exclude,
        subtitle: appLocalizations.excludeDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.alwaysShowTitleBar,
        subtitle: appLocalizations.alwaysShowTitleBarDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.showStartSwitch,
        subtitle: appLocalizations.showStartSwitchDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.navBarHapticFeedback,
        subtitle: appLocalizations.navBarHapticFeedbackDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.autoCloseConnections,
        subtitle: appLocalizations.autoCloseConnectionsDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.onlyStatisticsProxy,
        subtitle: appLocalizations.onlyStatisticsProxyDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.autoCheckUpdate,
        subtitle: appLocalizations.autoCheckUpdateDesc,
        category: appCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.application,
          const ApplicationSettingView(),
        ),
      ),
    ]);

    items.addAll([
      _SearchItem(
        title: appLocalizations.smartAutoStop,
        subtitle: appLocalizations.smartAutoStopDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.networkMatch,
        subtitle: appLocalizations.networkMatchHint,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.dozeSuspend,
        subtitle: appLocalizations.dozeSuspendDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quickResponse,
        subtitle: appLocalizations.quickResponseDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.storeFix,
        subtitle: appLocalizations.storeFixDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.disableQuic,
        subtitle: appLocalizations.disableQuicDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.excludeChina,
        subtitle: appLocalizations.excludeChinaDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.notificationHighPriority,
        subtitle: appLocalizations.notificationHighPriorityDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.networkSpeedNotification,
        subtitle: appLocalizations.networkSpeedNotificationDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.trayEnhancement,
        subtitle: appLocalizations.trayEnhancementDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.enableTraySpeed,
        subtitle: appLocalizations.enableTraySpeedDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.highPriority,
        subtitle: appLocalizations.highPriorityDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.networkFix,
        subtitle: appLocalizations.networkFixDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.batteryOptimization,
        subtitle: appLocalizations.batteryOptimizationDesc,
        category: otherSettingsCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.otherSettings,
          const OtherSettingView(),
        ),
      ),
    ]);

    final generalCategory = '$configCategory/${appLocalizations.general}';
    items.addAll([
      // 重启内核是通用页的第一项，之前漏在索引外，搜"重启"什么都搜不到。
      _SearchItem(
        title: appLocalizations.restartCore,
        subtitle: appLocalizations.restartCoreDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.generalKeepService,
          subtitle: appLocalizations.generalKeepServiceDesc,
          category: generalCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.general,
            const _GeneralListView(),
          ),
        ),
      _SearchItem(
        title: appLocalizations.logLevel,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'UA',
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.keepAliveIntervalDesc,
        subtitle: appLocalizations.interval,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.testUrl,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.port,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: 'IPv6',
        subtitle: appLocalizations.ipv6Desc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.allowLan,
        subtitle: appLocalizations.allowLanDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.unifiedDelay,
        subtitle: appLocalizations.unifiedDelayDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.findProcessMode,
        subtitle: appLocalizations.findProcessModeDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tcpConcurrent,
        subtitle: appLocalizations.tcpConcurrentDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.geodataLoader,
        subtitle: appLocalizations.geodataLoaderDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.externalController,
        subtitle: appLocalizations.externalControllerDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.controlSecret,
        subtitle: appLocalizations.controlSecretDesc,
        category: generalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.general,
          const _GeneralListView(),
        ),
      ),
    ]);

    final networkCategory = '$configCategory/${appLocalizations.network}';
    items.addAll([
      if (system.isAndroid)
        _SearchItem(
          title: 'VPN',
          subtitle: appLocalizations.vpnEnableDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(generateSection(items: [const VPNItem()])),
          ),
        ),
      if (system.isAndroid)
        _SearchItem(
          title: appLocalizations.allowBypass,
          subtitle: appLocalizations.allowBypassDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(generateSection(items: [const AllowBypassItem()])),
          ),
        ),
      if (system.isDesktop || system.isAndroid)
        _SearchItem(
          title: appLocalizations.systemProxy,
          subtitle: system.isDesktop && !system.canSetSystemProxy
              ? appLocalizations.quickControlProxyUnavailable
              : appLocalizations.systemProxyDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(
              generateSection(
                items: [
                  system.isAndroid
                      ? const VpnSystemProxyItem()
                      : const SystemProxyItem(),
                ],
              ),
            ),
          ),
        ),
      if (system.canSetSystemProxy)
        _SearchItem(
          title: appLocalizations.bypassDomain,
          subtitle: appLocalizations.bypassDomainDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(
              generateSection(items: [const BypassDomainItem()]),
            ),
          ),
        ),
      if (system.isDesktop)
        _SearchItem(
          title: appLocalizations.tun,
          subtitle: appLocalizations.tunDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(generateSection(items: [const TUNItem()])),
          ),
        ),
      if (system.isMacOS || system.isLinux)
        _SearchItem(
          title: appLocalizations.autoSetSystemDns,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(
              generateSection(items: [const AutoSetSystemDnsItem()]),
            ),
          ),
        ),
      if (!system.isAndroid)
        _SearchItem(
          title: appLocalizations.strictRoute,
          subtitle: appLocalizations.strictRouteDesc,
          category: networkCategory,
          onTap: (context, _) => _pushPage(
            context,
            appLocalizations.network,
            generateListView(generateSection(items: [const StrictRouteItem()])),
          ),
        ),
      _SearchItem(
        title: appLocalizations.icmpForwarding,
        subtitle: appLocalizations.icmpForwardingDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          generateListView(
            generateSection(items: [const IcmpForwardingItem()]),
          ),
        ),
      ),
      _SearchItem(
        title: appLocalizations.dnsHijack,
        subtitle: appLocalizations.dnsHijackDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          generateListView(generateSection(items: [const DnsHijackItem()])),
        ),
      ),
      _SearchItem(
        title: appLocalizations.endpointIndependentNat,
        subtitle: appLocalizations.endpointIndependentNatDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          generateListView(
            generateSection(items: [const EndpointIndependentNatItem()]),
          ),
        ),
      ),
      _SearchItem(
        title: appLocalizations.stackMode,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          const NetworkListView(),
        ),
      ),
      _SearchItem(
        title: 'MTU',
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          generateListView(generateSection(items: [const MtuItem()])),
        ),
      ),
      _SearchItem(
        title: appLocalizations.bypassPrivateRoute,
        subtitle: appLocalizations.bypassPrivateRouteDesc,
        category: networkCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.network,
          generateListView(
            generateSection(items: [const BypassPrivateRouteItem()]),
          ),
        ),
      ),
    ]);

    final dnsCategory = '$configCategory/DNS';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideDns,
        subtitle: appLocalizations.overrideDnsDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.status,
        subtitle: appLocalizations.statusDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.listen,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.cacheAlgorithm,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.useHosts,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.useSystemHosts,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: 'IPv6',
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.respectRules,
        subtitle: appLocalizations.respectRulesDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: 'PreferH3',
        subtitle: appLocalizations.preferH3Desc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.dnsMode,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fakeipRange,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fakeipRangeV6,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fakeIpFilterMode,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fakeipFilter,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fakeipTtl,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.defaultNameserver,
        subtitle: appLocalizations.defaultNameserverDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.nameserverPolicy,
        subtitle: appLocalizations.nameserverPolicyDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.nameserver,
        subtitle: appLocalizations.nameserverDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fallback,
        subtitle: appLocalizations.fallbackDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.proxyNameserver,
        subtitle: appLocalizations.proxyNameserverDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.directNameserver,
        subtitle: appLocalizations.directNameserverDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.directNameserverFollowPolicy,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: 'Geoip',
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.geoipCode,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.fallbackConcurrent,
        subtitle: appLocalizations.fallbackConcurrentDesc,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.ipcidr,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
      _SearchItem(
        title: appLocalizations.domainName,
        category: dnsCategory,
        onTap: (context, _) => _pushPage(context, 'DNS', const DnsListView()),
      ),
    ]);

    final ntpCategory = '$configCategory/NTP';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideNtp,
        subtitle: appLocalizations.overrideNtpDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpStatus,
        subtitle: appLocalizations.ntpStatusDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.writeToSystem,
        subtitle: appLocalizations.writeToSystemDesc,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpServer,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpPort,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
      _SearchItem(
        title: appLocalizations.ntpInterval,
        category: ntpCategory,
        onTap: (context, _) => _pushPage(context, 'NTP', const NtpListView()),
      ),
    ]);

    items.add(
      _SearchItem(
        title: 'Hosts',
        subtitle: appLocalizations.hostsDesc,
        category: '$configCategory/Hosts',
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.basicConfig,
          const ConfigView(),
        ),
      ),
    );

    final snifferCategory = '$configCategory/${appLocalizations.sniffer}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideSniffer,
        subtitle: appLocalizations.overrideSnifferDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.snifferStatus,
        subtitle: appLocalizations.snifferStatusDesc,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDnsMapping,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.parsePureIp,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.overrideDestination,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.httpPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.tlsPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicPortSniffer,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.forceDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDomain,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipSrcAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.skipDstAddress,
        category: snifferCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.sniffer,
          const SnifferListView(),
        ),
      ),
    ]);

    items.add(
      _SearchItem(
        title: appLocalizations.tunnel,
        subtitle: appLocalizations.tunnelDesc,
        category: '$configCategory/${appLocalizations.tunnel}',
        onTap: (context, _) =>
            _pushPage(context, appLocalizations.tunnel, const TunnelListView()),
      ),
    );

    final experimentalCategory =
        '$configCategory/${appLocalizations.experimental}';
    items.addAll([
      _SearchItem(
        title: appLocalizations.overrideExperimental,
        subtitle: appLocalizations.overrideExperimentalDesc,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableGso,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.quicGoDisableEcn,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
      _SearchItem(
        title: appLocalizations.dialerIp4pConvert,
        category: experimentalCategory,
        onTap: (context, _) => _pushPage(
          context,
          appLocalizations.experimental,
          const ExperimentalListView(),
        ),
      ),
    ]);

    return items;
  }

  List<Widget> _buildSearchResults(List<_SearchItem> items) {
    final coreIcons = {
      appLocalizations.general: CoreConfigIcon.general,
      appLocalizations.network: CoreConfigIcon.network,
      'DNS': CoreConfigIcon.dns,
      'NTP': CoreConfigIcon.ntp,
      'Hosts': CoreConfigIcon.hosts,
      appLocalizations.sniffer: CoreConfigIcon.sniffer,
      appLocalizations.tunnel: CoreConfigIcon.tunnel,
      appLocalizations.experimental: CoreConfigIcon.experimental,
    };
    final query = _query.toLowerCase();
    final filtered = items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          (item.subtitle?.toLowerCase().contains(query) ?? false) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return [Center(child: FluxoraEmptyState(title: appLocalizations.noData))];
    }

    final groups = <String, List<_SearchItem>>{};
    for (final item in filtered) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }

    final sections = <Widget>[];
    for (final entry in groups.entries) {
      sections.add(
        _buildModernSection(
          context,
          title: entry.key,
          items: entry.value
              .map(
                (item) => ListItem(
                  leading:
                      item.leading ?? coreIcons[item.category.split('/').last],
                  title: Text(item.title),
                  subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
                  onTap: () => item.onTap(context, ref),
                ),
              )
              .toList(),
        ),
      );
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final vm2 = ref.watch(
      appSettingProvider.select(
        (state) => VM2(a: state.locale, b: state.developerMode),
      ),
    );
    final isMobileView = ref.watch(isMobileViewProvider);
    final moreItems = ref.watch(
      moreToolsSelectorStateProvider.select((state) => state.navigationItems),
    );
    final searchItems = _getSearchItems(moreItems);
    final searchResults = _query.isEmpty
        ? const <Widget>[]
        : _buildSearchResults(searchItems);

    final items = [
      _buildModernSection(
        context,
        id: 'settings-appearance',
        title: context.l10n.uiAppearanceControls,
        items: [
          _ThemeItem(),
          _LocaleItem(),
          if (system.isDesktop) _HotkeyItem(),
        ],
      ),
      _buildModernSection(
        context,
        id: 'settings-routing',
        title: context.l10n.uiConnectionRouting,
        items: [
          const _ChainProxyItem(),
          const _WarpProxyItem(),
          ListItem(
            leading: const _SettingsIcon(Icons.hub_outlined),
            title: Text(context.l10n.meshTitle),
            subtitle: Text(MeshPage.protocolNames),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => MeshPage.open(context),
          ),
          if (system.isAndroid) _AccessItem(),
          if (system.isWindows) _LoopbackItem(),
          _ConfigItem(),
          ListItem.next(
            leading: const _SettingsIcon(Icons.manage_search_outlined),
            title: Text(context.l10n.uiDNSQuery),
            delegate: NextDelegate(
              title: context.l10n.uiDNSQuery,
              builder: (_) => const DnsQueriesView(),
            ),
          ),
        ],
      ),
      _buildModernSection(
        context,
        id: 'settings-application',
        title: context.l10n.uiApplicationData,
        items: [
          ListItem(
            leading: const _SettingsIcon(Icons.space_dashboard_rounded),
            title: Text(context.l10n.quickControlTitle),
            onTap: showQuickControl,
          ),
          ListItem(
            leading: const _SettingsIcon(Icons.tune_rounded),
            title: Text(context.l10n.quickControlSettings),
            onTap: showQuickControlSettings,
          ),
          _SettingItem(),
          _OtherSettingItem(),
          _BackupItem(),
        ],
      ),
      Consumer(
        builder: (_, ref, _) {
          final state = ref.watch(moreToolsSelectorStateProvider);
          if (state.navigationItems.isEmpty) {
            return Container();
          }
          return _buildModernSection(
            context,
            id: 'settings-resources',
            title: context.l10n.uiToolsResources,
            items: state.navigationItems
                .map((item) => _buildNavigationMenuItem(item))
                .toList(),
          );
        },
      ),
      _buildModernSection(
        context,
        id: 'settings-support',
        title: context.l10n.uiSupportAbout,
        items: [_InfoItem(), _DisclaimerItem(), if (vm2.b) _DeveloperItem()],
      ),
    ];

    return CommonScaffold(
      actionsInCapsule: true,
      title: context.l10n.settings,
      searchState: AppBarSearchState(onSearch: _onSearchChanged),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView.builder(
            key: _query.isEmpty ? toolsStoreKey : null,
            itemCount: _query.isEmpty ? items.length : searchResults.length,
            itemBuilder: (_, index) {
              return _query.isEmpty ? items[index] : searchResults[index];
            },
            padding: EdgeInsets.only(
              bottom:
                  (globalState.isAndroidTV ? 80.0 : 20.0) +
                  (isMobileView
                      ? getFloatingBottomBarReserveHeight(context)
                      : 0),
              top: 8,
            ),
          ),
        ),
      ),
    );
  }
}

class _LocaleItem extends ConsumerWidget {
  const _LocaleItem();

  /// Sentinel option that means "follow the system language".
  static const Locale _systemLocaleOption = Locale(systemLocaleValue);

  static final List<Locale> _localeOptions = _getOrderedLocales();
  static const Map<String, String> _nativeLocaleNames = {
    'zh_CN': '简体中文',
    'zh_TC': '繁體中文',
    'en': 'English',
    'ru': 'Русский',
    'fa': 'فارسی',
    'ja': '日本語',
    'ko': '한국어',
  };

  static List<Locale> _getOrderedLocales() {
    final priority = ['zh_CN', 'zh_TC', 'en', 'ru', 'fa', 'ja', 'ko'];
    final locales = List<Locale>.from(
      AppLocalizations.delegate.supportedLocales,
    );
    locales.sort((a, b) {
      final aKey = a.toString();
      final bKey = b.toString();
      final aIndex = priority.indexOf(aKey);
      final bIndex = priority.indexOf(bKey);
      if (aIndex != -1 && bIndex != -1) return aIndex.compareTo(bIndex);
      if (aIndex != -1) return -1;
      if (bIndex != -1) return 1;
      return aKey.compareTo(bKey);
    });
    // "Default" (follow system) always sits first.
    return [_systemLocaleOption, ...locales];
  }

  String _getLocaleString(Locale locale) {
    if (locale == _systemLocaleOption) {
      final system = utils.getSystemLocale();
      final name = _nativeLocaleNames[system.toString()] ?? system.toString();
      return '${appLocalizations.defaultText} ($name)';
    }
    return _nativeLocaleNames[locale.toString()] ?? locale.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    // `null` (never chosen) and the sentinel both mean "follow system".
    final currentLocale =
        utils.getLocaleForString(locale) ?? _systemLocaleOption;
    return ListItem<Locale>.options(
      leading: const _SettingsIcon(Icons.language_outlined),
      title: Text(context.l10n.language),
      subtitle: Text(_getLocaleString(currentLocale)),
      delegate: OptionsDelegate(
        title: context.l10n.language,
        options: _localeOptions,
        onChanged: (Locale? locale) {
          if (locale == null) return;
          ref
              .read(appSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  locale: locale == _systemLocaleOption
                      ? systemLocaleValue
                      : locale.toString(),
                ),
              );
        },
        textBuilder: (locale) => _getLocaleString(locale),
        value: currentLocale,
      ),
    );
  }
}

class _ThemeItem extends StatelessWidget {
  const _ThemeItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.palette_outlined),
      title: Text(context.l10n.theme),
      delegate: NextDelegate(
        title: context.l10n.theme,
        builder: (_) => const ThemeView(),
      ),
    );
  }
}

class _BackupItem extends StatelessWidget {
  const _BackupItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.cloud_sync_outlined),
      title: Text(context.l10n.backupAndRecovery),
      delegate: NextDelegate(
        title: context.l10n.backupAndRecovery,
        builder: (_) => const BackupAndRecovery(),
      ),
    );
  }
}

class _WarpProxyItem extends StatelessWidget {
  const _WarpProxyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.cloud_outlined),
      title: const Text('WARP'),
      subtitle: const Text('Cloudflare WARP'),
      delegate: NextDelegate(title: 'WARP', builder: (_) => const WarpView()),
    );
  }
}

class _ChainProxyItem extends StatelessWidget {
  const _ChainProxyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.alt_route),
      title: Text(context.l10n.chainProxy),
      subtitle: Text(context.l10n.chainProxyDesc),
      delegate: NextDelegate(
        title: context.l10n.chainProxy,
        builder: (_) => const ChainProxyView(),
      ),
    );
  }
}

class _HotkeyItem extends StatelessWidget {
  const _HotkeyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.keyboard_outlined),
      title: Text(context.l10n.hotkeyManagement),
      delegate: NextDelegate(
        title: context.l10n.hotkeyManagement,
        builder: (_) => const HotKeyView(),
      ),
    );
  }
}

class _LoopbackItem extends StatelessWidget {
  const _LoopbackItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const _SettingsIcon(Icons.lock_outline_rounded),
      title: Text(context.l10n.loopback),
      subtitle: Text(context.l10n.loopbackDesc),
      onTap: () {
        windows?.runas(
          '"${join(dirname(Platform.resolvedExecutable), "FluxoraLoopbackManager.exe")}"',
          '',
          showWindow: true,
        );
      },
    );
  }
}

class _AccessItem extends StatelessWidget {
  const _AccessItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.view_list),
      title: Text(context.l10n.accessControl),
      subtitle: Text(context.l10n.accessControlDesc),
      delegate: NextDelegate(
        title: context.l10n.appAccessControl,
        builder: (_) => const AccessView(),
      ),
    );
  }
}

class _ConfigItem extends StatelessWidget {
  const _ConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: CoreConfigIcon.general,
      title: Text(context.l10n.basicConfig),
      subtitle: Text(context.l10n.basicConfigDesc),
      delegate: NextDelegate(
        title: context.l10n.basicConfig,
        builder: (_) => const ConfigView(),
      ),
    );
  }
}

class _OtherSettingItem extends StatelessWidget {
  const _OtherSettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.settings_suggest_outlined),
      title: Text(context.l10n.otherSettings),
      subtitle: Text(context.l10n.otherSettingsDesc),
      delegate: NextDelegate(
        title: context.l10n.otherSettings,
        builder: (_) => const OtherSettingView(),
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  const _SettingItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.settings_outlined),
      title: Text(context.l10n.application),
      delegate: NextDelegate(
        title: context.l10n.application,
        builder: (_) => const ApplicationSettingView(),
      ),
    );
  }
}

class _DisclaimerItem extends StatelessWidget {
  const _DisclaimerItem();

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const _SettingsIcon(Icons.gavel),
      title: Text(context.l10n.disclaimer),
      onTap: () async {
        final isDisclaimerAccepted = await globalState.appController
            .showDisclaimer();
        if (!isDisclaimerAccepted) {
          globalState.appController.handleExit();
        }
      },
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.info_outline_rounded),
      title: Text(context.l10n.about),
      delegate: NextDelegate(
        title: context.l10n.about,
        builder: (_) => const AboutView(),
      ),
    );
  }
}

class _DeveloperItem extends StatelessWidget {
  const _DeveloperItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      leading: const _SettingsIcon(Icons.developer_board_outlined),
      title: Text(context.l10n.developerMode),
      delegate: NextDelegate(
        title: context.l10n.developerMode,
        builder: (_) => const DeveloperView(),
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon(this.icon) : child = null;
  const _SettingsIcon.child(this.child) : icon = null;
  final IconData? icon;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return SectionIcon.child(child ?? Icon(icon));
  }
}
