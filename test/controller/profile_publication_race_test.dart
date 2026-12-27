import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/service.dart';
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

  Future<void> failed(Future<void> task) =>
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

  void raceTest(String name, Future<void> Function() action) {
    testWidgets(name, (tester) async {
      await mount(tester);
      await tester.runAsync(
        () => HttpOverrides.runWithHttpOverrides(action, _LoopbackHttp()),
      );
    });
  }

  Future<void> noStagingFiles() async => expect(
    await root
        .list(recursive: true)
        .where((entry) => p.basename(entry.path).startsWith('.fluxora-write-'))
        .toList(),
    isEmpty,
  );

  for (final recreation in ['none', 'different URL', 'same URL']) {
    raceTest(
      'HTTP response cannot revive source after $recreation deletion',
      () async {
        final request = incoming.stream.first;
        final task = controller.updateProfile(profile, validate: false);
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
        final task = controller.updateProfile(profile, validate: false);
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
          () => controller.updateProfile(profile, validate: false),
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
          () => controller.updateProfile(profile, validate: false),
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
        final newTask = controller.updateProfile(replacement, validate: false);
        await respond(await newRequest, newer);
        gate.release.complete();
        await Future.wait([deletion, failure, newTask]);
        final latest = container.read(profilesProvider).single;
        expect(latest.url, replacement.url);
        expect(latest.label, replacement.label);
        expect(latest.lastUpdateDate, isNot(replacement.lastUpdateDate));
        expect(latest.subscriptionInfo?.upload, 7);
        expect(latest.isUpdating, isFalse);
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
        () => controller.updateProfile(profile, validate: false),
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
        () => controller.updateProfile(profile, validate: false),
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
      final request = incoming.stream.first;
      final oldTask = controller.updateProfile(profile, validate: false);
      final oldFailure = failed(oldTask);
      final oldRequest = await request;
      await controller.deleteProfile(profile.id);
      final replacement = profile.copyWith(
        url: 'http://127.0.0.1:${server.port}/new',
        label: 'New entity',
        isUpdating: true,
      );
      container.read(profilesProvider.notifier).setProfile(replacement);
      final newRequest = incoming.stream.first;
      final newTask = controller.updateProfile(replacement, validate: false);
      final response = await newRequest;
      await respond(oldRequest);
      await oldFailure;
      expect(container.read(profilesProvider).single.isUpdating, isTrue);
      extraResponse = (request) => respond(request, newer);
      final shared = controller.updateProfile(replacement, validate: false);
      await respond(response, newer);
      await Future.wait([newTask, shared]);
      expect(requestCount, 2);
      expect(container.read(profilesProvider).single.url, replacement.url);
      expect(container.read(profilesProvider).single.isUpdating, isFalse);
      expect(await file.readAsString(), contains('MATCH,REJECT'));
      expect(controller.applies, 0);
      await noStagingFiles();
    },
  );
}
