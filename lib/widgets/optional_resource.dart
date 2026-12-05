import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class OptionalResourceControls extends StatefulWidget {
  const OptionalResourceControls({
    super.key,
    required this.resource,
    this.manager,
    this.autoStart = false,
    this.onReady,
  });
  final OptionalResource resource;
  final OptionalResources? manager;
  final bool autoStart;
  final VoidCallback? onReady;

  @override
  State<OptionalResourceControls> createState() =>
      _OptionalResourceControlsState();
}

class _OptionalResourceControlsState extends State<OptionalResourceControls> {
  OptionalResources get manager => widget.manager ?? optionalResources;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.autoStart) {
        unawaited(_download());
      } else {
        unawaited(manager.refresh(widget.resource));
      }
    });
  }

  Future<void> _download() async {
    try {
      await manager.ensure(widget.resource);
      if (mounted) widget.onReady?.call();
    } catch (_) {
      // The shared status keeps failures visible after navigating away/back.
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: manager,
    builder: (context, _) {
      final state = manager.status(widget.resource);
      final asset = widget.resource == OptionalResource.mrs
          ? OptionalResourceAsset.mrs
          : OptionalResourceAsset.dashboard;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.resource == OptionalResource.mrs
                ? appLocalizations.optionalMrsDescription
                : appLocalizations.optionalDashboardDescription,
          ),
          const SizedBox(height: 12),
          if (state.working) ...[
            LinearProgressIndicator(
              value: state.total > 0 ? state.received / state.total : null,
              semanticsLabel: appLocalizations.download,
            ),
            const SizedBox(height: 8),
            Text(
              '${TrafficValue(value: state.received).show} / '
              '${TrafficValue(value: state.total > 0 ? state.total : asset.size).show}',
            ),
            TextButton.icon(
              onPressed: () => manager.cancel(widget.resource),
              icon: const Icon(Icons.close_rounded),
              label: Text(appLocalizations.cancel),
            ),
          ] else if (state.available) ...[
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(appLocalizations.optionalResourceReady)),
              ],
            ),
          ] else ...[
            if (state.error != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  appLocalizations.optionalResourceFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              const SizedBox(height: 8),
            ],
            CommonChip(
              avatar: Icon(
                state.error == null
                    ? Icons.download_rounded
                    : Icons.refresh_rounded,
              ),
              label:
                  '${state.error == null ? appLocalizations.download : appLocalizations.retry}'
                  ' · ${TrafficValue(value: asset.size).show}',
              onPressed: _download,
            ),
          ],
        ],
      );
    },
  );
}

class _DashboardDownloadDialog extends StatelessWidget {
  const _DashboardDownloadDialog();
  @override
  Widget build(BuildContext context) => CommonDialog(
    title: appLocalizations.onlinePanel,
    maxWidth: 440,
    actions: [
      TextButton(
        onPressed: () {
          optionalResources.cancel(OptionalResource.dashboard);
          Navigator.of(context).pop(false);
        },
        child: Text(appLocalizations.cancel),
      ),
    ],
    child: OptionalResourceControls(
      resource: OptionalResource.dashboard,
      autoStart: true,
      onReady: () => Navigator.of(context).pop(true),
    ),
  );
}

/// Credentials stay in the fragment and the actual session port is preserved.
Uri webDashboardUri(String endpoint, String secret) {
  final uri = Uri.tryParse('http://$endpoint');
  if (uri == null ||
      !uri.hasPort ||
      uri.port < 1 ||
      uri.port > 65535 ||
      uri.userInfo.isNotEmpty ||
      uri.path.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      InternetAddress.tryParse(uri.host)?.isLoopback != true) {
    throw const FormatException('Invalid local dashboard endpoint');
  }
  final query = Uri(
    queryParameters: {
      'hostname': uri.host,
      'port': '${uri.port}',
      'secret': secret,
    },
  ).query;
  return uri.replace(path: '/ui/', fragment: '/setup?$query');
}

Future<void> openWebDashboard(BuildContext context) async {
  await globalState.appController.safeRun<void>(
    () async {
      await optionalResources.prepareDashboardPath();
      if (!await optionalResources.isAvailable(OptionalResource.dashboard)) {
        if (!context.mounted) return;
        final ready = await globalState.showCommonDialog<bool>(
          child: const _DashboardDownloadDialog(),
        );
        if (ready != true) return;
      }
      if (!context.mounted) return;
      final prefs = await preferences.sharedPreferencesCompleter.future.timeout(
        const Duration(seconds: 1),
      );
      await prefs?.reload();
      final endpoint =
          globalState.sessionExternalController ??
          prefs?.getString('core_endpoint') ??
          '127.0.0.1:9090';
      final secret =
          prefs?.getString('core_secret') ??
          globalState.config.patchClashConfig.secret ??
          '';
      final uri = webDashboardUri(endpoint, secret);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError(appLocalizations.openDashboard);
      }
    },
    silence: false,
    needLoading: false,
  );
}
