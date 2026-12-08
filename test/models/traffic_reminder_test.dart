import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import '../support/traffic_fixture.dart';

class _ReminderStorage extends InMemorySharedPreferencesStore {
  _ReminderStorage() : super.empty();
  bool fail = false;
  int writes = 0;
  @override
  Future<bool> setValue(String type, String key, Object value) async {
    writes++;
    return fail ? false : super.setValue(type, key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('A01 A02 default off and exact positive integer quota validation', () {
    expect(const TrafficReminderSettings().enabled, false);
    expect(const TrafficReminderSettings().limitBytes, null);
    expect(parseTrafficLimitGiB('1'), 1073741824);
    expect(parseTrafficLimitGiB('0.5'), 536870912);
    for (final input in [
      '',
      '-1',
      '0',
      'NaN',
      'Infinity',
      '1e3',
      '999999999999999999999',
    ]) {
      expect(parseTrafficLimitGiB(input), isNull);
    }
  });
  test(
    'A03 A04 clamped 1/28/29/30/31 cycles cover leap and year boundaries',
    () {
      for (final year in [2023, 2024, 2026, 2027]) {
        for (var month = 1; month <= 12; month++) {
          for (final day in [1, 28, 29, 30, 31]) {
            for (var d = 1; d <= DateTime(year, month + 1, 0).day; d++) {
              final now = DateTime(year, month, d, 12);
              final cycle = TrafficReminderCycle.at(now, day);
              expect(cycle.start.isAfter(now), false);
              expect(cycle.end.isAfter(now), true);
              final next = TrafficReminderCycle.at(cycle.end, day);
              expect(next.start, cycle.end);
            }
          }
        }
      }
      final feb = TrafficReminderCycle.at(DateTime(2024, 2, 29), 31);
      expect(feb.start, DateTime(2024, 2, 29));
      expect(feb.end, DateTime(2024, 3, 31));
    },
  );
  TrafficReminderUsage usage(int value, {bool complete = true}) =>
      TrafficReminderUsage(
        TrafficReminderCycle.at(DateTime(2026, 12, 8), 1),
        TrafficBytes(0, value),
        complete,
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 8),
      );
  const settings = TrafficReminderSettings(enabled: true, limitBytes: 1000);
  test(
    'A05 A06 atomic dedup survives restart, concurrent claims and setting changes',
    () async {
      Future<SharedPreferences> prefs() => SharedPreferences.getInstance();
      final store = TrafficReminderStore(loadPreferences: prefs);
      await store.save(settings);
      final claims = await Future.wait([
        store.claim(usage(800), settings),
        store.claim(usage(800), settings),
      ]);
      expect(claims.expand((v) => v), [80]);
      final reopened = TrafficReminderStore(loadPreferences: prefs);
      expect(await reopened.claim(usage(800), await reopened.load()), isEmpty);
      expect(await reopened.claim(usage(1000), settings), [100]);
      const changed = TrafficReminderSettings(enabled: true, limitBytes: 2000);
      await reopened.save(changed);
      expect(await reopened.claim(usage(1000), settings), isEmpty);
      expect(await reopened.claim(usage(1600), changed), [80]);
      await reopened.save(settings);
      expect(await reopened.claim(usage(1000), settings), isEmpty);
      await reopened.save(const TrafficReminderSettings(limitBytes: 1000));
      expect(await reopened.claim(usage(1000), settings), isEmpty);
    },
  );
  test('A08 missing/partial/stale/warning/retention records cannot alert', () {
    final now = DateTime(2026, 12, 1, 12);
    Map<String, dynamic> valid() {
      final data = trafficFixture(empty: true);
      data['since'] = DateTime(2026, 12, 1).toIso8601String();
      data['updated'] = now.toIso8601String();
      data['global'] = {
        'total': {'up': 400, 'down': 600},
        'unassigned': {'up': 0, 'down': 0},
        'partial': false,
        'days': {
          '2026-12-01': {
            'up': 400,
            'down': 600,
            'first': data['since'],
            'last': data['updated'],
            'partial': false,
          },
        },
      };
      return data;
    }

    expect(
      TrafficReminderUsage.evaluate(
        TrafficLedger.fromJson(valid()),
        settings,
        now,
      ).reached(settings),
      [80, 100],
    );
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (j) => j['enabled'] = false,
      (j) => (j['global'] as Map)['partial'] = true,
      (j) => (j['global'] as Map)['days'] = {},
      (j) => j['warning'] = 'write_failed',
      (j) => j['retainedFrom'] = '2026-12-02',
      (j) => j['updated'] = now
          .subtract(const Duration(minutes: 1))
          .toIso8601String(),
      (j) =>
          j['updated'] = now.add(const Duration(minutes: 1)).toIso8601String(),
      (j) => j['updated'] = now
          .add(const Duration(microseconds: 1))
          .toIso8601String(),
      (j) => j['since'] = now.toIso8601String(),
    ]) {
      final data = valid();
      mutate(data);
      expect(
        TrafficReminderUsage.evaluate(
          TrafficLedger.fromJson(data),
          settings,
          now,
        ).reached(settings),
        isEmpty,
      );
    }
    expect(
      TrafficReminderUsage.evaluate(
        TrafficLedger.fromJson(valid()),
        settings,
        now,
        healthy: false,
      ).reached(settings),
      isEmpty,
    );
    expect(usage(1000, complete: false).reached(settings), isEmpty);
  });
  test(
    'A06 start-day changes keep independent deduplication markers',
    () async {
      final store = TrafficReminderStore(
        loadPreferences: SharedPreferences.getInstance,
      );
      await store.save(settings);
      expect(await store.claim(usage(800), settings), [80]);
      const changed = TrafficReminderSettings(
        enabled: true,
        limitBytes: 1000,
        startDay: 8,
      );
      final changedUsage = TrafficReminderUsage(
        TrafficReminderCycle.at(DateTime(2026, 12, 8), 8),
        const TrafficBytes(0, 800),
        true,
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 8),
      );
      await store.save(changed);
      expect(await store.claim(changedUsage, changed), [80]);
      expect(await store.claim(changedUsage, changed), isEmpty);
      await store.save(settings);
      expect(await store.claim(usage(800), settings), isEmpty);
    },
  );
  test('A02 invalid settings cannot be persisted', () async {
    final store = TrafficReminderStore(
      loadPreferences: SharedPreferences.getInstance,
    );
    for (final invalid in [
      const TrafficReminderSettings(enabled: true),
      const TrafficReminderSettings(startDay: 32),
      const TrafficReminderSettings(limitBytes: -1),
      const TrafficReminderSettings(
        enabled: true,
        limitBytes: 1,
        nearLimit: false,
        atLimit: false,
      ),
    ]) {
      await expectLater(store.save(invalid), throwsFormatException);
    }
  });
  test(
    'A05 failed persistence cannot claim delivery; repeat observations do not write',
    () async {
      final platform = _ReminderStorage();
      SharedPreferencesStorePlatform.instance = platform;
      final prefs = await SharedPreferences.getInstance();
      final store = TrafficReminderStore(loadPreferences: () async => prefs);
      await store.save(settings);
      platform.fail = true;
      await expectLater(store.claim(usage(800), settings), throwsStateError);
      platform.fail = false;
      expect(await store.claim(usage(800), settings), [80]);
      final writes = platform.writes;
      for (var i = 0; i < 10; i++) {
        expect(await store.claim(usage(800), settings), isEmpty);
      }
      expect(platform.writes, writes);
    },
  );
  test(
    'corrupt preference remains visible as an error, not silently reset',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(TrafficReminderStore.storageKey, '{broken');
      final store = TrafficReminderStore(loadPreferences: () async => prefs);
      await expectLater(store.load(), throwsFormatException);
      await expectLater(store.save(settings), throwsFormatException);
      expect(prefs.getString(TrafficReminderStore.storageKey), '{broken');
      await store.reset();
      expect((await store.load()).enabled, false);
      expect((await store.load()).limitBytes, null);
    },
  );
}
