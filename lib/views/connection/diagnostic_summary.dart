import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/common/connection_path.dart';
import 'package:fluxora/common/network_evidence_analysis.dart';
import 'package:fluxora/services/chain_probe_service.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:fluxora/l10n/l10n.dart';

/// Build from allow-listed types. Do not redact a rendered log or a topology.
String diagnosticSummary(
  BuildContext context, {
  TrackerInfo? connection,
  ChainProbeReport? chain,
}) {
  final l = context.l10n;
  final evidence = NetworkEvidenceAnalysis.analyze(
    connection: connection,
    path: connection == null ? null : ConnectionPath(connection),
    chain: chain,
  );
  final now = DateTime.now().toUtc();
  final version = AppIdentity.appVersion;
  final hasRule = connection?.rule.trim().isNotEmpty == true;
  final lines = [
    'Fluxora ${RegExp(r'^[a-zA-Z0-9.+-]{1,32}$').hasMatch(version) ? version : ''} · ${Platform.operatingSystem}',
    if (evidence.observedAt != null)
      evidence.observedAt!.toUtc().toIso8601String(),
    now.toIso8601String(),
    '${l.networkEvidenceSummary} · ${_evidenceDescription(l, evidence.kind)}',
    '${l.networkEvidenceCode} · ${evidence.code}',
    '${l.networkEvidenceTags} · ${evidence.evidence.join(',')}',
    if (connection != null)
      '${l.uiMatchedRule} · ${hasRule ? l.uiRecorded : l.uiNotProvided}',
    if (chain != null) ...[
      if (chain.hops.isEmpty) l.domainNotTested,
      if (chain.totalChainLatencyMs case final ms? when ms > 0)
        '${l.uiTotal} · $ms ms',
      for (final (i, hop) in chain.hops.take(8).indexed)
        '#${i + 1} ${hop.role.label} · ${hop.status.label} ${hop.latencyMs != null && hop.latencyMs! > 0 ? "${hop.latencyMs} ms" : ""}',
      if (chain.errorCode != null &&
          chain.errorCode != ChainProbeErrorCodes.none)
        _safeCode(chain.errorCode),
    ],
    'UDP · ${l.domainNotTested}',
  ];
  return lines.join('\n');
}

String _evidenceDescription(AppLocalizations l, NetworkEvidenceKind kind) =>
    switch (kind) {
      NetworkEvidenceKind.noConnectionEvidence => l.networkEvidenceNoSnapshot,
      NetworkEvidenceKind.ruleRejected => l.networkEvidenceRejected,
      NetworkEvidenceKind.directPath => l.networkEvidenceDirect,
      NetworkEvidenceKind.chainProbeFailed => l.networkEvidenceChainFailed,
      NetworkEvidenceKind.chainProbeTimeout => l.networkEvidenceTimeout,
      NetworkEvidenceKind.evidenceInsufficient => l.networkEvidenceInsufficient,
      NetworkEvidenceKind.pathObserved => l.networkEvidenceObserved,
    };

String _safeCode(String? code) =>
    const {
      ChainProbeErrorCodes.topologyInvalid,
      ChainProbeErrorCodes.hop1Failed,
      ChainProbeErrorCodes.hop1Timeout,
      ChainProbeErrorCodes.hop2Failed,
      ChainProbeErrorCodes.hop2Timeout,
      ChainProbeErrorCodes.exitFailed,
      ChainProbeErrorCodes.exitTimeout,
      ChainProbeErrorCodes.upstreamFailed,
      ChainProbeErrorCodes.internetUnreachable,
      ChainProbeErrorCodes.ipApiUnavailable,
      ChainProbeErrorCodes.cancelled,
    }.contains(code)
    ? code!
    : ChainProbeErrorCodes.unknown;

class DiagnosticSummaryButton extends StatelessWidget {
  const DiagnosticSummaryButton({
    super.key,
    this.connection,
    this.chain,
    this.save,
  });
  final TrackerInfo? connection;
  final ChainProbeReport? chain;
  final Future<String?> Function(String, Uint8List)? save;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextButton.icon(
      icon: const Icon(Icons.description_outlined),
      label: Text(l.safeReport),
      onPressed: () {
        final report = diagnosticSummary(
          context,
          connection: connection,
          chain: chain,
        );
        var busy = false;
        var failed = false;
        showDialog<void>(
          context: context,
          builder: (_) => StatefulBuilder(
            builder: (dialog, update) => GlassAlertDialog(
              title: Text(l.safeReport),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(report, textDirection: TextDirection.ltr),
                    if (failed)
                      Text(
                        l.uiError,
                        style: TextStyle(color: dialog.colorScheme.error),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialog),
                  child: Text(l.close),
                ),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          update(() {
                            busy = true;
                            failed = false;
                          });
                          try {
                            final path = await (save ?? picker.saveFile)(
                              'Fluxora-diagnostic.txt',
                              utf8.encode(report),
                            );
                            if (dialog.mounted && path != null) {
                              Navigator.pop(dialog);
                            }
                          } catch (_) {
                            failed = true;
                          } finally {
                            if (dialog.mounted) update(() => busy = false);
                          }
                        },
                  child: Text(failed ? l.retry : l.export),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
