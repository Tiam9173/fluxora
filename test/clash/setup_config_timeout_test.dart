import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';

const _update = UpdateParams(
  tun: Tun(),
  mixedPort: 17890,
  allowLan: false,
  findProcessMode: FindProcessMode.off,
  mode: Mode.rule,
  logLevel: LogLevel.info,
  ipv6: false,
  tcpConcurrent: true,
  externalController: ExternalControllerStatus.close,
  unifiedDelay: true,
);

class _UnresponsiveCore extends ClashHandlerInterface {
  _UnresponsiveCore([this.expectedMethod = ActionMethod.setupConfig]);
  final ActionMethod expectedMethod;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  void sendMessage(String message) {}

  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, expectedMethod);
    return onTimeout != null ? await onTimeout() : (defaultValue ?? '') as T;
  }
}

class _BrokenTransportCore extends ClashHandlerInterface {
  @override
  bool get hasLiveProcess => true;

  @override
  Future<bool> preload() async => true;

  @override
  void sendMessage(String message) => throw StateError('IPC unavailable');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _AcceptingCore extends ClashHandlerInterface {
  Map<String, dynamic>? received;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  void sendMessage(String message) {
    final action = jsonDecode(message) as Map;
    received = jsonDecode(action['data'] as String) as Map<String, dynamic>;
    callbackCompleterMap[action['id']]!.complete('');
  }
}

void main() {
  test(
    'hot updates serialize the session controller address without rewriting settings',
    () async {
      final core = _AcceptingCore();
      expect(
        await core.updateConfig(_update, externalController: '127.0.0.1:19091'),
        isEmpty,
      );
      expect(core.received!['external-controller'], '127.0.0.1:19091');
      expect(core.received!['mixed-port'], 17890);
      expect(core.received!['allow-lan'], false);
      expect(_update.externalController, ExternalControllerStatus.close);
      expect(await core.updateConfig(_update, externalController: ''), isEmpty);
      expect(core.received!['external-controller'], '');
    },
  );
  test(
    'missing update acknowledgement is an error, never empty success',
    () async {
      await expectLater(
        _UnresponsiveCore(ActionMethod.updateConfig).updateConfig(_update),
        throwsA(isA<TimeoutException>()),
      );
    },
  );
  test(
    'missing subscription read acknowledgement is not an empty valid config',
    () async {
      await expectLater(
        _UnresponsiveCore(
          ActionMethod.getConfig,
        ).getConfig('isolated-fixture.yaml'),
        throwsA(isA<TimeoutException>()),
      );
    },
  );
  test(
    'missing setup acknowledgement is an error, never empty success',
    () async {
      await expectLater(
        _UnresponsiveCore().setupConfig(
          const SetupParams(
            selectedMap: {},
            testUrl: 'https://example.invalid',
          ),
        ),
        throwsA(isA<TimeoutException>()),
      );
    },
  );

  test(
    'IPC send failures reach the request without waiting for its timeout',
    () async {
      await expectLater(
        _BrokenTransportCore().getConfig('isolated-fixture.yaml'),
        throwsA(isA<StateError>()),
      );
    },
  );
}
