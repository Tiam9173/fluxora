import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/pages/media_unlock.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';

import '../support/phase_acceptance.dart';

class _Controls extends StatefulWidget {
  const _Controls();

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  final form = GlobalKey<FormState>();
  bool failed = false;
  int tab = 0;

  @override
  Widget build(BuildContext context) => GlassCanvas(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const InfoHeader(
              info: Info(label: '网络诊断', iconData: Icons.travel_explore_rounded),
              padding: EdgeInsets.only(bottom: 16),
            ),
            Form(
              key: form,
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: '域名',
                  hintText: 'example.com',
                  errorMaxLines: 3,
                ),
                validator: (value) => (value ?? '').isEmpty ? '请输入有效域名' : null,
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('查询')),
                ButtonSegment(value: 1, label: Text('记录')),
              ],
              selected: {tab},
              onSelectionChanged: (value) => setState(() => tab = value.single),
            ),
            const SizedBox(height: 16),
            const FluxoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('当前连接', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  StatusCapsule(
                    label: '尚未验证',
                    status: FluxoraStatusKind.unknown,
                  ),
                  SizedBox(height: 8),
                  Text('Very-long-network-name.example.test'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    form.currentState!.validate();
                    setState(() => failed = true);
                  },
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('开始查询'),
                ),
                PopupMenuButton<String>(
                  tooltip: '更多操作',
                  icon: const Icon(Icons.more_horiz_rounded),
                  onSelected: (_) => setState(() => failed = false),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'retry', child: Text('重试')),
                    PopupMenuItem(enabled: false, child: Text('暂无结果')),
                  ],
                ),
              ],
            ),
            FluxoraEmptyState(
              icon: failed
                  ? Icons.wifi_off_rounded
                  : Icons.manage_search_rounded,
              title: failed ? '暂时无法查询' : '等待查询',
              description: failed
                  ? '检查域名与网络连接后重试。配置与当前节点保持不变。'
                  : '输入域名，查看解析结果与缓存时间。',
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('shared controls $platform $brightness', (tester) async {
        final mobile =
            platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS;
        await pumpPhasePage(
          tester,
          const _Controls(),
          platform: platform,
          brightness: brightness,
          size: Size(mobile ? 390 : 1100, 844),
          surfaceStyle: FluxoraSurfaceStyle.liquid,
        );
        await tester.pumpAndSettle();
        await capturePhasePage(
          tester,
          'next-controls-${platform.name}-${brightness.name}',
        );
        await tester.tap(find.text('记录'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>))
              .selected,
          {1},
        );
        await tester.tap(find.byTooltip('更多操作'));
        await tester.pumpAndSettle();
        expect(find.text('重试'), findsOneWidget);
        await capturePhasePage(
          tester,
          'next-menu-${platform.name}-${brightness.name}',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('重试'), findsNothing);
        await tester.tap(find.text('开始查询'));
        await tester.pumpAndSettle();
        expect(find.text('请输入有效域名'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final width in [280.0, 320.0, 390.0]) {
    testWidgets('large text and high contrast at $width', (tester) async {
      await pumpPhasePage(
        tester,
        const _Controls(),
        size: Size(width, 844),
        scale: 2,
        platform: TargetPlatform.android,
        highContrast: true,
        surfaceStyle: FluxoraSurfaceStyle.liquid,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('开始查询'));
      await tester.tap(find.text('开始查询'));
      await tester.pumpAndSettle();
      expect(find.text('请输入有效域名'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
      await capturePhasePage(tester, 'next-accessible-${width.toInt()}');
      expect(tester.takeException(), isNull);
    });
  }

  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('media capsules remain reachable at $scale $brightness', (
        tester,
      ) async {
        final original = mediaUnlockState.state.value;
        await pumpPhasePage(
          tester,
          const MediaUnlockPage(),
          size: const Size(320, 844),
          scale: scale,
          brightness: brightness,
          platform: TargetPlatform.android,
        );
        await tester.pumpAndSettle();
        final filter = find.widgetWithText(
          ChoiceChip,
          appLocalizations.categoryCrypto,
        );
        await tester.ensureVisible(filter);
        await tester.pumpAndSettle();
        expect(filter.hitTestable(), findsOneWidget);
        expect(tester.getSize(filter).height, greaterThanOrEqualTo(48));
        await tester.tap(filter);
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(filter).selected, isTrue);
        expect(mediaUnlockState.state.value, same(original));
        await capturePhasePage(
          tester,
          'rounded-media-${brightness.name}-$scale',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('mobile sheet respects keyboard, size and close action', (
    tester,
  ) async {
    await pumpPhasePage(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showSheet<void>(
            context: context,
            props: const SheetProps(
              isScrollControlled: true,
              maxWidth: 340,
              maxHeight: 620,
            ),
            builder: (_, type) => AdaptiveSheetScaffold(
              type: type,
              title: '编辑名称',
              body: const SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: TextField(decoration: InputDecoration(labelText: '名称')),
              ),
            ),
          ),
          child: const Text('打开'),
        ),
      ),
      viewInsets: const EdgeInsets.only(bottom: 300),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AdaptiveSheetScaffold)).width,
      lessThanOrEqualTo(340),
    );
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(544),
    );
    await capturePhasePage(tester, 'next-sheet-keyboard');
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('编辑名称'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    for (final style in FluxoraSurfaceStyle.values) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'rounded sheet input and scroll $platform $style $brightness',
          (tester) async {
            var taps = 0;
            await pumpPhasePage(
              tester,
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showSheet<void>(
                    context: context,
                    builder: (_, type) => AdaptiveSheetScaffold(
                      type: type,
                      title: '配置选项',
                      body: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const TextField(
                            decoration: InputDecoration(labelText: '名称'),
                          ),
                          const SizedBox(height: 16),
                          const TextField(
                            enabled: false,
                            decoration: InputDecoration(labelText: '只读信息'),
                          ),
                          const SizedBox(height: 16),
                          const TextField(
                            decoration: InputDecoration(
                              labelText: '地址',
                              errorText: '请输入有效地址',
                            ),
                          ),
                          const SizedBox(height: 16),
                          for (var i = 0; i < 20; i++)
                            ContinuousListItem(
                              index: i,
                              count: 20,
                              child: ListItem(
                                title: Text('选项 $i'),
                                onTap: () => taps++,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  child: const Text('打开'),
                ),
              ),
              platform: platform,
              size: const Size(1000, 720),
              scale: 1.3,
              surfaceStyle: style,
              brightness: brightness,
            );
            await tester.tap(find.text('打开'));
            await tester.pumpAndSettle();
            await tester.enterText(
              find.byType(TextField).first,
              'Office profile',
            );
            await tester.pumpAndSettle();
            expect(find.text('Office profile'), findsOneWidget);
            final sheet = tester.getRect(find.byType(AdaptiveSheetScaffold));
            expect(sheet.right, 1000);
            expect(sheet.width, lessThanOrEqualTo(360));
            final input = tester.getRect(find.byType(TextField).first);
            expect(sheet.contains(input.topLeft), isTrue);
            expect(sheet.contains(input.bottomRight), isTrue);
            await capturePhasePage(
              tester,
              'rounded-sheet-${platform.name}-${style.name}-${brightness.name}',
            );
            await tester.drag(find.byType(ListView), const Offset(0, -1800));
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('选项 19'));
            await tester.pumpAndSettle();
            expect(find.text('选项 19').hitTestable(), findsOneWidget);
            await tester.tap(find.text('选项 19'));
            expect(taps, 1);
            await tester.tap(find.byType(CloseButton));
            await tester.pumpAndSettle();
            expect(find.text('配置选项'), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
