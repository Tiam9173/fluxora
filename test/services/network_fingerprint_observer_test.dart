import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/services/network_fingerprint_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methodChannel = MethodChannel('dev.fluttercommunity.plus/connectivity');
  const eventChannel = EventChannel(
    'dev.fluttercommunity.plus/connectivity_status',
  );

  late NetworkFingerprintProvider provider;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    provider = NetworkFingerprintProvider();
  });

  tearDown(() async {
    provider.stop();
    messenger.setMockMethodCallHandler(methodChannel, null);
    messenger.setMockMethodCallHandler(MethodChannel(eventChannel.name), null);
  });

  test(
    'observes each platform result without changing fingerprint semantics',
    () async {
      final observed = <List<ConnectivityResult>>[];
      final changed = <String>[];
      final receivedBoth = Completer<void>();

      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        expect(call.method, 'check');
        return ['wifi'];
      });
      messenger.setMockMethodCallHandler(MethodChannel(eventChannel.name), (
        call,
      ) async {
        if (call.method == 'listen') {
          await messenger.handlePlatformMessage(
            eventChannel.name,
            eventChannel.codec.encodeSuccessEnvelope(['wifi']),
            (_) {},
          );
        }
        return null;
      });

      provider.onConnectivityResults = (results) {
        expect(
          () => results.add(ConnectivityResult.mobile),
          throwsUnsupportedError,
        );
        observed.add(results);
        if (observed.length == 2 && !receivedBoth.isCompleted) {
          receivedBoth.complete();
        }
      };
      provider.onChanged = changed.add;

      provider.start();
      await receivedBoth.future.timeout(const Duration(seconds: 1));

      expect(observed, [
        [ConnectivityResult.wifi],
        [ConnectivityResult.wifi],
      ]);
      expect(changed, [NetworkFingerprintProvider.wifi]);
      expect(provider.getCurrentFingerprint(), NetworkFingerprintProvider.wifi);
    },
  );

  test(
    'observer errors cannot block the existing fingerprint update',
    () async {
      final changed = Completer<void>();
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        expect(call.method, 'check');
        return ['mobile'];
      });
      messenger.setMockMethodCallHandler(
        MethodChannel(eventChannel.name),
        (call) async => null,
      );

      provider.onConnectivityResults = (_) => throw StateError('observer');
      provider.onChanged = (_) {
        if (!changed.isCompleted) changed.complete();
      };

      provider.start();
      await changed.future.timeout(const Duration(seconds: 1));

      expect(
        provider.getCurrentFingerprint(),
        NetworkFingerprintProvider.cellular,
      );
    },
  );
}
