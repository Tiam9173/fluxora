import '../enum/enum.dart';
import '../models/profile.dart';

typedef ProfileSyncFailure = ({Profile profile, Object error});

Future<List<ProfileSyncFailure>> syncRemoteProfiles({
  required Iterable<Profile> profiles,
  required Future<void> Function(Profile profile) update,
  required void Function(String profileId, bool isUpdating) setUpdating,
}) async {
  final updatedIds = <String>{};
  final failures = <ProfileSyncFailure>[];

  for (final profile in profiles) {
    if (profile.type != ProfileType.url ||
        profile.isUpdating ||
        !updatedIds.add(profile.id)) {
      continue;
    }
    setUpdating(profile.id, true);
    try {
      await update(profile);
    } catch (error) {
      failures.add((profile: profile, error: error));
    } finally {
      setUpdating(profile.id, false);
    }
  }

  return failures;
}
