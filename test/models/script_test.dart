import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Test-only: both are transitive dependencies of `path_provider`. Without a
// working platform the `appPath` singleton throws from `getDownloadsDirectory`
// (macOS-only in the platform interface) the first time it is touched.
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/state.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.dir);

  final Directory dir;

  @override
  Future<String?> getTemporaryPath() async => dir.path;

  @override
  Future<String?> getApplicationSupportPath() async => dir.path;

  @override
  Future<String?> getLibraryPath() async => dir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => dir.path;

  @override
  Future<String?> getDownloadsPath() async => dir.path;
}

/// P1 ② — script content externalization. The migration, the atomic store and
/// the id-escape guard all live in the model, so they are tested directly;
/// the side files are redirected into a temp dir underneath `appPath`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('fluxora_scripts_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(home);
    // Let the singleton finish its own init (it completes `dataDir` from the
    // platform once), then redirect the directory into the sandbox — replacing
    // it earlier would race the init callback.
    await appPath.dataDir.future;
    appPath.dataDir = Completer<Directory>()..complete(home);
  });

  tearDownAll(() async {
    await home.delete(recursive: true);
  });

  test('legacy inline content moves to files and leaves the config', () async {
    final large = 'x' * 100000;
    final legacy = ScriptProps.fromJson({
      'currentId': 'a',
      'scripts': [
        {
          'id': 'a',
          'label': 'A',
          'content': '// Compatible_With_Fluxora\nfunction main(c){return c}',
        },
        {'id': 'b', 'label': 'B', 'content': large},
      ],
    });

    final props = await legacy.externalize();

    expect(props.currentId, 'a');
    expect(props.scripts.every((script) => script.content.isEmpty), isTrue);
    // The whole point: the config JSON no longer carries the payload.
    expect(json.encode(props).length, lessThan(600));
    expect(props.scripts[0].compatible, isTrue);
    expect(props.scripts[0].isCompatibleWithFluxora, isTrue);
    expect(props.scripts[1].compatible, isFalse);
    expect(props.scripts[1].volatile, isFalse);
    expect(props.scripts[1].digest, large.toMd5());
    expect(await props.scripts[1].readContent(), large);
    // Idempotent: a second migrate is a no-op.
    expect(await props.externalize(), same(props));
  });

  test('saved content is read back and tracked by digest', () async {
    final draft = Script.create(label: 'C');
    final first = await draft.writeContent('function main(c){return c}');
    final second = await first.writeContent('function main(c){return {}}');

    final timed = await Script.create(
      label: 'D',
    ).writeContent('const now = new Date()');

    expect(first.content, isEmpty);
    expect(first.volatile, isFalse);
    expect(timed.volatile, isTrue);
    expect(second.digest, isNot(first.digest));
    expect(await second.readContent(), 'function main(c){return {}}');

    await second.deleteContent();

    expect(
      await File(await appPath.getScriptPath(second.id)).exists(),
      isFalse,
    );
    expect(await second.readContent(), isEmpty);
  });

  test(
    'cold restore recognizes an existing script and keeps its options',
    () async {
      const content =
          'const Compatible_With_Bettbox = {}; function main(c) { return c; }';
      final script = await Script.create(
        label: 'Existing',
      ).writeContent(content);
      final props = ScriptProps(
        currentId: script.id,
        scripts: [
          script.copyWith(compatible: false, customOptions: {'ads': false}),
        ],
      );
      final restored = await ScriptProps.fromJson(
        jsonDecode(jsonEncode(props)) as Map<String, dynamic>,
      ).externalize();
      expect(restored.currentScript?.compatible, isTrue);
      expect(restored.currentScript?.customOptions, {'ads': false});
      expect(await restored.currentScript?.readContent(), content);
    },
  );

  group('script download receipts', () {
    const original = 'function main(c) { return c }';
    late Script script;
    late ScriptState notifier;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      script = await Script.create(
        label: 'Local',
        url: 'https://example.invalid/script.js',
      ).writeContent(original);
      globalState.config = Config(
        themeProps: const ThemeProps(),
        scriptProps: ScriptProps(scripts: [script], currentId: script.id),
      );
      container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(scriptStateProvider, (_, _) {});
      notifier = container.read(scriptStateProvider.notifier);
    });

    test('rejects invalid responses without changing the script', () async {
      for (final bytes in <List<int>>[
        [],
        [0xff],
        utf8.encode('  '),
        utf8.encode('\ufeff <html>Error</html>'),
        utf8.encode('a\x00b'),
        utf8.encode('MRS\x01payload'),
        utf8.encode('{"error":"synthetic error"}'),
      ]) {
        expect(
          await notifier.syncScript(script.id, download: (_) async => bytes),
          ScriptSyncResult.rejected,
        );
      }
      expect(
        await notifier.syncScript(
          script.id,
          download: (_) async =>
              throw StateError('synthetic transport failure'),
        ),
        ScriptSyncResult.failed,
      );
      expect(container.read(scriptStateProvider).currentScript, script);
      expect(await script.readContent(), original);
    });

    test('coalesces requests, distinguishes unchanged from updated', () async {
      final response = Completer<List<int>>();
      final first = notifier.syncScript(
        script.id,
        download: (_) => response.future,
      );
      final second = notifier.syncScript(
        script.id,
        download: (_) => throw StateError('duplicate'),
      );
      response.complete(utf8.encode(original));
      expect(await first, ScriptSyncResult.unchanged);
      expect(await second, ScriptSyncResult.unchanged);
      const revised = 'function main(c) { c.proxy = true; return c }';
      expect(
        await notifier.syncScript(
          script.id,
          download: (_) async => utf8.encode(revised),
        ),
        ScriptSyncResult.updated,
      );
      expect(
        container.read(scriptStateProvider).currentScript?.digest,
        revised.toMd5(),
      );
      expect(await script.readContent(), revised);
    });

    test('editing or deleting while a download is pending wins', () async {
      final response = Completer<List<int>>();
      final sync = notifier.syncScript(
        script.id,
        download: (_) => response.future,
      );
      const edit = 'function main(c) { return { ...c } }';
      final saving = notifier.saveEdited(script, edit, create: false);
      response.complete(utf8.encode('function main(c) { return {} }'));
      await saving;
      expect(await sync, ScriptSyncResult.failed);
      expect(await script.readContent(), edit);

      final pending = Completer<List<int>>();
      final next = notifier.syncScript(
        script.id,
        download: (_) => pending.future,
      );
      final deleting = notifier.del(script.label);
      pending.complete(utf8.encode(original));
      await deleting;
      expect(await next, ScriptSyncResult.failed);
      expect(container.read(scriptStateProvider).scripts, isEmpty);
      expect(await script.readContent(), isEmpty);
    });

    test('an older download cannot replace a local change', () async {
      final response = Completer<List<int>>();
      final sync = notifier.syncScript(
        script.id,
        download: (_) => response.future,
      );
      final local = script.copyWith(label: 'Revised');
      notifier.setScript(local);
      response.complete(utf8.encode('function main(c){ return {}; }'));
      expect(await sync, ScriptSyncResult.failed);
      expect(container.read(scriptStateProvider).currentScript, local);
      expect(await script.readContent(), original);
    });
  });

  test('script ids cannot escape the scripts directory', () async {
    final path = await appPath.getScriptPath('../../outside');

    expect(File(path).parent.path, join(home.path, 'scripts'));
  });

  test(
    'options declared after a long header work without a compatibility marker',
    () async {
      final content =
          '// ${'header ' * 600}\n'
          'const ruleOptionsEnable = { ads: false }; function main(c) { return c; }';
      final stored = await Script.create(
        label: 'Long header',
      ).writeContent(content);
      expect(stored.isCompatibleWithFluxora, isTrue);
      final legacy = stored.copyWith(compatible: false);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        await container.read(scriptOptionsAvailableProvider(legacy).future),
        isTrue,
      );
      expect(await legacy.readContent(), content);
    },
  );

  test('a plain script keeps its custom options control hidden', () async {
    const script = Script(
      id: 'plain',
      label: 'Plain',
      content: 'function main(config) { return config; }',
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(
      await container.read(scriptOptionsAvailableProvider(script).future),
      isFalse,
    );
  });

  test(
    'rule SVG icons support data sources and URLs with query parameters',
    () {
      expect('data:image/svg+xml;base64,PHN2Zy8+'.isSvg, isTrue);
      expect('https://example.invalid/icon.svg?version=2'.isSvg, isTrue);
      expect('https://example.invalid/ICON.SVG'.isSvg, isTrue);
      expect('https://example.invalid/icon.png?name=.svg'.isSvg, isFalse);
    },
  );

  test('script selection and options round trip through preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final content = 'function main(c) { return c; }';
    final script = await Script.create(label: 'Saved').writeContent(content);
    globalState.config = Config(
      themeProps: const ThemeProps(),
      scriptProps: ScriptProps(
        scripts: [
          script.copyWith(customOptions: {'ads': false}),
        ],
      ),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final keepAlive = container.listen(scriptStateProvider, (_, _) {});
    addTearDown(keepAlive.close);

    final notifier = container.read(scriptStateProvider.notifier);
    await notifier.setId(script.id);
    await (await preferences.sharedPreferencesCompleter.future)!.reload();
    final restored = (await preferences.getConfig())!.scriptProps;
    expect(restored.currentId, script.id);
    expect(restored.currentScript?.customOptions, {'ads': false});
    expect(await restored.currentScript?.readContent(), content);
    await notifier.setId(script.id);
    expect((await preferences.getConfig())!.scriptProps.currentId, isNull);
  });
}
