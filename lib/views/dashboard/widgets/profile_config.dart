import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileConfigCard extends ConsumerWidget {
  const ProfileConfigCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return SizedBox(
      height: getWidgetHeight(1),
      child: FluxoraCard(
        info: Info(
          label: appLocalizations.profile,
          iconData: Icons.folder_open_rounded,
        ),
        onTap: () => globalState.appController.toPage(PageLabel.profiles),
        child: Padding(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              profile?.label ??
                  (profile == null
                      ? appLocalizations.noProfileInEffect
                      : profile.id),
              style: context.textTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
