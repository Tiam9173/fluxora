import 'package:fluxora/common/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';

enum _ReminderEditorFailure { invalidSettings, saveFailed }

class TrafficReminderEditor extends StatefulWidget {
  final TrafficReminderSettings initial;
  final TrafficReminderStore store;
  const TrafficReminderEditor({
    super.key,
    required this.initial,
    required this.store,
  });
  @override
  State<TrafficReminderEditor> createState() => _TrafficReminderEditorState();
}

class _TrafficReminderEditorState extends State<TrafficReminderEditor> {
  late final _initialQuotaText = widget.initial.limitBytes == null
      ? ''
      : (widget.initial.limitBytes! / 1073741824)
            .toStringAsFixed(9)
            .replaceFirst(RegExp(r'\.?0+$'), '');
  late final _quota = TextEditingController(text: _initialQuotaText);
  late final _day = TextEditingController(text: '${widget.initial.startDay}');
  late bool _enabled = widget.initial.enabled,
      _near = widget.initial.nearLimit,
      _at = widget.initial.atLimit;
  bool _saving = false;
  _ReminderEditorFailure? _failure;
  @override
  void dispose() {
    _quota.dispose();
    _day.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final limit = _quota.text == _initialQuotaText
        ? widget.initial.limitBytes
        : _quota.text.isEmpty
        ? null
        : parseTrafficLimitGiB(_quota.text);
    final day = int.tryParse(_day.text);
    final settings = TrafficReminderSettings(
      enabled: _enabled,
      limitBytes: limit,
      startDay: day ?? 0,
      nearLimit: _near,
      atLimit: _at,
    );
    if (!settings.valid || (_quota.text.isNotEmpty && limit == null)) {
      setState(() => _failure = _ReminderEditorFailure.invalidSettings);
      return;
    }
    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await widget.store.save(settings);
      if (mounted) Navigator.pop(context, settings);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failure = _ReminderEditorFailure.saveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.uiProxyUsageReminder),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.uiOnlyFluxoraProxyTrafficOnThisDeviceNot),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.uiEnableReminder),
              value: _enabled,
              onChanged: _saving ? null : (v) => setState(() => _enabled = v),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('reminder-quota'),
              controller: _quota,
              enabled: !_saving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.l10n.uiReminderQuotaGiB,
                helperText: '1 GiB = 1,073,741,824 B',
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              key: const ValueKey('reminder-day'),
              controller: _day,
              enabled: !_saving,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.uiMonthlyStartDay,
                helperMaxLines: 3,
                helperText:
                    context.l10n.uiUsesTheLastDayOfShorterMonthsCalendar,
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('80%'),
              value: _near,
              onChanged: _saving ? null : (v) => setState(() => _near = v!),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('100%'),
              value: _at,
              onChanged: _saving ? null : (v) => setState(() => _at = v!),
            ),
            Text(
              context.l10n.uiCheckedWhenThisTrafficPageRefreshesInThe,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_failure != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _failure == _ReminderEditorFailure.invalidSettings
                      ? context.l10n.uiEnterAPositiveQuotaAStartDayFrom
                      : context.l10n.uiSettingsCouldNotBeSavedPleaseRetry,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: Text(context.l10n.nodeDetailCancel),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(context.l10n.nodeDetailSave),
      ),
    ],
  );
}
