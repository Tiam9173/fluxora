import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/optional_resource.dart';
import 'package:path/path.dart' as p;

import '../support/render_capture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late OptionalResources resources;
  Completer<void>? gate;
  bool offline = false;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'fluxora_optional_widget_',
    );
    offline = false;
    gate = null;
    resources = OptionalResources(
      homePath: () async => directory.path,
      download:
          ({
            required uri,
            required target,
            required expectedSize,
            required expectedDigest,
            cancelToken,
            onProgress,
          }) async {
            onProgress?.call(expectedSize ~/ 2, expectedSize);
            if (gate != null) await gate!.future;
            if (offline) throw const SocketException('offline');
            await target.parent.create(recursive: true);
            return File('assets/data/BundleMRS.7z').copy(target.path);
          },
    );
  });
  tearDown(() async {
    resources.dispose();
    await directory.delete(recursive: true);
  });

  Future<void> render(
    WidgetTester tester,
    TargetPlatform platform,
    Brightness brightness, {
    double textScale = 1,
  }) async {
    final size =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS
        ? const Size(360, 800)
        : const Size(800, 600);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              theme: fluxoraMaterialTheme(
                ThemeData(
                  platform: platform,
                  fontFamily: 'HarmonyOS_Sans',
                  colorScheme: ref.watch(genColorSchemeProvider(brightness)),
                ),
                FluxoraSurfaceStyle.hybrid,
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              locale: const Locale('zh', 'CN'),
              home: Builder(
                builder: (context) {
                  globalState.measure = Measure.of(context, textScale);
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(textScale),
                      disableAnimations: true,
                    ),
                    child: RepaintBoundary(
                      key: const ValueKey('optional-capture'),
                      child: Scaffold(
                        appBar: AppBar(title: Text(appLocalizations.resources)),
                        body: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'MRS',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    OptionalResourceControls(
                                      resource: OptionalResource.mrs,
                                      manager: resources,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.runAsync(() async {
      await resources.refresh(OptionalResource.mrs);
    });
    await tester.pumpAndSettle();
  }

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '${platform.name} ${brightness.name}: missing, retry and offline-ready states',
        (tester) async {
          await render(tester, platform, brightness);
          expect(find.textContaining('下载 ·'), findsOneWidget);
          if (const bool.fromEnvironment('RESOURCE_CAPTURE')) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('optional-capture')),
              'build/package-size/optional-${platform.name}-${brightness.name}.png',
            );
          }
          offline = true;
          await tester.runAsync(() async {
            await tester.tap(find.textContaining('下载 ·'));
            try {
              await resources.ensure(OptionalResource.mrs);
            } catch (_) {}
          });
          await tester.pumpAndSettle();
          expect(
            find.text(appLocalizations.optionalResourceFailed),
            findsOneWidget,
          );
          if (const bool.fromEnvironment('RESOURCE_CAPTURE') &&
              platform == TargetPlatform.android) {
            await captureFlutterFrame(
              tester,
              find.byKey(const ValueKey('optional-capture')),
              'build/package-size/optional-error-${brightness.name}.png',
            );
          }
          offline = false;
          await tester.runAsync(() async {
            await tester.tap(find.textContaining('重试 ·'));
            await resources.ensure(OptionalResource.mrs);
          });
          await tester.pumpAndSettle();
          expect(
            find.text(appLocalizations.optionalResourceReady),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

  testWidgets('large text remains readable and progress survives navigation', (
    tester,
  ) async {
    await render(
      tester,
      TargetPlatform.android,
      Brightness.dark,
      textScale: 1.6,
    );
    late Future<void> pending;
    await tester.runAsync(() async {
      gate = Completer<void>();
      pending = resources.ensure(OptionalResource.mrs);
      while (!resources.status(OptionalResource.mrs).working) {
        await Future<void>.delayed(Duration.zero);
      }
    });
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      gate!.complete();
      await pending;
    });
    await render(
      tester,
      TargetPlatform.android,
      Brightness.dark,
      textScale: 1.6,
    );
    expect(find.text(appLocalizations.optionalResourceReady), findsOneWidget);
    expect(File(p.join(directory.path, 'BundleMRS.7z')).existsSync(), isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
