import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/proxy_icon_sets.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'common.dart';

class ProxiesSetting extends StatelessWidget {
  const ProxiesSetting({super.key});

  IconData _getIconWithProxiesType(ProxiesType type) {
    return switch (type) {
      ProxiesType.tab => Icons.view_carousel_rounded,
      ProxiesType.list => Icons.view_list_rounded,
    };
  }

  IconData _getIconWithProxiesSortType(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => Icons.sort_rounded,
      ProxiesSortType.delay => Icons.network_ping_rounded,
      ProxiesSortType.name => Icons.sort_by_alpha_rounded,
    };
  }

  String _getStringProxiesSortType(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => appLocalizations.defaultText,
      ProxiesSortType.delay => appLocalizations.delay,
      ProxiesSortType.name => appLocalizations.name,
    };
  }

  String getTextForProxiesLayout(ProxiesLayout proxiesLayout) {
    return switch (proxiesLayout) {
      ProxiesLayout.tight => appLocalizations.tight,
      ProxiesLayout.standard => appLocalizations.standard,
      ProxiesLayout.loose => appLocalizations.loose,
    };
  }

  String _getTextWithProxiesIconStyle(ProxiesIconStyle style) {
    return switch (style) {
      ProxiesIconStyle.standard => appLocalizations.standard,
      ProxiesIconStyle.none => appLocalizations.noIcon,
      ProxiesIconStyle.icon => appLocalizations.onlyIcon,
    };
  }

  List<Widget> _buildStyleSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.style,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final proxiesType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.type),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesType.values)
                    SettingInfoCard(
                      Info(
                        label: Intl.message(item.name),
                        iconData: _getIconWithProxiesType(item),
                      ),
                      isSelected: proxiesType == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(
                                type: item,
                                hasCustomizedStyle: true,
                              );
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSortSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.sort,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final sortType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.sortType),
              );
              final delayDescending = ref.watch(delaySortDescendingProvider);
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesSortType.values)
                    SettingInfoCard(
                      Info(
                        label: _getStringProxiesSortType(item),
                        iconData: _getIconWithProxiesSortType(item),
                      ),
                      isSelected: sortType == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(sortType: item);
                            });
                        ref.read(sortNumProvider.notifier).add();
                      },
                    ),
                  // RC.7: the direction only means something for the delay sort,
                  // so it is shown only while that sort is active. Unknown /
                  // failed delays stay at the end in both directions.
                  if (sortType == ProxiesSortType.delay)
                    SettingInfoCard(
                      Info(
                        label: delayDescending
                            ? appLocalizations.descending
                            : appLocalizations.ascending,
                        iconData: delayDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                      ),
                      isSelected: true,
                      onPressed: () => ref
                          .read(delaySortDescendingProvider.notifier)
                          .toggle(),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSizeSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.size,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final cardType = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.cardType),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxyCardType.values)
                    SettingTextCard(
                      Intl.message(item.name),
                      isSelected: item == cardType,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(cardType: item);
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildLayoutSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.layout,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final layout = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.layout),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesLayout.values)
                    SettingTextCard(
                      getTextForProxiesLayout(item),
                      isSelected: item == layout,
                      onPressed: () {
                        ref
                            .watch(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(layout: item);
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildGroupStyleSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.iconStyle,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final iconStyle = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.iconStyle),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in ProxiesIconStyle.values)
                    SettingTextCard(
                      _getTextWithProxiesIconStyle(item),
                      isSelected: iconStyle == item,
                      onPressed: () {
                        ref
                            .read(proxiesStyleSettingProvider.notifier)
                            .updateState((state) {
                              return state.copyWith(
                                iconStyle: item,
                                hasCustomizedStyle: true,
                              );
                            });
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildIconSetSetting(BuildContext context) {
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final title = chinese ? '内置图标集' : 'Built-in icon sets';
    final servicesLabel = chinese ? '服务图标' : 'Service icons';
    final clearLabel = chinese ? '清空自定义图标' : 'Clear custom icons';
    bool sameMap(Map<String, String> a, Map<String, String> b) {
      if (a.length != b.length) return false;
      for (final entry in a.entries) {
        if (b[entry.key] != entry.value) return false;
      }
      return true;
    }

    return generateSection(
      plain: true,
      title: title,
      items: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Consumer(
            builder: (_, ref, _) {
              final iconMap = ref.watch(
                proxiesStyleSettingProvider.select((state) => state.iconMap),
              );
              return Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  SettingTextCard(
                    servicesLabel,
                    isSelected: sameMap(iconMap, ProxyIconSets.services),
                    onPressed: () {
                      ref
                          .read(proxiesStyleSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(
                              iconStyle: ProxiesIconStyle.standard,
                              iconMap: ProxyIconSets.services,
                              hasCustomizedStyle: true,
                            ),
                          );
                    },
                  ),
                  SettingTextCard(
                    clearLabel,
                    isSelected: iconMap.isEmpty,
                    onPressed: () {
                      ref
                          .read(proxiesStyleSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(
                              iconMap: const {},
                              hasCustomizedStyle: true,
                            ),
                          );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Consumer(
              builder: (context, ref, _) {
                final style = ref.watch(proxiesStyleSettingProvider);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localizations.localeOf(context).languageCode == 'zh'
                          ? '卡片预览'
                          : 'Card preview',
                      style: context.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = utils.getProxiesColumns(
                          constraints.maxWidth + 32,
                          style.layout,
                        );
                        return Row(
                          key: const ValueKey('proxy-card-preview'),
                          children: [
                            for (var index = 0; index < columns; index++) ...[
                              if (index > 0) const SizedBox(width: 8),
                              Expanded(
                                child: SizedBox(
                                  height: getItemHeight(style.cardType),
                                  child: FluxoraProxyTile(
                                    name:
                                        Localizations.localeOf(
                                              context,
                                            ).languageCode ==
                                            'zh'
                                        ? '节点名称 · 0${index + 1}'
                                        : 'Node · 0${index + 1}',
                                    protocol: 'VLESS',
                                    compact: true,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    selected: index == 0,
                                    nameMaxLines:
                                        style.cardType == ProxyCardType.min
                                        ? 1
                                        : 2,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          ..._buildStyleSetting(),
          ..._buildSortSetting(),
          ..._buildLayoutSetting(),
          ..._buildSizeSetting(),
          Consumer(
            builder: (_, ref, child) {
              final isList = ref.watch(
                proxiesStyleSettingProvider.select(
                  (state) => state.type == ProxiesType.list,
                ),
              );
              if (isList) {
                return child!;
              }
              return Container();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [..._buildGroupStyleSetting()],
            ),
          ),
          Consumer(
            builder: (_, ref, child) {
              final isList = ref.watch(
                proxiesStyleSettingProvider.select(
                  (state) => state.type == ProxiesType.list,
                ),
              );
              return isList ? child! : const SizedBox.shrink();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [..._buildIconSetSetting(context)],
            ),
          ),
          // One tap back to the default style. An imported backup can carry a
          // style the user does not recognise (the minimal grid reads as a
          // broken page), and hunting the individual switches is the wrong kind
          // of work. Custom icons are user content, so they survive the reset.
          Consumer(
            builder: (context, ref, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: generateSection(
                  plain: true,
                  title: appLocalizations.reset,
                  items: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          icon: const Icon(Icons.restart_alt_rounded, size: 18),
                          label: Text(appLocalizations.reset),
                          onPressed: () async {
                            final res = await globalState.showMessage(
                              message: TextSpan(
                                text: appLocalizations.resetTip,
                              ),
                            );
                            if (res != true) return;
                            final iconMap =
                                globalState.config.proxiesStyle.iconMap;
                            ref
                                .read(proxiesStyleSettingProvider.notifier)
                                .updateState(
                                  (state) => defaultProxiesStyle.copyWith(
                                    iconMap: iconMap,
                                  ),
                                );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
