import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/plugins/tile.dart';

class _PendingTile with TileListener {
  final pending = Completer<void>();
  @override
  Future<void> onStart() => pending.future;
  @override
  Future<void> onStop() => pending.future;
}

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('app'),
          (_) async => true,
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('app'), null);
  });
  testWidgets(
    'tile errors return a redacted platform failure and remain retryable',
    (tester) async {
      final listener = _PendingTile();
      Tile.instance.addListener(listener);
      addTearDown(() => Tile.instance.removeListener(listener));
      ByteData? reply;
      final response = tester.binding.defaultBinaryMessenger
          .handlePlatformMessage(
            'tile',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('start'),
            ),
            (data) => reply = data,
          );
      await tester.pump();
      listener.pending.completeError(
        StateError('https://fixture.invalid/subscription?token=fixture-secret'),
      );
      await response;
      expect(
        () => const StandardMethodCodec().decodeEnvelope(reply!),
        throwsA(
          isA<PlatformException>()
              .having((e) => e.code, 'code', 'TILE_ACTION_FAILED')
              .having(
                (e) => e.message,
                'message',
                isNot(contains('fixture-secret')),
              ),
        ),
      );
      expect(tester.takeException(), isNull);
      Tile.instance.removeListener(listener);
      final retry = _PendingTile()..pending.complete();
      Tile.instance.addListener(retry);
      addTearDown(() => Tile.instance.removeListener(retry));
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'tile',
        const StandardMethodCodec().encodeMethodCall(const MethodCall('start')),
        (data) => reply = data,
      );
      expect(const StandardMethodCodec().decodeEnvelope(reply!), isNull);
    },
  );

  for (final action in ['start', 'stop']) {
    testWidgets('tile $action acknowledges completion rather than dispatch', (
      tester,
    ) async {
      final listener = _PendingTile();
      Tile.instance.addListener(listener);
      addTearDown(() => Tile.instance.removeListener(listener));
      var replied = false;
      final response = tester.binding.defaultBinaryMessenger
          .handlePlatformMessage(
            'tile',
            const StandardMethodCodec().encodeMethodCall(MethodCall(action)),
            (_) => replied = true,
          );
      await tester.pump();
      final repliedEarly = replied;
      listener.pending.complete();
      await response;
      expect(repliedEarly, isFalse);
      expect(replied, isTrue);
    });
  }
}
