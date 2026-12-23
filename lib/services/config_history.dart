import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/backup_secret_policy.dart';
import 'package:fluxora/common/common.dart' show appPath, utils;
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/models/models.dart';
import 'package:synchronized/synchronized.dart';

enum ConfigHistoryOperation { manual, beforeChange, restore }

T _strictSection<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) read,
) {
  try {
    final value = read(json);
    // The preference decoders accept missing fields for upgrades. A truncated
    // snapshot must never silently acquire those defaults during restoration.
    if (const DeepCollectionEquality().equals(
      json,
      jsonDecode(jsonEncode(value)),
    )) {
      return value;
    }
  } catch (_) {
    throw const FormatException('Invalid configuration history section.');
  }
  throw const FormatException('Incomplete configuration history section.');
}

class ConfigHistorySnapshot {
  const ConfigHistorySnapshot({
    required this.id,
    required this.scope,
    required this.createdAt,
    required this.operation,
    required this.source,
    this.overrideData,
    this.dns,
    this.overrideDns,
  });

  final String id;
  final String scope;
  final DateTime createdAt;
  final ConfigHistoryOperation operation;
  final String source;
  final OverrideData? overrideData;
  final Dns? dns;
  final bool? overrideDns;

  Set<String> get sections => {
    if (overrideData != null) 'rules',
    if (dns != null && overrideDns != null) 'dns',
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'scope': scope,
    'createdAt': createdAt.toUtc().millisecondsSinceEpoch,
    'operation': operation.name,
    'source': source,
    if (overrideData != null) 'overrideData': overrideData!.toJson(),
    if (dns != null) 'dns': dns!.toJson(),
    if (overrideDns != null) 'overrideDns': overrideDns,
  };

  factory ConfigHistorySnapshot.fromJson(Map<String, dynamic> json) {
    final operationName = json['operation'];
    final operation = ConfigHistoryOperation.values
        .where((item) => item.name == operationName)
        .firstOrNull;
    final override = json['overrideData'];
    final dns = json['dns'];
    if (json['id'] is! String ||
        json['scope'] is! String ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(json['scope'] as String) ||
        json['createdAt'] is! int ||
        operation == null ||
        json['source'] is! String ||
        !const {
          'manual-checkpoint',
          'automatic-config-save',
          'restore',
        }.contains(json['source']) ||
        (override != null && override is! Map) ||
        (dns != null && dns is! Map) ||
        (json['overrideDns'] != null && json['overrideDns'] is! bool)) {
      throw const FormatException('Invalid configuration history entry.');
    }
    final entry = ConfigHistorySnapshot(
      id: json['id'] as String,
      scope: json['scope'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAt'] as int,
        isUtc: true,
      ),
      operation: operation,
      source: json['source'] as String,
      overrideData: override == null
          ? null
          : _strictSection(
              Map<String, dynamic>.from(override as Map),
              OverrideData.fromJson,
            ),
      dns: dns == null
          ? null
          : _strictSection(Map<String, dynamic>.from(dns as Map), Dns.fromJson),
      overrideDns: json['overrideDns'] as bool?,
    );
    if (entry.id.isEmpty ||
        (entry.dns == null) != (entry.overrideDns == null) ||
        entry.sections.isEmpty) {
      throw const FormatException('Invalid configuration history sections.');
    }
    return entry;
  }
}

class ConfigHistoryRestorePlan {
  const ConfigHistoryRestorePlan({
    required this.profile,
    required this.snapshotScope,
    required this.restoreRules,
    required this.nextOverrideData,
    required this.restoreDns,
    required this.expectedDns,
    required this.nextDns,
    required this.expectedOverrideDns,
    required this.nextOverrideDns,
  });

  final Profile profile;
  final String snapshotScope;
  final bool restoreRules;
  final OverrideData? nextOverrideData;
  final bool restoreDns;
  final Dns expectedDns;
  final Dns nextDns;
  final bool expectedOverrideDns;
  final bool nextOverrideDns;
}

/// Bounded snapshots of only user-managed overrides. Raw subscriptions,
/// providers, scripts, and applied Core YAML are deliberately never copied.
class ConfigHistoryStore {
  ConfigHistoryStore({Future<String> Function()? pathProvider})
    : _pathProvider = pathProvider ?? (() async => appPath.homeDirPath);

  static final instance = ConfigHistoryStore();
  static const maxEntriesPerProfile = 32;
  static const maxEntries = 128;
  static const maxFileBytes = 2 * 1024 * 1024;
  static const maxSnapshotBytes = 256 * 1024;
  static const _formatVersion = 1;

  final Future<String> Function() _pathProvider;
  final _lock = Lock();

  Future<String> get _path async =>
      '${await _pathProvider()}${Platform.pathSeparator}config_history.json';

  String scopeFor(Profile profile) => sha256
      .convert(utf8.encode('${profile.id}\u001f${profile.url}'))
      .toString();

  Future<List<ConfigHistorySnapshot>> list(Profile profile) =>
      _lock.synchronized(() async {
        final entries = await _read();
        final scope = scopeFor(profile);
        return entries.where((entry) => entry.scope == scope).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });

  Future<ConfigHistorySnapshot> createCheckpoint(
    Config config,
    String profileId, {
    ConfigHistoryOperation operation = ConfigHistoryOperation.manual,
    bool includeRules = true,
    bool includeDns = true,
  }) => _lock.synchronized(() async {
    final profile = config.profiles.getProfile(profileId);
    if (profile == null) {
      throw const FormatException('Configuration source is unavailable.');
    }
    final next = _snapshot(
      config,
      profile,
      operation: operation,
      source: switch (operation) {
        ConfigHistoryOperation.manual => 'manual-checkpoint',
        ConfigHistoryOperation.beforeChange => 'automatic-config-save',
        ConfigHistoryOperation.restore => 'restore',
      },
      includeRules: includeRules,
      includeDns: includeDns,
    );
    if (next.sections.isEmpty) {
      throw const FormatException(
        'No safe user-managed configuration is available to save.',
      );
    }
    final entries = await _read();
    entries.add(next);
    await _write(_bound(entries));
    return next;
  });

  /// Creates an automatic point only when versioned local values change.
  /// Each snapshot is scoped by stable profile ID plus subscription URL hash.
  Future<void> recordBeforeChange(Config before, Config after) =>
      _lock.synchronized(() async {
        final nextById = {for (final p in after.profiles) p.id: p};
        final changedRules = <String, Profile>{};
        for (final oldProfile in before.profiles) {
          final nextProfile = nextById[oldProfile.id];
          if (nextProfile == null ||
              nextProfile.url != oldProfile.url ||
              nextProfile.overrideData != oldProfile.overrideData) {
            changedRules[oldProfile.id] = oldProfile;
          }
        }
        final oldProfile = before.profiles.getProfile(before.currentProfileId);
        final nextProfile = after.profiles.getProfile(after.currentProfileId);
        final dnsChanged =
            before.overrideDns != after.overrideDns ||
            before.patchClashConfig.dns != after.patchClashConfig.dns;
        final dnsProfileId =
            dnsChanged &&
                oldProfile != null &&
                nextProfile?.id == oldProfile.id &&
                nextProfile?.url == oldProfile.url
            ? oldProfile.id
            : null;
        final affected = {...changedRules, ?dnsProfileId: oldProfile!};
        final changes = <ConfigHistorySnapshot>[];
        for (final profile in affected.values) {
          final current = _snapshot(
            before,
            profile,
            operation: ConfigHistoryOperation.beforeChange,
            source: 'automatic-config-save',
            includeRules: changedRules.containsKey(profile.id),
            includeDns: profile.id == dnsProfileId,
          );
          if (current.sections.isNotEmpty) changes.add(current);
        }
        if (changes.isEmpty) return;
        final entries = await _read();
        entries.addAll(changes);
        await _write(_bound(entries));
      });

  Future<void> delete(Profile profile, String id) =>
      _lock.synchronized(() async {
        final scope = scopeFor(profile);
        final entries = await _read();
        entries.removeWhere((entry) => entry.scope == scope && entry.id == id);
        await _write(entries);
      });

  Future<void> clear(Profile profile) => _lock.synchronized(() async {
    final scope = scopeFor(profile);
    final entries = await _read();
    entries.removeWhere((entry) => entry.scope == scope);
    await _write(entries);
  });

  ConfigHistorySnapshot _snapshot(
    Config config,
    Profile profile, {
    required ConfigHistoryOperation operation,
    required String source,
    bool includeRules = true,
    bool includeDns = true,
  }) {
    final overrideData = includeRules ? profile.overrideData : null;
    final dns = includeDns ? config.patchClashConfig.dns : null;
    final overrideDns = includeDns ? config.overrideDns : null;
    final safeOverride =
        overrideData != null &&
            safeSection({'overrideData': overrideData.toJson()})
        ? overrideData
        : null;
    final safeDns =
        dns != null &&
            safeSection({'dns': dns.toJson(), 'overrideDns': overrideDns})
        ? dns
        : null;
    return ConfigHistorySnapshot(
      id: utils.uuidV4,
      scope: scopeFor(profile),
      createdAt: DateTime.now().toUtc(),
      operation: operation,
      source: source,
      overrideData: safeOverride,
      dns: safeDns,
      overrideDns: safeDns == null ? null : overrideDns,
    );
  }

  // Only public DNS endpoint forms are suitable for plaintext history. A
  // custom DoH path or query can itself be a device credential.
  static final _publicDns = RegExp(
    r'"(?:https?|tls|tcp|udp|quic|h3)://[a-z0-9.\[\]:-]+(?:/dns-query|/)?(?:#[a-z0-9_.-]+)?"',
    caseSensitive: false,
  );

  static bool safeSection(Map<String, Object?> data) {
    final encoded = jsonEncode(data);
    if (backupRequiresEncryption('config.json', utf8.encode(encoded))) {
      return false;
    }
    final plain = data.containsKey('dns')
        ? encoded.replaceAll(_publicDns, '""')
        : encoded;
    return !plain.contains('://') && redactLogText(plain) == plain;
  }

  List<ConfigHistorySnapshot> _bound(List<ConfigHistorySnapshot> entries) {
    final perScope = <String, int>{};
    final retained = <ConfigHistorySnapshot>[];
    var bytes = utf8.encode(_encode(const [])).length;
    for (final entry in entries.reversed) {
      final count = perScope[entry.scope] ?? 0;
      if (count >= maxEntriesPerProfile || retained.length >= maxEntries) {
        continue;
      }
      final size = utf8.encode(jsonEncode(entry.toJson())).length;
      if (size > maxSnapshotBytes) {
        throw const FileSystemException('Configuration snapshot is too large.');
      }
      bytes += size + (retained.isEmpty ? 0 : 1);
      if (bytes > maxFileBytes) break;
      perScope[entry.scope] = count + 1;
      retained.add(entry);
    }
    return retained.reversed.toList();
  }

  Future<List<ConfigHistorySnapshot>> _read() async {
    final file = File(await _path);
    if (!await file.exists()) return [];
    final size = await file.length();
    if (size > maxFileBytes) {
      throw const FormatException('Configuration history exceeds its limit.');
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map ||
        decoded['version'] != _formatVersion ||
        decoded['entries'] is! List) {
      throw const FormatException('Configuration history is damaged.');
    }
    final entries = <ConfigHistorySnapshot>[];
    final ids = <String>{};
    for (final item in decoded['entries'] as List) {
      if (item is! Map ||
          entries.length >= maxEntries ||
          utf8.encode(jsonEncode(item)).length > maxSnapshotBytes) {
        throw const FormatException('Configuration history is damaged.');
      }
      final entry = ConfigHistorySnapshot.fromJson(
        Map<String, dynamic>.from(item),
      );
      if (!ids.add(entry.id) ||
          (entry.overrideData != null &&
              !safeSection({'overrideData': entry.overrideData})) ||
          (entry.dns != null && !safeSection({'dns': entry.dns}))) {
        throw const FormatException(
          'Sensitive configuration is not allowed in history.',
        );
      }
      entries.add(entry);
    }
    return entries;
  }

  String _encode(List<ConfigHistorySnapshot> entries) => jsonEncode({
    'version': _formatVersion,
    'entries': entries.map((entry) => entry.toJson()).toList(),
  });

  Future<void> _write(List<ConfigHistorySnapshot> entries) async {
    if (entries.isEmpty) {
      final file = File(await _path);
      if (await file.exists()) await file.delete();
      return;
    }
    final encoded = _encode(entries);
    final bytes = utf8.encode(encoded);
    if (bytes.length > maxFileBytes) {
      throw const FileSystemException(
        'Configuration history reached its storage limit.',
      );
    }
    await writeTextAtomically(File(await _path), encoded, ownerOnly: true);
  }
}
