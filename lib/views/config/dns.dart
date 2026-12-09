import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read-only system state. Empty means no named provider, not necessarily off.
class AndroidPrivateDnsItem extends StatefulWidget {
  const AndroidPrivateDnsItem({super.key});

  @override
  State<AndroidPrivateDnsItem> createState() => _AndroidPrivateDnsItemState();
}

class _AndroidPrivateDnsItemState extends State<AndroidPrivateDnsItem>
    with WidgetsBindingObserver {
  Future<String?>? _provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (system.isAndroid) _provider = utils.getAndroidPrivateDnsServerName();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _refresh() {
    if (!system.isAndroid) return;
    setState(() {
      _provider = utils.getAndroidPrivateDnsServerName();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (!system.isAndroid) return const SizedBox.shrink();
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    return FutureBuilder<String?>(
      future: _provider,
      builder: (context, snapshot) {
        final host = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;
        final message = loading
            ? (zh ? '正在读取系统设置…' : 'Reading system settings…')
            : host == null
            ? (zh
                  ? '暂时无法读取。检查网络后点击重试。'
                  : 'Unavailable. Check the network and tap to retry.')
            : host.isEmpty
            ? (zh
                  ? '未指定提供商，使用当前配置的 DNS。系统自动模式仍由 Android 管理。'
                  : 'No named provider. Uses profile DNS; Android manages automatic mode.')
            : (zh
                  ? '$host\n应用解析使用此提供商，不启用备用 DNS。仅提供商地址通过当前网络解析；订阅、脚本和 WARP 的其他 DNS 暂停生效，原配置保留。局域网域名可能不可用。此处不表示系统 DoT 已验证。'
                  : '$host\nApp queries use this provider without fallback. Only its address uses network DNS. Other profile, script and WARP DNS settings are temporarily suspended and preserved. LAN names may be unavailable. System DoT validation is not confirmed here.');
        return ListItem(
          leading: const Icon(Icons.dns_rounded),
          title: Text(zh ? 'Android 私人 DNS' : 'Android Private DNS'),
          subtitle: Text(message),
          onTap: loading ? null : _refresh,
        );
      },
    );
  }
}

class OverrideItem extends ConsumerWidget {
  const OverrideItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final override = ref.watch(overrideDnsProvider);
    return ListItem.switchItem(
      title: Text(appLocalizations.overrideDns),
      subtitle: Text(appLocalizations.overrideDnsDesc),
      delegate: SwitchDelegate(
        value: override,
        onChanged: (bool value) async {
          ref.read(overrideDnsProvider.notifier).value = value;
        },
      ),
    );
  }
}

class StatusItem extends ConsumerWidget {
  const StatusItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enable = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.enable),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.status),
      subtitle: Text(appLocalizations.statusDesc),
      delegate: SwitchDelegate(
        value: enable,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(enable: value));
        },
      ),
    );
  }
}

class ListenItem extends ConsumerWidget {
  const ListenItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final listen = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.listen),
    );
    return ListItem.input(
      title: Text(appLocalizations.listen),
      subtitle: Text(listen),
      delegate: InputDelegate(
        title: appLocalizations.listen,
        value: listen,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.listen);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(listen: value));
        },
      ),
    );
  }
}

class PreferH3Item extends ConsumerWidget {
  const PreferH3Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final preferH3 = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.preferH3),
    );
    return ListItem.switchItem(
      title: const Text('PreferH3'),
      subtitle: Text(appLocalizations.preferH3Desc),
      delegate: SwitchDelegate(
        value: preferH3,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(preferH3: value));
        },
      ),
    );
  }
}

class IPv6Item extends ConsumerWidget {
  const IPv6Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final ipv6 = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.ipv6),
    );
    return ListItem.switchItem(
      title: const Text('IPv6'),
      delegate: SwitchDelegate(
        value: ipv6,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(ipv6: value));
        },
      ),
    );
  }
}

class RespectRulesItem extends ConsumerWidget {
  const RespectRulesItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final respectRules = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.respectRules),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.respectRules),
      subtitle: Text(appLocalizations.respectRulesDesc),
      delegate: SwitchDelegate(
        value: respectRules,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(respectRules: value));
        },
      ),
    );
  }
}

class DnsModeItem extends ConsumerWidget {
  const DnsModeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enhancedMode = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.enhancedMode),
    );
    return ListItem<DnsMode>.options(
      title: Text(appLocalizations.dnsMode),
      subtitle: Text(enhancedMode.name),
      delegate: OptionsDelegate(
        title: appLocalizations.dnsMode,
        options: DnsMode.values,
        onChanged: (value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(enhancedMode: value));
        },
        textBuilder: (dnsMode) => dnsMode.name,
        value: enhancedMode,
      ),
    );
  }
}

class FakeIpRangeItem extends ConsumerWidget {
  const FakeIpRangeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpRange = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpRange),
    );
    return ListItem.input(
      title: Text(appLocalizations.fakeipRange),
      subtitle: Text(fakeIpRange),
      delegate: InputDelegate(
        title: appLocalizations.fakeipRange,
        value: fakeIpRange,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.fakeipRange);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpRange: value));
        },
      ),
    );
  }
}

class FakeIpRangeV6Item extends ConsumerWidget {
  const FakeIpRangeV6Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final (dns, ipv6) = ref.watch(
      patchClashConfigProvider.select((state) => (state.dns, state.ipv6)),
    );
    final fakeIpRangeV6 = dns.fakeIpRangeV6;
    final displaySubtitle = fakeIpRangeV6.isNotEmpty
        ? fakeIpRangeV6
        : dns.effectiveFakeIpRangeV6(ipv6Enabled: ipv6);

    return ListItem.input(
      title: Text(appLocalizations.fakeipRangeV6),
      subtitle: Text(displaySubtitle),
      delegate: InputDelegate(
        title: appLocalizations.fakeipRangeV6,
        value: displaySubtitle,
        validator: (value) {
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          if (value == displaySubtitle && fakeIpRangeV6.isEmpty) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpRangeV6: value));
        },
      ),
    );
  }
}

class FakeIpFilterModeItem extends ConsumerWidget {
  const FakeIpFilterModeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpFilterMode = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpFilterMode),
    );

    return ListItem<FilterMode>.options(
      title: Text(appLocalizations.fakeIpFilterMode),
      delegate: OptionsDelegate(
        title: appLocalizations.fakeIpFilterMode,
        // Show only blacklist and whitelist, remove rule mode
        options: const [FilterMode.blacklist, FilterMode.whitelist],
        onChanged: (value) {
          if (value == null) {
            return;
          }

          // Switch mode directly, no default value
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(fakeIpFilterMode: value),
              );
        },
        textBuilder: (filterMode) {
          return switch (filterMode) {
            FilterMode.blacklist => appLocalizations.blacklist,
            FilterMode.whitelist => appLocalizations.whitelist,
            FilterMode.rule => appLocalizations.rule, // Keep for config reading
          };
        },
        value: fakeIpFilterMode,
      ),
    );
  }
}

class FakeIpFilterItem extends StatelessWidget {
  const FakeIpFilterItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.fakeipFilter),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.fakeipFilter,
        widget: Consumer(
          builder: (_, ref, _) {
            final fakeIpFilter = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fakeIpFilter,
              ),
            );

            // Use ListInputPage (list form)
            // Note: rule mode UI no longer supported, all modes use simple list
            return ListInputPage(
              title: appLocalizations.fakeipFilter,
              items: fakeIpFilter,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) =>
                          state.copyWith.dns(fakeIpFilter: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class FakeIpTtlItem extends ConsumerWidget {
  const FakeIpTtlItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpTtl = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpTtl),
    );
    return ListItem.input(
      title: Text(appLocalizations.fakeipTtl),
      subtitle: Text(fakeIpTtl.toString()),
      delegate: InputDelegate(
        title: appLocalizations.fakeipTtl,
        value: fakeIpTtl.toString(),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.fakeipTtl);
          }
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return appLocalizations.numberTip(appLocalizations.fakeipTtl);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpTtl: intValue));
        },
      ),
    );
  }
}

class DefaultNameserverItem extends StatelessWidget {
  const DefaultNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.defaultNameserver),
      subtitle: Text(appLocalizations.defaultNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.defaultNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final defaultNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.defaultNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.defaultNameserver,
              items: defaultNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        defaultNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class NameserverItem extends StatelessWidget {
  const NameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.nameserver),
      subtitle: Text(appLocalizations.nameserverDesc),
      delegate: NextDelegate(
        title: appLocalizations.nameserver,
        blur: false,
        widget: Consumer(
          builder: (_, ref, _) {
            final nameserver = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.nameserver),
            );
            return ListInputPage(
              title: appLocalizations.nameserver,
              items: nameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) =>
                          state.copyWith.dns(nameserver: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class CacheAlgorithmItem extends ConsumerWidget {
  const CacheAlgorithmItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final cacheAlgorithm = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.cacheAlgorithm),
    );
    return ListItem<CacheAlgorithm>.options(
      title: Text(appLocalizations.cacheAlgorithm),
      subtitle: Text(cacheAlgorithm.name),
      delegate: OptionsDelegate(
        title: appLocalizations.cacheAlgorithm,
        options: CacheAlgorithm.values,
        onChanged: (value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(cacheAlgorithm: value),
              );
        },
        textBuilder: (algorithm) => algorithm.name,
        value: cacheAlgorithm,
      ),
    );
  }
}

class UseHostsItem extends ConsumerWidget {
  const UseHostsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final useHosts = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.useHosts),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.useHosts),
      delegate: SwitchDelegate(
        value: useHosts,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(useHosts: value));
        },
      ),
    );
  }
}

class UseSystemHostsItem extends ConsumerWidget {
  const UseSystemHostsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final useSystemHosts = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.useSystemHosts),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.useSystemHosts),
      delegate: SwitchDelegate(
        value: useSystemHosts,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(useSystemHosts: value),
              );
        },
      ),
    );
  }
}

class NameserverPolicyItem extends StatelessWidget {
  const NameserverPolicyItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.nameserverPolicy),
      subtitle: Text(appLocalizations.nameserverPolicyDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.nameserverPolicy,
        widget: Consumer(
          builder: (_, ref, _) {
            final nameserverPolicy = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.nameserverPolicy,
              ),
            );
            return MapInputPage(
              title: appLocalizations.nameserverPolicy,
              map: nameserverPolicy,
              titleBuilder: (item) => Text(item.key),
              subtitleBuilder: (item) => Text(item.value),
              onChange: (value) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(nameserverPolicy: value),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class ProxyServerNameserverItem extends StatelessWidget {
  const ProxyServerNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.proxyNameserver),
      subtitle: Text(appLocalizations.proxyNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.proxyNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final proxyServerNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.proxyServerNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.proxyNameserver,
              items: proxyServerNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        proxyServerNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DirectNameserverItem extends StatelessWidget {
  const DirectNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.directNameserver),
      subtitle: Text(appLocalizations.directNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.directNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final directNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.directNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.directNameserver,
              items: directNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        directNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DirectNameserverFollowPolicyItem extends ConsumerWidget {
  const DirectNameserverFollowPolicyItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final directNameserver = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.directNameserver),
    );
    final directNameserverFollowPolicy = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.directNameserverFollowPolicy,
      ),
    );

    // Show only if user set direct nameserver
    if (directNameserver.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListItem.switchItem(
      title: Text(appLocalizations.directNameserverFollowPolicy),
      delegate: SwitchDelegate(
        value: directNameserverFollowPolicy,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) =>
                    state.copyWith.dns(directNameserverFollowPolicy: value),
              );
        },
      ),
    );
  }
}

class FallbackItem extends StatelessWidget {
  const FallbackItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.fallback),
      subtitle: Text(appLocalizations.fallbackDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.fallback,
        widget: Consumer(
          builder: (_, ref, _) {
            final fallback = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.fallback),
            );
            return ListInputPage(
              title: appLocalizations.fallback,
              items: fallback,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(fallback: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class GeoipItem extends ConsumerWidget {
  const GeoipItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final geoip = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.fallbackFilter.geoip,
      ),
    );
    return ListItem.switchItem(
      title: const Text('Geoip'),
      delegate: SwitchDelegate(
        value: geoip,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns.fallbackFilter(geoip: value),
              );
        },
      ),
    );
  }
}

class GeoipCodeItem extends ConsumerWidget {
  const GeoipCodeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final geoipCode = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.fallbackFilter.geoipCode,
      ),
    );
    return ListItem.input(
      title: Text(appLocalizations.geoipCode),
      subtitle: Text(geoipCode),
      delegate: InputDelegate(
        title: appLocalizations.geoipCode,
        value: geoipCode,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.geoipCode);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns.fallbackFilter(geoipCode: value),
              );
        },
      ),
    );
  }
}

class FallbackConcurrentItem extends ConsumerWidget {
  const FallbackConcurrentItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallbackLazyQuery = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fallbackLazyQuery),
    );
    final value = !fallbackLazyQuery;
    return ListItem.switchItem(
      title: Text(appLocalizations.fallbackConcurrent),
      subtitle: Text(appLocalizations.fallbackConcurrentDesc),
      delegate: SwitchDelegate(
        value: value,
        onChanged: (bool newValue) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(fallbackLazyQuery: !newValue),
              );
        },
      ),
    );
  }
}

class IpcidrItem extends StatelessWidget {
  const IpcidrItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.ipcidr),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.ipcidr,
        widget: Consumer(
          builder: (_, ref, _) {
            final ipcidr = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fallbackFilter.ipcidr,
              ),
            );
            return ListInputPage(
              title: appLocalizations.ipcidr,
              items: ipcidr,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns.fallbackFilter(
                        ipcidr: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DomainItem extends StatelessWidget {
  const DomainItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.domainName),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.domainName,
        widget: Consumer(
          builder: (_, ref, _) {
            final domain = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fallbackFilter.domain,
              ),
            );
            return ListInputPage(
              title: appLocalizations.domainName,
              items: domain,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns.fallbackFilter(
                        domain: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

final dnsItems = <Widget>[
  if (system.isAndroid)
    ...generateSection(items: const [AndroidPrivateDnsItem()]),
  ...generateSection(items: const [OverrideItem()]),
  ...generateSection(
    title: appLocalizations.options,
    items: const [
      StatusItem(),
      ListenItem(),
      CacheAlgorithmItem(),
      UseHostsItem(),
      UseSystemHostsItem(),
      IPv6Item(),
      RespectRulesItem(),
      PreferH3Item(),
      DnsModeItem(),
      FakeIpRangeItem(),
      FakeIpRangeV6Item(),
      FakeIpFilterModeItem(),
      FakeIpFilterItem(),
      FakeIpTtlItem(),
      DefaultNameserverItem(),
      NameserverPolicyItem(),
      NameserverItem(),
      FallbackItem(),
      ProxyServerNameserverItem(),
      DirectNameserverItem(),
      DirectNameserverFollowPolicyItem(),
    ],
  ),
  ...generateSection(
    title: appLocalizations.fallbackFilter,
    items: const [
      GeoipItem(),
      GeoipCodeItem(),
      FallbackConcurrentItem(),
      IpcidrItem(),
      DomainItem(),
    ],
  ),
];

class DnsListView extends ConsumerWidget {
  const DnsListView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return generateListView(dnsItems);
  }
}
