import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OverrideExperimentalItem extends ConsumerWidget {
  const OverrideExperimentalItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final override = ref.watch(overrideExperimentalProvider);
    return ListItem.switchItem(
      title: Text(context.l10n.overrideExperimental),
      subtitle: Text(context.l10n.overrideExperimentalDesc),
      delegate: SwitchDelegate(
        value: override,
        onChanged: (bool value) async {
          ref.read(overrideExperimentalProvider.notifier).value = value;
        },
      ),
    );
  }
}

class QuicGoDisableGsoItem extends ConsumerWidget {
  const QuicGoDisableGsoItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final value = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.experimental.quicGoDisableGso,
      ),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.quicGoDisableGso),
      delegate: SwitchDelegate(
        value: value,
        onChanged: (bool newValue) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  experimental: state.experimental.copyWith(
                    quicGoDisableGso: newValue,
                  ),
                ),
              );
        },
      ),
    );
  }
}

class QuicGoDisableEcnItem extends ConsumerWidget {
  const QuicGoDisableEcnItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final value = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.experimental.quicGoDisableEcn,
      ),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.quicGoDisableEcn),
      delegate: SwitchDelegate(
        value: value,
        onChanged: (bool newValue) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  experimental: state.experimental.copyWith(
                    quicGoDisableEcn: newValue,
                  ),
                ),
              );
        },
      ),
    );
  }
}

class DialerIp4pConvertItem extends ConsumerWidget {
  const DialerIp4pConvertItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final value = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.experimental.dialerIp4pConvert,
      ),
    );
    return ListItem.switchItem(
      title: Text(context.l10n.dialerIp4pConvert),
      delegate: SwitchDelegate(
        value: value,
        onChanged: (bool newValue) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith(
                  experimental: state.experimental.copyWith(
                    dialerIp4pConvert: newValue,
                  ),
                ),
              );
        },
      ),
    );
  }
}

List<Widget> _experimentalItems(BuildContext context) => <Widget>[
  ...generateSection(items: const [OverrideExperimentalItem()]),
  ...generateSection(
    title: context.l10n.options,
    items: const [
      QuicGoDisableGsoItem(),
      QuicGoDisableEcnItem(),
      DialerIp4pConvertItem(),
    ],
  ),
];

class ExperimentalListView extends ConsumerWidget {
  const ExperimentalListView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return generateListView(_experimentalItems(context));
  }
}
