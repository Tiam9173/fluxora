import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../l10n_audit.dart' as audit;

Map<String, Map<String, dynamic>> fixture() => {
  for (final locale in audit.supportedLocales)
    locale: {
      'greeting': 'Hello {name}',
      '@greeting': {
        'placeholders': {
          'name': {'type': 'String'},
        },
      },
      'count': '{count, plural, one{One item} other{{count} items}}',
      '@count': {
        'placeholders': {
          'count': {'type': 'num'},
        },
      },
    },
};

Set<Object?> codes(List<Map<String, Object?>> issues) =>
    issues.map((issue) => issue['code']).toSet();

Directory repositoryFixture() {
  final parent = Directory(
    Platform.environment['L10N_TEST_TMP'] ?? 'build/l10n-tests',
  )..createSync(recursive: true);
  final root = parent.createTempSync('audit-');
  addTearDown(() => root.deleteSync(recursive: true));
  for (final name in ['arb', 'lib', 'tool']) {
    Directory('${root.path}/$name').createSync();
  }
  File(
    '${root.path}/tool/l10n_allowlist.json',
  ).writeAsStringSync(jsonEncode({'version': 1, 'terms': [], 'literals': []}));
  for (final entry in fixture().entries) {
    File(
      '${root.path}/arb/intl_${entry.key}.arb',
    ).writeAsStringSync(jsonEncode(entry.value));
  }
  return root;
}

void writeAndroidFixture(Directory root) {
  for (final qualifier in [
    'values',
    'values-zh-rCN',
    'values-zh-rTW',
    'values-ja',
    'values-ko',
    'values-ru',
    'values-fa',
  ]) {
    final file = File(
      '${root.path}/android/app/src/main/res/$qualifier/strings.xml',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(r'''<resources>
      <string name="app" translatable="false">Fluxora</string>
      <string name="selected">Selected: %1$s</string>
      <plurals name="nodes"><item quantity="one">%1$s: %2$d node</item><item quantity="other">%1$s: %2$d nodes</item></plurals>
    </resources>''');
  }
}

void writeNativeMenuFixture(Directory root) {
  final xib = File('${root.path}/macos/Runner/Base.lproj/MainMenu.xib');
  xib.parent.createSync(recursive: true);
  xib.writeAsStringSync('''<document><objects>
    <menu title="Main Menu" systemMenu="main"><items>
      <menuItem title="English greeting" identifier="fluxora.greeting"><menu key="submenu" title="English greeting"/></menuItem>
    </items></menu><window title="APP_NAME"/>
  </objects></document>''');
  final mapping = File('${root.path}/lib/common/native_localizations.dart');
  mapping.parent.createSync(recursive: true);
  mapping.writeAsStringSync(
    "Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {'fluxora.greeting': l10n.greeting};",
  );
}

void main() {
  test('deleting one locale key fails resource parity', () {
    final arbs = fixture();
    arbs['ja']!.remove('greeting');
    expect(codes(audit.auditArbs(arbs)), contains('missing-key'));
  });

  test('missing locale is not mistaken for an empty successful scan', () {
    final arbs = fixture()..remove('fa');
    expect(codes(audit.auditArbs(arbs)), contains('missing-locale'));
  });

  test('valid reordered placeholders and locale plural categories pass', () {
    final arbs = fixture();
    for (final data in arbs.values) {
      data['pair'] = '{first} to {second}';
      data['@pair'] = {
        'placeholders': {
          'first': {'type': 'String'},
          'second': {'type': 'String'},
        },
      };
    }
    arbs['fa']!['pair'] = '{second} ← {first}';
    arbs['ru']!['count'] =
        '{count, plural, one{Один} few{Несколько} many{Много} other{{count}}}';
    expect(audit.auditArbs(arbs), isEmpty);
  });

  test('rejects undeclared, missing, and wrongly typed placeholders', () {
    final arbs = fixture();
    arbs['en']!['greeting'] = 'Hello {name} {undeclared}';
    arbs['ko']!['greeting'] = 'Hello';
    (arbs['ru']!['@greeting'] as Map)['placeholders'] = {
      'name': {'type': 'num'},
    };
    expect(
      codes(audit.auditArbs(arbs)),
      containsAll([
        'undeclared-placeholder',
        'placeholder-mismatch',
        'placeholder-type',
      ]),
    );
  });

  test('rejects empty values and non-string messages', () {
    final arbs = fixture();
    arbs['ja']!['greeting'] = ' \n ';
    arbs['ko']!['greeting'] = 12;
    expect(
      codes(audit.auditArbs(arbs)),
      containsAll(['empty-value', 'value-type']),
    );
  });

  test(
    'explicit empty placeholder metadata cannot bypass the source contract',
    () {
      final arbs = fixture();
      arbs['ja']!['@greeting'] = {'placeholders': <String, dynamic>{}};
      expect(codes(audit.auditArbs(arbs)), contains('placeholder-metadata'));
    },
  );

  test(
    'rejects invalid source formatter metadata even when all locales agree',
    () {
      for (final info in <Map<String, dynamic>>[
        {'type': 'String', 'format': 'currency'},
        {'type': 'num', 'format': 'bogus'},
        {'type': 'DateTime', 'format': 'bogus'},
        {'type': 'DateTime', 'format': 'yMd', 'isCustomDateFormat': true},
        {
          'type': 'num',
          'format': 'currency',
          'optionalParameters': {'decimalDigits': 'two'},
        },
        {
          'type': 'num',
          'format': 'decimalPattern',
          'optionalParameters': {'decimalDigits': 2},
        },
        {
          'type': 'num',
          'format': 'currency',
          'optionalParameters': {'locale': 'en'},
        },
        {
          'type': 'num',
          'format': 'currency',
          'optionalParameters': {'unknown': 2},
        },
      ]) {
        final arbs = fixture();
        for (final data in arbs.values) {
          data['@greeting'] = {
            'placeholders': {'name': info},
          };
        }
        expect(
          codes(audit.auditArbs(arbs)),
          contains('placeholder-format'),
          reason: '$info',
        );
      }
    },
  );

  test(
    'formatter metadata compares JSON objects without depending on key order',
    () {
      final arbs = fixture();
      for (final data in arbs.values) {
        data['@greeting'] = {
          'placeholders': {
            'name': {
              'type': 'num',
              'format': 'currency',
              'optionalParameters': {'name': 'USD', 'decimalDigits': 2},
            },
          },
        };
      }
      arbs['ja']!['@greeting'] = {
        'placeholders': {
          'name': {
            'type': 'num',
            'format': 'currency',
            'optionalParameters': {'decimalDigits': 2, 'name': 'USD'},
          },
        },
      };
      expect(audit.auditArbs(arbs), isEmpty);
    },
  );

  test(
    'reserved Dart keys and conflicting locale tags fail before generation',
    () {
      final arbs = fixture();
      for (final data in arbs.values) {
        data['class'] = 'Class';
      }
      arbs['ja']!['@@locale'] = 'en';
      expect(
        codes(audit.auditArbs(arbs)),
        containsAll(['key-name', 'locale-tag']),
      );
    },
  );

  test('duplicate JSON keys and invalid JSON escape sequences fail loading', () {
    final root = repositoryFixture();
    final file = File('${root.path}/arb/intl_en.arb');
    for (final text in [
      r'{"greeting":"one","greeting":"two"}',
      r'{"greeting":"one","@greeting":{"placeholders":{"name":{},"name":{}}}}',
      r'{"greeting":"broken \q escape"}',
      '[]',
    ]) {
      file.writeAsStringSync(text);
      final report = audit.auditRepository(root);
      expect(
        codes(List<Map<String, Object?>>.from(report['issues'] as List)),
        contains('arb-load'),
        reason: text,
      );
    }
  });

  test(
    'missing placeholder in one select branch cannot hide in another branch',
    () {
      final arbs = fixture();
      for (final data in arbs.values) {
        data['greeting'] =
            '{state, select, on{Hello {name}} other{Goodbye {name}}}';
        data['@greeting'] = {
          'placeholders': {
            'state': {'type': 'String'},
            'name': {'type': 'String'},
          },
        };
      }
      arbs['ja']!['greeting'] =
          '{state, select, on{こんにちは} other{さようなら {name}}}';
      expect(codes(audit.auditArbs(arbs)), contains('placeholder-branch'));
    },
  );

  test('rejects malformed ICU, missing other, and duplicate selectors', () {
    for (final text in [
      '{count, plural, one{One} other{Several}',
      '{count, plural, one{One}}',
      '{count, plural, other{Several} other{Again}}',
      '{count, plural, other{Several}} trailing }',
    ]) {
      final arbs = fixture();
      arbs['ja']!['count'] = text;
      expect(
        codes(audit.auditArbs(arbs)),
        contains('icu-syntax'),
        reason: text,
      );
    }
  });

  test(
    'rejects changed select contracts but permits natural plural categories',
    () {
      final arbs = fixture();
      for (final data in arbs.values) {
        data['state'] =
            '{state, select, on{Enabled} off{Disabled} other{Unknown}}';
        data['@state'] = {
          'placeholders': {
            'state': {'type': 'String'},
          },
        };
      }
      arbs['ja']!['state'] = '{state, select, on{有効} other{不明}}';
      expect(codes(audit.auditArbs(arbs)), contains('icu-contract'));
    },
  );

  test('rejects replacement, lone surrogate and unsafe bidi controls', () {
    for (final text in [
      'Oops \uFFFD',
      'Oops \uD800',
      'Oops \u202E',
      'Oops \u2066',
    ]) {
      final arbs = fixture();
      arbs['fa']!['greeting'] = '$text {name}';
      expect(codes(audit.auditArbs(arbs)), contains('unicode'), reason: text);
    }
    final arbs = fixture();
    arbs['fa']!['greeting'] = 'می\u200cشود \u2068{name}\u2069';
    expect(audit.auditArbs(arbs), isEmpty);
  });

  test(
    'new visible Dart text, indirect labels and validation errors are caught',
    () {
      final findings = audit.scanDartSource(r'''
      Widget build() {
        app.tip('Background startup failed');
        app.tipLocalized((_) => 'Background callback failed');
        globalState.showNotifier('New app notice');
        final message = 'New indirect failure';
        return Column(children: [Text('New action'), Text(message),
          Tooltip(message: 'New tooltip', child: Text(l10n.title)),
          TextFormField(validator: (_) => 'Invalid input'),
          Text('Hello ' 'world')]);
      }
    ''', 'lib/example.dart');
      expect(
        findings.where((f) => f['blocking'] == true).map((f) => f['text']),
        containsAll([
          'New action',
          'Background startup failed',
          'Background callback failed',
          'New app notice',
          'New indirect failure',
          'New tooltip',
          'Invalid input',
          'Hello world',
        ]),
      );
    },
  );

  test(
    'comments, imports, logging and pure user interpolation are not UI literals',
    () {
      final findings = audit.scanDartSource(r'''
      import 'package:flutter/material.dart';
      // Text('Invisible comment');
      void build() {
        debugPrint('A diagnostic message');
        Text('${profile.name}');
        Text(l10n.title);
      }
    ''', 'lib/example.dart');
      expect(findings.where((f) => f['blocking'] == true), isEmpty);
    },
  );

  test(
    'styles, lookup keys, comparisons, units and another function do not become labels',
    () {
      final findings = audit.scanDartSource(r'''
      Widget build() {
        final message = l10n.title;
        return Column(children: [Text(message), Text(data['status']),
          Text('—'), Text('↑ ${upload}'), Text(l10n.title, style: TextStyle(fontFamily: 'monospace')),
          Text(state == 'active' ? l10n.on : l10n.off)]);
      }
      void save() { final message = 'storage-key'; }
    ''', 'lib/example.dart');
      expect(findings.where((f) => f['blocking'] == true), isEmpty);
    },
  );

  test(
    'parser uses the project language version for legal final parameters',
    () {
      final findings = audit.scanDartSource(
        "void method([final int n = 10]) { Text('Visible action'); }",
        'lib/example.dart',
      );
      expect(findings.where((f) => f['kind'] == 'dart-parse'), isEmpty);
      expect(findings.map((f) => f['text']), contains('Visible action'));
    },
  );

  test(
    'switch pattern constants are data keys while result strings are labels',
    () {
      final findings = audit.scanDartSource(r'''
      void f() { Text(switch (status) {
        'timeout' => l10n.timeout,
        'cancelled' => 'Cancelled action',
        _ => l10n.other,
      }); }
    ''', 'lib/example.dart');
      expect(findings.map((f) => f['text']), contains('Cancelled action'));
      expect(findings.map((f) => f['text']), isNot(contains('timeout')));
      expect(findings.map((f) => f['text']), isNot(contains('cancelled')));
    },
  );

  test(
    'native multiline toast, notification and desktop labels are caught',
    () {
      final kotlin = audit.scanNativeSource('''
      // Toast.makeText(context, "Comment only", 0)
      Toast.makeText(context,
        "New native failure", Toast.LENGTH_LONG).show()
      builder.setContentTitle("New status")
      view.text = "New node label"
    ''', 'android/app/src/main/kotlin/Example.kt');
      expect(
        kotlin.where((f) => f['blocking'] == true).map((f) => f['text']),
        containsAll(['New native failure', 'New status', 'New node label']),
      );
      expect(kotlin.map((f) => f['text']), isNot(contains('Comment only')));
      final swift = audit.scanNativeSource(
        'NSMenuItem(title: "New menu action", action: nil, keyEquivalent: "q")',
        'macos/Runner/Example.swift',
      );
      expect(
        swift.where((f) => f['blocking'] == true).map((f) => f['text']),
        contains('New menu action'),
      );
    },
  );

  test(
    'allowlist is exact, requires a reason and cannot suppress parser errors',
    () {
      final root = repositoryFixture();
      File(
        '${root.path}/lib/example.dart',
      ).writeAsStringSync("void f() { Text('Retry now'); }");
      File(
        '${root.path}/lib/other.dart',
      ).writeAsStringSync("void f() { Text('Retry now'); }");
      final allow = File('${root.path}/tool/l10n_allowlist.json');
      allow.writeAsStringSync(
        jsonEncode({
          'version': 1,
          'terms': [],
          'literals': [
            {
              'file': 'lib/example.dart',
              'text': 'Retry now',
              'reason': 'Fixture exact text to test file scoping.',
            },
          ],
        }),
      );
      var report = audit.auditRepository(root);
      expect(
        (report['candidates'] as List).where((f) => f['status'] == 'allowed'),
        hasLength(1),
      );
      expect((report['summary'] as Map)['unresolvedUiLiterals'], 1);
      for (final entry in [
        {
          'file': 'lib/*.dart',
          'text': 'Retry now',
          'reason': 'Wildcard must never suppress a whole directory.',
        },
        {'file': 'lib/example.dart', 'text': 'Retry now', 'reason': ''},
        {
          'file': '../example.dart',
          'text': 'Retry now',
          'reason': 'Outside-root paths cannot identify source files.',
        },
      ]) {
        allow.writeAsStringSync(
          jsonEncode({
            'version': 1,
            'terms': [],
            'literals': [entry],
          }),
        );
        report = audit.auditRepository(root);
        expect(
          codes(List<Map<String, Object?>>.from(report['issues'] as List)),
          contains('allowlist'),
        );
      }
      File('${root.path}/lib/example.dart').writeAsStringSync('void f( {');
      final syntax = audit
          .scanDartSource('void f( {', 'lib/example.dart')
          .first;
      allow.writeAsStringSync(
        jsonEncode({
          'version': 1,
          'terms': [],
          'literals': [
            {
              'file': 'lib/example.dart',
              'text': syntax['text'],
              'reason':
                  'Parser diagnostics must never become an allowlisted label.',
            },
          ],
        }),
      );
      report = audit.auditRepository(root);
      expect(
        (report['candidates'] as List)
            .where((f) => f['kind'] == 'dart-parse')
            .every((f) => f['blocking'] == true),
        isTrue,
      );
    },
  );

  test(
    'single-word indirect labels remain visible in the manual review tier',
    () {
      final findings = audit.scanDartSource(
        "String label() => 'Retry';",
        'lib/example.dart',
      );
      expect(findings.map((f) => f['text']), contains('Retry'));
    },
  );

  test(
    'Android resources reject missing keys, wrong format types and duplicate names',
    () {
      final root = repositoryFixture();
      writeAndroidFixture(root);
      expect(audit.auditRepository(root)['passed'], isTrue);
      final file = File(
        '${root.path}/android/app/src/main/res/values-ja/strings.xml',
      );
      for (final text in [
        '<resources><string name="app">Fluxora</string></resources>',
        r'<resources><string name="selected">Selected: %1$d</string><plurals name="nodes"><item quantity="other">%1$s: %2$d nodes</item></plurals></resources>',
        r'<resources><string name="selected">%1$s</string><string name="selected">%1$s</string><plurals name="nodes"><item quantity="other">%1$s: %2$d nodes</item></plurals></resources>',
      ]) {
        file.writeAsStringSync(text);
        final report = audit.auditRepository(root);
        expect(report['passed'], isFalse, reason: text);
        expect(
          (report['issues'] as List).any(
            (f) => (f['code'] as String).startsWith('android-'),
          ),
          isTrue,
        );
      }
    },
  );

  test(
    'Android plural categories may vary while other and format arguments are mandatory',
    () {
      final root = repositoryFixture();
      writeAndroidFixture(root);
      final file = File(
        '${root.path}/android/app/src/main/res/values-ja/strings.xml',
      );
      file.writeAsStringSync(
        r'<resources><string name="selected">%1$s</string><plurals name="nodes"><item quantity="other">%1$s: %2$d</item></plurals></resources>',
      );
      expect(audit.auditRepository(root)['passed'], isTrue);
      file.writeAsStringSync(
        r'<resources><string name="selected">%1$s</string><plurals name="nodes"><item quantity="one">%1$s: %2$d</item></plurals></resources>',
      );
      expect(audit.auditRepository(root)['passed'], isFalse);
    },
  );

  test(
    'Android XML syntax, empty values, Unicode and missing locales fail closed',
    () {
      final root = repositoryFixture();
      writeAndroidFixture(root);
      final file = File(
        '${root.path}/android/app/src/main/res/values-fa/strings.xml',
      );
      for (final text in [
        '<resources>',
        '<resources><string name="selected"> </string></resources>',
        '<resources><string name="selected">Bad \uFFFD</string></resources>',
      ]) {
        file.writeAsStringSync(text);
        expect(audit.auditRepository(root)['passed'], isFalse, reason: text);
      }
      file.deleteSync();
      final report = audit.auditRepository(root);
      expect(
        codes(List<Map<String, Object?>>.from(report['issues'] as List)),
        contains('android-missing-locale'),
      );
    },
  );

  test('macOS fallback titles are allowed only with a complete ARB mapping', () {
    final root = repositoryFixture();
    writeNativeMenuFixture(root);
    var report = audit.auditRepository(root);
    expect(report['passed'], isTrue);
    final mapped = (report['candidates'] as List).where(
      (f) => f['file'].toString().endsWith('MainMenu.xib'),
    );
    expect(mapped, isNotEmpty);
    expect(
      mapped.every((f) => f['status'] == 'allowed' && f['reason'] != null),
      isTrue,
    );
    final mapping = File('${root.path}/lib/common/native_localizations.dart');
    for (final content in [
      'Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {};',
      "Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {'fluxora.greeting': l10n.missingKey};",
      "Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {'fluxora.greeting': 'Untranslated greeting'};",
      "Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {'fluxora.greeting': l10n.greeting, 'fluxora.stale': l10n.greeting};",
    ]) {
      mapping.writeAsStringSync(content);
      report = audit.auditRepository(root);
      expect(report['passed'], isFalse, reason: content);
      expect(
        (report['issues'] as List).any(
          (f) => f['code'] == 'native-menu-mapping',
        ),
        isTrue,
      );
    }
  });

  test('CLI exits nonzero for a missing key and a new visible literal', () async {
    // The fixture stays under the checkout, including on Windows; no user data
    // or production ARB is mutated by these negative checks.
    final root = repositoryFixture();
    final arbs = fixture();
    for (final entry in arbs.entries) {
      File(
        '${root.path}/arb/intl_${entry.key}.arb',
      ).writeAsStringSync(jsonEncode(entry.value));
    }
    final dart =
        '${Platform.environment['FLUTTER_ROOT'] ?? Directory(Platform.resolvedExecutable).parent.parent.parent.path}/bin/cache/dart-sdk/bin/dart${Platform.isWindows ? '.exe' : ''}';
    Future<ProcessResult> run() => Process.run(dart, [
      'tool/l10n_audit.dart',
      '--root',
      root.absolute.path,
      '--report',
      '${root.absolute.path}/report.json',
    ]);
    expect((await run()).exitCode, 0);
    arbs['ja']!.remove('greeting');
    File(
      '${root.path}/arb/intl_ja.arb',
    ).writeAsStringSync(jsonEncode(arbs['ja']));
    expect((await run()).exitCode, 1);
    File(
      '${root.path}/arb/intl_ja.arb',
    ).writeAsStringSync(jsonEncode(arbs['en']));
    File(
      '${root.path}/lib/example.dart',
    ).writeAsStringSync("Widget build() => Text('New visible action');");
    expect((await run()).exitCode, 1);
    final report =
        jsonDecode(File('${root.path}/report.json').readAsStringSync()) as Map;
    expect(report['candidates'], isNotEmpty);
  });
}
