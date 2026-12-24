import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/traffic_application.dart';

TrackerInfo connection({
  String id = 'c1',
  DateTime? start,
  int uid = 0,
  String path = r'C:\Apps\Demo.exe',
  int? uploadSpeed = 10,
  int? downloadSpeed = 20,
  List<String> chains = const ['DIRECT'],
  String rule = 'Process',
  String rulePayload = r'C:\Apps\Demo.exe',
  String network = 'tcp',
}) => TrackerInfo(
  id: id,
  start: start ?? DateTime.utc(2026, 1, 1),
  metadata: Metadata(uid: uid, processPath: path, network: network),
  chains: chains,
  rule: rule,
  rulePayload: rulePayload,
  uploadSpeed: uploadSpeed,
  downloadSpeed: downloadSpeed,
);

void main() {
  const windowsKey =
      'd5c114f62e8e3be682d195d9bf56ee91d64c3f1c1afe953725a20a2f30e0fad8';

  test('matches Core identity normalization and rejects weak identities', () {
    expect(
      trafficApplicationKey(
        const Metadata(uid: 0, processPath: r'C:\Apps\old\..\Demo.EXE'),
        'windows',
      ),
      windowsKey,
    );
    expect(
      trafficApplicationKey(
        const Metadata(uid: 43, processPath: r'C:\Apps\old\..\Demo.EXE'),
        'windows',
      ),
      isNot(windowsKey),
    );
    for (final metadata in [
      const Metadata(process: 'Demo.exe'),
      const Metadata(processPath: 'Demo.exe'),
      const Metadata(processPath: r'\\server\share\Demo.exe'),
      const Metadata(processPath: r'\\?\C:\Apps\Demo.exe'),
      const Metadata(processPath: 'C:\\Apps\\Demo.exe\u0000suffix'),
    ]) {
      expect(trafficApplicationKey(metadata, 'windows'), isNull);
    }
    expect(
      trafficApplicationKey(
        const Metadata(uid: 1000, processPath: '/usr/bin/demo'),
        'linux',
      ),
      isNotNull,
    );
    expect(
      trafficApplicationKey(
        const Metadata(uid: 501, processPath: '/Applications/Demo'),
        'macos',
      ),
      isNotNull,
    );
    expect(
      trafficApplicationKey(
        const Metadata(uid: 1000, processPath: '/usr/bin/demo'),
        'android',
      ),
      isNull,
    );
  });

  test('indexes one snapshot and preserves real multi-path state', () {
    final first = connection();
    final second = connection(
      id: 'c2',
      uploadSpeed: 30,
      downloadSpeed: 40,
      chains: const ['selector', 'proxy-a'],
      rule: 'Domain',
      rulePayload: 'example.test',
      network: 'udp',
    );
    final index = TrafficApplicationIndex(
      [first, second, connection(id: 'other', uid: 43)],
      os: 'windows',
      available: true,
    );

    final app = index.forKey(windowsKey)!;
    expect(app.observation, TrafficApplicationObservation.observed);
    expect(app.connections.map((c) => c.id), ['c1', 'c2']);
    expect(app.uploadBytesPerSecond, 40);
    expect(app.downloadBytesPerSecond, 60);
    expect(app.hasCompleteRates, isTrue);
    expect(app.chains, {'DIRECT': 1, 'selector → proxy-a': 1});
    expect(app.rules, {
      r'Process:C:\Apps\Demo.exe': 1,
      'Domain:example.test': 1,
    });
    expect(app.protocols, {'TCP': 1, 'UDP': 1});
    expect(index.keys, hasLength(2));
    expect(index.keys, contains(windowsKey));
    expect(index.keys.where((key) => key != windowsKey), hasLength(1));
  });

  test('does not turn missing observations or rates into confirmed zero', () {
    final index = TrafficApplicationIndex(
      [connection(uploadSpeed: null, downloadSpeed: null)],
      os: 'windows',
      available: true,
    );
    final app = index.forKey(windowsKey)!;
    expect(app.uploadBytesPerSecond, isNull);
    expect(app.downloadBytesPerSecond, isNull);
    expect(app.hasCompleteRates, isFalse);
    expect(
      TrafficApplicationIndex(
        const [],
        os: 'windows',
        available: true,
      ).forKey(windowsKey)!.observation,
      TrafficApplicationObservation.noConnections,
    );
    expect(
      TrafficApplicationIndex(
        [connection()],
        os: 'windows',
        available: false,
      ).forKey(windowsKey)!.observation,
      TrafficApplicationObservation.unavailable,
    );
  });

  test('revalidates close targets by id, start and exact process identity', () {
    final original = connection();
    final staleReuse = connection(start: DateTime.utc(2026, 1, 2));
    final otherApp = connection(uid: 43);
    final missingStart = connection(
      id: 'missing-start',
      start: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    final index = TrafficApplicationIndex(
      [original, missingStart],
      os: 'windows',
      available: true,
    );
    expect(
      index.revalidateCloseTargets(windowsKey, [
        original,
        staleReuse,
        otherApp,
        missingStart,
      ]),
      [original],
    );
  });
}
