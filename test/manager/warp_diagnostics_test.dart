import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/manager/warp_clean_ip_scanner.dart';
import 'package:fluxora/models/warp_config.dart';
import '../support/temp_dir_cleanup.dart';

class _ProbeCore extends Fake implements ClashHandlerInterface {
  Completer<String> response = Completer<String>();
  final calls = <Map<String, dynamic>>[];
  bool running = true;
  @override
  bool get hasLiveProcess => running;
  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.probeWarp);
    calls.add(jsonDecode(data as String) as Map<String, dynamic>);
    return await response.future as T;
  }
}

void main() {
  late ClashHandlerInterface original;
  late _ProbeCore core;
  late Directory tmp;
  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('fluxora_warp_probe_');
    WarpManager.configFilePathOverride = '${tmp.path}/warp.json';
    original = clashCore.clashInterface;
    core = _ProbeCore();
    clashCore.clashInterface = core;
    await warpManager.updateConfig(
      (_) => const WarpConfig(
        enable: true,
        privateKey: 'test',
        publicKey: 'test',
        accountId: 'test',
        accountToken: 'test',
      ),
      reloadCore: false,
    );
  });
  tearDown(() async {
    clashCore.clashInterface = original;
    WarpManager.coreConfigReloadOverride = null;
    WarpManager.configFilePathOverride = null;
    await deleteTempDirWithRetry(tmp);
  });
  test('duplicate diagnostics share one named WARP request', () async {
    final first = warpManager.checkWarpStatus();
    final second = warpManager.checkWarpStatus();
    expect(identical(first, second), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(core.calls, hasLength(1));
    expect(core.calls.single['name'], warpManager.config.proxyName);
    expect(core.calls.single['proxy'], isNull);
    core.response.complete(
      jsonEncode({
        'trace': 'warp=on\nip=203.0.113.1\ncolo=FRA\nloc=DE\n',
        'latencyMs': 42,
        'googleOk': true,
        'googleStatus': 'OK',
      }),
    );
    final report = await first;
    expect(report.isWarpActive, isTrue);
    expect(report.latencyMs, 42);
    expect(warpManager.isTesting, isFalse);
  });
  test(
    'a failed tunnel is not replaced by the current ordinary proxy',
    () async {
      core.response.complete(jsonEncode({'error': 'WARP tunnel timed out'}));
      expect((await warpManager.checkWarpStatus()).isSuccess, isFalse);
      expect(warpManager.isTesting, isFalse);
      core.response = Completer<String>()
        ..complete(
          jsonEncode({'trace': 'warp=off\nip=203.0.113.2', 'latencyMs': 12}),
        );
      expect((await warpManager.checkWarpStatus()).isWarpActive, isFalse);
      expect(core.calls, hasLength(2));
    },
  );
  test(
    'offline diagnostics do not start the service or probe another exit',
    () async {
      core.running = false;
      expect((await warpManager.checkWarpStatus()).isSuccess, isFalse);
      expect(core.calls, isEmpty);
    },
  );
  for (final finishBeforeRollback in [false, true]) {
    test('rollback discards candidate diagnostics completed '
        '${finishBeforeRollback ? 'before' : 'after'} restoration', () async {
      final before = warpManager.config.mtu;
      final reloadStarted = Completer<void>();
      final rejectReload = Completer<void>();
      WarpManager.coreConfigReloadOverride = () async {
        if (warpManager.config.mtu == 1400) {
          reloadStarted.complete();
          await rejectReload.future;
          throw StateError('runtime rejected');
        }
      };
      final update = expectLater(warpManager.setMtu(1400), throwsStateError);
      await reloadStarted.future;
      final diagnostic = warpManager.checkWarpStatus();
      await Future<void>.delayed(Duration.zero);
      expect(core.calls, hasLength(1));

      void completeDiagnostic() => core.response.complete(
        jsonEncode({'trace': 'warp=on\nip=203.0.113.1', 'latencyMs': 42}),
      );
      if (finishBeforeRollback) {
        completeDiagnostic();
        await diagnostic;
        expect(warpManager.latestReport, isNotNull);
      }
      rejectReload.complete();
      await update;
      expect(warpManager.config.mtu, before);
      if (!finishBeforeRollback) {
        completeDiagnostic();
        await diagnostic;
      }
      expect(warpManager.latestReport, isNull);
      expect(warpManager.isTesting, isFalse);
    });
  }
  test(
    'scanner requires WARP trace and probes UDP ports sequentially',
    () async {
      var active = 0, maxActive = 0;
      final ports = <int>{};
      final scanner = WarpCleanIpScanner(
        probe: (ip, port) async {
          active++;
          if (active > maxActive) maxActive = active;
          ports.add(port);
          await Future<void>.delayed(Duration.zero);
          active--;
          return WarpStatusReport.fromTrace(
            traceText: 'warp=${port == 500 ? 'on' : 'off'}\nip=203.0.113.2',
            latencyMs: ip.endsWith('2') ? 20 : 50,
            googleOk: false,
            googleDetail: '',
          );
        },
      );
      final results = await scanner.scan(['162.159.192.1', '162.159.193.2']);
      expect(maxActive, 1);
      expect(ports, containsAll([2408, 500, 1701, 4500]));
      expect(results.where((r) => r.ok), hasLength(2));
      expect(results.first.port, 500);
      expect(results.first.ip, '162.159.193.2');
    },
  );
  test(
    'scanner rotates ports early and caps work even with many candidates',
    () async {
      final calls = <(String, int)>[];
      final scanner = WarpCleanIpScanner(
        probe: (ip, port) async {
          calls.add((ip, port));
          return WarpStatusReport.failure('unreachable');
        },
      );
      await scanner.scan([
        '162.159.192.1',
        ...WarpCleanIpScanner.defaultCandidates(),
      ]);
      expect(calls.length, 24);
      expect(calls[1], ('188.114.98.14', 987));
      expect(calls.take(6).map((e) => e.$2).toSet().length, 6);
      expect(calls.toSet().length, calls.length);
    },
  );
  test('scanner returns when a probe never completes', () async {
    var calls = 0;
    final scanner = WarpCleanIpScanner(
      probe: (ip, port) {
        calls++;
        return Completer<WarpStatusReport>().future;
      },
    );
    final result = await scanner
        .scan([
          '162.159.192.1',
          '188.114.98.14',
        ], timeLimit: const Duration(milliseconds: 25))
        .timeout(const Duration(seconds: 1));
    expect(result, isEmpty);
    expect(calls, 1);
  });
  test(
    'cancelled scan stops scheduling endpoints after the active endpoint',
    () async {
      var calls = 0;
      var cancelled = false;
      final scanner = WarpCleanIpScanner(
        probe: (ip, port) async {
          calls++;
          cancelled = true;
          return WarpStatusReport.failure('unreachable');
        },
      );
      await scanner.scan([
        '162.159.192.1',
        '162.159.193.2',
      ], isCancelled: () => cancelled);
      expect(calls, 1);
    },
  );
}
