import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestPaths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final originalPaths = PathProviderPlatform.instance;
  setUpAll(() async {
    PathProviderPlatform.instance = _TestPaths();
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    PackageInfo.setMockInitialValues(
      appName: 'Fluxora',
      packageName: 'io.fluxora.app',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
  });
  tearDownAll(() => PathProviderPlatform.instance = originalPaths);
  setUp(() async {
    System.platformOverride = 'linux';
    await preferences.clearPreferences();
  });
  tearDown(() => System.platformOverride = null);

  for (final platform in ['linux', 'windows', 'macos']) {
    test('fresh $platform configuration shows the main window', () async {
      System.platformOverride = platform;
      await globalState.init();
      expect(globalState.config.appSetting.silentLaunch, isFalse);
      expect(globalState.config.appSetting.autoRun, isFalse);
    });

    test(
      '$platform configuration without a launch preference is visible',
      () async {
        System.platformOverride = platform;
        final prefs = (await preferences.sharedPreferencesCompleter.future)!;
        final saved =
            jsonDecode(jsonEncode(const Config(themeProps: ThemeProps())))
                as Map<String, dynamic>;
        (saved['appSetting'] as Map<String, dynamic>).remove('silentLaunch');
        await prefs.setString(configKey, jsonEncode(saved));
        await globalState.init();
        expect(globalState.config.appSetting.silentLaunch, isFalse);
      },
    );

    for (final silent in [true, false]) {
      test(
        'saved $platform silent-launch choice is preserved: $silent',
        () async {
          System.platformOverride = platform;
          final prefs = (await preferences.sharedPreferencesCompleter.future)!;
          await prefs.setString(
            configKey,
            jsonEncode(
              Config(
                themeProps: const ThemeProps(),
                appSetting: AppSettingProps(silentLaunch: silent),
              ),
            ),
          );
          await globalState.init();
          expect(globalState.config.appSetting.silentLaunch, silent);
        },
      );
    }
  }
}
