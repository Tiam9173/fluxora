import 'dart:async';
import 'dart:collection';

import '../enum/enum.dart';
import '../models/profile.dart';

typedef ProfileSyncFailure = ({Profile profile, Object error});

/// Reserve queued members up front. Starting another sync while one is
/// downloading must neither enqueue the same member nor clear its busy flag.
class ProfileSyncQueue {
  ProfileSyncQueue({this.limit = 3}) : assert(limit > 0);

  final int limit;
  final _pending = <String, Future<ProfileSyncFailure?>>{};
  final _queue = Queue<Future<void> Function()>();
  int _active = 0;

  Future<ProfileSyncFailure?> _schedule(
    Profile profile,
    Future<void> Function(Profile profile) update,
    void Function(String id, bool value) setUpdating,
  ) {
    final pending = _pending[profile.id];
    if (pending != null) return pending;
    if (profile.isUpdating) return Future.value(null);
    final result = Completer<ProfileSyncFailure?>();
    _pending[profile.id] = result.future;
    _queue.add(() async {
      try {
        setUpdating(profile.id, true);
        try {
          await update(profile);
        } finally {
          setUpdating(profile.id, false);
        }
        result.complete(null);
      } catch (error) {
        result.complete((profile: profile, error: error));
      } finally {
        _pending.remove(profile.id);
        _active--;
        _pump();
      }
    });
    _pump();
    return result.future;
  }

  void _pump() {
    while (_active < limit && _queue.isNotEmpty) {
      _active++;
      unawaited(_queue.removeFirst()());
    }
  }
}

Future<List<ProfileSyncFailure>> syncRemoteProfiles({
  required Iterable<Profile> profiles,
  required Future<void> Function(Profile profile) update,
  required void Function(String profileId, bool isUpdating) setUpdating,
  ProfileSyncQueue? queue,
}) async {
  final scheduler = queue ?? ProfileSyncQueue(limit: 1);
  final ids = <String>{};
  final results = await Future.wait([
    for (final profile in profiles)
      if (profile.type == ProfileType.url && ids.add(profile.id))
        scheduler._schedule(profile, update, setUpdating),
  ]);
  // Future.wait preserves the display order independently of completion order.
  return results.nonNulls.toList();
}
