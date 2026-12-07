import 'dart:async';
import 'package:fluxora/common/quick_control_window.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'duplicate commands are ignored while the same operation is pending',
    () async {
      final activity = QuickActionActivity();
      final pending = Completer<void>();
      final first = activity.run('start', () => pending.future);
      var calls = 0;
      expect(
        await activity.run('start', () async {
          calls++;
        }),
        isFalse,
      );
      expect(calls, 0);
      pending.complete();
      expect(await first, isTrue);
      expect(activity.pending, isNull);
      activity.dispose();
    },
  );
  test('a cancelled start cannot overwrite a newer stop failure', () async {
    final activity = QuickActionActivity();
    final start = Completer<void>();
    final stop = Completer<void>();
    final starting = activity.run('start', () => start.future);
    final stopping = activity.run('stop', () => stop.future, cancelStart: true);
    stop.completeError(StateError('stop refused token=private-token'));
    expect(await stopping, isFalse);
    start.completeError(StateError('old request'));
    expect(await starting, isFalse);
    expect(activity.error, contains('[REDACTED]'));
    expect(activity.error, isNot(contains('private-token')));
    expect(activity.error, isNot(contains('old request')));
    expect(activity.pending, isNull);
    activity.dispose();
  });
  test(
    'disposing the view does not require cancelling a controller command',
    () async {
      final activity = QuickActionActivity();
      final result = Completer<void>();
      final future = activity.run('stop', () => result.future);
      activity.dispose();
      result.completeError(TimeoutException('stop timeout'));
      expect(await future, isFalse);
    },
  );
  test('large groups produce a bounded menu retaining current selection', () {
    final group = Group(
      name: 'Main',
      type: GroupType.Selector,
      now: 'n9999',
      all: List.generate(10000, (i) => Proxy(name: 'n$i', type: 'vless')),
    );
    final nodes = quickControlNodes(group, 'n9999');
    expect(nodes.length, 8);
    expect(nodes.first.name, 'n9999');
    expect(nodes.skip(1).map((e) => e.name), [
      'n0',
      'n1',
      'n2',
      'n3',
      'n4',
      'n5',
      'n6',
    ]);
    expect(quickControlNodes(group, 'n9999', limit: 0), isEmpty);
  });
  test('menu labels redact secrets and control characters', () {
    expect(
      quickMenuLabel('node\nhttps://name:secret@example.com/token'),
      'node [REDACTED]',
    );
    expect(quickMenuLabel('n' * 300).length, lessThanOrEqualTo(72));
  });
  for (final area in [
    const Rect.fromLTWH(0, 0, 1920, 1040),
    const Rect.fromLTWH(-1920, 0, 1920, 1040),
    const Rect.fromLTWH(1920, -600, 1280, 720),
  ]) {
    for (final top in [true, false]) {
      test('panel fits monitor $area, taskbar at top $top', () {
        final anchor = Rect.fromLTWH(
          area.right - 30,
          top ? area.top - 30 : area.bottom,
          24,
          24,
        );
        final rect = quickPanelBounds(anchor, area, const Size(400, 660));
        expect(area.contains(rect.topLeft), isTrue);
        expect(area.contains(rect.bottomRight), isTrue);
      });
    }
  }
}
