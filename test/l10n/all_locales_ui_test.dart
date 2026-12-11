import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/theme.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/models/traffic_reminder.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/services/traffic_reminder.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dns_queries.dart';
import 'package:fluxora/views/other_setting.dart';
import 'package:fluxora/views/quick_control.dart';
import 'package:fluxora/views/traffic_insights/traffic_insights.dart';
import 'package:fluxora/views/traffic_insights/traffic_live_panel.dart';
import 'package:fluxora/views/traffic_insights/traffic_reminder_editor.dart';
import 'package:fluxora/widgets/tab.dart';

import '../support/l10n_acceptance_fonts.dart';
import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';
import '../support/render_capture.dart';
import '../support/traffic_fixture.dart';

const _locales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TC'),
  Locale('ja'),
  Locale('ko'),
  Locale('ru'),
  Locale('fa'),
];
const _captureKey = ValueKey('l10n-capture');

/// Only the DNS transport is replaced. Every field, validation rule, result row,
/// loading/error state and localized string is rendered by DnsQueriesView.
class _Queries extends DnsQueryService {
  @override
  DnsQuerySource get preferredSource => DnsQuerySource.core;
  final replies = <Completer<DnsQueryResult>>[];

  @override
  Future<DnsQueryResult> query(
    String input, {
    DnsRecordType type = DnsRecordType.a,
    DnsQuerySource source = DnsQuerySource.core,
    String? server,
    CancelToken? cancelToken,
  }) {
    final reply = Completer<DnsQueryResult>();
    replies.add(reply);
    return reply.future;
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final output = Platform.environment['FLUXORA_L10N_SCREENSHOTS'];
  if (output == null || output.isEmpty) return;
  if (!canCaptureL10nLocale(
    Localizations.localeOf(tester.element(find.byKey(_captureKey))),
  )) {
    return;
  }
  await captureFlutterFrame(
    tester,
    find.byKey(_captureKey),
    '$output/$name.png',
  );
}

Future<void> _pumpPage(
  WidgetTester tester,
  Widget page, {
  required Locale locale,
  double width = 390,
  Brightness brightness = Brightness.light,
  double scale = 1.3,
  ValueNotifier<Locale>? localeUpdates,
}) async {
  final size = Size(width, 960);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // This chooses only platform UI. No manager/lifecycle widget or service is
  // mounted, and no start, stop, TUN, proxy or node command is invoked.
  System.platformOverride = width < 600 ? 'android' : 'windows';
  globalState.appState = globalState.appState.copyWith(
    viewSize: size,
    brightness: brightness,
  );
  final notifier = localeUpdates ?? ValueNotifier(locale);
  if (localeUpdates == null) addTearDown(notifier.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      child: ValueListenableBuilder<Locale>(
        valueListenable: notifier,
        builder: (context, selectedLocale, _) => MaterialApp(
          navigatorKey: globalState.navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: materialLocale(selectedLocale),
          localizationsDelegates: const [
            FluxoraLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: FluxoraLocalizationDelegate.supportedLocales,
          theme: fluxoraMaterialTheme(
            ThemeData(
              platform: width < 600
                  ? TargetPlatform.android
                  : TargetPlatform.windows,
              fontFamily: l10nAcceptanceFontFamily(selectedLocale),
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
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: RepaintBoundary(key: _captureKey, child: child!),
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.theme = CommonTheme.of(context, scale);
              globalState.measure = Measure.of(context, scale);
              globalState.appController = RecordingAppController(context, ref);
              return Scaffold(body: page);
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectDirection(WidgetTester tester, Finder page, Locale locale) {
  expect(
    Directionality.of(tester.element(page)),
    locale.languageCode == 'fa' ? TextDirection.rtl : TextDirection.ltr,
  );
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

Future<void> _switchLocale(
  WidgetTester tester,
  ValueNotifier<Locale> selected,
  Locale locale,
  Finder page,
  String name,
) async {
  final before = tester.element(page);
  final type = before.widget.runtimeType;
  final previousHook = debugOnRebuildDirtyWidget;
  final newElements = <Element>{};
  var rebuilds = 0;
  debugOnRebuildDirtyWidget = (element, builtOnce) {
    previousHook?.call(element, builtOnce);
    if (element.widget.runtimeType == type) {
      if (identical(element, before)) {
        rebuilds++;
      } else {
        newElements.add(element);
      }
    }
  };
  final stopwatch = Stopwatch()..start();
  late final int pumps;
  try {
    selected.value = locale;
    pumps = await tester.pumpAndSettle();
  } finally {
    stopwatch.stop();
    debugOnRebuildDirtyWidget = previousHook;
  }
  expect(tester.element(page), same(before));
  expect(newElements, isEmpty, reason: '$name remounted during locale change');
  // Debug widget-test wall time includes layout/paint and test overhead. It is
  // evidence for this harness, never a device FPS or release timing claim.
  debugPrint(
    'L10N_SWITCH_METRIC ${jsonEncode({'page': name, 'from': 'en', 'to': locale.toString(), 'elapsedMicroseconds': stopwatch.elapsedMicroseconds, 'settlePumps': pumps, 'newElements': newElements.length, 'rebuilds': rebuilds, 'sameElement': true})}',
  );
}

Widget _notification() => const SingleChildScrollView(
  padding: EdgeInsets.all(12),
  child: NotificationContentSection(),
);

Widget _quickPanel() => Center(
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: QuickControlPanel(onClose: () {}, onNavigate: (_) {}),
    ),
  ),
);

void main() {
  PhaseAcceptanceBinding();
  setUpAll(() async {
    await initializePhaseAcceptance();
    await initializeL10nAcceptanceFonts();
    await preferences.sharedPreferencesCompleter.future;
  });
  setUp(resetPhaseAcceptance);
  tearDown(() => System.platformOverride = null);

  testWidgets('traffic timeline wraps wide RTL labels', (tester) async {
    await _pumpPage(
      tester,
      Builder(
        builder: (context) => Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(
              context,
            ).textTheme.apply(fontFamily: 'Ahem', fontFamilyFallback: const []),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: TrafficRateChart(
              samples: const [],
              now: DateTime(2026, 12, 10),
              upload: true,
              download: true,
              upColor: Colors.teal,
              downColor: Colors.purple,
              emptyLabel: '',
            ),
          ),
        ),
      ),
      locale: const Locale('fa'),
      width: 320,
      scale: 1.6,
    );
    expect(find.text(appLocalizations.uiSAgo), findsOneWidget);
    expect(find.text(appLocalizations.uiNow), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  for (final locale in _locales) {
    final localeName = locale.toString();
    for (final width in [320.0, 390.0, 800.0, 1280.0]) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.3, 1.6]) {
          final variant =
              '${localeName}_${width.toInt()}_${brightness.name}_$scale';

          testWidgets('notification $variant', (tester) async {
            await _pumpPage(
              tester,
              _notification(),
              locale: locale,
              width: width,
              brightness: brightness,
              scale: scale,
            );
            expect(
              find.text(appLocalizations.uiShowSubscriptionInNotification),
              findsOneWidget,
            );
            expect(
              find.text(appLocalizations.uiShowSelectedNodeInNotification),
              findsOneWidget,
            );
            _expectDirection(
              tester,
              find.byType(NotificationContentSection),
              locale,
            );
            await _capture(tester, 'notification_$variant');
            expect(tester.takeException(), isNull);
            await _unmount(tester);
          });

          testWidgets('dns result $variant', (tester) async {
            final service = _Queries();
            await _pumpPage(
              tester,
              DnsQueriesView(initialName: 'example.test', service: service),
              locale: locale,
              width: width,
              brightness: brightness,
              scale: scale,
            );
            expect(service.replies, isEmpty);
            _expectDirection(tester, find.byType(DnsQueriesView), locale);
            final query = find.byKey(const ValueKey('dns-query'));
            await tester.ensureVisible(query);
            await tester.pumpAndSettle();
            await tester.tap(query);
            await tester.pump();
            expect(service.replies, hasLength(1));
            service.replies.single.complete(
              const DnsQueryResult(
                name: 'example.test',
                type: DnsRecordType.a,
                rcode: 0,
                durationMs: 35,
                answers: [
                  DnsResourceRecord(
                    name: 'example.test.',
                    type: 1,
                    ttl: 3600,
                    data: '192.0.2.42',
                  ),
                ],
              ),
            );
            await tester.pumpAndSettle();
            await tester.scrollUntilVisible(
              find.text('192.0.2.42'),
              180,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            expect(find.text(appLocalizations.uiIPv4Address), findsWidgets);
            await _capture(tester, 'dns_result_$variant');
            expect(tester.takeException(), isNull);
            await _unmount(tester);
          });

          testWidgets('traffic populated $variant', (tester) async {
            final repo = FixtureTrafficRepository();
            await _pumpPage(
              tester,
              TrafficInsightsView(repository: repo),
              locale: locale,
              width: width,
              brightness: brightness,
              scale: scale,
            );
            _expectDirection(tester, find.byType(TrafficInsightsView), locale);
            expect(repo.reads, greaterThan(0));
            expect(repo.actions, isEmpty);
            expect(
              find.byKey(const ValueKey('traffic-scroll')),
              findsOneWidget,
            );
            await _capture(tester, 'traffic_populated_$variant');
            expect(tester.takeException(), isNull);
            await _unmount(tester);
          });

          testWidgets('quick settings $variant', (tester) async {
            await _pumpPage(
              tester,
              QuickControlSettings(onShowControl: () {}),
              locale: locale,
              width: width,
              brightness: brightness,
              scale: scale,
            );
            _expectDirection(tester, find.byType(QuickControlSettings), locale);
            expect(
              find.text(appLocalizations.quickControlShowMode),
              findsOneWidget,
            );
            await _capture(tester, 'quick_settings_$variant');
            expect(tester.takeException(), isNull);
            await _unmount(tester);
          });

          testWidgets('quick panel disabled $variant', (tester) async {
            await _pumpPage(
              tester,
              _quickPanel(),
              locale: locale,
              width: width,
              brightness: brightness,
              scale: scale,
            );
            _expectDirection(tester, find.byType(QuickControlPanel), locale);
            final power = tester.widget<FilledButton>(
              find.byKey(const ValueKey('quick-control-power')),
            );
            expect(power.onPressed, isNull);
            await _capture(tester, 'quick_panel_disabled_$variant');
            expect(tester.takeException(), isNull);
            await _unmount(tester);
          });
        }
      }
    }

    testWidgets('dns loading and failure $localeName', (tester) async {
      final service = _Queries();
      await _pumpPage(
        tester,
        DnsQueriesView(initialName: 'example.test', service: service),
        locale: locale,
        width: 320,
        brightness: Brightness.dark,
        scale: 1.6,
      );
      final query = find.byKey(const ValueKey('dns-query'));
      await tester.ensureVisible(query);
      await tester.pumpAndSettle();
      await tester.tap(query);
      await tester.pump();
      await _capture(tester, 'dns_loading_${localeName}_320_dark_1.6');
      service.replies.single.completeError(
        const DnsQueryException(DnsQueryFailure.coreNotReady),
      );
      await tester.pumpAndSettle();
      final failure = find.text(
        appLocalizations.uiTheCoreIsUnavailableLookUpIPv4IPv6,
      );
      await tester.scrollUntilVisible(
        failure,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await _capture(tester, 'dns_failure_${localeName}_320_dark_1.6');
      expect(service.replies, hasLength(1));
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });

    testWidgets('traffic empty offline $localeName', (tester) async {
      final repo = FixtureTrafficRepository(empty: true, online: false);
      await _pumpPage(
        tester,
        TrafficInsightsView(repository: repo),
        locale: locale,
        width: 320,
        brightness: Brightness.dark,
        scale: 1.6,
      );
      expect(repo.actions, isEmpty);
      await _capture(
        tester,
        'traffic_empty_offline_${localeName}_320_dark_1.6',
      );
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });

    testWidgets('traffic history and footer $localeName', (tester) async {
      final repo = FixtureTrafficRepository();
      await _pumpPage(
        tester,
        TrafficInsightsView(repository: repo),
        locale: locale,
        width: 320,
        scale: 1.6,
      );
      await tester.ensureVisible(
        find.text(appLocalizations.connectionDuration),
      );
      await tester.pumpAndSettle();
      await _capture(tester, 'traffic_live_footer_${localeName}_320_light_1.6');
      expect(tester.takeException(), isNull);

      final verticalScroll = find
          .descendant(
            of: find.byKey(const ValueKey('traffic-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      for (final period in [...TrafficPeriod.values, TrafficPeriod.today]) {
        final control = find.byKey(ValueKey('period-${period.name}'));
        // Sliver content outside the viewport is lazily unmounted. Scroll
        // vertically to rebuild the control, then reveal its horizontal item.
        await tester.scrollUntilVisible(
          control,
          -300,
          scrollable: verticalScroll,
        );
        await tester.ensureVisible(control);
        await tester.pumpAndSettle();
        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<CommonTabBar<TrafficPeriod>>(
                find.byType(CommonTabBar<TrafficPeriod>),
              )
              .groupValue,
          period,
        );
        expect(tester.takeException(), isNull);
        await _capture(
          tester,
          'traffic_period_${period.name}_${localeName}_320_light_1.6',
        );
      }
      await _capture(tester, 'traffic_history_${localeName}_320_light_1.6');
      final ranking = find.byKey(const ValueKey('traffic-ranking'));
      await tester.scrollUntilVisible(ranking, 200, scrollable: verticalScroll);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.uiAppRanking), findsOneWidget);
      await _capture(tester, 'traffic_ranking_${localeName}_320_light_1.6');
      expect(repo.actions, isEmpty);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });

    testWidgets('open pages switch locale without remount $localeName', (
      tester,
    ) async {
      final selected = ValueNotifier(const Locale('en'));
      addTearDown(selected.dispose);
      final service = _Queries();
      final repo = FixtureTrafficRepository();
      for (final (page, pageType, label) in <(Widget, Type, String Function())>[
        (
          _notification(),
          NotificationContentSection,
          () => appLocalizations.uiShowSubscriptionInNotification,
        ),
        (
          DnsQueriesView(initialName: 'example.test', service: service),
          DnsQueriesView,
          () => appLocalizations.uiQuery,
        ),
        (
          QuickControlSettings(onShowControl: () {}),
          QuickControlSettings,
          () => appLocalizations.quickControlShowMode,
        ),
        (_quickPanel(), QuickControlPanel, () => appLocalizations.mode),
        (
          TrafficInsightsView(repository: repo),
          TrafficInsightsView,
          () => appLocalizations.trafficUsage,
        ),
      ]) {
        selected.value = const Locale('en');
        await _pumpPage(
          tester,
          page,
          locale: const Locale('en'),
          width: 390,
          scale: 1.6,
          localeUpdates: selected,
        );
        expect(find.text(label()), findsWidgets);
        await _switchLocale(
          tester,
          selected,
          locale,
          find.byType(pageType),
          '$pageType',
        );
        expect(find.text(label()), findsWidgets);
        _expectDirection(tester, find.byType(pageType), locale);
        await _capture(tester, 'switch_${pageType}_$localeName');
        expect(tester.takeException(), isNull);
        await _unmount(tester);
      }
      expect(service.replies, isEmpty);
      expect(repo.actions, isEmpty);
    });

    testWidgets('open reminder dialog switches locale $localeName', (
      tester,
    ) async {
      final selected = ValueNotifier(const Locale('en'));
      addTearDown(selected.dispose);
      await _pumpPage(
        tester,
        _notification(),
        locale: const Locale('en'),
        width: 390,
        scale: 1.6,
        localeUpdates: selected,
      );
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(NotificationContentSection)),
          builder: (_) => TrafficReminderEditor(
            initial: const TrafficReminderSettings(),
            store: TrafficReminderStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = tester.state(find.byType(TrafficReminderEditor));
      await _switchLocale(
        tester,
        selected,
        locale,
        find.byType(TrafficReminderEditor),
        'TrafficReminderEditor',
      );
      expect(tester.state(find.byType(TrafficReminderEditor)), same(before));
      expect(find.text(appLocalizations.uiProxyUsageReminder), findsOneWidget);
      _expectDirection(tester, find.byType(TrafficReminderEditor), locale);
      await _capture(tester, 'switch_reminder_dialog_$localeName');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(appLocalizations.nodeDetailCancel));
      await tester.pumpAndSettle();
      await _unmount(tester);
    });

    testWidgets('open stop dialog switches locale $localeName', (tester) async {
      final selected = ValueNotifier(const Locale('en'));
      addTearDown(selected.dispose);
      await _pumpPage(
        tester,
        _notification(),
        locale: const Locale('en'),
        width: 320,
        scale: 1.6,
        localeUpdates: selected,
      );
      final result = confirmQuickControlStop(
        tester.element(find.byType(NotificationContentSection)),
      );
      await tester.pumpAndSettle();
      await _switchLocale(
        tester,
        selected,
        locale,
        find.byType(AlertDialog),
        'QuickControlStopDialog',
      );
      await _capture(tester, 'switch_stop_dialog_$localeName');
      expect(
        find.text(appLocalizations.quickControlStopQuestion),
        findsOneWidget,
      );
      expect(find.text(appLocalizations.cancel), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(AlertDialog))).pop(false);
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      await _unmount(tester);
    });
  }
}
