import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/connection_path.dart';
import 'package:fluxora/common/network_evidence_analysis.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/chain_probe_service.dart';

TrackerInfo _connection({
  List<String> chains = const ['Tokyo', 'Proxy'],
  String rule = 'MATCH',
}) {
  return TrackerInfo(
    id: 'evidence-fixture',
    start: DateTime.utc(2026, 12, 1),
    metadata: const Metadata(host: 'example.test', network: 'tcp'),
    chains: chains,
    rule: rule,
    rulePayload: 'example.test',
  );
}

ChainProbeReport _probe({
  ChainHealthStatus status = ChainHealthStatus.healthy,
  bool overallHealthy = true,
  String? errorCode,
  bool cancelled = false,
}) {
  return ChainProbeReport(
    mode: ChainHopMode.twoHop,
    isOverallHealthy: overallHealthy,
    healthStatus: status,
    hops: const [],
    errorCode: errorCode,
    isCancelled: cancelled,
    timestamp: DateTime.utc(2026, 12, 1, 1),
  );
}

void main() {
  test('does not invent a path when no runtime evidence exists', () {
    final result = NetworkEvidenceAnalysis.analyze();

    expect(result.kind, NetworkEvidenceKind.noConnectionEvidence);
    expect(result.code, 'NO_CONNECTION_EVIDENCE');
    expect(result.isConclusive, isFalse);
  });

  test('classifies observed, direct and rejected paths', () {
    final observed = _connection();
    final path = ConnectionPath(observed);
    final observedResult = NetworkEvidenceAnalysis.analyze(
      connection: observed,
      path: path,
    );
    expect(observedResult.kind, NetworkEvidenceKind.pathObserved);
    expect(observedResult.evidence, contains('path_observed'));

    final direct = NetworkEvidenceAnalysis.analyze(
      connection: _connection(chains: ['DIRECT']),
    );
    expect(direct.kind, NetworkEvidenceKind.directPath);
    expect(direct.code, 'DIRECT_PATH');

    final rejected = NetworkEvidenceAnalysis.analyze(
      connection: _connection(chains: ['REJECT']),
    );
    expect(rejected.kind, NetworkEvidenceKind.ruleRejected);
    expect(rejected.code, 'RULE_REJECTED');

    final emptyPath = NetworkEvidenceAnalysis.analyze(
      connection: _connection(chains: ['']),
    );
    expect(emptyPath.kind, NetworkEvidenceKind.evidenceInsufficient);
    expect(emptyPath.code, 'EVIDENCE_INSUFFICIENT');
  });

  test('distinguishes chain timeout, failure and cancellation', () {
    final timeout = NetworkEvidenceAnalysis.analyze(
      connection: _connection(),
      chain: _probe(
        status: ChainHealthStatus.failed,
        overallHealthy: false,
        errorCode: ChainProbeErrorCodes.hop1Timeout,
      ),
    );
    expect(timeout.kind, NetworkEvidenceKind.chainProbeTimeout);

    final failed = NetworkEvidenceAnalysis.analyze(
      connection: _connection(),
      chain: _probe(
        status: ChainHealthStatus.failed,
        overallHealthy: false,
        errorCode: ChainProbeErrorCodes.exitFailed,
      ),
    );
    expect(failed.kind, NetworkEvidenceKind.chainProbeFailed);

    final cancelled = NetworkEvidenceAnalysis.analyze(
      connection: _connection(),
      chain: _probe(
        status: ChainHealthStatus.cancelled,
        overallHealthy: false,
        errorCode: ChainProbeErrorCodes.cancelled,
        cancelled: true,
      ),
    );
    expect(cancelled.kind, NetworkEvidenceKind.evidenceInsufficient);
    expect(cancelled.code, 'PROBE_CANCELLED');
  });

  test('uses only safe stable evidence labels', () {
    const secretUrl = 'https://secret.example/token=do-not-export';
    const secretPath = r'C:\private\browser.exe';
    final result = NetworkEvidenceAnalysis.analyze(connection: _connection());

    final rendered = '${result.code} ${result.evidence.join(' ')}';
    expect(rendered, isNot(contains(secretUrl)));
    expect(rendered, isNot(contains(secretPath)));
    expect(rendered, isNot(contains('Tokyo')));
  });
}
