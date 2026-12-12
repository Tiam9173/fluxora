import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/dns_config_document.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DnsConfigEditorButton extends ConsumerWidget {
  const DnsConfigEditorButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      key: const ValueKey('dns-config-editor'),
      icon: const Icon(Icons.code_rounded),
      tooltip: context.l10n.dnsConfigEditor,
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      onPressed: () async {
        final expected = ref.read(patchClashConfigProvider).dns;
        final content = await encodeYamlTask({'dns': expected.toCoreJson()});
        if (!context.mounted) return;
        await BaseNavigator.push<void>(
          context,
          DnsConfigEditorPage(initialDns: expected, content: content),
        );
      },
    );
  }
}

class DnsConfigEditorPage extends StatefulWidget {
  const DnsConfigEditorPage({
    super.key,
    required this.initialDns,
    required this.content,
  });
  final Dns initialDns;
  final String content;

  @override
  State<DnsConfigEditorPage> createState() => _DnsConfigEditorPageState();
}

class _DnsConfigEditorPageState extends State<DnsConfigEditorPage> {
  bool _saving = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) => EditorPage(
    title: context.l10n.dnsConfigEditor,
    supportFileImport: true,
    content: widget.content,
    onSave: (editorContext, title, content) async {
      if (_saving) return;
      _saving = true;
      try {
        final dns = parseDnsConfigDocument(content);
        final applied = await globalState.appController.saveDnsOverride(
          dns,
          expected: widget.initialDns,
        );
        _saved = true;
        if (!editorContext.mounted) return;
        globalState.showNotifier(
          applied
              ? editorContext.l10n.dnsConfigApplied
              : editorContext.l10n.dnsConfigSaved,
        );
        Navigator.of(editorContext).pop();
      } catch (error) {
        if (!editorContext.mounted) return;
        await globalState.showMessage(
          title: editorContext.l10n.checkError,
          message: TextSpan(
            text: error is DnsConfigDocumentException
                ? editorContext.l10n.dnsConfigInvalidField(error.field)
                : redactDiagnosticText(error.formatError),
          ),
          cancelable: false,
        );
      } finally {
        _saving = false;
      }
    },
    onPop: (context, title, content) async {
      if (_saved) return true;
      if (_saving) return false;
      return content == widget.content ||
          await globalState.showMessage(
                message: TextSpan(text: context.l10n.dnsConfigDiscard),
              ) ==
              true;
    },
  );
}

class OverrideItem extends ConsumerWidget {
  const OverrideItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final override = ref.watch(overrideDnsProvider);
    return ListItem.switchItem(
      title: Text(context.l10n.overrideDns),
      subtitle: Text(context.l10n.overrideDnsDesc),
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
      title: Text(context.l10n.status),
      subtitle: Text(context.l10n.statusDesc),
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
      title: Text(context.l10n.listen),
      subtitle: Text(listen),
      delegate: InputDelegate(
        title: context.l10n.listen,
        value: listen,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return context.l10n.emptyTip(context.l10n.listen);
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
      subtitle: Text(context.l10n.preferH3Desc),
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
      title: Text(context.l10n.respectRules),
      subtitle: Text(context.l10n.respectRulesDesc),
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
      title: Text(context.l10n.dnsMode),
      subtitle: Text(enhancedMode.name),
      delegate: OptionsDelegate(
        title: context.l10n.dnsMode,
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
      title: Text(context.l10n.fakeipRange),
      subtitle: Text(fakeIpRange),
      delegate: InputDelegate(
        title: context.l10n.fakeipRange,
        value: fakeIpRange,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return context.l10n.emptyTip(context.l10n.fakeipRange);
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
      title: Text(context.l10n.fakeipRangeV6),
      subtitle: Text(displaySubtitle),
      delegate: InputDelegate(
        title: context.l10n.fakeipRangeV6,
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
      title: Text(context.l10n.fakeIpFilterMode),
      delegate: OptionsDelegate(
        title: context.l10n.fakeIpFilterMode,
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
            FilterMode.blacklist => context.l10n.blacklist,
            FilterMode.whitelist => context.l10n.whitelist,
            FilterMode.rule => context.l10n.rule, // Keep for config reading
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
      title: Text(context.l10n.fakeipFilter),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.fakeipFilter,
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
              title: context.l10n.fakeipFilter,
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
      title: Text(context.l10n.fakeipTtl),
      subtitle: Text(fakeIpTtl.toString()),
      delegate: InputDelegate(
        title: context.l10n.fakeipTtl,
        value: fakeIpTtl.toString(),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return context.l10n.emptyTip(context.l10n.fakeipTtl);
          }
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return context.l10n.numberTip(context.l10n.fakeipTtl);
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
      title: Text(context.l10n.defaultNameserver),
      subtitle: Text(context.l10n.defaultNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.defaultNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final defaultNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.defaultNameserver,
              ),
            );
            return ListInputPage(
              title: context.l10n.defaultNameserver,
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
      title: Text(context.l10n.nameserver),
      subtitle: Text(context.l10n.nameserverDesc),
      delegate: NextDelegate(
        title: context.l10n.nameserver,
        blur: false,
        widget: Consumer(
          builder: (_, ref, _) {
            final nameserver = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.nameserver),
            );
            return ListInputPage(
              title: context.l10n.nameserver,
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
      title: Text(context.l10n.cacheAlgorithm),
      subtitle: Text(cacheAlgorithm.name),
      delegate: OptionsDelegate(
        title: context.l10n.cacheAlgorithm,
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
      title: Text(context.l10n.useHosts),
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
      title: Text(context.l10n.useSystemHosts),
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
      title: Text(context.l10n.nameserverPolicy),
      subtitle: Text(context.l10n.nameserverPolicyDesc),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.nameserverPolicy,
        widget: Consumer(
          builder: (_, ref, _) {
            final dns = ref.watch(
              patchClashConfigProvider.select((state) => state.dns),
            );
            return MapInputPage(
              title: context.l10n.nameserverPolicy,
              map: dnsPolicyFormValues(dns),
              titleBuilder: (item) => Text(item.key),
              subtitleBuilder: (item) => Text(item.value),
              onChange: (value) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        nameserverPolicy: updateDnsPolicyFromForm(
                          state.dns,
                          value,
                        ),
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

class ProxyServerNameserverItem extends StatelessWidget {
  const ProxyServerNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(context.l10n.proxyNameserver),
      subtitle: Text(context.l10n.proxyNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.proxyNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final proxyServerNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.proxyServerNameserver,
              ),
            );
            return ListInputPage(
              title: context.l10n.proxyNameserver,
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
      title: Text(context.l10n.directNameserver),
      subtitle: Text(context.l10n.directNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.directNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final directNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.directNameserver,
              ),
            );
            return ListInputPage(
              title: context.l10n.directNameserver,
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
      title: Text(context.l10n.directNameserverFollowPolicy),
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
      title: Text(context.l10n.fallback),
      subtitle: Text(context.l10n.fallbackDesc),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.fallback,
        widget: Consumer(
          builder: (_, ref, _) {
            final fallback = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.fallback),
            );
            return ListInputPage(
              title: context.l10n.fallback,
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
      title: Text(context.l10n.geoipCode),
      subtitle: Text(geoipCode),
      delegate: InputDelegate(
        title: context.l10n.geoipCode,
        value: geoipCode,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return context.l10n.emptyTip(context.l10n.geoipCode);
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
      title: Text(context.l10n.fallbackConcurrent),
      subtitle: Text(context.l10n.fallbackConcurrentDesc),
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
      title: Text(context.l10n.ipcidr),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.ipcidr,
        widget: Consumer(
          builder: (_, ref, _) {
            final ipcidr = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fallbackFilter.ipcidr,
              ),
            );
            return ListInputPage(
              title: context.l10n.ipcidr,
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
      title: Text(context.l10n.domainName),
      delegate: NextDelegate(
        blur: false,
        title: context.l10n.domainName,
        widget: Consumer(
          builder: (_, ref, _) {
            final domain = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fallbackFilter.domain,
              ),
            );
            return ListInputPage(
              title: context.l10n.domainName,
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

List<Widget> _dnsItems(BuildContext context) => <Widget>[
  ...generateSection(items: const [OverrideItem()]),
  ...generateSection(
    title: context.l10n.options,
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
    title: context.l10n.fallbackFilter,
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
    return generateListView(_dnsItems(context));
  }
}
