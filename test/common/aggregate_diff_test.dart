import 'package:fluxora/common/aggregate_diff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('node fields are compared structurally and retain value types', () {
    expect(_diff(_config(), _config(port: 444)).modifiedNodes, 1);
    expect(_diff(_config(), _config(port: 443.0)).modifiedNodes, 1);
    expect(_diff(_config(), _config(reversedKeys: true)).isEmpty, isTrue);
  });

  test('group replacement, member reorder and list reorder are distinct', () {
    final replacement = _diff(_config(), _config(members: ['A', 'REJECT']));
    expect(replacement.modifiedGroups, 2);
    expect(replacement.reorderedGroupMembers, 0);
    final members = _diff(_config(), _config(members: ['DIRECT', 'A']));
    expect(members.modifiedGroups, 0);
    expect(members.reorderedGroupMembers, 2);
    final groups = _diff(_config(), _config(groups: ['Backup', 'Main']));
    expect(groups.groupOrderChanged, isTrue);
    expect(groups.modifiedGroups, 0);
  });

  test('rule order and repeated rules are independently counted', () {
    final before = _config();
    final order = _diff(before, _config(rules: ['DOMAIN,a.example,Main', 'MATCH,Main']));
    expect(order.ruleOrderChanged, isTrue);
    expect(order.addedRules, 0);
    expect(order.removedRules, 0);
    final repeated = _config(rules: ['MATCH,Main', 'MATCH,Main', 'DOMAIN,a.example,Main']);
    expect(_diff(before, repeated).addedRules, 1);
    expect(_diff(repeated, before).removedRules, 1);
  });

  test('additions and removals count beyond any display limit', () {
    final before = _config()..['proxy-groups'] = [{'name': 'Old'}];
    final after = _config()..['proxies'] = [
      for (var index = 0; index < 751; index++) {'name': 'Node $index'},
    ];
    final diff = _diff(before, after);
    expect(diff.addedNodes, 751);
    expect(diff.removedNodes, 1);
    expect(diff.addedGroups, 2);
    expect(diff.removedGroups, 1);
    expect(diff.isEmpty, isFalse);
  });

  test('duplicate identities cannot be shown as no change', () {
    final config = _config()..['proxies'] = [{'name': 'A'}, {'name': 'A'}];
    final diff = _diff(config, config);
    expect(diff.comparable, isFalse);
    expect(diff.isEmpty, isFalse);
  });
}

Map<String, dynamic> _config({
  Object port = 443,
  List<String> members = const ['A', 'DIRECT'],
  List<String> groups = const ['Main', 'Backup'],
  List<String> rules = const ['MATCH,Main', 'DOMAIN,a.example,Main'],
  bool reversedKeys = false,
}) => {
  'proxies': [
    if (reversedKeys)
      {'type': 'ss', 'port': port, 'name': 'A'}
    else
      {'name': 'A', 'port': port, 'type': 'ss'},
  ],
  'proxy-groups': [
    for (final group in groups)
      {'name': group, 'type': 'select', 'proxies': members},
  ],
  'rules': rules,
};

AggregateConfigDiff _diff(Map<String, dynamic> a, Map<String, dynamic> b) =>
    AggregateConfigDiff.between(
      AggregateConfigSummary.fromConfig(a),
      AggregateConfigSummary.fromConfig(b),
    );
