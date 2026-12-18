import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widget_layout_menu.dart';

class ProfileConfigCard extends ConsumerStatefulWidget {
  const ProfileConfigCard({super.key});

  @override
  ConsumerState<ProfileConfigCard> createState() => _ProfileConfigCardState();
}

class _ProfileConfigCardState extends ConsumerState<ProfileConfigCard> {
  bool _refreshing = false;
  double _dragDistance = 0;

  void _manage() => globalState.appController.toPage(PageLabel.profiles);

  List<Profile> _sources(Profile profile) {
    final aggregate = globalState.config.aggregateForProfile(profile.id);
    if (aggregate == null) return [profile];
    final ids = {aggregate.baseProfileId, ...aggregate.memberIds}..remove(null);
    return ref.read(profilesProvider).where((p) => ids.contains(p.id)).toList();
  }

  Future<void> _refresh(Profile profile) async {
    if (_refreshing) return;
    final sources = _sources(profile)
        .where((source) => source.type == ProfileType.url && !source.isUpdating)
        .toList();
    if (sources.isEmpty) return;
    setState(() => _refreshing = true);
    final keepAlive = ProviderScope.containerOf(
      context,
    ).listen(profilesProvider, (_, _) {});
    final notifier = ref.read(profilesProvider.notifier);
    List<ProfileSyncFailure> errors = [];
    try {
      errors = await syncRemoteProfiles(
        profiles: sources,
        update: globalState.appController.updateProfile,
        setUpdating: (id, isUpdating) {
          // Preserve edits made while the download was running.
          notifier.updateProfile(
            id,
            (profile) => profile.copyWith(isUpdating: isUpdating),
          );
        },
      );
    } finally {
      keepAlive.close();
      if (mounted) setState(() => _refreshing = false);
    }
    if (errors.isNotEmpty) {
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(
          text: errors
              .map(
                (failure) =>
                    '${failure.profile.label ?? failure.profile.id}: '
                    '${failure.error.formatError}',
              )
              .join('\n'),
        ),
        cancelable: false,
      );
    }
  }

  Future<void> _select(Profile profile) async {
    if (ref.read(pendingProfileIdProvider) != null ||
        ref.read(currentProfileIdProvider) == profile.id) {
      return;
    }
    try {
      await globalState.appController.selectProfile(profile.id);
    } catch (error) {
      if (mounted && ref.read(pendingProfileIdProvider) == profile.id) {
        ref.read(pendingProfileIdProvider.notifier).state = null;
      }
      globalState.showMessage(
        title: appLocalizations.switchProfileFailed,
        message: TextSpan(text: error.formatError),
        cancelable: false,
      );
    }
  }

  void _step(int direction) {
    final profiles = ref.read(profilesProvider);
    if (profiles.length < 2) return;
    final index = profiles.indexWhere(
      (p) => p.id == ref.read(currentProfileIdProvider),
    );
    _select(profiles[(index + direction) % profiles.length]);
  }

  String _summary(Profile profile) {
    final aggregate = globalState.config.aggregateForProfile(profile.id);
    if (aggregate != null) {
      final ids = {aggregate.baseProfileId, ...aggregate.memberIds}
        ..remove(null);
      final profiles = ref.read(profilesProvider);
      final names = ids.map((id) {
        final source = profiles.getProfile(id);
        return source?.label ??
            source?.id ??
            appLocalizations.aggregateSourceMissing;
      });
      return '${appLocalizations.aggregateMembers} · '
          '${names.isEmpty ? '0' : names.join(' · ')}';
    }
    final info = profile.subscriptionInfo;
    if (info != null && (info.total > 0 || info.upload + info.download > 0)) {
      final used = TrafficValue(value: info.upload + info.download);
      if (info.total <= 0) return used.shortShow;
      final total = TrafficValue(value: info.total);
      final usedText = used.showUnit == total.showUnit
          ? used.trafficValueShow.value.fixed(decimals: 1)
          : used.shortShow;
      return '$usedText / ${total.shortShow}';
    }
    return profile.type == ProfileType.file
        ? appLocalizations.localFile
        : appLocalizations.noUsageData;
  }

  void _showProfiles() {
    if (ref.read(profilesProvider).isEmpty) {
      _manage();
      return;
    }
    showSheet(
      context: context,
      builder: (context, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.profile,
        actions: [
          IconButton(
            key: const ValueKey('profile-stack-manage'),
            tooltip: appLocalizations.edit,
            icon: const Icon(Icons.folder_open_rounded),
            onPressed: () {
              Navigator.of(context).pop();
              _manage();
            },
          ),
        ],
        body: Consumer(
          builder: (context, ref, _) {
            final profiles = ref.watch(profilesProvider);
            final current = ref.watch(currentProfileIdProvider);
            final pending = ref.watch(pendingProfileIdProvider);
            return ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              itemCount: profiles.length,
              itemBuilder: (context, index) {
                final profile = profiles[index];
                final summary = _summary(profile);
                return ListTile(
                  key: ValueKey('profile-stack-select-${profile.id}'),
                  selected: current == profile.id,
                  shape: RoundedRectangleBorder(
                    borderRadius: FluxoraRadius.lgAll,
                  ),
                  leading: Icon(
                    globalState.config.aggregateForProfile(profile.id) != null
                        ? Icons.layers_rounded
                        : Icons.description_outlined,
                  ),
                  title: Text(
                    profile.label ?? profile.id,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Tooltip(
                    message: summary,
                    child: Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  trailing: pending == profile.id
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : current == profile.id
                      ? const Icon(Icons.check_circle_rounded)
                      : null,
                  onTap: pending != null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          _select(profile);
                        },
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesProvider);
    final profile = ref.watch(currentProfileProvider);
    final pending = ref.watch(pendingProfileIdProvider);
    final busy =
        _refreshing ||
        (profile != null && _sources(profile).any((p) => p.isUpdating));
    final canRefresh =
        profile != null &&
        _sources(profile).any((p) => p.type == ProfileType.url);
    final scheme = context.colorScheme;
    final index = profiles.indexWhere((p) => p.id == profile?.id);
    final motion = FluxoraMotion.ofContext(context);
    final title =
        profile?.label ?? profile?.id ?? context.l10n.noProfileInEffect;
    final summary = profile != null ? _summary(profile) : '';
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : getWidgetHeight(2);
        final compact = height < 150;
        final narrow = constraints.maxWidth < 140;
        final layered = profiles.length > 1;
        const faceInset = 12.0;
        final material = FluxoraMaterial.of(context);
        const layout = DashboardWidgetLayoutMenu(
          key: ValueKey('profile-stack-layout'),
          widgetType: DashboardWidget.profileConfig,
        );
        final controls = IconButtonThemeData(
          style: IconButton.styleFrom(
            minimumSize: const Size(40, 40),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        );
        final refresh = IconButton(
          key: const ValueKey('profile-stack-refresh'),
          tooltip: context.l10n.update,
          onPressed: busy || pending != null || !canRefresh
              ? null
              : () => _refresh(profile),
          icon: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded, size: 20),
        );
        final name = Row(
          children: [
            Expanded(
              child: Tooltip(
                message: title,
                child: Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: !compact && narrow ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (!narrow) const Icon(Icons.unfold_more_rounded, size: 18),
          ],
        );
        Widget details = InkWell(
          key: const ValueKey('profile-stack-switch'),
          borderRadius: FluxoraRadius.mdAll,
          onTap: _showProfiles,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                name,
                if (profile != null) ...[
                  const SizedBox(height: 6),
                  Tooltip(
                    message: summary,
                    child: Text(
                      summary,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!compact)
                    if (profile.subscriptionInfo case final info?
                        when info.total > 0 &&
                            globalState.config.aggregateForProfile(
                                  profile.id,
                                ) ==
                                null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: FluxoraRadius.fullAll,
                        child: LinearProgressIndicator(
                          value: ((info.upload + info.download) / info.total)
                              .clamp(0, 1),
                          minHeight: 4,
                          backgroundColor: scheme.primary.withValues(
                            alpha: .12,
                          ),
                        ),
                      ),
                    ],
                  if (!compact &&
                      !narrow &&
                      profile.subscriptionInfo?.expireDesc != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      profile.subscriptionInfo!.expireDesc!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
        details = AnimatedSwitcher(
          duration: motion.fast,
          child: KeyedSubtree(key: ValueKey(profile?.id), child: details),
        );
        final count = pending != null
            ? Semantics(
                label: context.l10n.switchLabel,
                child: const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : Text(
                '${index < 0 ? 0 : index + 1} / ${profiles.length}',
                style: context.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              );
        return SizedBox(
          height: height,
          child: GestureDetector(
            onHorizontalDragStart: layered ? (_) => _dragDistance = 0 : null,
            onHorizontalDragUpdate: layered
                ? (event) => _dragDistance += event.delta.dx
                : null,
            onHorizontalDragEnd: layered
                ? (event) {
                    if (_dragDistance.abs() < 48 &&
                        (event.primaryVelocity ?? 0).abs() < 400) {
                      return;
                    }
                    final direction = _dragDistance < 0 ? 1 : -1;
                    _step(
                      Directionality.of(context) == TextDirection.rtl
                          ? -direction
                          : direction,
                    );
                  }
                : null,
            child: Stack(
              children: [
                if (layered)
                  Positioned.fill(
                    child: ClipPath(
                      clipper: const _ProfileStackClipper(faceInset),
                      child: Stack(
                        children: [
                          for (final layer in [2, 1])
                            Positioned(
                              top: (2 - layer) * 6,
                              left: layer * 8,
                              right: layer * 8,
                              bottom: layer * 4,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: material.fill(scheme),
                                  borderRadius: FluxoraRadius.cardAll,
                                  border: Border.all(
                                    color: material.border(scheme),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                Positioned.fill(
                  top: layered ? faceInset : 0,
                  child: IconButtonTheme(
                    data: controls,
                    child: FluxoraCard(
                      key: const ValueKey('profile-stack-face'),
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 6 : 12,
                        vertical: compact ? 8 : 4,
                      ),
                      child: compact
                          ? Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const SectionIcon(
                                            Icons.layers_rounded,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              context.l10n.profile,
                                              style:
                                                  (narrow
                                                          ? context
                                                                .textTheme
                                                                .labelSmall
                                                          : context
                                                                .textTheme
                                                                .titleSmall)
                                                      ?.copyWith(
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Flexible(child: details),
                                      if (pending != null)
                                        const LinearProgressIndicator(
                                          minHeight: 2,
                                        ),
                                    ],
                                  ),
                                ),
                                if (constraints.maxWidth > 280 && canRefresh)
                                  refresh,
                                layout,
                              ],
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    const SectionIcon(
                                      Icons.layers_rounded,
                                      size: 24,
                                    ),
                                    if (!narrow) ...[
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          constraints.maxWidth >= 300 &&
                                                  profile?.lastUpdateDate !=
                                                      null
                                              ? '${context.l10n.profile} · ${profile!.lastUpdateDate!.lastUpdateTimeDesc}'
                                              : context.l10n.profile,
                                          style: context.textTheme.titleSmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ] else
                                      const Spacer(),
                                    if (canRefresh && !narrow) refresh,
                                    layout,
                                  ],
                                ),
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) =>
                                        SingleChildScrollView(
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minHeight: constraints.maxHeight,
                                            ),
                                            child: Center(child: details),
                                          ),
                                        ),
                                  ),
                                ),
                                if (layered && !narrow)
                                  Row(
                                    children: [
                                      IconButton(
                                        key: const ValueKey(
                                          'profile-stack-previous',
                                        ),
                                        tooltip: MaterialLocalizations.of(
                                          context,
                                        ).previousPageTooltip,
                                        onPressed: pending != null
                                            ? null
                                            : () => _step(-1),
                                        icon: const Icon(
                                          Icons.chevron_left_rounded,
                                        ),
                                      ),
                                      Expanded(child: Center(child: count)),
                                      IconButton(
                                        key: const ValueKey(
                                          'profile-stack-next',
                                        ),
                                        tooltip: MaterialLocalizations.of(
                                          context,
                                        ).nextPageTooltip,
                                        onPressed: pending != null
                                            ? null
                                            : () => _step(1),
                                        icon: const Icon(
                                          Icons.chevron_right_rounded,
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  SizedBox(
                                    height: 40,
                                    child: Center(child: count),
                                  ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileStackClipper extends CustomClipper<Path> {
  const _ProfileStackClipper(this.faceInset);
  final double faceInset;

  @override
  Path getClip(Size size) {
    // Transparent glass must sample the page, without a backing layer under text.
    final face = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, faceInset, size.width, size.height - faceInset),
      const Radius.circular(FluxoraRadius.card),
    );
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(face);
  }

  @override
  bool shouldReclip(_ProfileStackClipper oldClipper) =>
      oldClipper.faceInset != faceInset;
}
