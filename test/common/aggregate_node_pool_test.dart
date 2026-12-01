import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/aggregate_merge.dart';

void main() {
  test(
    'node pool retains rules, selector hierarchy and ordered health checks',
    () {
      final groups = <Map<String, dynamic>>[
        {
          'name': 'Main',
          'type': 'select',
          'proxies': ['Auto', 'base', 'DIRECT'],
        },
        {
          'name': 'Auto',
          'type': 'url-test',
          'proxies': ['base'],
          'url': 'https://example.test/probe',
          'interval': 300,
          'tolerance': 50,
        },
        {
          'name': 'Failover',
          'type': 'fallback',
          'proxies': ['base'],
          'interval': 60,
        },
        {
          'name': 'Route',
          'type': 'select',
          'proxies': ['Main', 'DIRECT'],
        },
        {
          'name': 'Direct',
          'type': 'select',
          'proxies': ['DIRECT'],
        },
        {
          'name': 'Chain',
          'type': 'relay',
          'proxies': ['base'],
        },
        {
          'name': 'HK',
          'type': 'select',
          'use': ['base-provider'],
          'filter': '(?i)^hk',
          'exclude-filter': 'expire',
          'exclude-type': 'ss',
        },
      ];
      final source = jsonDecode(jsonEncode(groups)) as List;
      final config = <String, dynamic>{
        'proxy-groups': groups,
        'rules': ['DOMAIN-SUFFIX,example.test,Main', 'MATCH,Route'],
      };
      final nodes = {
        '[B] HK fast': {'name': '[B] HK fast', 'type': 'trojan'},
        '[B] US': {'name': '[B] US', 'type': 'trojan'},
        '[B] HK expire': {'name': '[B] HK expire', 'type': 'trojan'},
        '[B] HK ss': {'name': '[B] HK ss', 'type': 'ss'},
      };
      void merge() => extendAggregateNodePool(
        config,
        baseNodeNames: {'base'},
        memberNodes: nodes,
        originalNames: {for (final name in nodes.keys) name: name.substring(4)},
        baseGroups: source.cast<Map>(),
      );
      merge();
      merge();
      expect(groups, hasLength(source.length));
      expect(groups[0]['proxies'], ['Auto', 'base', 'DIRECT', ...nodes.keys]);
      expect(groups[1]['proxies'], ['base', ...nodes.keys]);
      expect(groups[1]['url'], 'https://example.test/probe');
      expect(groups[1]['interval'], 300);
      expect(groups[1]['tolerance'], 50);
      expect(groups[2]['proxies'], ['base', ...nodes.keys]);
      for (final index in [3, 4, 5]) {
        expect(groups[index], source[index]);
      }
      expect(groups[6]['proxies'], ['[B] HK fast']);
      expect(config['rules'], [
        'DOMAIN-SUFFIX,example.test,Main',
        'MATCH,Route',
      ]);
    },
  );
}
