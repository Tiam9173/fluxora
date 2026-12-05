import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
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
    'exported support ZIP contains diagnostics but no nested credentials',
    () async {
      final manager = ChainProxyManager();
      manager.telemetryService.clear();
      addTearDown(manager.telemetryService.clear);
      manager.telemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          metadata: metadata(),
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
