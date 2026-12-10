import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/background_image_store.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/background_settings.dart';
import 'package:fluxora/views/dashboard/dashboard.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/views/proxies/proxies.dart';
import 'package:fluxora/views/profiles/profiles.dart';
import 'package:fluxora/views/tools.dart';
import 'package:fluxora/views/theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:fluxora/widgets/page_background_image.dart';
import 'package:fluxora/widgets/widgets.dart';

import '../support/background_fixture.dart';
import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';
import '../support/render_capture.dart';

class _Picker extends FilePicker {
  String? path;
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
  }) async => path == null
      ? null
      : FilePickerResult([
          PlatformFile(name: 'photo.png', size: 10, path: path),
        ]);
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await preferences.sharedPreferencesCompleter.future;
    globalState.packageInfo = PackageInfo(
      appName: 'Fluxora',
      packageName: 'io.fluxora.app',
      version: 'test',
      buildNumber: '0',
    );
  });
  late Directory root;
  late Completer<Directory> previous;
  late String image;
  final picker = _Picker();
  setUp(() async {
    resetPhaseAcceptance();
    previous = appPath.dataDir;
    root = await Directory.systemTemp.createTemp('fluxora_background_ui_');
    appPath.dataDir = Completer<Directory>()..complete(root);
    image = await BackgroundImageStore().importBytes(
      await backgroundFixturePng(),
    );
    FilePicker.platform = picker;
    picker.path = null;
  });
  tearDown(() async {
    appPath.dataDir = previous;
    await root.delete(recursive: true);
    dashboardRefreshManager.stop();
    System.platformOverride = null;
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Brightness brightness = Brightness.dark,
    FluxoraSurfaceStyle style = FluxoraSurfaceStyle.liquid,
    bool selected = true,
    bool highContrast = false,
    double scale = 1,
    Widget? body,
    Widget? fullPage,
    bool nested = false,
  }) async {
    System.platformOverride = platform.name.toLowerCase();
    final size = Size(
      platform == TargetPlatform.android || platform == TargetPlatform.iOS
          ? 390
          : 1100,
      900,
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.config = Config(
      appSetting: const AppSettingProps(
        mobileDashboardWidgets: [
          DashboardWidget.startButton,
          DashboardWidget.networkSpeed,
          DashboardWidget.outboundModeV2,
        ],
        desktopDashboardWidgets: [
          DashboardWidget.startButton,
          DashboardWidget.networkSpeed,
          DashboardWidget.outboundModeV2,
        ],
      ),
      themeProps: ThemeProps(
        backgroundImage: selected ? image : null,
        surfaceStyle: style,
        motionStyle: FluxoraMotionStyle.off,
      ),
    );
    globalState.appState = globalState.appState.copyWith(
      viewSize: size,
      brightness: brightness,
    );
    final container = ProviderContainer(
      overrides: [
        startButtonSelectorStateProvider.overrideWith(
          (ref) =>
              const StartButtonSelectorState(isInit: true, hasProfile: true),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              final props = ref.watch(themeSettingProvider);
              final locale = ref.watch(appSettingProvider).locale;
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: fluxoraMaterialTheme(
                  ThemeData(
                    fontFamily: 'HarmonyOS_Sans',
                    platform: platform,
                    colorScheme: fluxoraSchemeFromSeed(
                      brightness: brightness,
                      seed: FluxoraColors.brandSeed,
                      variant: DynamicSchemeVariant.tonalSpot,
                    ),
                  ),
                  style,
                  motionStyle: FluxoraMotionStyle.off,
                  backgroundImage: props.backgroundImage ?? '',
                  backgroundBlur: props.backgroundBlur,
                  backgroundShade: props.backgroundShade,
                  backgroundCardOpacity: props.backgroundCardOpacity,
                ),
                locale: materialLocale(
                  utils.getLocaleForString(locale) ?? const Locale('zh', 'CN'),
                ),
                localizationsDelegates: const [
                  FluxoraLocalizationDelegate(),
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
                home: Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, scale);
                    globalState.measure = Measure.of(context, scale);
                    globalState.appController = RecordingAppController(
                      context,
                      ref,
                    );
                    final page =
                        fullPage ??
                        CommonScaffold(
                          title: body == null ? '页面背景' : '首页',
                          body: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: body ?? const BackgroundSettings(),
                          ),
                        );
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        disableAnimations: true,
                        highContrast: highContrast,
                        textScaler: TextScaler.linear(scale),
                      ),
                      child: RepaintBoundary(
                        key: const ValueKey('background-capture'),
                        child: nested ? GlassCanvas(child: page) : page,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
    await flushImages(tester);
    return container;
  }

  testWidgets('visible image error follows locale without resetting the page', (
    tester,
  ) async {
    final container = await pump(tester, selected: false);
    picker.path = '${root.path}/bad.png';
    await tester.runAsync(
      () => File(picker.path!).writeAsString('not an image'),
    );
    await tester.runAsync(
      () => tester.tap(find.byKey(const ValueKey('background-pick'))),
    );
    await flushImages(tester);
    final state = tester.state(find.byType(BackgroundSettings));
    final previousMessage =
        AppLocalizations.current.uiCouldNotUseTheImageOrSaveSettings;
    expect(find.text(previousMessage), findsOneWidget);
    for (final locale in ['ja', 'ru', 'fa', 'zh_TC']) {
      container
          .read(appSettingProvider.notifier)
          .updateState((value) => value.copyWith(locale: locale));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(BackgroundSettings)), same(state));
      expect(
        find.text(AppLocalizations.current.uiCouldNotUseTheImageOrSaveSettings),
        findsOneWidget,
      );
      expect(find.text(previousMessage), findsNothing);
      expect(container.read(themeSettingProvider).backgroundImage, isNull);
    }
  });

  for (final platform in TargetPlatform.values.where(
    (p) => p != TargetPlatform.fuchsia,
  )) {
    for (final brightness in Brightness.values) {
      testWidgets('background settings $platform $brightness', (tester) async {
        await pump(tester, platform: platform, brightness: brightness);
        expect(find.byType(PageBackgroundImage), findsNWidgets(2));
        expect(find.byType(Image), findsNWidgets(2));
        expect(
          tester
              .widgetList<RawImage>(find.byType(RawImage))
              .where((image) => image.image != null)
              .length,
          2,
        );
        expect(find.byKey(const ValueKey('background-shade')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('background-capture')),
          'build/connection-card/backgrounds/${platform.name}-${brightness.name}-settings.png',
        );
      });
    }
  }

  for (final style in FluxoraSurfaceStyle.values) {
    testWidgets('custom canvas preserves content and taps in $style', (
      tester,
    ) async {
      final field = TextEditingController(text: '保留输入');
      addTearDown(field.dispose);
      var clicks = 0;
      final container = await pump(
        tester,
        style: style,
        nested: true,
        body: Column(
          children: [
            TextField(controller: field),
            FluxoraCard(onTap: () => clicks++, child: const Text('节点详情')),
          ],
        ),
      );
      expect(find.byType(PageBackgroundImage), findsOneWidget);
      final state = tester.state(find.byType(EditableText));
      await tester.tap(find.text('节点详情'));
      expect(clicks, 1);
      container
          .read(themeSettingProvider.notifier)
          .updateState((p) => p.copyWith(backgroundImage: null));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(EditableText)), same(state));
      expect(field.text, '保留输入');
      expect(find.byType(PageBackgroundImage), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'picker cancellation, invalid image, import, adjustment and reset persist',
    (tester) async {
      final container = await pump(tester, selected: false);
      await tester.runAsync(
        () => tester.tap(find.byKey(const ValueKey('background-pick'))),
      );
      await flushImages(tester);
      expect(container.read(themeSettingProvider).backgroundImage, isNull);
      picker.path = '${root.path}/bad.png';
      await tester.runAsync(
        () => File(picker.path!).writeAsString('not an image'),
      );
      await tester.runAsync(
        () => tester.tap(find.byKey(const ValueKey('background-pick'))),
      );
      await flushImages(tester);
      expect(find.textContaining('无法使用这张图片'), findsOneWidget);
      expect(container.read(themeSettingProvider).backgroundImage, isNull);
      picker.path = (await tester.runAsync(
        () => BackgroundImageStore().file(image),
      ))!.path;
      await tester.runAsync(
        () => tester.tap(find.byKey(const ValueKey('background-pick'))),
      );
      await flushImages(tester);
      final selected = container.read(themeSettingProvider).backgroundImage;
      expect(selected, isNotNull);
      expect(
        (await tester.runAsync(
          preferences.getConfig,
        ))!.themeProps.backgroundImage,
        selected,
      );
      final slider = tester.widget<Slider>(
        find.byKey(const ValueKey('background-blur')),
      );
      slider.onChanged!(.8);
      await tester.pump();
      expect(container.read(themeSettingProvider).backgroundBlur, .25);
      await tester.runAsync(() async {
        slider.onChangeEnd!(.8);
      });
      await flushImages(tester);
      expect(
        (await tester.runAsync(
          preferences.getConfig,
        ))!.themeProps.backgroundBlur,
        .8,
      );
      await tester.runAsync(
        () => tester.tap(find.byKey(const ValueKey('background-reset'))),
      );
      await flushImages(tester);
      expect(container.read(themeSettingProvider).backgroundImage, isNull);
      expect(
        (await tester.runAsync(
          preferences.getConfig,
        ))!.themeProps.backgroundImage,
        isNull,
      );
      expect(
        await tester.runAsync(
          () async => (await BackgroundImageStore().file(selected!)).exists(),
        ),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'high contrast suppresses photo; small large-text layout remains usable',
    (tester) async {
      await pump(tester, highContrast: true, scale: 1.5);
      expect(find.byType(PageBackgroundImage), findsNothing);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('missing image falls back without blocking a page', (
    tester,
  ) async {
    await tester.runAsync(
      () async => (await BackgroundImageStore().file(image)).delete(),
    );
    await pump(tester, body: const FluxoraCard(child: Text('仍可操作')));
    expect(find.text('仍可操作'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
    for (final brightness in Brightness.values) {
      testWidgets('real connection card with image $platform $brightness', (
        tester,
      ) async {
        await pump(
          tester,
          platform: platform,
          brightness: brightness,
          fullPage: const DashboardView(),
        );
        expect(find.text('连接后查看网络状态'), findsNothing);
        expect(tester.takeException(), isNull);
        await captureFlutterFrame(
          tester,
          find.byKey(const ValueKey('background-capture')),
          'build/connection-card/backgrounds/${platform.name}-${brightness.name}-connection.png',
        );
      });
    }
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.android,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    for (final brightness in Brightness.values) {
      for (final entry in <String, Widget>{
        'proxies': const ProxiesView(),
        'profiles': const ProfilesView(),
        'more': const ToolsView(),
        'theme': const CommonScaffold(title: '外观', body: ThemeView()),
      }.entries) {
        testWidgets('shared background ${entry.key} $platform $brightness', (
          tester,
        ) async {
          await pump(
            tester,
            platform: platform,
            brightness: brightness,
            fullPage: entry.value,
          );
          expect(find.byType(PageBackgroundImage), findsWidgets);
          expect(
            tester
                .widgetList<RawImage>(find.byType(RawImage))
                .any((image) => image.image != null),
            isTrue,
          );
          expect(tester.takeException(), isNull);
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('background-capture')),
            'build/connection-card/backgrounds/${platform.name}-${brightness.name}-${entry.key}.png',
          );
        });
      }
    }
  }
}

Future<void> flushImages(WidgetTester tester) async {
  // Files and codecs use real I/O, outside WidgetTester's fake clock.
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}
