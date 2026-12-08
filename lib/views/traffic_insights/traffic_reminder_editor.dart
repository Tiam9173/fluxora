import 'package:flutter/material.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/traffic_reminder.dart';

String _t(BuildContext c, String zh, String en) =>
    Localizations.localeOf(c).languageCode == 'zh' ? zh : en;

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
  String? _error;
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
      setState(
        () => _error = _t(
          context,
          '请输入正数额度、1–31 的起算日，并至少选择一个提醒阈值。',
          'Enter a positive quota, a start day from 1–31 and at least one threshold.',
        ),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.save(settings);
      if (mounted) Navigator.pop(context, settings);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = _t(
            context,
            '设置未保存，请重试。',
            'Settings could not be saved. Please retry.',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_t(context, '代理用量提醒', 'Proxy usage reminder')),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _t(
                context,
                '仅统计本设备的 Fluxora 代理流量，不是运营商套餐或订阅余额。',
                'Only Fluxora proxy traffic on this device. Not a carrier plan or subscription balance.',
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(_t(context, '启用提醒', 'Enable reminder')),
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
                labelText: _t(context, '提醒额度（GiB）', 'Reminder quota (GiB)'),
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
                labelText: _t(
                  context,
                  '每月起算日（1–31）',
                  'Monthly start day (1–31)',
                ),
                helperMaxLines: 3,
                helperText: _t(
                  context,
                  '当月没有该日期时，取当月最后一天。自然月统计不变。',
                  'Uses the last day of shorter months. Calendar-month statistics stay unchanged.',
                ),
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
              _t(
                context,
                '在流量页面前台刷新时检查，可在应用内查看提醒。后台、息屏或系统通知不可用时不保证及时提醒；记录不完整时不发送超额告警。',
                'Checked when this traffic page refreshes in the foreground. Reminders appear in the app. No timely background or screen-off delivery is promised. Incomplete records suppress quota alerts.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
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
        child: Text(_t(context, '取消', 'Cancel')),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_t(context, '保存', 'Save')),
      ),
    ],
  );
}
