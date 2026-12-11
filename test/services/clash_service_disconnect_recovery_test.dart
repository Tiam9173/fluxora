import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/service.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/core.dart';
import 'package:fluxora/utils/frame_codec.dart';

// Real local IPC frames, with every Core spawn and helper operation disabled.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ClashService service;
  final peers = <Socket>[];
  final readers = <StreamIterator<String>>[];

  setUp(() async {
    ClashService.skipTransportForTest = false;
    ClashService.skipCoreSpawnForTest = true;
    ClashService.resetForTest();
    System.platformOverride = 'linux';
    service = ClashService();
    await service.preload();
    await service.reStart();
  });

  tearDown(() async {
    // Also settle the old implementation's stranded bool RPC after a failed
    // assertion, so its 30-second timer cannot leak into another test.
    for (final pending in service.callbackCompleterMap.values.toList()) {
      if (!pending.isCompleted) pending.complete(false);
    }
    for (final peer in peers) {
      peer.destroy();
    }
    for (final reader in readers) {
      await reader.cancel();
    }
    peers.clear();
    readers.clear();
    await service.shutdown();
    await service.destroy();
    ClashService.resetForTest();
    ClashService.skipTransportForTest = true;
    ClashService.skipCoreSpawnForTest = false;
    System.platformOverride = null;
  });

  Future<({Socket socket, StreamIterator<String> frames})> connectPeer() async {
    final previous = service.socketCompleter;
    final wasConnected = previous.isCompleted;
    final server = await service.serverCompleter.future;
    final socket = await Socket.connect(server.address, server.port);
    peers.add(socket);
    final frames = StreamIterator(socket.transform(FrameDecoderTransformer()));
    readers.add(frames);
    final deadline = Stopwatch()..start();
    while (!service.hasReadyTransport ||
        (wasConnected && identical(previous, service.socketCompleter))) {
      if (deadline.elapsed > const Duration(seconds: 2)) {
        fail('The isolated IPC peer was not accepted');
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    return (socket: socket, frames: frames);
  }

  for (final transition in [
    'disconnect',
    'replace',
    'restart',
    'shutdown',
    'destroy',
  ]) {
    test('$transition releases the old initialization RPC promptly', () async {
      final peer = await connectPeer();
      final pending = service.isInit.then<Object>(
        (value) => value,
        onError: (Object error) => error,
      );
      expect(await peer.frames.moveNext(), isTrue);
      final action = Action.fromJson(jsonDecode(peer.frames.current));
      expect(action.method.name, 'getIsInit');

      switch (transition) {
        case 'disconnect':
          peer.socket.destroy();
        case 'replace':
          await connectPeer();
        case 'restart':
          await service.reStart();
        case 'shutdown':
          await service.shutdown();
        case 'destroy':
          await service.destroy();
      }

      expect(
        await pending.timeout(const Duration(milliseconds: 500)),
        isA<StateError>(),
        reason: 'a retired transport cannot acknowledge initialization',
      );
      expect(service.callbackCompleterMap, isEmpty);

      if (transition == 'destroy') return;
      if (transition == 'shutdown') await service.reStart();
      final fresh = await connectPeer();
      final retry = service.isInit;
      expect(await fresh.frames.moveNext(), isTrue);
      final request = Action.fromJson(jsonDecode(fresh.frames.current));
      fresh.socket.add(
        FrameCodec.encode(
          jsonEncode({
            'id': request.id,
            'method': request.method.name,
            'data': true,
          }),
        ),
      );
      expect(await retry.timeout(const Duration(seconds: 1)), isTrue);
      expect(service.callbackCompleterMap, isEmpty);
    });
  }

  test(
    'a new request during restart is independent of the retired connection',
    () async {
      final old = await connectPeer();
      final stale = service.isInit.then<Object>(
        (v) => v,
        onError: (Object e) => e,
      );
      expect(await old.frames.moveNext(), isTrue);
      final restart = service.reStart();
      final fresh = service.isInit;
      await restart;
      final peer = await connectPeer();
      expect(await peer.frames.moveNext(), isTrue);
      final request = Action.fromJson(jsonDecode(peer.frames.current));
      peer.socket.add(
        FrameCodec.encode(
          jsonEncode({
            'id': request.id,
            'method': request.method.name,
            'data': true,
          }),
        ),
      );
      expect(
        await stale.timeout(const Duration(milliseconds: 500)),
        isA<StateError>(),
      );
      expect(await fresh.timeout(const Duration(seconds: 1)), isTrue);
    },
  );

  test(
    'a request after shutdown fails without waiting for an RPC timeout',
    () async {
      await service.shutdown();
      await expectLater(
        service.isInit.timeout(const Duration(milliseconds: 500)),
        throwsA(isA<StateError>()),
      );
      expect(service.callbackCompleterMap, isEmpty);
    },
  );
}
