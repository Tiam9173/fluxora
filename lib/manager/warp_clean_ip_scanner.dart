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
    for (final prefix in [
      '162.159.192',
      '162.159.193',
      '162.159.195',
      '188.114.96',
      '188.114.97',
      '188.114.98',
      '188.114.99',
    ])
      for (final host in [1, 2]) '$prefix.$host',
  ];

  Future<List<CleanIpResult>> scan(
    List<String> candidates, {
    void Function(int done, int total)? onProgress,
    bool Function()? isCancelled,
    int preferredPort = 2408,
  }) async {
    final ports = {
      preferredPort,
      2408,
      500,
      1701,
      4500,
    }.where((p) => p > 0 && p <= 65535);
    final endpoints = [
      for (final port in ports)
        for (final ip in candidates) (ip, port),
    ];
    final results = <CleanIpResult>[];
    for (final endpoint in endpoints) {
      if (isCancelled?.call() == true) break;
      try {
        final report = await _probe(endpoint.$1, endpoint.$2);
        results.add(
          CleanIpResult(
            ip: endpoint.$1,
            port: endpoint.$2,
            latencyMs: report.isSuccess && report.isWarpActive
                ? report.latencyMs
                : null,
            error: report.isWarpActive ? null : 'WARP 隧道未能连通',
          ),
        );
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
    results.sort(
      (a, b) => (a.latencyMs ?? 1 << 30).compareTo(b.latencyMs ?? 1 << 30),
    );
    return results;
  }
}

final warpCleanIpScanner = WarpCleanIpScanner();
