import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/manual_proxy_helper.dart';

import '../../tool/performance/node_fixture.dart';
import '../../tool/performance/node_import_benchmark.dart';
import '../support/manual_profile_fixture.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:yaml/yaml.dart';

class _BlockingValidationCore extends Fake implements ClashHandlerInterface {
  final entered = Completer<void>();
  final release = Completer<void>();
  int validations = 0;

  @override
  Future<String> validateConfig(String config, {String? ageSecretKey}) async {
    validations++;
    if (!entered.isCompleted) entered.complete();
    await release.future;
    return '';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final count in [100, 1000, 5000]) {
    test('asynchronous import preserves $count JSON and YAML nodes', () async {
      final fixture = NodeScaleFixture(count);
      for (final text in [fixture.json, fixture.yaml]) {
        expect(
          await ManualProxyHelper.parseMultipleLinksAsync(text),
          ManualProxyHelper.parseMultipleLinks(text),
        );
      }
    });
  }

  test(
    'large share-link input retains order and malformed-line behavior',
    () async {
      final text = List.generate(
        1200,
        (i) => 'trojan://synthetic-only@node-$i.example.invalid:443#Node-$i',
      ).join('\n');
      final mixed = '$text\nnot a link\njuicity://unsupported.example.invalid';
      expect(mixed.length, greaterThan(64 * 1024));
      final parsed = await ManualProxyHelper.parseMultipleLinksAsync(mixed);
      expect(parsed, ManualProxyHelper.parseMultipleLinks(mixed));
      expect(parsed, hasLength(1200));
      expect(ManualProxyHelper.containsUnsupportedLinks(mixed), isTrue);
    },
  );

  test(
    'empty, invalid, and unsupported structured input keep parser semantics',
    () async {
      for (final text in [
        '',
        'not a link',
        '{invalid',
        '${' ' * (64 * 1024)}{invalid',
        '{"name":"unsupported","type":"juicity"}',
      ]) {
        expect(
          await ManualProxyHelper.parseMultipleLinksAsync(text),
          ManualProxyHelper.parseMultipleLinks(text),
        );
      }
    },
  );

  test(
    '64 KiB worker threshold is UTF-16 code units rather than UTF-8 bytes',
    () {
      final below = List.filled(64 * 1024 - 1, 'a').join();
      final at = List.filled(64 * 1024, 'a').join();
      expect(ManualProxyHelper.usesImportIsolate(below), isFalse);
      expect(ManualProxyHelper.usesImportIsolate(at), isTrue);
      final multilingual = List.filled(32 * 1024, '界').join();
      expect(utf8.encode(multilingual).length, greaterThanOrEqualTo(64 * 1024));
      expect(multilingual.length, lessThan(64 * 1024));
      expect(ManualProxyHelper.usesImportIsolate(multilingual), isFalse);
    },
  );

  for (final size in [32, 48, 63, 64, 65, 96, 128, 256, 1024, 5120]) {
    test('synthetic boundary fixtures are exactly $size KiB', () {
      for (final format in ['yaml', 'json', 'share', 'mixed']) {
        for (final alphabet in ['ascii', 'chinese', 'emoji']) {
          final fixture = nodeImportFixture(size, format, alphabet);
          expect(utf8.encode(fixture.text).length, size * 1024);
          expect(fixture.nodes, greaterThan(0));
        }
      }
    });
  }

  for (final format in ['yaml', 'json', 'share', 'mixed']) {
    for (final alphabet in ['ascii', 'chinese', 'emoji']) {
      test(
        'prepared $format/$alphabet retains scan and parser semantics',
        () async {
          for (final size in [32, 63, 64, 65, 128]) {
            final fixture = nodeImportFixture(size, format, alphabet);
            final result = await ManualProxyHelper.prepareImport(fixture.text);
            expect(
              result.proxies,
              ManualProxyHelper.parseMultipleLinks(fixture.text),
            );
            expect(result.proxies.length, fixture.nodes);
            expect(result.unsupported, format == 'mixed');
          }
        },
      );
    }
  }

  group('full import publication', () {
    late ManualProfileFixture fixture;
    final addition = <String, dynamic>{
      'name': 'new-node',
      'type': 'socks5',
      'server': 'synthetic.example.invalid',
      'port': 1080,
    };
    setUp(() async {
      fixture = ManualProfileFixture('node-import-async');
      await fixture.init();
      await fixture.seed(3);
    });
    tearDown(() => fixture.dispose());

    test('queued import rechecks identity before it starts', () async {
      final core = _BlockingValidationCore();
      clashCore.clashInterface = core;
      final first = ManualProxyHelper.addOrUpdateProxiesToProfile(
        fixture.profile,
        [addition],
      );
      await core.entered.future;
      var current = true;
      final second = ManualProxyHelper.addOrUpdateProxiesToProfile(
        fixture.profile,
        [
          {...addition, 'name': 'stale-node'},
        ],
        stillCurrent: () async => current,
      );
      final rejected = expectLater(second, throwsStateError);
      current = false;
      core.release.complete();
      await first;
      await rejected;
      final names = (await ManualProxyHelper.getProfileProxies(
        fixture.profile,
      )).map((node) => node['name']);
      expect(names, contains('new-node'));
      expect(names, isNot(contains('stale-node')));
      expect(core.validations, 1);
    });

    test(
      'cancel during validation leaves profile and manual store intact',
      () async {
        final core = _BlockingValidationCore();
        clashCore.clashInterface = core;
        final before = await fixture.configFile.readAsString();
        final store = await fixture.storeFile.readAsString();
        var current = true;
        final pending = ManualProxyHelper.addOrUpdateProxiesToProfile(
          fixture.profile,
          [addition],
          stillCurrent: () async => current,
        );
        final rejected = expectLater(pending, throwsStateError);
        await core.entered.future;
        current = false;
        core.release.complete();
        await rejected;
        expect(await fixture.configFile.readAsString(), before);
        expect(await fixture.storeFile.readAsString(), store);
      },
    );

    test(
      'last occurrence and group prepend order retain import semantics',
      () async {
        await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          {...addition, 'name': 'node-1', 'port': 1001},
          {...addition, 'name': 'B'},
          {...addition, 'name': 'node-1', 'port': 1002},
          {...addition, 'name': 'C'},
        ]);
        final config = loadYaml(await fixture.configFile.readAsString()) as Map;
        final nodes = (config['proxies'] as List).cast<Map>();
        expect(nodes.map((node) => node['name']), [
          'node-0',
          'node-2',
          'B',
          'node-1',
          'C',
        ]);
        expect(
          nodes.firstWhere((node) => node['name'] == 'node-1')['port'],
          1002,
        );
        expect((config['proxy-groups'] as List).single['proxies'], [
          'C',
          'B',
          'DIRECT',
          'node-0',
          'node-1',
          'node-2',
        ]);
        expect((await fixture.readStore()).map((node) => node['name']), [
          'node-0',
          'node-2',
          'B',
          'node-1',
          'C',
        ]);
      },
    );

    test(
      'manual store keeps retired inputs while replacing supported nodes',
      () async {
        await ManualProxyHelper.addOrUpdateProxiesToProfile(fixture.profile, [
          {...addition, 'name': 'same', 'type': 'tor'},
          {...addition, 'name': 'B'},
          {...addition, 'name': 'same', 'port': 1002},
        ]);
        final store = await fixture.readStore();
        expect(
          store
              .where((node) => node['name'] == 'same')
              .map((node) => node['type']),
          ['tor', 'socks5'],
        );
      },
    );
  });
}
