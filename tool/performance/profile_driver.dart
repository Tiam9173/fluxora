// Host-side VM Service client. Uses the repository's existing transitive SDK tool.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:vm_service/vm_service.dart';
// ignore: depend_on_referenced_packages
import 'package:vm_service/vm_service_io.dart';

import 'profile_metrics.dart';

Future<void> main(List<String> args) async {
  final repository = File.fromUri(Platform.script).parent.parent.parent.path;
  final options = <String, String>{
    for (final arg in args)
      if (arg.startsWith('--') && arg.contains('='))
        arg.substring(2, arg.indexOf('=')): arg.substring(arg.indexOf('=') + 1),
  };
  if (options.containsKey('compare')) {
    final against = options['against'];
    final destination = options['out'];
    if (against == null || destination == null) {
      throw ArgumentError(
        '--compare=<before.json> --against=<after.json> --out=<comparison.json>',
      );
    }
    _requireExternalPath(File(destination).absolute.path, repository);
    final before =
        jsonDecode(await File(options['compare']!).readAsString()) as Map;
    final after = jsonDecode(await File(against).readAsString()) as Map;
    await File(destination).writeAsString(
      const JsonEncoder.withIndent(
        '  ',
      ).convert(compareProfiles(before, after)),
    );
    return;
  }
  final executable = options['exe'];
  final output = options['out'];
  if (executable == null || output == null) {
    throw ArgumentError(
      '--exe=<isolated profile exe> --out=<external directory>',
    );
  }
  final rounds = int.parse(options['rounds'] ?? '30');
  final launches = int.parse(options['launches'] ?? '5');
  if (rounds < 1 || rounds > 60) {
    throw ArgumentError('rounds must be 1..60');
  }
  if (launches < 1 || launches > 10) {
    throw ArgumentError('launches must be 1..10');
  }
  const defaultScenarios = [
    'nodes',
    'import',
    'warm',
    'navigation',
    'scroll',
    'idle',
    'hidden',
  ];
  final selectedScenarios = options.containsKey('scenarios')
      ? options['scenarios']!.split(',').where((s) => s.isNotEmpty).toList()
      : [...defaultScenarios];
  if (options['visual'] == 'true' && !selectedScenarios.contains('visual')) {
    selectedScenarios.add('visual');
  }
  if (selectedScenarios.toSet().length != selectedScenarios.length ||
      selectedScenarios.any(
        (name) => ![...defaultScenarios, 'visual'].contains(name),
      )) {
    throw ArgumentError('Unknown or duplicate scenarios');
  }
  final executableFile = File(executable).absolute;
  var shell = executableFile.parent;
  while (!File(p.join(shell.path, '.fluxora-profile-shell')).existsSync()) {
    final parent = shell.parent;
    if (parent.path == shell.path) {
      throw ArgumentError('Only a marked isolated performance shell may run.');
    }
    shell = parent;
  }
  if (p.basename(executableFile.path) != 'fluxora_client_profile.exe') {
    throw ArgumentError('Refusing to start a production application.');
  }
  final root = Directory(output).absolute;
  _requireExternalPath(root.path, repository);
  await root.create(recursive: true);
  final summary = <String, Object?>{
    'schema': 1,
    'executable': File(executable).absolute.path,
    'host': Platform.operatingSystem,
    'mode': 'profile',
    'startup_boundary': 'process-cold fixture; not OS-cold or full application',
    'selected_scenarios': selectedScenarios,
    'launches': <Object?>[],
    'scenarios': <Object?>[],
  };
  final startup = summary['launches'] as List<Object?>;
  final scenarios = summary['scenarios'] as List<Object?>;
  for (var index = 0; index < launches; index++) {
    final dir = Directory('${root.path}/launch-$index');
    await dir.create(recursive: true);
    final wall = Stopwatch()..start();
    final child = await Process.start(
      executable,
      const [],
      workingDirectory: File(executable).absolute.parent.path,
      environment: {
        'FLUXORA_PERF_OUTPUT': dir.path,
        'FLUXORA_PERF_REPOSITORY': repository,
        'FLUTTER_TEST': 'true',
        'FLUXORA_PERF_EAGER_TRAFFIC': options['eager-traffic'] ?? 'false',
        'TEMP': dir.path,
        'TMP': dir.path,
      },
    );
    final log = File('${dir.path}/stdout.log').openWrite();
    final outSub = child.stdout.transform(utf8.decoder).listen(log.write);
    final errSub = child.stderr.transform(utf8.decoder).listen(log.write);
    VmService? service;
    try {
      final infoFile = File('${dir.path}/service.json');
      final limit = DateTime.now().add(const Duration(seconds: 45));
      Map<String, dynamic>? info;
      while (DateTime.now().isBefore(limit)) {
        try {
          if (await infoFile.exists()) {
            info =
                jsonDecode(await infoFile.readAsString())
                    as Map<String, dynamic>;
            if (info['pid'] == child.pid) break;
          }
        } on FileSystemException {
          // The child may still be opening its startup handshake.
        } on FormatException {
          // Retry a partially written handshake within the startup deadline.
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (info?['pid'] != child.pid) {
        throw StateError('VM Service startup timed out');
      }
      final uri = Uri.parse(info!['uri'] as String);
      if (!uri.isLoopback()) {
        throw StateError('Refusing non-loopback VM service');
      }
      service = await vmServiceConnectUri(
        uri.replace(scheme: 'ws', path: '${uri.path}ws').toString(),
      ).timeout(const Duration(seconds: 15));
      final vm = await service.getVM().timeout(const Duration(seconds: 15));
      final isolate = vm.isolates!.firstWhere((i) => i.name == 'main').id!;
      Map<String, dynamic> state = {};
      while (DateTime.now().isBefore(limit)) {
        final response = await service
            .callServiceExtension('ext.fluxoraPerf.status', isolateId: isolate)
            .timeout(const Duration(seconds: 10));
        state = response.json!;
        if (state['ready'] == true) break;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (state['ready'] != true) {
        throw StateError('Fixture never became interactive');
      }
      startup.add({
        ...state,
        'host_observed_ready_us': wall.elapsedMicroseconds,
        'label': 'process-cold-$index',
        'fixture_setup': state['fixture_setup'],
      });
      if (index == launches - 1 || options['measure-each-launch'] == 'true') {
        for (final name in selectedScenarios) {
          final measurement = await _measure(
            service,
            isolate,
            child.pid,
            name,
            rounds,
            dir,
            holdSeconds: int.tryParse(options['hold-seconds'] ?? ''),
          );
          scenarios.add({...measurement, 'launch_index': index});
          await File(
            '${root.path}/summary.json',
          ).writeAsString(jsonEncode(summary));
        }
        if (options['trace'] == 'true' && index == launches - 1) {
          // Instrumentation is a separate short pass; never mix its frame
          // durations into the uninstrumented performance comparison.
          for (final extension in [
            'ext.flutter.profileWidgetBuilds',
            'ext.flutter.profileRenderObjectLayouts',
          ]) {
            await service.callServiceExtension(
              extension,
              isolateId: isolate,
              args: {'enabled': 'true'},
            );
          }
          await service.setVMTimelineFlags(['Dart', 'GC']);
          await service.clearVMTimeline();
          final traced = await _measure(
            service,
            isolate,
            child.pid,
            'navigation',
            1,
            dir,
          );
          final timeline = await service.getVMTimeline();
          await File(
            '${root.path}/instrumented-timeline.json',
          ).writeAsString(jsonEncode(timeline.json));
          final events = timeline.traceEvents ?? [];
          final traceSummary = timelineBuildSummary(
            events.map((event) => event.json ?? const <String, Object?>{}),
          );
          summary['instrumented'] = {
            'measurement': traced,
            'event_count': events.length,
            ...traceSummary,
            'note':
                'Widget and render-object counts come from named Dart B-phase trace spans. Instrumentation adds overhead; keep separate from frame samples.',
          };
        }
      }
    } finally {
      try {
        await service?.dispose().timeout(const Duration(seconds: 5));
      } finally {
        child.kill();
        try {
          await child.exitCode.timeout(const Duration(seconds: 10));
        } finally {
          await outSub.cancel();
          await errSub.cancel();
          await log.close();
        }
      }
    }
    await File('${root.path}/summary.json').writeAsString(jsonEncode(summary));
  }
  final events = startup.cast<Map<String, Object?>>().expand(
    (s) => (s['startup'] as List).cast<Map>(),
  );
  summary['startup_us'] = {
    for (final event in [
      'fixture_initialized',
      'first_framework_frame',
      'first_engine_frame_rasterized',
      'launch_overlay_removed',
      'fixture_home_interactive',
    ])
      event: distribution(
        events
            .where((e) => e['event'] == event)
            .map((e) => e['elapsed_us'] as num),
      ),
  };
  await File('${root.path}/summary.json').writeAsString(jsonEncode(summary));
  stdout.writeln('Profile measurements written to ${root.path}/summary.json');
}

extension on Uri {
  bool isLoopback() =>
      host == '127.0.0.1' || host == 'localhost' || host == '::1';
}

void _requireExternalPath(String path, String repository) {
  if (p.equals(repository, path) || p.isWithin(repository, path)) {
    throw ArgumentError('Measurements must be outside the repository.');
  }
}

Future<double?> _cpuMilliseconds(int id) async {
  if (!Platform.isWindows) return null;
  final result = await Process.run('powershell', [
    '-NoProfile',
    '-Command',
    '(Get-Process -Id $id).TotalProcessorTime.TotalMilliseconds.ToString([Globalization.CultureInfo]::InvariantCulture)',
  ]);
  return double.tryParse(result.stdout.toString().trim());
}

Future<Map<String, Object?>> _measure(
  VmService service,
  String isolate,
  int process,
  String scenario,
  int rounds,
  Directory output, {
  int? holdSeconds,
}) async {
  final memory = <Map<String, Object?>>[];
  final samplingErrors = <int>[];
  Future<void>? pending;
  var skippedSamples = 0;
  var samplingStopped = false;
  final gc = <Object?>[];
  await service.streamListen(EventStreams.kGC);
  final gcSub = service.onGCEvent.listen((event) => gc.add(event.json));
  final allocationBefore = await service.getAllocationProfile(
    isolate,
    gc: true,
  );
  final cpuBefore = await _cpuMilliseconds(process);
  final timeOrigin = (await service.getVMTimelineMicros()).timestamp!;
  final wall = Stopwatch()..start();
  final timer = Timer.periodic(const Duration(milliseconds: 300), (_) {
    // At most one sample is in flight so a blocked UI isolate cannot queue
    // unbounded VM-service requests and alter the workload being measured.
    if (samplingStopped) return;
    if (pending != null) {
      skippedSamples++;
      return;
    }
    pending = () async {
      try {
        final usage = await service
            .getMemoryUsage(isolate)
            .timeout(const Duration(seconds: 5));
        final status = await service
            .callServiceExtension('ext.fluxoraPerf.status', isolateId: isolate)
            .timeout(const Duration(seconds: 5));
        memory.add({
          'elapsed_us': wall.elapsedMicroseconds,
          ...?usage.json,
          'rss': status.json?['rss'],
        });
      } on RPCError catch (error) {
        samplingErrors.add(error.code);
        samplingStopped = true;
      } on TimeoutException {
        samplingErrors.add(-1);
        // A timeout does not cancel the underlying RPC. Stop sampling instead
        // of queuing more requests while the isolate remains unresponsive.
        samplingStopped = true;
      } finally {
        pending = null;
      }
    }();
  });
  Map<String, dynamic> fixture;
  try {
    fixture =
        (await service
                .callServiceExtension(
                  'ext.fluxoraPerf.run',
                  isolateId: isolate,
                  args: {
                    'scenario': scenario,
                    'rounds': rounds.toString(),
                    if (holdSeconds != null) 'hold_seconds': '$holdSeconds',
                  },
                )
                .timeout(const Duration(minutes: 8)))
            .json!;
  } finally {
    timer.cancel();
    await pending;
    await gcSub.cancel();
    await service.streamCancel(EventStreams.kGC);
  }
  final elapsed = wall.elapsedMicroseconds;
  final cpuAfter = await _cpuMilliseconds(process);
  final memoryBeforeGc = await service.getMemoryUsage(isolate);
  final allocationAfter = await service.getAllocationProfile(isolate, gc: true);
  final result = <String, Object?>{
    'scenario': scenario,
    'fixture': fixture,
    'elapsed_us': elapsed,
    'cpu_ms': cpuAfter == null || cpuBefore == null
        ? null
        : cpuAfter - cpuBefore,
    'cpu_percent_one_core': cpuAfter == null || cpuBefore == null
        ? null
        : (cpuAfter - cpuBefore) * 100000 / elapsed,
    'memory_samples': memory,
    'sampling_errors': samplingErrors,
    'memory_sampling_stopped_after_error': samplingStopped,
    'skipped_busy_memory_samples': skippedSamples,
    'memory_before_forced_gc': memoryBeforeGc.json,
    'live_after_forced_gc_before': allocationBefore.memoryUsage?.json,
    'live_after_forced_gc_after': allocationAfter.memoryUsage?.json,
    'gc_events': gc,
    'forced_gc_note':
        'Forced collections bracket each scenario; excluded from fixture frame measurements',
  };
  try {
    final samples = await service.getCpuSamples(isolate, timeOrigin, elapsed);
    await File(
      '${output.path}/$scenario-cpu.json',
    ).writeAsString(jsonEncode(samples.json));
    result['cpu_samples'] = samples.sampleCount;
  } on RPCError catch (error) {
    result['cpu_samples_unavailable'] = error.code;
  }
  await File(
    '${output.path}/$scenario-vm.json',
  ).writeAsString(jsonEncode(result));
  return result;
}
