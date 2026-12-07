import 'dart:async';
import 'dart:io';

import 'package:fluxora/clash/service.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/utils/frame_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    ClashService.skipTransportForTest = true;
    ClashService.skipCoreSpawnForTest = true;
    ClashService.resetForTest();
  });
  tearDown(() {
    ClashService.skipCoreSpawnForTest = false;
    ClashService.resetForTest();
  });

  for (final queuedRestart in [false, true]) {
    test(
      'a request waits for the final transport (queued restart: $queuedRestart)',
      () async {
        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final accepted = server.first;
        final client = await Socket.connect(
          InternetAddress.loopbackIPv4,
          server.port,
        );
        final peer = await accepted;
        addTearDown(() async {
          client.destroy();
          peer.destroy();
          await server.close();
        });
        final service = ClashService();
        service.serverCompleter.complete(server);
        final received = peer.transform(FrameDecoderTransformer()).first;
        final restart = service.reStart();
        final sending = Future<void>.value(
          service.sendMessage('queued request'),
        );
        final secondRestart = queuedRestart ? service.reStart() : null;
        await restart;
        await secondRestart;
        service.socketCompleter.complete(client);
        await sending.timeout(const Duration(seconds: 1));
        expect(
          await received.timeout(const Duration(seconds: 1)),
          'queued request',
        );
      },
    );
  }

  test(
    'failed desktop transport reports the failure without waiting for RPC timeout',
    () async {
      final service = ClashService();
      final failure = StateError('Core startup failed in isolated test');
      service.lastStartFailure = failure;
      await expectLater(
        service.invoke<bool>(
          method: ActionMethod.getIsInit,
          timeout: const Duration(milliseconds: 100),
        ),
        throwsA(same(failure)),
      );
      expect(service.callbackCompleterMap, isEmpty);
    },
  );

  test(
    'shutdown discards an unflushable socket without blocking teardown',
    () async {
      final service = ClashService();
      final socket = _UnflushableSocket();
      service.socketCompleter.complete(socket);
      final shutdown = service.shutdown();
      try {
        expect(
          await shutdown.timeout(const Duration(milliseconds: 200)),
          isTrue,
        );
        expect(socket.destroyed, isTrue);
        expect(service.socketCompleter.isCompleted, isFalse);
      } finally {
        socket.closed.complete();
        await shutdown;
      }
    },
  );
}

class _UnflushableSocket extends Fake implements Socket {
  final closed = Completer<void>();
  bool destroyed = false;

  @override
  Future<void> close() => closed.future;

  @override
  void destroy() => destroyed = true;
}
