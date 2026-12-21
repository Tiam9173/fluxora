// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';

import 'package:fluxora/common/constant.dart';
import 'package:fluxora/common/preferences.dart';
import 'package:fluxora/common/system.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class _Store extends InMemorySharedPreferencesStore {
  _Store() : super.empty();
  final writes = <String>[];
  bool fail = false;
  Completer<void>? migrationStarted;
  Completer<void>? releaseMigration;
  @override
  Future<bool> setValue(String type, String key, Object value) async {
    writes.add(key);
    if (key == 'flutter.silentLaunchAndroidMigrated' &&
        migrationStarted != null) {
      migrationStarted!.complete();
      await releaseMigration!.future;
    }
    if (fail) return false;
    return super.setValue(type, key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Store store;
  late SharedPreferences prefs;
  const config = Config(themeProps: ThemeProps());
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    store = _Store();
    SharedPreferencesStorePlatform.instance = store;
    prefs = (await preferences.sharedPreferencesCompleter.future)!;
  });
  setUp(() async {
    store.fail = false;
    await preferences.clearPreferences();
    store.writes.clear();
  });

  test(
    'preference parser failures keep the type but never the source',
    () async {
      const fixture = '{"invalid":"synthetic-excerpt"';
      await prefs.setString(configKey, fixture);
      await prefs.setString(clashConfigKey, fixture);
      final original = debugPrint;
      final messages = <String>[];
      debugPrint = (String? text, {int? wrapWidth}) => messages.add(text ?? '');
      addTearDown(() => debugPrint = original);
      expect(await preferences.getConfig(), isNull);
      expect(await preferences.getClashConfig(), isNull);
      expect(messages, hasLength(2));
      expect(messages, everyElement(contains('FormatException')));
      expect(messages.join(), isNot(contains('synthetic-excerpt')));
    },
  );

  test('unchanged config saves do not rewrite the preferences file', () async {
    expect(await preferences.saveConfig(config), isTrue);
    store.writes.clear();
    expect(await preferences.saveConfig(config.copyWith()), isTrue);
    expect(store.writes, isEmpty);
  });
  test('a failed write is retried despite the plugin memory cache', () async {
    store.fail = true;
    expect(await preferences.saveConfig(config), isFalse);
    store.fail = false;
    store.writes.clear();
    expect(await preferences.saveConfig(config), isTrue);
    expect(store.writes, contains('flutter.$configKey'));
    await prefs.reload();
    expect(prefs.getString(configKey), isNotNull);
  });
  test('overlapping saves keep the newest config and full data', () async {
    final first = config.copyWith(currentProfileId: 'old');
    final latest = config.copyWith(
      currentProfileId: 'new',
      profiles: [
        Profile(
          id: 'new',
          label: '订阅 🌐',
          autoUpdateDuration: const Duration(hours: 8),
          selectedMap: {for (var i = 0; i < 12000; i++) 'group-$i': 'node-$i'},
        ),
      ],
    );
    expect(
      await Future.wait([
        preferences.saveConfig(first),
        preferences.saveConfig(latest),
      ]),
      [true, true],
    );
    await prefs.reload();
    final decoded = jsonDecode(prefs.getString(configKey)!);
    expect(decoded['currentProfileId'], 'new');
    final restored = (await preferences.getConfig())!;
    expect(restored.profiles.single.label, '订阅 🌐');
    expect(restored.profiles.single.selectedMap['group-11999'], 'node-11999');
  });
  test('read migration cannot overwrite a concurrent user save', () async {
    System.platformOverride = 'android';
    store.migrationStarted = Completer<void>();
    store.releaseMigration = Completer<void>();
    addTearDown(() {
      System.platformOverride = null;
      store.migrationStarted = null;
      store.releaseMigration = null;
    });
    await preferences.saveConfig(config.copyWith(currentProfileId: 'old'));
    final reading = preferences.getConfig();
    await store.migrationStarted!.future;
    final saving = preferences.saveConfig(
      config.copyWith(currentProfileId: 'latest'),
    );
    // Let the save race with the suspended migration, without waiting on the
    // lock the fixed reader owns.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    store.releaseMigration!.complete();
    await reading;
    expect(await saving, isTrue);
    await prefs.reload();
    expect(
      jsonDecode(prefs.getString(configKey)!)['currentProfileId'],
      'latest',
    );
  });
  test(
    'clearing preferences allows the same config to be saved again',
    () async {
      await preferences.saveConfig(config);
      await preferences.clearPreferences();
      store.writes.clear();
      expect(await preferences.saveConfig(config), isTrue);
      expect(store.writes, contains('flutter.$configKey'));
      await prefs.reload();
      expect(prefs.getString(configKey), isNotNull);
    },
  );
}
