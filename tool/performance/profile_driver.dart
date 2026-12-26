// Host-side VM Service client. Uses the repository's existing transitive SDK tool.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:vm_service/vm_service.dart';
// ignore: depend_on_referenced_packages
import 'package:vm_service/vm_service_io.dart';

import 'profile_metrics.dart';

Map<String, int>? _liveResourceObjectCounts(AllocationProfile? profile) {
  final members = profile?.members;
  if (members == null) return null;
  final counts = <String, int>{};
  for (final stats in members) {
    final name = stats.classRef?.name;
    if (name == null ||
        !(name == '_Timer' ||
            name.contains('StreamSubscription') ||
            name == 'ReceivePort' ||
            name == 'AnimationController' ||
            name == 'ScrollController' ||
            name == 'FocusNode' ||
            name == 'OverlayEntry' ||
            name == 'ProviderContainer')) {
      continue;
    }
    counts[name] = stats.instancesCurrent ?? 0;
  }
  return counts;
}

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
  if (rounds < 1 || rounds > 1000) {
    throw ArgumentError('rounds must be 1..1000');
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
    'minimized',
    'events',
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
  final sampleMs = int.parse(options['sample-ms'] ?? '1000');
  if (sampleMs != 0 && (sampleMs < 100 || sampleMs > 60000)) {
    throw ArgumentError('sample-ms must be 0 or 100..60000');
  }
  final stageSeconds = int.parse(options['stage-seconds'] ?? '60');
  if (stageSeconds < 1 || stageSeconds > 3600) {
    throw ArgumentError('stage-seconds must be 1..3600');
  }
  final holdSeconds = int.tryParse(options['hold-seconds'] ?? '') ?? 0;
  final windowCycles = int.parse(options['window-cycles'] ?? '1');
  final restoreSeconds = int.parse(options['restore-seconds'] ?? '0');
  if (windowCycles < 1 ||
      windowCycles > 100 ||
      restoreSeconds < 0 ||
      restoreSeconds > 600) {
    throw ArgumentError('window-cycles must be 1..100; restore-seconds 0..600');
  }
  final forceGc = options['force-gc'] != 'false';
  final automaticTimeout = math.max(
    480,
    holdSeconds > 0
        ? (holdSeconds + restoreSeconds) *
                  (selectedScenarios.contains('minimized') ? windowCycles : 1) +
              180
        : selectedScenarios.contains('navigation') ||
              selectedScenarios.contains('scroll')
        ? rounds * 8 + 180
        : 480,
  );
  final runTimeoutSeconds =
      int.tryParse(options['run-timeout-seconds'] ?? '') ?? automaticTimeout;
  if (runTimeoutSeconds < 60 || runTimeoutSeconds > 21600) {
    throw ArgumentError('run-timeout-seconds must be 60..21600');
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
    'executable_name': p.basename(executable),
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
          for (
            var cycle = 0;
            cycle < (name == 'minimized' ? windowCycles : 1);
            cycle++
          ) {
            final runKey = name == 'minimized' && windowCycles > 1
                ? 'minimized-cycle-${cycle.toString().padLeft(2, '0')}'
                : null;
            final runDirectory = runKey == null
                ? dir
                : await Directory(
                    '${dir.path}/$runKey',
                  ).create(recursive: true);
            final measurement = await _measure(
              service,
              isolate,
              child.pid,
              name,
              rounds,
              runDirectory,
              holdSeconds: holdSeconds > 0 ? holdSeconds : null,
              sampleMs: sampleMs,
              stageSeconds: stageSeconds,
              runTimeoutSeconds: runTimeoutSeconds,
              forceGc: forceGc,
              runKey: runKey,
              retainPage: name == 'minimized' && windowCycles > 1,
              restoreSeconds: name == 'minimized' ? restoreSeconds : 0,
              sampleProcessResources: name == 'minimized' && windowCycles > 1,
            );
            scenarios.add({
              ...measurement,
              'launch_index': index,
              'cycle': cycle,
            });
            await File(
              '${root.path}/summary.json',
            ).writeAsString(jsonEncode(summary));
            if (measurement['status'] != 'complete') {
              throw StateError(
                'Profile scenario failed; inspect scenario-vm.json',
              );
            }
          }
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
            forceGc: forceGc,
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

Future<Map<String, Object?>?> _processResources(int id) async {
  if (!Platform.isWindows) return null;
  final script =
      r'''
$p = Get-Process -Id __PID__
@{
  cpu_ms = [double]$p.TotalProcessorTime.TotalMilliseconds
  rss_bytes = [int64]$p.WorkingSet64
  private_bytes = [int64]$p.PrivateMemorySize64
  handles = [int]$p.Handles
} | ConvertTo-Json -Compress
'''
          .replaceAll('__PID__', '$id');
  try {
    final response = await Process.run('powershell', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      script,
    ]);
    if (response.exitCode != 0) return null;
    final value = jsonDecode(response.stdout.toString()) as Map;
    return {
      'cpu_ms': (value['cpu_ms'] as num?)?.toDouble(),
      'rss_bytes': value['rss_bytes'],
      'private_bytes': value['private_bytes'],
      'handles': value['handles'],
    };
  } on Object {
    return null;
  }
}

Future<void> _setProfileWindowMinimized(int processId, bool minimized) async {
  if (!Platform.isWindows) {
    throw UnsupportedError('Window minimization is Windows-only.');
  }
  final script =
      r'''
$p = Get-Process -Id __PID__
if ($p.ProcessName -ne 'fluxora_client_profile') { throw 'Unexpected profile process' }
$h = $p.MainWindowHandle
if ($h -eq 0) { throw 'Profile window handle unavailable' }
Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class FluxoraR35Window { [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow); }'
[void][FluxoraR35Window]::ShowWindow($h, __COMMAND__)
'''
          .replaceAll('__PID__', '$processId')
          .replaceAll('__COMMAND__', minimized ? '6' : '9');
  final response = await Process.run('powershell', [
    '-NoProfile',
    '-NonInteractive',
    '-Command',
    script,
  ]);
  if (response.exitCode != 0) {
    throw StateError('Isolated profile window state change failed.');
  }
}

Future<Map<String, Object?>> _measure(
  VmService service,
  String isolate,
  int process,
  String scenario,
  int rounds,
  Directory output, {
  int? holdSeconds,
  int sampleMs = 1000,
  int stageSeconds = 60,
  int runTimeoutSeconds = 480,
  bool forceGc = true,
  String? runKey,
  bool retainPage = false,
  int restoreSeconds = 0,
  bool sampleProcessResources = false,
}) async {
  final memory = BoundedSamples<Map<String, Object?>>(10000);
  final samplingErrors = BoundedSamples<Map<String, Object?>>(100);
  final gc = BoundedSamples<Object?>(1000);
  final memoryStages = <Map<String, Object?>>[];
  var sampleStageIndex = 0;
  var sampleFlushInFlight = false;
  var sampleTotal = 0;
  var sampleDropped = 0;
  var gcTotal = 0;
  var gcDropped = 0;
  var memoryRawSamplesMissing = 0;
  var gcRawEventsMissing = 0;
  var sampleStageWriteFailures = 0;
  Future<void>? pending;
  var skippedSamples = 0;
  var samplingStopped = false;
  String windowPhase = 'preparing';
  Map<String, dynamic>? latestNaturalGc;
  Map<String, Object?>? latestNaturalPostGc;
  var naturalGcSamplesInFlight = false;
  var naturalGcPostGcDropped = 0;
  final naturalGcPostGcErrors = <String>[];
  final windowCheckpoints = <Map<String, Object?>>[];
  Future<void> windowCheckpoint(String phase) async {
    windowCheckpoints.add({
      'phase': phase,
      'process': await _processResources(process),
      'memory': (await service.getMemoryUsage(isolate)).json,
      'last_natural_gc': latestNaturalGc,
    });
  }

  Future<void> flushSamples() async {
    final memoryBatch = memory.drain();
    final gcBatch = gc.drain();
    final memoryRows = memoryBatch.values;
    final gcRows = gcBatch.values;
    final memoryAdded = memoryBatch.totalAdded;
    final memoryWasDropped = memoryBatch.dropped;
    final gcAdded = gcBatch.totalAdded;
    final gcWasDropped = gcBatch.dropped;
    if (memoryRows.isEmpty &&
        gcRows.isEmpty &&
        memoryAdded == 0 &&
        gcAdded == 0) {
      return;
    }
    final index = sampleStageIndex++;
    final fileName =
        '$scenario-resources-stage-${index.toString().padLeft(4, '0')}.json';
    sampleTotal += memoryAdded;
    sampleDropped += memoryWasDropped;
    gcTotal += gcAdded;
    gcDropped += gcWasDropped;
    final stage = <String, Object?>{
      'stage': index,
      'file': fileName,
      'status': 'pending',
      'memory_samples_added': memoryAdded,
      'memory_samples_retained': memoryRows.length,
      'memory_samples_dropped': memoryWasDropped,
      'gc_events_added': gcAdded,
      'gc_events_retained': gcRows.length,
      'gc_events_dropped': gcWasDropped,
    };
    memoryStages.add(stage);
    try {
      await File('${output.path}/$fileName').writeAsString(
        jsonEncode({
          'scenario': scenario,
          'stage': index,
          'memory_samples': memoryRows,
          'memory_samples_added': memoryAdded,
          'memory_samples_dropped': memoryWasDropped,
          'gc_events': gcRows,
          'gc_events_added': gcAdded,
          'gc_events_dropped': gcWasDropped,
        }),
      );
      stage['status'] = 'written';
    } on Object catch (error) {
      sampleStageWriteFailures++;
      memoryRawSamplesMissing += memoryRows.length;
      gcRawEventsMissing += gcRows.length;
      stage
        ..['status'] = 'write_failed'
        ..['error_type'] = error.runtimeType.toString()
        ..['memory_samples_raw_missing'] = memoryRows.length
        ..['gc_events_raw_missing'] = gcRows.length;
      samplingErrors.add({
        'category': 'stage_write',
        'type': error.runtimeType.toString(),
      });
    }
  }

  StreamSubscription<Event>? gcSub;
  if (sampleMs > 0) {
    await service.streamListen(EventStreams.kGC);
    gcSub = service.onGCEvent.listen((event) {
      if (event.isolate?.id != isolate) return;
      gc.add(event.json);
      if (event.json?['reason'] != 'debugging') {
        latestNaturalGc = event.json;
        if (!naturalGcSamplesInFlight) {
          naturalGcSamplesInFlight = true;
          unawaited(() async {
            try {
              final usage = await service
                  .getMemoryUsage(isolate)
                  .timeout(const Duration(seconds: 5));
              latestNaturalPostGc = {
                ...?usage.json,
                'gc_timestamp': event.json?['timestamp'],
                'gc_type': event.json?['gcType'],
                'reason': event.json?['reason'],
              };
            } on Object catch (error) {
              naturalGcPostGcDropped++;
              if (naturalGcPostGcErrors.length < 20) {
                naturalGcPostGcErrors.add(error.runtimeType.toString());
              }
            } finally {
              naturalGcSamplesInFlight = false;
            }
          }());
        } else {
          naturalGcPostGcDropped++;
        }
      }
    });
  }
  final allocationBefore = await service.getAllocationProfile(
    isolate,
    gc: forceGc,
  );
  final isolateCountBefore = (await service.getVM()).isolates?.length;
  final processBefore = await _processResources(process);
  final timeOrigin = (await service.getVMTimelineMicros()).timestamp!;
  final wall = Stopwatch()..start();
  final timer = sampleMs == 0
      ? null
      : Timer.periodic(Duration(milliseconds: sampleMs), (_) {
          // At most one sample is in flight so a blocked UI isolate cannot queue
          // unbounded VM-service requests and alter the workload being measured.
          if (samplingStopped) return;
          if (pending != null) {
            skippedSamples++;
            return;
          }
          pending = () async {
            Map<String, Object?> partial = {
              'elapsed_us': wall.elapsedMicroseconds,
              'heapUsage': null,
              'heapCapacity': null,
              'externalUsage': null,
              'rss': null,
            };
            try {
              final usage = await service
                  .getMemoryUsage(isolate)
                  .timeout(const Duration(seconds: 5));
              partial = {...partial, ...?usage.json};
              final status = await service
                  .callServiceExtension(
                    'ext.fluxoraPerf.status',
                    isolateId: isolate,
                  )
                  .timeout(const Duration(seconds: 5));
              memory.add({
                ...partial,
                'rss': status.json?['rss'],
                'ui_hidden': status.json?['ui_hidden'],
                'lifecycle': status.json?['lifecycle'],
                'window_phase': windowPhase,
                if (sampleProcessResources)
                  'process': await _processResources(process),
              });
            } on RPCError catch (error) {
              memory.add({
                ...partial,
                'error': 'rpc',
                'error_code': error.code,
              });
              samplingErrors.add({'category': 'rpc', 'code': error.code});
              samplingStopped = true;
            } on TimeoutException {
              memory.add({...partial, 'error': 'timeout'});
              samplingErrors.add({'category': 'timeout'});
              // A timeout does not cancel the underlying RPC. Stop sampling instead
              // of queuing more requests while the isolate remains unresponsive.
              samplingStopped = true;
            } on Object catch (error) {
              memory.add({...partial, 'error': error.runtimeType.toString()});
              samplingErrors.add({'category': error.runtimeType.toString()});
              samplingStopped = true;
            } finally {
              pending = null;
            }
          }();
        });
  final stageTimer = sampleMs == 0
      ? null
      : Timer.periodic(Duration(seconds: stageSeconds), (_) {
          if (sampleFlushInFlight) return;
          sampleFlushInFlight = true;
          unawaited(
            flushSamples()
                .catchError((Object error) {
                  samplingErrors.add({
                    'category': 'stage_write',
                    'type': error.runtimeType.toString(),
                  });
                })
                .whenComplete(() => sampleFlushInFlight = false),
          );
        });
  Map<String, dynamic>? fixture;
  Map<String, Object?>? runFailure;
  var windowMinimized = false;
  try {
    final runCompletion = Completer<Response>();
    service
        .callServiceExtension(
          'ext.fluxoraPerf.run',
          isolateId: isolate,
          args: {
            'scenario': scenario,
            'rounds': rounds.toString(),
            if (holdSeconds != null) 'hold_seconds': '$holdSeconds',
            'stage_seconds': stageSeconds.toString(),
            'run_key': ?runKey,
            if (retainPage) 'retain_page': 'true',
          },
        )
        .timeout(Duration(seconds: runTimeoutSeconds))
        .then(runCompletion.complete, onError: runCompletion.completeError);
    unawaited(
      runCompletion.future.then<void>(
        (_) {},
        onError: (Object _, StackTrace _) {},
      ),
    );
    if (scenario == 'minimized') {
      final deadline = DateTime.now().add(
        Duration(seconds: runTimeoutSeconds + 5),
      );
      // Poll only until the OS has minimized the fixture. Keep the remainder
      // of the long hold free of VM-service wakeups so idle CPU stays useful.
      while (!runCompletion.isCompleted &&
          !windowMinimized &&
          DateTime.now().isBefore(deadline)) {
        final status = await service.callServiceExtension(
          'ext.fluxoraPerf.status',
          isolateId: isolate,
        );
        if (status.json?['scenario_phase'] == 'window_ready' &&
            !windowMinimized) {
          await _setProfileWindowMinimized(process, true);
          windowMinimized = true;
          windowPhase = 'minimized';
        } else {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        }
      }
      if (!windowMinimized && !runCompletion.isCompleted) {
        throw TimeoutException('Minimized fixture phase timed out.');
      }
    }
    fixture = (await runCompletion.future).json!;
    if (windowMinimized) {
      await windowCheckpoint('minimized_end');
      windowPhase = 'restored_settling';
      await _setProfileWindowMinimized(process, false);
      windowMinimized = false;
      await Future<void>.delayed(Duration(seconds: restoreSeconds));
      windowPhase = 'restored_stable';
      await windowCheckpoint('restored_stable');
    }
  } on TimeoutException {
    runFailure = {'category': 'run_timeout'};
  } on RPCError catch (error) {
    runFailure = {'category': 'run_rpc', 'code': error.code};
  } on Object catch (error) {
    runFailure = {'category': error.runtimeType.toString()};
  } finally {
    timer?.cancel();
    stageTimer?.cancel();
    await pending;
    if (sampleFlushInFlight) {
      while (sampleFlushInFlight) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }
    await flushSamples();
    await gcSub?.cancel();
    if (gcSub != null) {
      await service.streamCancel(EventStreams.kGC);
    }
    if (windowMinimized) {
      await _setProfileWindowMinimized(process, false);
    }
  }
  final elapsed = wall.elapsedMicroseconds;
  final processAfter = await _processResources(process);
  final cpuBefore = processBefore?['cpu_ms'] as num?;
  final cpuAfter = processAfter?['cpu_ms'] as num?;
  final memoryBeforeGc = runFailure == null
      ? await service.getMemoryUsage(isolate)
      : null;
  final allocationAfter = runFailure == null
      ? await service.getAllocationProfile(isolate, gc: forceGc)
      : null;
  final isolateCountAfter = (await service.getVM()).isolates?.length;
  final result = <String, Object?>{
    'scenario': scenario,
    'fixture': fixture,
    'status': runFailure == null ? 'complete' : 'failed',
    'run_failure': runFailure,
    'elapsed_us': elapsed,
    'cpu_ms': cpuAfter == null || cpuBefore == null
        ? null
        : cpuAfter - cpuBefore,
    'cpu_percent_one_core': cpuAfter == null || cpuBefore == null
        ? null
        : (cpuAfter - cpuBefore) * 100000 / elapsed,
    'process_resources_before': processBefore,
    'process_resources_after': processAfter,
    'window_checkpoints': windowCheckpoints,
    'restore_settle_seconds': restoreSeconds,
    'controlled_gc_enabled': forceGc,
    'last_natural_gc': latestNaturalGc,
    'natural_gc_post_heap': latestNaturalPostGc,
    'natural_gc_post_heap_sample_errors': naturalGcPostGcErrors,
    'natural_gc_post_heap_samples_dropped': naturalGcPostGcDropped,
    'memory_sample_interval_ms': sampleMs == 0 ? null : sampleMs,
    'memory_sampling_enabled': sampleMs != 0,
    'memory_samples': sampleMs == 0 && runFailure == null
        ? null
        : memory.snapshot(),
    'memory_sample_stages': memoryStages,
    'memory_samples_total': sampleTotal + memory.totalAdded,
    'memory_samples_dropped': sampleDropped + memory.dropped,
    'memory_samples_raw_missing': memoryRawSamplesMissing,
    'sample_stage_write_failures': sampleStageWriteFailures,
    'sampling_errors': samplingErrors.snapshot(),
    'sampling_error_count': samplingErrors.totalAdded,
    'sampling_errors_dropped': samplingErrors.dropped,
    'memory_sampling_stopped_after_error': samplingStopped,
    'skipped_busy_memory_samples': skippedSamples,
    'memory_before_forced_gc': forceGc ? memoryBeforeGc?.json : null,
    'live_after_forced_gc_before': forceGc
        ? allocationBefore.memoryUsage?.json
        : null,
    'live_after_forced_gc_after': forceGc
        ? allocationAfter?.memoryUsage?.json
        : null,
    'uncollected_memory_before': forceGc
        ? null
        : allocationBefore.memoryUsage?.json,
    'uncollected_memory_after': forceGc
        ? null
        : allocationAfter?.memoryUsage?.json,
    'dart_isolate_count_before': isolateCountBefore,
    'dart_isolate_count_after': isolateCountAfter,
    'live_resource_object_counts_before': _liveResourceObjectCounts(
      allocationBefore,
    ),
    'live_resource_object_counts_after': _liveResourceObjectCounts(
      allocationAfter,
    ),
    'gc_events': sampleMs == 0 ? null : gc.snapshot(),
    'gc_events_total': gcTotal + gc.totalAdded,
    'gc_events_dropped': gcDropped + gc.dropped,
    'gc_events_raw_missing': gcRawEventsMissing,
    'forced_gc_note': forceGc
        ? 'One controlled GC before and after each scenario; no periodic forced GC.'
        : 'No forced GC; last_natural_gc is null when no natural collection was observed. Uncollected heap is not live-after-GC.',
  };
  if (runFailure == null &&
      sampleMs != 0 &&
      elapsed < const Duration(minutes: 10).inMicroseconds) {
    try {
      final samples = await service.getCpuSamples(isolate, timeOrigin, elapsed);
      await File(
        '${output.path}/$scenario-cpu.json',
      ).writeAsString(jsonEncode(samples.json));
      result['cpu_samples'] = samples.sampleCount;
    } on RPCError catch (error) {
      result['cpu_samples_unavailable'] = error.code;
    }
  } else if (elapsed >= const Duration(minutes: 10).inMicroseconds) {
    result['cpu_samples_unavailable'] = 'long_run_capture_disabled';
  } else if (sampleMs == 0) {
    result['cpu_samples_unavailable'] = 'sampler_disabled';
  }
  await File(
    '${output.path}/$scenario-vm.json',
  ).writeAsString(jsonEncode(result));
  return result;
}
