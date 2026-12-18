import 'package:fluxora/models/profile.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('continues after an update failure and clears updating state', () async {
    final profiles = [
      Profile(
        id: 'failed',
        url: 'https://example.invalid/failed',
        autoUpdateDuration: Duration.zero,
      ),
      Profile(
        id: 'next',
        url: 'https://example.invalid/next',
        autoUpdateDuration: Duration.zero,
      ),
      Profile(id: 'local', autoUpdateDuration: Duration.zero),
      Profile(
        id: 'busy',
        url: 'https://example.invalid/busy',
        autoUpdateDuration: Duration.zero,
        isUpdating: true,
      ),
    ];
    final updates = <String>[];
    final statuses = <(String, bool)>[];

    final failures = await syncRemoteProfiles(
      profiles: [...profiles, profiles[1]],
      update: (profile) async {
        updates.add(profile.id);
        if (profile.id == 'failed') throw StateError('offline');
      },
      setUpdating: (id, value) => statuses.add((id, value)),
    );

    expect(updates, ['failed', 'next']);
    expect(statuses, [
      ('failed', true),
      ('failed', false),
      ('next', true),
      ('next', false),
    ]);
    expect(failures, hasLength(1));
    expect(failures.single.profile.id, 'failed');
    expect(failures.single.error, isA<StateError>());
  });
}
