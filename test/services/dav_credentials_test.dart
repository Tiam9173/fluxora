import 'dart:convert';

import 'package:fluxora/common/dav_client.dart';
import 'package:fluxora/common/backup_secret_policy.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/dav_credentials.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Locked extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('synthetic lock');
}

class _CannotDelete extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #read) {
      return Future<String?>.value(
        jsonEncode(['https://dav.example.invalid/dir', 'synthetic', 'old']),
      );
    }
    throw StateError('synthetic deletion failure');
  }
}

class _Unreadable extends Fake implements FlutterSecureStorage {
  final keys = <String>{};
  @override
  dynamic noSuchMethod(Invocation invocation) {
    final key = invocation.namedArguments[#key] as String;
    if (invocation.memberName == #write) {
      keys.add(key);
      return Future<void>.value();
    }
    if (invocation.memberName == #delete) {
      keys.remove(key);
      return Future<void>.value();
    }
    return Future<String?>.value('{"bad":true}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const legacy = DAV(
    uri: 'https://dav.example.invalid/dir',
    user: 'synthetic',
    password: 'only-in-keychain',
  );
  const vault = DavCredentials();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'opt-in reads legacy, binds access, rotates and disconnects without touching Mesh',
    () async {
      await vault.storage.write(
        key: 'fluxora.mesh.fixture',
        value: 'mesh-only',
      );
      final parsed = DAV.fromJson(legacy.toJson());
      expect(await vault.resolve(parsed), legacy);
      DAV? current = parsed;
      Future<bool> save(DAV? value) async {
        current = value;
        return true;
      }

      final secure = (await vault.replace(
        previous: parsed,
        input: parsed,
        protect: true,
        persist: save,
      ))!;
      expect(current, secure);
      expect(secure.credentialRef, isNotNull);
      final prefs = Config(
        dav: secure,
        themeProps: const ThemeProps(),
      ).toJson();
      expect(jsonEncode(prefs), isNot(contains(legacy.password)));
      expect(await vault.resolve(DAV.fromJson(secure.toJson())), parsed);
      expect(() => DAVClient(secure), throwsStateError);
      await expectLater(
        vault.resolve(secure.copyWith(uri: 'https://other.invalid')),
        throwsA(isA<DavCredentialException>()),
      );
      await expectLater(
        vault.replace(
          previous: secure,
          input: legacy,
          protect: false,
          persist: save,
        ),
        throwsA(isA<DavCredentialException>()),
      );
      final changed = legacy.copyWith(password: 'new-fixture-secret');
      final rotated = (await vault.replace(
        previous: secure,
        input: changed,
        protect: true,
        persist: save,
      ))!;
      expect(rotated.credentialRef, isNot(secure.credentialRef));
      await expectLater(
        vault.resolve(secure),
        throwsA(isA<DavCredentialException>()),
      );
      expect(await vault.resolve(rotated), changed);
      await vault.replace(
        previous: rotated,
        input: null,
        protect: true,
        persist: save,
      );
      expect(current, isNull);
      expect(await vault.storage.readAll(), {
        'fluxora.mesh.fixture': 'mesh-only',
      });
    },
  );

  test(
    'locked vault, failed verification or aborted save keep the old binding',
    () async {
      final bad = _Unreadable();
      for (final storage in <FlutterSecureStorage>[_Locked(), bad]) {
        await expectLater(
          DavCredentials(storage: storage).replace(
            previous: legacy,
            input: legacy,
            protect: true,
            persist: (_) async => fail('must not publish'),
          ),
          throwsA(isA<DavCredentialException>()),
        );
      }
      expect(bad.keys, isEmpty);
      final first = (await vault.replace(
        previous: null,
        input: legacy,
        protect: true,
        persist: (_) async => true,
      ))!;
      await expectLater(
        vault.replace(
          previous: first,
          input: legacy.copyWith(password: 'new-password'),
          protect: true,
          persist: (_) async => false,
        ),
        throwsStateError,
      );
      expect(await vault.resolve(first), legacy);
      expect(await vault.storage.readAll(), hasLength(1));
      await expectLater(
        vault.replace(
          previous: first,
          input: legacy.copyWith(password: 'new-password'),
          protect: true,
          persist: (_) async => throw StateError('interrupted'),
        ),
        throwsStateError,
      );
      expect(await vault.resolve(first), legacy);
      expect(await vault.storage.readAll(), hasLength(2));
    },
  );

  test(
    'missing vault record permits explicit reauthorization or removal, locked vault does not',
    () async {
      final lost = legacy.copyWith(
        password: '',
        credentialRef: '00000000-0000-0000-0000-000000000001',
      );
      await expectLater(
        vault.resolve(lost),
        throwsA(isA<DavCredentialException>()),
      );
      for (final input in [legacy, null]) {
        await expectLater(
          DavCredentials(storage: _Locked()).replace(
            previous: lost,
            input: input,
            protect: true,
            persist: (_) async => fail('locked'),
          ),
          throwsA(isA<DavCredentialException>()),
        );
        final next = await vault.replace(
          previous: lost,
          input: input,
          protect: true,
          persist: (_) async => true,
        );
        if (input == null) {
          expect(next, isNull);
        } else {
          expect(await vault.resolve(next!), legacy);
        }
      }
    },
  );

  test('cleanup failure reports an already committed unbinding', () async {
    var committed = false;
    await expectLater(
      DavCredentials(storage: _CannotDelete()).replace(
        previous: legacy.copyWith(
          password: '',
          credentialRef: '00000000-0000-0000-0000-000000000001',
        ),
        input: null,
        protect: true,
        persist: (next) async {
          expect(next, isNull);
          committed = true;
          return true;
        },
      ),
      throwsA(isA<DavCleanupException>()),
    );
    expect(committed, isTrue);
  });

  test('reject embedded credentials and redact DAV failure text', () {
    for (final suffix in ['?token=synthetic-secret', '#synthetic-secret']) {
      expect(DavCredentials.validAddress('${legacy.uri}$suffix'), isFalse);
    }
    expect(
      DavCredentials.validAddress('https://user:password@dav.invalid'),
      isFalse,
    );
    final diagnostic = localizedWebDavFailure(
      'list',
      StateError('https://user:synthetic-secret@dav.invalid'),
      AppLocalizations(),
    );
    expect(diagnostic, isNot(contains('synthetic-secret')));
  });

  test(
    'synthetic sensitive settings trigger plain archive policy and redact diagnostics',
    () {
      for (final key in [
        'password',
        'url',
        'authorization',
        'secret',
        'private-key',
        'auth-key',
        'token',
        'credentialRef',
        'username',
      ]) {
        final data = {key: 'fixture-canary'};
        expect(
          backupRequiresEncryption(
            'config.json',
            utf8.encode(jsonEncode(data)),
          ),
          isTrue,
          reason: key,
        );
        expect(
          jsonEncode(redactDiagnosticValue(data)),
          isNot(contains('fixture-canary')),
          reason: key,
        );
      }
      expect(
        backupRequiresEncryption(
          'config.json',
          utf8.encode(jsonEncode(legacy.toJson())),
        ),
        isTrue,
      );
      expect(
        backupRequiresEncryption(
          'profiles/providers/local/http',
          utf8.encode('authorization: token'),
        ),
        isTrue,
      );
      expect(
        backupRequiresEncryption(
          'config.json',
          utf8.encode(jsonEncode({'content': '// fixture script'})),
        ),
        isTrue,
      );
    },
  );
}
