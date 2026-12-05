import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/node_exclusion.dart';

void main() {
  test('case flags, alternation and provider expressions are preserved', () {
    final config = <String, dynamic>{
      'proxies': [
        {'name': 'hk 1'},
        {'name': 'Tokyo'},
      ],
      'proxy-groups': [
        {
          'name': 'Main',
          'proxies': ['hk 1', 'Tokyo', 'DIRECT', 'HK group'],
        },
        {
          'name': 'HK group',
          'use': ['subscription'],
          'exclude-filter': '^expired',
        },
      ],
      'proxy-providers': {
        'subscription': {'exclude-filter': '(?i)old'},
      },
    };
    applyNodeExclusion(config, '(?i)HK|香港');
    final groups = config['proxy-groups'] as List;
    expect(groups[0]['proxies'], ['Tokyo', 'DIRECT', 'HK group']);
    expect(groups[1]['exclude-filter'], startsWith('^expired`'));
    expect(groups[1]['exclude-filter'], contains('HK group'));
    expect(groups[1]['exclude-filter'], endsWith('(?:(?i)HK|香港)'));
    expect(groups[1]['empty-fallback'], 'REJECT');
    expect((config['proxies'] as List).length, 2);
    expect(
      (config['proxy-providers'] as Map)['subscription']['exclude-filter'],
      '(?i)old`(?i)HK|香港',
    );
  });

  for (final flag in [
    'include-all',
    'include-all-proxies',
    'include-all-providers',
  ]) {
    test('$flag receives the exclusion without a direct fallback', () {
      final group = <String, dynamic>{
        'name': 'Main',
        flag: true,
        'proxies': ['HK'],
      };
      final config = <String, dynamic>{
        'proxy-groups': [group],
      };
      applyNodeExclusion(config, 'HK');
      expect(group['exclude-filter'], endsWith('(?:HK)'));
      expect(group['proxies'], isEmpty);
      expect(group['empty-fallback'], 'REJECT');
    });
  }

  test(
    'emptying a static group fails without a partial edit or DIRECT insertion',
    () {
      final config = <String, dynamic>{
        'proxy-groups': [
          {
            'name': 'First',
            'proxies': ['HK', 'US'],
          },
          {
            'name': 'Second',
            'proxies': ['HK'],
          },
        ],
      };
      final before = jsonEncode(config);
      expect(() => applyNodeExclusion(config, 'HK'), throwsFormatException);
      expect(jsonEncode(config), before);
      expect(() => applyNodeExclusion(config, '['), throwsFormatException);
      expect(jsonEncode(config), before);
      applyNodeExclusion(config, '');
      expect(jsonEncode(config), before);
    },
  );

  test('an explicitly configured empty policy is preserved', () {
    final group = <String, dynamic>{
      'use': ['provider'],
      'empty-fallback': 'REJECT-DROP',
    };
    applyNodeExclusion({
      'proxy-groups': [group],
    }, 'expired');
    expect(group['empty-fallback'], 'REJECT-DROP');
  });
}
