import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/views/profiles/override_profile.dart';

import '../../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);

  const rules = [
    Rule(id: 'first', value: 'DOMAIN,alpha.example,DIRECT'),
    Rule(id: 'second', value: 'DOMAIN,beta.example,Proxy'),
    Rule(id: 'third', value: 'DOMAIN,gamma.example,Missing'),
  ];
  const snippet = ClashConfigSnippet(
    proxyGroups: [ProxyGroup(name: 'Proxy', type: GroupType.Selector)],
  );

  Future<void> pumpWorkbench(
    WidgetTester tester, {
    List<Rule> initialRules = rules,
    List<Rule> sourceRules = const [],
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.light,
    TargetPlatform platform = TargetPlatform.android,
    double scale = 1,
  }) async {
    await pumpPhasePage(
      tester,
      ProviderScope(
        overrides: [
          profileOverrideStateProvider.overrideWith(
            () => _FixtureRuleState(
              ProfileOverrideStateModel(
                snippet: ClashConfigSnippet(
                  proxyGroups: snippet.proxyGroups,
                  rule: sourceRules,
                ),
                selectedRules: {},
                overrideData: OverrideData(
                  enable: true,
                  rule: OverrideRule(
                    type: OverrideRuleType.added,
                    addedRules: initialRules,
                  ),
                ),
              ),
            ),
          ),
        ],
        child: _WorkbenchHarness(maxWidth: size.width - 104),
      ),
      size: size,
      brightness: brightness,
      platform: platform,
      scale: scale,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('search narrows visible rules and disables reordering', (
    tester,
  ) async {
    await pumpWorkbench(tester);
    expect(find.byType(ReorderableDelayedDragStartListener), findsNWidgets(3));

    await tester.enterText(
      find.byKey(const ValueKey('rule-workbench-search')),
      'beta.example',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('beta.example'), findsNWidgets(2));
    expect(find.textContaining('alpha.example'), findsNothing);
    expect(find.byType(ReorderableDelayedDragStartListener), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('issue filter exposes invalid strategy targets', (tester) async {
    await pumpWorkbench(tester);
    await tester.tap(find.text(appLocalizations.ruleConflict));
    await tester.pumpAndSettle();

    expect(find.textContaining('gamma.example'), findsOneWidget);
    expect(find.textContaining('alpha.example'), findsNothing);
    expect(find.textContaining('beta.example'), findsNothing);
    expect(find.byTooltip(appLocalizations.ruleConflict), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate rules receive a conflict indicator', (tester) async {
    await pumpWorkbench(
      tester,
      initialRules: const [
        Rule(id: 'a', value: 'DOMAIN,dup.example,Proxy'),
        Rule(id: 'b', value: 'DOMAIN,dup.example,Proxy'),
      ],
    );
    await tester.tap(find.text(appLocalizations.ruleConflict));
    await tester.pumpAndSettle();

    expect(find.textContaining('dup.example'), findsOneWidget);
    expect(find.byTooltip(appLocalizations.ruleConflict), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long rules wrap on a narrow large-text layout', (tester) async {
    const longRule =
        'DOMAIN-SUFFIX,very-long-subdomain-name-for-accessibility.example,Proxy';
    await pumpWorkbench(
      tester,
      initialRules: const [Rule(id: 'long', value: longRule)],
      size: const Size(320, 720),
      scale: 1.4,
    );

    await capturePhasePage(tester, 'rule-workbench-long-large-text-320');
    expect(tester.getSize(find.text(longRule)).height, greaterThan(24));
    expect(tester.takeException(), isNull);
  });

  for (final (platform, size) in [
    (TargetPlatform.android, const Size(320, 720)),
    (TargetPlatform.android, const Size(390, 844)),
    (TargetPlatform.windows, const Size(1180, 820)),
    (TargetPlatform.windows, const Size(1480, 900)),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'rule workbench $platform $brightness at ${size.width}x${size.height}',
        (tester) async {
          await pumpWorkbench(
            tester,
            size: size,
            brightness: brightness,
            platform: platform,
            scale: size.width == 320 ? 1.4 : 1,
          );
          await capturePhasePage(
            tester,
            'rule-workbench-${platform.name}-${brightness.name}-${size.width}',
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

class _FixtureRuleState extends ProfileOverrideState {
  _FixtureRuleState(this.initial);
  final ProfileOverrideStateModel initial;

  @override
  ProfileOverrideStateModel build() => initial;
}

class _WorkbenchHarness extends StatelessWidget {
  const _WorkbenchHarness({required this.maxWidth});

  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(slivers: [RuleContent(maxWidth: maxWidth)]),
  );
}
