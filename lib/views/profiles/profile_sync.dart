import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _queue = ProfileSyncQueue();

/// Keep the provider alive even if the user leaves the initiating page.
Future<void> syncProfileSources(
  BuildContext context,
  Iterable<Profile> sources,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final keepAlive = container.listen(profilesProvider, (_, _) {});
  final notifier = container.read(profilesProvider.notifier);
  final controller = globalState.appController;
  final started = <String>{};
  try {
    final errors = await syncRemoteProfiles(
      profiles: sources,
      queue: _queue,
      update: (source) async {
        // A queued download must not recreate a deleted subscription or
        // download from its previous URL after an edit.
        final current = container.read(profilesProvider).getProfile(source.id);
        if (current == null || current.url != source.url) {
          throw StateError(appLocalizations.syncFailed);
        }
        await controller.updateProfile(current.copyWith(isUpdating: false));
      },
      setUpdating: (id, updating) {
        if (updating) started.add(id);
        final current = container.read(profilesProvider).getProfile(id);
        if (current != null && current.isUpdating != updating) {
          notifier.updateProfile(id, (p) => p.copyWith(isUpdating: updating));
        }
      },
    );
    // Other views await the same receipt. Report a failure only at its origin.
    errors.removeWhere((failure) => !started.contains(failure.profile.id));
    if (errors.isNotEmpty) {
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(
          text: errors
              .map(
                (failure) => redactDiagnosticText(
                  '${failure.profile.label ?? failure.profile.id}: '
                  '${failure.error.formatError}',
                ),
              )
              .join('\n'),
        ),
        cancelable: false,
      );
    }
  } finally {
    keepAlive.close();
  }
}
