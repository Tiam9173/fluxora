import 'package:fluxora/common/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:fluxora/models/chain_insight.dart';

enum DecisionAction {
  replaceEntryNode,
  replaceRelayNode,
  replaceExitNode,
  pauseChainProxy,
  monitorClosely,
  none,
}

@immutable
class ChainRecommendation {
  final DecisionAction action;
  final String _title;
  final String Function()? titleBuilder;
  String get title => titleBuilder?.call() ?? _title;
  final String _description;
  final String Function()? descriptionBuilder;
  String get description => descriptionBuilder?.call() ?? _description;
  final String? targetNode;

  const ChainRecommendation({
    required this.action,
    String title = '',
    this.titleBuilder,
    String description = '',
    this.descriptionBuilder,
    this.targetNode,
  }) : _description = description,
       _title = title;
}

@immutable
class ChainDecisionSupport {
  final List<ChainRecommendation> recommendations;

  const ChainDecisionSupport({required this.recommendations});

  factory ChainDecisionSupport.fromInsight(ChainAdaptiveInsight insight) {
    final recs = <ChainRecommendation>[];

    // 1. Critical Stability -> Pause
    if (insight.forecast == StabilityForecast.critical) {
      recs.add(
        ChainRecommendation(
          action: DecisionAction.pauseChainProxy,
          titleBuilder: () => appLocalizations.domainDecisionPause,
          descriptionBuilder: () => appLocalizations.domainDecisionPauseHint,
        ),
      );
    }

    // 2. Node Correlation -> Replace specific node
    if (insight.failureCorrelation.highlyCorrelatedNode != null) {
      final role = insight.failureCorrelation.highlyCorrelatedRole;
      final node = insight.failureCorrelation.highlyCorrelatedNode!;
      DecisionAction action = DecisionAction.none;
      if (role == 'entry') {
        action = DecisionAction.replaceEntryNode;
      } else if (role == 'relay') {
        action = DecisionAction.replaceRelayNode;
      } else if (role == 'exit') {
        action = DecisionAction.replaceExitNode;
      }

      if (action != DecisionAction.none) {
        recs.add(
          ChainRecommendation(
            action: action,
            titleBuilder: () => switch (action) {
              DecisionAction.replaceEntryNode =>
                appLocalizations.domainDecisionReplaceEntry,
              DecisionAction.replaceRelayNode =>
                appLocalizations.domainDecisionReplaceRelay,
              _ => appLocalizations.domainDecisionReplaceExit,
            },
            descriptionBuilder: () =>
                appLocalizations.domainDecisionNodeHint(node),
            targetNode: node,
          ),
        );
      }
    }

    // 3. Volatile but no specific node -> Monitor
    if (insight.forecast == StabilityForecast.volatile &&
        insight.failureCorrelation.highlyCorrelatedNode == null) {
      recs.add(
        ChainRecommendation(
          action: DecisionAction.monitorClosely,
          titleBuilder: () => appLocalizations.domainDecisionMonitor,
          descriptionBuilder: () => appLocalizations.domainDecisionMonitorHint,
        ),
      );
    }

    // 4. Stable -> None
    if (recs.isEmpty) {
      recs.add(
        ChainRecommendation(
          action: DecisionAction.none,
          titleBuilder: () => appLocalizations.domainDecisionOptimal,
          descriptionBuilder: () => appLocalizations.domainDecisionOptimalHint,
        ),
      );
    }

    return ChainDecisionSupport(recommendations: List.unmodifiable(recs));
  }
}
