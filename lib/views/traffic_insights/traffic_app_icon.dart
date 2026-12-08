import 'package:flutter/material.dart';
import 'package:fluxora/common/system.dart';
import 'package:fluxora/common/process_icon.dart';
import 'package:flutter/services.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/plugins/app.dart';

/// Only a package identity supplied by Core may resolve an Android icon.
/// No package enumeration, inferred identity or persistent icon cache.
class TrafficAppIcon extends StatefulWidget {
  final TrafficApp app;
  final String? processPath;
  const TrafficAppIcon({super.key, required this.app, this.processPath});
  @override
  State<TrafficAppIcon> createState() => _TrafficAppIconState();
}

class _TrafficAppIconState extends State<TrafficAppIcon> {
  static const _channel = MethodChannel('fluxora/application_icon');
  static final _desktopIcons = ProcessIcon(
    extractor: (path) => _channel
        .invokeMethod<Uint8List>('read', {'path': path})
        .timeout(const Duration(seconds: 2)),
  );
  Future<Uint8List?>? _icon;
  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant TrafficAppIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.key != widget.app.key ||
        oldWidget.app.name != widget.app.name ||
        oldWidget.app.status != widget.app.status ||
        oldWidget.processPath != widget.processPath) {
      _resolve();
    }
  }

  void _resolve() {
    _icon = system.isAndroid && widget.app.status == 'package'
        ? app
              .getPackageIcon(widget.app.name, defaultIfMissing: false)
              .timeout(const Duration(seconds: 2))
              .catchError((_) => null)
        : system.isDesktop &&
              widget.app.status == 'process' &&
              widget.processPath != null
        ? (system.isWindows ? processIcon : _desktopIcons)
              .get(widget.processPath!)
              .timeout(const Duration(seconds: 2))
              .catchError((_) => null)
        : null;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 36,
    height: 36,
    child: FutureBuilder<Uint8List?>(
      key: ObjectKey(_icon),
      future: _icon,
      builder: (context, snapshot) {
        Widget fallback() => Icon(
          widget.app.key == 'unknown'
              ? Icons.help_outline_rounded
              : widget.app.status == 'shared'
              ? Icons.workspaces_rounded
              : Icons.apps_rounded,
          color: Theme.of(context).colorScheme.primary,
        );
        if (snapshot.data == null) return fallback();
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            snapshot.data!,
            cacheWidth: 96,
            cacheHeight: 96,
            errorBuilder: (_, _, _) => fallback(),
          ),
        );
      },
    ),
  );
}
