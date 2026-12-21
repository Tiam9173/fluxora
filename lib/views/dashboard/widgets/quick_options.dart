import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/network.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TUNButton extends StatelessWidget {
  const TUNButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        onTap: () {
          showSheet(
            context: context,
            builder: (_, type) {
              return AdaptiveSheetScaffold(
                type: type,
                body: generateListView(
                  generateSection(
                    items: [
                      if (system.isDesktop) const TUNItem(),
                      if (system.isMacOS || system.isLinux)
                        const AutoSetSystemDnsItem(),
                      if (!system.isAndroid) const StrictRouteItem(),
                      const IcmpForwardingItem(),
                      const TunStackItem(),
                    ],
                  ),
                ),
                title: context.l10n.tun,
              );
            },
          );
        },
        info: Info(label: context.l10n.tun, iconData: Icons.stacked_line_chart),
        child: Container(
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: TooltipText(
                  text: Text(
                    context.l10n.options,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FluxoraTypography.label.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Consumer(
                builder: (_, ref, _) {
                  final enable = ref.watch(
                    patchClashConfigProvider.select(
                      (state) => state.tun.enable,
                    ),
                  );

                  return Switch(
                    value: enable,
                    onChanged: (value) {
                      ref
                          .read(patchClashConfigProvider.notifier)
                          .updateState(
                            (state) => state.copyWith.tun(enable: value),
                          );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SystemProxyButton extends StatelessWidget {
  const SystemProxyButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        onTap: () {
          showSheet(
            context: context,
            builder: (_, type) {
              return AdaptiveSheetScaffold(
                type: type,
                body: generateListView(
                  generateSection(
                    items: [
                      const SystemProxyItem(),
                      if (system.canSetSystemProxy) const BypassDomainItem(),
                    ],
                  ),
                ),
                title: context.l10n.systemProxy,
              );
            },
          );
        },
        info: Info(label: context.l10n.systemProxy, iconData: Icons.shuffle),
        child: Container(
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: TooltipText(
                  text: Text(
                    context.l10n.options,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FluxoraTypography.label.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Consumer(
                builder: (_, ref, _) {
                  final systemProxy = ref.watch(
                    networkSettingProvider.select((state) => state.systemProxy),
                  );

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // P2.5-B (CF-3): the SAME actual-state source as the
                      // Network settings page. Compact mode only surfaces
                      // mismatch / unknown so the fixed-height card never grows.
                      if (!system.canSetSystemProxy)
                        Tooltip(
                          message: context.l10n.quickControlProxyUnavailable,
                          child: const Icon(Icons.info_outline, size: 16),
                        )
                      else if (ref.watch(
                        runTimeProvider.select((v) => v == null),
                      ))
                        Tooltip(
                          message: context.l10n.controlNextStart,
                          child: const Icon(Icons.schedule, size: 16),
                        )
                      else
                        const SystemProxyStatusLine(compact: true),
                      Switch(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        value: system.canSetSystemProxy && systemProxy,
                        onChanged: !system.canSetSystemProxy
                            ? null
                            : (value) {
                                // Route through the controller so the OS readback
                                // always runs (never write the provider directly).
                                unawaited(
                                  globalState.appController.setSystemProxy(
                                    value,
                                  ),
                                );
                              },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VpnButton extends StatelessWidget {
  const VpnButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        onTap: () {
          showSheet(
            context: context,
            builder: (_, type) {
              return AdaptiveSheetScaffold(
                type: type,
                body: generateListView(
                  generateSection(
                    items: [
                      const VPNItem(),
                      if (!system.isAndroid) const StrictRouteItem(),
                      const IcmpForwardingItem(),
                      const TunStackItem(),
                    ],
                  ),
                ),
                title: 'VPN',
              );
            },
          );
        },
        info: Info(label: 'VPN', iconData: Icons.stacked_line_chart),
        child: Container(
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: TooltipText(
                  text: Text(
                    context.l10n.options,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FluxoraTypography.label.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Consumer(
                builder: (_, ref, _) {
                  final enable = ref.watch(
                    vpnSettingProvider.select((state) => state.enable),
                  );
                  return Switch(
                    value: enable,
                    onChanged: (value) {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(enable: value),
                          );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
