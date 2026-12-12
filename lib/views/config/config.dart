import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/clash_config.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/dns.dart';
import 'package:fluxora/views/config/config_icon.dart';
import 'package:fluxora/views/config/general.dart';
import 'package:fluxora/views/config/network.dart';
import 'package:fluxora/views/config/ntp.dart';
import 'package:fluxora/views/config/sniffer.dart';
import 'package:fluxora/views/config/tunnel.dart';
import 'package:fluxora/views/config/experimental.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConfigView extends StatefulWidget {
  const ConfigView({super.key});

  @override
  State<ConfigView> createState() => _ConfigViewState();
}

class _ConfigViewState extends State<ConfigView> {
  @override
  Widget build(BuildContext context) {
    List<Widget> items = [
      ListItem.next(
        title: Text(context.l10n.general),
        subtitle: Text(context.l10n.generalDesc),
        leading: CoreConfigIcon.general,
        delegate: NextDelegate(
          title: context.l10n.general,
          builder: (_) => const GeneralListView(),
          blur: false,
        ),
      ),
      ListItem.next(
        title: Text(context.l10n.network),
        subtitle: Text(context.l10n.networkDesc),
        leading: CoreConfigIcon.network,
        delegate: NextDelegate(
          title: context.l10n.network,
          blur: false,
          actions: [
            Consumer(
              builder: (_, ref, _) {
                return IconButton(
                  onPressed: () async {
                    final res = await globalState.showMessage(
                      title: context.l10n.reset,
                      message: TextSpan(text: context.l10n.resetTip),
                    );
                    if (res != true) {
                      return;
                    }
                    ref
                        .read(vpnSettingProvider.notifier)
                        .updateState(
                          (state) => defaultVpnProps.copyWith(
                            accessControl: state.accessControl,
                            enable: state.enable,
                            systemProxy: state.systemProxy,
                          ),
                        );
                    ref
                        .read(patchClashConfigProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(
                            tun: defaultTun.copyWith(enable: state.tun.enable),
                          ),
                        );
                  },
                  tooltip: context.l10n.reset,
                  icon: const Icon(Icons.replay),
                );
              },
            ),
          ],
          builder: (_) => const NetworkListView(),
        ),
      ),
      ListItem.next(
        title: const Text('DNS'),
        subtitle: Text(context.l10n.dnsDesc),
        leading: CoreConfigIcon.dns,
        delegate: NextDelegate(
          title: 'DNS',
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: FluxoraActionCapsule(
                children: [
                  Consumer(
                    builder: (_, ref, _) {
                      return IconButton(
                        onPressed: () async {
                          final res = await globalState.showMessage(
                            title: context.l10n.reset,
                            message: TextSpan(text: context.l10n.resetTip),
                          );
                          if (res != true) {
                            return;
                          }
                          ref
                              .read(patchClashConfigProvider.notifier)
                              .updateState(
                                (state) => state.copyWith(dns: defaultDns),
                              );
                        },
                        tooltip: context.l10n.reset,
                        icon: const Icon(Icons.replay),
                      );
                    },
                  ),
                  const DnsConfigEditorButton(),
                ],
              ),
            ),
          ],
          builder: (_) => const DnsListView(),
          blur: false,
        ),
      ),
      ListItem.next(
        title: const Text('NTP'),
        subtitle: Text(context.l10n.ntpDesc),
        leading: CoreConfigIcon.ntp,
        delegate: NextDelegate(
          title: 'NTP',
          actions: [
            Consumer(
              builder: (_, ref, _) {
                return IconButton(
                  onPressed: () async {
                    final res = await globalState.showMessage(
                      title: context.l10n.reset,
                      message: TextSpan(text: context.l10n.resetTip),
                    );
                    if (res != true) {
                      return;
                    }
                    ref
                        .read(patchClashConfigProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(ntp: defaultNtp),
                        );
                  },
                  tooltip: context.l10n.reset,
                  icon: const Icon(Icons.replay),
                );
              },
            ),
          ],
          builder: (_) => const NtpListView(),
          blur: false,
        ),
      ),
      ListItem.next(
        title: const Text('Hosts'),
        subtitle: Text(context.l10n.hostsDesc),
        leading: CoreConfigIcon.hosts,
        delegate: NextDelegate(
          blur: false,
          title: 'Hosts',
          builder: (_) => Consumer(
            builder: (_, ref, _) {
              final hosts = ref.watch(
                patchClashConfigProvider.select((state) => state.hosts),
              );
              final storeFix = ref.watch(
                vpnSettingProvider.select((state) => state.storeFix),
              );
              final networkFix = ref.watch(
                vpnSettingProvider.select((state) => state.networkFix),
              );
              return MapInputPage(
                title: 'Hosts',
                map: hosts,
                titleBuilder: (item) => Text(item.key),
                subtitleBuilder: (item) => Text(item.value),
                canDelete: (item) =>
                    !(storeFix && item.key == 'services.googleapis.cn') &&
                    !(networkFix && item.key == 'dns.msftncsi.com'),
                onChange: (value) {
                  ref
                      .read(patchClashConfigProvider.notifier)
                      .updateState((state) => state.copyWith(hosts: value));
                },
              );
            },
          ),
        ),
      ),
      ListItem.next(
        title: Text(context.l10n.sniffer),
        subtitle: Text(context.l10n.snifferDesc),
        leading: CoreConfigIcon.sniffer,
        delegate: NextDelegate(
          title: context.l10n.sniffer,
          actions: [
            Consumer(
              builder: (_, ref, _) {
                return IconButton(
                  onPressed: () async {
                    final res = await globalState.showMessage(
                      title: context.l10n.reset,
                      message: TextSpan(text: context.l10n.resetTip),
                    );
                    if (res != true) {
                      return;
                    }
                    ref
                        .read(patchClashConfigProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(sniffer: defaultSniffer),
                        );
                  },
                  tooltip: context.l10n.reset,
                  icon: const Icon(Icons.replay),
                );
              },
            ),
          ],
          builder: (_) => const SnifferListView(),
          blur: false,
        ),
      ),
      ListItem.next(
        title: Text(context.l10n.tunnel),
        subtitle: Text(context.l10n.tunnelDesc),
        leading: CoreConfigIcon.tunnel,
        delegate: NextDelegate(
          title: context.l10n.tunnel,
          actions: [
            Consumer(
              builder: (_, ref, _) {
                return IconButton(
                  onPressed: () async {
                    final res = await globalState.showMessage(
                      title: context.l10n.reset,
                      message: TextSpan(text: context.l10n.resetTip),
                    );
                    if (res != true) {
                      return;
                    }
                    ref
                        .read(patchClashConfigProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(tunnels: defaultTunnel),
                        );
                  },
                  tooltip: context.l10n.reset,
                  icon: const Icon(Icons.replay),
                );
              },
            ),
          ],
          builder: (_) => const TunnelListView(),
          blur: false,
        ),
      ),
      ListItem.next(
        title: Text(context.l10n.experimental),
        subtitle: Text(context.l10n.experimentalDesc),
        leading: CoreConfigIcon.experimental,
        delegate: NextDelegate(
          title: context.l10n.experimental,
          actions: [
            Consumer(
              builder: (_, ref, _) {
                return IconButton(
                  onPressed: () async {
                    final res = await globalState.showMessage(
                      title: context.l10n.reset,
                      message: TextSpan(text: context.l10n.resetTip),
                    );
                    if (res != true) {
                      return;
                    }
                    ref
                        .read(patchClashConfigProvider.notifier)
                        .updateState(
                          (state) =>
                              state.copyWith(experimental: defaultExperimental),
                        );
                  },
                  tooltip: context.l10n.reset,
                  icon: const Icon(Icons.replay),
                );
              },
            ),
          ],
          builder: (_) => const ExperimentalListView(),
          blur: false,
        ),
      ),
    ];

    return generateListView([
      ...generateSection(
        title: context.l10n.uiConnectionBasics,
        items: items.sublist(0, 2),
      ),
      ...generateSection(
        title: context.l10n.uiResolutionInspection,
        items: items.sublist(2, 5),
      ),
      ...generateSection(
        title: context.l10n.uiAdvancedCapabilities,
        items: items.sublist(5),
      ),
    ]);
  }
}
