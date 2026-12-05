import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prefs extends Fake implements SharedPreferences {
  _Prefs(
    this.original, {
    this.reject = false,
    this.throwOnce = false,
    this.gate,
  });
  final SharedPreferences original;
  bool reject, throwOnce;
  Completer<void>? gate;
  @override
  String? getString(String key) => original.getString(key);
  @override
  bool? getBool(String key) => original.getBool(key);
  @override
  Future<bool> setBool(String key, bool value) => original.setBool(key, value);
  @override
  Future<bool> setString(String key, String value) async {
    if (key == configKey) {
      await gate?.future;
      if (throwOnce) {
        throwOnce = false;
        throw StateError('fixture write error');
      }
      if (reject) {
        reject = false;
        await original.setString(key, value);
        return false;
      }
    }
    return original.setString(key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Completer<SharedPreferences?> old;
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    old = preferences.sharedPreferencesCompleter;
    await old.future;
    globalState.config = const Config(
      themeProps: ThemeProps(backgroundImage: 'background-1.png'),
    );
  });
  tearDown(() => preferences.sharedPreferencesCompleter = old);

  for (final throws in [true, false]) {
    test(
      'failed background save keeps previous selection and preferences, throws=$throws',
      () async {
        preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
          ..complete(_Prefs(prefs, reject: !throws, throwOnce: throws));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final watch = container.listen(themeSettingProvider, (_, _) {});
        addTearDown(watch.close);
        await expectLater(
          container
              .read(themeSettingProvider.notifier)
              .saveBackground(
                const ThemeProps(backgroundImage: 'background-2.png'),
              ),
          throwsStateError,
        );
        expect(
          container.read(themeSettingProvider).backgroundImage,
          'background-1.png',
        );
        expect(
          (await preferences.getConfig())!.themeProps.backgroundImage,
          'background-1.png',
        );
      },
    );
  }

  test('leaving settings while saving publishes only when persisted', () async {
    final gate = Completer<void>();
    preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
      ..complete(_Prefs(prefs, gate: gate));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final watch = container.listen(themeSettingProvider, (_, _) {});
    final saving = container
        .read(themeSettingProvider.notifier)
        .saveBackground(const ThemeProps(backgroundImage: 'background-3.png'));
    expect(globalState.config.themeProps.backgroundImage, 'background-1.png');
    watch.close();
    await container.pump();
    gate.complete();
    await saving;
    expect(globalState.config.themeProps.backgroundImage, 'background-3.png');
    expect(
      (await preferences.getConfig())!.themeProps.backgroundImage,
      'background-3.png',
    );
  });
}
