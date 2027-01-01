import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import '../../setup.dart' as setup;

void main() {
  late Directory tempDir;
  late File podfileLock;
  late File manifestLock;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fluxora-pod-lock-test-');
    podfileLock = File('${tempDir.path}${Platform.pathSeparator}Podfile.lock');
    manifestLock = File(
      '${tempDir.path}${Platform.pathSeparator}Pods'
      '${Platform.pathSeparator}Manifest.lock',
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<void> installMatchingManifest() async {
    await manifestLock.parent.create(recursive: true);
    await manifestLock.writeAsBytes(await podfileLock.readAsBytes());
  }

  List<String> exitCommand(int code, {bool delayed = false}) {
    if (Platform.isWindows) {
      final command = delayed
          ? 'ping 127.0.0.1 -n 2 >NUL & exit /b $code'
          : 'exit /b $code';
      return ['cmd.exe', '/c', command];
    }
    final command = delayed ? 'sleep 0.05; exit $code' : 'exit $code';
    return ['/bin/sh', '-c', command];
  }

  test('missing or empty lock fails before preparation', () async {
    var prepareCalls = 0;

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {
          prepareCalls++;
        },
        installPods: () async {},
        package: () async {},
      ),
      throwsA(isA<StateError>()),
    );
    expect(prepareCalls, 0);

    await podfileLock.writeAsBytes(const []);
    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {
          prepareCalls++;
        },
        installPods: () async {},
        package: () async {},
      ),
      throwsA(isA<StateError>()),
    );
    expect(prepareCalls, 0);
  });

  test('preparation and failed pod install both stop packaging', () async {
    await podfileLock.writeAsString('lock');
    var installCalls = 0;
    var packageCalls = 0;

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async => throw StateError('pub get failed'),
        installPods: () async {
          installCalls++;
        },
        package: () async {
          packageCalls++;
        },
      ),
      throwsA(isA<StateError>()),
    );
    expect(installCalls, 0);
    expect(packageCalls, 0);

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: () => setup.Build.exec(
          exitCommand(7),
          name: 'test pod install',
          runInShell: false,
        ),
        package: () async {
          packageCalls++;
        },
      ),
      throwsA(equals('test pod install error')),
    );
    expect(packageCalls, 0);
  });

  test('missing or mismatched Manifest.lock blocks packaging', () async {
    await podfileLock.writeAsString('lock');
    var packageCalls = 0;

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: () async {},
        package: () async {
          packageCalls++;
        },
      ),
      throwsA(isA<StateError>()),
    );
    expect(packageCalls, 0);

    await manifestLock.parent.create(recursive: true);
    await manifestLock.writeAsString('different');
    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: () async {},
        package: () async => packageCalls++,
      ),
      throwsA(isA<StateError>()),
    );
    expect(packageCalls, 0);

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: () async {
          await podfileLock.writeAsString('resolved elsewhere');
          await installMatchingManifest();
        },
        package: () async {
          packageCalls++;
        },
      ),
      throwsA(isA<StateError>()),
    );
    expect(packageCalls, 0);

    await podfileLock.writeAsString('lock');
    await installMatchingManifest();
    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: installMatchingManifest,
        package: () async {
          await manifestLock.writeAsString('changed during package');
        },
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('package is awaited and validates lock state again afterward', () async {
    await podfileLock.writeAsString('lock');
    await installMatchingManifest();
    final packageStarted = Completer<void>();
    final packageGate = Completer<void>();
    var packageCalls = 0;

    final build = setup.runMacosBuildWithPodLockGuard(
      podfileLock: podfileLock,
      manifestLock: manifestLock,
      prepare: () async {},
      installPods: installMatchingManifest,
      package: () async {
        packageCalls++;
        packageStarted.complete();
        await packageGate.future;
      },
    );
    await packageStarted.future;
    expect(packageCalls, 1);
    packageGate.complete();
    await build;

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: installMatchingManifest,
        package: () async {
          await podfileLock.writeAsString('rewritten');
        },
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('delayed package process failure reaches the caller', () async {
    await podfileLock.writeAsString('lock');
    await installMatchingManifest();
    var packageCalls = 0;

    await expectLater(
      setup.runMacosBuildWithPodLockGuard(
        podfileLock: podfileLock,
        manifestLock: manifestLock,
        prepare: () async {},
        installPods: installMatchingManifest,
        package: () async {
          packageCalls++;
          await setup.Build.exec(
            exitCommand(9, delayed: true),
            name: 'test package',
            runInShell: false,
          );
        },
      ),
      throwsA(equals('test package error')),
    );
    expect(packageCalls, 1);
  });
}
