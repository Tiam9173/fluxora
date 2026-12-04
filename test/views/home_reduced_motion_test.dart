import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/home.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';

/// Phase 00.6-F10-C — the mobile page transition must obey reduce motion.
///
/// `_HomePageView` is library-private, so the only public entry is [HomePage].
/// The navigation list and the current page are therefore overridden with two
/// throwaway pages, which keeps the pumped tree small while still running the
/// real page host that production builds.
///
/// Phase 04.3 replaced that host's `AnimatedSwitcher` with [KeptPageView] (the
/// switcher disposed the outgoing page, losing its state). The contract asserted
/// here is unchanged — the transition duration is the `FluxoraMotion.slow` token,
/// and zero under reduced motion — only the widget it is read from moved.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<NavigationItem> items;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  setUp(() {
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
      brightness: Brightness.dark,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
      pageLabel: PageLabel.dashboard,
    );
    items = [
      NavigationItem(
        icon: const Icon(Icons.dashboard),
        label: PageLabel.dashboard,
        builder: (_) => const Text('page-dashboard'),
      ),
      NavigationItem(
        icon: const Icon(Icons.folder),
        label: PageLabel.profiles,
        builder: (_) => const Text('page-profiles'),
      ),
    ];
  });

  Widget seedGlobals(Widget child) {
    return Builder(
      builder: (ctx) {
        globalState.theme = CommonTheme.of(ctx, 1.0);
        globalState.measure = Measure.of(ctx, 1.0);
        return child;
      },
    );
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    required bool reduce,
    FluxoraMotionStyle motionStyle = FluxoraMotionStyle.system,
  }) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: reduce);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          navigationStateProvider.overrideWith(
            (ref) => NavigationState(
              pageLabel: PageLabel.dashboard,
              navigationItems: items,
              viewMode: ViewMode.mobile,
              locale: 'zh_CN',
              currentIndex: 0,
            ),
          ),
          currentNavigationItemsStateProvider.overrideWith(
            (ref) => NavigationItemsState(value: items),
          ),
          isMobileViewProvider.overrideWith((ref) => true),
        ],
        child: MaterialApp(
          theme: ThemeData(
            extensions: [FluxoraMaterial(motionStyle: motionStyle)],
          ),
          home: seedGlobals(const HomePage()),
        ),
      ),
    );
  }

  testWidgets('reduce motion jumps directly to the selected horizontal page', (
    tester,
  ) async {
    await pumpHome(tester, reduce: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(currentPageLabelProvider.notifier).value =
        PageLabel.profiles;
    await tester.pump();
    expect(find.text('page-profiles'), findsOneWidget);
    expect(find.text('page-dashboard'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the off preference disables page transition animation', (
    tester,
  ) async {
    await pumpHome(tester, reduce: false, motionStyle: FluxoraMotionStyle.off);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(currentPageLabelProvider.notifier).value =
        PageLabel.profiles;
    await tester.pump();

    final host = tester.widget<KeptPageView>(find.byType(KeptPageView));
    expect(host.animateIndexChanges, isFalse);
    expect(find.text('page-profiles'), findsOneWidget);
    expect(find.text('page-dashboard'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('default tab changes animate when reduced motion is off', (
    tester,
  ) async {
    await pumpHome(tester, reduce: false);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(currentPageLabelProvider.notifier).value =
        PageLabel.profiles;
    await tester.pump();
    final host = tester.widget<KeptPageView>(find.byType(KeptPageView));
    expect(host.duration, FluxoraMotion.base);
    expect(host.horizontal, isTrue);
    expect(host.animateIndexChanges, isTrue);
    expect(find.text('page-dashboard'), findsOneWidget);
    expect(find.text('page-profiles'), findsOneWidget);
    expect(tester.getTopLeft(find.text('page-profiles')).dx, greaterThan(0));

    await tester.pumpAndSettle();
    expect(find.text('page-dashboard'), findsNothing);
    expect(tester.getTopLeft(find.text('page-profiles')).dx, 0);
  });
}
