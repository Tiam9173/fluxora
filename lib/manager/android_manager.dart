import 'dart:async';

import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AndroidManager extends ConsumerStatefulWidget {
  final Widget child;

  const AndroidManager({super.key, required this.child});

  @override
  ConsumerState<AndroidManager> createState() => _AndroidContainerState();
}

class _AndroidContainerState extends ConsumerState<AndroidManager> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(appSettingProvider.select((state) => state.hidden), (
      prev,
      next,
    ) {
      unawaited(
        app
            .updateExcludeFromRecents(next)
            .then<void>(
              (applied) {
                if (applied != true) {
                  debugPrint('Could not apply recent-task visibility: $next');
                }
              },
              onError: (Object error, StackTrace stackTrace) {
                debugPrint('Could not apply recent-task visibility: $error');
              },
            ),
      );
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
