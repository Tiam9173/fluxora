import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/delay_animation_preview.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxiesAdvancedSettings extends ConsumerWidget {
  const ProxiesAdvancedSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: generateSection(
        items: [
          const _NodeExclusionWithInverseItem(),
          const _ConcurrencyLimitItem(),
          const _HealthCheckTimeoutItem(),
          const _DelayAnimationItem(),
          const _SyncDelayAnimationItem(),
        ],
      ),
    );
  }
}

class _NodeExclusionWithInverseItem extends ConsumerWidget {
  const _NodeExclusionWithInverseItem();

  String? _validateRegex(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      proxyNameFilters(value.trim());
      return null;
    } catch (e) {
      final detail = e is FormatException && e.message.isNotEmpty
          ? e.message
          : null;
      return detail != null
          ? '${appLocalizations.formatError}: $detail'
          : appLocalizations.formatError;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 通过响应式 provider 监听，对话框确认后立即重建
    final nodeExcludeFilter = ref.watch(nodeExcludeFilterProvider);

    return ListItem(
      leading: const SectionIcon(Icons.filter_alt_rounded),
      title: Text(appLocalizations.nodeExclusion),
      subtitle: Text(appLocalizations.nodeExclusionDesc),
      onTap: () async {
        await globalState.showCommonDialog(
          child: _NodeExclusionDialog(
            currentValue: nodeExcludeFilter,
            validator: _validateRegex,
          ),
        );
      },
    );
  }
}

class _NodeExclusionDialog extends ConsumerStatefulWidget {
  final String currentValue;
  final String? Function(String?)? validator;

  const _NodeExclusionDialog({required this.currentValue, this.validator});

  @override
  ConsumerState<_NodeExclusionDialog> createState() =>
      _NodeExclusionDialogState();
}

class _NodeExclusionDialogState extends ConsumerState<_NodeExclusionDialog> {
  late TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _applying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_applying || _formKey.currentState?.validate() == false) return;
    final previous = ref.read(nodeExcludeFilterProvider);
    final filter = _controller.text.trim();
    setState(() {
      _applying = true;
      _error = null;
    });
    final notifier = ref.read(nodeExcludeFilterProvider.notifier);
    notifier.value = filter;
    try {
      if (clashCore.hasLiveProcess) {
        await globalState.appController.setupClashConfig(strict: true);
      }
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } catch (error) {
      notifier.value = previous;
      var message = error.formatError;
      try {
        if (clashCore.hasLiveProcess) {
          await globalState.appController.setupClashConfig(strict: true);
        }
      } catch (restoreError) {
        message = '$message\n${restoreError.formatError}';
      }
      if (mounted) setState(() => _error = message);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.nodeExclusion,
      actions: [
        TextButton(
          onPressed: _applying ? null : _handleSubmit,
          child: Text(appLocalizations.submit),
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_applying) const LinearProgressIndicator(),
            TextFormField(
              controller: _controller,
              enabled: !_applying,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: appLocalizations.nodeExclusion,
                hintText: appLocalizations.nodeExclusionPlaceholder,
                helperText: appLocalizations.nodeExclusionDesc,
                helperMaxLines: 4,
                errorText: _error,
              ),
              validator: widget.validator,
              onFieldSubmitted: (_) => _handleSubmit(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConcurrencyLimitItem extends ConsumerWidget {
  const _ConcurrencyLimitItem();

  static const _options = [8, 16, 32, maxConcurrentDelayTests];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concurrencyLimit = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.concurrencyLimit),
    );

    return ListItem<int>.options(
      leading: const SectionIcon(Icons.speed_rounded),
      title: Text(appLocalizations.concurrencyLimit),
      subtitle: Text(appLocalizations.concurrencyLimitDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.concurrencyLimit,
        options: _options,
        value: concurrencyLimit.clamp(1, maxConcurrentDelayTests),
        textBuilder: (value) => '$value',
        onChanged: (value) {
          if (value != null) {
            ref
                .read(proxiesStyleSettingProvider.notifier)
                .updateState(
                  (state) => state.copyWith(concurrencyLimit: value),
                );
          }
        },
      ),
    );
  }
}

class _HealthCheckTimeoutItem extends ConsumerWidget {
  const _HealthCheckTimeoutItem();

  static const _options = [1000, 2000, 3000, 5000, 8000];

  String _getDisplayText(int value) {
    return '${value ~/ 1000}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeout = ref.watch(healthCheckTimeoutProvider);

    return ListItem<int>.options(
      leading: const SectionIcon(Icons.timer_rounded),
      title: Text(appLocalizations.healthCheckTimeout),
      subtitle: Text(appLocalizations.healthCheckTimeoutDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.healthCheckTimeout,
        options: _options,
        value: timeout,
        textBuilder: _getDisplayText,
        onChanged: (value) {
          if (value != null) {
            ref
                .read(healthCheckTimeoutProvider.notifier)
                .updateState((_) => value);
            globalState.appController.applyProfileDebounce();
          }
        },
      ),
    );
  }
}

class _SyncDelayAnimationItem extends ConsumerWidget {
  const _SyncDelayAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncDelayAnimation = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.syncDelayAnimation),
    );

    return ListItem.switchItem(
      leading: const SectionIcon(Icons.sync_rounded),
      title: Text(appLocalizations.syncDelayAnimation),
      subtitle: Text(appLocalizations.delayAnimationDesc),
      delegate: SwitchDelegate(
        value: syncDelayAnimation,
        onChanged: (bool value) async {
          ref
              .read(proxiesStyleSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(syncDelayAnimation: value),
              );
        },
      ),
    );
  }
}

class _DelayAnimationItem extends ConsumerWidget {
  const _DelayAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delayAnimation = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.delayAnimation),
    );
    final preview = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 130),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Center(
              child: DelayAnimation(
                type: delayAnimation,
                size: 18,
                color: context.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              delayAnimationName(delayAnimation),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        return ListItem(
          leading: const SectionIcon(Icons.animation_rounded),
          title: Text(appLocalizations.delayAnimation),
          subtitle: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appLocalizations.delayAnimationDesc),
                    const SizedBox(height: 8),
                    preview,
                  ],
                )
              : Text(appLocalizations.delayAnimationDesc),
          onTap: () => showDelayAnimationPreview(context),
          trailing: compact ? null : preview,
        );
      },
    );
  }
}
