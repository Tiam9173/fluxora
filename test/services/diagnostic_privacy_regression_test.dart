import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/chain_telemetry.dart';
import 'package:fluxora/services/chain_diagnostic_export_service.dart';
import 'package:fluxora/services/chain_support_package_service.dart';

void main() {
  const secrets = [
    'fixture-password',
    'fixture-private',
    'fixture-cookie',
    'fixture-query',
    'fixture-bearer',
  ];
  Map<String, dynamic> metadata() => {
    'latencyMs': 37,
    'detail': {
      'password': secrets[0],
      'peers': [
        {'private-key': secrets[1], 'cookie': secrets[2]},
      ],
      'message': 'request https://example.test/?value=${secrets[3]} failed',
      'note': 'Bearer ${secrets[4]}',
    },
  };

  for (final sanitizer in {
    'diagnostic': ChainDiagnosticExportService.sanitizeDiagnosticData,
    'support': ChainSupportPackageService.sanitizeEnhanced,
    'telemetry': ChainTelemetryEvent.sanitizeMetadata,
  }.entries) {
    test('${sanitizer.key} redacts credentials in diagnostic map keys', () {
      const urlKey = 'https://example.test/report?value=fixture-key-secret';
      final input = <String, dynamic>{
        urlKey: 41,
        'nested': {'Bearer fixture-nested-key': 43},
        'latencyMs': 37,
      };
      final output = sanitizer.value(input)!;
      final encoded = jsonEncode(output);
      expect(encoded, isNot(contains('fixture-key-secret')));
      expect(encoded, isNot(contains('fixture-nested-key')));
      expect(output['latencyMs'], 37);
      expect(input[urlKey], 41);
    });

    test(
      '${sanitizer.key} bounds keys and preserves colliding redacted entries',
      () {
        final output = sanitizer.value({
          'https://example.test/?value=first-fixture': 41,
          'https://example.test/?value=second-fixture': 43,
          List.filled(10000, 'a').join(): 47,
        })!;
        expect(output.values, containsAll([41, 43, 47]));
        expect(jsonEncode(output).length, lessThan(1000));
        expect(jsonEncode(output), isNot(contains('first-fixture')));
        expect(jsonEncode(output), isNot(contains('second-fixture')));
      },
    );

    test(
      '${sanitizer.key} redacts nested credentials without mutating input',
      () {
        final input = metadata();
        final output = sanitizer.value(input)!;
        final encoded = jsonEncode(output);
        for (final secret in secrets) {
          expect(encoded, isNot(contains(secret)), reason: secret);
        }
        expect(output['latencyMs'], 37);
        expect(input['detail']['password'], secrets.first);
        input['detail']['password'] = 'late-fixture-password';
        expect(jsonEncode(output), isNot(contains('late-fixture-password')));
      },
    );

    test('${sanitizer.key} bounds recursive and oversized metadata', () {
      final loop = <String, dynamic>{};
      loop['again'] = loop;
      final output = sanitizer.value({
        'loop': loop,
        'many': List.generate(10000, (_) => {'private_key': 'fixture-private'}),
      });
      expect(() => jsonEncode(output), returnsNormally);
      final encoded = jsonEncode(output);
      expect(encoded.length, lessThan(50000));
      expect(encoded, isNot(contains('fixture-private')));
    });
  }

  test(
    'exported topology redacts node credentials and retains every hop',
    () async {
      final directory = await Directory.systemTemp.createTemp('chain_privacy_');
      ChainProxyManager.resetInstanceForTest();
      ChainProxyManager.configFilePathOverride = '${directory.path}/chain.json';
      ChainProxyManager.coreRunningOverride = false;
      addTearDown(() async {
        ChainProxyManager.resetInstanceForTest();
        ChainProxyManager.configFilePathOverride = null;
        ChainProxyManager.coreRunningOverride = null;
        await directory.delete(recursive: true);
      });
      final manager = ChainProxyManager();
      final config = ChainProxyConfig(
        enable: true,
        hopMode: ChainHopMode.threeHop,
        frontHops: [
          'Tokyo https://example.test/?value=fixture-topology-secret',
          'Relay ${'a' * 400}',
          'Singapore',
        ],
        hop3Node: 'Exit Bearer fixture-exit-secret',
      );
      await manager.restoreBackupConfig(config);

      final markdown = await ChainDiagnosticExportService().exportReport(
        manager,
      );
      final supportService = ChainSupportPackageService();
      final zip = await supportService.exportPackage(
        await supportService.createPackage(manager),
      );
      addTearDown(() => markdown.parent.delete(recursive: true));
      addTearDown(() => zip.parent.delete(recursive: true));
      final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
      final outputs = [
        await markdown.readAsString(),
        utf8.decode(archive.findFile('summary.md')!.content),
      ];
      for (final output in outputs) {
        expect(output, isNot(contains('fixture-topology-secret')));
        expect(output, isNot(contains('fixture-exit-secret')));
        expect(output, contains('Entry: Tokyo'));
        expect(output, contains('Relay 1: Relay'));
        expect(output, contains('Relay 2: Singapore'));
        expect(output, contains('Exit: Exit'));
        expect(output, isNot(contains('a' * 400)));
      }
      expect(
        manager.config,
        same(config),
        reason: 'Export must not alter routing',
      );
    },
  );

  test('exported failure insights redact credentials in node names', () async {
    final manager = ChainProxyManager();
    manager.telemetryService.clear();
    addTearDown(manager.telemetryService.clear);
    for (var i = 0; i < 5; i++) {
      manager.telemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          nodeName: 'Bearer fixture-correlated-secret',
          role: 'entry',
          errorCode: 'timeout',
        ),
      );
    }
    final markdown = await ChainDiagnosticExportService().exportReport(manager);
    final supportService = ChainSupportPackageService();
    final zip = await supportService.exportPackage(
      await supportService.createPackage(manager),
    );
    addTearDown(() => markdown.parent.delete(recursive: true));
    addTearDown(() => zip.parent.delete(recursive: true));
    final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
    final outputs = [
      await markdown.readAsString(),
      for (final file in archive.files) utf8.decode(file.content),
    ];
    for (final output in outputs) {
      expect(output, isNot(contains('fixture-correlated-secret')));
    }
    final intelligence = jsonDecode(
      utf8.decode(archive.findFile('intelligence.json')!.content),
    );
    expect(intelligence['dominantFailure'], 'timeout');
    expect(await markdown.readAsString(), contains('Failures: 5'));
  });

  test(
    'exported support ZIP contains diagnostics but no nested credentials',
    () async {
      final manager = ChainProxyManager();
      manager.telemetryService.clear();
      addTearDown(manager.telemetryService.clear);
      manager.telemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          metadata: {
            ...metadata(),
            'diagnostics': {
              'https://example.test/?value=fixture-key-secret': 39,
            },
          },
        ),
      );
      final service = ChainSupportPackageService();
      final package = await service.createPackage(manager);
      final file = await service.exportPackage(package);
      addTearDown(() => file.parent.delete(recursive: true));
      final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
      final data = utf8.decode(archive.findFile('telemetry.json')!.content);
      expect(data, contains('37'));
      expect(data, contains('probeFailed'));
      expect(data, isNot(contains('fixture-key-secret')));
      for (final secret in secrets) {
        expect(data, isNot(contains(secret)), reason: secret);
      }
    },
  );

  test('concurrent Markdown exports do not overwrite each other', () async {
    final manager = ChainProxyManager();
    final service = ChainDiagnosticExportService();
    final files = await Future.wait([
      service.exportReport(manager),
      service.exportReport(manager),
    ]);
    addTearDown(() async {
      for (final file in files) {
        if (await file.exists()) await file.delete();
      }
    });
    expect(files[0].path, isNot(files[1].path));
    await files[0].delete();
    expect(
      await files[1].readAsString(),
      contains('Fluxora Chain Diagnostic Report'),
    );
  });
}
