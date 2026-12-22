import 'package:fluxora/common/connection_path.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/services/chain_probe_service.dart';

/// A small, read-only interpretation of the runtime evidence that is already
/// available to the client.
///
/// The analysis deliberately contains stable codes and safe evidence labels,
/// rather than connection metadata, node names, URLs, or error text. This lets
/// reports explain what is known without turning diagnostics into a data
/// export.
enum NetworkEvidenceKind {
  noConnectionEvidence,
  ruleRejected,
  directPath,
  chainProbeFailed,
  chainProbeTimeout,
  evidenceInsufficient,
  pathObserved,
}

class NetworkEvidenceAnalysis {
  const NetworkEvidenceAnalysis({
    required this.kind,
    required this.code,
    required this.evidence,
    this.observedAt,
  });

  final NetworkEvidenceKind kind;
  final String code;
  final List<String> evidence;
  final DateTime? observedAt;

  bool get isConclusive => switch (kind) {
    NetworkEvidenceKind.noConnectionEvidence ||
    NetworkEvidenceKind.evidenceInsufficient => false,
    _ => true,
  };

  static NetworkEvidenceAnalysis analyze({
    TrackerInfo? connection,
    ConnectionPath? path,
    ChainProbeReport? chain,
  }) {
    final evidence = <String>[];
    if (connection != null) {
      evidence.add('connection_snapshot');
      if (connection.rule.trim().isNotEmpty) evidence.add('rule_observed');
    }
    if (path != null && path.observed.any((hop) => hop.trim().isNotEmpty)) {
      evidence.add('path_observed');
    }
    if (chain != null) {
      evidence.add('chain_probe');
    }

    final observedAt =
        chain?.timestamp ??
        (connection?.hasKnownStart == true ? connection!.start : null);

    if (connection == null && chain == null) {
      return const NetworkEvidenceAnalysis(
        kind: NetworkEvidenceKind.noConnectionEvidence,
        code: 'NO_CONNECTION_EVIDENCE',
        evidence: ['no_snapshot'],
      );
    }

    if (chain != null) {
      final errorCode = chain.errorCode;
      if (chain.isCancelled ||
          chain.healthStatus == ChainHealthStatus.cancelled ||
          errorCode == ChainProbeErrorCodes.cancelled) {
        return NetworkEvidenceAnalysis(
          kind: NetworkEvidenceKind.evidenceInsufficient,
          code: 'PROBE_CANCELLED',
          evidence: [...evidence, 'chain_probe_cancelled'],
          observedAt: observedAt,
        );
      }

      if (errorCode == ChainProbeErrorCodes.hop1Timeout ||
          errorCode == ChainProbeErrorCodes.hop2Timeout ||
          errorCode == ChainProbeErrorCodes.exitTimeout) {
        return NetworkEvidenceAnalysis(
          kind: NetworkEvidenceKind.chainProbeTimeout,
          code: 'CHAIN_PROBE_TIMEOUT',
          evidence: [...evidence, 'chain_probe_timeout'],
          observedAt: observedAt,
        );
      }

      if (chain.healthStatus == ChainHealthStatus.failed ||
          chain.healthStatus == ChainHealthStatus.unavailable ||
          (!chain.isOverallHealthy &&
              chain.healthStatus != ChainHealthStatus.unknown &&
              chain.healthStatus != ChainHealthStatus.checking)) {
        return NetworkEvidenceAnalysis(
          kind: NetworkEvidenceKind.chainProbeFailed,
          code: 'CHAIN_PROBE_FAILED',
          evidence: [...evidence, 'chain_probe_error'],
          observedAt: observedAt,
        );
      }

      if (chain.healthStatus == ChainHealthStatus.unknown ||
          chain.healthStatus == ChainHealthStatus.checking) {
        return NetworkEvidenceAnalysis(
          kind: NetworkEvidenceKind.evidenceInsufficient,
          code: 'PROBE_NOT_COMPLETE',
          evidence: [...evidence, 'chain_probe_incomplete'],
          observedAt: observedAt,
        );
      }

      evidence.add(
        chain.healthStatus == ChainHealthStatus.degraded
            ? 'chain_transport_degraded'
            : 'chain_transport_healthy',
      );
    }

    final effectivePath =
        path ?? (connection == null ? null : ConnectionPath(connection));
    if (effectivePath?.rejected == true) {
      return NetworkEvidenceAnalysis(
        kind: NetworkEvidenceKind.ruleRejected,
        code: 'RULE_REJECTED',
        evidence: [...evidence, 'reject_terminal'],
        observedAt: observedAt,
      );
    }
    if (effectivePath?.direct == true) {
      return NetworkEvidenceAnalysis(
        kind: NetworkEvidenceKind.directPath,
        code: 'DIRECT_PATH',
        evidence: [...evidence, 'direct_terminal'],
        observedAt: observedAt,
      );
    }
    if (effectivePath?.observed.any((hop) => hop.trim().isNotEmpty) == true) {
      return NetworkEvidenceAnalysis(
        kind: NetworkEvidenceKind.pathObserved,
        code: 'PATH_OBSERVED',
        evidence: evidence,
        observedAt: observedAt,
      );
    }

    return NetworkEvidenceAnalysis(
      kind: NetworkEvidenceKind.evidenceInsufficient,
      code: 'EVIDENCE_INSUFFICIENT',
      evidence: [...evidence, 'no_path'],
      observedAt: observedAt,
    );
  }
}
