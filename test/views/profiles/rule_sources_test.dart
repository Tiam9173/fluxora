import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/profiles/rule_sources.dart';
import '../../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  const target = Profile(
    id: 'example',
    label: 'Example',
    url: 'https://example.test/?token=synthetic-secret',
    autoUpdateDuration: Duration(days: 1),
  );
  const local = 'DOMAIN,alpha.example,Select';
  const reference = 'RULE-SET,service-list,Select';
  const generated = 'DOMAIN,script.example,DIRECT';
  const rows = [local, reference, 'MATCH,DIRECT'];
  const snippet = ClashConfigSnippet(
    rule: [
      Rule(id: '1', value: local),
      Rule(id: '2', value: reference),
      Rule(id: '3', value: 'MATCH,DIRECT'),
      Rule(
        id: '4',
        value: 'RULE-SET,https://example.test/?token=synthetic-secret,G',
      ),
    ],
  );

  setUp(() {
    resetPhaseAcceptance();
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [target],
      currentProfileId: target.id,
    );
    globalState.lastAppliedConfig = null;
    globalState.startTime = null;
  });
  tearDown(() {
    globalState.lastAppliedConfig = null;
    globalState.startTime = null;
  });

  test(
    'script attribution keeps unique insertions through client shifts only',
    () {
      final trace = ConfigTrace()
        ..observe(ConfigStage.subscription, {'rules': rows})
        ..observe(ConfigStage.script, {
          'rules': [generated, ...rows, 'ambiguous', 'ambiguous', 'removed'],
        })
        ..observe(ConfigStage.client, {
          'rules': ['system', generated, ...rows, 'ambiguous'],
        })
        ..written('final');
      final accepted = trace.accepted(target.id, 0);
      expect(accepted.scriptRuleIndexes, {1});
      expect(() => accepted.scriptRuleIndexes.add(5), throwsUnsupportedError);
      final replaced = ConfigTrace()
        ..observe(ConfigStage.subscription, {'rules': rows})
        ..observe(ConfigStage.script, {
          'rules': [generated, ...rows],
        })
        ..observe(ConfigStage.user, {
          'rules': [generated],
        })
        ..written('final');
      expect(replaced.accepted(target.id, 0).scriptRuleIndexes, isEmpty);
    },
  );

  test(
    'bulk counters omit ambiguous, disabled and invalid rows and retain real zeroes',
    () {
      Map row(int index, String domain, int hits, {bool disabled = false}) => {
        'index': index,
        'type': 'Domain',
        'payload': domain,
        'proxy': 'Select',
        'extra': {'hitCount': hits, 'disabled': disabled},
      };
      final records = [
        row(0, 'foo', 1),
        row(1, 'bar', 0),
        row(2, 'foo', 3),
        row(3, 'baz', 5, disabled: true),
        row(4, 'last', -1),
        row(5, 'ok', 7),
      ];
      final rules = records
          .map((r) => 'DOMAIN,${r['payload']},Select')
          .toList();
      expect(confirmedRuleCounts({'rules': records}, rules), {1: 0, 5: 7});
      records.last['index'] = 1;
      expect(confirmedRuleCounts({'rules': records}, rules), isEmpty);
      expect(
        confirmedRuleCounts({'rules': records}, List.filled(10001, local)),
        isEmpty,
      );
    },
  );

  for (final (width, brightness) in [
    (320, Brightness.dark),
    (460, Brightness.light),
  ]) {
    testWidgets(
      'origin, provider, filter, draft and unavailable state at $width',
      (tester) async {
        final drafts = <String>[];
        await pumpPhasePage(
          tester,
          RuleSources(profile: target, snippet: snippet, onDraft: drafts.add),
          size: Size(width.toDouble(), 780),
          scale: width == 320 ? 1.4 : 1,
          brightness: brightness,
          platform: width == 320
              ? TargetPlatform.android
              : TargetPlatform.windows,
        );
        await tester.pumpAndSettle();
        expect(find.text(local), findsOneWidget);
        expect(find.textContaining('synthetic-secret'), findsNothing);
        await capturePhasePage(
          tester,
          'rule-sources-$width-${brightness.name}',
        );
        await tester.tap(find.text(appLocalizations.ruleProvidersCount));
        await tester.pumpAndSettle();
        expect(find.text(local), findsNothing);
        expect(find.text(reference), findsOneWidget);
        expect(find.text('#2'), findsOneWidget);
        expect(find.byIcon(Icons.playlist_add), findsOneWidget);
        await tester.tap(find.byIcon(Icons.playlist_add));
        expect(drafts, [reference]);
        await tester.enterText(
          find.byKey(const ValueKey('rule-source-search')),
          'hidden',
        );
        await tester.pumpAndSettle();
        expect(find.text(reference), findsNothing);
        await tester.tap(find.text(appLocalizations.configAppliedAt));
        await tester.pumpAndSettle();
        expect(find.text(appLocalizations.ruleContextChanged), findsOneWidget);
        expect(find.text(appLocalizations.ruleStatsRead), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'only verified, same-scope accepted script additions can be copied to drafts',
    (tester) async {
      globalState.startTime = DateTime.now().subtract(
        const Duration(minutes: 1),
      );
      final accepted = [generated, ...rows];
      final encoded = jsonEncode({'rules': accepted});
      await tester.runAsync(() async {
        final file = File(await appPath.configFilePath);
        expect(file.path, contains('fluxora_test_data_'));
        await file.writeAsString(encoded);
      });
      final trace = ConfigTrace()
        ..observe(ConfigStage.subscription, {'rules': rows})
        ..observe(ConfigStage.script, {'rules': accepted})
        ..written(encoded);
      globalState.lastAppliedConfig = trace.accepted(
        target.id,
        0,
        profileScope: ConfigHistoryStore.instance.scopeFor(target),
      );
      final drafts = <String>[];
      await pumpPhasePage(
        tester,
        RuleSources(profile: target, snippet: snippet, onDraft: drafts.add),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(appLocalizations.script));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      for (var i = 0; i < 30 && find.text(generated).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text(generated), findsOneWidget);
      expect(find.text(local), findsNothing);
      expect(find.text(appLocalizations.ruleStatsRead), findsOneWidget);
      await tester.tap(find.byIcon(Icons.playlist_add));
      expect(drafts, [generated]);
      await capturePhasePage(tester, 'rule-sources-script');
      globalState.lastAppliedConfig = trace.accepted(
        target.id,
        0,
        profileScope: ConfigHistoryStore.instance.scopeFor(
          target.copyWith(url: 'changed'),
        ),
      );
      await tester.tap(find.byIcon(Icons.playlist_add));
      expect(drafts, [generated]);
      await tester.tap(find.text(appLocalizations.configAppliedAt));
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.ruleContextChanged), findsOneWidget);
      expect(find.text(generated), findsNothing);
      expect(find.text(appLocalizations.ruleStatsRead), findsNothing);
    },
  );
}
