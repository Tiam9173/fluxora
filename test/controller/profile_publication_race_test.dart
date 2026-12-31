import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/subscription_changes.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/profile_sync.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _LoopbackHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    // Keep synthetic loopback requests independent of any host HTTP proxy.
    client.findProxy = (_) => 'DIRECT';
    return client;
  }
}

class _Controller extends AppController {
  _Controller(super.context, super.ref);
  int applies = 0;
  @override
  void applyProfileDebounce({bool silence = false}) => applies++;
}

class _Core extends Fake implements ClashHandlerInterface {
  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async =>
      '';
}

// The real staging write is retained. Pausing its return reaches the same
// pre-replacement point on Windows MoveFileExW and POSIX rename.
class _StageGate {
  _StageGate(
    this.directory, {
    this.stage = 1,
    this.before = false,
    this.afterReplace = false,
  });
  final String directory;
  final int stage;
  final bool before;
  final bool afterReplace;
  final entered = Completer<void>();
  final release = Completer<void>();
  int writes = 0;
  String? stagedPath;
  Future<T> run<T>(Future<T> Function() action) {
    final parent = Zone.current;
    return IOOverrides.runZoned(
      action,
      createFile: (path) {
        final file = parent.run(() => File(path));
        if (p.basename(path) == 'data' &&
            p.basename(p.dirname(path)).startsWith('.fluxora-write-') &&
            p.equals(p.dirname(p.dirname(path)), directory)) {
          return _StageFile(file, this);
        }
        return file;
      },
    );
  }
}

class _StageFile extends Fake implements File {
  _StageFile(this.file, this.gate);
  final File file;
  final _StageGate gate;
  @override
  String get path => file.path;
  @override
  Future<bool> exists() async {
    if (gate.afterReplace &&
        gate.stagedPath == file.path &&
        !gate.entered.isCompleted) {
      // atomic_file's cleanup runs only after the native replacement.
      expect(await file.exists(), isFalse);
      gate.entered.complete();
      await gate.release.future;
    }
    return file.exists();
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      file.delete(recursive: recursive);
  @override
  Future<File> rename(String newPath) => file.rename(newPath);
  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    final pause = ++gate.writes == gate.stage;
    if (pause) gate.stagedPath = file.path;
    if (pause && gate.before) {
      gate.entered.complete();
      await gate.release.future;
    }
    await file.writeAsBytes(bytes, mode: mode, flush: flush);
    if (pause && !gate.before && !gate.afterReplace) {
      gate.entered.complete();
      await gate.release.future;
    }
    return file;
  }
}

class _ManualReadGate {
  _ManualReadGate(this.path);
  final String path;
  final entered = Completer<void>();
  final release = Completer<void>();
  int reads = 0;

  Future<T> run<T>(Future<T> Function() action) {
    final parent = Zone.current;
    return IOOverrides.runZoned(
      action,
      createFile: (path) {
        final file = parent.run(() => File(path));
        return p.equals(path, this.path) ? _ManualReadFile(file, this) : file;
      },
    );
  }
}

class _ManualReadFile extends Fake implements File {
  _ManualReadFile(this.file, this.gate);
  final File file;
  final _ManualReadGate gate;
  @override
  String get path => file.path;
  @override
  Future<bool> exists() => file.exists();
  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      file.readAsString(encoding: encoding);
  @override
  Stream<List<int>> openRead([int? start, int? end]) async* {
    if (++gate.reads == 3) {
      // Capture, pre-comparison check, then post-isolate consistency check.
      gate.entered.complete();
      await gate.release.future;
    }
    final bytes = await file.readAsBytes();
    final from = start ?? 0;
    final to = (end ?? bytes.length).clamp(from, bytes.length);
    yield bytes.sublist(from, to);
  }
}

class _ProfileReadGate {
  _ProfileReadGate(this.path);
  final String path;
  final entered = Completer<void>();
  final release = Completer<void>();
  final ends = <int?>[];

  Future<T> run<T>(Future<T> Function() action) {
    final parent = Zone.current;
    return IOOverrides.runZoned(
      action,
      createFile: (path) {
        final file = parent.run(() => File(path));
        return p.equals(path, this.path) ? _ProfileReadFile(file, this) : file;
      },
    );
  }
}

class _ProfileReadFile extends Fake implements File {
  _ProfileReadFile(this.file, this.gate);
  final File file;
  final _ProfileReadGate gate;
  @override
  String get path => file.path;
  @override
  Future<bool> exists() => file.exists();
  @override
  Future<FileStat> stat() => file.stat();
  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) =>
      file.open(mode: mode);
  @override
  Stream<List<int>> openRead([int? start, int? end]) async* {
    gate.ends.add(end);
    gate.entered.complete();
    await gate.release.future;
    yield* file.openRead(start, end);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HttpServer server;
  late StreamSubscription<HttpRequest> listener;
  late StreamController<HttpRequest> incoming;
  late ProviderContainer container;
  late ProviderSubscription<List<Profile>> keepAlive;
  late _Controller controller;
  late Profile profile;
  late File file;
  late ClashHandlerInterface oldCore;
  late Completer<Directory> oldDataDir;
  late Directory root;
  late int requestCount;
  Future<void> Function(HttpRequest request)? extraResponse;
  const body = 'proxies: []\nrules: ["MATCH,DIRECT"]\n';
  const newer = 'proxies: []\nrules: ["MATCH,REJECT"]\n';

  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    globalState.packageInfo = PackageInfo(
      appName: 'Fluxora',
      packageName: 'test.fluxora',
      version: 'test',
      buildNumber: '0',
    );
    SharedPreferences.setMockInitialValues({});
    await preferences.sharedPreferencesCompleter.future;
    await AppLocalizations.load(const Locale('en'));
    ClashService.skipTransportForTest = true;
  });

  setUp(() async {
    oldCore = clashCore.clashInterface;
    clashCore.clashInterface = _Core();
    root = await Directory.systemTemp.createTemp('publication-race-');
    oldDataDir = appPath.dataDir;
    appPath.dataDir = Completer<Directory>()..complete(root);
    requestCount = 0;
    extraResponse = null;
    incoming = StreamController<HttpRequest>.broadcast();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    listener = server.listen((request) {
      requestCount++;
      incoming.add(request);
      final response = extraResponse;
      if (response != null) unawaited(response(request));
    });
    profile = Profile(
      id: 'race-source',
      label: 'Synthetic source',
      url: 'http://127.0.0.1:${server.port}/old',
      autoUpdateDuration: Duration.zero,
    );
    globalState.config = Config(
      themeProps: const ThemeProps(),
      profiles: [profile],
    );
    container = ProviderContainer();
    keepAlive = container.listen(profilesProvider, (_, _) {});
    file = await profile.getFile();
    await file.writeAsString(body);
  });

  tearDown(() async {
    controller.dispose();
    keepAlive.close();
    container.dispose();
    await listener.cancel();
    await server.close(force: true);
    await incoming.close();
    appPath.dataDir = oldDataDir;
    clashCore.clashInterface = oldCore;
    await root.delete(recursive: true);
  });

  Future<void> respond(HttpRequest request, [String content = body]) async {
    request.response.headers.set('subscription-userinfo', 'upload=7; total=99');
    request.response.write(content);
    await request.response.close();
  }

  Future<void> failed(Future<Object?> task) =>
      expectLater(task, throwsA(isA<ProfileSyncSourceException>()));

  Future<void> mount(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) {
            controller = _Controller(context, ref);
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  void raceTest(String name, Future<void> Function() action, {bool? skip}) {
    testWidgets(name, (tester) async {
      await mount(tester);
      await tester.runAsync(
        () => HttpOverrides.runWithHttpOverrides(action, _LoopbackHttp()),
      );
    }, skip: skip);
  }

  Future<void> noStagingFiles() async => expect(
    await root
        .list(recursive: true)
        .where((entry) => p.basename(entry.path).startsWith('.fluxora-write-'))
        .toList(),
    isEmpty,
  );

  raceTest(
    'insight baseline read is bounded and serializes deletion',
    () async {
      final gate = _ProfileReadGate(file.path);
      final request = incoming.stream.first;
      final update = gate.run(
        () => controller.updateProfileWithInsights(profile, validate: false),
      );
      final failure = failed(update);
      await respond(await request, newer);
      await gate.entered.future;

      var deletionFinished = false;
      final deletion = controller.deleteProfile(profile.id).whenComplete(() {
        deletionFinished = true;
      });
      expect(container.read(profilesProvider), isEmpty);
      expect(deletionFinished, isFalse);

      gate.release.complete();
      await Future.wait([deletion, failure]);
      expect(gate.ends, [8 * 1024 * 1024 + 1]);
      expect(await file.exists(), isFalse);
      expect(container.read(profilesProvider), isEmpty);
      await noStagingFiles();
    },
  );

  raceTest(
    'successful publication returns a safe node change summary',
    () async {
      const changedContent = '''
proxies:
  - name: Synthetic node
    type: ss
    server: 192.0.2.25
    port: 443
    cipher: aes-128-gcm
    password: synthetic-secret
rules: ["MATCH,DIRECT"]
''';
      final request = incoming.stream.first;
      final task = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      final response = await request;
      await respond(response, changedContent);
      final summary = await task;
      expect(summary?.status, SubscriptionChangeStatus.compared);
      expect(summary?.added, 1);
      expect(summary?.beforeCount, 0);
      expect(summary?.afterCount, 1);
      expect(summary?.changes.single.label, 'Synthetic node');
      expect(summary.toString(), isNot(contains('192.0.2.25')));
      expect(summary.toString(), isNot(contains('synthetic-secret')));
      expect(await file.readAsString(), contains('Synthetic node'));
      expect(
        container.read(profilesProvider).single.lastUpdateDate,
        summary?.updatedAt,
      );
      expect(controller.applies, 0);
      await noStagingFiles();
    },
  );

  raceTest('R44 synthetic full subscription update benchmark', () async {
    const nodeCount = 5000;
    final content = StringBuffer('proxies:\n');
    for (var index = 0; index < nodeCount; index++) {
      content.writeln(
        '  - {name: Node-$index, type: ss, server: '
        'node-$index.example.invalid, port: 443, cipher: aes-128-gcm, '
        'password: synthetic-$index}',
      );
    }
    content.write('rules: ["MATCH,DIRECT"]\n');
    final yaml = content.toString();
    final rows = <Map<String, Object?>>[];

    for (var sample = 1; sample <= 3; sample++) {
      final ordinaryRequest = incoming.stream.first;
      final ordinaryWatch = Stopwatch()..start();
      final ordinary = controller.updateProfile(profile, validate: false);
      await respond(await ordinaryRequest, yaml);
      await ordinary;
      ordinaryWatch.stop();

      final insightRequest = incoming.stream.first;
      final insightWatch = Stopwatch()..start();
      final insights = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      await respond(await insightRequest, yaml);
      final summary = await insights;
      insightWatch.stop();

      expect(summary?.status, SubscriptionChangeStatus.compared);
      expect(summary?.beforeCount, nodeCount);
      expect(summary?.afterCount, nodeCount);
      rows.add({
        'sample': sample,
        'nodes': nodeCount,
        'bytes': utf8.encode(yaml).length,
        'ordinaryFullUpdateUs': ordinaryWatch.elapsedMicroseconds,
        'withInsightsFullUpdateUs': insightWatch.elapsedMicroseconds,
        'insightsExtraUs':
            insightWatch.elapsedMicroseconds -
            ordinaryWatch.elapsedMicroseconds,
        'requests': requestCount,
      });
    }

    expect(requestCount, 6);
    final outputPath = Platform.environment['R44_SUBSCRIPTION_FLOW_OUTPUT'];
    if (outputPath != null && outputPath.isNotEmpty) {
      await File(
        outputPath,
      ).writeAsString(const JsonEncoder.withIndent('  ').convert(rows));
    }
    // ignore: avoid_print
    print(jsonEncode(rows));
  }, skip: Platform.environment['R44_SUBSCRIPTION_FLOW_BENCH'] != '1');

  raceTest(
    'insights caller shares an ordinary pending download and its comparison',
    () async {
      final request = incoming.stream.first;
      final ordinary = controller.updateProfile(profile, validate: false);
      final response = await request;
      final first = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      final second = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      await respond(response, newer);
      await ordinary;
      final summary = await first;
      expect(summary?.status, SubscriptionChangeStatus.compared);
      expect(summary?.added, 0);
      expect(summary?.removed, 0);
      expect(await second, same(summary));
      expect(requestCount, 1);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      expect(
        container.read(profilesProvider).single.lastUpdateDate,
        summary?.updatedAt,
      );
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      await noStagingFiles();
    },
  );

  raceTest(
    'insights requested after capture stays unavailable without a second download',
    () async {
      final gate = _StageGate(file.parent.path);
      final request = incoming.stream.first;
      final ordinary = gate.run(
        () => controller.updateProfile(profile, validate: false),
      );
      await respond(await request, newer);
      await gate.entered.future;
      final insights = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      gate.release.complete();
      await ordinary;
      final summary = await insights;
      expect(summary?.status, SubscriptionChangeStatus.unavailable);
      expect(summary?.beforeCount, isNull);
      expect(summary?.added, isNull);
      expect(summary?.changes, isEmpty);
      expect(requestCount, 1);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      expect(
        container.read(profilesProvider).single.lastUpdateDate,
        summary?.updatedAt,
      );
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      await noStagingFiles();
    },
  );

  raceTest(
    'oversized insight baseline skips comparison without blocking publication',
    () async {
      await file.writeAsBytes(List<int>.filled(8 * 1024 * 1024 + 1, 0x20));
      final request = incoming.stream.first;
      final task = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      await respond(await request, newer);
      final summary = await task;
      expect(summary?.status, SubscriptionChangeStatus.resourceLimit);
      expect(summary?.beforeCount, isNull);
      expect(summary?.added, isNull);
      expect(requestCount, 1);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      await noStagingFiles();
    },
  );

  raceTest(
    'damaged comparison baseline does not fail a valid publication',
    () async {
      await file.writeAsString('proxies: [invalid yaml');
      final request = incoming.stream.first;
      final task = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      await respond(await request, newer);
      final summary = await task;
      expect(summary?.status, SubscriptionChangeStatus.invalidBaseline);
      expect(summary?.beforeCount, isNull);
      expect(summary?.added, isNull);
      expect(requestCount, 1);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      expect(
        container.read(profilesProvider).single.lastUpdateDate,
        summary?.updatedAt,
      );
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      await noStagingFiles();
    },
  );

  raceTest(
    'manual store edited after comparison invalidates only its insights',
    () async {
      final store = File(
        p.join(root.path, 'manual_proxies_${profile.id}.json'),
      );
      await store.writeAsString('[]');
      final gate = _ManualReadGate(store.path);
      final request = incoming.stream.first;
      final task = gate.run(
        () => controller.updateProfileWithInsights(profile, validate: false),
      );
      await respond(await request, newer);
      await gate.entered.future;
      const manual = '''
[{"name":"Synthetic late manual node","type":"ss","server":"192.0.2.38","port":443,"password":"synthetic"}]
''';
      await store.writeAsString(manual);
      gate.release.complete();
      final summary = await task;
      expect(summary?.status, SubscriptionChangeStatus.unavailable);
      expect(summary?.added, isNull);
      expect(summary?.manualPreserved, 0);
      expect(await store.readAsString(), manual);
      expect(requestCount, 1);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      expect(
        container.read(profilesProvider).single.lastUpdateDate,
        summary?.updatedAt,
      );
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      await noStagingFiles();
    },
  );

  raceTest(
    'selection changes before insight completion clear selection impact counts',
    () async {
      const before = '''
proxies:
  - name: Removed
    type: ss
    server: host-a
    port: 443
rules: ["MATCH,DIRECT"]
''';
      const after = 'proxies: []\nrules: ["MATCH,DIRECT"]\n';
      profile = profile.copyWith(selectedMap: const {'Main': 'Removed'});
      container.read(profilesProvider.notifier).setProfile(profile);
      await file.writeAsString(before);
      final store = File(
        p.join(root.path, 'manual_proxies_${profile.id}.json'),
      );
      await store.writeAsString('[]');
      final gate = _ManualReadGate(store.path);
      final request = incoming.stream.first;
      final task = gate.run(
        () => controller.updateProfileWithInsights(profile, validate: false),
      );
      await respond(await request, after);
      await gate.entered.future;
      container
          .read(profilesProvider.notifier)
          .updateProfile(
            profile.id,
            (current) => current.copyWith(selectedMap: const {'Main': 'Other'}),
          );
      gate.release.complete();
      final summary = await task;
      expect(summary?.status, SubscriptionChangeStatus.compared);
      expect(summary?.removed, 1);
      expect(summary?.selectedRemoved, isNull);
      expect(summary?.selectedChanged, isNull);
      expect(requestCount, 1);
      expect(await file.readAsString(), after);
      expect(container.read(profilesProvider).single.selectedMap, {
        'Main': 'Other',
      });
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      await noStagingFiles();
    },
  );

  for (final recreation in ['none', 'different URL', 'same URL']) {
    raceTest(
      'HTTP response cannot revive source after $recreation deletion',
      () async {
        final request = incoming.stream.first;
        final task = controller.updateProfileWithInsights(
          profile,
          validate: false,
        );
        final failure = failed(task);
        final oldRequest = await request;
        await controller.deleteProfile(profile.id);
        Profile? replacement;
        if (recreation != 'none') {
          replacement = profile.copyWith(
            label: 'Replacement entity',
            url: recreation == 'same URL'
                ? profile.url
                : 'http://127.0.0.1:${server.port}/replacement',
            lastUpdateDate: DateTime.utc(2020),
          );
          container.read(profilesProvider.notifier).setProfile(replacement);
          await replacement.saveFileWithString(newer, validate: false);
        }
        await respond(oldRequest);
        await failure;
        expect(requestCount, 1);
        expect(controller.applies, 0);
        if (replacement == null) {
          expect(container.read(profilesProvider), isEmpty);
          expect(await file.exists(), isFalse);
        } else {
          expect(container.read(profilesProvider).single, replacement);
          expect(await file.readAsString(), contains('MATCH,REJECT'));
        }
        await noStagingFiles();
      },
    );
  }

  for (final setting in [
    'URL',
    'authentication',
    'UA',
    'certificate',
    'age key',
  ]) {
    raceTest(
      'late HTTP completion preserves newer $setting settings',
      () async {
        final request = incoming.stream.first;
        final task = controller.updateProfileWithInsights(
          profile,
          validate: false,
        );
        final failure = failed(task);
        final oldRequest = await request;
        final replacement = switch (setting) {
          'URL' => profile.copyWith(url: '${profile.url}-edited'),
          'authentication' => profile.copyWith(
            url: profile.url.replaceFirst(
              '://',
              '://synthetic:synthetic-token@',
            ),
          ),
          'UA' => profile.copyWith(userAgent: 'Synthetic-UA/2'),
          'certificate' => profile.copyWith(skipCertVerify: true),
          _ => profile.copyWith(ageSecretKey: 'synthetic-age-key'),
        };
        container.read(profilesProvider.notifier).setProfile(replacement);
        await respond(oldRequest, newer);
        await failure;
        expect(container.read(profilesProvider).single, replacement);
        expect(await file.readAsString(), body);
        expect(controller.applies, 0);
        await noStagingFiles();
      },
    );
  }

  for (final before in [true, false]) {
    raceTest(
      'deleting ${before ? 'during staging' : 'after staging before native replace'} leaves no republished file',
      () async {
        final gate = _StageGate(file.parent.path, before: before);
        final request = incoming.stream.first;
        final task = gate.run(
          () => controller.updateProfileWithInsights(profile, validate: false),
        );
        final failure = failed(task);
        await respond(await request);
        await gate.entered.future;
        final deletion = controller.deleteProfile(profile.id);
        expect(container.read(profilesProvider), isEmpty);
        gate.release.complete();
        await Future.wait([deletion, failure]);
        expect(await file.exists(), isFalse);
        expect(container.read(profilesProvider), isEmpty);
        expect(controller.applies, 0);
        await noStagingFiles();
      },
    );
  }

  for (final sameUrl in [false, true]) {
    raceTest(
      'delete and recreate ${sameUrl ? 'same' : 'different'} source before native replace preserves new publication',
      () async {
        final gate = _StageGate(file.parent.path);
        final request = incoming.stream.first;
        final task = gate.run(
          () => controller.updateProfileWithInsights(profile, validate: false),
        );
        final failure = failed(task);
        await respond(await request);
        await gate.entered.future;
        final deletion = controller.deleteProfile(profile.id);
        final replacement = profile.copyWith(
          label: 'Replacement entity',
          url: sameUrl ? profile.url : 'http://127.0.0.1:${server.port}/new',
          isUpdating: true,
          lastUpdateDate: DateTime.utc(2020),
        );
        container.read(profilesProvider.notifier).setProfile(replacement);
        final newRequest = incoming.stream.first;
        final newTask = controller.updateProfileWithInsights(
          replacement,
          validate: false,
        );
        await respond(await newRequest, newer);
        gate.release.complete();
        await Future.wait([deletion, failure, newTask]);
        final summary = await newTask;
        final latest = container.read(profilesProvider).single;
        expect(latest.url, replacement.url);
        expect(latest.label, replacement.label);
        expect(latest.lastUpdateDate, isNot(replacement.lastUpdateDate));
        expect(latest.subscriptionInfo?.upload, 7);
        expect(latest.isUpdating, isFalse);
        expect(
          summary?.status,
          anyOf(
            SubscriptionChangeStatus.missingBaseline,
            SubscriptionChangeStatus.unavailable,
          ),
        );
        expect(summary?.beforeCount, isNull);
        expect(summary?.updatedAt, latest.lastUpdateDate);
        expect(await file.readAsString(), contains('MATCH,REJECT'));
        expect(requestCount, 2);
        expect(controller.applies, 0);
        await noStagingFiles();
      },
    );
  }

  raceTest(
    'deletion after native replacement cannot revive provider or retain a file',
    () async {
      final gate = _StageGate(file.parent.path, afterReplace: true);
      final request = incoming.stream.first;
      final task = gate.run(
        () => controller.updateProfileWithInsights(profile, validate: false),
      );
      final failure = failed(task);
      await respond(await request, newer);
      await gate.entered.future;
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      final deletion = controller.deleteProfile(profile.id);
      expect(container.read(profilesProvider), isEmpty);
      gate.release.complete();
      await Future.wait([deletion, failure]);
      expect(container.read(profilesProvider), isEmpty);
      expect(await file.exists(), isFalse);
      expect(controller.applies, 0);
      await noStagingFiles();
    },
  );

  raceTest(
    'manual node restoration refuses an invalidated source before its native commit',
    () async {
      final store = File(
        p.join(root.path, 'manual_proxies_${profile.id}.json'),
      );
      final manual = jsonEncode([
        {
          'name': 'Synthetic manual node',
          'type': 'ss',
          'server': 'synthetic.invalid',
          'port': 443,
          'cipher': 'aes-128-gcm',
          'password': 'synthetic',
        },
      ]);
      await store.writeAsString(manual);
      final gate = _StageGate(file.parent.path, stage: 2);
      final request = incoming.stream.first;
      final task = gate.run(
        () => controller.updateProfileWithInsights(profile, validate: false),
      );
      final failure = failed(task);
      await respond(await request);
      await gate.entered.future;
      final deletion = controller.deleteProfile(profile.id);
      gate.release.complete();
      await Future.wait([deletion, failure]);
      expect(container.read(profilesProvider), isEmpty);
      expect(await file.exists(), isFalse);
      expect(await store.readAsString(), manual);
      expect(controller.applies, 0);
      await noStagingFiles();
    },
  );

  raceTest(
    'old completion cannot evict a new pending future or clear its busy flag',
    () async {
      const oldContent = '''
proxies:
  - name: Stale node
    type: ss
    server: stale.invalid
    port: 443
    cipher: aes-128-gcm
    password: synthetic
rules: ["MATCH,REJECT"]
''';
      const newContent = '''
proxies:
  - name: Replacement node
    type: ss
    server: replacement.invalid
    port: 443
    cipher: aes-128-gcm
    password: synthetic
rules: ["MATCH,DIRECT"]
''';
      final request = incoming.stream.first;
      final oldTask = controller.updateProfileWithInsights(
        profile,
        validate: false,
      );
      final oldFailure = failed(oldTask);
      final oldRequest = await request;
      await controller.deleteProfile(profile.id);
      final replacement = profile.copyWith(
        url: 'http://127.0.0.1:${server.port}/new',
        label: 'New entity',
        isUpdating: true,
      );
      container.read(profilesProvider.notifier).setProfile(replacement);
      await file.writeAsString(body);
      final newRequest = incoming.stream.first;
      final newTask = controller.updateProfileWithInsights(
        replacement,
        validate: false,
      );
      final response = await newRequest;
      await respond(oldRequest, oldContent);
      await oldFailure;
      expect(container.read(profilesProvider).single.isUpdating, isTrue);
      expect(await file.readAsString(), body);
      extraResponse = (request) => respond(request, newer);
      final shared = controller.updateProfileWithInsights(
        replacement,
        validate: false,
      );
      await respond(response, newContent);
      await Future.wait([newTask, shared]);
      final summary = await newTask;
      expect(summary?.status, SubscriptionChangeStatus.compared);
      expect(summary?.added, 1);
      expect(summary?.changes.single.label, 'Replacement node');
      expect(await shared, same(summary));
      expect(requestCount, 2);
      expect(container.read(profilesProvider).single.url, replacement.url);
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      expect(await file.readAsString(), contains('Replacement node'));
      expect(await file.readAsString(), isNot(contains('Stale node')));
      expect(controller.applies, 0);
      await noStagingFiles();
    },
  );
}
