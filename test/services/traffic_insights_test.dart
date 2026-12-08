import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:fluxora/services/traffic_insights.dart';
import '../support/traffic_fixture.dart';

class _TrafficBridge extends ClashHandlerInterface {
  final List<Map<String, dynamic>> messages = [];
  final data = trafficFixture();
  @override
  bool get hasLiveProcess => true;
  @override
  Future<void> sendMessage(String message) async {
    final request = jsonDecode(message) as Map<String, dynamic>;
    messages.add(request);
    final command = jsonDecode(request['data'] as String) as Map;
    if (command['action'] == 'recording') data['enabled'] = command['enabled'];
    await handleResult(
      ActionResult.fromJson({
        'id': request['id'],
        'method': 'trafficInsights',
        'code': 0,
        'data': jsonEncode({'ledger': data}),
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'new IPC action round trips real serializer and callback mapping',
    () async {
      final bridge = _TrafficBridge();
      final raw = await bridge.invoke<String>(
        method: ActionMethod.trafficInsights,
        data: '{}',
      );
      expect(jsonDecode(raw)['ledger']['version'], 1);
      expect(bridge.messages.single['method'], 'trafficInsights');
      expect(bridge.callbackCompleterMap, isEmpty);
    },
  );
  test(
    'repository reads and commands use existing IPC without network actions',
    () async {
      final previous = clashCore.clashInterface;
      final bridge = _TrafficBridge();
      clashCore.clashInterface = bridge;
      addTearDown(() => clashCore.clashInterface = previous);
      final repository = CoreTrafficRepository();
      expect((await repository.read()).online, isTrue);
      await repository.change('apps', enabled: true);
      await repository.change('resetSession');
      await repository.change('recording', enabled: false);
      expect(trafficSessionCounter.value, isNull);
      expect((await repository.read()).ledger!.enabled, isFalse);
      await repository.change('recording', enabled: true);
      expect(trafficSessionCounter.value, isNotNull);
      expect(bridge.messages.map((m) => m['method']).toSet(), {
        'trafficInsights',
      });
      expect(
        bridge.messages.map((m) => jsonDecode(m['data'])['action']).toList(),
        [null, 'apps', 'resetSession', 'recording', null, 'recording'],
      );
    },
  );
  test('T13 T16 offline checkpoint reads recover without writes', () async {
    final dir = await Directory.systemTemp.createTemp('traffic-test-');
    addTearDown(() => dir.delete(recursive: true));
    final valid = jsonEncode(trafficFixture());
    final primary = File('${dir.path}/history.json');
    await primary.writeAsString('{');
    await File('${dir.path}/history.bak.json').writeAsString(valid);
    final result = await readTrafficCheckpoint(dir.path);
    expect(result.online, isFalse);
    expect(result.ledger, isNotNull);
    expect(result.error, 'recovered_checkpoint');
    expect(await primary.readAsString(), '{');
    await primary.writeAsString(valid);
    expect((await readTrafficCheckpoint(dir.path)).error, isNull);
  });
  test('T23 statistics are rejected by configuration backup import', () {
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('{}')))
      ..addFile(
        ArchiveFile.bytes('config.json', utf8.encode('{"profiles":[]}')),
      )
      ..addFile(
        ArchiveFile.bytes(
          'traffic_insights/history.json',
          utf8.encode(jsonEncode(trafficFixture())),
        ),
      );
    sealBackupArchive(archive, appVersion: 'fixture');
    expect(
      () => inspectBackup(ZipEncoder().encode(archive)),
      throwsA(isA<BackupValidationException>()),
    );
  });
  test(
    'D05 both corrupted checkpoints stay intact and never become zero history',
    () async {
      final dir = await Directory.systemTemp.createTemp('traffic-corrupt-');
      addTearDown(() => dir.delete(recursive: true));
      for (final name in ['history.json', 'history.bak.json']) {
        await File('${dir.path}/$name').writeAsString('{broken');
      }
      final result = await readTrafficCheckpoint(dir.path);
      expect(result.ledger, isNull);
      expect(result.error, 'storage_unavailable');
      for (final name in ['history.json', 'history.bak.json']) {
        expect(await File('${dir.path}/$name').readAsString(), '{broken');
      }
    },
  );
}
