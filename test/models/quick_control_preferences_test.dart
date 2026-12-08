import 'dart:convert';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'old configs retain their click behaviour and connection preferences',
    () {
      final config = AppSettingProps.fromJson({'autoRun': true});
      expect(config.quickControl.primaryClick, isNull);
      expect(config.quickControl.showMode, isTrue);
      expect(config.quickControl.tileLongPressQuickControl, isTrue);
      expect(config.autoRun, isTrue);
    },
  );
  test('corrupt fields fall back independently', () {
    final config = AppSettingProps.fromJson({
      'quickControl': {
        'showMode': false,
        'showNode': 'invalid',
        'primaryClick': 'future-value',
        'confirmStop': true,
        'tileLongPressQuickControl': 'invalid',
      },
    });
    expect(config.quickControl.showMode, isFalse);
    expect(config.quickControl.showNode, isTrue);
    expect(config.quickControl.primaryClick, isNull);
    expect(config.quickControl.confirmStop, isTrue);
    expect(config.quickControl.tileLongPressQuickControl, isTrue);
    expect(
      QuickControlPreferences.fromJson(42),
      const QuickControlPreferences(),
    );
  });
  test('settings roundtrip and reset preserve all unrelated fields', () {
    final before = AppSettingProps(
      autoRun: true,
      testUrl: 'https://example.test/check',
      quickControl: const QuickControlPreferences(
        showSpeed: false,
        primaryClick: QuickControlClick.controlCenter,
        tileLongPressQuickControl: false,
      ),
    );
    final restored = AppSettingProps.fromJson(
      jsonDecode(jsonEncode(before.toJson())),
    );
    expect(restored, before);
    final reset = restored.copyWith(
      quickControl: const QuickControlPreferences(),
    );
    expect(reset.autoRun, isTrue);
    expect(reset.testUrl, before.testUrl);
    expect(restored.quickControl.tileLongPressQuickControl, isFalse);
    expect(reset.quickControl.tileLongPressQuickControl, isTrue);
  });
}
