import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';

import 'subscription_changes_view.dart';

class ProfileSyncProgressOverlay {
  ProfileSyncProgressOverlay(this._overlay)
    : _value = ValueNotifier<ProfileSyncReport>(
        ProfileSyncReport(const <ProfileSyncItem>[], total: 0),
      ) {
    _delay = Timer(const Duration(milliseconds: 350), _show);
  }

  final OverlayState? _overlay;
  final ValueNotifier<ProfileSyncReport> _value;
  late final Timer _delay;
  OverlayEntry? _entry;
  bool _closed = false;

  void update(ProfileSyncReport report) {
    if (_closed) return;
    _value.value = report;
  }

  void _show() {
    if (_closed || _overlay?.mounted != true) return;
    _entry = OverlayEntry(
      builder: (context) => IgnorePointer(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ValueListenableBuilder<ProfileSyncReport>(
                valueListenable: _value,
                builder: (context, report, _) =>
                    ProfileSyncProgressCard(report: report),
              ),
            ),
          ),
        ),
      ),
    );
    _overlay!.insert(_entry!);
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _delay.cancel();
    _entry?.remove();
    _entry = null;
    _value.dispose();
  }
}

class ProfileSyncProgressCard extends StatelessWidget {
  const ProfileSyncProgressCard({super.key, required this.report});

  final ProfileSyncReport report;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.syncProgressTitle),
            const SizedBox(height: 4),
            Text(context.l10n.syncProgress(report.completed, report.total)),
            const SizedBox(height: 6),
            Text(
              context.l10n.syncSummary(
                report.total,
                report.updated,
                report.failed,
                report.skipped,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: report.total == 0 ? null : report.completed / report.total,
            ),
          ],
        ),
      ),
    ),
  );
}

void showProfileSyncResult(
  ProfileSyncReport report, {
  required VoidCallback onDetails,
}) {
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  final l10n = context.l10n;
  final updated = report.items.where(
    (item) => item.status == ProfileSyncStatus.updated,
  );
  final changed = updated
      .where((item) => item.changes?.hasChanges == true)
      .length;
  final noChanges =
      updated.isNotEmpty &&
      updated.every(
        (item) =>
            item.changes?.isComparable == true &&
            item.changes?.hasChanges == false &&
            item.changes?.status == SubscriptionChangeStatus.compared,
      );
  final title = report.failed > 0
      ? l10n.syncSummary(
          report.total,
          report.updated,
          report.failed,
          report.skipped,
        )
      : report.skipped > 0
      ? l10n.syncCompletedWithSkips
      : changed > 0
      ? l10n.changesSyncFound(changed)
      : noChanges
      ? l10n.changesSyncNone
      : l10n.syncAllSucceeded(report.updated);
  final hasInsights = updated.any((item) => item.changes != null);
  final showDetails =
      report.failed > 0 || report.skipped > 0 || (hasInsights && !noChanges);
  globalState.showNotifier(
    title,
    onAction: showDetails ? onDetails : null,
    actionLabel: showDetails
        ? report.failed == 0 && report.skipped == 0 && hasInsights
              ? l10n.changesView
              : l10n.details
        : null,
  );
}

void showProfileSyncDetails(
  ProfileSyncReport report, {
  required Future<ProfileSyncReport> Function(ProfileSyncReport report) onRetry,
  ProfileSyncReport Function(ProfileSyncReport report)? normalizeReport,
}) {
  final context = globalState.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  showSheet<void>(
    context: context,
    props: const SheetProps(maxWidth: 560, isScrollControlled: true),
    builder: (sheetContext, type) => ProfileSyncResultPanel(
      type: type,
      report: report,
      onRetry: onRetry,
      normalizeReport: normalizeReport,
    ),
  );
}

class ProfileSyncResultPanel extends StatefulWidget {
  const ProfileSyncResultPanel({
    super.key,
    required this.type,
    required this.report,
    required this.onRetry,
    this.normalizeReport,
  });

  final SheetType type;
  final ProfileSyncReport report;
  final Future<ProfileSyncReport> Function(ProfileSyncReport report) onRetry;
  final ProfileSyncReport Function(ProfileSyncReport report)? normalizeReport;

  @override
  State<ProfileSyncResultPanel> createState() => _ProfileSyncResultPanelState();
}

class _ProfileSyncResultPanelState extends State<ProfileSyncResultPanel> {
  late ProfileSyncReport _report = widget.report;
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    final current = widget.normalizeReport?.call(_report) ?? _report;
    if (current.retryIds.isEmpty) {
      setState(() => _report = current);
      return;
    }
    setState(() => _retrying = true);
    try {
      final next = await widget.onRetry(current);
      if (mounted) setState(() => _report = next);
    } catch (_) {
      if (mounted) {
        setState(() {
          _report = ProfileSyncReport([
            for (final item in current.items)
              item.status == ProfileSyncStatus.failed
                  ? item.copyWith(issue: ProfileSyncIssue.unknown)
                  : item,
          ], total: current.total);
        });
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  String _issue(BuildContext context, ProfileSyncIssue? issue) {
    final l10n = context.l10n;
    return switch (issue) {
      ProfileSyncIssue.network => l10n.syncIssueNetwork,
      ProfileSyncIssue.timeout => l10n.syncIssueTimeout,
      ProfileSyncIssue.auth => l10n.syncIssueAuth,
      ProfileSyncIssue.rateLimited => l10n.syncIssueRateLimited,
      ProfileSyncIssue.server => l10n.syncIssueServer,
      ProfileSyncIssue.tls => l10n.syncIssueTls,
      ProfileSyncIssue.format => l10n.syncIssueFormat,
      ProfileSyncIssue.io => l10n.syncIssueIo,
      ProfileSyncIssue.unknown || null => l10n.syncIssueUnknown,
    };
  }

  Widget _item(BuildContext context, ProfileSyncItem item, int index) {
    final l10n = context.l10n;
    final (icon, label) = switch (item.status) {
      ProfileSyncStatus.updated => (
        Icons.check_circle_outline,
        l10n.syncUpdated,
      ),
      ProfileSyncStatus.failed => (
        Icons.error_outline,
        _issue(context, item.issue),
      ),
      ProfileSyncStatus.local => (
        Icons.description_outlined,
        l10n.syncSkippedLocal,
      ),
      ProfileSyncStatus.busy => (
        Icons.hourglass_empty_rounded,
        l10n.syncSkippedBusy,
      ),
      ProfileSyncStatus.removed => (
        Icons.delete_outline,
        l10n.syncSourceRemoved,
      ),
      ProfileSyncStatus.changed => (
        Icons.edit_outlined,
        l10n.syncSourceChanged,
      ),
    };
    final changes = item.status == ProfileSyncStatus.updated
        ? item.changes
        : null;
    return ListTile(
      key: ValueKey('profile-sync-result-${item.id}'),
      leading: Icon(icon),
      title: Text(
        item.label.isEmpty
            ? l10n.syncItemLabel(index + 1)
            : '${l10n.syncItemLabel(index + 1)} · ${item.label}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        changes == null
            ? label
            : '$label\n${subscriptionChangeStatusLabel(context, changes)}',
      ),
      onTap: changes == null
          ? null
          : () => showSubscriptionChanges(
              context,
              summary: changes,
              label: item.label,
            ),
      trailing: changes != null
          ? const Icon(Icons.chevron_right_rounded)
          : item.shared
          ? Tooltip(
              message: l10n.syncShared,
              child: const Icon(Icons.link_rounded),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final report = widget.normalizeReport?.call(_report) ?? _report;
    final summary = l10n.syncSummary(
      report.total,
      report.updated,
      report.failed,
      report.skipped,
    );
    final canRetry = !_retrying && report.retryIds.isNotEmpty;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: l10n.syncResultTitle,
      wrapTitle: true,
      actions: const [],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(
                  l10n.syncNotApplied,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (canRetry) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      key: const ValueKey('profile-sync-retry-failed'),
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.syncRetryFailed),
                    ),
                  ),
                ],
                if (_retrying) ...[
                  const SizedBox(height: 8),
                  Text(l10n.syncProgressTitle),
                  const SizedBox(height: 4),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              key: const ValueKey('profile-sync-result-list'),
              itemCount: report.items.length,
              itemBuilder: (context, index) =>
                  _item(context, report.items[index], index),
            ),
          ),
        ],
      ),
    );
  }
}
