import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart' show yamlWarningCallback;

import 'config_preflight.dart';
import 'node_overrides.dart';
import 'bounded_output.dart';
import '../models/models.dart';
import '../models/node_cleanup.dart';

const backupManifestName = 'backup-manifest.json';
const backupSchemaVersion = 1;
const backupMaxBytes = 128 * 1024 * 1024;
const backupMaxExpandedBytes = 256 * 1024 * 1024;
const backupMaxEntryBytes = 32 * 1024 * 1024;
const backupMaxEntries = 10000;

/// Messages deliberately contain no configuration values or parser excerpts.
class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackupProblem {
  const BackupProblem(this.code, this.message, {this.profilesOnly = false});
  final String code;
  final String message;

  /// Whether this problem also prevents a profiles-only restore.
  final bool profilesOnly;
}

class BackupInspection {
  const BackupInspection({
    required this.archive,
    required this.config,
    required this.integrityVerified,
    required this.problems,
    required this.preflights,
    this.manualSources = const {},
    this.createdAt,
    this.appVersion,
    this.schemaVersion,
  });

  final Archive archive;

  /// Internal data; never render or log this map directly.
  final Map<String, dynamic> config;
  final bool integrityVerified;
  final int? schemaVersion;
  final DateTime? createdAt;
  final String? appVersion;
  final List<BackupProblem> problems;
  final Map<String, ConfigPreflightResult> preflights;

  /// Resolved only from validated, visible profile bodies, never a second
  /// unreviewed copy of credentials or executable proxy configuration.
  final Map<String, List<Map<String, dynamic>>> manualSources;

  int get manualCount =>
      manualSources.values.fold(0, (sum, nodes) => sum + nodes.length);

  bool get complete => problems.isEmpty;
  bool canRestore({required bool onlyProfiles}) =>
      !problems.any((problem) => !onlyProfiles || problem.profilesOnly);
  int get profileCount => (config['profiles'] as List? ?? const []).length;
  int get scriptCount =>
      ((config['scriptProps'] as Map?)?['scripts'] as List? ?? const []).length;
}

/// Only mark a node as manual when the stored source and this exact snapshot
/// agree. Names alone can refer to unrelated subscription nodes after renewal.
List<int> manualSourceSlots(List stored, List proxies) {
  final byName = <String, int>{};
  for (var i = 0; i < proxies.length; i++) {
    if (proxies[i] case {'name': String name}) {
      byName[name] = byName.containsKey(name) ? -1 : i;
    }
  }
  final slots = <int>{};
  for (final node in stored) {
    if (node case {'name': String name, 'type': String _}) {
      final index = byName[name] ?? -1;
      if (index >= 0 && nodeConfigEquality.equals(node, proxies[index])) {
        slots.add(index);
      }
    }
  }
  return slots.toList();
}

/// Shared ZIP path validation, including Windows aliases on every platform.
/// Reject rather than silently skip entries, so a restore cannot half succeed.
String safeBackupPath(String name, {bool directory = false}) {
  final normalized = name.replaceAll('\\', '/');
  final path = directory && normalized.endsWith('/')
      ? normalized.substring(0, normalized.length - 1)
      : normalized;
  if (path.isEmpty || path.length > 1024 || path.startsWith('/')) {
    throw const BackupValidationException('Unsafe path in backup.');
  }
  for (final part in path.split('/')) {
    if (part.isEmpty ||
        part == '.' ||
        part == '..' ||
        part.endsWith('.') ||
        part.endsWith(' ') ||
        RegExp(r'[\x00-\x1f<>:"|?*]').hasMatch(part) ||
        RegExp(
          r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)',
          caseSensitive: false,
        ).hasMatch(part)) {
      throw const BackupValidationException('Unsafe path in backup.');
    }
  }
  return path;
}

bool _safeId(Object? value) {
  if (value is! String || value.isEmpty || value.contains(RegExp(r'[/\\]'))) {
    return false;
  }
  try {
    return safeBackupPath(value) == value;
  } on BackupValidationException {
    return false;
  }
}

bool _allowedPath(String name) =>
    name == '.fluxora_marker' ||
    name == backupManifestName ||
    name == 'config.json' ||
    name == 'database.sqlite' ||
    (name.startsWith('backgrounds/') &&
        ThemeProps.readBackgroundImage(name.substring('backgrounds/'.length)) !=
            null) ||
    name.startsWith('profiles/') ||
    name.startsWith('scripts/');

/// Preserves the existing Fluxora ZIP payload and adds a versioned manifest.
/// Checksums detect corruption; authenticity requires the existing AES-GCM envelope.
void sealBackupArchive(
  Archive archive, {
  required String appVersion,
  DateTime? createdAt,
}) {
  final files = <String, Object>{};
  for (final file in archive.files.where((file) => file.isFile)) {
    if (file.name == backupManifestName) continue;
    files[file.name] = {
      'bytes': file.content.length,
      'sha256': sha256.convert(file.content).toString(),
    };
  }
  final bytes = utf8.encode(
    jsonEncode({
      'format': 'fluxora-backup',
      'schemaVersion': backupSchemaVersion,
      'appVersion': appVersion,
      'createdAt': (createdAt ?? DateTime.now()).toUtc().toIso8601String(),
      'containsSecrets': true,
      'scope': [
        'settings',
        'profiles',
        'provider-cache',
        'scripts',
        'chain-settings',
        'icon-collections',
        'node-overrides',
        'manual-node-sources',
        'page-background',
      ],
      'excluded': [
        'warp-account',
        'helper-credentials',
        'webdav-keychain',
        'managed-mesh-credentials',
        'mesh-device-state',
        'runtime-history',
        'shared-rule-cache',
        'downloaded-geodata',
        'system-network-state',
      ],
      'files': files,
    }),
  );
  archive.addFile(ArchiveFile.bytes(backupManifestName, bytes));
}

/// Read-only inspection. Does not extract files, execute scripts or contact Core.
BackupInspection inspectBackup(List<int> bytes) {
  // The YAML library prints source excerpts for unknown directives. A
  // password-protected input is still private during the restore preview.
  final warnings = yamlWarningCallback;
  try {
    yamlWarningCallback = (_, [span]) {};
    if (bytes.isEmpty || bytes.length > backupMaxBytes) {
      throw const BackupValidationException(
        'Backup is empty or exceeds 128 MiB.',
      );
    }
    final directory = ZipDirectory()..read(InputMemoryStream(bytes));
    if (directory.fileHeaders.isEmpty ||
        directory.fileHeaders.length > backupMaxEntries) {
      throw const BackupValidationException('Invalid backup entry count.');
    }
    final names = <String>{};
    var total = 0;
    // Check central/local headers before any decompression. The archive decoder
    // otherwise deduplicates names, which hides ambiguous overwrite targets.
    for (final header in directory.fileHeaders) {
      final file = header.file;
      if (file == null) {
        throw const BackupValidationException('Invalid ZIP entry.');
      }
      final isDirectory =
          file.filename.endsWith('/') || file.filename.endsWith('\\');
      final name = safeBackupPath(file.filename, directory: isDirectory);
      if (file.filename != header.filename ||
          !names.add(name.toLowerCase()) ||
          ((header.externalFileAttributes >> 16) & 0xf000) == 0xa000 ||
          (file.flags & 1) != 0 ||
          (!isDirectory && !_allowedPath(name))) {
        throw const BackupValidationException(
          'Ambiguous or unsupported ZIP entry.',
        );
      }
      total += header.uncompressedSize;
      if (header.uncompressedSize < 0 ||
          header.uncompressedSize > backupMaxEntryBytes ||
          ((file.flags & 8) == 0 &&
              file.uncompressedSize != header.uncompressedSize) ||
          total > backupMaxExpandedBytes) {
        throw const BackupValidationException(
          'Backup expanded size exceeds limits.',
        );
      }
    }
    final archive = Archive();
    for (final header in directory.fileHeaders) {
      final file = header.file!;
      if (file.filename.endsWith('/') || file.filename.endsWith('\\')) continue;
      final output = BoundedOutputMemoryStream(
        header.uncompressedSize,
        const BackupValidationException(
          'Backup entry exceeds its declared size.',
        ),
      );
      file.decompress(output);
      final data = output.getBytes();
      if (data.length != header.uncompressedSize ||
          getCrc32(data) != header.crc32) {
        throw const BackupValidationException('Backup file checksum mismatch.');
      }
      archive.addFile(ArchiveFile.bytes(safeBackupPath(file.filename), data));
    }
    final configFile = archive.findFile('config.json');
    if (configFile == null) {
      throw const BackupValidationException('Backup config.json is missing.');
    }
    final raw = jsonDecode(utf8.decode(configFile.content));
    if (raw is! Map<String, dynamic>) {
      throw const BackupValidationException(
        'Backup settings must be a JSON object.',
      );
    }
    final manifestFile = archive.findFile(backupManifestName);
    Map<String, dynamic>? manifest;
    if (manifestFile != null) {
      final decoded = jsonDecode(utf8.decode(manifestFile.content));
      if (decoded is! Map<String, dynamic> ||
          decoded['format'] != 'fluxora-backup' ||
          decoded['schemaVersion'] != backupSchemaVersion ||
          decoded['files'] is! Map ||
          decoded['createdAt'] is! String ||
          DateTime.tryParse(decoded['createdAt'] as String) == null) {
        throw const BackupValidationException(
          'Unsupported backup format or schema version.',
        );
      }
      manifest = decoded;
      final records = decoded['files'] as Map;
      if (records.length != archive.files.length - 1) {
        throw const BackupValidationException(
          'Backup manifest does not match its files.',
        );
      }
      for (final file in archive.files) {
        if (file.name == backupManifestName) continue;
        final record = records[file.name];
        if (record is! Map ||
            record['bytes'] != file.content.length ||
            record['sha256'] != sha256.convert(file.content).toString()) {
          throw const BackupValidationException(
            'Backup integrity verification failed.',
          );
        }
      }
    }
    final problems = <BackupProblem>[];
    void problem(String code, String message, {bool profiles = false}) =>
        problems.add(BackupProblem(code, message, profilesOnly: profiles));
    final theme = raw['themeProps'];
    if (theme is Map && theme['backgroundImage'] != null) {
      final name = ThemeProps.readBackgroundImage(theme['backgroundImage']);
      if (name == null || archive.findFile('backgrounds/$name') == null) {
        problem('missing-background', 'The custom page background is missing.');
      }
    }
    final profileIds = <String>{};
    final profiles = raw['profiles'];
    if (profiles != null && profiles is! List) {
      throw const BackupValidationException('Invalid profile metadata.');
    }
    // Existing backups may use integer profile identities; the app's normal
    // compatibility loader performs the same lossless conversion.
    for (final item in (profiles as List? ?? const []).whereType<Map>()) {
      if (item['id'] is int) item['id'] = item['id'].toString();
    }
    if (raw['currentProfileId'] is int) {
      raw['currentProfileId'] = raw['currentProfileId'].toString();
    }
    final aggregateRows = raw['aggregates'] is List
        ? (raw['aggregates'] as List).whereType<Map>().toList()
        : const <Map>[];
    final sourceIds = {
      for (final aggregate in aggregateRows) ...[
        aggregate['baseProfileId'],
        if (aggregate['memberIds'] is List) ...aggregate['memberIds'] as List,
      ],
    };
    // Aggregate output is derived from its saved sources and need not have
    // been materialized before the first activation.
    final generatedIds = {
      for (final aggregate in aggregateRows)
        if (_safeId(aggregate['profileId']) &&
            !sourceIds.contains(aggregate['profileId']))
          aggregate['profileId'],
    };
    final scriptProps = raw['scriptProps'];
    if (scriptProps != null && scriptProps is! Map) {
      throw const BackupValidationException('Invalid script metadata.');
    }
    final scripts = (scriptProps as Map?)?['scripts'];
    if (scripts != null && scripts is! List) {
      throw const BackupValidationException('Invalid script list.');
    }
    final scriptIds = <String>{};
    for (final item in (scripts as List? ?? const [])) {
      if (item is! Map ||
          !_safeId(item['id']) ||
          !scriptIds.add(item['id'] as String)) {
        throw const BackupValidationException(
          'Invalid or duplicate script identity.',
        );
      }
      final body = item['content'];
      final bodyFile = archive.findFile('scripts/${item['id']}.js');
      if ((body is! String || body.trim().isEmpty) &&
          (bodyFile == null || utf8.decode(bodyFile.content).trim().isEmpty)) {
        problem(
          'missing-script',
          'A script body is missing; full restore is unavailable.',
        );
      }
    }
    // Older backups can retain a deleted selection. Mirror ScriptProps.realId
    // only in the decoded settings after validating all declared script bodies.
    final currentScript = scriptProps?['currentId'];
    if (currentScript is String && !scriptIds.contains(currentScript)) {
      scriptProps!['currentId'] = null;
    } else if (currentScript != null && currentScript is! String) {
      problem('missing-current-script', 'The selected script is missing.');
    }
    final scriptConfigured = scriptIds.contains(currentScript);
    final profileRows = <String, Map>{};
    for (final item in (profiles ?? const [])) {
      if (item is! Map ||
          !_safeId(item['id']) ||
          !profileIds.add(item['id'] as String)) {
        throw const BackupValidationException(
          'Invalid or duplicate profile identity.',
        );
      }
      final id = item['id'] as String;
      profileRows[id] = item;
      if (archive.findFile('profiles/$id.yaml') != null &&
          archive.findFile('profiles/$id.yml') != null) {
        throw const BackupValidationException(
          'Multiple bodies for one profile.',
        );
      }
      if (archive.findFile('profiles/$id.yaml') == null &&
          archive.findFile('profiles/$id.yml') == null &&
          !(generatedIds.contains(id) &&
              (item['url'] == null || item['url'] == ''))) {
        problem(
          'missing-profile',
          'A profile body is missing.',
          profiles: true,
        );
      }
    }
    if (raw.containsKey('nodeOverrides')) {
      final overrides = NodeOverrideStore.validateBackup(raw['nodeOverrides']);
      for (final section in overrides.values.cast<Map>()) {
        if (section.keys.any((id) => !profileIds.contains(id))) {
          problem(
            'missing-override-profile',
            'Local node overrides refer to a missing profile.',
          );
        }
      }
    }
    final preflights = <String, ConfigPreflightResult>{};
    for (final file in archive.files) {
      final parts = file.name.split('/');
      if (parts.length != 2 ||
          parts.first != 'profiles' ||
          !(file.name.endsWith('.yaml') || file.name.endsWith('.yml'))) {
        continue;
      }
      final id = parts.last.replaceFirst(RegExp(r'\.ya?ml$'), '');
      final check = preflightConfig(
        utf8.decode(file.content),
        scriptPending:
            scriptConfigured && profileRows[id]?['useScriptOverride'] != false,
      );
      preflights[file.name] = check;
      if (check.issues.any((issue) => issue.code == 'encrypted_input') &&
          (profileRows[id]?['ageSecretKey'] is! String ||
              (profileRows[id]!['ageSecretKey'] as String).trim().isEmpty)) {
        problem(
          'missing-decryption-key',
          'An encrypted profile has no saved decryption key.',
          profiles: true,
        );
      }
      if (check.hasErrors) {
        problem(
          'invalid-profile',
          'A profile failed configuration preflight.',
          profiles: true,
        );
      }
      for (final section in ['proxy-providers', 'rule-providers']) {
        final providers = check.config?[section];
        if (providers is! Map) continue;
        for (final provider in providers.values.whereType<Map>()) {
          if (provider['type'] != 'file') continue;
          final path = provider['path'];
          String? safePath;
          if (path is String) {
            try {
              safePath = safeBackupPath(path.replaceFirst(RegExp(r'^\./'), ''));
            } on BackupValidationException {
              /* External paths are not portable. */
            }
          }
          if (safePath == null ||
              !safePath.startsWith('profiles/') ||
              archive.findFile(safePath) == null) {
            problem(
              'missing-local-provider',
              'A local file provider is not included at its required path.',
              profiles: true,
            );
          }
        }
      }
    }
    final manual = <String, List<Map<String, dynamic>>>{};
    if (raw.containsKey('manualSourceSlots')) {
      const invalid = BackupValidationException('Invalid manual node source.');
      final sources = raw['manualSourceSlots'];
      if (sources is! Map) throw invalid;
      for (final entry in sources.entries) {
        final id = entry.key;
        final slots = entry.value;
        if (id is! String ||
            !profileIds.contains(id) ||
            generatedIds.contains(id) ||
            slots is! List ||
            slots.isEmpty) {
          throw invalid;
        }
        final check =
            preflights['profiles/$id.yaml'] ?? preflights['profiles/$id.yml'];
        if (check == null || check.hasErrors) continue; // Partial restore.
        final proxies = check.config?['proxies'];
        if (proxies is! List || slots.length > proxies.length) throw invalid;
        final names = <String>{};
        final rows = <Map<String, dynamic>>[];
        for (final index in slots) {
          if (index is! int || index < 0 || index >= proxies.length) {
            throw invalid;
          }
          final node = proxies[index];
          if (node is! Map ||
              node['type'] is! String ||
              node['name'] is! String ||
              !names.add(node['name'])) {
            throw invalid;
          }
          rows.add(Map<String, dynamic>.from(node));
        }
        if (manualSourceSlots(rows, proxies).length != rows.length) {
          throw invalid;
        }
        manual[id] = rows;
      }
    }
    if (raw['currentProfileId'] case final String id
        when !profileIds.contains(id)) {
      problem(
        'missing-current-profile',
        'The selected profile is not in this backup.',
        profiles: true,
      );
    }
    final aggregates = raw['aggregates'];
    if (aggregates != null && aggregates is! List) {
      throw const BackupValidationException('Invalid aggregate metadata.');
    }
    final aggregateIds = <String>{};
    for (final item in (aggregates as List? ?? const [])) {
      if (item is! Map ||
          !_safeId(item['id']) ||
          !aggregateIds.add(item['id'] as String) ||
          item['memberIds'] is! List) {
        throw const BackupValidationException(
          'Invalid or duplicate aggregate identity.',
        );
      }
      for (final id in [item['baseProfileId'], ...item['memberIds'] as List]) {
        if (id != null && !profileIds.contains(id)) {
          problem(
            'missing-aggregate-source',
            'An aggregate source profile is missing.',
            profiles: true,
          );
        }
      }
    }
    if (raw['currentAggregateId'] case final String id
        when !aggregateIds.contains(id)) {
      problem(
        'missing-current-aggregate',
        'The selected aggregate is missing.',
        profiles: true,
      );
    }
    final chains = raw['profileChains'];
    if (chains != null && chains is! Map) {
      throw const BackupValidationException('Invalid profile chain metadata.');
    }
    for (final entry in (chains as Map? ?? const {}).entries) {
      if (entry.value is! Map ||
          !profileIds.contains(entry.key) ||
          (entry.value as Map)['profileId'] != entry.key) {
        problem(
          'missing-chain-profile',
          'A chain refers to a missing profile.',
        );
      }
    }
    if (manifest != null) {
      try {
        Config.compatibleFromJson(
          jsonDecode(jsonEncode(raw)) as Map<String, dynamic>,
        );
        if (raw['chainProxy'] case final Map<String, dynamic> value) {
          ChainProxyConfig.fromJson(value);
        }
      } catch (_) {
        problem(
          'invalid-settings-schema',
          'Saved settings do not match a supported schema.',
          profiles: true,
        );
      }
    }
    return BackupInspection(
      archive: archive,
      config: raw,
      integrityVerified: manifest != null,
      schemaVersion: manifest == null ? null : backupSchemaVersion,
      createdAt: manifest == null
          ? null
          : DateTime.parse(manifest['createdAt'] as String),
      appVersion: manifest?['appVersion'] is String
          ? manifest!['appVersion'] as String
          : null,
      problems: List.unmodifiable(problems),
      preflights: Map.unmodifiable(preflights),
      manualSources: Map.unmodifiable(manual),
    );
  } on BackupValidationException {
    rethrow;
  } on Object {
    throw const BackupValidationException(
      'Backup is damaged or has invalid structure.',
    );
  } finally {
    yamlWarningCallback = warnings;
  }
}

/// Ignores creation time; detects edits while a restore preview was open.
String backupPayloadFingerprint(Archive archive) {
  final files =
      archive.files
          .where(
            (file) =>
                file.isFile &&
                file.name != backupManifestName &&
                file.name != '.fluxora_marker',
          )
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
  return sha256
      .convert(
        utf8.encode(
          jsonEncode([
            for (final file in files)
              [file.name, sha256.convert(file.content).toString()],
          ]),
        ),
      )
      .toString();
}
