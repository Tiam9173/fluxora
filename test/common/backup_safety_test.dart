import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/archive.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/backup_transaction.dart';
import 'package:fluxora/common/profile_recovery.dart';
import 'package:fluxora/models/profile.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart' show yamlWarningCallback;

Archive backup({
  Map<String, dynamic>? config,
  Map<String, String> files = const {},
  bool seal = true,
}) {
  config =
      jsonDecode(jsonEncode(config ?? {'profiles': []}))
          as Map<String, dynamic>;
  for (final profile
      in ((config['profiles'] as List?) ?? []).whereType<Map>()) {
    profile.putIfAbsent(
      'autoUpdateDuration',
      () => const Duration(days: 1).inMicroseconds,
    );
  }
  for (final aggregate
      in ((config['aggregates'] as List?) ?? []).whereType<Map>()) {
    aggregate.putIfAbsent('name', () => 'Aggregate');
  }
  for (final script
      in (((config['scriptProps'] as Map?)?['scripts'] as List?) ?? [])
          .whereType<Map>()) {
    script.putIfAbsent('label', () => 'Fixture script');
  }
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
    ..addFile(
      ArchiveFile.bytes('config.json', utf8.encode(jsonEncode(config))),
    );
  for (final entry in files.entries) {
    archive.addFile(ArchiveFile.bytes(entry.key, utf8.encode(entry.value)));
  }
  if (seal) sealBackupArchive(archive, appVersion: 'fixture');
  return archive;
}

void main() {
  final invalid = throwsA(isA<BackupValidationException>());
  test(
    'restore accepts Core rule spacing, empty dialers and YAML templates',
    () {
      const yaml = '''
node: &node {type: socks5, server: localhost, port: 1080}
defaults: &defaults {type: select, proxies: [DIRECT]}
proxies:
  - {<<: *node, name: Entry, dialer-proxy: ''}
proxy-groups:
  - {<<: [*defaults, {proxies: [missing]}], name: Main}
  - {<<: *defaults, name: Office, proxies: [Entry]}
rules:
  - IP-CIDR, 192.0.2.0/24, Main, no-resolve
  - DOMAIN, example.invalid, PASS-RULE
  - MATCH,Office
''';
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'profiles': [
                {'id': 'p'},
              ],
            },
            files: {'profiles/p.yaml': yaml},
          ),
        ),
      );
      final check = inspection.preflights.values.single;
      expect(check.hasErrors, isFalse, reason: check.issueCodes.toString());
      expect(check.config!['proxy-groups'][0]['proxies'], ['DIRECT']);
      expect(check.config!['proxy-groups'][1]['proxies'], ['Entry']);
      expect(inspection.canRestore(onlyProfiles: true), isTrue);
      expect(inspection.canRestore(onlyProfiles: false), isTrue);
      expect(
        utf8.decode(inspection.archive.findFile('profiles/p.yaml')!.content),
        yaml,
      );
    },
  );

  test('legacy archives do not invent manual nodes; malformed slots fail', () {
    const profile = {'id': 'p'};
    const file = {
      'profiles/p.yaml':
          'proxies: [{type: direct, name: Local}, {type: direct, name: Other}]',
    };
    BackupInspection inspect(Map? sources) => inspectBackup(
      ZipEncoder().encode(
        backup(
          config: {
            'profiles': [profile],
            'manualSourceSlots': ?sources,
          },
          files: file,
        ),
      ),
    );
    expect(inspect(null).manualCount, 0);
    expect(
      inspect({
        'p': [1],
      }).manualSources['p']!.single['name'],
      'Other',
    );
    for (final invalidSources in [
      {
        'p': [-1],
      },
      {
        'p': [2],
      },
      {
        'p': [0, 0],
      },
      {
        'p': ['0'],
      },
      {
        'absent': [1],
      },
    ]) {
      expect(() => inspect(invalidSources), invalid);
    }
    const record = {'name': 'n', 'type': 'direct'};
    expect(manualSourceSlots([record], [record, record]), isEmpty);
    expect(
      manualSourceSlots(
        [record],
        [
          {...record, 'server': 'changed.invalid'},
        ],
      ),
      isEmpty,
    );
  });

  test(
    'unmatched edits invalidate a pending manual restore without entering the ZIP',
    () async {
      final home = await Directory.systemTemp.createTemp('manual-preview-');
      addTearDown(() => home.delete(recursive: true));
      final plan = ProfileRecoveryPlan.exact([
        Profile.normal().copyWith(id: 'demo'),
      ]);
      final destination = File(p.join(home.path, manualSourceFile('demo')));
      const node = {'name': 'n', 'type': 'direct'};
      const sources = {
        'demo': [node],
      };
      Future<String> preview(String secret) async {
        await destination.writeAsString(
          jsonEncode([
            {...node, 'password': secret},
          ]),
        );
        final result = await planManualRestore(home.path, sources, plan);
        expect(result.conflicts, 1);
        expect(result.fingerprint, isNot(contains(secret)));
        return result.fingerprint;
      }

      expect(
        await preview('first-marker'),
        isNot(await preview('second-marker')),
      );
    },
  );

  test('a stale script selection cannot mask an invalid profile', () {
    for (final yaml in [
      'proxies: [',
      'rules: ["MATCH,missing"]',
      'proxy-groups: [{name: Loop, type: select, proxies: [Loop]}]',
      'proxies: [{<<: 1, name: A, type: direct}]',
    ]) {
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'profiles': [
                {'id': 'p'},
              ],
              'scriptProps': {'currentId': 'gone', 'scripts': []},
            },
            files: {'profiles/p.yaml': yaml},
          ),
        ),
      );
      expect(inspection.canRestore(onlyProfiles: true), isFalse, reason: yaml);
      expect(inspection.problems.map((p) => p.code), ['invalid-profile']);
    }
  });

  test(
    'backup previews suppress YAML source excerpts and restore callbacks',
    () {
      final callback = yamlWarningCallback;
      final calls = <String>[];
      yamlWarningCallback = (message, [span]) => calls.add(message);
      try {
        final installed = yamlWarningCallback;
        final archive = backup(
          config: {
            'profiles': [
              {'id': 'local'},
            ],
          },
          files: {'profiles/local.yaml': '%CUSTOM fixture\n---\nrules: []\n'},
        );
        final preview = inspectBackup(ZipEncoder().encodeBytes(archive));
        expect(preview.preflights, contains('profiles/local.yaml'));
        expect(calls, isEmpty);
        expect(yamlWarningCallback, same(installed));
        expect(() => inspectBackup([]), invalid);
        expect(yamlWarningCallback, same(installed));
      } finally {
        yamlWarningCallback = callback;
      }
    },
  );
  test(
    'missing backgrounds are explicit and only owned background paths can restore',
    () {
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'themeProps': {'backgroundImage': 'background-123.png'},
            },
          ),
        ),
      );
      expect(
        inspection.problems.map((p) => p.code),
        contains('missing-background'),
      );
      expect(inspection.canRestore(onlyProfiles: true), isTrue);
      expect(inspection.canRestore(onlyProfiles: false), isFalse);
      expect(
        () => inspectBackup(
          ZipEncoder().encode(
            backup(files: {'backgrounds/elsewhere.txt': 'unexpected'}),
          ),
        ),
        invalid,
      );
    },
  );
  test(
    'versioned backup roundtrip verifies bytes; legacy is explicitly unverified',
    () {
      final archive = backup(
        config: {
          'profiles': [
            {'id': 'p'},
          ],
        },
        files: {'profiles/p.yaml': 'rules: ["MATCH,DIRECT"]'},
      );
      final inspection = inspectBackup(ZipEncoder().encode(archive));
      expect(inspection.integrityVerified, isTrue);
      expect(inspection.canRestore(onlyProfiles: false), isTrue);
      expect(inspection.schemaVersion, 1);
      expect(inspection.createdAt, isNotNull);
      expect(
        inspectBackup(
          ZipEncoder().encode(backup(seal: false)),
        ).integrityVerified,
        isFalse,
      );
    },
  );

  test(
    'manifest corruption, unsupported version and changed payload are rejected',
    () {
      final archive = backup();
      final manifest =
          jsonDecode(utf8.decode(archive.findFile(backupManifestName)!.content))
              as Map;
      manifest['schemaVersion'] = 99;
      archive.addFile(
        ArchiveFile.bytes(
          backupManifestName,
          utf8.encode(jsonEncode(manifest)),
        ),
      );
      expect(() => inspectBackup(ZipEncoder().encode(archive)), invalid);
      final changed = backup();
      changed.addFile(
        ArchiveFile.bytes(
          'config.json',
          utf8.encode('{"profiles":[],"changed":true}'),
        ),
      );
      expect(() => inspectBackup(ZipEncoder().encode(changed)), invalid);
      final bytes = ZipEncoder().encode(backup());
      expect(() => inspectBackup(bytes.sublist(0, bytes.length ~/ 2)), invalid);
    },
  );

  test('unsafe and ambiguous names cannot reach the filesystem', () {
    for (final path in [
      '../config.json',
      'profiles/../config.json',
      '/config.json',
      r'C:\config.json',
      r'profiles\..\secret',
      'profiles/a:stream',
      'profiles/CON.yaml',
      'profiles/a.',
    ]) {
      expect(() => safeBackupPath(path), invalid, reason: path);
      expect(
        () => inspectBackup(ZipEncoder().encode(backup(files: {path: 'data'}))),
        invalid,
        reason: path,
      );
    }
    expect(
      () => inspectBackup(
        ZipEncoder().encode(
          backup(files: {'profiles/A.yaml': '{}', 'profiles/a.yaml': '{}'}),
        ),
      ),
      invalid,
    );
  });

  test(
    'missing source, script and local provider dependencies block their restore scope',
    () {
      final archive = backup(
        config: {
          'profiles': [
            {'id': 'source'},
          ],
          'aggregates': [
            {
              'id': 'aggregate',
              'memberIds': ['missing'],
              'baseProfileId': 'source',
            },
          ],
          'scriptProps': {
            'currentId': 's',
            'scripts': [
              {'id': 's', 'content': ''},
            ],
          },
        },
        files: {
          'profiles/source.yaml':
              'proxy-providers: {local: {type: file, path: absent.yaml}}\n',
        },
      );
      final inspection = inspectBackup(ZipEncoder().encode(archive));
      expect(
        inspection.problems.map((p) => p.code),
        containsAll([
          'missing-local-provider',
          'missing-aggregate-source',
          'missing-script',
        ]),
      );
      expect(inspection.canRestore(onlyProfiles: true), isFalse);
      expect(inspection.canRestore(onlyProfiles: false), isFalse);
      final scriptOnly = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'profiles': [],
              'scriptProps': {
                'scripts': [
                  {'id': 's'},
                ],
              },
            },
          ),
        ),
      );
      expect(scriptOnly.canRestore(onlyProfiles: true), isTrue);
      expect(scriptOnly.canRestore(onlyProfiles: false), isFalse);
    },
  );

  test(
    'derived aggregate body is optional, its actual sources remain required',
    () {
      final config = {
        'profiles': [
          {'id': 'base', 'url': 'https://example.test/sub'},
          {'id': 'generated', 'url': ''},
        ],
        'aggregates': [
          {
            'id': 'a',
            'profileId': 'generated',
            'baseProfileId': 'base',
            'memberIds': [],
          },
        ],
      };
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: config,
            files: {'profiles/base.yaml': 'rules: ["MATCH,DIRECT"]'},
          ),
        ),
      );
      expect(inspection.canRestore(onlyProfiles: true), isTrue);
      expect(
        inspectBackup(
          ZipEncoder().encode(backup(config: config)),
        ).canRestore(onlyProfiles: true),
        isFalse,
      );
    },
  );

  test(
    'script-generated policies remain unknown while YAML syntax is checked',
    () {
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'profiles': [
                {'id': 'base', 'useScriptOverride': true},
              ],
              'scriptProps': {
                'currentId': 's',
                'scripts': [
                  {'id': 's', 'content': 'function main(c) { return c; }'},
                ],
              },
            },
            files: {'profiles/base.yaml': 'rules: ["MATCH,ScriptGenerated"]'},
          ),
        ),
      );
      expect(inspection.canRestore(onlyProfiles: false), isTrue);
      expect(
        inspection.preflights.values.single.issues.any(
          (i) => i.code == 'script_reference_unknown',
        ),
        isTrue,
      );
    },
  );

  test(
    'profile yml is restored to the canonical yaml path, dual bodies are rejected',
    () {
      final profile = Profile.normal().copyWith(id: 'p');
      final plan = ProfileRecoveryPlan.exact([profile]);
      expect(
        plan.remapArchiveFile(ArchiveFile.bytes('profiles/p.yml', [1])).name,
        'profiles/p.yaml',
      );
      expect(
        () => inspectBackup(
          ZipEncoder().encode(
            backup(
              config: {
                'profiles': [
                  {'id': 'p'},
                ],
              },
              files: {'profiles/p.yml': '{}', 'profiles/p.yaml': '{}'},
            ),
          ),
        ),
        invalid,
      );
    },
  );

  test(
    'payload fingerprint ignores creation time but detects file or settings edits',
    () {
      final first = backup();
      final second = backup();
      expect(backupPayloadFingerprint(first), backupPayloadFingerprint(second));
      second.addFile(ArchiveFile.bytes('profiles/p.yaml', [1]));
      expect(
        backupPayloadFingerprint(first),
        isNot(backupPayloadFingerprint(second)),
      );
    },
  );

  test(
    'encrypted profile without its decryption key cannot claim a complete restore',
    () {
      final inspection = inspectBackup(
        ZipEncoder().encode(
          backup(
            config: {
              'profiles': [
                {'id': 'encrypted'},
              ],
            },
            files: {
              'profiles/encrypted.yaml': 'age-encryption.org/v1\nfixture',
            },
          ),
        ),
      );
      expect(inspection.canRestore(onlyProfiles: true), isFalse);
      expect(inspection.problems.single.code, 'missing-decryption-key');
    },
  );

  test(
    'partial write failure restores exact old bytes and removes new files',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'fluxora_restore_rollback_',
      );
      addTearDown(() => root.delete(recursive: true));
      final old = File(p.join(root.path, 'profiles', 'p.yaml'));
      await old.parent.create();
      await old.writeAsBytes([0, 1, 2, 255]);
      var state = 'old';
      await expectLater(
        BackupTransaction(root.path, ['profiles']).run(
          () async {
            await restoreBackupFiles([
              ArchiveFile.bytes('profiles/p.yaml', [3]),
              ArchiveFile.bytes('profiles/new.yaml', [4]),
            ], root.path);
            state = 'new';
            throw StateError('simulated save failure');
          },
          rollbackState: () async {
            state = 'old';
          },
        ),
        invalid,
      );
      expect(await old.readAsBytes(), [0, 1, 2, 255]);
      expect(
        await File(p.join(root.path, 'profiles', 'new.yaml')).exists(),
        isFalse,
      );
      expect(state, 'old');
      expect(
        await root
            .list()
            .where((e) => p.basename(e.path).startsWith('.restore-rollback-'))
            .isEmpty,
        isTrue,
      );
    },
  );

  test(
    'rollback persistence failure retains an independently recoverable snapshot',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'fluxora_restore_recovery_',
      );
      addTearDown(() => root.delete(recursive: true));
      final old = File(p.join(root.path, 'settings.json'));
      await old.writeAsString('old');
      await expectLater(
        BackupTransaction(root.path, ['settings.json']).run(
          () async {
            await old.writeAsString('new');
            throw StateError('simulated write failure');
          },
          recoveryState: {
            'config': {'fixtureSecret': 'recoverable-fixture'},
          },
          rollbackState: () async {
            throw StateError('simulated preference failure');
          },
        ),
        invalid,
      );
      expect(await old.readAsString(), 'old');
      final snapshot =
          (await root.list().where((e) => e is Directory).toList()).single;
      expect(
        await File(p.join(snapshot.path, 'settings.json')).readAsString(),
        'old',
      );
      expect(
        await File(p.join(snapshot.path, 'recovery-state.json')).readAsString(),
        contains('recoverable-fixture'),
      );
    },
  );

  test(
    'destination traversal and a non-directory ancestor fail before writing',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'fluxora_restore_paths_',
      );
      addTearDown(() => root.delete(recursive: true));
      await File(p.join(root.path, 'profiles')).writeAsString('unchanged');
      await expectLater(
        backupTargetPath(root.path, '../outside.yaml'),
        invalid,
      );
      await expectLater(
        restoreBackupFiles([
          ArchiveFile.bytes('profiles/p.yaml', [1]),
        ], root.path),
        invalid,
      );
      expect(
        await File(p.join(root.path, 'profiles')).readAsString(),
        'unchanged',
      );
    },
  );
}
