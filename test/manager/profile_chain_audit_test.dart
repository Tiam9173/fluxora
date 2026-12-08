import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';

Map<String, dynamic> _source() => {
  'proxy-providers': <String, dynamic>{},
  'proxies': [
    for (final name in ['Entry', 'Other', 'Exit'])
      {'name': name, 'type': 'socks5', 'server': 'localhost', 'port': 1080},
  ],
  'proxy-groups': [
    {
      'name': 'EntryGroup',
      'type': 'select',
      'proxies': ['Entry'],
    },
    {
      'name': 'Main',
      'type': 'select',
      'proxies': ['Other', 'Exit'],
    },
  ],
  'rules': ['MATCH,Main'],
};

void main() {
  final manager = ProfileChainManager();
  const id = 'node-chain-audit';
  Future<void> configure({String? pre, String? exit}) => manager.updateChain(
    id,
    (_) => ProfileChainConfig(profileId: id, preProxy: pre, landingProxy: exit),
    save: false,
    reloadCore: false,
  );

  test(
    'editor preview uses runtime topology without publishing or mutating source',
    () async {
      await configure(pre: 'Entry', exit: 'Exit');
      final raw = _source();
      final before = jsonEncode(raw);
      const draft = ProfileChainConfig(
        profileId: id,
        preProxy: 'EntryGroup',
        landingProxy: 'Exit',
      );
      final preview = manager.previewChain(raw, draft);
      expect(jsonEncode(raw), before);
      expect(manager.getChain(id).preProxy, 'Entry');
      await configure(pre: draft.preProxy, exit: draft.landingProxy);
      final runtime = _source();
      manager.applyToClashConfig(runtime, id);
      expect(preview, runtime);
    },
  );

  test(
    'invalid editor preview cannot damage source or saved bindings',
    () async {
      await configure(pre: 'Entry');
      final raw = _source();
      final before = jsonEncode(raw);
      expect(
        () => manager.previewChain(
          raw,
          const ProfileChainConfig(profileId: id, preProxy: 'Missing'),
        ),
        throwsFormatException,
      );
      expect(jsonEncode(raw), before);
      expect(manager.getChain(id).preProxy, 'Entry');
    },
  );

  for (final kind in ['proxy', 'group']) {
    test(
      'profile chain rejects a generated $kind name collision without mutation',
      () async {
        await configure(pre: 'Entry', exit: 'Exit');
        final raw = _source();
        (raw[kind == 'proxy' ? 'proxies' : 'proxy-groups'] as List).add(
          kind == 'proxy'
              ? {
                  'name': 'Other ➜ Exit',
                  'type': 'socks5',
                  'server': 'user.example',
                  'port': 8443,
                }
              : {
                  'name': 'Other ➜ Exit',
                  'type': 'select',
                  'proxies': ['Entry'],
                },
        );
        final before = jsonEncode(raw);
        expect(
          () => manager.applyToClashConfig(raw, id),
          throwsFormatException,
        );
        expect(jsonEncode(raw), before);
      },
    );
  }

  test(
    'landing injection cannot feed its entry group back into itself',
    () async {
      await configure(pre: 'EntryGroup', exit: 'Exit');
      final raw = _source();
      manager.applyToClashConfig(raw, id);
      final groups = raw['proxy-groups'] as List;
      expect(groups.first['proxies'], ['Entry']);
      expect(groups.last['proxies'], contains('Other ➜ Exit'));
      const fixtureDir = String.fromEnvironment('PROVIDER_ROUTE_FIXTURES');
      if (fixtureDir.isNotEmpty) {
        final directory = await Directory(fixtureDir).create(recursive: true);
        await File(
          '${directory.path}/profile-pre-and-landing.json',
        ).writeAsString(jsonEncode(raw));
      }
    },
  );

  test('disabling a profile chain restores the original map', () async {
    final raw = _source();
    final before = jsonEncode(raw);
    await configure(pre: 'EntryGroup', exit: 'Exit');
    manager.applyToClashConfig(raw, id);
    await configure();
    manager.applyToClashConfig(raw, id);
    expect(jsonEncode(raw), before);
  });
}
