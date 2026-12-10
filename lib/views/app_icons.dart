import 'package:fluxora/common/brand_icons.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/localized_error.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/app_brand_icon.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

String appIconsTitle(BuildContext context) => context.l10n.uiAppIcons;

class AppIconsItem extends ConsumerWidget {
  const AppIconsItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final props = ref.watch(themeSettingProvider);
    final hasCustom = ref.watch(customAppIconProvider).asData?.value != null;
    return ListTile(
      leading: const AppBrandIcon(size: 40),
      title: Text(appIconsTitle(context)),
      subtitle: Text(
        hasCustom ? context.l10n.custom : BrandIcons.label(props.appIconStyle),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showExtend(
        context,
        builder: (_, type) => AdaptiveSheetScaffold(
          type: type,
          title: appIconsTitle(context),
          body: const AppIconsView(),
        ),
      ),
    );
  }
}

class AppIconsView extends ConsumerStatefulWidget {
  const AppIconsView({super.key});

  @override
  ConsumerState<AppIconsView> createState() => _AppIconsViewState();
}

class _AppIconsViewState extends ConsumerState<AppIconsView> {
  late String _style;
  late bool _dark;
  bool _busy = false;
  bool _customBusy = false;
  bool _systemKnown = !system.isAndroid;
  Object? _error;
  Object? _rollbackError;

  String? get _errorText {
    final error = _error;
    if (error == null) return null;
    final l10n = context.l10n;
    final message = localizedOwnedError(error, l10n) ?? error.formatError;
    final rollback = _rollbackError;
    return rollback == null
        ? message
        : '$message\n${l10n.uiErrorRestoreIconSettings}\n${rollback.formatError}';
  }

  @override
  void initState() {
    super.initState();
    final props = ref.read(themeSettingProvider);
    _style = BrandIcons.normalize(props.appIconStyle);
    _dark = props.useDarkIcon;
    if (system.isAndroid) {
      _busy = true;
      _readSystemIcon();
    }
  }

  Future<void> _readSystemIcon() async {
    _systemKnown = false;
    try {
      final actual = await app.getLauncherIcon();
      final style = actual['style'];
      final dark = actual['useDarkIcon'];
      if (style is! String ||
          !BrandIcons.styles.containsKey(style) ||
          dark is! bool) {
        throw const FormatException('Invalid launcher icon response');
      }
      if (!mounted) return;
      // Android's enabled component survives process death and is authoritative.
      ref
          .read(themeSettingProvider.notifier)
          .updateState(
            (props) => props.copyWith(appIconStyle: style, useDarkIcon: dark),
          );
      setState(() {
        _style = style;
        _dark = dark;
        _systemKnown = true;
        _error = null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _apply() async {
    final previous = ref.read(themeSettingProvider);
    setState(() {
      _busy = true;
      _error = null;
      _rollbackError = null;
    });
    var changedSystemIcon = false;
    try {
      if (system.isAndroid) {
        if (!await app.setLauncherIcon(_dark, style: _style)) {
          throw PlatformException(code: 'ICON_CHANGE_FAILED');
        }
        changedSystemIcon = true;
      }
      final nextProps = globalState.config.themeProps.copyWith(
        appIconStyle: _style,
        useDarkIcon: _dark,
      );
      final nextConfig = globalState.config.copyWith(themeProps: nextProps);
      if (!await preferences.saveConfig(nextConfig)) {
        throw StateError('Unable to save icon selection');
      }
      // Keep the provider's onUpdate in charge of the existing config flow.
      if (mounted) {
        ref
            .read(themeSettingProvider.notifier)
            .updateState(
              (props) =>
                  props.copyWith(appIconStyle: _style, useDarkIcon: _dark),
            );
      } else {
        globalState.config = nextConfig;
      }
    } catch (error) {
      Object? rollbackFailure;
      if (changedSystemIcon) {
        try {
          if (!await app.setLauncherIcon(
            previous.useDarkIcon,
            style: BrandIcons.normalize(previous.appIconStyle),
          )) {
            throw StateError('Icon rollback failed');
          }
        } catch (rollbackError) {
          rollbackFailure = rollbackError;
        }
      }
      // A native failure can include an unsuccessful platform-side rollback.
      if (system.isAndroid && mounted) await _readSystemIcon();
      if (mounted) {
        setState(() {
          _error = error;
          _rollbackError = rollbackFailure;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editCustomIcon({bool remove = false}) async {
    setState(() => _customBusy = true);
    final controller = ref.read(customAppIconProvider.notifier);
    final before = ref.read(customAppIconProvider).asData?.value;
    try {
      await (remove ? controller.clear() : controller.pick(context: context));
      if (mounted && system.isAndroid) {
        final after = ref.read(customAppIconProvider).asData?.value;
        if (!identical(before, after)) await _syncCustomShortcut(after);
      }
    } catch (_) {
      if (mounted) {
        context.showNotifier(
          remove
              ? context.l10n.uiRemoveIconFailed
              : context.l10n.uiIconImageInvalid,
        );
      }
    } finally {
      if (mounted) setState(() => _customBusy = false);
    }
  }

  Future<void> _syncCustomShortcut(Uint8List? bytes, {bool pin = false}) async {
    try {
      if (await app.syncCustomShortcut(bytes, pin: pin)) return;
    } catch (_) {
      // The launcher may reject a request independently of the saved artwork.
    }
    if (mounted) {
      context.showNotifier(
        context.l10n.uiTheLauncherDeclinedTheShortcutRequest,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final props = ref.watch(themeSettingProvider);
    final custom = ref.watch(customAppIconProvider);
    final hasCustom = custom.asData?.value != null;
    final scheme = Theme.of(context).colorScheme;
    final currentStyle = BrandIcons.normalize(props.appIconStyle);
    final changed = currentStyle != _style || props.useDarkIcon != _dark;
    final mode = props.useDarkIcon ? context.l10n.dark : context.l10n.light;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            FluxoraSpacing.lg,
            FluxoraSpacing.lg,
            FluxoraSpacing.lg,
            FluxoraSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppBrandIcon(size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.l10n.uiCustomIcon,
                              style: context.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        system.isAndroid
                            ? context.l10n.uiShownInTheAppAndAvailableAsA
                            : context
                                  .l10n
                                  .uiShownInAboutThemePreviewsAndTheDesktop,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('import-app-icon'),
                            onPressed: _customBusy || custom.isLoading
                                ? null
                                : _editCustomIcon,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                            label: Text(
                              hasCustom
                                  ? context.l10n.uiReplaceImage
                                  : context.l10n.uiImportImage,
                            ),
                          ),
                          if (hasCustom)
                            TextButton(
                              key: const ValueKey('remove-app-icon'),
                              onPressed: _customBusy
                                  ? null
                                  : () => _editCustomIcon(remove: true),
                              child: Text(context.l10n.uiUsePreset),
                            ),
                          if (system.isAndroid && hasCustom)
                            OutlinedButton.icon(
                              key: const ValueKey('pin-custom-icon'),
                              onPressed: _customBusy
                                  ? null
                                  : () async {
                                      setState(() => _customBusy = true);
                                      await _syncCustomShortcut(
                                        custom.asData?.value,
                                        pin: true,
                                      );
                                      if (mounted) {
                                        setState(() => _customBusy = false);
                                      }
                                    },
                              icon: const Icon(Icons.add_to_home_screen),
                              label: Text(context.l10n.uiAddHomeScreenShortcut),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${_systemKnown ? context.l10n.aggregateCurrent : context.l10n.uiLastSaved}: ${BrandIcons.label(currentStyle)} · $mode',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  for (final dark in [false, true])
                    Semantics(
                      selected: _dark == dark,
                      child: CategoryFilterChip(
                        key: ValueKey('icon-mode-$dark'),
                        selected: _dark == dark,
                        avatar: Image.asset(
                          BrandIcons.asset(_style, dark),
                          cacheWidth:
                              (24 * MediaQuery.devicePixelRatioOf(context))
                                  .ceil(),
                        ),
                        label: dark
                            ? context.l10n.darkIcon
                            : context.l10n.uiLightIcon,
                        onSelected: _busy
                            ? null
                            : (_) => setState(() => _dark = dark),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final minWidth =
                      112 *
                      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6);
                  final columns = (constraints.maxWidth / minWidth)
                      .floor()
                      .clamp(1, 4);
                  final width =
                      (constraints.maxWidth - (columns - 1) * 12) / columns;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final style in BrandIcons.styles.keys)
                        SizedBox(
                          width: width,
                          child: Semantics(
                            selected: _style == style,
                            enabled: !_busy,
                            button: true,
                            label: BrandIcons.label(style),
                            child: CommonCard(
                              key: ValueKey('icon-style-$style'),
                              isSelected: _style == style,
                              onPressed: _busy
                                  ? null
                                  : () => setState(() => _style = style),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                                child: Column(
                                  children: [
                                    Image.asset(
                                      BrandIcons.asset(style, _dark),
                                      width: 76,
                                      height: 76,
                                      cacheWidth:
                                          (76 *
                                                  MediaQuery.devicePixelRatioOf(
                                                    context,
                                                  ))
                                              .ceil(),
                                      excludeFromSemantics: true,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      BrandIcons.label(style),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    Icon(
                                      _style == style
                                          ? Icons.check_circle
                                          : Icons.circle_outlined,
                                      size: 18,
                                      color: _style == style
                                          ? scheme.primary
                                          : scheme.outline,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                system.isAndroid
                    ? context.l10n.uiApplyChangesTheLauncherIconYourLauncherMay
                    : context.l10n.uiSavesTheInAppIconDynamicInstalledApp,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('apply-icon'),
                onPressed: _busy || !_systemKnown || !changed ? null : _apply,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  system.isAndroid
                      ? context.l10n.uiApplyIcon
                      : context.l10n.uiSaveInAppIcon,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${context.l10n.uiIconSettingFailed}: $_errorText',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
                if (!_systemKnown)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            setState(() => _busy = true);
                            _readSystemIcon();
                          },
                    child: Text(context.l10n.uiRetryReadingSystemIcon),
                  ),
              ],
              const SizedBox(height: 24),
              if (system.isAndroid) const NotificationIconsItem(),
              Text(
                system.isAndroid
                    ? context.l10n.uiQuickSettings
                    : context.l10n.uiTrayIcon,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      'assets/images/icon_white.png',
                      width: 24,
                      height: 24,
                      color: scheme.onInverseSurface,
                      semanticLabel: 'Fluxora F',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      system.isAndroid
                          ? context.l10n.uiMonochromeFTintedByTheSystem
                          : context
                                .l10n
                                .uiDedicatedMonochromeFControlledByTraySettings,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationIconsItem extends ConsumerStatefulWidget {
  const NotificationIconsItem({super.key});
  @override
  ConsumerState<NotificationIconsItem> createState() =>
      _NotificationIconsItemState();
}

class _NotificationIconsItemState extends ConsumerState<NotificationIconsItem> {
  bool _busy = false;
  String? _pendingStyle;
  Object? _error;

  Future<void> _select(String style) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final previous = BrandIcons.normalizeNotification(
      ref.read(themeSettingProvider).notificationIconStyle,
    );
    if (_busy || previous == style) return;
    setState(() {
      _busy = true;
      _pendingStyle = style;
      _error = null;
    });
    try {
      if (!await app.setNotificationIconStyle(style)) {
        throw StateError('Notification icon update failed');
      }
      final config = globalState.config;
      if (!await preferences.saveConfig(
        config.copyWith(
          themeProps: config.themeProps.copyWith(notificationIconStyle: style),
        ),
      )) {
        throw StateError('Unable to save notification icon');
      }
      container
          .read(themeSettingProvider.notifier)
          .updateState((s) => s.copyWith(notificationIconStyle: style));
    } catch (error) {
      try {
        await app.setNotificationIconStyle(previous);
      } catch (_) {}
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _pendingStyle = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = BrandIcons.normalizeNotification(
      ref.watch(themeSettingProvider).notificationIconStyle,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.uiNotificationSmallIcon,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in BrandIcons.notificationStyles.entries)
                CategoryFilterChip(
                  key: ValueKey('notification-icon-${item.key}'),
                  selected: (_pendingStyle ?? style) == item.key,
                  showCheckmark: !_busy,
                  avatar: SizedBox.square(
                    dimension: 24,
                    child: AnimatedSwitcher(
                      duration: FluxoraMotion.ofContext(context).fast,
                      child: _busy && _pendingStyle == item.key
                          ? FluxoraMotion.ofContext(context).reduceMotion
                                ? const Icon(
                                    Icons.hourglass_top_rounded,
                                    size: 18,
                                  )
                                : const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                          : SvgPicture.asset(
                              'assets/images/notification_${item.key}.svg',
                              width: 24,
                              height: 24,
                              colorFilter: ColorFilter.mode(
                                scheme.onSurface,
                                BlendMode.srcIn,
                              ),
                            ),
                    ),
                  ),
                  label: item.value,
                  onSelected: _busy ? null : (_) => _select(item.key),
                ),
            ],
          ),
          if (_error != null)
            Text(
              localizedOwnedError(_error!, context.l10n) ?? _error!.formatError,
              style: TextStyle(color: scheme.error),
            ),
        ],
      ),
    );
  }
}
