import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/services/provider_updates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _old = 'proxies: [{name: original, type: direct}]';
const _new = 'proxies: [{name: replacement, type: direct}]';

class _Core implements ClashCore {
  _Core(this.cache)
    : provider = ExternalProvider(
        name: 'sample',
        type: 'Proxy',
        vehicleType: 'HTTP',
        path: cache.path,
        count: 1,
        updateAt: DateTime.utc(2026),
      );

  final File cache;
  ExternalProvider provider;
  String runtime = _old;
  final calls = <String>[];
  Future<String> Function(String data)? onSideLoad;
  int missedReads = 0;
  Future<void> Function()? beforeRead;
  bool remoteUpdates = true;

  @override
  Future<ExternalProvider?> getExternalProvider(String name) async {
    await beforeRead?.call();
    if (missedReads > 0) {
      missedReads--;
      return null;
    }
    return provider;
  }

  Future<String> accept(String data) async {
    // Match Fetcher.loadBuf: same hash updates the clock only.
    if (data != runtime) await cache.writeAsString(data);
    runtime = data;
    provider = provider.copyWith(
      updateAt: provider.updateAt.add(const Duration(seconds: 1)),
    );
    return '';
  }

  @override
  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    calls.add(data);
    return (onSideLoad ?? accept)(data);
  }

  @override
  Future<String> updateExternalProvider({required String providerName}) async {
    if (remoteUpdates) return accept(_new);
    return '';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call');
}

void main() {
  late Directory home;
  late File cache;
  late _Core core;
  late ProviderUpdates updates;
  late ExternalProvider source;
  late bool current;

  setUp(() async {
    home = await Directory.systemTemp.createTemp('provider_update_');
    cache = File(
      p.join(home.path, 'profiles', 'providers', 'fixture', 'proxies', 'cache'),
    );
    await cache.create(recursive: true);
    await cache.writeAsString(_old);
    core = _Core(cache);
    updates = ProviderUpdates(core, home: home.path);
    source = core.provider;
    current = true;
  });

  tearDown(() => home.delete(recursive: true));

  Future<ExternalProvider> replace([String content = _new]) => updates.run(
    source,
    isCurrent: () => current,
    upload: utf8.encode(content),
  );

  List<String> snapshots() => Directory(p.join(home.path, '.provider-recovery'))
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.readAsStringSync())
      .toList();

  for (final (label, bytes, name) in [
    ('empty', <int>[], 'cache'),
    ('whitespace', utf8.encode(' \r\n '), 'cache'),
    ('HTML', utf8.encode('\ufeff \n<html>error</html>'), 'cache'),
    ('invalid UTF-8', [0xc3, 0x28], 'cache'),
    ('NUL', utf8.encode('a\x00b'), 'cache'),
    ('MRS signature', utf8.encode('MRS\x01data'), 'cache'),
    ('MRS extension', utf8.encode(_new), 'rules.MRS'),
  ]) {
    test('rejects $label before writing or invoking Core', () async {
      await expectLater(
        updates.run(
          source,
          isCurrent: () => true,
          upload: bytes,
          filename: name,
        ),
        throwsA(ProviderUpdateError.unsupported),
      );
      expect(core.calls, isEmpty);
      expect(await cache.readAsString(), _old);
    });
  }

  test('only allows rollback-safe targets and previous payloads', () async {
    for (final item in [
      source.copyWith(path: p.join(home.path, 'unrelated')),
      source.copyWith(path: 'profiles/providers/fixture/cache'),
      source.copyWith(vehicleType: 'Inline'),
      source.copyWith(type: 'Rule'),
      source.copyWith(path: '${cache.path}.mrs'),
    ]) {
      await expectLater(
        updates.run(item, isCurrent: () => true, upload: utf8.encode(_new)),
        throwsA(ProviderUpdateError.unsupported),
      );
    }
    await cache.writeAsBytes([0xff]);
    await expectLater(replace(), throwsA(ProviderUpdateError.unsupported));
    expect(await cache.readAsBytes(), [0xff]);
    expect(core.calls, isEmpty);
  });

  test('preserves BOM and original until confirmed by Core and disk', () async {
    late String beforeCall;
    late List<String> duringCall;
    core.onSideLoad = (data) async {
      beforeCall = await cache.readAsString();
      duringCall = snapshots();
      return core.accept(data);
    };
    const text = '\ufeff$_new';
    final result = await replace(text);
    expect(beforeCall, _old);
    expect(duringCall, [_old]);
    expect(result.updateAt, isNot(source.updateAt));
    expect(core.runtime, text);
    expect(await cache.readAsBytes(), utf8.encode(text));
    expect(snapshots(), isEmpty);
  });

  test(
    'rejects explicit and swallowed Core errors without leaking them',
    () async {
      for (final response in ['synthetic sensitive error', '']) {
        core.onSideLoad = (_) async => response;
        await expectLater(replace(), throwsA(ProviderUpdateError.rejected));
        expect(await cache.readAsString(), _old);
        expect(core.runtime, _old);
        expect(snapshots(), isEmpty);
      }
    },
  );

  test('repairs a truncated cache after a failed Core disk write', () async {
    core.onSideLoad = (data) async {
      if (data == _old) return core.accept(data);
      await cache.writeAsString(data.substring(0, 5));
      throw const FileSystemException('synthetic partial write');
    };
    await expectLater(replace(), throwsA(ProviderUpdateError.rejected));
    expect(core.calls, [_new, _old]);
    expect(core.runtime, _old);
    expect(await cache.readAsString(), _old);
    expect(snapshots(), isEmpty);
  });

  test('compensates and checks both sides after a missed readback', () async {
    core.onSideLoad = (data) async {
      if (data == _new) core.missedReads = 1;
      return core.accept(data);
    };
    await expectLater(replace(), throwsA(ProviderUpdateError.rejected));
    expect(core.calls, [_new, _old]);
    expect(await cache.readAsString(), _old);
    expect(core.runtime, _old);
    expect(snapshots(), isEmpty);
  });

  test(
    'does not claim recovery if compensation was silently refused',
    () async {
      core.onSideLoad = (data) async {
        if (data == _old) return '';
        core.missedReads = 1;
        return core.accept(data);
      };
      await expectLater(replace(), throwsA(ProviderUpdateError.unverified));
      expect(core.runtime, _new);
      expect(await cache.readAsString(), _new);
      expect(snapshots(), [_old]);
    },
  );

  test(
    'reverts a runtime-only change when the disk commit did not land',
    () async {
      core.onSideLoad = (data) async {
        if (data == _old) return core.accept(data);
        core.runtime = data;
        core.provider = source.copyWith(
          updateAt: source.updateAt.add(const Duration(seconds: 1)),
        );
        return '';
      };
      await expectLater(replace(), throwsA(ProviderUpdateError.rejected));
      expect(core.calls, [_new, _old]);
      expect(await cache.readAsString(), _old);
      expect(core.runtime, _old);
      expect(snapshots(), isEmpty);
    },
  );

  test('does not replace a disk change while preparing a snapshot', () async {
    var reads = 0;
    core.beforeRead = () async {
      if (++reads == 2) await cache.writeAsString('other writer');
    };
    await expectLater(replace(), throwsA(ProviderUpdateError.unverified));
    expect(core.calls, isEmpty);
    expect(await cache.readAsString(), 'other writer');
    expect(snapshots(), [_old]);
  });

  test(
    'a shorter independently accepted version is not a partial write',
    () async {
      final shorter = _new.substring(0, 5);
      core.onSideLoad = (_) => core.accept(shorter);
      await expectLater(replace(), throwsA(ProviderUpdateError.unverified));
      expect(core.calls, [_new]);
      expect(await cache.readAsString(), shorter);
      expect(core.runtime, shorter);
      expect(snapshots(), [_old]);
    },
  );

  test('never replays stale bytes over another writer', () async {
    core.onSideLoad = (_) => core.accept('unrelated');
    await expectLater(replace(), throwsA(ProviderUpdateError.unverified));
    expect(core.calls, [_new]);
    expect(await cache.readAsString(), 'unrelated');
    expect(snapshots(), [_old]);
  });

  test(
    'interruption preserves the original and warns before another write',
    () async {
      core.onSideLoad = (data) async {
        current = false;
        return core.accept(data);
      };
      await expectLater(replace(), throwsA(ProviderUpdateError.unverified));
      expect(snapshots(), [_old]);
      updates = ProviderUpdates(core, home: home.path);
      core.onSideLoad = null;
      current = true;
      await expectLater(replace(), throwsA(ProviderUpdateError.interrupted));
      expect(core.calls, [_new]);
      expect(await cache.readAsString(), _new);
      expect(snapshots(), [_old]);
      await replace(_old);
      expect(core.calls, [_new, _old]);
      expect(snapshots(), [_old]);
    },
  );

  test(
    'serializes rapid replacements and snapshots latest good data',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final versions = <String>[];
      core.onSideLoad = (data) async {
        versions.add(snapshots().single);
        if (!entered.isCompleted) {
          entered.complete();
          await release.future;
        }
        return core.accept(data);
      };
      final first = replace();
      await entered.future;
      final second = replace(_old);
      await Future<void>.delayed(Duration.zero);
      expect(core.calls, [_new]);
      release.complete();
      await Future.wait([first, second]);
      expect(versions, [_old, _new]);
      expect(await cache.readAsString(), _old);
      expect(snapshots(), isEmpty);
    },
  );

  test(
    'only reports confirmed rule updates even with a stale UI snapshot',
    () async {
      source = core.provider = source.copyWith(type: 'Rule');
      final updated = await updates.run(source, isCurrent: () => true);
      expect(updated.type, 'Rule');
      expect(updated.updateAt, isNot(source.updateAt));
      core.remoteUpdates = false;
      await expectLater(
        updates.run(source, isCurrent: () => true),
        throwsA(ProviderUpdateError.unverified),
      );
    },
  );
}
