// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:crypto/crypto.dart';
import 'package:fluxora/common/protected_helper.dart';
import 'package:path/path.dart';

enum Target { windows, linux, android, macos }

extension TargetExt on Target {
  String get os {
    if (this == Target.macos) {
      return 'darwin';
    }
    return name;
  }

  bool get same {
    if (this == Target.android) {
      return true;
    }
    if (Platform.isWindows && this == Target.windows) {
      return true;
    }
    if (Platform.isLinux && this == Target.linux) {
      return true;
    }
    if (Platform.isMacOS && this == Target.macos) {
      return true;
    }
    return false;
  }

  String get dynamicLibExtensionName {
    final String extensionName;
    switch (this) {
      case Target.android || Target.linux:
        extensionName = '.so';
        break;
      case Target.windows:
        extensionName = '.dll';
        break;
      case Target.macos:
        extensionName = '.dylib';
        break;
    }
    return extensionName;
  }

  String get executableExtensionName {
    final String extensionName;
    switch (this) {
      case Target.windows:
        extensionName = '.exe';
        break;
      default:
        extensionName = '';
        break;
    }
    return extensionName;
  }
}

enum Mode { core, lib }

enum Arch { amd64, arm64, arm }

class BuildItem {
  Target target;
  Arch? arch;
  String? archName;

  BuildItem({required this.target, this.arch, this.archName});

  @override
  String toString() {
    return 'BuildLibItem{target: $target, arch: $arch, archName: $archName}';
  }
}

class Build {
  static bool isDev = false;

  static String get identityName => isDev ? '${appName}Dev' : appName;

  static List<BuildItem> get buildItems => [
    BuildItem(target: Target.macos, arch: Arch.arm64),
    BuildItem(target: Target.macos, arch: Arch.amd64),
    BuildItem(target: Target.linux, arch: Arch.arm64),
    BuildItem(target: Target.linux, arch: Arch.amd64),
    BuildItem(target: Target.windows, arch: Arch.amd64),
    BuildItem(target: Target.windows, arch: Arch.arm64),
    BuildItem(target: Target.android, arch: Arch.arm, archName: 'armeabi-v7a'),
    BuildItem(target: Target.android, arch: Arch.arm64, archName: 'arm64-v8a'),
    BuildItem(target: Target.android, arch: Arch.amd64, archName: 'x86_64'),
  ];

  static String get appName => 'Fluxora';

  static String get coreName => '${identityName}Core';

  static String get helperName => '${identityName}HelperService';

  static String get libName => 'libclash';

  static String get outDir => join(current, libName);

  static String get _coreDir => join(current, 'core');

  static String get _servicesDir => join(current, 'services', 'helper');

  static String get distPath => join(current, 'dist');

  static String _getCc(BuildItem buildItem) {
    final environment = Platform.environment;
    if (buildItem.target == Target.android) {
      final ndk = environment['ANDROID_NDK'];
      assert(ndk != null);
      final prebuiltDir = Directory(
        join(ndk!, 'toolchains', 'llvm', 'prebuilt'),
      );
      final prebuiltDirList = prebuiltDir.listSync();
      final map = {
        'armeabi-v7a': 'armv7a-linux-androideabi21-clang',
        'arm64-v8a': 'aarch64-linux-android21-clang',
        'x86': 'i686-linux-android21-clang',
        'x86_64': 'x86_64-linux-android21-clang',
      };
      return join(prebuiltDirList.first.path, 'bin', map[buildItem.archName]);
    }
    return 'gcc';
  }

  static String getTags(BuildItem buildItem) {
    final baseTags = 'with_gvisor,with_mesh_easytier';
    if (buildItem.target == Target.android &&
        buildItem.archName == 'armeabi-v7a') {
      return '$baseTags,with_low_memory';
    }
    return baseTags;
  }

  static Future<void> exec(
    List<String> executable, {
    String? name,
    Map<String, String>? environment,
    String? workingDirectory,
    bool runInShell = true,
  }) async {
    if (name != null) print('run $name');
    final process = await Process.start(
      executable[0],
      executable.sublist(1),
      environment: environment,
      workingDirectory: workingDirectory,
      runInShell: runInShell,
    );
    process.stdout.listen((data) {
      print(utf8.decode(data));
    });
    process.stderr.listen((data) {
      print(utf8.decode(data));
    });
    final exitCode = await process.exitCode;
    if (exitCode != 0 && name != null) throw '$name error';
  }

  static Future<String> calcSha256(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw 'File not exists';
    }
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static bool _withCarrier(BuildItem item) =>
      !(item.target == Target.windows && item.arch != Arch.amd64) &&
      Platform.environment['FLUXORA_SKIP_CARRIERS'] != '1';

  static Future<String> _stageCarrier(BuildItem item, String dir) async {
    if (!_withCarrier(item)) {
      // An explicit core-only development build must not pick up stale files.
      final android = item.target == Target.android;
      final files = android
          ? ['libaether.so', 'liblyrebird.so', 'libpsiphon-tunnel-core.so']
          : ['carrier'];
      for (final file in files) {
        final path = join(dir, file);
        if (FileSystemEntity.typeSync(path, followLinks: false) !=
                FileSystemEntityType.notFound &&
            !(file == 'carrier' && Directory(path).listSync().isEmpty)) {
          throw 'Carrier-free builds require a fresh output directory: $dir';
        }
      }
      if (item.target == Target.macos) {
        await Directory(join(dir, 'carrier')).create(recursive: true);
      }
      return '';
    }
    await exec([
      Platform.isWindows ? 'python' : 'python3',
      '-B',
      join('tool', 'carrier_runtime.py'),
      item.target.name,
      item.arch!.name,
      outDir,
    ], name: 'stage verified carrier runtimes', runInShell: false);
    if (item.target != Target.android || item.arch == Arch.arm) return '';

    // These two executables were relinked from pinned sources for 16 KiB.
    const pkg = 'github.com/metacubex/mihomo/component/carrier';
    final psiphon = await calcSha256(join(dir, 'libpsiphon-tunnel-core.so'));
    final lyrebird = await calcSha256(join(dir, 'liblyrebird.so'));
    return ' -X $pkg.androidPsiphonSHA256=$psiphon'
        ' -X $pkg.androidLyrebirdSHA256=$lyrebird';
  }

  static Future<List<String>> buildCore({
    required Mode mode,
    required Target target,
    Arch? arch,
    bool compatible = false,
  }) async {
    final isLib = mode == Mode.lib;
    final mihomoVersion = File(
      join(_coreDir, 'Clash.Meta', 'VERSION'),
    ).readAsStringSync().trim();

    final items = buildItems.where((element) {
      return element.target == target &&
          (arch == null ? true : element.arch == arch);
    }).toList();

    final List<String> corePaths = [];

    for (final item in items) {
      final outFileDir = join(outDir, item.target.name, item.archName);

      final file = File(outFileDir);
      if (file.existsSync()) {
        file.deleteSync(recursive: true);
      }

      final fileName = isLib
          ? '$libName${item.target.dynamicLibExtensionName}'
          : '$coreName${item.target.executableExtensionName}';
      final outPath = join(outFileDir, fileName);
      corePaths.add(outPath);

      final Map<String, String> env = {};
      env['GOOS'] = item.target.os;
      if (item.arch != null) {
        env['GOARCH'] = item.arch!.name;
      }
      if (item.arch == Arch.amd64 &&
          (item.target == Target.windows ||
              item.target == Target.linux ||
              item.target == Target.macos)) {
        env['GOAMD64'] = compatible ? 'v1' : 'v3';
      }
      if (isLib) {
        env['CGO_ENABLED'] = '1';
        env['CC'] = _getCc(item);
        env['CFLAGS'] = '-O3 -Werror';
      } else {
        env['CGO_ENABLED'] = '0';
      }

      final buildTags = getTags(item);
      final carrierFlags = await _stageCarrier(item, outFileDir);

      await exec(
        ['go', 'mod', 'tidy'],
        name: 'go mod tidy',
        environment: env,
        workingDirectory: _coreDir,
      );

      final execLines = [
        'go',
        'build',
        '-trimpath',
        '-ldflags=-w -s -X github.com/metacubex/mihomo/constant.Version=$mihomoVersion$carrierFlags${item.target == Target.android && (item.arch == Arch.arm64 || item.arch == Arch.amd64) ? ' -extldflags "-Wl,-z,max-page-size=16384"' : ''}',
        '-tags=$buildTags',
        if (isLib) '-buildmode=c-shared',
        '-o',
        outPath,
      ];
      await exec(
        execLines,
        name: 'build core',
        environment: env,
        workingDirectory: _coreDir,
      );
    }

    return corePaths;
  }

  static Future<void> buildHelper(Target target, String token) async {
    await exec(
      ['cargo', 'build', '--release', '--features', 'windows-service'],
      environment: {'TOKEN': token},
      name: 'build helper',
      workingDirectory: _servicesDir,
    );
    final outPath = join(
      _servicesDir,
      'target',
      'release',
      'helper${target.executableExtensionName}',
    );
    final targetPath = join(
      Build.outDir,
      target.name,
      '${Build.helperName}${target.executableExtensionName}',
    );
    await File(outPath).copy(targetPath);
  }

  static List<String> getExecutable(String command) {
    return command.split(' ');
  }

  static Future<void> getDistributor() async {
    final distributorDir = join(
      current,
      'plugins',
      'flutter_distributor',
      'packages',
      'flutter_distributor',
    );

    await exec(
      name: 'clean distributor',
      Build.getExecutable('flutter clean'),
      workingDirectory: distributorDir,
    );
    await exec(
      name: 'upgrade distributor',
      Build.getExecutable('flutter pub upgrade'),
      workingDirectory: distributorDir,
    );
    await exec(
      name: 'get distributor',
      Build.getExecutable('dart pub global activate -s path $distributorDir'),
    );
  }

  static void copyFile(String sourceFilePath, String destinationFilePath) {
    final sourceFile = File(sourceFilePath);
    if (!sourceFile.existsSync()) {
      throw 'SourceFilePath not exists';
    }
    final destinationFile = File(destinationFilePath);
    final destinationDirectory = destinationFile.parent;
    if (!destinationDirectory.existsSync()) {
      destinationDirectory.createSync(recursive: true);
    }
    try {
      sourceFile.copySync(destinationFilePath);
      print('File copied successfully!');
    } catch (e) {
      print('Failed to copy file: $e');
    }
  }
}

class BuildCommand extends Command {
  Target target;

  BuildCommand({required this.target}) {
    if (target == Target.android || target == Target.linux) {
      argParser.addOption(
        'arch',
        valueHelp: [
          if (target != Target.android) 'auto',
          ...arches.map((e) => e.name),
        ].join(','),
        help: 'The $name build desc',
      );
    } else {
      argParser.addOption(
        'arch',
        valueHelp: ['auto', ...arches.map((e) => e.name)].join(','),
        help: 'The $name build archName',
      );
    }
    argParser.addOption(
      'out',
      valueHelp: [
        if (target.same) 'app',
        'core',
        'core-only',
        'helper',
      ].join(','),
      help: 'The $name build arch',
    );
    argParser.addOption(
      'core-hash',
      help:
          'SHA256 hash of the (signed) core binary, used when --out=helper to embed the correct TOKEN',
    );
    argParser.addOption(
      'env',
      valueHelp: ['pre', 'stable'].join(','),
      help: 'The $name build env',
    );
    argParser.addFlag(
      'compatible',
      help: 'Build with GOAMD64=v2 for broader compatibility on amd64',
    );
    argParser.addFlag('dev', help: 'Build debug/dev variant');
    argParser.addFlag(
      'ensure',
      help: 'Skip build if output artifact already exists',
    );
  }

  @override
  String get description => 'build $name application';

  @override
  String get name => target.name;

  List<Arch> get arches => Build.buildItems
      .where((element) => element.target == target && element.arch != null)
      .map((e) => e.arch!)
      .toList();

  Future<void> _getLinuxDependencies(Arch arch) async {
    await Build.exec(Build.getExecutable('sudo apt update -y'));
    await Build.exec(
      Build.getExecutable('sudo apt install -y ninja-build libgtk-3-dev libsecret-1-dev'),
    );
    await Build.exec(
      Build.getExecutable('sudo apt install -y libayatana-appindicator3-dev'),
    );
    await Build.exec(
      Build.getExecutable('sudo apt-get install -y libkeybinder-3.0-dev'),
    );
    await Build.exec(Build.getExecutable('sudo apt install -y locate'));
    if (arch == Arch.amd64) {
      await Build.exec(
        Build.getExecutable('sudo apt install -y rpm patchelf zsync'),
        name: 'install AppImage dependencies',
      );

      // Pin the maintained tool and static type-2 runtime. Neither the build
      // tool nor the resulting runtime needs the host's libfuse2/glibc.
      final toolsDir = Directory(join('build', 'appimage-tools'));
      await toolsDir.create(recursive: true);
      for (final asset in [
        (
          'appimagetool-x86_64.AppImage',
          'AppImage/appimagetool/releases/download/1.9.1',
          'ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0',
        ),
        (
          'runtime-x86_64',
          'AppImage/type2-runtime/releases/download/20251108',
          '2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d',
        ),
      ]) {
        final destination = join(toolsDir.path, asset.$1);
        await Build.exec(
          [
            'curl',
            '--fail',
            '--location',
            '--retry',
            '3',
            '--output',
            destination,
            'https://github.com/${asset.$2}/${asset.$1}',
          ],
          name: 'download ${asset.$1}',
          runInShell: false,
        );
        if (await Build.calcSha256(destination) != asset.$3) {
          throw StateError('AppImage tool checksum mismatch: ${asset.$1}');
        }
        await Build.exec([
          'chmod',
          '+x',
          destination,
        ], name: 'prepare ${asset.$1}');
      }
    }
  }

  Future<void> _setLinuxCoreSetuid() async {
    final coreFile = File('libclash/linux/FluxoraCore');
    if (!coreFile.existsSync()) return;
    try {
      await Process.run('chmod', ['+sx', coreFile.path]);
    } catch (_) {}
  }

  Future<void> _getMacosDependencies() async {
    await Build.exec(Build.getExecutable('npm install -g appdmg'));
  }

  Future<void> _setMacOSImpeller(bool enable) async {
    final infoPlistPath = 'macos/Runner/Info.plist';
    final file = File(infoPlistPath);

    if (!await file.exists()) {
      print('Warning: Info.plist not found at $infoPlistPath');
      return;
    }

    var content = await file.readAsString();

    content = content.replaceAll(
      RegExp(r'\s*<key>FLTDisableImpeller</key>\s*<(?:true|false)/>'),
      '',
    );
    content = content.replaceAll(
      RegExp(r'\s*<key>FLTEnableImpeller</key>\s*<(?:true|false)/>'),
      '',
    );

    if (!enable) {
      const impellerEntry = '\t<key>FLTEnableImpeller</key>\n\t<false/>\n';
      content = content.replaceFirst(
        '</dict>\n</plist>',
        '$impellerEntry</dict>\n</plist>',
      );
    }

    await file.writeAsString(content);
    print(
      'macOS ${enable ? "default" : "compatible"} build: Impeller ${enable ? "enabled" : "disabled"}',
    );
  }

  Future<void> _buildDistributor({
    required Target target,
    required String targets,
    String args = '',
    required String env,
    required String suffix,
    bool compatible = false,
  }) async {
    final sentryDsn = Platform.environment['SENTRY_DSN'] ?? '';
    final sentryArg = sentryDsn.isNotEmpty
        ? ' --build-dart-define=SENTRY_DSN=$sentryDsn'
        : '';
    final suffixArg = suffix.isNotEmpty
        ? ' --build-dart-define=APP_ASSET_SUFFIX=$suffix'
        : '';

    final ipinfoToken = Platform.environment['IPINFO_TOKEN'] ?? '';
    final ipinfoArg = ipinfoToken.isNotEmpty
        ? ' --build-dart-define=IPINFO_TOKEN=$ipinfoToken'
        : '';

    final appDevArg = Build.isDev ? ' --build-dart-define=APP_DEV=true' : '';

    final appVersion =
        Platform.environment['APP_BUILD_NAME'] ??
        Platform.environment['APP_VERSION'] ??
        '';
    final appVersionArg = appVersion.isNotEmpty
        ? ' --build-dart-define=APP_VERSION=$appVersion'
        : '';

    final environment = Map<String, String>.from(Platform.environment);
    if (compatible) {
      environment['FLUXORA_COMPATIBLE_BUILD'] = '1';
    }
    if (target == Target.linux && targets == 'appimage') {
      final toolsDir = absolute(join('build', 'appimage-tools'));
      environment['APPIMAGETOOL'] = join(
        toolsDir,
        'appimagetool-x86_64.AppImage',
      );
      environment['APPIMAGETOOL_RUNTIME_FILE'] = join(
        toolsDir,
        'runtime-x86_64',
      );
      environment['APPIMAGE_EXTRACT_AND_RUN'] = '1';
      environment['APPIMAGE_UPDATE_INFORMATION'] =
          'gh-releases-zsync|Tiam9173|fluxora|${env == 'stable' ? 'latest' : 'latest-pre'}|Fluxora-*-$suffix.zsync';
      args +=
          ' --artifact-name={{name}}-{{build_name}}-'
          '${compatible ? 'x86_64-compatible' : 'x86_64'}.{{ext}}';
    }

    await Build.getDistributor();
    await Build.exec(
      name: name,
      Build.getExecutable(
        'flutter_distributor package --skip-clean --platform ${target.name} --targets $targets --flutter-build-args=verbose$args$sentryArg$suffixArg$ipinfoArg$appVersionArg --build-dart-define=APP_ENV=$env$appDevArg$appVersionArg',
      ),
      environment: environment,
    );
  }

  Future<String?> get systemArch async {
    if (Platform.isWindows) {
      return Platform.environment['PROCESSOR_ARCHITECTURE'];
    } else if (Platform.isLinux || Platform.isMacOS) {
      final result = await Process.run('uname', ['-m']);
      return result.stdout.toString().trim();
    }
    return null;
  }

  String? _mapHostArch(String? hostArch) {
    if (hostArch == null) return null;
    final lower = hostArch.toLowerCase();
    if (lower == 'amd64' || lower == 'x86_64' || lower == 'x64') return 'amd64';
    if (lower == 'arm64' || lower == 'aarch64') return 'arm64';
    if (lower.startsWith('arm')) return 'arm';
    return null;
  }

  List<String> _expectedOutputs(Arch? arch) {
    final items = Build.buildItems.where((element) {
      return element.target == target &&
          (arch == null ? true : element.arch == arch);
    });

    final outputs = <String>[];
    for (final item in items) {
      final outFileDir = join(Build.outDir, item.target.name, item.archName);
      if (Build._withCarrier(item)) {
        for (final name in ['aether', 'lyrebird', 'psiphon-tunnel-core']) {
          outputs.add(
            target == Target.android
                ? join(outFileDir, 'lib$name.so')
                : join(outFileDir, 'carrier', '$name${target.executableExtensionName}'),
          );
        }
      }
      if (target == Target.android) {
        outputs.add(join(outFileDir, '${Build.libName}.so'));
        outputs.add(join(outFileDir, '${Build.libName}.h'));
        continue;
      }

      outputs.add(
        join(outFileDir, '${Build.coreName}${target.executableExtensionName}'),
      );

      if (target == Target.windows) {
        outputs.add(
          join(
            outFileDir,
            '${Build.helperName}${target.executableExtensionName}',
          ),
        );
      }
    }
    return outputs;
  }

  DateTime _latestModified(Iterable<FileSystemEntity> entities) {
    var latest = DateTime.fromMillisecondsSinceEpoch(0);
    for (final entity in entities) {
      if (!entity.existsSync()) continue;
      final modified = entity.statSync().modified;
      if (modified.isAfter(latest)) latest = modified;
    }
    return latest;
  }

  DateTime _windowsSourcesLastModified() {
    final helperDir = Directory(Build._servicesDir);
    if (!helperDir.existsSync()) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
    return _latestModified([
      File(join(current, 'setup.dart')),
      ...helperDir.listSync(recursive: true).where((entity) {
        return entity is File &&
            !isWithin(join(Build._servicesDir, 'target'), entity.path);
      }),
    ]);
  }

  bool _outputsAreFresh(Arch? arch) {
    final outputs = _expectedOutputs(arch);
    if (outputs.isEmpty || !outputs.every((path) => File(path).existsSync())) {
      return false;
    }

    if (target == Target.windows) {
      final latestInput = _windowsSourcesLastModified();
      final oldestOutput = outputs
          .map((path) => File(path).statSync().modified)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      return !oldestOutput.isBefore(latestInput);
    }

    return true;
  }

  @override
  Future<void> run() async {
    await execute(
      archName: argResults?['arch'],
      out: argResults?['out'],
      env: argResults?['env'] ?? 'pre',
      dev: argResults?['dev'] ?? false,
      ensure: argResults?['ensure'] ?? false,
      compatible: argResults?['compatible'] ?? false,
      coreHash: argResults?['core-hash'] as String?,
    );
  }

  Future<void> execute({
    String? archName,
    String? out,
    String env = 'pre',
    bool dev = false,
    bool ensure = false,
    bool compatible = false,
    String? coreHash,
  }) async {
    final mode = target == Target.android ? Mode.lib : Mode.core;
    final String actualOut = out ?? (target.same ? 'app' : 'core');
    Build.isDev = dev;

    if (archName == 'auto') {
      if (target == Target.android) {
        throw '--arch auto is not supported for android; choose the device ABI explicitly';
      }
      if (!target.same) {
        throw '--arch auto can only be used for the current host platform';
      }
      archName = _mapHostArch(await systemArch);
      if (archName == null) {
        throw 'Unable to detect host architecture';
      }
    }

    final currentArches = arches
        .where((element) => element.name == archName)
        .toList();
    final arch = currentArches.isEmpty ? null : currentArches.first;

    if (arch == null && target != Target.android) {
      throw 'Invalid arch parameter';
    }

    if (ensure && actualOut != 'app') {
      if (_outputsAreFresh(arch)) {
        print('${target.name} output already exists');
        return;
      }
    }

    final corePaths = await Build.buildCore(
      target: target,
      arch: arch,
      mode: mode,
      compatible: compatible,
    );

    if (actualOut == 'core-only') {
      return;
    }

    if (actualOut == 'helper') {
      if (target != Target.windows) {
        throw '--out helper is only supported for windows';
      }
      if (coreHash == null || coreHash.isEmpty) {
        throw '--core-hash is required when --out=helper';
      }
      await Build.buildHelper(target, coreHash);
      return;
    }

    if (actualOut != 'app') {
      if (target == Target.windows) {
        final token = await Build.calcSha256(corePaths.first);
        await Build.buildHelper(target, token);
      }
      return;
    }

    final String desc = compatible ? '$archName-compatible' : (archName ?? '');

    String appAssetSuffix = '';
    switch (target) {
      case Target.windows:
        appAssetSuffix = 'windows-$desc-setup.exe';
        break;
      case Target.macos:
        appAssetSuffix = 'macos-$desc.dmg';
        break;
      case Target.linux:
        break;
      case Target.android:
        if (archName == 'universal') {
          appAssetSuffix = 'android-universal.apk';
        } else if (arch == Arch.arm64) {
          appAssetSuffix = 'android-arm64-v8a.apk';
        } else if (arch == Arch.arm) {
          appAssetSuffix = 'android-armeabi-v7a.apk';
        } else if (arch == Arch.amd64) {
          appAssetSuffix = 'android-x86_64.apk';
        }
        break;
    }

    switch (target) {
      case Target.windows:
        final token = target != Target.android
            ? await Build.calcSha256(corePaths.first)
            : null;
        Build.buildHelper(target, token!);
        _buildDistributor(
          target: target,
          targets: 'exe',
          args: ' --description $desc --build-dart-define=CORE_SHA256=$token',
          env: env,
          suffix: appAssetSuffix,
          compatible: compatible,
        );
        return;
      case Target.linux:
        final targetMap = {Arch.arm64: 'linux-arm64', Arch.amd64: 'linux-x64'};
        final targets = [
          'deb',
          if (arch == Arch.amd64) 'appimage',
          if (arch == Arch.amd64) 'rpm',
        ];
        final defaultTarget = targetMap[arch];
        await _getLinuxDependencies(arch!);
        await _setLinuxCoreSetuid();
        for (final t in targets) {
          final ext = t == 'appimage' ? 'AppImage' : t;
          final currentSuffix = t == 'appimage'
              ? '${compatible ? 'x86_64-compatible' : 'x86_64'}.AppImage'
              : 'linux-$desc.$ext';
          await _buildDistributor(
            target: target,
            targets: t,
            args: ' --description $desc --build-target-platform $defaultTarget',
            env: env,
            suffix: currentSuffix,
            compatible: compatible,
          );
        }
        return;
      case Target.android:
        final targetMap = {
          Arch.arm: 'android-arm',
          Arch.arm64: 'android-arm64',
          Arch.amd64: 'android-x64',
        };
        final defaultArches = [Arch.arm, Arch.arm64, Arch.amd64];
        final defaultTargets = defaultArches
            .where((element) => arch == null ? true : element == arch)
            .map((e) => targetMap[e])
            .toList();

        final buildArgs = archName == 'universal'
            ? ' --build-target-platform ${defaultTargets.join(",")} --description universal'
            : ',split-per-abi --build-target-platform ${defaultTargets.join(",")}';

        _buildDistributor(
          target: target,
          targets: 'apk',
          args: buildArgs,
          env: env,
          suffix: appAssetSuffix,
          compatible: compatible,
        );
        return;
      case Target.macos:
        await _getMacosDependencies();
        await _setMacOSImpeller(!compatible);
        await Build.exec(
          Build.getExecutable('rm -rf Pods Podfile.lock'),
          workingDirectory: 'macos',
        );
        await Build.exec(Build.getExecutable('flutter pub get'));
        await Build.exec(
          Build.getExecutable('pod install --repo-update'),
          workingDirectory: 'macos',
        );
        _buildDistributor(
          target: target,
          targets: 'dmg',
          args: ' --description $desc',
          env: env,
          suffix: appAssetSuffix,
          compatible: compatible,
        );
        return;
    }
  }
}

class AutoBuildCommand extends Command {
  AutoBuildCommand() {
    argParser.addOption(
      'device-id',
      help:
          'Target Flutter device ID (e.g. from \${command:flutter.getSelectedDeviceId})',
    );
    argParser.addOption(
      'arch',
      help: 'Target architecture (default: auto detect based on device)',
    );
    argParser.addOption(
      'out',
      valueHelp: ['app', 'core', 'core-only', 'helper'].join(','),
      defaultsTo: 'core',
      help: 'Build output type',
    );
    argParser.addOption(
      'core-hash',
      help: 'SHA256 hash of the core binary when --out=helper',
    );
    argParser.addOption(
      'env',
      valueHelp: ['pre', 'stable'].join(','),
      help: 'Build env',
    );
    argParser.addFlag(
      'compatible',
      help: 'Build with GOAMD64=v2 for broader compatibility on amd64',
    );
    argParser.addFlag('dev', help: 'Build debug/dev variant');
    argParser.addFlag(
      'ensure',
      help: 'Skip build if output artifact already exists',
    );
  }

  @override
  String get description => 'Automatically detect target device and build core';

  @override
  String get name => 'auto';

  @override
  Future<void> run() async {
    final optDeviceId = argResults?['device-id']?.toString().trim() ?? '';
    final rawDeviceId = optDeviceId.startsWith('-') ? '' : optDeviceId;
    final String? explicitArch = argResults?['arch'];

    Target? target;
    String? archName = explicitArch;

    if (rawDeviceId == 'windows') {
      target = Target.windows;
      archName ??= 'auto';
    } else if (rawDeviceId == 'macos') {
      target = Target.macos;
      archName ??= 'auto';
    } else if (rawDeviceId == 'linux') {
      target = Target.linux;
      archName ??= 'auto';
    } else if (rawDeviceId == 'chrome' ||
        rawDeviceId == 'edge' ||
        rawDeviceId == 'web-server') {
      print(
        'Web device "$rawDeviceId" does not require core binary. Skipping.',
      );
      return;
    } else if (rawDeviceId.isEmpty) {
      if (Platform.isWindows) {
        target = Target.windows;
      } else if (Platform.isMacOS) {
        target = Target.macos;
      } else if (Platform.isLinux) {
        target = Target.linux;
      } else {
        throw 'No device specified and unable to determine host platform.';
      }
      archName ??= 'auto';
    } else {
      final res = await Process.run('flutter', [
        'devices',
        '--machine',
      ], runInShell: true);
      if (res.exitCode != 0) {
        throw 'Failed to execute "flutter devices --machine": ${res.stderr}';
      }
      final jsonList = jsonDecode(res.stdout.toString()) as List<dynamic>;
      final device = jsonList.cast<Map<String, dynamic>?>().firstWhere(
        (d) => d?['id'] == rawDeviceId,
        orElse: () => null,
      );

      if (device == null) {
        throw 'Device "$rawDeviceId" not found in flutter devices list.';
      }

      final targetPlatform = (device['targetPlatform'] as String? ?? '')
          .toLowerCase();
      if (targetPlatform.startsWith('android')) {
        target = Target.android;
        if (archName == null) {
          if (targetPlatform.contains('arm64')) {
            archName = 'arm64';
          } else if (targetPlatform.contains('x64') ||
              targetPlatform.contains('x86_64')) {
            archName = 'amd64';
          } else if (targetPlatform.contains('arm')) {
            archName = 'arm';
          } else {
            throw 'Unsupported android platform architecture: $targetPlatform';
          }
        }
      } else if (targetPlatform.startsWith('darwin') ||
          targetPlatform.startsWith('macos')) {
        target = Target.macos;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('windows')) {
        target = Target.windows;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('linux')) {
        target = Target.linux;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('web')) {
        print(
          'Web target platform "$targetPlatform" does not require core binary. Skipping.',
        );
        return;
      } else {
        throw 'Unknown or unsupported targetPlatform: $targetPlatform';
      }
    }

    final cmd = BuildCommand(target: target);
    await cmd.execute(
      archName: archName,
      out: argResults?['out'] ?? 'core',
      env: argResults?['env'] ?? 'pre',
      dev: argResults?['dev'] ?? false,
      ensure: argResults?['ensure'] ?? false,
      compatible: argResults?['compatible'] ?? false,
      coreHash: argResults?['core-hash'] as String?,
    );
  }
}

/// SEC-P0-01 — produces the `HELPER_ASSET_SHA256` anchor from the helper
/// closure that was just built, and checks a packaged bundle against it.
///
/// Runs inside the trusted build only. The installed app never derives the
/// anchor from the files it is about to trust: those live in a user-writable
/// directory, so a hash computed there proves nothing.
class HelperManifestCommand extends Command<void> {
  @override
  String get name => 'helper-manifest';

  @override
  String get description =>
      'Compute or verify the helper asset SHA256 anchor (SEC-P0-01).';

  HelperManifestCommand() {
    argParser
      ..addOption('helper', help: 'Path to $kHelperExeName')
      ..addOption('vcruntime', help: 'Path to $kHelperRuntimeDll')
      ..addOption('core', help: 'Path to $kCoreExeName')
      ..addOption(
        'verify-dir',
        help: 'Verify the closure inside this directory instead of printing',
      )
      ..addOption(
        'expect',
        help: 'Anchor to compare against; required with --verify-dir',
      )
      ..addOption(
        'expect-core',
        help:
            'The CORE_SHA256 compiled into the app; checked against the anchor',
      );
  }

  @override
  Future<void> run() async {
    final verifyDir = argResults?['verify-dir'] as String?;
    if (verifyDir != null) {
      final expect = (argResults?['expect'] as String?)?.trim();
      if (expect == null || expect.isEmpty) {
        print('helper-manifest: --verify-dir requires --expect');
        exitCode = 2;
        return;
      }
      final expectCore = (argResults?['expect-core'] as String?)?.trim();
      if (expectCore != null && expectCore.isNotEmpty) {
        final mismatch = coreAnchorMismatch(
          anchor: expect,
          coreSha256: expectCore,
        );
        if (mismatch != null) {
          print('HELPER_ASSET_CONSISTENCY=FAIL $mismatch');
          exitCode = 1;
          return;
        }
      }
      final problem = await checkHelperAssetsAgainstManifest(
        dir: verifyDir,
        manifestText: expect,
      );
      if (problem != null) {
        print('HELPER_ASSET_CONSISTENCY=FAIL $problem');
        exitCode = 1;
        return;
      }
      print('HELPER_ASSET_CONSISTENCY=PASS');
      return;
    }

    final helper = argResults?['helper'] as String?;
    final vcruntime = argResults?['vcruntime'] as String?;
    final core = argResults?['core'] as String?;
    if (helper == null || vcruntime == null || core == null) {
      print(
        'helper-manifest: --helper, --vcruntime and --core are all required '
        '(a partial anchor would leave an asset unverified)',
      );
      exitCode = 2;
      return;
    }

    try {
      final hashes = <String, String>{
        kHelperExeName: await sha256OfFile(helper),
        kHelperRuntimeDll: await sha256OfFile(vcruntime),
        kCoreExeName: await sha256OfFile(core),
      };
      // Prefixed so the caller can pick it out of the tool's other output
      // (`dart run` prints "Running build hooks..." on the same stream).
      print('HELPER_ASSET_SHA256=${buildHelperAssetDefine(hashes)}');
    } on Object catch (e) {
      print('helper-manifest: $e');
      exitCode = 1;
    }
  }
}

Future<void> main(Iterable<String> args) async {
  final runner = CommandRunner('setup', 'build Application');
  runner.addCommand(AutoBuildCommand());
  runner.addCommand(BuildCommand(target: Target.android));
  runner.addCommand(BuildCommand(target: Target.linux));
  runner.addCommand(BuildCommand(target: Target.windows));
  runner.addCommand(BuildCommand(target: Target.macos));
  runner.addCommand(HelperManifestCommand());
  await runner.run(args);
}
