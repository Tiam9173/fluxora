import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/dashboard/widgets/profile_config.dart';
import 'package:fluxora/views/dashboard/widgets/start_button.dart';
import 'package:fluxora/views/profiles/profiles.dart';
import 'package:fluxora/views/profiles/edit_profile.dart';
import 'package:fluxora/views/proxies/card.dart';
import 'package:fluxora/views/proxies/common.dart';
import 'package:fluxora/views/proxies/list.dart';
import 'package:fluxora/views/proxies/proxies.dart';
import 'package:fluxora/widgets/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';

const _longProfile = '跨地区日常网络配置 · 超长订阅名称与可识别的完整后缀';
const _longNode = '测试线路 · 超长节点名称 · 东京网络出口 · Standard-01';
const _groupName = '日常代理选择';
const _testUrl = 'https://latency.example.test/check';

const _profile = Profile(
  id: 'phase16-primary',
  label: _longProfile,
  url: 'https://subscription.example.test/config',
  portalUrl: 'https://portal.example.test',
  currentGroupName: _groupName,
  selectedMap: {_groupName: _longNode},
  unfoldSet: {_groupName},
  autoUpdateDuration: Duration(days: 1),
);

class _PrimaryController extends RecordingAppController {
  _PrimaryController(super.context, super.ref) : _testRef = ref;

  final WidgetRef _testRef;
  int retries = 0;
  int sorts = 0;
  final updatedProfiles = <Profile>[];

  @override
  Future<void> selectProfile(String profileId) async {
    _testRef.read(currentProfileIdProvider.notifier).value = profileId;
  }

  @override
  void refreshConnectionCheck({bool immediate = false}) => retries++;

  @override
  Future<void> updateProfile(Profile profile, {bool validate = true}) async {
    updatedProfiles.add(profile);
    setProfile(profile.copyWith(isUpdating: false));
  }

  @override
  List<Proxy> getSortProxies({
    required List<Proxy> proxies,
    required ProxiesSortType sortType,
    String? testUrl,
    bool delayDescending = false,
  }) {
    sorts++;
    return super.getSortProxies(
      proxies: proxies,
      sortType: sortType,
      testUrl: testUrl,
      delayDescending: delayDescending,
    );
  }
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(() {
    resetPhaseAcceptance();
    globalState.config = globalState.config.copyWith(
      profiles: [_profile],
      currentProfileId: _profile.id,
      proxiesStyle: const ProxiesStyle(type: ProxiesType.list),
      appSetting: const AppSettingProps(testUrl: _testUrl),
    );
  });

  Future<({ProviderContainer container, _PrimaryController controller})> pump(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    double scale = 1.4,
    bool isInit = true,
  }) async {
    late ProviderContainer container;
    _PrimaryController? controller;
    await pumpPhasePage(
      tester,
      ProviderScope(
        overrides: [
          startButtonSelectorStateProvider.overrideWith(
            (ref) => StartButtonSelectorState(isInit: isInit, hasProfile: true),
          ),
          desktopLocalProxyOnlyProvider.overrideWith((ref) => false),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            controller ??= _PrimaryController(context, ref);
            globalState.appController = controller!;
            return page;
          },
        ),
      ),
      size: size,
      brightness: brightness,
      scale: scale,
    );
    return (container: container, controller: controller!);
  }

  for (final (width, brightness) in const [
    (280.0, Brightness.dark),
    (320.0, Brightness.light),
    (390.0, Brightness.dark),
    (700.0, Brightness.light),
    (1100.0, Brightness.dark),
  ]) {
    testWidgets('profile long name and portal remain usable at $width', (
      tester,
    ) async {
      await pump(
        tester,
        const ProfilesView(),
        size: Size(width, 844),
        brightness: brightness,
      );
      final title = find.byTooltip(_longProfile);
      expect(title, findsOneWidget);
      expect(title.hitTestable(), findsOneWidget);
      final titleText = tester.widget<EmojiText>(
        find.descendant(of: title, matching: find.byType(EmojiText)),
      );
      expect(titleText.maxLines, 1);
      expect(find.text(appLocalizations.selected), findsNothing);
      expect(find.text(appLocalizations.noUsageData), findsOneWidget);
      final portal = find.byTooltip(appLocalizations.openSubscriptionWebsite);
      expect(portal, findsOneWidget);
      expect(tester.getSize(portal), const Size(48, 48));
      expect(tester.takeException(), isNull);
      await capturePhasePage(
        tester,
        'phase16-profiles-${width.toInt()}-${brightness.name}',
      );
    });

    testWidgets('connection failure retains retry and long node at $width', (
      tester,
    ) async {
      globalState.appState = globalState.appState.copyWith(
        runTime: 42000,
        groups: const [
          Group(
            name: _groupName,
            type: GroupType.Selector,
            now: _longNode,
            all: [Proxy(name: _longNode, type: 'VLESS')],
          ),
        ],
      );
      final binding = await pump(
        tester,
        const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StartButton(),
              SizedBox(height: 16),
              SizedBox(height: 240, child: ProfileConfigCard()),
            ],
          ),
        ),
        size: Size(width, 844),
        brightness: brightness,
      );
      binding.container
          .read(connectionProbeChainProvider.notifier)
          .state = const [_longNode, _groupName];
      binding.container.read(connectionCheckProvider.notifier).state =
          ConnectionCheck.limited;
      await tester.pump();
      // The compact card shows status; recovery lives in connection details.
      expect(find.text(appLocalizations.connectionLimited), findsOneWidget);
      expect(find.text(appLocalizations.healthHealthy), findsNothing);
      expect(find.byTooltip(_longNode), findsOneWidget);
      expect(find.byTooltip(_longProfile), findsOneWidget);
      expect(find.byKey(const ValueKey('connection-retry')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('connection-details')));
      await tester.pumpAndSettle();
      final retry = find.byKey(const ValueKey('details-recheck'));
      await tester.ensureVisible(retry);
      expect(retry.hitTestable(), findsOneWidget);
      expect(tester.getSize(retry).width, greaterThanOrEqualTo(48));
      await tester.tap(retry);
      await tester.pump();
      expect(binding.controller.retries, 1);
      expect(tester.takeException(), isNull);
      await capturePhasePage(
        tester,
        'phase16-dashboard-error-${width.toInt()}-${brightness.name}',
      );
    });
  }

  testWidgets('profile cards retain usage and align when metadata is missing', (
    tester,
  ) async {
    const withoutUsage = Profile(
      id: 'profile-no-usage',
      label: '暂不可用量订阅',
      url: 'https://subscription.example.test/no-usage',
      autoUpdateDuration: Duration(days: 1),
    );
    const withUsage = Profile(
      id: 'profile-with-usage',
      label: '正常用量订阅',
      url: 'https://subscription.example.test/with-usage',
      autoUpdateDuration: Duration(days: 1),
      subscriptionInfo: SubscriptionInfo(download: 512, total: 4096),
    );
    globalState.config = globalState.config.copyWith(
      profiles: [withoutUsage, withUsage],
      currentProfileId: withoutUsage.id,
    );

    await pump(
      tester,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final profile in const [withoutUsage, withUsage])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProfileItem(
                profile: profile,
                groupValue: withoutUsage.id,
                onChanged: (_) {},
              ),
            ),
        ],
      ),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();

    expect(find.text(appLocalizations.noUsageData), findsOneWidget);
    final expectedUsage =
        '${TrafficValue(value: 512).show} / ${TrafficValue(value: 4096).show}';
    expect(find.text(expectedUsage), findsOneWidget);
    final cards = find.byType(ProfileItem);
    final noUsageHeight = tester.getSize(cards.at(0)).height;
    final usageHeight = tester.getSize(cards.at(1)).height;
    expect(noUsageHeight, greaterThanOrEqualTo(136));
    expect(usageHeight, noUsageHeight);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'subscription-cards-usage');
  });

  testWidgets('compact dashboard subscription card still shows usage', (
    tester,
  ) async {
    const profile = Profile(
      id: 'compact-profile',
      label: '移动办公订阅',
      url: 'https://subscription.example.test/compact',
      autoUpdateDuration: Duration(days: 1),
      subscriptionInfo: SubscriptionInfo(download: 512, total: 4096),
    );
    globalState.config = globalState.config.copyWith(
      profiles: [profile],
      currentProfileId: profile.id,
    );

    await pump(
      tester,
      const SizedBox(width: 360, height: 120, child: ProfileConfigCard()),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();

    final used = TrafficValue(value: 512);
    final total = TrafficValue(value: 4096);
    final expectedSummary = used.showUnit == total.showUnit
        ? '${used.trafficValueShow.value.fixed(decimals: 1)} / '
              '${total.shortShow}'
        : '${used.shortShow} / ${total.shortShow}';
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == expectedSummary,
      ),
      findsOneWidget,
    );
    expect(find.text(appLocalizations.noUsageData), findsNothing);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'subscription-dashboard-compact');
  });

  for (final width in [280.0, 390.0, 1100.0]) {
    testWidgets('dashboard aggregate names remain readable at $width', (
      tester,
    ) async {
      const base = Profile(
        id: 'dashboard-base',
        label: '日常订阅',
        autoUpdateDuration: Duration(days: 1),
      );
      const member = Profile(
        id: 'dashboard-member',
        label: '工作专线与备用设备使用的长名称订阅',
        autoUpdateDuration: Duration(days: 1),
      );
      const aggregate = Profile(
        id: 'dashboard-aggregate',
        label: '聚合订阅',
        autoUpdateDuration: Duration(days: 1),
      );
      globalState.config = globalState.config.copyWith(
        profiles: [member, base, aggregate],
        currentProfileId: aggregate.id,
        aggregates: const [
          AggregateProfile(
            id: 'dashboard-work',
            name: '聚合订阅',
            profileId: 'dashboard-aggregate',
            baseProfileId: 'dashboard-base',
            memberIds: ['dashboard-member', 'dashboard-base', 'missing'],
          ),
        ],
      );
      final binding = await pump(
        tester,
        Directionality(
          textDirection: width == 280 ? TextDirection.rtl : TextDirection.ltr,
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 460,
                height: 240,
                child: ProfileConfigCard(),
              ),
            ),
          ),
        ),
        size: Size(width, 844),
        brightness: width == 280 ? Brightness.dark : Brightness.light,
        scale: width == 280 ? 1.7 : 1,
      );
      await tester.pumpAndSettle();
      final summary =
          '${appLocalizations.aggregateMembers} · ${base.label} · '
          '${member.label} · ${appLocalizations.aggregateSourceMissing}';
      expect(find.text(summary), findsOneWidget);
      expect(find.byTooltip(summary), findsOneWidget);
      expect(tester.widget<Text>(find.text(summary)).maxLines, 2);
      expect(
        find.text('${appLocalizations.aggregateMembers} · 3'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await capturePhasePage(
        tester,
        'dashboard-aggregate-names-${width.toInt()}',
      );
      if (width == 390) {
        await tester.longPress(find.text(summary));
        await tester.pumpAndSettle();
        expect(find.text(summary), findsNWidgets(2));
        await capturePhasePage(tester, 'dashboard-aggregate-names-tooltip');
        Tooltip.dismissAllToolTips();
        await tester.pumpAndSettle();
      }

      binding.container
          .read(profilesProvider.notifier)
          .updateProfile(
            member.id,
            (profile) => profile.copyWith(label: '已改名'),
          );
      await tester.pumpAndSettle();
      final renamedSummary = summary.replaceFirst(member.label!, '已改名');
      expect(find.text(renamedSummary), findsOneWidget);
      expect(find.text(summary), findsNothing);
      await tester.tap(find.byKey(const ValueKey('profile-stack-switch')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(
            const ValueKey('profile-stack-select-dashboard-aggregate'),
          ),
          matching: find.text(renamedSummary),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'hidden aggregate sources remain available in an expandable group',
    (tester) async {
      const base = Profile(
        id: 'aggregate-source-base',
        label: '基础订阅',
        url: 'https://subscription.example.test/base',
        autoUpdateDuration: Duration(days: 1),
      );
      const member = Profile(
        id: 'aggregate-source-member',
        label: '额外订阅',
        url: 'https://subscription.example.test/member',
        autoUpdateDuration: Duration(days: 1),
      );
      const generated = Profile(
        id: 'aggregate-profile',
        label: '办公聚合',
        autoUpdateDuration: Duration(days: 1),
      );
      globalState.config = globalState.config.copyWith(
        profiles: [base, member, generated],
        currentProfileId: generated.id,
        aggregates: const [
          AggregateProfile(
            id: 'aggregate-work',
            name: '办公聚合',
            profileId: 'aggregate-profile',
            baseProfileId: 'aggregate-source-base',
            memberIds: ['aggregate-source-member'],
            hideSourceProfiles: true,
          ),
        ],
      );

      final binding = await pump(tester, const ProfilesView(), scale: 1);
      expect(find.text(base.label!), findsNothing);
      expect(find.text(member.label!), findsNothing);
      expect(find.text(generated.label!), findsOneWidget);
      await capturePhasePage(tester, 'aggregate-source-group-collapsed');

      final expand = find.byTooltip(appLocalizations.aggregateExpandSources);
      expect(expand, findsOneWidget);
      await tester.tap(expand);
      await tester.pumpAndSettle();

      expect(find.text(base.label!), findsOneWidget);
      expect(find.text(member.label!), findsOneWidget);
      expect(
        find.byTooltip(appLocalizations.aggregateCollapseSources),
        findsOneWidget,
      );
      await capturePhasePage(tester, 'aggregate-source-group-expanded');
      expect(tester.takeException(), isNull);

      final memberCard = find.byKey(
        const ValueKey('aggregate-work-source-aggregate-source-member'),
      );
      await tester.tap(memberCard);
      await tester.pumpAndSettle();
      expect(binding.container.read(currentProfileIdProvider), member.id);
      expect(globalState.config.currentAggregate, isNull);
      expect(find.text(member.label!), findsOneWidget);
      expect(
        find.byTooltip(appLocalizations.aggregateCollapseSources),
        findsOneWidget,
      );
      await tester.tap(
        find.byTooltip(appLocalizations.aggregateCollapseSources),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          const ValueKey('aggregate-work-source-aggregate-source-base'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey('aggregate-work-source-aggregate-source-member'),
        ),
        findsOneWidget,
      );
      expect(
        find.byTooltip(appLocalizations.aggregateExpandSources),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip(appLocalizations.aggregateExpandSources));
      await tester.pumpAndSettle();

      final memberMenu = find.descendant(
        of: memberCard,
        matching: find.byTooltip(appLocalizations.more),
      );
      expect(memberMenu, findsOneWidget);
      await tester.tap(memberMenu);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.profileManageNodes), findsOneWidget);
      expect(find.text(appLocalizations.edit), findsOneWidget);
      expect(find.text(appLocalizations.sync), findsOneWidget);
      expect(find.text(appLocalizations.profileChainProxies), findsOneWidget);
      expect(find.text(appLocalizations.override), findsOneWidget);
      expect(find.text(appLocalizations.delete), findsOneWidget);
      await tester.tap(find.text(appLocalizations.sync));
      await tester.pumpAndSettle();
      expect(binding.controller.updatedProfiles.single.id, member.id);
      expect(binding.container.read(currentProfileIdProvider), member.id);
      expect(memberCard, findsOneWidget);

      await tester.tap(memberMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text(appLocalizations.edit));
      await tester.pumpAndSettle();
      final edit = tester.widget<EditProfileView>(find.byType(EditProfileView));
      expect(edit.profile.id, member.id);
      expect(edit.profile.url, member.url);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('hidden aggregate sources fit the desktop grid', (tester) async {
    System.platformOverride = 'windows';
    addTearDown(() => System.platformOverride = null);
    const base = Profile(
      id: 'desktop-source-base',
      label: 'Desktop base',
      autoUpdateDuration: Duration(days: 1),
    );
    const member = Profile(
      id: 'desktop-source-member',
      label: 'Desktop member',
      autoUpdateDuration: Duration(days: 1),
    );
    const generated = Profile(
      id: 'desktop-aggregate',
      label: 'Desktop aggregate',
      autoUpdateDuration: Duration(days: 1),
    );
    const standalone = Profile(
      id: 'desktop-standalone',
      label: 'Standalone subscription',
      autoUpdateDuration: Duration(days: 1),
    );
    globalState.config = globalState.config.copyWith(
      profiles: [base, member, generated, standalone],
      currentProfileId: generated.id,
      aggregates: const [
        AggregateProfile(
          id: 'desktop-work',
          name: 'Desktop aggregate',
          profileId: 'desktop-aggregate',
          baseProfileId: 'desktop-source-base',
          memberIds: ['desktop-source-member'],
          hideSourceProfiles: true,
        ),
      ],
    );

    await pump(
      tester,
      const ProfilesView(),
      size: const Size(1100, 760),
      scale: 1,
    );
    expect(find.text(base.label!), findsNothing);
    expect(find.text(standalone.label!), findsOneWidget);
    final expand = find.byTooltip(appLocalizations.aggregateExpandSources);
    expect(expand, findsOneWidget);
    await capturePhasePage(tester, 'aggregate-source-desktop-collapsed');
    await tester.tap(expand);
    await tester.pumpAndSettle();
    expect(find.text(base.label!), findsOneWidget);
    expect(find.text(member.label!), findsOneWidget);
    await capturePhasePage(tester, 'aggregate-source-desktop-expanded');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'queued profile keeps the confirmed selection and reduced motion',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final pending = _profile.copyWith(
          id: 'pending-profile',
          label: '等待切换的配置',
        );
        await pump(
          tester,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ProfileItem(
              profile: pending,
              groupValue: _profile.id,
              isPending: true,
              onChanged: (_) {},
            ),
          ),
          size: const Size(280, 560),
        );
        expect(find.bySemanticsLabel('等待应用配置'), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capturePhasePage(tester, 'phase16-profile-pending-280');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('profile update exposes progress without repeated motion', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await pump(
        tester,
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ProfileItem(
            profile: _profile.copyWith(isUpdating: true),
            groupValue: _profile.id,
            onChanged: (_) {},
          ),
        ),
        size: const Size(320, 560),
      );
      expect(find.bySemanticsLabel('正在更新'), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'phase16-profile-updating-320');
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('initialization does not trust a previous healthy probe', (
    tester,
  ) async {
    globalState.appState = globalState.appState.copyWith(runTime: 42000);
    final binding = await pump(
      tester,
      const Padding(padding: EdgeInsets.all(16), child: StartButton()),
      isInit: false,
      size: const Size(280, 560),
    );
    binding.container.read(connectionCheckProvider.notifier).state =
        ConnectionCheck.reachable;
    await tester.pump();
    expect(find.text(appLocalizations.init), findsOneWidget);
    expect(find.text(appLocalizations.healthHealthy), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'proxy selection only claims Core confirmation with live readback',
    (tester) async {
      const group = Group(
        name: _groupName,
        type: GroupType.Selector,
        testUrl: _testUrl,
        now: _longNode,
        all: [Proxy(name: _longNode, type: 'vless')],
      );
      globalState.appState = globalState.appState.copyWith(groups: [group]);
      final binding = await pump(
        tester,
        Builder(
          builder: (context) => Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: getItemHeight(ProxyCardType.shrink),
                child: const ProxyCard(
                  groupName: _groupName,
                  testUrl: _testUrl,
                  proxy: Proxy(name: _longNode, type: 'vless'),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.shrink,
                ),
              ),
            ),
          ),
        ),
        size: const Size(280, 560),
      );
      expect(find.byTooltip('已选择 · Core 已确认'), findsNothing);
      expect(find.byTooltip('已选择 · 尚未由运行中的 Core 确认'), findsOneWidget);
      final testButton = find.byTooltip(appLocalizations.startTest);
      expect(testButton.hitTestable(), findsOneWidget);
      expect(tester.getSize(testButton).width, 28);

      binding.container.read(runTimeProvider.notifier).value = 42000;
      await tester.pump();
      expect(find.byTooltip('已选择 · Core 已确认'), findsOneWidget);
      binding.container.read(groupsProvider.notifier).value = [
        group.copyWith(now: '另一个已读回的节点'),
      ];
      await tester.pump();
      expect(find.byTooltip('已选择 · Core 已确认'), findsNothing);
      binding.container.read(groupsProvider.notifier).value = [group];
      binding.container.read(isRestartingCoreProvider.notifier).state = true;
      await tester.pump();
      expect(find.byTooltip('已选择 · Core 已确认'), findsNothing);

      binding.controller.setDelay(
        const Delay(url: _testUrl, name: _longNode, value: 0),
      );
      expect(
        binding.container.read(
          getDelayProvider(proxyName: _longNode, testUrl: _testUrl),
        ),
        0,
      );
      await tester.pump();
      expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      binding.controller.setDelay(
        const Delay(url: _testUrl, name: _longNode, value: -1),
      );
      await tester.pump();
      final retry = find.byTooltip(appLocalizations.retry);
      expect(retry, findsOneWidget);
      expect(retry.hitTestable(), findsOneWidget);
      expect(
        tester.getSize(retry).height,
        lessThanOrEqualTo(globalState.measure.labelSmallHeight + 8),
      );
      expect(tester.takeException(), isNull);
      await capturePhasePage(tester, 'phase16-proxy-timeout-280');
    },
  );

  testWidgets('500 proxies stay lazy and a delay update reuses name ordering', (
    tester,
  ) async {
    final proxies = [
      for (var i = 0; i < 500; i++)
        Proxy(name: '测试节点-${i.toString().padLeft(3, '0')}', type: 'vless'),
    ];
    globalState.config = globalState.config.copyWith(
      proxiesStyle: const ProxiesStyle(
        type: ProxiesType.list,
        sortType: ProxiesSortType.name,
      ),
    );
    globalState.appState = globalState.appState.copyWith(
      groups: [
        Group(
          name: _groupName,
          type: GroupType.Selector,
          all: proxies,
          testUrl: _testUrl,
        ),
      ],
    );
    final binding = await pump(tester, const ProxiesListView());
    final built = find.byType(ProxyCard).evaluate().length;
    final initialSorts = binding.controller.sorts;
    expect(built, greaterThan(0));
    expect(built, lessThan(40));
    expect(initialSorts, greaterThan(0));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump();
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    final offset = scrollable.position.pixels;
    binding.controller.setDelay(
      Delay(url: _testUrl, name: proxies.first.name, value: 42),
    );
    expect(
      binding.container.read(
        getDelayProvider(proxyName: proxies.first.name, testUrl: _testUrl),
      ),
      42,
    );
    await tester.pump();
    expect(binding.controller.sorts, initialSorts);
    expect(scrollable.position.pixels, offset);
    expect(tester.takeException(), isNull);
    debugPrint(
      'Phase16 proxy fixture: 500 nodes, $built cards built initially, '
      '$initialSorts sort calls, no sort or offset change after a probe.',
    );
    await capturePhasePage(tester, 'phase16-proxies-lazy-list-390');
  });

  testWidgets('applying proxy configuration exposes a static busy state', (
    tester,
  ) async {
    final binding = await pump(
      tester,
      const ProxiesView(),
      size: const Size(280, 560),
    );
    binding.container.read(isRestartingCoreProvider.notifier).state = true;
    await tester.pump();
    expect(find.text('正在应用配置'), findsOneWidget);
    expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.takeException(), isNull);
    await capturePhasePage(tester, 'phase16-proxies-applying-280');
  });
}
