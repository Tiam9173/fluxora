import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeveloperView extends ConsumerWidget {
  const DeveloperView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enable = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    final portFallbackNotice = ref.watch(
      vpnSettingProvider.select((state) => state.portFallbackNotice),
    );
    final items = [
      ...generateSection(
        items: [
          ListItem.switchItem(
            title: Text(context.l10n.developerMode),
            delegate: SwitchDelegate(
              value: enable,
              onChanged: (value) {
                ref
                    .read(appSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(developerMode: value),
                    );
              },
            ),
          ),
        ],
      ),
      ...generateSection(
        title: context.l10n.options,
        items: [
          // 端口避让本身是静默修好的行为，弹提示只在排查「LAN 分享地址连不上」
          // 时有用，所以放在开发者选项里、默认关。
          ListItem.switchItem(
            title: Text(context.l10n.portFallbackNoticeSwitch),
            subtitle: Text(context.l10n.portFallbackNoticeSwitchDesc),
            delegate: SwitchDelegate(
              value: portFallbackNotice,
              onChanged: (value) {
                ref
                    .read(vpnSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(portFallbackNotice: value),
                    );
              },
            ),
          ),
          ListItem(
            title: Text(context.l10n.messageTest),
            onTap: () {
              context.showNotifier(context.l10n.messageTestTip);
            },
          ),
          ListItem(
            title: Text(context.l10n.logsTest),
            onTap: () {
              for (int i = 0; i < 100; i++) {
                globalState.appController.addLog(
                  Log.app(
                    '[$i]${utils.generateRandomString(maxLength: 200, minLength: 20)}',
                  ),
                );
              }
            },
          ),
          ListItem(
            title: Text(context.l10n.clearData),
            onTap: () async {
              final res = await globalState.showMessage(
                title: context.l10n.clearDataTipTitle,
                message: TextSpan(text: context.l10n.clearDataTipDesc),
              );
              if (res != true) return;
              await globalState.appController.handleClear();
            },
          ),
        ],
      ),
    ];
    return generateListView(items);
  }
}
