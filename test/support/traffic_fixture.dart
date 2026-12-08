import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/services/traffic_insights.dart';

// DEMO_DATA: deterministic synthetic byte observations, never product defaults.
Map<String, dynamic> trafficFixture({bool apps = true, bool empty = false}) {
  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day - 35, 12);
  final days = <String, dynamic>{},
      hours = <String, dynamic>{},
      months = <String, dynamic>{};
  var up = 0, down = 0;
  Map<String, dynamic> bytes(int u, int d) => {'up': u, 'down': d};
  Map<String, dynamic> bucket(int u, int d, DateTime at) => {
    ...bytes(u, d),
    'first': at.toIso8601String(),
    'last': at.add(const Duration(seconds: 5)).toIso8601String(),
    'partial': true,
  };
  if (!empty) {
    for (var i = 0; i < 36; i++) {
      final at = DateTime(start.year, start.month, start.day + i, 12);
      final u = (i + 1) * 320000, d = (i % 7 + 1) * 1800000;
      up += u;
      down += d;
      final k = trafficDayKey(at);
      days[k] = bucket(u, d, at);
      hours['${k}T12'] = bucket(u, d, at);
      final m = k.substring(0, 7);
      final old = months[m];
      months[m] = bucket(
        (old?['up'] as int? ?? 0) + u,
        (old?['down'] as int? ?? 0) + d,
        at,
      );
    }
  }
  Map<String, dynamic> history(int divisor) => {
    'total': bytes(up ~/ divisor, down ~/ divisor),
    'unassigned': bytes(0, 0),
    'partial': true,
    'days': days.map(
      (k, v) => MapEntry(k, {
        ...v as Map,
        'up': (v['up'] as int) ~/ divisor,
        'down': (v['down'] as int) ~/ divisor,
      }),
    ),
    'hours': divisor == 1 ? hours : {},
    'months': months.map(
      (k, v) => MapEntry(k, {
        ...v as Map,
        'up': (v['up'] as int) ~/ divisor,
        'down': (v['down'] as int) ~/ divisor,
      }),
    ),
  };
  return {
    'version': 1,
    'enabled': true,
    'since': start.toIso8601String(),
    'updated': today.toIso8601String(),
    'sessionSince': DateTime(
      today.year,
      today.month,
      today.day,
      10,
    ).toIso8601String(),
    'appsSince': start.toIso8601String(),
    'appsEnabled': apps,
    'appsPartial': true,
    'session': bytes(empty ? 0 : 2600000, empty ? 0 : 18200000),
    'global': history(1),
    'sessionPoints': empty
        ? []
        : [
            for (var i = 0; i < 24; i++)
              {
                'at': today
                    .subtract(Duration(seconds: (24 - i) * 5))
                    .toIso8601String(),
                ...bytes((i % 5 + 1) * 18000, (i % 7 + 1) * 28000),
              },
          ],
    'apps': !apps || empty
        ? {}
        : {
            for (final (key, name, divisor) in [
              ('demo-browser', 'DEMO Browser', 2),
              ('demo-messenger', 'DEMO Messenger', 3),
              ('unknown', 'unknown', 6),
            ])
              key: {
                'key': key,
                'name': name,
                'status': key == 'unknown' ? 'unattributed' : 'process',
                'since': start.toIso8601String(),
                'history': history(divisor),
                'session': bytes(2600000 ~/ divisor, 18200000 ~/ divisor),
              },
          },
  };
}

class FixtureTrafficRepository implements TrafficRepository {
  Map<String, dynamic> data;
  bool online;
  String? error;
  final List<String> actions = [];
  int reads = 0;
  FixtureTrafficRepository({
    bool apps = true,
    bool empty = false,
    this.online = true,
    this.error,
  }) : data = trafficFixture(apps: apps, empty: empty);
  @override
  Future<TrafficSnapshot> read() async {
    reads++;
    return TrafficSnapshot(
      ledger: TrafficLedger.fromJson(data),
      online: online,
      error: error,
    );
  }

  @override
  Future<TrafficSnapshot> change(
    String action, {
    bool? enabled,
    String? key,
  }) async {
    actions.add(action);
    if (action == 'recording') data['enabled'] = enabled;
    if (action == 'apps') data['appsEnabled'] = enabled;
    if (action == 'resetSession') data['session'] = {'up': 0, 'down': 0};
    if (action == 'clearApps') {
      if (key == null) {
        data['apps'] = {};
      } else {
        (data['apps'] as Map).remove(key);
      }
    }
    if (action == 'clearGlobal') {
      data['global'] = trafficFixture(empty: true)['global'];
    }
    return read();
  }
}
