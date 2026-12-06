import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';

void main() {
  const original = Config(
    themeProps: ThemeProps(),
    currentProfileId: 'kept',
    profiles: [
      Profile(id: 'kept', label: 'Keep', autoUpdateDuration: Duration(days: 1)),
    ],
    proxiesStyle: ProxiesStyle(
      concurrencyLimit: 8,
      iconMap: {'Select': 'custom.png'},
    ),
    windowProps: WindowProps(width: 1200, height: 800, isPinned: true),
    scriptProps: ScriptProps(
      scripts: [
        Script(
          id: 'script',
          label: 'Keep',
          content: 'function main(c){return c}',
        ),
      ],
    ),
    nodeExcludeFilter: 'blocked',
  );
  Map<String, Object?> source() =>
      (jsonDecode(jsonEncode(original)) as Map).cast<String, Object?>();

  for (final section in ['proxiesStyle', 'windowProps']) {
    test(
      'invalid $section field preserves unrelated data and valid display fields',
      () {
        final input = source();
        (input[section] as Map)[section == 'proxiesStyle'
                ? 'layout'
                : 'width'] =
            'future-value';
        final snapshot = jsonEncode(input);
        final restored = Config.compatibleFromJson(input);
        expect(restored.profiles, original.profiles);
        expect(restored.currentProfileId, original.currentProfileId);
        expect(restored.scriptProps, original.scriptProps);
        expect(restored.nodeExcludeFilter, original.nodeExcludeFilter);
        expect(restored.proxiesStyle.concurrencyLimit, 8);
        expect(restored.proxiesStyle.iconMap, original.proxiesStyle.iconMap);
        expect(restored.windowProps.height, 800);
        expect(restored.windowProps.isPinned, true);
        expect(restored.proxiesStyle.layout, ProxiesLayout.standard);
        expect(jsonEncode(input), snapshot);
      },
    );
  }

  test('malformed display section cannot discard profiles', () {
    final input = source()..['proxiesStyle'] = ['invalid'];
    final restored = Config.compatibleFromJson(input);
    expect(restored.profiles, original.profiles);
    expect(restored.proxiesStyle, const ProxiesStyle());
  });

  test('valid settings round-trip without changes', () {
    final restored = Config.compatibleFromJson(source());
    expect(restored.proxiesStyle, original.proxiesStyle);
    expect(restored.windowProps, original.windowProps);
  });

  test(
    'compatibility recovery does not silently drop invalid network or script data',
    () {
      for (final section in ['networkProps', 'scriptProps', 'profiles']) {
        final input = source()..[section] = 'invalid';
        expect(() => Config.compatibleFromJson(input), throwsA(isA<Object>()));
      }
    },
  );
}
