import 'dart:async';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/warp_config.dart';

class CleanIpResult {
  final String ip;
  final int port;
  final int? latencyMs;
  final String? error;
  const CleanIpResult({
    required this.ip,
    this.port = 2408,
    this.latencyMs,
    this.error,
  });
  bool get ok => latencyMs != null;
}

/// Candidates are measured through a temporary WireGuard tunnel, including TLS
/// and the WARP trace response. TCP reachability is not a UDP tunnel test.
class WarpCleanIpScanner {
  WarpCleanIpScanner({Future<WarpStatusReport> Function(String, int)? probe})
    : _probe = probe ?? warpManager.probeEndpoint;
  final Future<WarpStatusReport> Function(String, int) _probe;

  static List<String> defaultCandidates() => [
    '188.114.98.14',
    for (final host in [1, 14, 64, 128, 254])
      for (final prefix in [
        '162.159.192',
        '162.159.193',
        '162.159.195',
        '188.114.96',
        '188.114.97',
        '188.114.98',
        '188.114.99',
      ])
        '$prefix.$host',
  ];

  Future<List<CleanIpResult>> scan(
    List<String> candidates, {
    void Function(int done, int total)? onProgress,
    bool Function()? isCancelled,
    int preferredPort = 2408,
    Duration timeLimit = const Duration(seconds: 90),
  }) async {
    final ports = {
      preferredPort,
      987,
      2408,
      500,
      1701,
      4500,
      854,
      859,
      864,
      878,
      880,
      890,
      903,
      928,
      945,
      988,
      1074,
      1387,
      3476,
      7103,
      8886,
    }.where((p) => p > 0 && p <= 65535).toList();
    final ips = candidates.toSet().toList();
    // Rotate ports between IPs so one blocked port cannot consume the scan.
    final endpoints = [
      for (var round = 0; round < ports.length; round++)
        for (var i = 0; i < ips.length; i++)
          (ips[i], ports[(round + i) % ports.length]),
    ].take(24).toList();
    final elapsed = Stopwatch()..start();
    final results = <CleanIpResult>[];
    onProgress?.call(0, endpoints.length);
    for (final endpoint in endpoints) {
      final remaining = timeLimit - elapsed.elapsed;
      if (isCancelled?.call() == true || remaining <= Duration.zero) break;
      try {
        final report = await _probe(endpoint.$1, endpoint.$2).timeout(
          remaining < const Duration(seconds: 8)
              ? remaining
              : const Duration(seconds: 8),
        );
        final connected = report.isSuccess && report.isWarpActive;
        results.add(
          CleanIpResult(
            ip: endpoint.$1,
            port: endpoint.$2,
            latencyMs: connected ? report.latencyMs : null,
            error: connected ? null : 'WARP 隧道未能连通',
          ),
        );
      } on TimeoutException {
        // Do not queue another tunnel while a stalled IPC request may be active.
        break;
      } catch (_) {
        results.add(
          CleanIpResult(
            ip: endpoint.$1,
            port: endpoint.$2,
            error: 'WARP 隧道未能连通',
          ),
        );
      }
      onProgress?.call(results.length, endpoints.length);
      if (results.where((r) => r.ok).length >= 8) break;
    }
    elapsed.stop();
    results.sort(
      (a, b) => (a.latencyMs ?? 1 << 30).compareTo(b.latencyMs ?? 1 << 30),
    );
    return results;
  }
}

final warpCleanIpScanner = WarpCleanIpScanner();
