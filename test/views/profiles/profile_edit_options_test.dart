import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/edit_profile.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../support/recording_app_controller.dart';
import '../../support/render_capture.dart';

class _Paths extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

class _Controller extends RecordingAppController {
  _Controller(super.context, super.ref);
  Profile? saved;
  @override
  void setProfileAndAutoApply(Profile profile) => saved = profile;
}

class _Files extends FilePicker {
  int calls = 0;
  String? destination;
  String? name;
  Uint8List? bytes;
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
    calls++;
    name = fileName;
    this.bytes = bytes;
    return destination;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final originalPaths = PathProviderPlatform.instance;
  late Directory sandbox;
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    FilePicker.platform = _Files();
    sandbox = await Directory.systemTemp.createTemp('fluxora-profile-export-');
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  tearDownAll(() async {
    PathProviderPlatform.instance = originalPaths;
    await sandbox.delete(recursive: true);
  });
  tearDown(() => System.platformOverride = null);

  testWidgets(
    'refresh cannot re-create a deleted profile or undo a newer URL edit',
    (tester) async {
      final before = globalState.config;
      addTearDown(() => globalState.config = before);
      const old = Profile(
        id: 'guard',
        url: 'https://old.invalid',
        autoUpdateDuration: Duration.zero,
      );
      final current = old.copyWith(url: 'https://updated.invalid');
      globalState.config = before.copyWith(profiles: [current]);
      late _Controller controller;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              controller = _Controller(context, ref);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await expectLater(controller.updateProfile(old), throwsStateError);
      await expectLater(
        controller.applyProfileUrlEdit(old, expected: old),
        throwsStateError,
      );
      await expectLater(
        controller.updateProfile(old.copyWith(id: 'deleted')),
        throwsStateError,
      );
      expect(globalState.config.profiles, [current]);
    },
  );

  Future<GlobalKey<EditProfileViewState>> open(
    WidgetTester tester, {
    required Profile profile,
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    System.platformOverride = size.width < 600 ? 'android' : 'windows';
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [profile],
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final editKey = GlobalKey<EditProfileViewState>();
    final theme = fluxoraMaterialTheme(
      ThemeData(
        fontFamily: 'HarmonyOS_Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff676bcc),
          brightness: brightness,
        ),
      ),
      FluxoraSurfaceStyle.hybrid,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: theme,
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: const ValueKey('editor-capture'),
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.appController = _Controller(context, ref);
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => Scaffold(
                          appBar: AppBar(title: Text(appLocalizations.edit)),
                          body: EditProfileView(
                            key: editKey,
                            context: context,
                            profile: profile,
                          ),
                        ),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (
      var i = 0;
      i < 30 && editKey.currentState!.fileInfoNotifier.value == null;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    return editKey;
  }

  Profile profile(String id, {bool local = false}) => Profile(
    id: id,
    label: '日常订阅',
    url: local ? '' : 'https://example.invalid/subscription',
    autoUpdate: false,
    autoUpdateDuration: const Duration(hours: 24),
    aggregateAlias: '保留成员前缀',
  );

  for (final size in [const Size(390, 844), const Size(1200, 820)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'profile download options save without rewriting aggregate aliases $size $brightness',
        (tester) async {
          final value = profile('options-${size.width}-${brightness.name}');
          await tester.runAsync(
            () async => (await value.getFile()).writeAsString('proxies: []'),
          );
          final key = await open(
            tester,
            profile: value,
            size: size,
            brightness: brightness,
            textScale: 1.4,
          );
          expect(find.text(appLocalizations.aggregatePrefix), findsNothing);
          final ua = find.byKey(const ValueKey('profile-user-agent'));
          await tester.ensureVisible(ua);
          await tester.enterText(ua, 'mihomo');
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.ensureVisible(
            find.text(appLocalizations.skipCertVerify),
          );
          await tester.tap(find.text(appLocalizations.skipCertVerify));
          await tester.pumpAndSettle();
          expect(key.currentState!.skipCertVerify, isTrue);
          expect(tester.takeException(), isNull);
          final captures = Platform.environment['FLUXORA_PHASE16_CAPTURE_DIR'];
          if (captures != null) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('editor-capture')),
              '$captures/editor-options-${size.width.toInt()}-${brightness.name}.png',
            );
          }
          await tester.tap(find.text(appLocalizations.save));
          await tester.pumpAndSettle();
          final saved = (globalState.appController as _Controller).saved!;
          expect(saved.userAgent, 'mihomo');
          expect(saved.skipCertVerify, isTrue);
          expect(saved.aggregateAlias, value.aggregateAlias);
          expect(find.byType(EditProfileView), findsNothing);
        },
      );
    }
  }

  for (final android in [false, true]) {
    testWidgets(
      'export uses the draft without saving it; cancellation is harmless ($android)',
      (tester) async {
        final value = profile('export-$android', local: true);
        const original = 'proxies: []\n';
        final draft = Uint8List.fromList(
          utf8.encode('proxies: [{name: draft, type: direct}]\n'),
        );
        await tester.runAsync(
          () async => (await value.getFile()).writeAsString(original),
        );
        final files = _Files()
          ..destination = '${sandbox.path}/export-$android.yaml';
        FilePicker.platform = files;
        final key = await open(
          tester,
          profile: value,
          size: android ? const Size(390, 844) : const Size(1200, 820),
        );
        final state = key.currentState!;
        state.fileData = draft;
        final export = find.ancestor(
          of: find.text(appLocalizations.export),
          matching: find.byType(CommonChip),
        );
        await tester.ensureVisible(export);
        final captures = Platform.environment['FLUXORA_PHASE16_CAPTURE_DIR'];
        if (captures != null) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('editor-capture')),
            '$captures/editor-file-actions-${android ? 'mobile' : 'desktop'}.png',
          );
        }
        await tester.runAsync(() async => tester.tap(export));
        await tester.pumpAndSettle();
        for (var i = 0; i < 30 && files.name == null; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(files.name, '日常订阅.yaml');
        await tester.runAsync(() async {
          if (android) {
            expect(files.bytes, draft);
          } else {
            // The desktop picker returns a path; Fluxora writes the actual bytes.
            for (
              var i = 0;
              i < 30 && !await File(files.destination!).exists();
              i++
            ) {
              await Future<void>.delayed(const Duration(milliseconds: 10));
            }
            expect(await File(files.destination!).readAsBytes(), draft);
          }
          expect(await (await value.getFile()).readAsString(), original);
        });
        expect((globalState.appController as _Controller).saved, isNull);
        files.destination = null;
        await tester.runAsync(() async => tester.tap(export));
        for (var i = 0; i < 30 && files.calls < 2; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(files.calls, 2);
        expect(find.byType(EditProfileView), findsOneWidget);
        expect(state.fileData, draft);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );
  }
}
