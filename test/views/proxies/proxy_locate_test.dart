import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/common.dart';
import 'package:fluxora/views/proxies/list.dart';
import 'package:fluxora/views/proxies/tab.dart';
import '../../support/l10n_acceptance_fonts.dart';
import '../../support/phase_acceptance.dart';
import '../../support/render_capture.dart';
import '../../support/test_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
  });

  const groupName = '代理组';
  const selectedName = '东京 01';
  const query = '香港';

  List<Proxy> visibleNodes() => [
    for (var i = 0; i < 40; i++)
      Proxy(name: '香港 ${i.toString().padLeft(2, '0')}', type: 'VLESS'),
  ];

  Group groupWith(List<Proxy> nodes) =>
      Group(type: GroupType.Selector, name: groupName, all: nodes);

  Future<ProviderContainer> pumpView(
    WidgetTester tester, {
    required bool tabs,
    required List<Group> sourceGroups,
    required List<Group> filteredGroups,
    required String selected,
    ProxiesSortType sortType = ProxiesSortType.none,
    Size size = const Size(720, 700),
    Brightness brightness = Brightness.dark,
    Locale locale = const Locale('zh', 'CN'),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await AppLocalizations.load(locale);
    globalState.config = Config(themeProps: defaultThemeProps);
    globalState.appState = AppState(
      viewSize: size,
      brightness: brightness,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
      groups: sourceGroups,
    );

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupsProvider.overrideWithValue(sourceGroups),
          selectedMapProvider.overrideWithValue({groupName: selected}),
          queryProvider.overrideWithValue(query),
          isMobileViewProvider.overrideWithValue(false),
          if (tabs)
            proxiesTabStateProvider.overrideWithValue(
              ProxiesTabState(
                groups: filteredGroups,
                currentGroupName: groupName,
                proxiesSortType: sortType,
                proxyCardType: ProxyCardType.shrink,
                sortNum: 0,
                columns: 1,
              ),
            )
          else
            proxiesListStateProvider.overrideWithValue(
              ProxiesListState(
                groups: filteredGroups,
                currentUnfoldSet: {groupName},
                proxiesSortType: sortType,
                proxyCardType: ProxyCardType.shrink,
                sortNum: 0,
                columns: 1,
              ),
            ),
        ],
        child: MaterialApp(
          locale: locale,
          supportedLocales: testSupportedLocales,
          localizationsDelegates: testLocalizationsDelegates,
          theme: fluxoraMaterialTheme(
            ThemeData(
              platform: size.width < 1000
                  ? TargetPlatform.android
                  : TargetPlatform.windows,
              fontFamily: l10nAcceptanceFontFamily(locale),
              fontFamilyFallback: l10nAcceptanceFontFallback,
              colorScheme: fluxoraSchemeFromSeed(
                brightness: brightness,
                seed: FluxoraColors.brandSeed,
                variant: DynamicSchemeVariant.tonalSpot,
              ),
            ),
            FluxoraSurfaceStyle.hybrid,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              globalState.theme = CommonTheme.of(context, textScale);
              globalState.measure = Measure.of(context, textScale);
              globalState.appController = AppController(context, ref);
              return RepaintBoundary(
                key: const ValueKey('proxy-locate-capture'),
                child: Scaffold(
                  body: tabs ? const ProxiesTabView() : const ProxiesListView(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    if (tabs) {
      await tester.pump(const Duration(milliseconds: 350));
    }
    return container;
  }

  ScrollableState scrollableFor(WidgetTester tester, bool tabs) {
    final parent = tabs ? find.byType(GridView) : find.byType(CustomScrollView);
    return tester.state<ScrollableState>(
      find
          .descendant(of: parent.first, matching: find.byType(Scrollable))
          .first,
    );
  }

  Future<void> locate(WidgetTester tester, bool tabs) async {
    if (tabs) {
      tester
          .state<ProxiesTabViewState>(find.byType(ProxiesTabView))
          .scrollToGroupSelected();
    } else {
      await tester.tap(find.byTooltip(appLocalizations.locate));
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  for (final tabs in [true, false]) {
    final mode = tabs ? 'tab' : 'list';

    testWidgets('$mode locates a selected node in filtered results', (
      tester,
    ) async {
      final visible = visibleNodes().reversed.toList();
      final container = await pumpView(
        tester,
        tabs: tabs,
        sourceGroups: [groupWith(visible)],
        filteredGroups: [groupWith(visible)],
        selected: '香港 39',
        sortType: ProxiesSortType.name,
      );

      final position = scrollableFor(tester, tabs).position;
      expect(position.maxScrollExtent, greaterThan(0));
      await locate(tester, tabs);

      final expectedOffset = tabs
          ? (16 +
                    getScrollToSelectedOffset(
                      groupName: groupName,
                      proxies: visibleNodes(),
                    )!)
                .clamp(0.0, position.maxScrollExtent)
          : null;
      if (expectedOffset case final offset?) {
        expect(position.pixels, closeTo(offset, 0.01));
      } else {
        expect(position.pixels, greaterThan(0));
        expect(
          find.byKey(ValueKey('$groupName.香港 39')).hitTestable(),
          findsOneWidget,
        );
      }
      expect(container.read(queryProvider), query);
      expect(container.read(selectedMapProvider)[groupName], '香港 39');
      expect(tester.takeException(), isNull);
    });

    testWidgets('$mode keeps position and selection when search hides node', (
      tester,
    ) async {
      final visible = visibleNodes();
      final source = groupWith([
        ...visible,
        const Proxy(name: selectedName, type: 'VLESS'),
      ]);
      await pumpView(
        tester,
        tabs: tabs,
        sourceGroups: [source],
        filteredGroups: [groupWith(visible)],
        selected: selectedName,
      );

      final position = scrollableFor(tester, tabs).position;
      position.jumpTo(320);
      await tester.pump();
      final before = position.pixels;
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold)),
      );

      await locate(tester, tabs);

      expect(position.pixels, before);
      expect(container.read(queryProvider), query);
      expect(container.read(selectedMapProvider)[groupName], selectedName);
      expect(
        find.text(appLocalizations.uiCurrentNodeNotInFilter),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('$mode reports an empty selection without scrolling', (
      tester,
    ) async {
      final visible = visibleNodes();
      await pumpView(
        tester,
        tabs: tabs,
        sourceGroups: [groupWith(visible)],
        filteredGroups: [groupWith(visible)],
        selected: '',
      );

      final position = scrollableFor(tester, tabs).position;
      position.jumpTo(320);
      await tester.pump();
      final before = position.pixels;

      await locate(tester, tabs);

      expect(position.pixels, before);
      expect(find.text(appLocalizations.connectionNoSelection), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$mode reports a removed node without scrolling', (
      tester,
    ) async {
      final visible = visibleNodes();
      await pumpView(
        tester,
        tabs: tabs,
        sourceGroups: [groupWith(visible)],
        filteredGroups: [groupWith(visible)],
        selected: selectedName,
      );

      final position = scrollableFor(tester, tabs).position;
      position.jumpTo(320);
      await tester.pump();
      final before = position.pixels;

      await locate(tester, tabs);

      expect(position.pixels, before);
      expect(
        find.text(appLocalizations.uiCurrentNodeUnavailable),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final tabs in [true, false]) {
    final mode = tabs ? 'tab' : 'list';
    for (final layout in [
      (
        name: '320-fa-large-dark',
        size: const Size(320, 640),
        locale: const Locale('fa'),
        brightness: Brightness.dark,
        textScale: 1.8,
      ),
      (
        name: '390-zh-light',
        size: const Size(390, 844),
        locale: const Locale('zh', 'CN'),
        brightness: Brightness.light,
        textScale: 1.0,
      ),
      (
        name: '1280-en-dark',
        size: const Size(1280, 900),
        locale: const Locale('en'),
        brightness: Brightness.dark,
        textScale: 1.0,
      ),
    ]) {
      testWidgets('$mode filtered-node notice fits ${layout.name}', (
        tester,
      ) async {
        final visible = visibleNodes();
        await pumpView(
          tester,
          tabs: tabs,
          sourceGroups: [
            groupWith([
              ...visible,
              const Proxy(name: selectedName, type: 'VLESS'),
            ]),
          ],
          filteredGroups: [groupWith(visible)],
          selected: selectedName,
          size: layout.size,
          brightness: layout.brightness,
          locale: layout.locale,
          textScale: layout.textScale,
        );

        await locate(tester, tabs);

        expect(
          find.text(appLocalizations.uiCurrentNodeNotInFilter),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        if (Platform.environment['FLUXORA_PHASE_ACCEPTANCE_DIR'] != null) {
          await captureFlutterFrame(
            tester,
            find.byKey(const ValueKey('proxy-locate-capture')),
            'proxy-locate-$mode-${layout.name}.png',
          );
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
