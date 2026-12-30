import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/services/chain_probe_service.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/connection/diagnostic_summary.dart';
import 'package:fluxora/views/connection/rule_actions.dart';
import 'package:fluxora/views/profiles/config_review.dart';
import '../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  final profile = Profile.normal(
    label: '示例订阅 · Profile with long name for small displays',
  );
  AppliedConfig receipt() {
    final raw = <String, dynamic>{
      'dns': {'enable': true},
      'rules': ['MATCH,Select'],
      'proxy-providers': {
        'source': {'url': 'https://private.invalid/secret'},
      },
      'proxy-groups': [
        {'name': 'Select'},
      ],
    };
    final trace = ConfigTrace()..observe(ConfigStage.subscription, raw);
    raw['rules'].insert(0, 'DOMAIN,local.test,Select');
    trace.observe(ConfigStage.script, raw);
    raw['dns']['enable'] = false;
    trace.observe(ConfigStage.user, raw);
    raw['proxy-providers'] = null;
    trace.observe(ConfigStage.client, raw);
    raw['rules'].insert(0, 'DOMAIN,private.test,DIRECT');
    trace.observe(ConfigStage.privateDns, raw);
    trace.written('accepted');
    return trace.accepted(profile.id, 7);
  }

  test(
    'changes and removals captured in generation order, without retaining secrets',
    () {
      final applied = receipt();
      expect(applied.matches(utf8.encode('accepted')), isTrue);
      expect(applied.matches(utf8.encode('changed')), isFalse);
      expect(applied.changes['rules']!.map((s) => s.stage), [
        ConfigStage.subscription,
        ConfigStage.script,
        ConfigStage.privateDns,
      ]);
      expect(
        applied.changes['proxy-providers']!.last.kind,
        SectionChange.removed,
      );
      expect(applied.changes.toString(), isNot(contains('private.invalid')));
      expect(applied.changes['dns']!.last.stage, ConfigStage.user);
    },
  );

  test('only a matching connection after application verifies the edit', () {
    final accepted = receipt();
    final undo = RuleUndo(
      accepted,
      const OverrideData(),
      const OverrideData(),
      Rule.value('DOMAIN,www.test,Select'),
      'Select',
    );
    final sample = TrackerInfo(
      id: 'item',
      start: accepted.at.add(const Duration(seconds: 1)),
      metadata: const Metadata(),
      chains: ['Exit', 'Select'],
      rule: 'Domain',
      rulePayload: 'www.test',
    );
    expect(undo.observed(sample), isTrue);
    expect(
      undo.observed(
        sample.copyWith(
          start: accepted.at.subtract(const Duration(seconds: 1)),
        ),
      ),
      isFalse,
    );
    expect(
      undo.observed(sample.copyWith(chains: ['Select', 'Other'])),
      isFalse,
    );
    expect(undo.observed(sample.copyWith(rulePayload: 'other.test')), isFalse);
  });

  test('smallest target only and no parameter injection', () {
    expect(exactRule('www.a.example', 'G'), 'DOMAIN,www.a.example,G');
    expect(exactRule('192.0.2.4', 'G'), 'IP-CIDR,192.0.2.4/32,G,no-resolve');
    expect(
      exactRule('2001:db8::1', 'G'),
      'IP-CIDR6,2001:db8::1/128,G,no-resolve',
    );
    for (final v in [
      '',
      '*.test',
      '8.8.8.8/8',
      'bad,REJECT',
      'x\nMATCH',
      'https://test',
      'fe80::1%2',
      '127.0.0.1:443',
    ]) {
      expect(exactRule(v, 'G'), isNull, reason: v);
    }
    expect(exactRule('a.test', 'G,bad'), isNull);
    const proposed = 'DOMAIN,www.a.example,G';
    expect(
      ruleConflict(proposed, ['DOMAIN-SUFFIX,a.example,Other'], 1),
      isTrue,
    );
    expect(
      ruleConflict(proposed, ['DOMAIN-SUFFIX,a.example,Other'], 0),
      isFalse,
    );
    expect(ruleConflict(proposed, [proposed], 0), isTrue);
    expect(ruleConflict(proposed, ['MATCH,Other'], 1), isTrue);
  });

  test(
    'rule counters require a unique matching index, payload, adapter and observed extra',
    () {
      final row = {
        'index': 0,
        'type': 'Domain',
        'payload': 'foo.test',
        'proxy': 'G',
        'extra': {'disabled': false, 'hitCount': 5},
      };
      const rule = 'DOMAIN,foo.test,G';
      int? count(List entries, List<String> rules) => confirmedRuleHits(
        {'rules': entries},
        rules,
        'Domain',
        'foo.test',
        'G',
      );
      expect(
        confirmedRuleHits(
          {
            'rules': [row],
          },
          [rule],
          'Domain',
          'foo.test',
          'Other',
        ),
        isNull,
      );
      expect(count([row], [rule]), 5);
      for (final change in [
        {'index': 1},
        {'proxy': 'other'},
        {'extra': null},
        {
          'extra': {'hitCount': 0},
        },
        {
          'extra': {'disabled': false, 'hitCount': -1},
        },
      ]) {
        expect(
          count(
            [
              {...row, ...change},
            ],
            [rule],
          ),
          isNull,
        );
      }
      expect(
        count(
          [
            row,
            {...row, 'index': 1},
          ],
          [rule, rule],
        ),
        isNull,
      );
      expect(count([row], List.filled(10001, rule)), isNull);
      expect(count([row], ['DOMAIN,changed,G']), isNull);
    },
  );

  for (final width in [320, 390, 900, 1440]) {
    final mode = width == 320 || width == 900
        ? Brightness.dark
        : Brightness.light;
    final size = Size(width.toDouble(), width == 320 ? 640 : 820);
    testWidgets('provenance and rule preview, cancel and retry at $width', (
      t,
    ) async {
      final base = preflightConfig('rules: ["MATCH,Select"]');
      final data = ConfigReviewData(
        profile: profile,
        receipt: receipt(),
        current: base,
        candidate: base,
        diff: null,
        isDraft: false,
        scriptPending: true,
      );
      await pumpPhasePage(
        t,
        ConfigReviewContent(data: data),
        size: size,
        brightness: mode,
        scale: width == 320 ? 1.35 : 1,
      );
      await t.pumpAndSettle();
      await t.tap(find.text(appLocalizations.configTrail));
      await t.pumpAndSettle();
      expect(find.textContaining('private.invalid'), findsNothing);
      await capturePhasePage(t, 'sources-$width');
      expect(t.takeException(), isNull);
      var writes = 0;
      await pumpPhasePage(
        t,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => RuleDraftDialog(
                  profile: profile,
                  receipt: receipt(),
                  targets: const ['www.subdomain.example', '2001:db8::1'],
                  groups: const ['Select'],
                  existing: const ['MATCH,Select'],
                  save: (edit) async {
                    writes++;
                    return false;
                  },
                ),
              ),
              child: const Text('draft'),
            ),
          ),
        ),
        size: size,
        brightness: mode,
        scale: width == 320 ? 1.35 : 1,
      );
      await t.tap(find.text('draft'));
      await t.pumpAndSettle();
      await t.tap(find.byType(DropdownButton<String>));
      await t.pumpAndSettle();
      await t.tap(find.text('Select').last);
      await t.pumpAndSettle();
      expect(find.text('DOMAIN,www.subdomain.example,Select'), findsOneWidget);
      await capturePhasePage(t, 'draft-$width');
      await t.tap(find.text(appLocalizations.cancel));
      await t.pumpAndSettle();
      expect(writes, 0);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('application rule explains its wider scope and cancel is inert', (
    tester,
  ) async {
    const processPath = r'C:\Program Files\Fluxora\fluxora.exe';
    var writes = 0;
    await pumpPhasePage(
      tester,
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => RuleDraftDialog(
                profile: profile,
                receipt: receipt(),
                targets: const [],
                groups: const ['Select', 'DIRECT', 'REJECT'],
                existing: const ['MATCH,Select'],
                processPath: processPath,
                title: appLocalizations.uiCreateApplicationRule,
                save: (edit) async {
                  writes++;
                  return false;
                },
              ),
            ),
            child: Text(appLocalizations.uiCreateApplicationRule),
          ),
        ),
      ),
      size: const Size(390, 820),
      brightness: Brightness.dark,
      platform: TargetPlatform.windows,
    );
    await tester.tap(find.text(appLocalizations.uiCreateApplicationRule));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      processPath,
    );
    expect(
      find.text(r'PROCESS-PATH,C:\Program Files\Fluxora\fluxora.exe,Select'),
      findsOneWidget,
    );
    expect(find.text(appLocalizations.uiProcessRuleScope), findsOneWidget);
    expect(find.text(appLocalizations.ruleExactHint), findsNothing);
    expect(writes, 0);
    await capturePhasePage(tester, 'r24_application_process_rule_preview');
    await tester.tap(find.text(appLocalizations.cancel));
    await tester.pumpAndSettle();
    expect(writes, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets('config trail rejects a callback from an outdated source', (
    tester,
  ) async {
    final source = profile.copyWith(url: 'https://source-a.invalid/sub');
    globalState.config = globalState.config.copyWith(
      profiles: [source],
      currentProfileId: source.id,
    );
    globalState.startTime = DateTime.now().subtract(const Duration(minutes: 1));
    final accepted =
        (ConfigTrace()
              ..observe(ConfigStage.subscription, {
                'rules': ['MATCH,Select'],
              })
              ..written('accepted'))
            .accepted(source.id, 0);
    globalState.lastAppliedConfig = accepted;
    addTearDown(() {
      globalState.lastAppliedConfig = null;
      globalState.startTime = null;
    });

    await pumpPhasePage(
      tester,
      ConnectionRuleActions(
        info: TrackerInfo(
          id: 'source-a-connection',
          start: accepted.at.add(const Duration(seconds: 1)),
          metadata: const Metadata(),
          chains: const ['Select'],
          rule: 'Domain',
          rulePayload: 'example.test',
        ),
      ),
    );
    final configTrail = find.text(appLocalizations.configTrail);
    expect(configTrail, findsOneWidget);
    final staleCallback = tester
        .widget<TextButton>(
          find.ancestor(of: configTrail, matching: find.byType(TextButton)),
        )
        .onPressed!;

    globalState.appController.ref
        .read(profilesProvider.notifier)
        .setProfile(source.copyWith(url: 'https://source-b.invalid/sub'));
    staleCallback();
    await tester.pump();

    expect(find.byType(ConfigReviewPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('current config trail callback opens its read-only review', (
    tester,
  ) async {
    final source = profile.copyWith(url: 'https://source-a.invalid/sub');
    globalState.config = globalState.config.copyWith(
      profiles: [source],
      currentProfileId: source.id,
    );
    globalState.startTime = DateTime.now().subtract(const Duration(minutes: 1));
    final accepted =
        (ConfigTrace()
              ..observe(ConfigStage.subscription, {
                'rules': ['MATCH,Select'],
              })
              ..written('accepted'))
            .accepted(source.id, 0);
    globalState.lastAppliedConfig = accepted;
    addTearDown(() {
      globalState.lastAppliedConfig = null;
      globalState.startTime = null;
    });

    await pumpPhasePage(
      tester,
      ConnectionRuleActions(
        info: TrackerInfo(
          id: 'source-a-connection',
          start: accepted.at.add(const Duration(seconds: 1)),
          metadata: const Metadata(),
          chains: const ['Select'],
          rule: 'Domain',
          rulePayload: 'example.test',
        ),
      ),
    );
    await tester.tap(find.text(appLocalizations.configTrail));
    await tester.pump();

    expect(find.byType(ConfigReviewPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'config trail rejects a callback after the same profile reapplies',
    (tester) async {
      final source = profile.copyWith(url: 'https://source-a.invalid/sub');
      globalState.config = globalState.config.copyWith(
        profiles: [source],
        currentProfileId: source.id,
      );
      globalState.startTime = DateTime.now().subtract(
        const Duration(minutes: 1),
      );
      AppliedConfig applied(String content, int generation) =>
          (ConfigTrace()
                ..observe(ConfigStage.subscription, {
                  'rules': ['MATCH,Select'],
                })
                ..written(content))
              .accepted(source.id, generation);
      final accepted = applied('accepted', 0);
      globalState.lastAppliedConfig = accepted;
      addTearDown(() {
        globalState.lastAppliedConfig = null;
        globalState.startTime = null;
      });

      await pumpPhasePage(
        tester,
        ConnectionRuleActions(
          info: TrackerInfo(
            id: 'source-a-connection',
            start: DateTime.now().add(const Duration(seconds: 1)),
            metadata: const Metadata(),
            chains: const ['Select'],
            rule: 'Domain',
            rulePayload: 'example.test',
          ),
        ),
      );
      final configTrail = find.text(appLocalizations.configTrail);
      final staleCallback = tester
          .widget<TextButton>(
            find.ancestor(of: configTrail, matching: find.byType(TextButton)),
          )
          .onPressed!;

      globalState.lastAppliedConfig = applied(
        'accepted-again',
        accepted.generation + 1,
      );
      staleCallback();
      await tester.pump();

      expect(find.byType(ConfigReviewPage), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'diagnostic preview only emits allowed fields; failed save can retry and cancel',
    (t) async {
      const secret = 'fixture-secret';
      final probe = ChainProbeReport(
        mode: ChainHopMode.twoHop,
        isOverallHealthy: false,
        hops: [
          const HopProbeState(
            hopIndex: 0,
            role: HopRole.hop1Entry,
            nodeName: secret,
            nodeAddress: '192.0.2.2',
            status: HopProbeStatus.failed,
            errorMessage: secret,
          ),
        ],
        timestamp: DateTime.utc(2025),
        errorCode: secret,
        rootCauseAnalysis: secret,
      );
      final sent = <String>[];
      var attempts = 0;
      await pumpPhasePage(
        t,
        DiagnosticSummaryButton(
          chain: probe,
          save: (name, bytes) async {
            sent.add(utf8.decode(bytes));
            if (++attempts == 1) throw StateError(secret);
            return null;
          },
        ),
      );
      await t.tap(find.text(appLocalizations.safeReport));
      await t.pumpAndSettle();
      expect(attempts, 0);
      await t.tap(find.text(appLocalizations.export));
      await t.pumpAndSettle();
      await capturePhasePage(t, 'safe-report-retry');
      expect(find.textContaining(secret), findsNothing);
      await t.tap(find.text(appLocalizations.retry));
      await t.pumpAndSettle();
      expect(attempts, 2);
      expect(sent.first, sent.last);
      expect(sent.first, isNot(contains(secret)));
      expect(sent.first, isNot(contains('192.0.2.2')));
      expect(sent.first, contains('UDP · ${appLocalizations.domainNotTested}'));
      await t.tap(find.text(appLocalizations.close));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );
}
