import 'dart:convert';

import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VpnProps 托盘点击行为', () {
    test('默认保留托盘增强关闭，左键显示面板、右键显示菜单', () {
      const props = VpnProps();

      expect(props.trayEnhancement, isFalse);
      expect(props.trayLeftClickBehavior, TrayClickBehavior.showPanel);
      expect(props.trayRightClickBehavior, TrayClickBehavior.showMenu);
    });

    test('序列化后能够独立恢复左右键设置及托盘增强设置', () {
      const props = VpnProps(
        trayEnhancement: true,
        trayLeftClickBehavior: TrayClickBehavior.showMenu,
        trayRightClickBehavior: TrayClickBehavior.showPanel,
      );

      final restored = VpnProps.fromJson(
        jsonDecode(jsonEncode(props.toJson())) as Map<String, dynamic>,
      );

      expect(restored.trayEnhancement, isTrue);
      expect(restored.trayLeftClickBehavior, TrayClickBehavior.showMenu);
      expect(restored.trayRightClickBehavior, TrayClickBehavior.showPanel);
    });
  });

  group('VpnProps 端口避让', () {
    test('两个避让开关和通知默认关闭', () {
      const props = VpnProps();

      expect(props.portFallback, isFalse);
      expect(props.controllerPortFallback, isFalse);
      expect(props.portFallbackNotice, isFalse);
    });

    test('开启后能独立序列化并恢复', () {
      const props = VpnProps(
        portFallback: true,
        controllerPortFallback: true,
        portFallbackNotice: true,
      );

      final restored = VpnProps.fromJson(
        jsonDecode(jsonEncode(props.toJson())) as Map<String, dynamic>,
      );

      expect(restored.portFallback, isTrue);
      expect(restored.controllerPortFallback, isTrue);
      expect(restored.portFallbackNotice, isTrue);
    });

    test('旧配置文件没有避让字段时按关闭处理', () {
      final restored = VpnProps.fromJson(<String, dynamic>{'enable': true});

      expect(restored.portFallback, isFalse);
      expect(restored.controllerPortFallback, isFalse);
      expect(restored.portFallbackNotice, isFalse);
    });
  });
}
