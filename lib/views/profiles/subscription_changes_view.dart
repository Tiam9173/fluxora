import 'dart:math' as math;

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/widgets/sheet.dart';
import 'package:flutter/material.dart';

void showSubscriptionChanges(
  BuildContext context, {
  required SubscriptionChangeSummary summary,
  required String label,
}) {
  showSheet<void>(
    context: context,
    props: const SheetProps(maxWidth: 720, isScrollControlled: true),
    builder: (_, type) =>
        SubscriptionChangesPanel(type: type, summary: summary, label: label),
  );
}

String subscriptionChangeStatusLabel(
  BuildContext context,
  SubscriptionChangeSummary summary,
) {
  final l10n = context.l10n;
  return switch (summary.status) {
    SubscriptionChangeStatus.compared =>
      summary.orderOnly
          ? l10n.changesOrderOnly
          : summary.hasChanges
          ? l10n.changesFound
          : l10n.changesNone,
    SubscriptionChangeStatus.partial => l10n.changesPartial,
    SubscriptionChangeStatus.firstImport => l10n.changesFirstImport,
    SubscriptionChangeStatus.missingBaseline => l10n.changesMissingBaseline,
    SubscriptionChangeStatus.invalidBaseline => l10n.changesInvalidBaseline,
    SubscriptionChangeStatus.encrypted => l10n.changesEncrypted,
    SubscriptionChangeStatus.sourceChanged => l10n.changesSourceChanged,
    SubscriptionChangeStatus.resourceLimit => l10n.changesResourceLimit,
    SubscriptionChangeStatus.unavailable => l10n.changesUnavailable,
  };
}

/// Only safe receipt data reaches this view; subscriptions are never parsed here.
class SubscriptionChangesPanel extends StatefulWidget {
  const SubscriptionChangesPanel({
    super.key,
    required this.type,
    required this.summary,
    required this.label,
  });

  final SheetType type;
  final SubscriptionChangeSummary summary;
  final String label;

  @override
  State<SubscriptionChangesPanel> createState() =>
      _SubscriptionChangesPanelState();
}

class _SubscriptionChangesPanelState extends State<SubscriptionChangesPanel> {
  final _search = TextEditingController();
  SubscriptionChangeKind? _kind;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _kindLabel(BuildContext context, SubscriptionChangeKind kind) {
    final l10n = context.l10n;
    return switch (kind) {
      SubscriptionChangeKind.added => l10n.changesAdded,
      SubscriptionChangeKind.removed => l10n.changesRemoved,
      SubscriptionChangeKind.modified => l10n.changesModified,
      SubscriptionChangeKind.renamed => l10n.changesRenamed,
    };
  }

  IconData _kindIcon(SubscriptionChangeKind kind) => switch (kind) {
    SubscriptionChangeKind.added => Icons.add_circle_outline,
    SubscriptionChangeKind.removed => Icons.remove_circle_outline,
    SubscriptionChangeKind.modified => Icons.tune_rounded,
    SubscriptionChangeKind.renamed => Icons.drive_file_rename_outline,
  };

  String _categoryLabel(
    BuildContext context,
    SubscriptionChangeCategory category,
  ) {
    final l10n = context.l10n;
    return switch (category) {
      SubscriptionChangeCategory.server => l10n.changesCategoryServer,
      SubscriptionChangeCategory.port => l10n.changesCategoryPort,
      SubscriptionChangeCategory.protocol => l10n.changesCategoryProtocol,
      SubscriptionChangeCategory.authentication =>
        l10n.changesCategoryAuthentication,
      SubscriptionChangeCategory.tls => l10n.changesCategoryTls,
      SubscriptionChangeCategory.sni => l10n.changesCategorySni,
      SubscriptionChangeCategory.alpn => l10n.changesCategoryAlpn,
      SubscriptionChangeCategory.reality => l10n.changesCategoryReality,
      SubscriptionChangeCategory.transport => l10n.changesCategoryTransport,
      SubscriptionChangeCategory.webSocket => l10n.changesCategoryWebSocket,
      SubscriptionChangeCategory.grpc => l10n.changesCategoryGrpc,
      SubscriptionChangeCategory.udp => l10n.changesCategoryUdp,
      SubscriptionChangeCategory.dialer => l10n.changesCategoryDialer,
      SubscriptionChangeCategory.other => l10n.changesCategoryOther,
    };
  }

  Widget _metric(
    BuildContext context,
    String label,
    int? count, {
    required Key key,
  }) {
    return Card(
      key: key,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count?.toString() ?? '—',
              style: Theme.of(context).textTheme.headlineSmall,
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _metrics(
    BuildContext context,
    List<({String label, int? count, String key})> metrics,
  ) {
    final theme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // Keep words and five-digit totals readable at the selected font scale.
    var minimumWidth = 144.0;
    for (final metric in metrics) {
      for (final word in metric.label.split(RegExp(r'\s+'))) {
        minimumWidth = math.max(
          minimumWidth,
          measure(word, theme.bodyMedium) + 24,
        );
      }
      minimumWidth = math.max(
        minimumWidth,
        measure(metric.count?.toString() ?? '—', theme.headlineSmall) + 24,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Four change categories share two columns on wide sheets so longer
        // localized labels keep natural word wrapping instead of splitting.
        final columns = width >= minimumWidth * 2 + 8 ? 2 : 1;
        final cardWidth = (width - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: cardWidth,
                child: _metric(
                  context,
                  metric.label,
                  metric.count,
                  key: ValueKey(metric.key),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _impact(BuildContext context, String label, int? count) =>
      count == null || count == 0
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('$label · $count'),
        );

  Widget _header(BuildContext context) {
    final summary = widget.summary;
    final l10n = context.l10n;
    final label = profileSyncSafeLabel(widget.label);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.isEmpty ? l10n.syncSensitiveLabel : label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (summary.updatedAt case final updatedAt?) ...[
            const SizedBox(height: 4),
            Text(
              '${MaterialLocalizations.of(context).formatFullDate(updatedAt.toLocal())} · '
              '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(updatedAt.toLocal()))}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            subscriptionChangeStatusLabel(context, summary),
            key: const ValueKey('subscription-changes-status'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(l10n.changesScope, style: Theme.of(context).textTheme.bodySmall),
          if (summary.isComparable) ...[
            const SizedBox(height: 12),
            _metrics(context, [
              (
                label: l10n.changesBeforeCount,
                count: summary.beforeCount,
                key: 'subscription-changes-before',
              ),
              (
                label: l10n.changesAfterCount,
                count: summary.afterCount,
                key: 'subscription-changes-after',
              ),
            ]),
            const SizedBox(height: 10),
            _metrics(context, [
              (
                label: l10n.changesAdded,
                count: summary.added,
                key: 'subscription-changes-added',
              ),
              (
                label: l10n.changesRemoved,
                count: summary.removed,
                key: 'subscription-changes-removed',
              ),
              (
                label: l10n.changesModified,
                count: summary.modified,
                key: 'subscription-changes-modified',
              ),
              (
                label: l10n.changesRenamed,
                count: summary.renamed,
                key: 'subscription-changes-renamed',
              ),
            ]),
            if (summary.groupOrderChanged) ...[
              const SizedBox(height: 6),
              Text(l10n.changesGroupOrder),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.changesImpact,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            _impact(context, l10n.changesSavedRemoved, summary.selectedRemoved),
            _impact(
              context,
              l10n.changesSavedModified,
              summary.selectedChanged,
            ),
            if (summary.selectedRemoved == null ||
                summary.selectedChanged == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.changesSelectionImpactUnknown),
              ),
            _impact(context, l10n.changesGroups, summary.groupChanges),
            _impact(
              context,
              l10n.changesReferences,
              summary.affectedReferences,
            ),
          ],
          _impact(context, l10n.changesManualKept, summary.manualPreserved),
          if (summary.manualExcluded > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l10n.changesManualMatchUnknown),
            ),
          if (summary.providerDefinitionsChanged) ...[
            const SizedBox(height: 6),
            Text(l10n.changesProviderDefinitions),
          ],
          const SizedBox(height: 6),
          Text(
            l10n.changesImpactScope,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (summary.changes.isNotEmpty) ...[
            const SizedBox(height: 16),
            if (summary.detailsTruncated) ...[
              Text(
                l10n.changesFilterScope(summary.changes.length),
                key: const ValueKey('subscription-changes-filter-scope'),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              key: const ValueKey('subscription-changes-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.search,
                prefixIcon: const Icon(Icons.search_rounded),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  key: const ValueKey('subscription-changes-filter-all'),
                  label: Text(l10n.filterAll),
                  selected: _kind == null,
                  onSelected: (_) => setState(() => _kind = null),
                ),
                for (final kind in SubscriptionChangeKind.values)
                  ChoiceChip(
                    key: ValueKey('subscription-changes-filter-${kind.name}'),
                    label: Text(_kindLabel(context, kind)),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
          ],
          if (summary.detailsTruncated) ...[
            const SizedBox(height: 8),
            Text(
              l10n.changesTruncated(summary.changes.length),
              key: const ValueKey('subscription-changes-truncated'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    SubscriptionNodeChange change,
    int index,
  ) {
    final l10n = context.l10n;
    final kind = _kindLabel(context, change.kind);
    final label = change.label.isEmpty ? l10n.changesPrivateNode : change.label;
    final previous = change.previousLabel;
    return ListTile(
      key: ValueKey('subscription-change-entry-$index'),
      leading: Icon(_kindIcon(change.kind)),
      title: Text(label),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kind, style: Theme.of(context).textTheme.labelLarge),
          if (previous != null && previous.isNotEmpty)
            Text(l10n.changesPreviousName(previous)),
          for (final category in change.categories)
            Text(_categoryLabel(context, category)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final changes = widget.summary.changes
        .where((change) {
          if (_kind != null && change.kind != _kind) return false;
          return query.isEmpty ||
              change.label.toLowerCase().contains(query) ||
              (change.previousLabel?.toLowerCase().contains(query) ?? false);
        })
        .toList(growable: false);
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: context.l10n.changesTitle,
      wrapTitle: true,
      actions: const [],
      body: CustomScrollView(
        key: const ValueKey('subscription-changes-scroll'),
        slivers: [
          SliverToBoxAdapter(child: _header(context)),
          if (changes.isEmpty && widget.summary.changes.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.summary.detailsTruncated
                      ? context.l10n.changesNoRetainedMatches
                      : context.l10n.changesNoMatches,
                  key: const ValueKey('subscription-changes-no-matches'),
                ),
              ),
            ),
          SliverList.builder(
            itemCount: changes.length,
            itemBuilder: (context, index) =>
                _entry(context, changes[index], index),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
