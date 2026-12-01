import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../support/render_capture.dart';

class _Paths extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
  @override
  Future<String?> getDownloadsPath() async => Directory.systemTemp.path;
}

void main() {
  final previousPaths = PathProviderPlatform.instance;
  setUpAll(() async {
    PathProviderPlatform.instance = _Paths();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  tearDownAll(() => PathProviderPlatform.instance = previousPaths);
  for (final width in [390.0, 1280.0]) {
    testWidgets('saved subscription statistics work without a core at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: 'base',
        scriptProps: const ScriptProps(
          currentId: 'script',
          scripts: [
            Script(
              id: 'script',
              label: 'Script',
              content: 'function main(c) { return c; }',
            ),
          ],
        ),
        aggregates: const [
          AggregateProfile(
            id: 'local-pool',
            name: 'Pool',
            profileId: 'generated',
            baseProfileId: 'base',
            memberIds: ['unavailable'],
          ),
        ],
        profiles: const [
          Profile(
            id: 'base',
            label: 'Local subscription',
            autoUpdateDuration: Duration(days: 1),
          ),
          Profile(
            id: 'unavailable',
            label: 'Missing subscription',
            autoUpdateDuration: Duration(days: 1),
          ),
        ],
      );
      await tester.runAsync(() async {
        final file = await globalState.config.profiles.first.getFile();
        await file.writeAsString(
          'proxies: [{name: Example, type: direct}]\nproxy-groups: [{name: Select, type: select, proxies: [Example]}]\nrules: ["MATCH,Select"]\n',
        );
      });
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'HarmonyOS_Sans'),
          localizationsDelegates: const [AppLocalizationDelegate()],
          supportedLocales: const [Locale('en')],
          home: RepaintBoundary(
            key: boundary,
            child: const Scaffold(
              body: AggregateView(aggregateId: 'local-pool'),
            ),
          ),
        ),
      );
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('unavailable')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.text(appLocalizations.aggregateStats(1, 1, 1)),
        findsOneWidget,
      );
      expect(find.text(appLocalizations.aggregateStatsFailed), findsOneWidget);
      expect(find.text(appLocalizations.aggregatePrefix), findsOneWidget);
      expect(find.text(appLocalizations.aggregateMemberScript), findsNothing);
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('UI_REFINEMENT_CAPTURE')) {
        await captureFlutterFrame(
          tester,
          find.byKey(boundary),
          'build/ui_refinement/captures/aggregate-local-stats-${width.toInt()}.png',
        );
      }
    });
  }

  testWidgets('renders aggregate modes and custom switches', (tester) async {
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: const [],
      aggregateMode: AggregateMode.custom,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizationDelegate()],
        supportedLocales: const [Locale('en')],
        home: const Scaffold(body: AggregateView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Merge mode'), findsOneWidget);
    expect(find.text('Node pool'), findsOneWidget);
    expect(find.text('Full merge'), findsNothing);
    expect(find.text('Script timing'), findsNothing);
    expect(
      find.text(appLocalizations.aggregateMergeMemberScripts),
      findsNothing,
    );
    expect(find.text(appLocalizations.aggregateMemberScript), findsNothing);
    expect(find.text('Custom merge'), findsOneWidget);
    expect(
      find.text('Single aggregate group (including current subscription)'),
      findsOneWidget,
    );
  });
}
