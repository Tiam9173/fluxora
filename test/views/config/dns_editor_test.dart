import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:code_forge/code_forge.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/dns.dart';
import 'package:fluxora/views/config/config.dart';
import 'package:fluxora/views/dashboard/widgets/dns_override.dart';
import 'package:fluxora/widgets/widgets.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../support/render_capture.dart';

class _Paths extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _Files extends FilePicker {
  Uint8List? bytes;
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
  }) async => bytes == null
      ? null
      : FilePickerResult([
          PlatformFile(name: 'dns.yaml', size: bytes!.length, bytes: bytes),
        ]);
}

TextField _fallbackEditor(WidgetTester tester) => tester
    .widgetList<TextField>(find.byType(TextField))
    .firstWhere((field) => field.expands);

void _setContent(WidgetTester tester, String text) {
  if (find.byType(CodeForge).evaluate().isNotEmpty) {
    tester.widget<CodeForge>(find.byType(CodeForge)).controller!.text = text;
  } else {
    _fallbackEditor(tester).controller!.text = text;
  }
}

String _content(WidgetTester tester) =>
    find.byType(CodeForge).evaluate().isNotEmpty
    ? tester.widget<CodeForge>(find.byType(CodeForge)).controller!.text
    : _fallbackEditor(tester).controller!.text;

class _Controller extends AppController {
  _Controller(super.context, super.ref);
  Dns? saved;
  int saves = 0;
  Completer<bool>? pending;
  @override
  Future<bool> saveDnsOverride(Dns dns, {required Dns expected}) async {
    saves++;
    final result = await pending?.future ?? false;
    saved = dns;
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith(dns: dns));
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const output = String.fromEnvironment('DNS_CAPTURE');
  const dll = String.fromEnvironment('SCRIPT_DLL');
  final originalPaths = PathProviderPlatform.instance;
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    if (dll.isNotEmpty) {
      await RustLib.init(externalLibrary: ExternalLibrary.open(dll));
    }
    await AppLocalizations.load(const Locale('zh', 'CN'));
    if (output.isNotEmpty) {
      for (final item in {
        'HarmonyOS_Sans': 'assets/fonts/HarmonyOS_Sans_SC_Regular.ttf',
        'monospace': 'assets/fonts/JetBrainsMono-Regular.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(
          item.key,
        )..addFont(rootBundle.load(item.value))).load();
      }
    }
  });
  tearDownAll(() => PathProviderPlatform.instance = originalPaths);
  late _Controller controller;
  tearDown(() {
    controller.dispose();
    System.platformOverride = null;
    globalState.isInit = false;
  });

  Future<void> open(
    WidgetTester tester, {
    String platform = 'android',
    Brightness brightness = Brightness.light,
    double scale = 1,
    String entry = 'dns',
  }) async {
    System.platformOverride = platform;
    final size = platform == 'android'
        ? const Size(390, 844)
        : const Size(1050, 760);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.config = const Config(themeProps: ThemeProps());
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      version: 1,
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    var bound = false;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              navigatorKey: globalState.navigatorKey,
              locale: const Locale('zh', 'CN'),
              supportedLocales: const [Locale('zh', 'CN')],
              localizationsDelegates: const [
                AppLocalizationDelegate(),
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: fluxoraMaterialTheme(
                ThemeData(
                  fontFamily: 'HarmonyOS_Sans',
                  colorScheme: ref.read(genColorSchemeProvider(brightness)),
                ),
                FluxoraSurfaceStyle.hybrid,
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: RepaintBoundary(
                  key: const ValueKey('dns-capture'),
                  child: child!,
                ),
              ),
              home: Consumer(
                builder: (context, ref, _) {
                  globalState.theme = CommonTheme.of(context, scale);
                  globalState.measure = Measure.of(context, scale);
                  if (!bound) {
                    controller = _Controller(context, ref);
                    globalState.appController = controller;
                    bound = true;
                  }
                  return CommonScaffold(
                    title: entry == 'settings'
                        ? context.l10n.basicConfig
                        : 'DNS',
                    actions: entry == 'dns'
                        ? const [DnsConfigEditorButton()]
                        : null,
                    actionsInCapsule: entry == 'dns',
                    body: switch (entry) {
                      'settings' => const ConfigView(),
                      'dashboard' => const Center(
                        child: SizedBox(width: 330, child: DnsOverride()),
                      ),
                      _ => const DnsListView(),
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    if (entry != 'dns') {
      final target = entry == 'settings'
          ? find.text('DNS')
          : find.byType(DnsOverride);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
  }

  Future<void> edit(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('dns-config-editor')));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (find.byType(EditorPage).evaluate().isNotEmpty) break;
      }
    });
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.byType(EditorPage), findsOneWidget);
  }

  for (final platform in ['windows', 'macos', 'linux', 'android']) {
    for (final brightness in Brightness.values) {
      testWidgets('DNS editor renders $platform ${brightness.name}', (
        tester,
      ) async {
        await open(
          tester,
          platform: platform,
          brightness: brightness,
          entry: 'settings',
        );
        if (output.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('dns-capture')),
            '$output/dns-$platform-${brightness.name}.png',
          );
        }
        await edit(tester);
        expect(tester.takeException(), isNull);
        if (output.isNotEmpty) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('dns-capture')),
            '$output/editor-$platform-${brightness.name}.png',
          );
        }
      });
    }
  }

  testWidgets('DNS editor save updates form and reopening YAML reflects form', (
    tester,
  ) async {
    await open(tester);
    await edit(tester);
    _setContent(
      tester,
      'dns:\n  listen: 127.0.0.1:1053\n  nameserver: [9.9.9.9]\n',
    );
    await tester.pump();
    await tester.tap(find.byTooltip(appLocalizations.save));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('127.0.0.1:1053'), findsOneWidget);
    await tester.pumpAndSettle();
    controller.ref
        .read(patchClashConfigProvider.notifier)
        .updateState((s) => s.copyWith.dns(listen: '127.0.0.1:1054'));
    await tester.pump();
    await edit(tester);
    expect(
      tester.widget<EditorPage>(find.byType(EditorPage)).content,
      contains('127.0.0.1:1054'),
    );
  });

  testWidgets('DNS editor retains invalid draft and prevents duplicate saves', (
    tester,
  ) async {
    await open(tester, brightness: Brightness.dark);
    await edit(tester);
    final editor = tester.widget<EditorPage>(find.byType(EditorPage));
    final context = tester.element(find.byType(EditorPage));
    _setContent(tester, 'dns: []');
    await tester.pump();
    await tester.tap(find.byTooltip(appLocalizations.save));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.saves, 0);
    expect(find.byType(EditorPage), findsOneWidget);
    expect(
      find.text(appLocalizations.dnsConfigInvalidField('dns')),
      findsOneWidget,
    );
    if (output.isNotEmpty) {
      await captureFlutterFrame(
        tester,
        find.byKey(const ValueKey('dns-capture')),
        '$output/editor-invalid.png',
      );
    }
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    final pending = controller.pending = Completer<bool>();
    final saving = editor.onSave!(
      context,
      editor.title,
      'dns: {listen: "127.0.0.1:1053"}',
    );
    await editor.onSave!(
      context,
      editor.title,
      'dns: {listen: "127.0.0.1:1054"}',
    );
    expect(controller.saves, 1);
    pending.complete(false);
    await saving;
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(controller.saved!.listen, '127.0.0.1:1053');
  });

  testWidgets('DNS editor remains usable with large text', (tester) async {
    await open(tester, scale: 2, entry: 'settings');
    await edit(tester);
    expect(tester.takeException(), isNull);
  });

  for (final platform in ['windows', 'android']) {
    testWidgets('dashboard DNS header opens the same editor on $platform', (
      tester,
    ) async {
      await open(tester, platform: platform, entry: 'dashboard');
      expect(find.byKey(const ValueKey('dns-config-editor')), findsOneWidget);
      if (output.isNotEmpty) {
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('dns-capture')),
          '$output/dns-dashboard-$platform.png',
        );
      }
      await edit(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'DNS file import updates the draft, handles cancel and invalid encoding',
    (tester) async {
      final files = _Files();
      FilePicker.platform = files;
      await open(tester);
      await edit(tester);
      final before = _content(tester);
      Future<void> import() async {
        await tester.runAsync(() async {
          await tester.tap(find.byTooltip(appLocalizations.importFile));
          await Future<void>.delayed(const Duration(milliseconds: 30));
        });
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
      }

      await import();
      expect(_content(tester), before);
      const yaml = 'dns: {listen: "127.0.0.1:1053", nameserver: [9.9.9.9]}';
      files.bytes = Uint8List.fromList(utf8.encode(yaml));
      await import();
      expect(_content(tester), yaml);
      expect(controller.saves, 0);
      files.bytes = Uint8List.fromList([0xff, 0xfe]);
      await import();
      expect(find.text(appLocalizations.importFailed), findsOneWidget);
      expect(_content(tester), yaml);
      await tester.tap(find.text(appLocalizations.confirm));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      await tester.tap(find.byTooltip(appLocalizations.save));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(controller.saved!.listen, '127.0.0.1:1053');
    },
  );

  testWidgets('DNS editor confirms discarding a draft', (tester) async {
    await open(tester);
    await edit(tester);
    _setContent(tester, 'dns: {listen: "127.0.0.1:1053"}');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text(appLocalizations.dnsConfigDiscard), findsOneWidget);
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(_content(tester), contains('1053'));
    expect(controller.saves, 0);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.tap(find.text(appLocalizations.confirm));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(EditorPage), findsNothing);
  });
}
