import 'dart:async';
import 'dart:convert';

import 'package:fluxora/models/manual_proxy_helper.dart';

/// Synthetic input only. Output contains measurements and counts, never text.
({String text, int nodes}) nodeImportFixture(
  int kib,
  String format,
  String alphabet,
) {
  final name = switch (alphabet) {
    'ascii' => 'Office-node',
    'chinese' => '办公旅行节点',
    'emoji' => '办公🚀网络🌐',
    _ => throw ArgumentError.value(alphabet, 'alphabet'),
  };
  if (!const {'yaml', 'json', 'share', 'mixed'}.contains(format)) {
    throw ArgumentError.value(format, 'format');
  }
  final target = kib * 1024;
  final prefix = switch (format) {
    'yaml' => 'proxies:\n',
    'json' => '{"proxies":[',
    _ => '',
  };
  final suffix = format == 'json' ? ']}' : '';
  final buffer = StringBuffer(prefix);
  var bytes = utf8.encode(prefix).length + utf8.encode(suffix).length;
  var nodes = 0;
  while (true) {
    final label = '$name-$nodes';
    final node = <String, dynamic>{
      'name': label,
      'type': 'socks5',
      'server': 'node-$nodes.example.invalid',
      'port': 1080,
    };
    final unit = switch (format) {
      'yaml' =>
        '  - name: $label\n'
            '    type: socks5\n'
            '    server: node-$nodes.example.invalid\n'
            '    port: 1080\n',
      'json' => '${nodes == 0 ? '' : ','}${jsonEncode(node)}',
      'share' => 'socks5://node-$nodes.example.invalid:1080#$label\n',
      'mixed' =>
        'socks5://node-$nodes.example.invalid:1080#$label\n'
            'not a share link\n{invalid\njuicity://unsupported.example.invalid\n',
      _ => throw StateError('unreachable'),
    };
    final size = utf8.encode(unit).length;
    if (bytes + size > target) break;
    buffer.write(unit);
    bytes += size;
    nodes++;
  }
  buffer
    ..write(suffix)
    ..write(' ' * (target - bytes));
  return (text: buffer.toString(), nodes: nodes);
}

/// Run from the isolated Profile fixture. This does not initialize a service.
/// [fullImport] must use a mock validator and a repository-external profile.
Future<Map<String, dynamic>> runNodeImportBenchmark({
  int samples = 30,
  List<int>? sizesKiB,
  List<String>? formats,
  List<String>? alphabets,
  Future<void> Function(String text)? fullImport,
  void Function(Map<String, dynamic>)? onProgress,
}) async {
  if (samples < 1) throw ArgumentError.value(samples, 'samples');
  final rows = <Map<String, dynamic>>[];
  for (final size
      in sizesKiB ?? [32, 48, 63, 64, 65, 96, 128, 256, 1024, 5120]) {
    for (final format in formats ?? ['yaml', 'json', 'share', 'mixed']) {
      for (final alphabet in alphabets ?? ['ascii', 'chinese', 'emoji']) {
        final fixture = nodeImportFixture(size, format, alphabet);
        final text = fixture.text;
        final durations = <String, List<int>>{};
        final probes = <String, List<int>>{};
        final counts = <String, int>{};
        final unsupported = <String, bool>{};
        final paths = <String>[
          'sync',
          'prepared',
          if (fullImport != null && format != 'mixed') 'full',
        ];
        Future<void> measure(String path, {required bool record}) async {
          final clock = Stopwatch()..start();
          final probe = Completer<int>();
          final timer = Timer(const Duration(milliseconds: 1), () {
            probe.complete(clock.elapsedMicroseconds);
          });
          int? count;
          bool? rejects;
          try {
            switch (path) {
              case 'sync':
                final parsed = ManualProxyHelper.parseMultipleLinks(text);
                count = parsed.length;
                rejects =
                    ManualProxyHelper.containsUnsupportedLinks(text) ||
                    parsed.any(ManualProxyHelper.unsupportedStandalone);
                break;
              case 'prepared':
                final parsed = await ManualProxyHelper.prepareImport(text);
                count = parsed.proxies.length;
                rejects = parsed.unsupported;
                break;
              case 'full':
                await fullImport!(text);
                break;
            }
            final elapsed = clock.elapsedMicroseconds;
            final probeElapsed = await probe.future;
            if (count != null && count != fixture.nodes) {
              throw StateError('Synthetic parser count changed ($path)');
            }
            if (rejects != null && rejects != (format == 'mixed')) {
              throw StateError('Synthetic unsupported classification changed');
            }
            if (record) {
              durations.putIfAbsent(path, () => []).add(elapsed);
              probes.putIfAbsent(path, () => []).add(probeElapsed);
              if (count != null) counts[path] = count;
              if (rejects != null) unsupported[path] = rejects;
            }
          } finally {
            timer.cancel();
          }
        }

        for (final path in paths) {
          for (var warmup = 0; warmup < 2; warmup++) {
            await measure(path, record: false);
          }
        }
        for (var sample = 0; sample < samples; sample++) {
          for (final path in sample.isEven ? paths : paths.reversed) {
            await measure(path, record: true);
          }
        }
        final row = <String, dynamic>{
          'size_kib': size,
          'format': format,
          'alphabet': alphabet,
          'input_bytes': utf8.encode(text).length,
          'input_utf16_code_units': text.length,
          'worker_threshold_utf16_code_units':
              ManualProxyHelper.importIsolateCodeUnits,
          'prepared_uses_worker': ManualProxyHelper.usesImportIsolate(text),
          'valid_nodes': fixture.nodes,
          'samples_per_path': samples,
          'duration_us': durations,
          'event_probe_elapsed_us': probes,
          'parsed_counts': counts,
          'unsupported': unsupported,
        };
        rows.add(row);
        onProgress?.call(row);
      }
    }
  }
  return {
    'schema': 1,
    'boundary':
        'synthetic local parsing; full path uses caller supplied isolated profile only',
    'threshold_unit': 'UTF-16 code units, not UTF-8 bytes',
    'timer_probe_note':
        'elapsed from immediately before operation to scheduled 1ms callback; not Flutter FrameTiming',
    'rows': rows,
  };
}
