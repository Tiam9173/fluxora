import 'dart:convert';
import 'dart:io';
import 'package:code_forge/code_forge.dart' show RustLib;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/js_runtime_manager.dart';
import 'package:fluxora/common/provider_script.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const dll = String.fromEnvironment('SCRIPT_DLL');
  const reference = String.fromEnvironment('PROVIDER_SCRIPT_REFERENCE');
  const referenceConfig = String.fromEnvironment('PROVIDER_CONFIG_REFERENCE');
  final available = dll.isNotEmpty && File(dll).existsSync();
  setUpAll(() async {
    if (available) {
      await RustLib.init(externalLibrary: ExternalLibrary.open(dll));
    }
  });
  final nodes = [
    {
      'name': '香港 HK 01',
      'type': 'trojan',
      'server': 'tls.example.test',
      'port': 443,
      'password': 'fixture',
      'sni': 'tls.example.test',
      'skip-cert-verify': false,
    },
    {
      'name': '新加坡 SG 02',
      'type': 'ss',
      'server': 'ss.example.test',
      'port': 443,
      'cipher': 'aes-128-gcm',
      'password': 'fixture',
    },
  ];
  test('script diagnostics redact nested provider values and links', () {
    final config = <String, dynamic>{
      'proxy-providers': {
        'fixture': {'payload': nodes},
      },
    };
    expect(
      redactConfigDiagnostic('startup rejected', config),
      'startup rejected',
    );
    expect(redactConfigDiagnostic('failed: fixture', config), '[REDACTED]');
    expect(
      redactConfigDiagnostic('failed: https://secret.invalid/?id=abc', config),
      'failed: [REDACTED]',
    );
    expect(redactConfigDiagnostic('${'x' * 509}fixture', config), '[REDACTED]');
  });

  test(
    'native script logs and errors never echo credentials or source excerpts',
    () async {
      final messages = <String>[];
      final original = debugPrint;
      addTearDown(() => debugPrint = original);
      debugPrint = (String? text, {int? wrapWidth}) => messages.add(text ?? '');
      final config = <String, dynamic>{'proxies': nodes};
      final output = await JavaScriptRuntimeManager.evaluateScript(
        '''function main(c) {
          console.warn(c.proxies[0].password, 'https://secret.invalid/token');
          console.log(c.proxies[0].password.slice(0, 4));
          return c;
        }''',
        config,
      );
      expect(output['proxies'], nodes);
      expect(messages.join(), contains('warn: 1'));
      expect(messages.join(), contains('log: 1'));
      await expectLater(
        JavaScriptRuntimeManager.evaluateScript('''// private-source-marker
          function main(c) {
            console.error(c.proxies);
            throw new Error('rejected ' + c.proxies[0].password);
          }''', config),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(
              startsWith('JS Script Error: runtime'),
              contains('[REDACTED]'),
              isNot(contains('fixture')),
              isNot(contains('private-source-marker')),
            ),
          ),
        ),
      );
      await expectLater(
        JavaScriptRuntimeManager.extractScriptOptions(
          "throw new Error('https://secret.invalid/private-source-marker')",
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(startsWith('runtime'), isNot(contains('secret.invalid'))),
          ),
        ),
      );
      expect(messages.join(), contains('error: 1'));
      for (final marker in [
        'fixt',
        'secret.invalid',
        'private-source-marker',
      ]) {
        expect(messages.join(), isNot(contains(marker)));
      }
    },
    skip: !available,
  );

  test(
    'native script errors retain only the fixed provider retry signal',
    () async {
      for (final (marker, expectedSignal) in [
        ('未找到任何代理节点', '未找到任何代理节点'),
        ('No proxies', 'no proxies'),
        ('no proxy nodes', 'no proxy nodes'),
      ]) {
        await expectLater(
          JavaScriptRuntimeManager.evaluateScript(
            "function main(c) { throw new Error('$marker'); }",
            {'proxies': nodes},
          ),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              allOf(contains(expectedSignal), isNot(contains('fixture'))),
            ),
          ),
        );
      }
      var providerReads = 0;
      await expectLater(
        evaluateProviderScript(
          {
            'proxies': nodes,
            'proxy-providers': {
              'fixture': {'type': 'inline', 'payload': nodes},
            },
          },
          (input) => JavaScriptRuntimeManager.evaluateScript(
            "function main(c) { throw new Error('ordinary failure'); }",
            input,
          ),
          (_) async {
            providerReads++;
            return nodes;
          },
        ),
        throwsA(isA<StateError>()),
      );
      expect(providerReads, 0);
    },
    skip: !available,
  );

  test(
    'native runtime receives provider nodes without altering source',
    () async {
      final config = <String, dynamic>{
        'proxy-providers': {
          'fixture': {'type': 'inline', 'payload': nodes},
        },
      };
      const script = '''function main(config) {
      if (!config.proxies || !config.proxies.length) throw new Error('no proxy nodes');
      return {proxies:config.proxies, 'proxy-groups':[{name:'PROXY',type:'select',proxies:config.proxies.map(p=>p.name)}]};
    }''';
      final output = await evaluateProviderScript(
        config,
        (input) => JavaScriptRuntimeManager.evaluateScript(script, input),
        (_) async => nodes,
      );
      expect(output['proxies'], hasLength(2));
      expect((output['proxies'] as List).first['sni'], 'tls.example.test');
      expect(config.containsKey('proxies'), false);
    },
    skip: !available,
  );

  test(
    'provider-aware script preserves manual and provider sources without reads',
    () async {
      final config = <String, dynamic>{
        'proxies': [
          {
            'name': 'Manual',
            'type': 'socks5',
            'server': '127.0.0.1',
            'port': 1080,
          },
        ],
        'proxy-providers': {
          'fixture': {'type': 'inline', 'payload': nodes},
        },
      };
      final output = await evaluateProviderScript(
        config,
        (input) => JavaScriptRuntimeManager.evaluateScript(
          "function main(c) { c['proxy-groups'] = [{name:'Select', type:'select', proxies:c.proxies.map(p=>p.name), use:Object.keys(c['proxy-providers'])}]; return c; }",
          input,
        ),
        (_) async => throw StateError('Unexpected provider read'),
      );
      expect((output['proxies'] as List).single['name'], 'Manual');
      expect((output['proxy-providers'] as Map).keys, ['fixture']);
      expect((output['proxy-groups'] as List).single['use'], ['fixture']);
    },
    skip: !available,
  );

  test(
    'unsupported manual node does not prevent script provider recovery',
    () async {
      final config = <String, dynamic>{
        'proxies': [
          {
            'name': 'Manual',
            'type': 'socks5',
            'server': '127.0.0.1',
            'port': 1080,
          },
        ],
        'proxy-providers': {
          'fixture': {'type': 'inline', 'payload': nodes},
        },
      };
      var reads = 0;
      var calls = 0;
      const script = '''function main(c) {
  const proxies = (c.proxies || []).filter(p => p.type === 'trojan');
  if (!proxies.length) throw new Error('no proxy nodes');
  return {proxies, 'proxy-groups':[{name:'Select',type:'select',proxies:proxies.map(p=>p.name)}]};
}''';
      final output = await evaluateProviderScript(
        config,
        (input) {
          calls++;
          return JavaScriptRuntimeManager.evaluateScript(script, input);
        },
        (_) async {
          reads++;
          return nodes;
        },
      );
      expect(reads, 1);
      expect(calls, 2);
      expect((output['proxies'] as List).single['name'], '香港 HK 01');
      expect((config['proxies'] as List).single['name'], 'Manual');
      expect(config['proxy-providers'], isNotEmpty);
    },
    skip: !available,
  );

  test(
    'user reference script supports provider-only subscription structure',
    () async {
      final config =
          jsonDecode(await File(referenceConfig).readAsString())
              as Map<String, dynamic>;
      final script = await File(reference).readAsString();
      final output = await evaluateProviderScript(
        config,
        (input) => JavaScriptRuntimeManager.evaluateScript(script, input),
        (_) async => nodes,
      );
      final proxies = output['proxies'] as List;
      expect(proxies.where((p) => p['type'] != 'direct'), hasLength(2));
      expect(proxies.where((p) => p['type'] == 'direct'), hasLength(5));
      final groups = output['proxy-groups'] as List;
      final valid = {
        'DIRECT',
        'REJECT',
        'REJECT-DROP',
        'PASS',
        'COMPATIBLE',
        ...proxies.map((p) => p['name']),
        ...groups.map((g) => g['name']),
      };
      for (final group in groups) {
        for (final member in group['proxies'] as List? ?? []) {
          expect(
            valid.contains(member),
            true,
            reason: 'group ${group['name']} refers to missing node $member',
          );
        }
      }
      expect(proxies.first['server'], 'tls.example.test');
      expect(proxies.first['sni'], 'tls.example.test');
      expect(proxies.first['skip-cert-verify'], isNot(true));
    },
    skip: !available || reference.isEmpty || referenceConfig.isEmpty,
  );
}
