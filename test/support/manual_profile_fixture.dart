import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/profile.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Real files in AppPath's test sandbox; only core validation is substituted.
class ManualProfileFixture {
  ManualProfileFixture(String id)
    : profile = Profile(id: id, autoUpdateDuration: Duration.zero);

  final Profile profile;
  final core = _ValidationCore();
  late ClashHandlerInterface _original;
  late PathProviderPlatform _originalPaths;
  late File configFile;
  late File storeFile;

  Future<void> init() async {
    if (Platform.environment['FLUTTER_TEST'] != 'true') {
      throw StateError('Manual profile fixture requires the test sandbox');
    }
    ClashService.skipTransportForTest = true;
    _originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths();
    _original = clashCore.clashInterface;
    clashCore.clashInterface = core;
    configFile = await profile.getFile();
    storeFile = File(
      '${await appPath.homeDirPath}/manual_proxies_${profile.id}.json',
    );
  }

  Future<void> seed(int count) async {
    final nodes = [
      for (var i = 0; i < count; i++)
        {
          'name': 'node-$i',
          'type': 'ss',
          'server': 'node-$i.example.invalid',
          'port': 443,
          'cipher': 'aes-128-gcm',
          'password': 'synthetic-$i',
        },
    ];
    await storeFile.writeAsString(jsonEncode(nodes));
    await configFile.writeAsString(
      jsonEncode({
        'proxies': nodes,
        'proxy-groups': [
          {
            'name': 'Select',
            'type': 'select',
            'proxies': ['DIRECT', ...nodes.map((node) => node['name'])],
          },
        ],
        'rules': ['MATCH,Select'],
      }),
    );
    core.validations = 0;
  }

  Future<void> dispose() async {
    clashCore.clashInterface = _original;
    PathProviderPlatform.instance = _originalPaths;
    for (final file in [configFile, storeFile]) {
      if (await file.exists()) await file.delete();
    }
  }

  Future<List<dynamic>> readStore() async =>
      jsonDecode(await storeFile.readAsString()) as List;
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _ValidationCore extends Fake implements ClashHandlerInterface {
  int validations = 0;
  bool rejectRemovedProxyTypes = false;

  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async {
    validations++;
    final raw = loadYaml(config) as Map;
    final names = {'DIRECT', 'REJECT'};
    for (final proxy in (raw['proxies'] as List?) ?? const []) {
      if (rejectRemovedProxyTypes &&
          const {
            'tor',
            'psiphon',
            'aether-wg',
          }.contains((proxy as Map)['type']?.toString().toLowerCase())) {
        return 'Unsupported removed proxy type';
      }
      if (!names.add((proxy as Map)['name'] as String)) {
        return 'Duplicate proxy';
      }
    }
    for (final group in (raw['proxy-groups'] as List?) ?? const []) {
      final members = (group as Map)['proxies'];
      // A wildcard-only group has no explicit members to resolve.
      if (members == null && group['include-all'] == true) continue;
      for (final member in members as List) {
        if (!names.contains(member)) return 'Dangling group reference';
      }
    }
    return '';
  }
}

/// Counts actual dart:io operations without replacing the target file's I/O.
class CountedStoreFile extends Fake implements File {
  CountedStoreFile(this.delegate);
  final File delegate;
  int reads = 0;
  int writes = 0;

  Future<T> track<T>(Future<T> Function() body) {
    final parent = Zone.current;
    return IOOverrides.runZoned(
      body,
      createFile: (path) {
        if (path == delegate.path) return this;
        final file = parent.run(() => File(path));
        // Atomic replacements write to the store's *own* sibling directory.
        // YAML staging lives under profiles/, not in this directory.
        if (p.basename(path) == 'data' &&
            p.basename(p.dirname(path)).startsWith('.fluxora-write-') &&
            p.equals(p.dirname(p.dirname(path)), delegate.parent.path)) {
          return _CountedStage(file, this);
        }
        return file;
      },
    );
  }

  @override
  Future<bool> exists() => delegate.exists();

  @override
  String get path => delegate.path;

  @override
  Directory get parent => delegate.parent;

  @override
  Future<String> readAsString({Encoding encoding = utf8}) {
    reads++;
    return delegate.readAsString(encoding: encoding);
  }

  @override
  Future<File> writeAsString(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) {
    writes++;
    return delegate.writeAsString(
      contents,
      mode: mode,
      encoding: encoding,
      flush: flush,
    );
  }
}

class _CountedStage extends Fake implements File {
  _CountedStage(this.file, this.counter);
  final File file;
  final CountedStoreFile counter;

  @override
  String get path => file.path;
  @override
  Future<bool> exists() => file.exists();
  @override
  Future<File> rename(String newPath) => file.rename(newPath);
  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      file.delete(recursive: recursive);
  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    await file.writeAsBytes(bytes, mode: mode, flush: flush);
    counter.writes++;
    return file;
  }
}
