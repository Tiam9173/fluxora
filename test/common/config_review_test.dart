import 'dart:convert';

import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> exampleConfig() => {
  'proxies': [
    {
      'name': 'node-a',
      'type': 'trojan',
      'server': 'edge.example',
      'port': 443,
      'password': 'fake-secret-A',
    },
    {
      'name': 'node-b',
      'type': 'trojan',
      'server': 'edge2.example',
      'port': 443,
      'password': 'fake-secret-B',
    },
  ],
  'proxy-groups': [
    {
      'name': 'Select',
      'type': 'select',
      'proxies': ['node-a', 'node-b'],
    },
  ],
  'rules': ['DOMAIN,example.com,Select', 'MATCH,DIRECT'],
  'dns': {
    'enable': true,
    'nameserver': ['https://dns.example/dns-query'],
  },
};

void main() {
  test('valid JSON input is read-only and nested groups resolve', () {
    final config = exampleConfig();
    (config['proxy-groups'] as List).add({
      'name': 'Outer',
      'type': 'select',
      'proxies': ['Select'],
    });
    final source = jsonEncode(config);
    final result = preflightConfig(source);
    expect(result.hasErrors, isFalse);
    expect(result.isParsed, isTrue);
    expect(jsonEncode(config), source);
    expect(result.config, config);
    expect(result.issues.last.code, 'runtime_not_verified');
  });

  test('flow-style YAML with an opening brace still uses the YAML parser', () {
    const source =
        '{proxies: [], proxy-groups: [], rules: [MATCH,DIRECT], dns: {enable: true}}';
    final result = preflightConfig(source);
    expect(result.isParsed, isTrue);
    expect(result.config?['dns'], {'enable': true});
  });

  test('syntax diagnostics give a position without echoing secrets', () {
    const secret = 'fixture-token-that-must-stay-private';
    final result = preflightConfig('password: "$secret\nproxies: [');
    expect(result.hasErrors, isTrue);
    expect(result.isParsed, isFalse);
    expect(result.issues.single.line, isNotNull);
    expect(result.issues.single.message, isNot(contains(secret)));
    expect(result.issues.single.suggestion, isNot(contains(secret)));
  });

  test('invalid root and duplicate YAML mapping keys fail safely', () {
    expect(preflightConfig('- just\n- a list').hasErrors, isTrue);
    expect(preflightConfig('dns: {}\ndns: {}').hasErrors, isTrue);
  });

  test(
    'template expansion preserves literals and rejects recursive aliases',
    () {
      final literal = preflightConfig('defaults: {"<<": 42}');
      expect(literal.config?['defaults'], {'<<': 42});
      final recursive = preflightConfig('defaults: &defaults {<<: *defaults}');
      expect(recursive.hasErrors, isTrue);
      expect(recursive.isParsed, isFalse);
    },
  );

  test('duplicate names span nodes and groups', () {
    final config = exampleConfig();
    config['proxy-groups'][0]['name'] = 'node-a';
    final issues = preflightConfig(jsonEncode(config)).issues;
    expect(issues.any((issue) => issue.code == 'duplicate_name'), isTrue);
  });

  test('removed standalone proxy types are reported before Core apply', () {
    final config = exampleConfig();
    config['proxies'] = [
      for (final type in ['tor', 'psiphon', 'aether-wg'])
        {'name': 'legacy-$type', 'type': type},
      {
        'name': 'ordinary WireGuard',
        'type': 'wireguard',
        'server': 'wg.example.invalid',
        'port': 51820,
      },
    ];

    final report = preflightConfig(jsonEncode(config));

    final removedTypeIssues = report.issues
        .where((issue) => issue.code == 'removed_proxy_type')
        .toList();
    expect(removedTypeIssues, hasLength(3));
    expect(removedTypeIssues.map((issue) => issue.path), [
      'proxies[0]',
      'proxies[1]',
      'proxies[2]',
    ]);
  });

  test('missing policies, providers and rule providers are distinct', () {
    final config = exampleConfig();
    config['proxy-groups'][0]['proxies'] = ['missing'];
    config['proxy-groups'][0]['use'] = ['missing-provider'];
    config['rules'] = ['RULE-SET,missing-rule-set,Select'];
    final codes = preflightConfig(
      jsonEncode(config),
    ).issues.map((issue) => issue.code);
    expect(
      codes,
      containsAll([
        'missing_reference',
        'missing_provider',
        'missing_rule_provider',
      ]),
    );
  });

  test('unloaded provider targets remain unknown instead of invalid', () {
    final config = exampleConfig();
    config['proxy-providers'] = {
      'remote': {'type': 'http', 'url': 'https://sub.example/?token=fake'},
    };
    config['proxy-groups'][0]['proxies'] = ['remote-node'];
    config['proxy-groups'][0]['use'] = ['remote'];
    final report = preflightConfig(jsonEncode(config));
    expect(report.hasErrors, isFalse);
    expect(
      report.issues
          .where((issue) => issue.code == 'provider_reference_unknown')
          .single
          .severity,
      ConfigIssueSeverity.unknown,
    );
    expect(
      report.issues.any((issue) => issue.code == 'provider_unloaded'),
      isTrue,
    );
  });

  test('self-reference and indirect group/dialer cycles are detected', () {
    final config = exampleConfig();
    config['proxies'][0]['dialer-proxy'] = 'Select';
    config['proxy-groups'][0]['proxies'] = ['node-a', 'Select'];
    final codes = preflightConfig(
      jsonEncode(config),
    ).issues.map((issue) => issue.code);
    expect(codes, containsAll(['reference_cycle', 'self_reference']));
  });

  test('unknown rule actions never inherit a guessed target', () {
    final actual = preflightConfig(
      jsonEncode({
        'rules': ['FUTURE-RULE,something,missing'],
      }),
    );
    expect(actual.hasErrors, isFalse);
    expect(
      actual.issues.any((issue) => issue.code == 'rule_action_unknown'),
      isTrue,
    );
    expect(
      actual.issues.any((issue) => issue.code == 'missing_reference'),
      isFalse,
    );
  });

  test('logical and sub-rules use ParsedRule target parsing', () {
    final config = exampleConfig();
    config['rules'] = [
      'AND,((DOMAIN,a.example),(NETWORK,TCP)),Select',
      'SUB-RULE,(NETWORK,TCP),local',
    ];
    config['sub-rules'] = {
      'local': ['MATCH,DIRECT'],
    };
    expect(preflightConfig(jsonEncode(config)).hasErrors, isFalse);
  });

  test('sub-rule recursion and self-recursion are detected', () {
    final config = exampleConfig();
    config['sub-rules'] = {
      'first': ['SUB-RULE,(NETWORK,TCP),second'],
      'second': ['SUB-RULE,(NETWORK,TCP),first'],
      'self': ['SUB-RULE,(NETWORK,TCP),self'],
    };
    final report = preflightConfig(jsonEncode(config));
    expect(report.hasErrors, isTrue);
    expect(
      report.issues.where((issue) => issue.code == 'reference_cycle').length,
      2,
    );
  });

  test('weakly typed endpoint fields match the Core decoder', () {
    final config = exampleConfig();
    config['proxies'][0]['port'] = '443';
    config['proxies'][0]['password'] = 123456;
    config['proxies'][0]['server'] = 123;
    expect(preflightConfig(jsonEncode(config)).hasErrors, isFalse);
    config['proxies'][0]['port'] = 'invalid';
    expect(
      preflightConfig(
        jsonEncode(config),
      ).issues.any((issue) => issue.code == 'port_range'),
      isTrue,
    );
  });

  test('Hysteria2 accepts zero only with usable hopping ports', () {
    ConfigPreflightResult check(Object? ports, {Object? port = 0}) =>
        preflightConfig(
          jsonEncode({
            'proxies': [
              {
                'name': 'edge',
                'type': 'hysteria2',
                'server': 'example.invalid',
                'port': ?port,
                'ports': ports,
              },
            ],
          }),
        );

    for (final ports in ['3000-4000', '443, 500-600 / 65535', 8443]) {
      expect(check(ports).hasErrors, isFalse, reason: '$ports');
      expect(check(ports, port: '0').hasErrors, isFalse);
      expect(check(ports, port: null).hasErrors, isFalse);
    }
    for (final ports in [
      null,
      '',
      '*',
      '0',
      '-1',
      '+443',
      '443-65536',
      '443,abc',
      '4-5-6',
      List.filled(29, '443').join(','),
    ]) {
      expect(check(ports).issueCodes, contains('port_range'), reason: '$ports');
    }
    for (final port in ['invalid', -1, 65536]) {
      expect(check('3000-4000', port: port).hasErrors, isTrue);
    }
  });

  test('malformed node names and types do not throw', () {
    final config = exampleConfig();
    config['proxies'][0] = {
      'name': 123,
      'type': 'trojan',
      'dialer-proxy': 'node-b',
    };
    config['dns'] = {'enable': 'true', 'nameserver': {}};
    expect(preflightConfig(jsonEncode(config)).hasErrors, isTrue);
  });

  test('script and incomplete effective candidates are explicit unknowns', () {
    final report = preflightConfig(
      jsonEncode(exampleConfig()),
      scope: ConfigReviewScope.effectiveCandidate,
      scriptPending: true,
      effectiveConfigIncomplete: true,
    );
    expect(report.scope, ConfigReviewScope.effectiveCandidate);
    expect(report.hasErrors, isFalse);
    expect(
      report.issues.map((issue) => issue.code),
      containsAll(['script_not_executed', 'effective_config_partial']),
    );
  });

  test('display cap never hides error status', () {
    final config = exampleConfig();
    config['proxy-providers'] = {
      'remote': {'type': 'file', 'path': 'provider.yaml'},
    };
    config['rules'] = [null, ''];
    final report = preflightConfig(jsonEncode(config), maxIssues: 1);
    expect(report.issues.length, 1);
    expect(report.truncated, isTrue);
    expect(report.hasErrors, isTrue);
    expect(report.errorCount, 2);
    expect(report.totalIssues, 4);
    expect(report.issues.single.code, 'rule_type');
    expect(report.issues.single.path, 'rules[0]');
    expect(report.issueCodes, contains('provider_unloaded'));
  });

  test('display cap cannot hide cycle codes from draft validation', () {
    final config = exampleConfig();
    config['proxies'][0].remove('password');
    config['proxies'][0]['dialer-proxy'] = 'Select';
    config['proxy-groups'][0]['proxies'] = ['node-a', 'Select'];
    final report = preflightConfig(jsonEncode(config), maxIssues: 1);
    expect(report.issues.length, 1);
    expect(report.issues.first.code, 'required_text');
    expect(report.truncated, isTrue);
    expect(
      report.issueCodes,
      containsAll(['reference_cycle', 'self_reference']),
    );
  });

  test('diff separates member order, rules, DNS and overrides', () {
    final before = exampleConfig();
    final after = exampleConfig();
    after['proxy-groups'][0]['proxies'] = ['node-b', 'node-a'];
    after['rules'] = ['MATCH,DIRECT', 'DOMAIN,example.com,Select'];
    after['dns']['enable'] = false;
    final diff = diffConfigs(
      before,
      after,
      candidateOverrides: {'enabled': true},
    );
    expect(
      diff.entries.map((entry) => entry.category),
      containsAll([
        ConfigDiffCategory.members,
        ConfigDiffCategory.rules,
        ConfigDiffCategory.dns,
        ConfigDiffCategory.overrides,
      ]),
    );
    expect(
      diff.entries
          .where((entry) => entry.kind == ConfigDiffKind.reordered)
          .every((entry) => entry.orderMayAffectBehavior),
      isTrue,
    );
  });

  test('diff compares duplicate string members as a multiset', () {
    final before = exampleConfig();
    final after = exampleConfig();
    before['proxy-groups'][0]['proxies'] = ['node-a', 'node-a', 'node-b'];
    after['proxy-groups'][0]['proxies'] = ['node-b', 'node-a', 'node-a'];
    expect(
      diffConfigs(before, after).entries.single.kind,
      ConfigDiffKind.reordered,
    );

    after['proxy-groups'][0]['proxies'] = ['node-a', 'node-b', 'node-b'];
    expect(
      diffConfigs(before, after).entries.single.kind,
      ConfigDiffKind.modified,
    );
  });

  test('diff identifies format-only, no changes and added/removed nodes', () {
    final before = exampleConfig();
    expect(diffConfigs(before, exampleConfig()).hasChanges, isFalse);
    expect(
      diffConfigs(
        before,
        exampleConfig(),
        currentText: 'a',
        candidateText: 'b',
      ).formatOnly,
      isTrue,
    );
    final after = exampleConfig();
    after['proxies'].removeAt(0);
    after['proxies'].add({'name': 'new', 'type': 'direct'});
    final diff = diffConfigs(before, after);
    expect(
      diff.entries.map((entry) => entry.kind),
      containsAll([ConfigDiffKind.removed, ConfigDiffKind.added]),
    );
  });

  test('all previews redact nested secrets and report hidden changes', () {
    final before = exampleConfig();
    final after = exampleConfig();
    before['proxies'][0]['tls'] = {'private_key': 'fake-private-key-A'};
    after['proxies'][0]['tls'] = {'private_key': 'fake-private-key-B'};
    after['proxies'][0]['password'] = 'changed-password';
    after['proxies'][0]['headers'] = {'Authorization': 'Bearer private-bearer'};
    after['dns']['nameserver'] = [
      'https://user:pass@dns.example/path?token=private-query',
    ];
    final diff = diffConfigs(before, after);
    final rendered = diff.entries
        .map((entry) => '${entry.path} ${entry.before} ${entry.after}')
        .join('\n');
    for (final secret in [
      'fake-secret-A',
      'fake-secret-B',
      'fake-private-key-A',
      'fake-private-key-B',
      'changed-password',
      'private-bearer',
      'private-query',
      'user:pass',
    ]) {
      expect(rendered, isNot(contains(secret)), reason: secret);
    }
    expect(diff.entries.any((entry) => entry.secretChanged), isTrue);
  });

  test(
    'redaction covers config key spellings and URL/free text credentials',
    () {
      final value = redactConfigValue({
        'private-key': 'one',
        'private_key': 'two',
        'psk': 'three',
        'nested': [
          {'cookie': 'four'},
        ],
        'description': 'https://host/path?token=five',
        'secret-key': 'six',
      }).toString();
      for (final secret in ['one', 'two', 'three', 'four', 'five', 'six']) {
        expect(value, isNot(contains(secret)));
      }
      expect(redactConfigText('Bearer secret-value'), '[REDACTED]');
      expect(redactConfigText('password: invisible-value'), '[REDACTED]');
    },
  );

  test('large node diff counts all changes but renders a bounded subset', () {
    final current = {'proxies': <Object>[]};
    final candidate = {
      'proxies': List.generate(
        1200,
        (i) => {'name': 'node-$i', 'type': 'direct'},
      ),
    };
    final diff = diffConfigs(current, candidate, maxEntries: 25);
    expect(diff.totalChanges, 1200);
    expect(diff.entries.length, 25);
    expect(diff.truncated, isTrue);
  });

  test(
    'diff redacts escaped and overlapping values without changing inputs',
    () {
      const prefix = 'shared-value';
      const longer = '$prefix-suffix';
      const escaped = 'quoted"value\\with\n雪';
      const secrets = [prefix, longer, escaped, 'xy'];
      final before = <String, dynamic>{
        'password': secrets,
        'labels': ['before'],
        'mapped-$longer': 'before',
      };
      final after = <String, dynamic>{
        'password': secrets,
        'labels': [...secrets, 'xylophone', 'ordinary'],
        'mapped-$longer': 'after',
      };
      final original = jsonEncode([before, after]);
      final diff = diffConfigs(before, after);
      final labels = diff.entries.singleWhere(
        (entry) => entry.path == 'labels',
      );
      expect(jsonDecode(labels.after!), [
        '[REDACTED]',
        '[REDACTED]',
        '[REDACTED]',
        '[REDACTED]',
        'xylophone',
        'ordinary',
      ]);
      expect(diff.entries.last.path, 'mapped-[REDACTED]');
      expect(diff.entries.last.after, '"after"');
      expect(jsonEncode([before, after]), original);
    },
  );

  test(
    'diff keeps JSON previews valid for colliding and overlapping secrets',
    () {
      final before = {
        'token': '"abc"',
        'password': 'abc',
        'secret': 'bcde',
        'labels': ['abc', '"abc"', 'abcde'],
      };
      final after = {
        ...before,
        'labels': ['abc', '"abc"', 'abcde!', 'changed'],
      };

      final diff = diffConfigs(before, after);
      final labels = diff.entries.singleWhere(
        (entry) => entry.path == 'labels',
      );
      final preview = jsonDecode(labels.after!) as List;
      expect(preview.take(2), ['[REDACTED]', '[REDACTED]']);
      expect(preview[2], isNot(contains('abc')));
      expect(preview[2], isNot(contains('bcde')));
      expect(preview.last, 'changed');
    },
  );

  test(
    'top-level short credentials and script bodies never appear in diffs',
    () {
      final diff = diffConfigs(
        {
          'password': 'a',
          'secret': 'xy',
          'script': 'const hidden = "credential";',
        },
        {
          'password': 'b',
          'secret': 'yz',
          'script': 'const hidden = "changed";',
        },
      );
      for (final entry in diff.entries) {
        expect(entry.secretChanged, isTrue);
        expect(entry.before, '"[REDACTED]"');
        expect(entry.after, '"[REDACTED]"');
      }
    },
  );
}
