import 'dart:convert';
import 'dart:io';

import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/config_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late ConfigHistoryStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'fluxora-config-history-',
    );
    store = ConfigHistoryStore(pathProvider: () async => directory.path);
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  Profile profile({String url = 'https://one.example/sub'}) => Profile(
    id: 'profile-1',
    url: url,
    autoUpdateDuration: const Duration(days: 1),
  );

  Config config({
    Profile? source,
    Dns dns = defaultDns,
    bool overrideDns = false,
  }) => Config(
    themeProps: defaultThemeProps,
    profiles: [source ?? profile()],
    currentProfileId: 'profile-1',
    patchClashConfig: defaultClashConfig.copyWith(dns: dns),
    overrideDns: overrideDns,
  );

  OverrideData rules(String value) => OverrideData(
    enable: true,
    rule: OverrideRule(
      type: OverrideRuleType.added,
      addedRules: [Rule.value(value)],
    ),
  );

  test(
    'manual checkpoints are isolated by profile and subscription URL',
    () async {
      final source = profile();
      final checkpoint = await store.createCheckpoint(
        config(source: source),
        source.id,
      );

      expect(checkpoint.sections, containsAll(['rules', 'dns']));
      expect((await store.list(source)).single.id, checkpoint.id);
      expect(
        await store.list(profile(url: 'https://two.example/sub')),
        isEmpty,
      );

      final file = File(
        '${directory.path}${Platform.pathSeparator}config_history.json',
      );
      final text = await file.readAsString();
      expect(text, isNot(contains(source.url)));
    },
  );

  test('automatic points capture only changed user-managed sections', () async {
    final original = config();
    final changed = original.copyWith(
      profiles: [
        original.profiles.single.copyWith(
          overrideData: rules('DOMAIN,one.example,Proxy'),
        ),
      ],
      patchClashConfig: original.patchClashConfig.copyWith(
        dns: original.patchClashConfig.dns.copyWith(
          nameserver: const ['https://dns.example/dns-query'],
        ),
      ),
      overrideDns: true,
    );
    await store.recordBeforeChange(original, changed);

    final history = await store.list(original.profiles.single);
    expect(history, hasLength(1));
    expect(history.single.operation, ConfigHistoryOperation.beforeChange);
    expect(history.single.sections, containsAll(['rules', 'dns']));
    expect(history.single.overrideData, original.profiles.single.overrideData);
    expect(history.single.dns, original.patchClashConfig.dns);
    expect(history.single.overrideDns, original.overrideDns);
  });

  test(
    'subscription URL changes checkpoint under the previous identity',
    () async {
      final original = config();
      final changedProfile = original.profiles.single.copyWith(
        url: 'https://two.example/sub',
      );
      await store.recordBeforeChange(
        original,
        original.copyWith(profiles: [changedProfile]),
      );

      final previous = await store.list(original.profiles.single);
      expect(previous, hasLength(1));
      expect(previous.single.scope, store.scopeFor(original.profiles.single));
      expect(
        await store.list(changedProfile),
        isEmpty,
        reason: 'a checkpoint must not cross subscription identities',
      );
    },
  );

  test(
    'manual checkpoint refuses sensitive-only data and never persists it',
    () async {
      final source = profile().copyWith(
        overrideData: rules('DOMAIN,password:private,Proxy'),
      );
      await expectLater(
        store.createCheckpoint(
          config(
            source: source,
            dns: defaultDns.copyWith(
              nameserver: const ['https://alice:private@dns.example/query'],
            ),
          ),
          source.id,
        ),
        throwsA(isA<FormatException>()),
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}config_history.json',
      );
      expect(await file.exists(), isFalse);
    },
  );

  test('automatic point remains bounded per subscription', () async {
    final source = profile();
    for (var i = 0; i < ConfigHistoryStore.maxEntriesPerProfile + 2; i++) {
      final before = config(
        source: source.copyWith(overrideData: rules('DOMAIN,$i.example,Proxy')),
      );
      final after = config(
        source: source.copyWith(
          overrideData: rules('DOMAIN,${i + 1}.example,Proxy'),
        ),
      );
      await store.recordBeforeChange(before, after);
    }

    expect(
      await store.list(source),
      hasLength(ConfigHistoryStore.maxEntriesPerProfile),
    );
  });

  test('damaged history is rejected without being silently replaced', () async {
    final file = File(
      '${directory.path}${Platform.pathSeparator}config_history.json',
    );
    await file.writeAsString('{"version":1,"entries":"bad"}');

    await expectLater(store.list(profile()), throwsFormatException);
    await expectLater(
      store.createCheckpoint(config(), 'profile-1'),
      throwsFormatException,
    );
    expect(await file.readAsString(), '{"version":1,"entries":"bad"}');
  });

  test('snapshots survive decoding and keep only versioned values', () async {
    final source = profile();
    final next = source.copyWith(
      overrideData: rules('DOMAIN,example.com,Proxy'),
    );
    final checkpoint = await store.createCheckpoint(
      config(source: next),
      source.id,
      operation: ConfigHistoryOperation.manual,
    );

    final decoded = ConfigHistorySnapshot.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(jsonEncode(checkpoint.toJson())) as Map,
      ),
    );
    expect(decoded.overrideData, next.overrideData);
    expect(decoded.source, 'manual-checkpoint');
    expect(decoded.operation, ConfigHistoryOperation.manual);
  });

  test('malformed DNS history is rejected instead of becoming defaults', () {
    final source = profile();
    final checkpoint = ConfigHistorySnapshot(
      id: 'history-dns',
      scope: store.scopeFor(source),
      createdAt: DateTime.now().toUtc(),
      operation: ConfigHistoryOperation.manual,
      source: 'manual-checkpoint',
      dns: defaultDns,
      overrideDns: true,
    ).toJson();
    checkpoint['dns'] = {'nameserver': 7};

    expect(
      () =>
          ConfigHistorySnapshot.fromJson(Map<String, dynamic>.from(checkpoint)),
      throwsFormatException,
    );
  });

  test(
    'partial sections and duplicate IDs cannot become valid snapshots',
    () async {
      final target = profile();
      final saved = await store.createCheckpoint(config(), target.id);
      final encoded = jsonDecode(jsonEncode(saved)) as Map<String, dynamic>;
      for (final section in ['dns', 'overrideData']) {
        expect(
          () => ConfigHistorySnapshot.fromJson({...encoded, section: {}}),
          throwsFormatException,
        );
      }
      final file = File('${directory.path}/config_history.json');
      await file.writeAsString(
        jsonEncode({
          'version': 1,
          'entries': [encoded, encoded],
        }),
      );
      await expectLater(store.list(target), throwsFormatException);
    },
  );

  test(
    'opaque DNS paths, query keys and rule credentials are not retained',
    () async {
      final target = profile();
      for (final endpoint in [
        'https://dns.example/synthetic-secret',
        'https://dns.example/dns-query?client=synthetic-secret',
        'https://dns.example/dns-query#key=synthetic-secret',
      ]) {
        final saved = await store.createCheckpoint(
          config(dns: defaultDns.copyWith(nameserver: [endpoint])),
          target.id,
        );
        expect(saved.sections, {'rules'});
      }
      for (final value in [
        'DOMAIN,example.test,Bearer synthetic-secret',
        'DOMAIN,example.test,cookie=synthetic-secret',
        'DOMAIN,example.test,https://example.test/synthetic-secret',
      ]) {
        final saved = await store.createCheckpoint(
          config(source: target.copyWith(overrideData: rules(value))),
          target.id,
        );
        expect(saved.sections, {'dns'});
      }
      expect(
        await File('${directory.path}/config_history.json').readAsString(),
        isNot(contains('synthetic-secret')),
      );
    },
  );

  test(
    'size budget retires oldest and an oversize write preserves history',
    () async {
      final target = profile();
      final file = File('${directory.path}/config_history.json');
      final large = config(
        source: target.copyWith(
          overrideData: rules('DOMAIN,${'x' * 235000}.example,Proxy'),
        ),
      );
      final first = await store.createCheckpoint(large, target.id);
      for (var i = 0; i < 8; i++) {
        await store.createCheckpoint(large, target.id);
      }
      final history = await store.list(target);
      expect(history, hasLength(8));
      expect(history.map((s) => s.id), isNot(contains(first.id)));
      expect(
        await file.length(),
        lessThanOrEqualTo(ConfigHistoryStore.maxFileBytes),
      );
      final previous = await file.readAsString();
      await expectLater(
        store.createCheckpoint(
          config(
            source: target.copyWith(
              overrideData: rules(
                'x' * (ConfigHistoryStore.maxSnapshotBytes + 100),
              ),
            ),
          ),
          target.id,
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await file.readAsString(), previous);
    },
  );

  test('deleting and clearing use both subscription ID and URL', () async {
    final a = profile();
    final b = profile(url: 'https://two.example/sub');
    final first = await store.createCheckpoint(config(source: a), a.id);
    await store.createCheckpoint(config(source: b), b.id);
    await store.delete(b, first.id);
    await store.clear(b);
    expect(await store.list(b), isEmpty);
    expect((await store.list(a)).single.id, first.id);
  });
}
