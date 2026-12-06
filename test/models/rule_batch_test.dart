import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';

void main() {
  test('process rules split lines, trim and deduplicate in input order', () {
    const parsed = ParsedRule(
      ruleAction: RuleAction.PROCESS_NAME,
      content:
          ' org.telegram.messenger\r\nchrome.exe\n\norg.telegram.messenger ',
      ruleTarget: 'Proxy',
    );
    final rules = parsed.toRules();
    expect(rules.map((r) => r.value), [
      'PROCESS-NAME,org.telegram.messenger,Proxy',
      'PROCESS-NAME,chrome.exe,Proxy',
    ]);
    expect(rules.map((r) => r.id).toSet(), hasLength(2));
  });

  test('editing preserves the original identity and priority', () {
    const first = Rule(id: 'first', value: 'DOMAIN,first.example,DIRECT');
    const original = Rule(id: 'edit', value: 'PROCESS-NAME,old.exe,Proxy');
    const last = Rule(id: 'last', value: 'MATCH,REJECT');
    final replacement = const ParsedRule(
      ruleAction: RuleAction.PROCESS_NAME,
      content: 'new.exe\nother.exe',
      ruleTarget: 'Proxy',
    ).toRules(original: original);
    const state = OverrideRule(overrideRules: [first, original, last]);
    final next = state.upsertRules(replacement);
    expect(next.rules.map((r) => r.value), [
      first.value,
      'PROCESS-NAME,new.exe,Proxy',
      'PROCESS-NAME,other.exe,Proxy',
      last.value,
    ]);
    expect(next.rules[1].id, original.id);
    expect(state.rules, [first, original, last]);
  });

  test('new rules prepend without altering inactive override mode', () {
    const old = Rule(id: 'old', value: 'MATCH,DIRECT');
    const state = OverrideRule(
      type: OverrideRuleType.added,
      overrideRules: [old],
      addedRules: [old],
    );
    final rules = const ParsedRule(
      ruleAction: RuleAction.PROCESS_NAME,
      content: 'a.exe\nb.exe',
      ruleTarget: 'REJECT',
    ).toRules();
    expect(state.upsertRules(rules).addedRules, [...rules, old]);
    expect(state.upsertRules(rules).overrideRules, [old]);
    expect(state.upsertRules([]), state);
  });

  test('empty process input or embedded rule delimiters are rejected', () {
    for (final input in [' \n ', 'a.exe,DIRECT', 'a.exe\u0000']) {
      expect(
        () => ParsedRule(
          ruleAction: RuleAction.PROCESS_NAME,
          content: input,
          ruleTarget: 'Proxy',
        ).toRules(),
        throwsFormatException,
      );
    }
  });

  test('non-process rules retain commas and regex syntax as a single rule', () {
    for (final value in [
      'AND,((NETWORK,UDP),(DST-PORT,443)),REJECT',
      r'PROCESS-NAME-REGEX,^(a|b){1,3}\.exe$,DIRECT',
      'MATCH,DIRECT',
    ]) {
      final original = Rule.value(value);
      final rules = ParsedRule.parseString(value).toRules(original: original);
      expect(rules, [original]);
    }
  });
}
