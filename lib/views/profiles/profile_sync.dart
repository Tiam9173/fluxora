import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/profile_sync_feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared work belongs to the provider container, not the initiating page.
final profileSyncSessionProvider = Provider((ref) {
  final session = ProfileSyncSession();
  ref.listen(
    profilesProvider,
    (_, next) => session.observe(next),
    fireImmediately: true,
  );
  ref.onDispose(session.dispose);
  return session;
});

class ProfileSyncSession {
  final queue = ProfileSyncQueue();
  Future<void>? _fullSync;
  var _identities =
      <String, ({String requestKey, Object token, Object incarnation})>{};
  bool disposed = false;
  int _generation = 0;
  int _activeBatches = 0;
  int _nextBatchId = 0;
  final _batches = <int, _ProfileSyncBatch>{};
  ProfileSyncProgressOverlay? _progress;
  final _busyProfiles = <String, ({Profile profile, Object incarnation})>{};

  Future<void> runFullSync(Future<void> Function() action) {
    final active = _fullSync;
    if (active != null) return active;

    late final Future<void> tracked;
    tracked = Future<void>.sync(action).whenComplete(() {
      if (identical(_fullSync, tracked)) _fullSync = null;
    });
    _fullSync = tracked;
    return tracked;
  }

  void observe(Iterable<Profile> profiles) {
    if (disposed) return;
    final next =
        <String, ({String requestKey, Object token, Object incarnation})>{};
    for (final profile in profiles) {
      final requestKey = profileSyncRequestKey(profile);
      final previous = _identities[profile.id];
      final sameSource = previous?.requestKey == requestKey;
      next[profile.id] = (
        requestKey: requestKey,
        token: sameSource ? previous!.token : Object(),
        incarnation: previous?.incarnation ?? Object(),
      );
      final busy = _busyProfiles[profile.id];
      if (busy != null &&
          identical(busy.incarnation, next[profile.id]!.incarnation)) {
        if (profile.isUpdating) {
          _busyProfiles[profile.id] = (
            profile: profile,
            incarnation: busy.incarnation,
          );
        } else {
          _busyProfiles.remove(profile.id);
        }
      }
    }
    _busyProfiles.removeWhere((id, _) => !next.containsKey(id));
    _identities = next;
  }

  Map<String, Object?> capture(Iterable<Profile> profiles) => {
    for (final profile in profiles) profile.id: _identities[profile.id]?.token,
  };

  bool isCurrent(String id, String key, Map<String, Object?> tokens) =>
      !disposed &&
      _identities[id]?.requestKey == key &&
      identical(_identities[id]?.token, tokens[id]);

  ProfileSyncReport normalize(
    ProfileSyncReport report,
    Map<String, Object?> tokens,
  ) => ProfileSyncReport([
    for (final item in report.items)
      if ((item.status == ProfileSyncStatus.failed ||
              item.status == ProfileSyncStatus.updated) &&
          !isCurrent(item.id, item.requestKey, tokens))
        item.copyWith(
          status: !disposed && !_identities.containsKey(item.id)
              ? ProfileSyncStatus.removed
              : ProfileSyncStatus.changed,
        )
      else
        item,
  ], total: report.total);

  ProfileSyncBatchHandle begin(
    Iterable<Profile> profiles,
    Map<String, Object?> tokens, {
    bool announce = true,
  }) {
    if (_activeBatches++ == 0) {
      _progress?.close();
      _progress = ProfileSyncProgressOverlay(
        globalState.navigatorKey.currentState?.overlay,
      );
      _generation++;
      _batches.clear();
    }
    final id = _nextBatchId++;
    _batches[id] = _ProfileSyncBatch(
      ids: profiles.map((profile) => profile.id).toList(growable: false),
      tokens: Map.of(tokens),
      announce: announce,
    );
    return (generation: _generation, id: id);
  }

  bool ownsFeedback(int generation) => !disposed && generation == _generation;

  void progress(ProfileSyncBatchHandle handle, ProfileSyncReport report) {
    if (!ownsFeedback(handle.generation)) return;
    final batch = _batches[handle.id];
    if (batch == null) return;
    batch.report = report;
    _progress?.update(_mergeReports());
  }

  ProfileSyncCompletion? finish(
    ProfileSyncBatchHandle handle,
    ProfileSyncReport report,
  ) {
    if (!ownsFeedback(handle.generation)) return null;
    final batch = _batches[handle.id];
    if (batch == null) return null;
    batch.report = report;
    if (_activeBatches > 0) _activeBatches--;
    if (_activeBatches != 0) return null;

    final tokens = <String, Object?>{};
    for (final activeBatch in _batches.values) {
      // A retry can carry tokens from the entire original report.
      for (final id in activeBatch.ids) {
        tokens[id] = activeBatch.tokens[id];
      }
    }
    final completion = ProfileSyncCompletion(
      report: _mergeReports(),
      tokens: tokens,
      announce: _batches.values.any((batch) => batch.announce),
    );
    _batches.clear();
    _progress?.close();
    _progress = null;
    return completion;
  }

  void abandon(ProfileSyncBatchHandle handle) {
    if (!ownsFeedback(handle.generation)) return;
    if (_batches.remove(handle.id) == null) return;
    if (_activeBatches > 0) _activeBatches--;
    if (_activeBatches == 0) {
      _batches.clear();
      _progress?.close();
      _progress = null;
    }
  }

  ProfileSyncReport _mergeReports() {
    final items = <String, ProfileSyncItem?>{};
    for (final batch in _batches.values) {
      // Keep first-request order, but a newer request is pending until its
      // own receipt arrives, even if a previous batch already finished it.
      for (final id in batch.ids) {
        items[id] = null;
      }
      for (final item in batch.report?.items ?? const <ProfileSyncItem>[]) {
        items[item.id] = item;
      }
    }
    return ProfileSyncReport(items.values.nonNulls, total: items.length);
  }

  void dispose() {
    disposed = true;
    _fullSync = null;
    _activeBatches = 0;
    _batches.clear();
    _identities.clear();
    // Runtime busy flags are omitted from persisted profiles, but the current
    // config may still be used to seed a replacement ProviderContainer.
    if (_busyProfiles.isNotEmpty) {
      globalState.config = globalState.config.copyWith(
        profiles: [
          for (final profile in globalState.config.profiles)
            if (identical(_busyProfiles[profile.id]?.profile, profile))
              profile.copyWith(isUpdating: false)
            else
              profile,
        ],
      );
    }
    _busyProfiles.clear();
    _progress?.close();
    _progress = null;
  }
}

typedef ProfileSyncBatchHandle = ({int generation, int id});

class _ProfileSyncBatch {
  _ProfileSyncBatch({
    required this.ids,
    required this.tokens,
    required this.announce,
  });

  final List<String> ids;
  final Map<String, Object?> tokens;
  final bool announce;
  ProfileSyncReport? report;
}

class ProfileSyncCompletion {
  const ProfileSyncCompletion({
    required this.report,
    required this.tokens,
    required this.announce,
  });

  final ProfileSyncReport report;
  final Map<String, Object?> tokens;
  final bool announce;
}

Future<void> syncProfileSources(
  BuildContext context,
  Iterable<Profile> sources,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final session = container.read(profileSyncSessionProvider);
  final updateController = globalState.appController.updateProfileWithInsights;
  final profiles = List<Profile>.of(sources);
  final tokens = session.capture(profiles);
  final batch = session.begin(profiles, tokens);
  late final ProfileSyncReport report;
  try {
    report = await _runProfileBatch(
      container,
      session,
      profiles,
      tokens,
      batch,
      updateController,
    );
  } catch (_) {
    session.abandon(batch);
    rethrow;
  }
  final completion = session.finish(batch, report);
  if (completion == null || !session.ownsFeedback(batch.generation)) return;
  _showProfileSyncCompletion(container, session, completion, updateController);
}

Future<void> syncAllProfileSources(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final session = container.read(profileSyncSessionProvider);
  return session.runFullSync(
    () => syncProfileSources(context, container.read(profilesProvider)),
  );
}

void _showProfileSyncCompletion(
  ProviderContainer container,
  ProfileSyncSession session,
  ProfileSyncCompletion completion,
  Future<SubscriptionChangeSummary?> Function(Profile profile) updateController,
) {
  if (!completion.announce) return;
  final finalReport = completion.report;
  if (finalReport.items.isEmpty ||
      finalReport.items.every(
        (item) => item.status == ProfileSyncStatus.local,
      )) {
    globalState.showNotifier(appLocalizations.syncNothingToUpdate);
    return;
  }
  showProfileSyncResult(
    finalReport,
    onDetails: () {
      if (session.disposed) return;
      showProfileSyncDetails(
        completion.report,
        normalizeReport: (previous) =>
            session.normalize(previous, completion.tokens),
        onRetry: (previous) => _retryFailedProfiles(
          container,
          session,
          previous,
          completion.tokens,
          updateController,
        ),
      );
    },
  );
}

Future<ProfileSyncReport> _runProfileBatch(
  ProviderContainer container,
  ProfileSyncSession session,
  Iterable<Profile> profiles,
  Map<String, Object?> tokens,
  ProfileSyncBatchHandle batch,
  Future<SubscriptionChangeSummary?> Function(Profile profile)
  updateController, {
  Map<String, String>? expectedRequests,
}) async {
  final busyOwners = <String, Object>{};
  Profile? current(String id) =>
      session.disposed ? null : container.read(profilesProvider).getProfile(id);
  return syncProfileBatch(
    profiles: profiles,
    queue: session.queue,
    expectedRequests: expectedRequests,
    readCurrent: current,
    isCurrent: (id, key) => session.isCurrent(id, key, tokens),
    update: (_) async {},
    updateWithInsights: (source) async {
      final latest = current(source.id);
      if (latest == null) {
        throw ProfileSyncSourceException(ProfileSyncStatus.removed);
      }
      if (!session.isCurrent(
        source.id,
        profileSyncRequestKey(source),
        tokens,
      )) {
        throw ProfileSyncSourceException(ProfileSyncStatus.changed);
      }
      return updateController(latest.copyWith(isUpdating: false));
    },
    setUpdating: (id, updating) {
      final latest = current(id);
      // A completed old request must not clear a newly created source's flag.
      if (updating && session._identities[id] != null) {
        busyOwners[id] = session._identities[id]!.incarnation;
      }
      if (latest != null &&
          identical(session._identities[id]?.incarnation, busyOwners[id]) &&
          latest.isUpdating != updating) {
        Profile? updated;
        container.read(profilesProvider.notifier).updateProfile(id, (profile) {
          if (updating) {
            updated = profile.copyWith(isUpdating: true);
            return updated!;
          }
          final owner = session._identities[id]?.incarnation;
          if (!identical(owner, busyOwners[id])) return profile;
          updated = profile.copyWith(isUpdating: false);
          return updated!;
        });
        if (updating && updated != null) {
          session._busyProfiles[id] = (
            profile: updated!,
            incarnation: busyOwners[id]!,
          );
        } else {
          session._busyProfiles.remove(id);
        }
      }
    },
    onProgress: (report) => session.progress(batch, report),
  );
}

Future<ProfileSyncReport> _retryFailedProfiles(
  ProviderContainer container,
  ProfileSyncSession session,
  ProfileSyncReport previous,
  Map<String, Object?> tokens,
  Future<SubscriptionChangeSummary?> Function(Profile profile) updateController,
) async {
  final normalized = session.normalize(previous, tokens);
  final retries = normalized.items
      .where((item) => item.status == ProfileSyncStatus.failed)
      .toList(growable: false);
  if (session.disposed || retries.isEmpty) return normalized;

  final currentItems = container.read(profilesProvider);
  final currentProfiles = <Profile>[];
  for (final item in retries) {
    final current = currentItems.getProfile(item.id);
    if (current != null) currentProfiles.add(current);
  }
  final batch = session.begin(currentProfiles, tokens, announce: false);
  late final ProfileSyncReport retried;
  try {
    retried = await _runProfileBatch(
      container,
      session,
      currentProfiles,
      tokens,
      batch,
      updateController,
      expectedRequests: {for (final item in retries) item.id: item.requestKey},
    );
  } catch (_) {
    session.abandon(batch);
    rethrow;
  }
  final completion = session.finish(batch, retried);
  if (completion != null && session.ownsFeedback(batch.generation)) {
    _showProfileSyncCompletion(
      container,
      session,
      completion,
      updateController,
    );
  }
  final replacements = {for (final item in retried.items) item.id: item};
  return ProfileSyncReport([
    for (final item in normalized.items) replacements[item.id] ?? item,
  ], total: previous.total);
}
