// Standalone entry only. Never imported by the normal application.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/startup_timing.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/fluxora/fluxora_launch_reveal.dart';

import 'node_scale_benchmark.dart';
import 'profile_metrics.dart';
import 'profile_pages.dart';

const _enabled = bool.fromEnvironment('FLUXORA_CLIENT_PERF');
final _clock = Stopwatch();
final _startup = <Map<String, Object?>>[];
final _frames = <Map<String, num>>[];
final _root = GlobalKey<_ProfileShellState>();
final _capture = GlobalKey();
int _providerUpdates = 0;
final _providerUpdateCounts = <String, int>{};
late Directory _output;
String? _active;
bool _running = false;
bool _ready = false;
double _refresh = 0;
final _errors = <String>[];

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('The performance fixture forbids HTTP clients');
}

final class _Updates extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    _providerUpdates++;
    final name =
        context.provider.name ?? context.provider.runtimeType.toString();
    _providerUpdateCounts.update(name, (count) => count + 1, ifAbsent: () => 1);
  }
}

void _mark(String event) {
  _startup.add({'event': event, 'elapsed_us': _clock.elapsedMicroseconds});
}

void _timings(List<ui.FrameTiming> batch) {
  if (_refresh <= 0 || _active == null) return;
  for (final frame in batch) {
    if (_frames.length >= 100000) {
      throw StateError('Frame sample capacity exceeded');
    }
    _frames.add({
      'ui_us': frame.buildDuration.inMicroseconds,
      'raster_us': frame.rasterDuration.inMicroseconds,
      'total_us': frame.totalSpan.inMicroseconds,
      'vsync_us': frame.timestampInMicroseconds(ui.FramePhase.vsyncStart),
      'build_start_us': frame.timestampInMicroseconds(ui.FramePhase.buildStart),
      'build_finish_us': frame.timestampInMicroseconds(
        ui.FramePhase.buildFinish,
      ),
      'raster_start_us': frame.timestampInMicroseconds(
        ui.FramePhase.rasterStart,
      ),
      'raster_finish_us': frame.timestampInMicroseconds(
        ui.FramePhase.rasterFinish,
      ),
      'timing_callback_timeline_us': developer.Timeline.now,
      'refresh_hz': _refresh,
    });
  }
}

Future<void> main() async {
  if (!_enabled || !kProfileMode) {
    throw StateError('Use --profile --dart-define=FLUXORA_CLIENT_PERF=true');
  }
  _clock.start();
  StartupTiming.begin();
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _NoNetwork();
  final directory =
      Platform.environment['FLUXORA_PERF_OUTPUT'] ??
      const String.fromEnvironment('FLUXORA_PERF_OUTPUT');
  if (directory.isEmpty) {
    throw ArgumentError('An isolated output path is required');
  }
  _output = Directory(directory);
  await _output.create(recursive: true);
  await prepareProfileFixture(_output);
  if (Platform.environment['FLUXORA_PERF_EAGER_TRAFFIC'] == 'true') {
    prepareTrafficFixtureData();
  }
  prepareNodeImportFixtures();
  await AppLocalizations.load(const Locale('en'));
  FlutterError.onError = (details) {
    // Only category is exported. Raw error bodies could contain user data.
    _errors.add(details.exception.runtimeType.toString());
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _errors.add(error.runtimeType.toString());
    return false;
  };
  SchedulerBinding.instance.addTimingsCallback(_timings);
  developer.registerExtension('ext.fluxoraPerf.status', (_, params) async {
    return developer.ServiceExtensionResponse.result(
      jsonEncode({
        'ready': _ready,
        'running': _running,
        'pid': pid,
        'startup': _startup,
        'rss': ProcessInfo.currentRss,
        'refresh_hz': _refresh,
        'errors': _errors,
        'fixture_setup': profileFixtureSetupMetrics,
        'boundary': 'isolated production widgets; no Application/Core startup',
      }),
    );
  });
  developer.registerExtension('ext.fluxoraPerf.run', (_, params) async {
    if (_running || !_ready) {
      return developer.ServiceExtensionResponse.error(-32000, 'Not ready');
    }
    _running = true;
    try {
      return developer.ServiceExtensionResponse.result(
        jsonEncode(await _scenario(params)),
      );
    } finally {
      _running = false;
    }
  });
  final service = await developer.Service.getInfo();
  if (service.serverUri == null) throw StateError('VM Service unavailable');
  await File('${_output.path}/service.json').writeAsString(
    jsonEncode({'uri': service.serverUri.toString(), 'pid': pid}),
  );
  _mark('fixture_initialized');
  runApp(
    ProviderScope(
      observers: [_Updates()],
      child: _ProfileShell(key: _root),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _mark('first_framework_frame');
    StartupTiming.homeFrameReady(log: (_) {});
  });
  WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
    _mark('first_engine_frame_rasterized');
  });
}

Future<void> _settle([int ms = 250]) async {
  await WidgetsBinding.instance.endOfFrame;
  await Future<void>.delayed(Duration(milliseconds: ms));
}

Future<Map<String, Object?>> _scenario(Map<String, String> params) async {
  final name = params['scenario'] ?? 'navigation';
  final rounds = int.tryParse(params['rounds'] ?? '') ?? 30;
  if (rounds < 1 || rounds > 60) throw ArgumentError('rounds must be 1..60');
  // Flush pending engine timing batches before assigning samples to a scenario.
  await Future<void>.delayed(const Duration(milliseconds: 1100));
  _frames.clear();
  _providerUpdates = 0;
  _providerUpdateCounts.clear();
  _errors.clear();
  _active = name;
  final start = _clock.elapsedMicroseconds;
  final rssBefore = ProcessInfo.currentRss;
  final steps = <Map<String, Object?>>[];
  final operations = <Map<String, Object?>>[];
  Future<void> operation(
    String page,
    String phase,
    int round,
    Future<void> Function() action,
  ) async {
    final startTimeline = developer.Timeline.now;
    final startNotifications = _providerUpdates;
    final operationTask = developer.TimelineTask()
      ..start(
        'fluxora:operation',
        arguments: {'page': page, 'phase': phase, 'round': round},
      );
    try {
      await action();
    } finally {
      final endTimeline = developer.Timeline.now;
      operationTask.finish();
      operations.add({
        'page': page,
        'phase': phase,
        'round': round,
        'first_entry': round == 0,
        'start_timeline_us': startTimeline,
        'end_timeline_us': endTimeline,
        'duration_us': endTimeline - startTimeline,
        'provider_updates': _providerUpdates - startNotifications,
        'includes_fixture_switcher_and_fixed_settle': true,
      });
    }
  }

  final viewportSamples = <Map<String, Object?>>[];
  final task = developer.TimelineTask()..start('fluxora:$name');
  Map<String, Object?>? nodes;
  try {
    if (name == 'nodes') {
      nodes = await runNodeScaleBenchmarks(
        controller: profileController,
        ref: profileRef,
      );
    } else if (name == 'navigation') {
      for (var round = 0; round < rounds; round++) {
        for (final page in profilePageNames) {
          final watch = Stopwatch()..start();
          await operation(page, 'enter', round, () async {
            _root.currentState!.show(page);
            await _settle();
          });
          steps.add({
            'round': round,
            'page': page,
            'duration_us': watch.elapsedMicroseconds,
          });
          // Return through a real transition; old subtrees are disposed.
          await operation(page, 'exit_to_blank', round, () async {
            _root.currentState!.show('blank');
            await _settle(100);
          });
        }
      }
    } else if (name == 'scroll') {
      for (final page in ['proxies', 'nodes', 'traffic']) {
        await operation(page, 'enter', 0, () async {
          _root.currentState!.show(page);
          await _settle(400);
        });
        for (var i = 0; i < rounds; i++) {
          await operation(page, 'scroll', i, () async {
            final scrollables = <ScrollableState>[];
            void visit(Element element) {
              if (element is StatefulElement &&
                  element.state is ScrollableState) {
                scrollables.add(element.state as ScrollableState);
              }
              element.visitChildren(visit);
            }

            _root.currentContext!.visitChildElements(visit);
            for (final state in scrollables) {
              final pos = state.position;
              if (pos.hasContentDimensions && pos.maxScrollExtent > 0) {
                final target = i.isEven
                    ? (pos.pixels + 700)
                          .clamp(0, pos.maxScrollExtent)
                          .toDouble()
                    : (pos.pixels - 400)
                          .clamp(0, pos.maxScrollExtent)
                          .toDouble();
                await pos.animateTo(
                  target,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                );
              }
            }
            await _settle(30);
          });
        }
      }
    } else if (name == 'import') {
      _root.currentState!.show('nodes');
      await _settle();
      for (final count in [100, 1000, 5000]) {
        final input = NodeScaleFixture(count).yaml;
        for (var round = 0; round < 5; round++) {
          final order = round.isEven ? ['sync', 'async'] : ['async', 'sync'];
          for (final parser in order) {
            final probeClock = Stopwatch()..start();
            final probe = Completer<int>();
            final timer = Timer(
              const Duration(milliseconds: 1),
              () => probe.complete(probeClock.elapsedMicroseconds),
            );
            final watch = Stopwatch()..start();
            try {
              final parsed = parser == 'sync'
                  ? ManualProxyHelper.parseMultipleLinks(input)
                  : await ManualProxyHelper.parseMultipleLinksAsync(input);
              watch.stop();
              if (parsed.length != count) {
                throw StateError('Lost imported nodes.');
              }
              final probeFiredUs = await probe.future;
              steps.add({
                'nodes': count,
                'round': round,
                'order': order,
                'parser': parser,
                'duration_us': watch.elapsedMicroseconds,
                'event_loop_probe_target_us': 1000,
                'event_loop_probe_fired_us': probeFiredUs,
                'event_loop_lateness_us': (probeFiredUs - 1000).clamp(
                  0,
                  1 << 31,
                ),
              });
            } finally {
              timer.cancel();
            }
            await _settle(150);
          }
        }
      }
    } else if (name == 'warm') {
      for (var round = 0; round < 5; round++) {
        final watch = Stopwatch()..start();
        _ready = false;
        _root.currentState!.revealAgain();
        while (!_ready && watch.elapsed < const Duration(seconds: 5)) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
        if (!_ready) throw StateError('Warm fixture reveal timed out');
        steps.add({
          'round': round,
          'interactive_us': watch.elapsedMicroseconds,
        });
      }
    } else if (name == 'visual') {
      for (final width in [320.0, 390.0, 1180.0, 1480.0]) {
        for (final dark in [false, true]) {
          _root.currentState!.viewport(width, dark);
          for (final page in profilePageNames) {
            _root.currentState!.show(page);
            await _settle(350);
            final boundary =
                _capture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            viewportSamples.add({
              'requested_width': width,
              'actual_width': boundary.size.width,
              'actual_height': boundary.size.height,
              'page': page,
              'dark': dark,
            });
            await File(
              '${_output.path}/$page-${width.toInt()}-${dark ? 'dark' : 'light'}.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          }
        }
      }
      _root.currentState!.viewport(null, false);
    } else if (name == 'hidden' || name == 'idle') {
      final holdSeconds = int.tryParse(params['hold_seconds'] ?? '') ?? rounds;
      if (holdSeconds < 1 || holdSeconds > 1800) {
        throw ArgumentError('hold_seconds must be 1..1800');
      }
      _root.currentState!.show(name == 'hidden' ? 'blank' : 'traffic');
      await _settle();
      await Future<void>.delayed(Duration(seconds: holdSeconds));
    } else {
      throw ArgumentError('Unknown scenario');
    }
  } finally {
    _root.currentState!.show('blank');
    await _settle(1100);
    task.finish();
    _active = null;
  }
  final result = <String, Object?>{
    'schema': 1,
    'scenario': name,
    'mode': 'profile',
    'duration_us': _clock.elapsedMicroseconds - start,
    'rounds': rounds,
    'frame_summary': frameSummary(_frames),
    'frames_raw': List.of(_frames),
    'provider_updates': _providerUpdates,
    'provider_update_counts': Map.of(_providerUpdateCounts),
    'rss_before': rssBefore,
    'rss_after': ProcessInfo.currentRss,
    'steps': steps,
    'operations': operationFrameSummaries(_frames, operations),
    'fixture_setup': profileFixtureSetupMetrics,
    'frame_clock_note':
        'Engine FrameTiming build_start and Dart Timeline monotonic timestamps; attribution by build-start, never batched callback arrival. Operation duration includes fixture transition and fixed settling.',
    'viewport_samples': viewportSamples,
    'nodes': ?nodes,
    'errors': List.of(_errors),
    'scope':
        'isolated fixture; no real Core, network, OS lifecycle or physical presentation',
  };
  await File('${_output.path}/$name.json').writeAsString(jsonEncode(result));
  return result;
}

class _ProfileShell extends ConsumerStatefulWidget {
  const _ProfileShell({super.key});
  @override
  ConsumerState<_ProfileShell> createState() => _ProfileShellState();
}

class _ProfileShellState extends ConsumerState<_ProfileShell> {
  String page = 'home';
  int reveal = 0;
  double? width;
  bool dark = false;
  late final String? _originalPlatformOverride = System.platformOverride;
  void revealAgain() => setState(() {
    page = 'home';
    reveal++;
  });
  void viewport(double? value, bool isDark) {
    final size = MediaQuery.sizeOf(context);
    final viewSize = Size(value ?? size.width, size.height);
    System.platformOverride = value == null
        ? _originalPlatformOverride
        : value <= 600
        ? 'android'
        : (_originalPlatformOverride ?? 'windows');
    profileRef.read(viewSizeProvider.notifier).value = viewSize;
    globalState.appState = globalState.appState.copyWith(
      viewSize: viewSize,
      brightness: isDark ? Brightness.dark : Brightness.light,
    );
    setState(() {
      width = value;
      dark = isDark;
    });
  }

  void show(String name) => setState(() => page = name);
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.delegate.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: fluxoraMaterialTheme(
      ThemeData(
        fontFamily: 'HarmonyOS_Sans',
        colorScheme: fluxoraSchemeFromSeed(
          brightness: dark ? Brightness.dark : Brightness.light,
          seed: FluxoraColors.brandSeed,
          variant: DynamicSchemeVariant.tonalSpot,
        ),
      ),
      FluxoraSurfaceStyle.hybrid,
    ),
    home: Consumer(
      builder: (context, ref, _) {
        bindProfileContext(context, ref);
        _refresh = View.of(context).display.refreshRate;
        final content = FluxoraLaunchReveal(
          key: ValueKey(reveal),
          onRevealed: () {
            _mark('launch_overlay_removed');
            StartupTiming.launchOverlayRemoved(log: (_) {});
            _mark('fixture_home_interactive');
            _ready = true;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text('Fluxora isolated profile · ${_active ?? page}'),
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey(page),
                child: page == 'blank'
                    ? const SizedBox.expand()
                    : buildProfilePage(page),
              ),
            ),
          ),
        );
        final viewSize = MediaQuery.sizeOf(context);
        final viewport = SizedBox(
          width: width,
          height: viewSize.height,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: Size(width ?? viewSize.width, viewSize.height),
              textScaler: TextScaler.linear(width == 320 ? 1.6 : 1),
            ),
            child: RepaintBoundary(key: _capture, child: content),
          ),
        );
        return Align(
          alignment: Alignment.topLeft,
          child: width == null
              ? viewport
              : OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: width,
                  maxWidth: width,
                  minHeight: viewSize.height,
                  maxHeight: viewSize.height,
                  child: viewport,
                ),
        );
      },
    ),
  );
}
