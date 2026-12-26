import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fluxora/manager/mesh_manager.dart';
import 'package:fluxora/models/mesh_node.dart';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_restore_preview.dart';
import 'package:fluxora/common/node_overrides.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/atomic_config_storage.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/backup_and_recovery.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yaml/yaml.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../common/dav_client_versioning_integration_test.dart'
    show FakeWebDavServer, clientFor;
import '../support/render_capture.dart';
import '../support/background_fixture.dart';
import 'package:fluxora/services/background_image_store.dart';
import '../support/test_localizations.dart';

// Flutter's widget binding replaces HTTP with a 400 response. Allow only the
// in-memory DAV fixture's bound loopback port inside the transfer zone.
class _LocalDav extends HttpOverrides {
  _LocalDav(this.endpoint);
  final Uri endpoint;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = (_) => 'DIRECT';
    client.connectionFactory = (url, _, _) {
      if (url.origin != endpoint.origin) throw StateError('Unexpected host');
      return Socket.startConnect(InternetAddress.loopbackIPv4, endpoint.port);
    };
    return client;
  }
}

class _RecoveryCore extends Fake implements ClashHandlerInterface {
  @override
  bool get hasLiveProcess => false;

  @override
  Future<bool> forceGc({bool forceFreeOSMemory = false}) async => true;
  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    final raw =
        jsonDecode(jsonEncode(loadYaml(await File(path).readAsString())))
            as Map<String, dynamic>;
    raw['rule'] = raw.remove('rules');
    return Result.success(raw);
  }

  @override
  Future<String> validateConfig(String data, {String? ageSecretKey}) async =>
      '';
  @override
  Future<String> setupConfig(SetupParams params) async => '';
  @override
  Future<String> getExternalProviders() async => '[]';
  @override
  Future<String> getMode() async => 'rule';
  @override
  Future<Map> getProxies() async => {
    'GLOBAL': {
      'name': 'GLOBAL',
      'type': 'Selector',
      'now': 'DIRECT',
      'all': ['DIRECT'],
    },
    'DIRECT': {'name': 'DIRECT', 'type': 'Direct'},
  };
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _NoCoreAccess extends Fake implements ClashHandlerInterface {}

class _FailConfigOnce extends Fake implements SharedPreferences {
  _FailConfigOnce(this.delegate);
  final SharedPreferences delegate;
  var failed = false;
  @override
  String? getString(String key) => delegate.getString(key);
  @override
  bool? getBool(String key) => delegate.getBool(key);
  @override
  Future<bool> setBool(String key, bool value) => delegate.setBool(key, value);
  @override
  Future<bool> setString(String key, String value) async {
    if (key == configKey && !failed) {
      failed = true;
      return false;
    }
    return delegate.setString(key, value);
  }
}

class _BackupPicker extends FilePicker {
  _BackupPicker(this.path);
  final String path;
  Uint8List? savedBytes;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'backup.zip', size: 0, path: path)]);

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    savedBytes = bytes;
    if (bytes != null) await File(path).writeAsBytes(bytes);
    return path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const script = Script(
    id: 'backup-script',
    label: '分流覆写',
    customOptions: {'filter': true},
  );
  const body = '// 路由\nfunction main(config) { return config; }';
  const chain = ChainProxyConfig(
    enable: true,
    dedicatedGroupName: 'My chain',
    frontHops: ['entry', 'relay'],
    hop2Node: 'exit',
    preventDnsLeak: false,
    landingProxies: [
      LandingProxy(
        id: 'exit-id',
        name: 'exit',
        server: 'exit.example.invalid',
        port: 1080,
        username: 'fixture-user',
        password: 'fixture-password',
      ),
    ],
  );
  const profileChain = ProfileChainConfig(
    profileId: 'subscription',
    preProxy: 'entry',
    landingProxy: 'exit',
  );
  late Directory sandbox;
  late Directory source;
  late Directory target;
  late AppController controller;
  late ClashHandlerInterface originalCore;

  setUpAll(() async {
    originalCore = clashCore.clashInterface;
    await AppLocalizations.load(const Locale('en'));
    if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
      await (FontLoader('HarmonyOS_Sans')..addFont(
            rootBundle.load('assets/fonts/HarmonyOS_Sans_SC_Regular.ttf'),
          ))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    }
  });
  tearDownAll(() => clashCore.clashInterface = originalCore);

  void useHome(Directory home) {
    appPath.dataDir = Completer<Directory>()..complete(home);
  }

  setUp(() async {
    clashCore.clashInterface = _RecoveryCore();
    PathProviderPlatform.instance = _Paths();
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    await NodeOverrideStore.instance.restoreBackup({
      'nodes': {},
      'renames': {},
    }, merge: false);
    await appPath.dataDir.future;
    sandbox = await Directory.systemTemp.createTemp('fluxora_backup_test_');
    source = await Directory(p.join(sandbox.path, 'source')).create();
    target = await Directory(p.join(sandbox.path, 'target')).create();
    useHome(source);
    System.platformOverride = 'android';
    // Keep the shared initialization future outside individual fake clocks.
    await meshManager.init();
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: const Size(800, 600),
      brightness: Brightness.light,
      requests: FixedList(0),
      logs: FixedList(0),
      traffics: FixedList(0),
      version: 1,
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    await chainProxyManager.restoreBackupConfig(chain);
    await profileChainManager.restoreBackupConfig({
      'subscription': profileChain,
    }, merge: false);
  });

  tearDown(() async {
    System.platformOverride = null;
    await sandbox.delete(recursive: true);
  });

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            controller = AppController(context, ref);
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Future<List<int>> encryptedRoundTrip() async {
    // The shared fixture contains landing-proxy credentials.
    const password = 'local backup test passphrase';
    final sealed = await controller.backupData(password: password);
    expect(BackupCrypto.hasEncryptedHeader(sealed), isTrue);
    return BackupCrypto.decrypt(sealed, password);
  }

  testWidgets('plaintext export requires explicit consent for sensitive data', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      await expectLater(
        controller.backupData(),
        throwsA(isA<BackupValidationException>()),
      );
      await expectLater(
        controller.backupData(
          password: ' ',
          onInspect: (_) => fail('unexpected preview'),
        ),
        throwsA(isA<BackupValidationException>()),
      );
      final plain = await controller.backupData(
        allowUnencryptedSensitiveContent: true,
      );
      expect(BackupCrypto.hasEncryptedHeader(plain), isFalse);
      final config = inspectBackup(plain).config;
      expect(jsonEncode(config['chainProxy']), contains('fixture-password'));
    });
  });

  testWidgets('legacy SQLite backup preview reads profiles from its database', (
    tester,
  ) async {
    final originalPlatformOverride = System.platformOverride;
    addTearDown(() => System.platformOverride = originalPlatformOverride);
    await mount(tester);
    await tester.runAsync(() async {
      System.platformOverride = 'windows';
      sqfliteFfiInit();
      final databasePath = p.join(sandbox.path, 'legacy.sqlite');
      final database = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
              CREATE TABLE profiles (
                id TEXT,
                label TEXT,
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
      await database.insert('profiles', {
        'id': 'legacy-database-only',
        'label': 'Database-only label',
        'url': 'https://invalid.example/synthetic-backup?token=synthetic-token',
        'last_update_date': 1700000000,
        'auto_update': 1,
        'auto_update_duration_millis': 3600000,
        'subscription_info':
            '{"upload":123,"download":456,"total":789,"expire":1700003600}',
        'selected_map': '{}',
        'unfold_set': '[]',
        'overwrite_type': 'script',
      });
      await database.close();
      final databaseBytes = await File(databasePath).readAsBytes();
      final archive = Archive()
        ..addFile(
          ArchiveFile.bytes(
            'config.json',
            utf8.encode(jsonEncode({'profiles': <Object>[]})),
          ),
        )
        ..addFile(ArchiveFile.bytes('database.sqlite', databaseBytes))
        ..addFile(
          ArchiveFile.bytes(
            'profiles/legacy-database-only.yaml',
            utf8.encode('proxies: []\nrules: ["MATCH,DIRECT"]\n'),
          ),
        );
      final bytes = ZipEncoder().encodeBytes(archive);
      final settingsBefore = jsonEncode(globalState.config.appSetting);
      final profilePath = await appPath.getProfilePath('legacy-database-only');
      final tempBefore = {
        for (final entity in Directory.systemTemp.listSync())
          if (entity is Directory &&
              p.basename(entity.path).startsWith('fluxora_legacy_metadata_'))
            entity.path,
      };

      final preview = await controller.previewRecoveryData(
        bytes,
        RecoveryOption.all,
      );

      final restoredConfig = preview.sourceConfig!;
      expect(restoredConfig.profiles, hasLength(1));
      expect(restoredConfig.profiles.single.id, 'legacy-database-only');
      expect(restoredConfig.profiles.single.label, 'Database-only label');
      expect(
        restoredConfig.profiles.single.url,
        'https://invalid.example/synthetic-backup?token=synthetic-token',
      );
      expect(restoredConfig.profiles.single.subscriptionInfo?.upload, 123);
      expect(restoredConfig.profiles.single.subscriptionInfo?.download, 456);
      expect(restoredConfig.profiles.single.subscriptionInfo?.total, 789);
      expect(
        restoredConfig.profiles.single.subscriptionInfo?.expire,
        1700003600,
      );
      expect(preview.option, RecoveryOption.onlyProfiles);
      expect(await File(profilePath).exists(), isFalse);
      expect(jsonEncode(globalState.config.appSetting), settingsBefore);
      expect({
        for (final entity in Directory.systemTemp.listSync())
          if (entity is Directory &&
              p.basename(entity.path).startsWith('fluxora_legacy_metadata_'))
            entity.path,
      }, tempBefore);
      expect(
        await File(databasePath).readAsBytes(),
        databaseBytes,
        reason: 'Preview must not modify the source database.',
      );

      expect(await controller.confirmRecovery(preview), isEmpty);
      expect(globalState.config.profiles, hasLength(1));
      expect(globalState.config.profiles.single.id, 'legacy-database-only');
      expect(globalState.config.profiles.single.label, 'Database-only label');
      expect(
        globalState.config.profiles.single.url,
        'https://invalid.example/synthetic-backup?token=synthetic-token',
      );
      expect(globalState.config.profiles.single.subscriptionInfo?.upload, 123);
      expect(
        globalState.config.profiles.single.subscriptionInfo?.download,
        456,
      );
      expect(globalState.config.profiles.single.subscriptionInfo?.total, 789);
      expect(
        globalState.config.profiles.single.subscriptionInfo?.expire,
        1700003600,
      );
      final persistedConfig = (await preferences.getConfig())!;
      expect(persistedConfig.profiles, hasLength(1));
      expect(persistedConfig.profiles.single.id, 'legacy-database-only');
      expect(persistedConfig.profiles.single.label, 'Database-only label');
      expect(
        persistedConfig.profiles.single.url,
        'https://invalid.example/synthetic-backup?token=synthetic-token',
      );
      expect(persistedConfig.profiles.single.subscriptionInfo?.upload, 123);
      expect(persistedConfig.profiles.single.subscriptionInfo?.download, 456);
      expect(persistedConfig.profiles.single.subscriptionInfo?.total, 789);
      expect(
        persistedConfig.profiles.single.subscriptionInfo?.expire,
        1700003600,
      );
      expect(jsonEncode(persistedConfig.appSetting), settingsBefore);
      expect(
        await File(profilePath).readAsString(),
        'proxies: []\nrules: ["MATCH,DIRECT"]\n',
      );
      expect(
        await File(databasePath).readAsBytes(),
        databaseBytes,
        reason: 'Recovery must not modify the source database.',
      );
      await expectLater(
        controller.confirmRecovery(preview),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        (await preferences.getConfig())!.profiles.single.id,
        'legacy-database-only',
      );
    });
  });

  testWidgets(
    'legacy backup without SQLite falls back to YAML and preview cancellation writes nothing',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final archive = Archive()
          ..addFile(
            ArchiveFile.bytes(
              'config.json',
              utf8.encode(jsonEncode({'profiles': <Object>[]})),
            ),
          )
          ..addFile(
            ArchiveFile.bytes(
              'profiles/yaml-only-profile.yaml',
              utf8.encode('proxies: []\nrules: ["MATCH,DIRECT"]\n'),
            ),
          );
        final bytes = ZipEncoder().encodeBytes(archive);
        final profilePath = await appPath.getProfilePath('yaml-only-profile');
        final settingsBefore = jsonEncode(globalState.config.appSetting);
        final configBefore = (await preferences.getConfig())!.toJson();

        final preview = await controller.previewRecoveryData(
          bytes,
          RecoveryOption.all,
        );

        expect(preview.option, RecoveryOption.onlyProfiles);
        expect(preview.sourceConfig?.profiles, hasLength(1));
        expect(preview.sourceConfig?.profiles.single.id, 'yaml-only-profile');
        expect(await File(profilePath).exists(), isFalse);
        expect(jsonEncode(globalState.config.appSetting), settingsBefore);
        expect((await preferences.getConfig())!.toJson(), configBefore);
      });
    },
  );

  testWidgets(
    'legacy SQLite failures are redacted and leave config and temporary files intact',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        System.platformOverride = 'windows';
        sqfliteFfiInit();
        final schemaPath = p.join(sandbox.path, 'schema-less.sqlite');
        final schemaDb = await databaseFactoryFfi.openDatabase(
          schemaPath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute('CREATE TABLE unrelated (id TEXT)');
            },
          ),
        );
        await schemaDb.close();
        final schemaLessDatabase = await File(schemaPath).readAsBytes();
        const secretUrl =
            'https://invalid.example/legacy-private?token=fixture-token';
        final settingsBefore = jsonEncode(globalState.config.appSetting);
        final configBefore = (await preferences.getConfig())!.toJson();

        final invalidDatabases = <String, List<int>>{
          'empty': [],
          'truncated': [1, 2, 3, 4, 5, 6, 7, 8],
          'missing-profiles-table': schemaLessDatabase,
        };
        for (final entry in invalidDatabases.entries) {
          final archive = Archive()
            ..addFile(
              ArchiveFile.bytes(
                'config.json',
                utf8.encode(jsonEncode({'profiles': <Object>[]})),
              ),
            )
            ..addFile(ArchiveFile.bytes('database.sqlite', entry.value))
            ..addFile(
              ArchiveFile.bytes(
                'profiles/legacy-private.yaml',
                utf8.encode('proxies: []\nrules: ["MATCH,DIRECT"]\n'),
              ),
            );
          final bytes = ZipEncoder().encodeBytes(archive);
          final tempBefore = {
            for (final entity in Directory.systemTemp.listSync())
              if (entity is Directory &&
                  p
                      .basename(entity.path)
                      .startsWith('fluxora_legacy_metadata_'))
                entity.path,
          };

          await expectLater(
            controller.previewRecoveryData(bytes, RecoveryOption.all),
            throwsA(
              isA<BackupValidationException>().having(
                (error) => error.message,
                'message',
                'Legacy database metadata could not be read.',
              ),
            ),
            reason: entry.key,
          );

          expect(jsonEncode(globalState.config.appSetting), settingsBefore);
          expect((await preferences.getConfig())!.toJson(), configBefore);
          expect(
            {
              for (final entity in Directory.systemTemp.listSync())
                if (entity is Directory &&
                    p
                        .basename(entity.path)
                        .startsWith('fluxora_legacy_metadata_'))
                  entity.path,
            },
            tempBefore,
            reason: '${entry.key} temporary database directory was not removed',
          );
          expect(jsonEncode(globalState.config), isNot(contains(secretUrl)));
          expect(
            jsonEncode(globalState.config),
            isNot(contains('fixture-token')),
          );
        }
      });
    },
  );

  testWidgets(
    'protected WebDAV bindings are device-local on export and restore',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        const original = DAV(
          user: 'fixture',
          uri: 'https://example.invalid/dav',
          password: '',
          credentialRef: '11111111-1111-4111-8111-111111111111',
        );
        globalState.config = globalState.config.copyWith(dav: original);
        final bytes = await encryptedRoundTrip();
        final backup = inspectBackup(bytes);
        expect(backup.config['dav'], isNull);
        expect(
          jsonEncode(backup.config),
          isNot(contains(original.credentialRef!)),
        );
        useHome(target);
        final local = original.copyWith(
          credentialRef: '22222222-2222-4222-8222-222222222222',
        );
        globalState.config = globalState.config.copyWith(dav: local);
        final preview = await controller.previewRecoveryData(
          bytes,
          RecoveryOption.all,
        );
        expect(preview.canRestore, isTrue);
        expect(
          preview.settingsDiff.entries.where((e) => e.path.contains('dav')),
          isEmpty,
        );
        await controller.confirmRecovery(preview);
        expect(globalState.config.dav, local);
        // A modified backup must never select a key on the receiving device.
        final crafted = Archive()
          ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
          ..addFile(
            ArchiveFile.bytes(
              'config.json',
              utf8.encode(
                jsonEncode({'profiles': [], 'dav': original.toJson()}),
              ),
            ),
          );
        sealBackupArchive(crafted, appVersion: 'fixture');
        globalState.config = globalState.config.copyWith(dav: null);
        await controller.recoveryData(
          ZipEncoder().encodeBytes(crafted),
          RecoveryOption.all,
        );
        expect(globalState.config.dav, isNull);
      });
    },
  );

  testWidgets(
    'all three managed protocols restore with fresh, disabled identities',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        await chainProxyManager.restoreBackupConfig(const ChainProxyConfig());
        await profileChainManager.restoreBackupConfig({}, merge: false);
        final local = [
          MeshNode.create(
            'Tailnet',
          ).copyWith(protocolConfig: {'auth-key': 'synthetic-tailnet-fixture'}),
          MeshNode.create('EasyTier', type: MeshProtocol.easytier).copyWith(
            protocolConfig: {
              'network-name': 'isolated',
              'network-secret': 'synthetic-easytier-fixture',
              'peers': ['tcp://127.0.0.1:1'],
            },
          ),
          MeshNode.create('ZeroTier', type: MeshProtocol.zerotier).copyWith(
            enabled: true,
            protocolConfig: {'network': '1234567890abcdef'},
          ),
        ];
        await meshManager.update((_) => local, apply: false);
        final original = meshManager.nodes;
        expect(original.every((node) => node.hasCredential), isTrue);
        final bytes = await controller.backupData();
        final snapshot = inspectBackup(bytes);
        final raw = jsonEncode(snapshot.config['meshNodes']);
        final preview = await controller.previewRecoveryData(
          bytes,
          RecoveryOption.all,
        );
        expect(
          preview.settingsDiff.entries.any((e) => e.path.contains('meshNodes')),
          isTrue,
        );
        expect(raw, isNot(contains('synthetic-')));
        expect(raw, isNot(contains('credentialRef')));
        for (final node in original) {
          expect(raw, isNot(contains(node.credentialRef)));
        }
        useHome(target);
        await controller.recoveryData(bytes, RecoveryOption.all);
        final originalIds = original.map((node) => node.id).toSet();
        final restored = meshManager.nodes.where(
          (n) => !originalIds.contains(n.id),
        );
        expect(restored.map((node) => node.type), MeshProtocol.values);
        expect(
          restored.every((node) => !node.hasCredential && !node.enabled),
          isTrue,
        );
        expect(
          restored.map((node) => node.protocolConfig),
          original.map((node) => node.publicConfig),
        );
        expect(
          meshManager.nodes.take(3).map((node) => node.credentialRef),
          original.map((node) => node.credentialRef),
        );
        await meshManager.update((_) => [], apply: false);
      });
    },
  );

  testWidgets('raw secrets require explicit plaintext consent or encryption', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      await chainProxyManager.restoreBackupConfig(const ChainProxyConfig());
      await profileChainManager.restoreBackupConfig({}, merge: false);
      const profile = Profile(
        id: 'probe',
        label: 'Probe',
        autoUpdateDuration: Duration(days: 1),
      );
      final file = await profile.getFile();
      final provider = File(
        p.join(source.path, 'profiles', 'providers', profile.id, 'cache'),
      );
      await provider.parent.create(recursive: true);
      const clean = 'proxies: []\nrules: ["MATCH,REJECT"]\n';
      const yaml =
          'proxies: [{name: peer, type: easytier, network-secret: fixture-only}]\n'
          'rules: ["MATCH,REJECT"]\n';
      globalState.config = Config(
        themeProps: defaultThemeProps,
        profiles: [profile],
        currentProfileId: profile.id,
      );
      await file.writeAsString(clean);
      await provider.writeAsString(clean);
      final plain = await controller.backupData();
      expect(inspectBackup(plain).integrityVerified, isTrue);
      for (final entry in [file, provider]) {
        await entry.writeAsString(yaml);
        await expectLater(
          controller.backupData(),
          throwsA(
            isA<BackupValidationException>().having(
              (error) => error.message,
              'redacted error',
              appLocalizations.meshBackupBlocked,
            ),
          ),
        );
        expect(await entry.readAsString(), yaml);
        await entry.writeAsString(clean);
      }
      await file.writeAsString(yaml);
      const providerYaml = 'proxies: [{network-secret: fixture-cache}]\n';
      await provider.writeAsString(providerYaml);
      final explicitlyPlain = await controller.backupData(
        allowUnencryptedSensitiveContent: true,
      );
      final plainArchive = inspectBackup(explicitlyPlain).archive;
      const cacheName = 'profiles/providers/probe/cache';
      expect(
        utf8.decode(plainArchive.findFile('profiles/probe.yaml')!.content),
        yaml,
      );
      expect(
        utf8.decode(plainArchive.findFile(cacheName)!.content),
        providerYaml,
      );
      expect(await file.readAsString(), yaml);
      expect(await provider.readAsString(), providerYaml);

      const password = 'local backup test passphrase';
      final sealed = await controller.backupData(
        password: password,
        onInspect: (inspection) => expect(inspection.integrityVerified, isTrue),
      );
      final server = await FakeWebDavServer.start();
      late final List<int> downloaded;
      try {
        downloaded = await HttpOverrides.runWithHttpOverrides(() async {
          final client = clientFor(server);
          expect(await client.pingCompleter.future, isTrue);
          expect(await client.backup(sealed), isTrue);
          expect(server.files.keys.single, endsWith('.zip.enc'));
          expect(server.files.values.single, sealed);
          final entry = (await client.getBackupEntries()).single;
          return client.recovery(entry.name);
        }, _LocalDav(Uri.parse(server.uri)));
      } finally {
        await server.close();
      }
      final unsealed = await BackupCrypto.decrypt(
        Uint8List.fromList(downloaded),
        password,
      );
      final archive = inspectBackup(unsealed).archive;
      expect(
        utf8.decode(archive.findFile('profiles/probe.yaml')!.content),
        yaml,
      );
      expect(utf8.decode(archive.findFile(cacheName)!.content), providerYaml);
      // Existing sensitive files must not block the in-memory comparison.
      await file.writeAsString(clean);
      const priorCache = 'proxies: [{network-secret: old-cache}]\n';
      await provider.writeAsString(priorCache);
      final preview = await controller.previewRecoveryData(
        unsealed,
        RecoveryOption.all,
      );
      expect(preview.canRestore, isTrue);
      expect(await file.readAsString(), clean);
      expect(await provider.readAsString(), priorCache);
      expect(
        preview.profileDiffs.single.diff.entries.map((e) => e.after).join(),
        isNot(contains('fixture-only')),
      );
      await controller.confirmRecovery(preview);
      expect(await file.readAsString(), yaml);
      expect(await provider.readAsString(), providerYaml);
    });
    await tester.pump(const Duration(seconds: 3));
  });

  IconCollection icons(String name, String filename) => IconCollection(
    name: name,
    description: '自定义图标集',
    source: 'https://icons.example/$name.json',
    icons: [
      CollectionIcon(name: '东京', url: 'https://icons.example/$filename.svg'),
    ],
  );

  testWidgets(
    'traffic and application history stay outside configuration backups',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final file = File(
          p.join(source.path, 'traffic_insights', 'history.json'),
        );
        await file.parent.create(recursive: true);
        await file.writeAsString('{"privateApplication":"fixture"}');
        final bytes = await encryptedRoundTrip();
        final archive = ZipDecoder().decodeBytes(bytes);
        expect(
          archive.files.any((f) => f.name.startsWith('traffic_insights/')),
          isFalse,
        );
        expect(await file.readAsString(), contains('privateApplication'));
      });
    },
  );

  testWidgets(
    'full backup restores the background across directories; profiles-only keeps local appearance',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final store = BackgroundImageStore();
        final name = await store.importBytes(
          await backgroundFixturePng(width: 40, height: 60),
        );
        final original = await (await store.file(name)).readAsBytes();
        globalState.config = globalState.config.copyWith(
          themeProps: ThemeProps(
            backgroundImage: name,
            backgroundBlur: .7,
            backgroundShade: .4,
            backgroundCardOpacity: .6,
          ),
        );
        final backup = await encryptedRoundTrip();
        expect(inspectBackup(backup).complete, isTrue);
        useHome(target);
        globalState.config = const Config(themeProps: ThemeProps());
        await controller.recoveryData(backup, RecoveryOption.onlyProfiles);
        expect(globalState.config.themeProps.backgroundImage, isNull);
        expect(await (await store.file(name)).exists(), isFalse);
        await controller.recoveryData(backup, RecoveryOption.all);
        expect(await (await store.file(name)).readAsBytes(), original);
        final restored = (await preferences.getConfig())!.themeProps;
        expect(restored.backgroundImage, name);
        expect(restored.backgroundBlur, .7);
        expect(restored.backgroundCardOpacity, .6);
      });
    },
  );

  for (final platforms in [('android', 'windows'), ('windows', 'android')]) {
    testWidgets(
      'full backup restores imported icon libraries ${platforms.$1} to ${platforms.$2}',
      (tester) async {
        await mount(tester);
        await tester.runAsync(() async {
          System.platformOverride = platforms.$1;
          final imported = [
            icons('Custom', 'backup'),
            icons('Second', 'second'),
          ];
          await IconCollectionStore().save(imported);
          globalState.config = globalState.config.copyWith(
            proxiesStyle: const ProxiesStyle().withGroupIcon(
              'Tokyo',
              imported.first.icons.first.url,
            ),
          );
          final backup = await encryptedRoundTrip();
          useHome(target);
          System.platformOverride = platforms.$2;
          globalState.config = const Config(themeProps: ThemeProps());
          final local = [
            icons('Custom', 'local'),
            icons('Local', 'local-only'),
          ];
          await IconCollectionStore().save(local);
          await controller.recoveryData(backup, RecoveryOption.onlyProfiles);
          expect(
            (await IconCollectionStore().load())
                .map((c) => c.toJson())
                .toList(),
            local.map((c) => c.toJson()).toList(),
          );
          await controller.recoveryData(backup, RecoveryOption.all);
          final restored = await IconCollectionStore().load();
          expect(restored.map((c) => c.name), ['Custom', 'Local', 'Second']);
          expect(restored.first.toJson(), imported.first.toJson());
          expect(restored.last.toJson(), imported.last.toJson());
          expect(
            (await preferences.getConfig())!.proxiesStyle.iconMap[r'^Tokyo$'],
            imported.first.icons.first.url,
          );
        });
      },
    );
  }

  List<int> libraryBackup(Object? iconData, {bool includeIcons = true}) {
    final config = <String, dynamic>{
      ...globalState.config.toJson(),
      if (includeIcons) 'iconCollections': iconData,
    };
    final bytes = utf8.encode(jsonEncode(config));
    return ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile('.fluxora_marker', 2, [123, 125]))
        ..addFile(ArchiveFile('config.json', bytes.length, bytes)),
    );
  }

  testWidgets(
    'override restores explicit empty library but old backups retain local icons',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(
            recoveryStrategy: RecoveryStrategy.override,
          ),
        );
        await IconCollectionStore().save([icons('Local', 'local')]);
        await controller.recoveryData(
          libraryBackup(null, includeIcons: false),
          RecoveryOption.all,
        );
        expect((await IconCollectionStore().load()).single.name, 'Local');
        final incoming = icons('Imported', 'incoming');
        await controller.recoveryData(
          libraryBackup([incoming.toJson()]),
          RecoveryOption.all,
        );
        expect(
          (await IconCollectionStore().load()).single.toJson(),
          incoming.toJson(),
        );
        await controller.recoveryData(libraryBackup([]), RecoveryOption.all);
        expect(await IconCollectionStore().load(), isEmpty);
      });
    },
  );

  testWidgets('invalid library backup fails before replacing existing data', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      final local = icons('Local', 'local');
      await IconCollectionStore().save([local]);
      for (final invalid in <Object?>[
        null,
        {},
        [
          {
            'name': 'invalid',
            'icons': [
              {'name': 'a', 'url': 'file:///secret'},
            ],
          },
        ],
        [local.toJson(), local.toJson()],
        List.generate(9, (i) => icons('Too many $i', 'image').toJson()),
      ]) {
        final previous = globalState.config.toJson();
        await expectLater(
          controller.recoveryData(libraryBackup(invalid), RecoveryOption.all),
          throwsA(isNotNull),
        );
        expect(
          (await IconCollectionStore().load()).single.toJson(),
          local.toJson(),
        );
        expect(globalState.config.toJson(), previous);
      }
    });
  });

  testWidgets(
    'compatible restore refuses an oversized merged icon library without dropping sets',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final local = List.generate(8, (i) => icons('Local $i', 'local-$i'));
        await IconCollectionStore().save(local);
        await expectLater(
          controller.recoveryData(
            libraryBackup([icons('New', 'new').toJson()]),
            RecoveryOption.all,
          ),
          throwsA(isNotNull),
        );
        expect(
          (await IconCollectionStore().load()).map((c) => c.toJson()).toList(),
          local.map((c) => c.toJson()).toList(),
        );
      });
    },
  );

  for (final option in [RecoveryOption.onlyProfiles, RecoveryOption.all]) {
    testWidgets('restore 23 profiles with a stale script selection: $option', (
      tester,
    ) async {
      await mount(tester);
      await tester.runAsync(() async {
        final profiles = [
          for (var i = 0; i < 23; i++)
            Profile(
              id: 'source-$i',
              url: 'https://example.invalid/$i',
              autoUpdate: false,
              autoUpdateDuration: const Duration(days: 1),
            ),
        ];
        final yaml = [
          'proxies:',
          for (var i = 0; i < 150; i++)
            '  - {name: n$i, type: http, server: example.invalid, port: 443, '
                "dialer-proxy: '', skip-cert-verify: true}",
          'rules:',
          '  - IP-CIDR, 192.0.2.0/24, DIRECT, no-resolve',
          '  - MATCH,PASS-RULE',
        ].join('\n');
        String content(Profile p) =>
            p == profiles.first ? yaml : 'rules: ["MATCH,DIRECT"]\n# ${p.id}\n';
        for (final profile in profiles) {
          await (await profile.getFile()).writeAsString(content(profile));
        }
        globalState.config = globalState.config.copyWith(
          profiles: profiles,
          currentProfileId: profiles.first.id,
          scriptProps: const ScriptProps(currentId: 'removed'),
        );
        final bytes = await encryptedRoundTrip();
        final archive = ZipDecoder().decodeBytes(bytes);
        final raw = jsonDecode(
          utf8.decode(archive.findFile('config.json')!.content),
        );
        expect(raw['scriptProps']['scripts'], isEmpty);
        if (option == RecoveryOption.onlyProfiles) {
          expect(raw['scriptProps']['currentId'], isNull);
        } else {
          // Recreate the dangling selection emitted by older clients.
          raw['scriptProps']['currentId'] = 'removed';
          archive.addFile(
            ArchiveFile.bytes('config.json', utf8.encode(jsonEncode(raw))),
          );
          sealBackupArchive(archive, appVersion: '1.1.4-rc.1');
        }
        useHome(target);
        final local = await script.writeContent(body);
        globalState.config = Config(
          themeProps: defaultThemeProps,
          scriptProps: ScriptProps(currentId: local.id, scripts: [local]),
        );
        final preview = await controller.previewRecoveryData(
          option == RecoveryOption.all
              ? ZipEncoder().encodeBytes(archive)
              : bytes,
          option,
        );
        expect(preview.inspection.integrityVerified, isTrue);
        expect(preview.inspection.profileCount, 23);
        expect(preview.inspection.scriptCount, 0);
        expect(
          preview.canRestore,
          isTrue,
          reason: preview.inspection.problems.map((e) => e.code).join(', '),
        );
        expect(globalState.config.profiles, isEmpty);
        expect(await controller.confirmRecovery(preview), isEmpty);
        final restored = (await preferences.getConfig())!;
        expect(restored.profiles.map((p) => p.id), profiles.map((p) => p.id));
        for (final profile in profiles) {
          expect(
            await (await profile.getFile()).readAsString(),
            content(profile),
          );
        }
        if (option == RecoveryOption.onlyProfiles) {
          expect(restored.scriptProps.currentScript?.id, local.id);
          expect(await local.readContent(), body);
        } else {
          expect(restored.scriptProps.currentId, isNull);
        }
      });
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('Android backup restores scripts and both chains on Windows', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      final saved = await script.writeContent(body);
      const profile = Profile(
        id: 'subscription',
        autoUpdateDuration: Duration(days: 1),
      );
      const yaml = 'proxies: []\nrules: ["MATCH,DIRECT"]\n';
      await (await profile.getFile()).writeAsString(yaml);
      globalState.config = globalState.config.copyWith(
        profiles: [profile],
        currentProfileId: profile.id,
        scriptProps: ScriptProps(currentId: saved.id, scripts: [saved]),
      );
      final archive = await encryptedRoundTrip();
      expect(globalState.config.scriptProps.currentScript!.content, isEmpty);
      final zip = await File(
        p.join(sandbox.path, 'backup.zip'),
      ).writeAsBytes(archive);
      useHome(target);
      System.platformOverride = 'windows';
      globalState.config = const Config(themeProps: ThemeProps());
      await chainProxyManager.restoreBackupConfig(const ChainProxyConfig());
      await profileChainManager.restoreBackupConfig({}, merge: false);

      expect(
        await controller.recoveryDataFromFile(
          zip.path,
          RecoveryOption.onlyProfiles,
        ),
        isEmpty,
      );
      expect(await (await profile.getFile()).readAsString(), yaml);
      expect(await script.readContent(), isEmpty);
      expect(chainProxyManager.config.enable, isFalse);
      expect(profileChainManager.getChain(profile.id).hasActiveChains, isFalse);
      await profileChainManager.updateChain(
        'local',
        (chain) => chain.copyWith(preProxy: 'local-entry'),
        reloadCore: false,
      );
      expect(
        await controller.recoveryDataFromFile(zip.path, RecoveryOption.all),
        isEmpty,
      );
      final restored =
          (await preferences.getConfig())!.scriptProps.currentScript!;
      expect(restored.id, saved.id);
      expect(restored.customOptions, saved.customOptions);
      expect(restored.content, isEmpty);
      expect(await restored.readContent(), body);
      expect(chainProxyManager.config.toJson(), chain.toJson());
      expect(
        profileChainManager.getChain('subscription').toJson(),
        profileChain.toJson(),
      );
      final disk = await AtomicConfigStorage(
        p.join(target.path, 'chain_proxies.json'),
      ).load();
      expect(ChainProxyConfig.fromJson(disk).toJson(), chain.toJson());
      final profileDisk = await AtomicConfigStorage(
        p.join(target.path, 'profile_chains.json'),
      ).load();
      expect(profileDisk?['subscription'], profileChain.toJson());
      expect(profileChainManager.getChain('local').preProxy, 'local-entry');
    });
  });

  testWidgets(
    'mesh archive excludes secrets and restore preserves existing nodes',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final node = MeshNode.create('Local Tailnet').copyWith(
          enabled: true,
          protocolConfig: {'auth-key': 'fixture-sensitive-key'},
          bindings: [
            const MeshBinding(profileId: 'subscription', groups: ['Home']),
          ],
        );
        await meshManager.update((_) => [node], apply: false);
        final identity = File(
          p.join(
            source.path,
            'mesh',
            'identities',
            node.id,
            'tailscaled.state',
          ),
        );
        await identity.parent.create(recursive: true);
        await identity.writeAsString('fixture-device-secret');
        final bytes = await encryptedRoundTrip();
        final archive = ZipDecoder().decodeBytes(bytes);
        expect(archive.files.any((f) => f.name.startsWith('mesh/')), false);
        final raw =
            jsonDecode(utf8.decode(archive.findFile('config.json')!.content))
                as Map<String, dynamic>;
        expect(
          jsonEncode(raw['meshNodes']),
          isNot(contains('fixture-sensitive-key')),
        );
        final zip = await File(
          p.join(sandbox.path, 'mesh.zip'),
        ).writeAsBytes(bytes);
        useHome(target);
        await controller.recoveryDataFromFile(zip.path, RecoveryOption.all);
        expect(meshManager.nodes.where((n) => n.id == node.id).length, 1);
        final imported = meshManager.nodes.where((n) => n.id != node.id).single;
        expect(imported.enabled, false);
        expect(imported.protocolConfig.containsKey('auth-key'), false);
        // Older archives have no mesh field and must not erase either record.
        raw.remove('meshNodes');
        archive.addFile(
          ArchiveFile.bytes('config.json', utf8.encode(jsonEncode(raw))),
        );
        archive.removeFile(archive.findFile(backupManifestName)!);
        final oldZip = await File(
          p.join(sandbox.path, 'old-mesh.zip'),
        ).writeAsBytes(ZipEncoder().encode(archive));
        final before = meshManager.nodes.map((n) => n.id).toSet();
        await controller.recoveryDataFromFile(oldZip.path, RecoveryOption.all);
        expect(meshManager.nodes.map((n) => n.id).toSet(), before);
        await meshManager.update((_) => [], apply: false);
      });
    },
  );

  testWidgets(
    'profiles-only restore retains an aggregate that was never enabled',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        const profile = Profile(
          id: 'source',
          label: 'Source',
          autoUpdateDuration: Duration(days: 1),
        );
        const yaml = 'proxies: []\nrules: ["MATCH,DIRECT"]\n';
        await (await profile.getFile()).writeAsString(yaml);
        globalState.config = Config(
          themeProps: defaultThemeProps,
          profiles: [profile],
          currentProfileId: profile.id,
          aggregates: const [
            AggregateProfile(
              id: 'bundle',
              name: 'Bundle',
              baseProfileId: 'source',
            ),
          ],
        ).withAggregateProfiles();
        final id = globalState.config.aggregates.single.profileId!;
        expect(await File(await appPath.getProfilePath(id)).exists(), isFalse);
        final bytes = await encryptedRoundTrip();
        useHome(target);
        globalState.config = const Config(themeProps: ThemeProps());
        await controller.recoveryData(bytes, RecoveryOption.onlyProfiles);
        expect(
          globalState.config.aggregateForProfile(id)?.baseProfileId,
          profile.id,
        );
        expect(globalState.config.profiles.getProfile(id)?.label, 'Bundle');
        expect(await (await profile.getFile()).readAsString(), yaml);
      });
    },
  );

  for (final option in [RecoveryOption.all, RecoveryOption.onlyProfiles]) {
    testWidgets(
      'compatible $option restore reuses the same aggregate identity',
      (tester) async {
        final originalCore = clashCore.clashInterface;
        clashCore.clashInterface = _RecoveryCore();
        addTearDown(() => clashCore.clashInterface = originalCore);
        await mount(tester);
        await tester.runAsync(() async {
          final sourceProfile = Profile.normal().copyWith(
            id: 'source',
            label: 'Source',
            url: 'https://example.invalid/source',
          );
          const yaml = '''
proxies:
  - {name: entry, type: socks5, server: entry.example.invalid, port: 1080}
  - {name: relay, type: socks5, server: relay.example.invalid, port: 1080}
rules: ["MATCH,DIRECT"]
''';
          await (await sourceProfile.getFile()).writeAsString(yaml);
          final original = Config(
            themeProps: defaultThemeProps,
            profiles: [sourceProfile],
            currentProfileId: sourceProfile.id,
            aggregates: const [
              AggregateProfile(
                id: 'bundle',
                name: 'Bundle',
                baseProfileId: 'source',
              ),
            ],
          ).withAggregateProfiles();
          globalState.config = original;
          final backupId = original.aggregates.single.profileId!;
          final bytes = await encryptedRoundTrip();

          useHome(target);
          globalState.config = original.copyWith(
            profiles: [
              sourceProfile,
              original.profiles.last.copyWith(id: 'local-generated'),
            ],
            aggregates: [
              original.aggregates.single.copyWith(profileId: 'local-generated'),
            ],
          );
          await controller.recoveryData(bytes, option);
          expect(globalState.config.profiles, hasLength(2));
          expect(
            globalState.config.aggregates.single.profileId,
            'local-generated',
          );
          expect(globalState.config.profiles.getProfile(backupId), isNull);
          expect(
            globalState.config.profiles.getProfile('source')!.url,
            sourceProfile.url,
          );
          expect(await (await sourceProfile.getFile()).readAsString(), yaml);
        });
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }

  for (final option in RecoveryOption.values) {
    testWidgets('manual source survives $option, remap and two renewals', (
      tester,
    ) async {
      await mount(tester);
      await tester.runAsync(() async {
        const remote = Profile(
          id: 'backup-source',
          url: 'https://example.test/renew',
          autoUpdateDuration: Duration.zero,
        );
        final local = remote.copyWith(id: 'target-source');
        const node = {
          'type': 'http',
          'name': 'manual',
          'server': 'manual.invalid',
          'port': 443,
          'password': 'synthetic-only',
        };
        final yaml = jsonEncode({
          'proxies': [node],
          'rules': ['MATCH,DIRECT'],
        });
        await (await remote.getFile()).writeAsString(yaml);
        File store(Directory home, String id) =>
            File(p.join(home.path, 'manual_proxies_$id.json'));
        await store(source, remote.id).writeAsString(jsonEncode([node]));
        globalState.config = globalState.config.copyWith(
          appSetting: globalState.config.appSetting.copyWith(
            recoveryStrategy: RecoveryStrategy.compatible,
          ),
          profiles: [remote],
          currentProfileId: remote.id,
        );
        final bytes = await encryptedRoundTrip();
        final inspection = inspectBackup(bytes);
        expect(inspection.manualCount, 1);
        expect(
          jsonEncode(inspection.config),
          isNot(contains('synthetic-only')),
        );
        expect(inspection.config['manualSourceSlots'], {
          remote.id: [0],
        });
        // Previewing on the source device does not mutate the source.
        expect(
          (await controller.previewRecoveryData(bytes, option)).manualConflicts,
          0,
        );
        useHome(target);
        System.platformOverride = 'windows';
        globalState.config = globalState.config.copyWith(
          profiles: [local],
          currentProfileId: local.id,
        );
        await (await local.getFile()).writeAsString(
          'proxies: []\nrules: ["MATCH,DIRECT"]\n',
        );
        final destination = store(target, local.id);
        final preview = await controller.previewRecoveryData(bytes, option);
        expect(await destination.exists(), isFalse);
        expect(preview.canRestore, isTrue);
        await controller.confirmRecovery(preview);
        expect(jsonDecode(await destination.readAsString()), [node]);
        expect(await store(target, remote.id).exists(), isFalse);
        for (final revision in [1, 2]) {
          final upstream = {...node, 'server': 'remote-$revision.invalid'};
          await (await local.getFile()).writeAsString(
            jsonEncode({
              'proxies': [upstream],
              'rules': ['MATCH,DIRECT'],
            }),
          );
          await ManualProxyHelper.restoreManualProxies(local);
          final saved =
              loadYaml(await (await local.getFile()).readAsString())['proxies']
                  as List;
          expect(saved.map((e) => e['server']), [
            'remote-$revision.invalid',
            'manual.invalid',
          ]);
          expect(saved.map((e) => e['name']).toSet().length, 2);
          expect(jsonDecode(await destination.readAsString()), [saved.last]);
        }
        final groupName = jsonDecode(
          await destination.readAsString(),
        ).single['name'];
        for (var i = 0; i < 2; i++) {
          await (await local.getFile()).writeAsString(
            jsonEncode({
              'proxies': [],
              'proxy-groups': [
                {
                  'name': groupName,
                  'type': 'select',
                  'proxies': ['DIRECT'],
                },
              ],
              'rules': ['MATCH,DIRECT'],
            }),
          );
          await ManualProxyHelper.restoreManualProxies(local);
          final merged = loadYaml(await (await local.getFile()).readAsString());
          final proxy = merged['proxies'].single;
          expect(proxy['name'], isNot(groupName));
          expect(
            merged['proxy-groups'].first['proxies'],
            contains(proxy['name']),
          );
          expect(
            merged['proxy-groups'].first['proxies'],
            isNot(contains(groupName)),
          );
          expect(jsonDecode(await destination.readAsString()), [proxy]);
        }
        expect(inspectBackup(await encryptedRoundTrip()).manualCount, 1);
        final conflict = await controller.previewRecoveryData(bytes, option);
        expect(conflict.manualConflicts, 1);
        expect(conflict.canRestore, isFalse);
        await expectLater(
          controller.confirmRecovery(conflict),
          throwsA(isA<BackupValidationException>()),
        );
      });
    });
  }

  testWidgets('compatible recovery reuses a matching subscription identity', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      const backupProfile = Profile(
        id: 'backup-profile',
        label: 'Backup label',
        url: 'https://example.test/sub?token=a#backup',
        autoUpdateDuration: Duration(days: 1),
      );
      const localProfile = Profile(
        id: 'local-profile',
        label: 'Local label',
        url: 'HTTPS://EXAMPLE.TEST/sub?token=a#local',
        autoUpdateDuration: Duration(days: 1),
      );
      const backupYaml = 'proxies: []\nrules: ["MATCH,DIRECT"]\n';
      await (await backupProfile.getFile()).writeAsString(backupYaml);
      globalState.config = globalState.config.copyWith(
        profiles: [backupProfile],
        currentProfileId: backupProfile.id,
        aggregateMode: AggregateMode.full,
        aggregateScriptTiming: AggregateScriptTiming.before,
        aggregateMergeNodes: false,
        aggregateMergeGroups: false,
        aggregateMergeRules: false,
        aggregateMergeRuleProviders: false,
        aggregateMergeMemberScripts: false,
        aggregateApplyNodeOverrides: false,
        aggregateOverrideData: const OverrideData(enable: true),
        aggregates: [
          const AggregateProfile(
            id: 'backup-aggregate',
            name: 'Backup aggregate',
            memberIds: ['backup-profile', 'backup-profile'],
          ),
        ],
        currentAggregateId: 'backup-aggregate',
      );
      final backupChain = const ProfileChainConfig(
        profileId: 'backup-profile',
        preProxy: 'backup-entry',
      );
      await profileChainManager.restoreBackupConfig({
        backupProfile.id: backupChain,
      }, merge: false);
      final bytes = await encryptedRoundTrip();

      useHome(target);
      System.platformOverride = 'windows';
      globalState.config = globalState.config.copyWith(
        profiles: [localProfile],
        currentProfileId: 'keep-current',
        aggregateMode: AggregateMode.nodePool,
        aggregateMergeRules: true,
        aggregates: const [],
        currentAggregateId: null,
      );
      await profileChainManager.restoreBackupConfig({
        localProfile.id: ProfileChainConfig(
          profileId: localProfile.id,
          preProxy: 'local-entry',
        ),
      }, merge: false);

      await controller.recoveryData(bytes, RecoveryOption.all);

      expect(globalState.config.profiles, hasLength(2));
      expect(globalState.config.profiles.first.id, localProfile.id);
      expect(globalState.config.profiles.first.label, localProfile.label);
      expect(
        globalState.config.currentProfileId,
        globalState.config.aggregates.single.profileId,
      );
      expect(
        globalState.config.aggregates.single.baseProfileId,
        localProfile.id,
      );
      expect(globalState.config.aggregates.single.id, 'backup-aggregate');
      expect(globalState.config.aggregates.single.memberIds, [localProfile.id]);
      expect(globalState.config.currentAggregateId, 'backup-aggregate');
      expect(globalState.config.aggregateMode, AggregateMode.custom);
      expect(
        globalState.config.aggregateScriptTiming,
        AggregateScriptTiming.after,
      );
      expect(globalState.config.aggregateMergeNodes, isFalse);
      expect(globalState.config.aggregateMergeGroups, isFalse);
      expect(globalState.config.aggregateMergeRules, isFalse);
      expect(globalState.config.aggregateMergeRuleProviders, isFalse);
      expect(globalState.config.aggregateMergeMemberScripts, isFalse);
      expect(globalState.config.aggregateApplyNodeOverrides, isFalse);
      expect(
        globalState.config.aggregateOverrideData,
        const OverrideData(enable: true),
      );
      expect(
        await File(
          p.join(target.path, 'profiles', 'local-profile.yaml'),
        ).readAsString(),
        backupYaml,
      );
      expect(
        await File(
          p.join(target.path, 'profiles', 'backup-profile.yaml'),
        ).exists(),
        isFalse,
      );
      expect(
        profileChainManager.getChain(localProfile.id).preProxy,
        'backup-entry',
      );
    });
  });

  testWidgets(
    'old marked backups report missing bodies and keep local chains',
    (tester) async {
      await mount(tester);
      await tester.runAsync(() async {
        final missing = script.copyWith(digest: body.toMd5());
        final local = await Script.create(
          label: 'Local script',
        ).writeContent(body);
        globalState.config = globalState.config.copyWith(
          scriptProps: ScriptProps(currentId: local.id, scripts: [local]),
        );
        final backup = globalState.config.copyWith(
          scriptProps: ScriptProps(
            currentId: missing.id,
            scripts: [missing, local],
          ),
        );
        final bytes = utf8.encode(jsonEncode(backup));
        final zip = Archive()
          ..addFile(ArchiveFile('.fluxora_marker', 2, [123, 125]))
          ..addFile(ArchiveFile('config.json', bytes.length, bytes));
        final oldBackup = ZipEncoder().encode(zip);

        expect(
          await controller.recoveryData(oldBackup, RecoveryOption.onlyProfiles),
          isEmpty,
        );
        expect(globalState.config.scriptProps.currentScript?.id, local.id);
        await expectLater(
          controller.recoveryData(oldBackup, RecoveryOption.all),
          throwsA(isA<BackupValidationException>()),
        );
        expect(globalState.config.scriptProps.currentId, local.id);
        expect(globalState.config.scriptProps.scripts.single.id, local.id);
        expect(chainProxyManager.config.toJson(), chain.toJson());
        expect(
          profileChainManager.getChain('subscription').toJson(),
          profileChain.toJson(),
        );
      });
    },
  );

  testWidgets(
    'restore preview keeps files unchanged and confirmation restores overrides',
    (tester) async {
      clashCore.clashInterface = _NoCoreAccess();
      await mount(tester);
      await tester.runAsync(() async {
        final profile = Profile.normal().copyWith(
          id: 'backup',
          url: 'https://fixture.test/sub?token=fictional',
        );
        const yaml =
            'proxies: [{name: node, type: direct}]\nrules: ["MATCH,node"]\n';
        await (await profile.getFile()).writeAsString(yaml);
        globalState.config = globalState.config.copyWith(
          profiles: [profile],
          currentProfileId: profile.id,
        );
        await NodeOverrideStore.instance.setOverride(profile.id, 'node', {
          'password': 'fictional-secret',
        });
        await NodeOverrideStore.instance.setRename(
          profile.id,
          'node',
          'renamed',
        );
        final bytes = await encryptedRoundTrip();
        useHome(target);
        final local = profile.copyWith(id: 'local', label: 'Local');
        final localFile = await local.getFile();
        await localFile.writeAsString('rules: ["MATCH,DIRECT"]\n');
        globalState.config = globalState.config.copyWith(
          profiles: [local],
          currentProfileId: local.id,
        );
        await NodeOverrideStore.instance.restoreBackup({
          'nodes': {},
          'renames': {},
        }, merge: false);
        final before = await localFile.readAsBytes();
        final beforeConfig = jsonEncode(globalState.config);
        final preview = await controller.previewRecoveryData(
          bytes,
          RecoveryOption.all,
        );
        expect(preview.canRestore, isTrue);
        expect(await localFile.readAsBytes(), before);
        expect(jsonEncode(globalState.config), beforeConfig);
        final display = preview.settingsDiff.entries
            .map((e) => '${e.before} ${e.after}')
            .join();
        expect(display, isNot(contains('fictional-secret')));
        expect(display, isNot(contains('token=fictional')));
        expect(preview.profileDiffs.single.label, 'profiles/local.yaml');
        await controller.confirmRecovery(preview);
        expect(await localFile.readAsString(), yaml);
        expect(globalState.config.profiles.single.id, 'local');
        expect(
          NodeOverrideStore.instance.overridesFor('local', 'node')?['password'],
          'fictional-secret',
        );
        expect(
          NodeOverrideStore.instance.renameFor('local', 'node'),
          'renamed',
        );
      });
    },
  );

  for (final strategy in RecoveryStrategy.values) {
    testWidgets('partial profile recovery respects $strategy', (tester) async {
      clashCore.clashInterface = _NoCoreAccess();
      await mount(tester);
      await tester.runAsync(() async {
        final good = Profile.normal().copyWith(id: 'good');
        final bad = Profile.normal().copyWith(id: 'bad');
        final local = Profile.normal().copyWith(id: 'local');
        File cache(Directory home, Profile profile) => File(
          p.join(home.path, 'profiles', 'providers', profile.id, 'cache'),
        );
        const yaml = 'rules: ["MATCH,REJECT"]\n';
        await (await good.getFile()).writeAsString(yaml);
        await (await bad.getFile()).writeAsString('proxies: [');
        for (final profile in [good, bad]) {
          final file = cache(source, profile);
          await file.parent.create(recursive: true);
          await file.writeAsString('cache-${profile.id}');
        }
        globalState.config = globalState.config.copyWith(
          profiles: [good, bad],
          currentProfileId: bad.id,
        );
        final bytes = await encryptedRoundTrip();
        useHome(target);
        final localFile = await local.getFile();
        const original = 'rules: ["MATCH,DIRECT"]\n';
        await localFile.writeAsString(original);
        globalState.config = globalState.config.copyWith(
          profiles: [local],
          currentProfileId: local.id,
          appSetting: globalState.config.appSetting.copyWith(
            showLabel: false,
            // Match the one-time Android migration on preferences.getConfig().
            silentLaunch: true,
            recoveryStrategy: strategy,
          ),
        );
        final settings = globalState.config.appSetting;
        final preview = await controller.previewRecoveryData(
          bytes,
          RecoveryOption.all,
        );
        final blocked = throwsA(isA<BackupValidationException>());
        expect(preview.strategy, strategy);
        expect(preview.canRestore, isFalse);
        expect(preview.inspection.problems.single.code, 'invalid-profile');
        await expectLater(controller.confirmRecovery(preview), blocked);
        final goodFile = File(await appPath.getProfilePath(good.id));
        final badFile = File(await appPath.getProfilePath(bad.id));
        if (strategy == RecoveryStrategy.override) {
          expect(preview.recoverableProfileIds, isEmpty);
          await expectLater(
            controller.previewRecoverableProfiles(preview),
            blocked,
          );
          expect(await goodFile.exists(), isFalse);
          expect(globalState.config.profiles, [local]);
        } else {
          expect(preview.recoverableProfileIds, {good.id});
          final partial = await controller.previewRecoverableProfiles(preview);
          expect(partial.option, RecoveryOption.onlyProfiles);
          expect(partial.canRestore, isTrue);
          expect(partial.inspection.integrityVerified, isTrue);
          expect(partial.sourceConfig!.profiles.map((p) => p.id), [good.id]);
          expect(await goodFile.exists(), isFalse);
          expect(await cache(target, good).exists(), isFalse);
          await localFile.writeAsString('rules: []\n');
          await expectLater(
            controller.previewRecoverableProfiles(preview),
            blocked,
          );
          await expectLater(controller.confirmRecovery(partial), blocked);
          expect(await goodFile.exists(), isFalse);
          expect(await localFile.readAsString(), 'rules: []\n');
          await localFile.writeAsString(original);
          final renewed = await controller.previewRecoverableProfiles(preview);
          await controller.confirmRecovery(renewed);
          final restored = (await preferences.getConfig())!;
          expect(restored.profiles.map((p) => p.id), [local.id, good.id]);
          expect(restored.currentProfileId, local.id);
          expect(globalState.config.appSetting, settings);
          expect(jsonEncode(restored.appSetting), jsonEncode(settings));
          expect(await goodFile.readAsString(), yaml);
          expect(await cache(target, good).readAsString(), 'cache-good');
        }
        expect(await localFile.readAsString(), original);
        expect(await badFile.exists(), isFalse);
        expect(await cache(target, bad).exists(), isFalse);
      });
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('edits after restore preview require a fresh confirmation', (
    tester,
  ) async {
    await mount(tester);
    await tester.runAsync(() async {
      final profile = Profile.normal().copyWith(id: 'p');
      final file = await profile.getFile();
      await file.writeAsString('rules: ["MATCH,DIRECT"]\n');
      globalState.config = globalState.config.copyWith(profiles: [profile]);
      final bytes = await encryptedRoundTrip();
      final preview = await controller.previewRecoveryData(
        bytes,
        RecoveryOption.onlyProfiles,
      );
      await file.writeAsString('rules: ["MATCH,REJECT"]\n');
      await expectLater(
        controller.confirmRecovery(preview),
        throwsA(isA<BackupValidationException>()),
      );
      expect(await file.readAsString(), 'rules: ["MATCH,REJECT"]\n');
    });
  });

  testWidgets(
    'override preview describes removed profiles without changing data',
    (tester) async {
      clashCore.clashInterface = _NoCoreAccess();
      await mount(tester);
      await tester.runAsync(() async {
        final incoming = Profile.normal().copyWith(
          id: 'incoming',
          url: 'https://incoming.example.test/sub',
        );
        await (await incoming.getFile()).writeAsString(
          'rules: ["MATCH,DIRECT"]\n',
        );
        globalState.config = globalState.config.copyWith(
          profiles: [incoming],
          currentProfileId: incoming.id,
        );
        final backup = await encryptedRoundTrip();
        useHome(target);
        final removed = incoming.copyWith(
          id: 'removed',
          url: 'https://removed.example.test/sub',
        );
        final measure =
            Platform.environment['FLUXORA_COMPREHENSIVE_BENCH'] == '1';
        final count = measure ? 2000 : 40;
        final saved = jsonEncode({
          'proxies': [
            for (var i = 0; i < count; i++)
              {
                'name': 'node-$i',
                'type': 'ss',
                'server': 'node-$i.example.test',
                'port': 443,
                'cipher': 'aes-128-gcm',
                'password': 'synthetic-removed-secret-$i',
              },
          ],
          'rules': ['MATCH,DIRECT'],
        });
        final file = await removed.getFile();
        await file.writeAsString(saved);
        globalState.config = globalState.config.copyWith(
          profiles: [removed],
          currentProfileId: removed.id,
          appSetting: globalState.config.appSetting.copyWith(
            recoveryStrategy: RecoveryStrategy.override,
          ),
        );
        final beforeConfig = jsonEncode(globalState.config);
        final samples = <Map<String, int>>[];
        for (var sample = 0; sample < (measure ? 5 : 1); sample++) {
          final watch = Stopwatch()..start();
          var lastTick = 0;
          var largestGap = 0;
          void tick() {
            final now = watch.elapsedMicroseconds;
            final gap = now - lastTick;
            if (gap > largestGap) largestGap = gap;
            lastTick = now;
          }

          final heartbeat = Timer.periodic(
            const Duration(milliseconds: 1),
            (_) => tick(),
          );
          late BackupRestorePreview preview;
          try {
            preview = await controller.previewRecoveryData(
              backup,
              RecoveryOption.all,
            );
            tick();
          } finally {
            heartbeat.cancel();
            watch.stop();
          }
          samples.add({
            'elapsed_us': watch.elapsedMicroseconds,
            'event_loop_max_gap_us': largestGap,
          });
          final removedDiff = preview.profileDiffs.singleWhere(
            (item) => item.label == 'profiles/removed.yaml',
          );
          expect(removedDiff.diff.hasChanges, isTrue);
          expect(
            removedDiff.diff.entries.any((entry) => entry.path == 'proxies'),
            isTrue,
          );
          expect(
            removedDiff.diff.entries.map((entry) => entry.before).join(),
            isNot(contains('synthetic-removed-secret')),
          );
          expect(await file.readAsString(), saved);
          expect(jsonEncode(globalState.config), beforeConfig);
          expect(preview.canRestore, isTrue);
        }
        if (measure) {
          final evidence = File(
            'build/comprehensive/restore-preview-${Platform.environment['FLUXORA_BENCH_LABEL'] ?? 'sample'}.json',
          );
          await evidence.parent.create(recursive: true);
          await evidence.writeAsString(
            jsonEncode({'nodes': count, 'samples': samples}),
          );
        }
      });
    },
  );

  testWidgets(
    'controller storage failure rolls back profiles, provider, mesh and settings',
    (tester) async {
      clashCore.clashInterface = _NoCoreAccess();
      await mount(tester);
      await tester.runAsync(() async {
        final profile = Profile.normal().copyWith(id: 'p');
        final sourceFile = await profile.getFile();
        const incomingNode = {
          'name': 'local-source',
          'type': 'http',
          'server': 'fixture.invalid',
          'port': 443,
        };
        await sourceFile.writeAsString(
          jsonEncode({
            'proxies': [incomingNode],
            'rules': ['MATCH,DIRECT'],
          }),
        );
        File manual(Directory dir) =>
            File(p.join(dir.path, 'manual_proxies_p.json'));
        await manual(source).writeAsString(jsonEncode([incomingNode]));
        File cache(Directory root) =>
            File(p.join(root.path, 'profiles', 'providers', 'p', 'cache'));
        await cache(source).parent.create(recursive: true);
        await cache(source).writeAsString('proxies: [{network-secret: new}]\n');
        await meshManager.update(
          (_) => [MeshNode.create('Incoming')],
          apply: false,
        );
        globalState.config = globalState.config.copyWith(profiles: [profile]);
        final bytes = await encryptedRoundTrip();
        useHome(target);
        await meshManager.update(
          (_) => [
            MeshNode.create(
              'Existing',
            ).copyWith(protocolConfig: {'auth-key': 'synthetic-rollback'}),
          ],
          apply: false,
        );
        final existing = meshManager.nodes.single;
        final meshFile = File(await meshManager.filePath);
        final snapshot = await meshFile.readAsBytes();
        const priorCache = 'proxies: [{network-secret: existing}]\n';
        await cache(target).parent.create(recursive: true);
        await cache(target).writeAsString(priorCache);
        final file = await profile.getFile();
        await file.writeAsString('rules: ["MATCH,REJECT"]\n');
        await NodeOverrideStore.instance.setOverride('p', 'test', {
          'password': 'old-secret',
        });
        globalState.config = globalState.config.copyWith(
          nodeExcludeFilter: 'keep-me',
        );
        final previous = globalState.config;
        await preferences.saveConfig(previous);
        final oldCompleter = preferences.sharedPreferencesCompleter;
        final originalPrefs = (await oldCompleter.future)!;
        preferences.sharedPreferencesCompleter = Completer<SharedPreferences?>()
          ..complete(_FailConfigOnce(originalPrefs));
        try {
          await expectLater(
            controller.recoveryData(bytes, RecoveryOption.all),
            throwsA(isA<BackupValidationException>()),
          );
          expect(await file.readAsString(), 'rules: ["MATCH,REJECT"]\n');
          expect(await cache(target).readAsString(), priorCache);
          expect(await manual(target).exists(), isFalse);
          expect(await meshFile.readAsBytes(), snapshot);
          expect(meshManager.nodes.single.id, existing.id);
          expect(
            await meshManager.credentials.read(meshManager.nodes.single),
            'synthetic-rollback',
          );
          expect(globalState.config, previous);
          expect(
            NodeOverrideStore.instance.overridesFor('p', 'test')?['password'],
            'old-secret',
          );
          expect(
            jsonDecode(
              originalPrefs.getString(configKey)!,
            )['nodeExcludeFilter'],
            'keep-me',
          );
        } finally {
          preferences.sharedPreferencesCompleter = oldCompleter;
          await meshManager.update((_) => [], apply: false);
        }
      });
    },
  );

  const screen = Key('backup-screen');

  Future<void> openRecoveryPage(
    WidgetTester tester,
    File file, {
    _BackupPicker? backupPicker,
  }) async {
    globalState.appState = AppState(
      viewSize: const Size(400, 700),
      brightness: Brightness.light,
      requests: FixedList(0),
      logs: FixedList(0),
      traffics: FixedList(0),
      version: 1,
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    FilePicker.platform = backupPicker ?? _BackupPicker(file.path);
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: screen,
          child: MaterialApp(
            locale: testLocale,
            supportedLocales: testSupportedLocales,
            localizationsDelegates: testLocalizationsDelegates,
            navigatorKey: globalState.navigatorKey,
            theme: ThemeData(fontFamily: 'HarmonyOS_Sans'),
            home: Consumer(
              builder: (context, ref, _) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                globalState.appController = AppController(context, ref);
                return const Scaffold(body: BackupAndRecovery());
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('local picker requires a second preview for partial recovery', (
    tester,
  ) async {
    clashCore.clashInterface = _NoCoreAccess();
    final file = File(p.join(sandbox.path, 'mixed.zip'));
    final profiles = [
      for (final id in ['good', 'broken']) Profile.normal().copyWith(id: id),
    ];
    const body = 'rules: ["MATCH,REJECT"]\n';
    await tester.runAsync(() async {
      final zip = Archive()
        ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
        ..addFile(
          ArchiveFile.bytes(
            'config.json',
            utf8.encode(jsonEncode({'profiles': profiles})),
          ),
        )
        ..addFile(ArchiveFile.bytes('profiles/good.yaml', utf8.encode(body)))
        ..addFile(
          ArchiveFile.bytes('profiles/broken.yaml', utf8.encode('rules: [')),
        );
      sealBackupArchive(zip, appVersion: 'Test');
      await file.writeAsBytes(ZipEncoder().encodeBytes(zip));
    });
    await openRecoveryPage(tester, file);

    Future<void> waitFor(Finder finder) async {
      // Reading, validating and restoring the ZIP runs on real file/isolate
      // time. Settling the busy indicator on a fake clock cannot advance it.
      final deadline = Stopwatch()..start();
      while (finder.evaluate().isEmpty &&
          deadline.elapsed < const Duration(seconds: 15)) {
        await tester.pump(const Duration(milliseconds: 40));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      expect(finder, findsOneWidget);
      await tester.pumpAndSettle();
      expect(finder, findsOneWidget);
    }

    final open = find.text(appLocalizations.localRecoveryDesc);
    final option = find.text(appLocalizations.recoveryProfiles);
    final subset = find.textContaining(
      appLocalizations.backupPreviewValidProfiles,
    );
    final confirm = find.widgetWithText(
      FilledButton,
      appLocalizations.uiConfirmRestore,
    );
    for (final cancel in [true, false]) {
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await waitFor(option);
      await tester.tap(option);
      await waitFor(subset);
      expect(confirm, findsNothing);
      await tester.tap(subset);
      await waitFor(confirm);
      expect(subset, findsNothing);
      expect(find.text(appLocalizations.backupPartialHint), findsOneWidget);
      expect(globalState.config.profiles, isEmpty);
      await tester.runAsync(() async {
        expect(
          await File(await appPath.getProfilePath('good')).exists(),
          isFalse,
        );
      });
      if (cancel) {
        await tester.tap(
          find.widgetWithText(TextButton, appLocalizations.cancel),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BackupRestorePreviewDialog), findsNothing);
        expect(globalState.config.profiles, isEmpty);
      } else {
        await tester.tap(confirm);
        await waitFor(
          find.textContaining(
            appLocalizations.recoverySuccess,
            findRichText: true,
          ),
        );
        await tester.tap(
          find.widgetWithText(TextButton, appLocalizations.confirm),
        );
        await tester.pumpAndSettle();
        expect(globalState.config.profiles.single.id, 'good');
        await tester.runAsync(() async {
          expect(
            await File(await appPath.getProfilePath('good')).readAsString(),
            body,
          );
          expect(
            await File(await appPath.getProfilePath('broken')).exists(),
            isFalse,
          );
        });
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'explicit plaintext consent exports sensitive backup without encryption',
    (tester) async {
      final output = File(p.join(sandbox.path, 'unencrypted-backup.zip'));
      final backupPicker = _BackupPicker(output.path);
      await openRecoveryPage(tester, output, backupPicker: backupPicker);

      Future<void> waitFor(Finder finder) async {
        for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
        }
        await tester.pumpAndSettle();
        expect(finder, findsOneWidget);
      }

      final export = find.text(appLocalizations.localBackupDesc);
      await tester.ensureVisible(export);
      await tester.tap(export);
      await waitFor(find.byType(BackupEncryptDialog));
      await tester.tap(find.byTooltip(appLocalizations.encryptBackupDesc));
      await waitFor(find.text(appLocalizations.encryptBackupDesc));
      await tester.tap(find.widgetWithText(TextButton, appLocalizations.close));
      await waitFor(find.byType(BackupEncryptDialog));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(TextButton, appLocalizations.confirm),
      );
      await waitFor(find.byType(BackupInspectionDialog));
      await tester.tap(
        find.descendant(
          of: find.byType(BackupInspectionDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await waitFor(
        find.textContaining(appLocalizations.backupSuccess, findRichText: true),
      );

      final bytes = backupPicker.savedBytes;
      expect(bytes, isNotNull);
      expect(BackupCrypto.hasEncryptedHeader(bytes!), isFalse);
      expect(
        jsonEncode(inspectBackup(bytes).config['chainProxy']),
        contains('fixture-password'),
      );
    },
  );

  testWidgets('local recovery dialog reports a missing script body', (
    tester,
  ) async {
    final config = globalState.config.copyWith(
      scriptProps: const ScriptProps(
        currentId: 'backup-script',
        scripts: [script],
      ),
    );
    final file = File(p.join(sandbox.path, 'old.zip'));
    await tester.runAsync(() async {
      final bytes = utf8.encode(jsonEncode(config));
      final zip = Archive()
        ..addFile(ArchiveFile('.fluxora_marker', 2, [123, 125]))
        ..addFile(ArchiveFile('config.json', bytes.length, bytes));
      await file.writeAsBytes(ZipEncoder().encode(zip));
    });
    await openRecoveryPage(tester, file);
    final capture = const bool.fromEnvironment('UI_REFINEMENT_CAPTURE');
    final recovery = find.text(appLocalizations.localRecoveryDesc);
    await tester.ensureVisible(recovery);
    await tester.pumpAndSettle();
    if (capture) {
      await captureFlutterFrame(
        tester,
        find.byKey(screen),
        'build/core-x/delay-diagnostics/backup-screen.png',
      );
    }
    await tester.tap(recovery);
    for (
      var i = 0;
      i < 80 && find.text(appLocalizations.recoveryAll).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 40));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }
    await tester.tap(find.text(appLocalizations.recoveryAll));
    final warning = find.textContaining('A script body is missing');
    for (var i = 0; i < 80 && warning.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }
    await tester.pumpAndSettle();
    expect(warning, findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirm restore'),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    if (capture) {
      await captureFlutterFrame(
        tester,
        find.byKey(screen),
        'build/core-x/delay-diagnostics/backup-missing-script.png',
      );
    }
    await tester.tap(find.widgetWithText(TextButton, appLocalizations.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(BackupRestorePreviewDialog), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('a pending Mesh edit queues behind the current restore', (
    tester,
  ) async {
    await mount(tester);
    globalState.appController = controller;
    await tester.runAsync(() async {
      final entered = Completer<void>();
      final editQueued = Completer<void>();
      final imported = MeshNode.create('Imported');
      final order = <String>[];
      final restore = controller.withMeshTransaction(() async {
        entered.complete();
        await editQueued.future;
        await meshManager.update((_) {
          order.add('restore');
          return [imported];
        }, apply: false);
      });
      await entered.future;
      // Request the interactive write from outside the reentrant lock.
      final edit = meshManager.update((nodes) {
        order.add('edit');
        return [for (final node in nodes) node.copyWith(displayName: 'Edited')];
      });
      editQueued.complete();
      await Future.wait([restore, edit]).timeout(const Duration(seconds: 10));
      expect(order, ['restore', 'edit']);
      expect(meshManager.nodes.single.id, imported.id);
      expect(meshManager.nodes.single.displayName, 'Edited');
      expect(meshManager.busy, isFalse);
      await meshManager.update((_) => [], apply: false);
    });
  });
}
