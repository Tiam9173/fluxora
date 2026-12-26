import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/flclash_database_extractor.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory sandbox;
  late DebugPrintCallback originalDebugPrint;
  late List<String> logs;

  setUpAll(() async {
    sqfliteFfiInit();
    sandbox = await Directory.systemTemp.createTemp(
      'fluxora_legacy_sqlite_test_',
    );
  });

  setUp(() {
    logs = [];
    originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logs.add(message);
    };
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
  });

  tearDownAll(() async {
    await sandbox.delete(recursive: true);
  });

  Future<String> createDatabase(
    String name, {
    required Object label,
    required String url,
    required String subscriptionInfo,
  }) async {
    final path = '${sandbox.path}/$name.sqlite';
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE profiles (
              id TEXT,
              label,
              url TEXT,
              current_group_name TEXT,
              last_update_date INTEGER,
              auto_update INTEGER,
              auto_update_duration_millis INTEGER,
              subscription_info TEXT,
              selected_map TEXT,
              unfold_set TEXT,
              overwrite_type TEXT
            )
          ''');
        },
      ),
    );
    await db.insert('profiles', {
      'id': 'profile-fixture',
      'label': label,
      'url': url,
      'last_update_date': 1700000000,
      'auto_update': 1,
      'auto_update_duration_millis': 3600000,
      'subscription_info': subscriptionInfo,
      'selected_map': '{}',
      'unfold_set': '[]',
      'overwrite_type': 'script',
    });
    await db.close();
    return path;
  }

  test('reads legacy profile metadata and closes the SQLite file', () async {
    final path = await createDatabase(
      'valid',
      label: 'Synthetic profile',
      url: 'https://invalid.example/synthetic',
      subscriptionInfo: '{}',
    );

    final profiles = await FlClashDatabaseExtractor.extractProfiles(path);

    expect(profiles, hasLength(1));
    expect(profiles.single.id, 'profile-fixture');
    expect(profiles.single.label, 'Synthetic profile');
    expect(profiles.single.url, 'https://invalid.example/synthetic');
    expect(profiles.single.autoUpdate, isTrue);
    expect(
      profiles.single.lastUpdateDate,
      DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );
    expect(await File(path).rename('$path.closed'), isA<File>());
  });

  test(
    'conversion failures never log profile contents or exception text',
    () async {
      const secretUrl = 'https://invalid.example/synthetic-secret';
      const secretToken = 'fixture-token-value';
      final path = await createDatabase(
        'malformed',
        label: 42,
        url: secretUrl,
        subscriptionInfo: '{"token":"$secretToken"}',
      );

      final profiles = await FlClashDatabaseExtractor.extractProfiles(path);

      expect(profiles, isEmpty);
      final output = logs.join('\n');
      expect(output, contains('Failed to convert profile row'));
      expect(output, isNot(contains(secretUrl)));
      expect(output, isNot(contains(secretToken)));
      expect(output, isNot(contains('Synthetic profile')));
      expect(await File(path).rename('$path.closed'), isA<File>());
    },
  );

  test(
    'invalid subscription metadata is ignored without logging its contents',
    () async {
      const secretToken = 'synthetic-subscription-token';
      final path = await createDatabase(
        'invalid-subscription-metadata',
        label: 'Synthetic profile',
        url: 'https://invalid.example/synthetic',
        subscriptionInfo: '{"token":"$secretToken"',
      );

      final profiles = await FlClashDatabaseExtractor.extractProfiles(path);

      expect(profiles, hasLength(1));
      expect(profiles.single.subscriptionInfo, isNull);
      expect(logs.join('\n'), isNot(contains(secretToken)));
      expect(await File(path).rename('$path.closed'), isA<File>());
    },
  );

  test(
    'missing, empty and corrupt databases fail without creating profiles',
    () async {
      final missingPath = '${sandbox.path}/missing.sqlite';
      await expectLater(
        FlClashDatabaseExtractor.extractProfiles(missingPath),
        throwsA(isA<Object>()),
      );
      expect(await File(missingPath).exists(), isFalse);

      final emptyPath = '${sandbox.path}/empty.sqlite';
      await File(emptyPath).writeAsBytes([]);
      await expectLater(
        FlClashDatabaseExtractor.extractProfiles(emptyPath),
        throwsA(isA<Object>()),
      );

      final corruptPath = '${sandbox.path}/corrupt.sqlite';
      await File(corruptPath).writeAsBytes([1, 2, 3, 4, 5, 6, 7, 8]);
      await expectLater(
        FlClashDatabaseExtractor.extractProfiles(corruptPath),
        throwsA(isA<Object>()),
      );
    },
  );
}
