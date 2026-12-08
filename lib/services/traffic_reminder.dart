import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';
import 'package:fluxora/common/preferences.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/models/traffic_insights.dart';

/// A local preference, separate from the ledger and configuration backups.
/// No timer, Core command, system notification permission or network operation.
class TrafficReminderStore {
  static const storageKey = 'trafficInsightsReminderV3';
  static final _lock = Lock();
  final Future<SharedPreferences?> Function() _preferences;
  TrafficReminderStore({Future<SharedPreferences?> Function()? loadPreferences})
    : _preferences =
          loadPreferences ??
          (() => preferences.sharedPreferencesCompleter.future);

  Map<String, dynamic> _read(SharedPreferences prefs) {
    final raw = prefs.getString(storageKey);
    if (raw == null) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('Unknown reminder version');
    }
    return json;
  }

  Future<TrafficReminderSettings> load() async {
    final prefs = await _preferences();
    if (prefs == null) throw StateError('Preferences unavailable');
    final data = _read(prefs);
    final settings = data.isEmpty
        ? const TrafficReminderSettings()
        : TrafficReminderSettings.fromJson(
            data['settings'] as Map<String, dynamic>,
          );
    if (!settings.valid) throw const FormatException('Invalid saved reminder');
    return settings;
  }

  Future<void> _write(
    SharedPreferences prefs,
    Map<String, dynamic> data,
  ) async {
    final previous = prefs.getString(storageKey);
    if (!await prefs.setString(storageKey, jsonEncode(data))) {
      // SharedPreferences updates its cache even on a failed persistence.
      // Reload disk so a later claim cannot treat an unsaved marker as durable.
      await prefs.reload();
      throw StateError(
        'Reminder could not be saved (${previous == null ? 'new' : 'existing'})',
      );
    }
  }

  Future<void> save(TrafficReminderSettings settings) =>
      _lock.synchronized(() async {
        if (!settings.valid) throw const FormatException('Invalid reminder');
        final prefs = await _preferences();
        if (prefs == null) throw StateError('Preferences unavailable');
        final data = _read(prefs);
        await _write(prefs, {
          ...data,
          'version': 1,
          'settings': settings.toJson(),
        });
      });

  /// Explicit recovery only; never touches Core's history or user connections.
  Future<void> reset() => _lock.synchronized(() async {
    final prefs = await _preferences();
    if (prefs == null) throw StateError('Preferences unavailable');
    await _write(prefs, {
      'version': 1,
      'settings': const TrafficReminderSettings().toJson(),
    });
  });

  /// Commit deduplication before delivery; no writes on unchanged observations.
  Future<List<int>> claim(
    TrafficReminderUsage usage,
    TrafficReminderSettings expected,
  ) async {
    final thresholds = usage.reached(expected);
    if (thresholds.isEmpty) return [];
    return _lock.synchronized(() async {
      final prefs = await _preferences();
      if (prefs == null) throw StateError('Preferences unavailable');
      final data = _read(prefs);
      if (jsonEncode(data['settings']) != jsonEncode(expected.toJson())) {
        return [];
      }
      final cycles = Map<String, dynamic>.from(data['fired'] as Map? ?? {});
      // Keep current and adjacent cycles for calendar/clock changes; bounded to
      // 13 months. If the cap is reached, suppress delivery rather than duplicate.
      final cutoff = trafficDayKey(
        DateTime(usage.cycle.start.year, usage.cycle.start.month - 13),
      );
      cycles.removeWhere((k, _) => k.compareTo(cutoff) < 0);
      final seen = Set<String>.from(cycles[usage.cycle.key] as List? ?? []);
      final fresh = <int>[];
      for (final threshold in thresholds) {
        final key = '${expected.startDay}:${expected.limitBytes}:$threshold';
        if (!seen.contains(key) && seen.length < 512) {
          seen.add(key);
          fresh.add(threshold);
        }
      }
      if (fresh.isNotEmpty) {
        cycles[usage.cycle.key] = seen.toList();
        await _write(prefs, {...data, 'fired': cycles});
      }
      return fresh;
    });
  }
}
