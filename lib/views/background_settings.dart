import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/services/background_image_store.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:fluxora/widgets/page_background_image.dart';

class BackgroundSettings extends ConsumerStatefulWidget {
  const BackgroundSettings({super.key});

  @override
  ConsumerState<BackgroundSettings> createState() => _BackgroundSettingsState();
}

class _BackgroundSettingsState extends ConsumerState<BackgroundSettings> {
  final _store = BackgroundImageStore();
  bool _busy = false;
  bool _hasError = false;
  double? _blur, _shade, _opacity;

  Future<void> _save(ThemeProps Function(ThemeProps) update) async {
    final notifier = ref.read(themeSettingProvider.notifier);
    await notifier.saveBackground(update(ref.read(themeSettingProvider)));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _hasError = false;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) {
        setState(() => _hasError = true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _blur = null;
          _shade = null;
          _opacity = null;
        });
      }
    }
  }

  Future<void> _removeUnused(String? name) async {
    if (name == null) return;
    try {
      await PageBackgroundImage.provider(await _store.file(name)).evict();
      await _store.remove(name);
    } on FileSystemException {
      // The saved selection stays valid if an OS lock delays old-image cleanup.
    }
  }

  Future<void> _pick() => _run(() async {
    final picked = await picker.pickerFile(
      withData: false,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp'],
    );
    if (picked == null || !mounted) return;
    if (picked.size > BackgroundImageStore.maxInputBytes) {
      throw const FormatException();
    }
    final name = picked.path != null
        ? await _store.importFile(File(picked.path!))
        : await _store.importBytes(picked.bytes!);
    if (!mounted) {
      await _removeUnused(name);
      return;
    }
    final previous = ref.read(themeSettingProvider).backgroundImage;
    try {
      await _save((s) => s.copyWith(backgroundImage: name));
    } catch (_) {
      await _removeUnused(name);
      rethrow;
    }
    await _removeUnused(previous);
  });

  Future<void> _reset() => _run(() async {
    final previous = ref.read(themeSettingProvider).backgroundImage;
    await _save(
      (s) => s.copyWith(
        backgroundImage: null,
        backgroundBlur: .25,
        backgroundShade: .35,
        backgroundCardOpacity: .82,
      ),
    );
    await _removeUnused(previous);
  });

  @override
  Widget build(BuildContext context) {
    final props = ref.watch(themeSettingProvider);
    final scheme = Theme.of(context).colorScheme;
    final currentMaterial = FluxoraMaterial.of(context);
    final material = currentMaterial.copyWith(
      backgroundImage: props.backgroundImage ?? '',
      backgroundBlur: _blur ?? props.backgroundBlur,
      backgroundShade: _shade ?? props.backgroundShade,
      backgroundCardOpacity: _opacity ?? props.backgroundCardOpacity,
    );
    final hasImage = props.backgroundImage != null;
    Widget adjustment(
      String key,
      String title,
      double value,
      ValueChanged<double> change,
      ValueChanged<double> save, {
      double min = 0,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.labelLarge),
            ),
            Text(
              '${(value * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Slider(
          key: ValueKey(key),
          value: value,
          min: min,
          max: 1,
          divisions: 20,
          label: '${(value * 100).round()}%',
          onChanged: _busy ? null : change,
          onChangeEnd: _busy ? null : save,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.uiSharedAcrossHomeProxiesProfilesAndSettings,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: FluxoraRadius.cardAll,
          child: Theme(
            data: Theme.of(context).copyWith(
              extensions: [
                ...Theme.of(
                  context,
                ).extensions.values.where((e) => e is! FluxoraMaterial),
                material,
              ],
            ),
            child: GlassCanvas(
              independent: true,
              child: SizedBox(
                height: 176,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: FluxoraCard(
                      child: Row(
                        children: [
                          Icon(Icons.landscape_rounded, color: scheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.l10n.uiPagePreview,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              key: const ValueKey('background-pick'),
              onPressed: _busy ? null : _pick,
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: Text(
                hasImage
                    ? (context.l10n.uiChangeImage)
                    : (context.l10n.uiChooseImage),
              ),
            ),
            if (hasImage)
              TextButton.icon(
                key: const ValueKey('background-reset'),
                onPressed: _busy ? null : _reset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(context.l10n.uiResetBackground),
              ),
          ],
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: LinearProgressIndicator(),
          ),
        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.l10n.uiCouldNotUseTheImageOrSaveSettings,
                style: TextStyle(color: scheme.error),
              ),
            ),
          ),
        if (hasImage) ...[
          const SizedBox(height: 16),
          if (currentMaterial.style != FluxoraSurfaceStyle.reduced)
            adjustment(
              'background-blur',
              context.l10n.uiBackgroundBlur,
              material.imageBlur,
              (v) => setState(() => _blur = v),
              (v) => _run(() => _save((s) => s.copyWith(backgroundBlur: v))),
            ),
          adjustment(
            'background-shade',
            context.l10n.uiBackgroundShade,
            material.imageShade,
            (v) => setState(() => _shade = v),
            (v) => _run(() => _save((s) => s.copyWith(backgroundShade: v))),
          ),
          if (currentMaterial.style != FluxoraSurfaceStyle.reduced)
            adjustment(
              'background-card-opacity',
              context.l10n.uiCardOpacity,
              material.cardOpacity,
              (v) => setState(() => _opacity = v),
              (v) => _run(
                () => _save((s) => s.copyWith(backgroundCardOpacity: v)),
              ),
              min: .4,
            ),
        ],
      ],
    );
  }
}
