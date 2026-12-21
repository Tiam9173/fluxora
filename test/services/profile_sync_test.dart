import 'dart:async';

import 'package:fluxora/models/profile.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'overlapping batches share queued work and preserve failure order',
    () async {
      final queue = ProfileSyncQueue(limit: 2);
      final sources = [
        for (final id in ['one', 'two', 'three', 'four'])
          Profile(
            id: id,
            url: 'https://example.invalid/$id',
            autoUpdateDuration: Duration.zero,
          ),
      ];
      final gate = Completer<void>();
      final downloads = <String>[];
      final busy = <String>{};
      var peak = 0;
      Future<List<ProfileSyncFailure>> run(Iterable<Profile> profiles) =>
          syncRemoteProfiles(
            queue: queue,
            profiles: profiles,
            update: (profile) async {
              downloads.add(profile.id);
              if (profile.id == 'one') await gate.future;
              if (profile.id != 'two') throw StateError('synthetic failure');
            },
            setUpdating: (id, value) {
              expect(value ? busy.add(id) : busy.remove(id), isTrue);
              if (busy.length > peak) peak = busy.length;
            },
          );
      final a = run(sources);
      final b = run([sources[2], sources[0].copyWith(isUpdating: true)]);
      expect(downloads, ['one', 'two']);
      await Future<void>.delayed(Duration.zero);
      expect(downloads, ['one', 'two', 'three', 'four']);
      gate.complete();
      expect((await a).map((x) => x.profile.id), ['one', 'three', 'four']);
      expect((await b).map((x) => x.profile.id), ['three', 'one']);
      expect(peak, 2);
      expect(busy, isEmpty);
      expect(downloads, hasLength(4));
      expect(await run([sources[1]]), isEmpty);
      expect(downloads.last, 'two');
      expect(downloads, hasLength(5));
    },
  );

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
