import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/node_details.dart';
import 'package:path/path.dart' as p;

import 'node_fixture.dart';

/// `dart compile exe tool/performance/node_parse_aot.dart -o <outside-repo.exe>`
/// `<outside-repo.exe> <outside-repo.json> [samples=30]`
void main(List<String> args) {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln('Usage: node_parse_aot <output.json> [samples=30]');
    exitCode = 64;
    return;
  }
  final sampleCount = args.length == 2 ? int.tryParse(args[1]) : 30;
  if (sampleCount == null || sampleCount < 1) {
    throw ArgumentError('samples must be positive.');
  }
  final repository = Directory.current.absolute.path;
  final manifest = File(p.join(repository, 'pubspec.yaml'));
  if (!manifest.existsSync() ||
      !RegExp(
        r'^name:\s*fluxora\s*$',
        multiLine: true,
      ).hasMatch(manifest.readAsStringSync()) ||
      !File(
        p.join(repository, 'tool', 'performance', 'node_parse_aot.dart'),
      ).existsSync()) {
    throw StateError('Run the benchmark from the Fluxora repository root.');
  }
  final file = File(args[0]).absolute;
  if (p.equals(repository, file.path) || p.isWithin(repository, file.path)) {
    throw ArgumentError('Measurements must be outside the repository.');
  }
  final rows = <Map<String, Object>>[];
  for (final count in [100, 1000, 5000]) {
    final fixture = NodeScaleFixture(count);
    for (final input in {
      'block-yaml': fixture.yaml,
      'json': fixture.json,
    }.entries) {
      final samples = <int>[];
      var checksum = 0;
      for (var i = -3; i < sampleCount; i++) {
        final timer = Stopwatch()..start();
        final config = decodeNodeConfig(input.value);
        timer.stop();
        final nodes = config['proxies'] as List;
        if (nodes.length != count ||
            (nodes.first as Map)['name'] != fixture.nodes.first['name']) {
          throw StateError('Node parsing changed the fixture.');
        }
        checksum += nodes.length;
        if (i >= 0) samples.add(timer.elapsedMicroseconds);
      }
      rows.add({
        'nodes': count,
        'operation': 'decodeNodeConfig/${input.key}',
        'input_bytes': utf8.encode(input.value).length,
        'checksum': checksum,
        ...nodeSampleSummary(samples),
      });
    }
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'schema': 1,
      'mode': 'Dart AOT when compiled; no Flutter frames or Core execution',
      'dart': Platform.version,
      'platform': Platform.operatingSystem,
      'warmups': 3,
      'rows': rows,
    }),
  );
}
