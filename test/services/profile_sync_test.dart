import 'dart:async';
import 'dart:convert';

import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/models/profile.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'shared source work produces exactly one shared insight summary',
    () async {
      final source = Profile(
        id: 'insight-shared',
        url: 'https://example.invalid/insight-shared',
        autoUpdateDuration: Duration.zero,
      );
      final gate = Completer<void>();
      final queue = ProfileSyncQueue(limit: 3);
      var comparisons = 0;
      Future<ProfileSyncReport> run() => syncProfileBatch(
        profiles: [source],
        queue: queue,
        update: (_) async {},
        updateWithInsights: (_) async {
          comparisons++;
          await gate.future;
          return const SubscriptionChangeSummary(
            status: SubscriptionChangeStatus.compared,
            beforeCount: 1,
            afterCount: 2,
            added: 1,
            removed: 0,
            modified: 0,
            renamed: 0,
            unchanged: 1,
          );
        },
        setUpdating: (_, _) {},
      );

      final first = run();
      final second = run();
      await Future<void>.delayed(Duration.zero);
      expect(comparisons, 1);
      gate.complete();
      final reports = await Future.wait([first, second]);
      expect(reports.map((report) => report.items.single.changes?.added), [
        1,
        1,
      ]);
      expect(reports.last.items.single.shared, isTrue);
      expect(comparisons, 1);
    },
  );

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

  test(
    'structured receipts distinguish local, busy, removed and changed',
    () async {
      final remote = Profile(
        id: 'remote',
        label: 'same-name',
        url: 'https://example.invalid/sub',
        autoUpdateDuration: Duration.zero,
      );
      final local = Profile(
        id: 'local',
        label: 'same-name',
        autoUpdateDuration: Duration.zero,
      );
      final busy = remote.copyWith(id: 'busy', isUpdating: true);
      final removed = remote.copyWith(id: 'removed');
      final changed = remote.copyWith(id: 'changed');
      final changedNow = changed.copyWith(url: 'https://example.invalid/new');
      final calls = <String>[];
      final report = await syncProfileBatch(
        profiles: [remote, local, busy, removed, changed, remote],
        update: (profile) async => calls.add(profile.id),
        setUpdating: (_, _) {},
        readCurrent: (id) => switch (id) {
          'removed' => null,
          'changed' => changedNow,
          _ => [remote, local, busy].firstWhere((profile) => profile.id == id),
        },
      );

      expect(calls, ['remote']);
      expect(report.items.map((item) => item.id), [
        'remote',
        'local',
        'busy',
        'removed',
        'changed',
      ]);
      expect(report.items.map((item) => item.status), [
        ProfileSyncStatus.updated,
        ProfileSyncStatus.local,
        ProfileSyncStatus.busy,
        ProfileSyncStatus.removed,
        ProfileSyncStatus.changed,
      ]);
      expect(report.updated, 1);
      expect(report.failed, 0);
      expect(report.skipped, 4);
    },
  );

  test(
    'same-source overlapping batch shares the actual failure receipt',
    () async {
      final source = Profile(
        id: 'shared',
        label: 'https://private.invalid/profile?token=synthetic',
        url: 'https://private.invalid/profile?token=synthetic',
        autoUpdateDuration: Duration.zero,
      );
      final queue = ProfileSyncQueue(limit: 1);
      final gate = Completer<void>();
      final entered = Completer<void>();
      var calls = 0;
      Future<ProfileSyncReport> run() => syncProfileBatch(
        profiles: [source],
        queue: queue,
        isCurrent: (_, _) => true,
        update: (_) async {
          calls++;
          entered.complete();
          await gate.future;
          throw StateError('https://private.invalid/?token=synthetic');
        },
        setUpdating: (_, _) {},
      );
      final first = run();
      await entered.future;
      final second = run();
      gate.complete();
      final a = await first;
      final b = await second;
      expect(calls, 1);
      expect(a.items.single.status, ProfileSyncStatus.failed);
      expect(b.items.single.status, ProfileSyncStatus.failed);
      expect(b.items.single.shared, isTrue);
      expect(a.items.single.issue, ProfileSyncIssue.unknown);
      expect(a.items.single.label, isEmpty);
      expect(a.items.single.toString(), isNot(contains('private.invalid')));
      expect(a.items.single.toString(), isNot(contains('synthetic')));
    },
  );

  test(
    'same request parameters never share an invalidated source revision',
    () async {
      const source = Profile(
        id: 'recreated',
        url: 'https://example.invalid/synthetic-source',
        autoUpdateDuration: Duration.zero,
      );
      final queue = ProfileSyncQueue(limit: 1);
      final gate = Completer<void>();
      var revision = Object();
      var calls = 0;
      Future<ProfileSyncReport> run() {
        final expectedRevision = revision;
        return syncProfileBatch(
          profiles: [source],
          queue: queue,
          readCurrent: (_) => source,
          isCurrent: (_, _) => identical(revision, expectedRevision),
          update: (_) async {
            calls++;
            await gate.future;
            throw StateError('synthetic obsolete request failure');
          },
          setUpdating: (_, _) {},
        );
      }

      final original = run();
      // Deletion/recreation or editing away and back changes the source token,
      // even when all download parameters are equal again.
      revision = Object();
      final replacement = await run();
      expect(replacement.items.single.status, ProfileSyncStatus.changed);
      expect(replacement.items.single.shared, isFalse);
      expect(replacement.retryIds, isEmpty);
      expect(calls, 1);
      gate.complete();
      expect((await original).items.single.status, ProfileSyncStatus.failed);
    },
  );

  test(
    'retry snapshot detects a changed source and makes no request',
    () async {
      final old = Profile(
        id: 'retry',
        label: 'fixture',
        url: 'https://example.invalid/old',
        autoUpdateDuration: Duration.zero,
      );
      final current = old.copyWith(url: 'https://example.invalid/new');
      var calls = 0;
      final report = await syncProfileBatch(
        profiles: [old],
        expectedRequests: {'retry': profileSyncRequestKey(old)},
        readCurrent: (_) => current,
        update: (_) async => calls++,
        setUpdating: (_, _) {},
      );
      expect(report.items.single.status, ProfileSyncStatus.changed);
      expect(report.retryIds, isEmpty);
      expect(calls, 0);
    },
  );

  test('progress reports actual completed counts in source order', () async {
    final sources = [
      for (final id in ['first', 'second', 'third'])
        Profile(
          id: id,
          url: 'https://example.invalid/$id',
          autoUpdateDuration: Duration.zero,
        ),
    ];
    final gates = {
      for (final id in ['first', 'second', 'third']) id: Completer<void>(),
    };
    final progress = <ProfileSyncReport>[];
    final future = syncProfileBatch(
      profiles: sources,
      queue: ProfileSyncQueue(limit: 3),
      update: (profile) async => gates[profile.id]!.future,
      setUpdating: (_, _) {},
      onProgress: progress.add,
    );
    gates['third']!.complete();
    await Future<void>.delayed(Duration.zero);
    gates['first']!.complete();
    await Future<void>.delayed(Duration.zero);
    gates['second']!.complete();
    final result = await future;
    expect(result.items.map((item) => item.id), ['first', 'second', 'third']);
    expect(progress.map((entry) => entry.completed), [0, 1, 2, 3]);
    expect(progress.last.items.map((item) => item.id), [
      'first',
      'second',
      'third',
    ]);
  });

  test('large synthetic batches start one request per unique source', () async {
    final rows = <Map<String, int>>[];
    for (final size in [1, 10, 50, 200]) {
      var requests = 0;
      var notifications = 0;
      var active = 0;
      var peak = 0;
      final busy = <String>{};
      final elapsed = Stopwatch()..start();
      final profiles = [
        for (var index = 0; index < size; index++)
          Profile(
            id: '$size-$index',
            label: 'synthetic-$index',
            url: 'https://example.invalid/$size/$index',
            autoUpdateDuration: Duration.zero,
          ),
      ];
      final report = await syncProfileBatch(
        profiles: [...profiles, ...profiles],
        queue: ProfileSyncQueue(limit: 3),
        update: (_) async {
          requests++;
          active++;
          if (active > peak) peak = active;
          await Future<void>.delayed(Duration.zero);
          active--;
        },
        setUpdating: (id, value) {
          if (value) {
            busy.add(id);
          } else {
            busy.remove(id);
          }
        },
        onProgress: (_) => notifications++,
      );
      elapsed.stop();
      expect(report.updated, size);
      expect(requests, size);
      expect(notifications, size + 1);
      expect(peak, size < 3 ? size : 3);
      expect(busy, isEmpty);
      expect(active, 0);
      rows.add({
        'sources': size,
        'requests': requests,
        'duplicateRequests': requests - size,
        'sharedReceipts': report.items.where((item) => item.shared).length,
        'peakActive': peak,
        'notifications': notifications,
        'busyAfter': busy.length,
        'elapsedMicroseconds': elapsed.elapsedMicroseconds,
      });
    }
    // ignore: avoid_print
    print('R38_SYNTHETIC_SYNC ${jsonEncode(rows)}');
  });

  test('friendly names remain distinct from unsafe diagnostic labels', () {
    expect(
      profileSyncSafeLabel('Friendly subscription 1'),
      'Friendly subscription 1',
    );
    expect(profileSyncSafeLabel('同名订阅'), '同名订阅');
    for (final value in [
      'https://private.invalid/?token=SYNTHETIC',
      'Authorization: Bearer SYNTHETIC',
      'AGE-SECRET-KEY-SYNTHETIC',
      r'C:\Users\private\subscription',
      '/home/private/subscription',
      'name\nSYNTHETIC',
      '0123456789abcdef0123456789abcdef',
      '192.0.2.6',
      'name-secret.invalid',
      '12345678-1234-1234-1234-123456789012',
      '名称' * 129,
    ]) {
      expect(profileSyncSafeLabel(value), isEmpty);
    }
  });
}
