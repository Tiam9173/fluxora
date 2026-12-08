import 'dart:async';
import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/plugins/vpn.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prefs extends Fake implements SharedPreferences {
  _Prefs(this.original);
  final SharedPreferences original;
  bool reject = false, throwOnce = false;
  void Function()? onWrite;
  Completer<void>? gate;
  @override
  String? getString(String key) => original.getString(key);
  @override
  bool? getBool(String key) => original.getBool(key);
  @override
  Future<bool> setBool(String key, bool value) => original.setBool(key, value);
  @override
  Future<bool> setString(String key, String value) async {
    onWrite?.call();
    await gate?.future;
    if (throwOnce) {
      throwOnce = false;
      throw StateError('fixture write failed');
    }
    // Model the plugin cache advancing even when disk persistence fails.
    await original.setString(key, value);
    if (reject) {
      reject = false;
      return false;
    }
    return true;
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('vpn');
  late Completer<SharedPreferences?> previousStorage;
  late _Prefs storage;
  late ProviderContainer container;
  late ProviderSubscription<AppSettingProps> watch;
  late AppSetting settings;
  late List<bool> nativeWrites;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    // Initialize the channel without notification startup or a real Core.
    globalState.isService = true;
    Vpn();
    globalState.isService = false;
  });
  setUp(() async {
    System.platformOverride = 'android';
    globalState.config = const Config(themeProps: ThemeProps());
    SharedPreferences.setMockInitialValues({});
    storage = _Prefs(await SharedPreferences.getInstance());
    previousStorage = preferences.sharedPreferencesCompleter;
    preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
      ..complete(storage);
    nativeWrites = [];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'setTileLongPressQuickControl') {
        nativeWrites.add(call.arguments as bool);
        return true;
      }
      fail('Unexpected VPN action: ${call.method}');
    });
    container = ProviderContainer();
    watch = container.listen(appSettingProvider, (_, _) {});
    settings = container.read(appSettingProvider.notifier);
  });
  tearDown(() {
    watch.close();
    container.dispose();
    preferences.sharedPreferencesCompleter = previousStorage;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    System.platformOverride = null;
  });

  Config stored() => Config.fromJson(jsonDecode(storage.getString(configKey)!));
  const appEntry = QuickControlPreferences(tileLongPressQuickControl: false);

  for (final throws in [false, true]) {
    test(
      'failed tile config write rolls back and permits retry: throws=$throws',
      () async {
        storage.reject = !throws;
        storage.throwOnce = throws;
        storage.onWrite = () {
          storage.onWrite = null;
          settings.updateState((s) => s.copyWith(showLabel: true));
        };
        await expectLater(
          settings.updateQuickControl(appEntry),
          throwsStateError,
        );
        expect(nativeWrites, [false, true]);
        expect(
          container
              .read(appSettingProvider)
              .quickControl
              .tileLongPressQuickControl,
          isTrue,
        );
        expect(
          stored().appSetting.quickControl.tileLongPressQuickControl,
          isTrue,
        );
        expect(container.read(appSettingProvider).showLabel, isTrue);
        expect(stored().appSetting.showLabel, isTrue);

        await settings.updateQuickControl(appEntry);
        expect(nativeWrites, [false, true, false]);
        expect(
          stored().appSetting.quickControl.tileLongPressQuickControl,
          isFalse,
        );
      },
    );
  }

  test('tile choice finishes saving after leaving settings', () async {
    final started = Completer<void>();
    final gate = Completer<void>();
    storage.gate = gate;
    storage.onWrite = () {
      storage.onWrite = null;
      started.complete();
    };
    final saving = settings.updateQuickControl(appEntry);
    await started.future;
    watch.close();
    await container.pump();
    gate.complete();
    await saving;
    expect(nativeWrites, [false]);
    expect(stored().appSetting.quickControl.tileLongPressQuickControl, isFalse);
  });
}
