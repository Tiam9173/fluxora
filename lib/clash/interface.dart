import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';

import 'package:fluxora/clash/message.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

mixin ClashInterface {
  Future<bool> init(InitParams params);

  Future<bool> preload();

  Future<bool> shutdown();

  Future<bool> get isInit;

  /// 内核进程是否已经存在。
  ///
  /// 与 `isInit` 的区别：`isInit` 走 invoke，**会为了回答问题而启动内核**；
  /// 这个只读本地状态，不会产生副作用。需要"内核在跑才做事"的地方用它。
  bool get hasLiveProcess;

  Future<bool> forceGc({bool forceFreeOSMemory = false});

  FutureOr<String> validateConfig(String data, {String? ageSecretKey});

  FutureOr<String> decryptAgeConfig(String data, String ageSecretKey);

  FutureOr<Result> getConfig(String path, {String? ageSecretKey});

  Future<Map<String, String>> generateAgeKeyPair();

  Future<Result<String>> convertAgeSecretKeyToPublicKey(String secretKey);

  Future<String> asyncTestDelay(String url, String proxyName);

  Future<String> asyncTestDelays(String params, Duration timeout);

  FutureOr<String> updateConfig(
    UpdateParams updateParams, {
    String? externalController,
  });

  FutureOr<String> setupConfig(SetupParams setupParams);

  FutureOr<Map> getProxies();

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams);

  Future<bool> startListener();

  Future<bool> stopListener();

  FutureOr<String> getExternalProviders();

  FutureOr<String>? getExternalProvider(String externalProviderName);

  Future<String> updateGeoData(UpdateGeoDataParams params);

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  });

  Future<String> updateExternalProvider(String providerName);

  FutureOr<String> parseExternalProviderContent(String providerName);

  FutureOr<String> getTraffic();

  FutureOr<String> getTotalTraffic();

  FutureOr<String> getCountryCode(String ip);

  FutureOr<String> getMemory();

  FutureOr<String> getCoreStatus();

  FutureOr<void> resetTraffic();

  FutureOr<void> startLog();

  FutureOr<void> stopLog();

  /// Serialised JSON of the buffered log history. Falls back to an empty array
  /// on the Go side, so this never throws for a cold buffer.
  FutureOr<String> getLogs();

  FutureOr<bool> clearLogs();

  Future<bool> crash();

  FutureOr<String> getConnections();

  FutureOr<Object?> getConnectionCount();

  FutureOr<bool> closeConnection(String id);

  FutureOr<bool> closeConnections();

  FutureOr<bool> resetConnections();

  Future<bool> setState(CoreState state);

  FutureOr<bool> flushFakeIP();

  FutureOr<bool> flushDnsCache();

  Future<String> getMode();
}

mixin AndroidClashInterface {
  Future<bool> updateDns(String value);

  Future<AndroidVpnOptions?> getAndroidVpnOptions();

  Future<String> getCurrentProfileName();

  Future<DateTime?> getRunTime();
}

/// item 6 ⑤ — same contract as [clashCoreForget], for discarded action
/// invocations: log-and-swallow instead of leaking an uncaught async error
/// when the core is not ready to answer.
void clashInvokeAndForget(FutureOr<Object?> result, String name) {
  Future.value(result).then<void>(
    (_) {},
    onError: (Object e) => commonPrint.log('$name ignored: $e'),
  );
}

abstract class ClashHandlerInterface with ClashInterface {
  Map<String, Completer> callbackCompleterMap = {};
  int _activeDelayTests = 0;
  int _delayEpoch = 0;
  int _delaySequence = 0;
  final _delayWaiters = Queue<Completer<void>>();

  void _retireDelayTests() {
    _delayEpoch++;
    _activeDelayTests = 0;
    while (_delayWaiters.isNotEmpty) {
      _delayWaiters.removeFirst().complete();
    }
    // Finish only delay RPCs, leaving configuration and lifecycle acknowledgements intact.
    for (final entry in callbackCompleterMap.entries.toList()) {
      if ((entry.key.startsWith('${ActionMethod.asyncTestDelay.name}#') ||
              entry.key.startsWith('${ActionMethod.asyncTestDelays.name}#')) &&
          !entry.value.isCompleted) {
        entry.value.complete('');
      }
    }
  }

  Future<void> handleResult(ActionResult result) async {
    final completer = callbackCompleterMap[result.id];
    if (completer?.isCompleted == true) return;
    try {
      switch (result.method) {
        case ActionMethod.message:
          clashMessage.controller.add(result.data);
          completer?.complete(true);
          return;
        case ActionMethod.getConfig:
        case ActionMethod.readProviderNodes:
        case ActionMethod.convertAgeSecretKeyToPublicKey:
          completer?.complete(result.toResult);
          return;
        case ActionMethod.generateAgeKeyPair:
          completer?.complete(result.data);
          return;
        default:
          completer?.complete(result.data);
          return;
      }
    } catch (e) {
      commonPrint.log('${result.id} error $e');
    }
  }

  FutureOr<void> sendMessage(String message);

  /// Transports can associate an RPC with the connection that actually sent it.
  FutureOr<void> sendRequest(String id, String message) => sendMessage(message);

  void onRequestFinished(String id) {}

  FutureOr<void> reStart();

  FutureOr<bool> destroy();

  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) => _invoke<T>(
    method: method,
    data: data,
    timeout: timeout,
    onTimeout: onTimeout,
    defaultValue: defaultValue,
  );

  Future<T> _invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
    bool timeoutAfterSend = false,
    void Function(Duration elapsed)? onRequestSent,
  }) async {
    final id = '${method.name}#${utils.id}';

    callbackCompleterMap[id] = Completer<T>();

    dynamic mDefaultValue = defaultValue;
    if (mDefaultValue == null) {
      if (T == String) {
        mDefaultValue = '';
      } else if (T == bool) {
        mDefaultValue = false;
      } else if (T == Map) {
        mDefaultValue = <String, dynamic>{};
      }
    }

    final completer = callbackCompleterMap[id] as Completer<T>;
    final sendTimer = onRequestSent == null ? null : (Stopwatch()..start());
    final sendFuture =
        Future<void>.sync(
              () => sendRequest(
                id,
                json.encode(Action(id: id, method: method, data: data)),
              ),
            )
            .then<void>((_) {
              if (sendTimer != null) {
                onRequestSent?.call(sendTimer.elapsed);
              }
            })
            .catchError((Object error, StackTrace stack) {
              if (!completer.isCompleted) {
                completer.completeError(error, stack);
              }
            });
    try {
      if (timeoutAfterSend) {
        // Readiness/reconnect time is not part of the network probe budget.
        // Retiring the RPC during a restart also releases this wait immediately.
        await Future.any<void>([
          sendFuture,
          completer.future.then<void>(
            (_) {},
            onError: (Object _, StackTrace _) {},
          ),
        ]).timeout(const Duration(seconds: 30));
      } else {
        unawaited(sendFuture);
      }

      return await completer.safeFuture(
        timeout: timeout,
        onTimeout:
            onTimeout ??
            () {
              return mDefaultValue;
            },
        functionName: id,
      );
    } finally {
      callbackCompleterMap.remove(id);
      onRequestFinished(id);
    }
  }

  @override
  Future<bool> init(InitParams params) {
    return invoke<bool>(
      method: ActionMethod.initClash,
      data: json.encode(params),
    );
  }

  @override
  Future<bool> setState(CoreState state) {
    return invoke<bool>(
      method: ActionMethod.setState,
      data: json.encode(state),
    );
  }

  @override
  shutdown() async {
    _retireDelayTests();
    return await invoke<bool>(
      method: ActionMethod.shutdown,
      timeout: Duration(seconds: 1),
    );
  }

  @override
  Future<bool> get isInit {
    return invoke<bool>(method: ActionMethod.getIsInit);
  }

  @override
  Future<bool> forceGc({bool forceFreeOSMemory = false}) {
    return invoke<bool>(
      method: ActionMethod.forceGc,
      data: forceFreeOSMemory ? 'true' : 'false',
    );
  }

  @override
  FutureOr<String> validateConfig(String data, {String? ageSecretKey}) {
    final params = {'data': data, 'age-secret-key': ageSecretKey ?? ''};
    return invoke<String>(
      method: ActionMethod.validateConfig,
      data: json.encode(params),
    );
  }

  @override
  FutureOr<String> decryptAgeConfig(String data, String ageSecretKey) {
    final params = {'data': data, 'age-secret-key': ageSecretKey};
    return invoke<String>(
      method: ActionMethod.decryptAgeConfig,
      data: json.encode(params),
    );
  }

  @override
  Future<String> updateConfig(
    UpdateParams updateParams, {
    String? externalController,
  }) async {
    return await invoke<String>(
      method: ActionMethod.updateConfig,
      data: json.encode({
        ...updateParams.toJson(),
        'external-controller': ?externalController,
      }),
      timeout: const Duration(seconds: 60),
      onTimeout: () => throw TimeoutException(
        'Core did not acknowledge configuration update',
      ),
    );
  }

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    final params = {'path': path, 'age-secret-key': ageSecretKey ?? ''};
    final res = await invoke<Result>(
      method: ActionMethod.getConfig,
      data: json.encode(params),
      timeout: const Duration(seconds: 15),
      onTimeout: () => throw TimeoutException(
        'Core did not return subscription configuration',
      ),
    );
    return res;
  }

  @override
  Future<String> setupConfig(SetupParams setupParams) async {
    _retireDelayTests();
    final data = await Isolate.run(() => json.encode(setupParams));
    return await invoke<String>(
      method: ActionMethod.setupConfig,
      data: data,
      timeout: const Duration(seconds: 60),
      onTimeout: () => throw TimeoutException(
        'Core did not acknowledge configuration setup',
      ),
    );
  }

  @override
  Future<bool> crash() {
    return invoke<bool>(method: ActionMethod.crash);
  }

  @override
  Future<Map> getProxies() {
    return invoke<Map>(
      method: ActionMethod.getProxies,
      timeout: Duration(seconds: 5),
    );
  }

  @override
  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) {
    return invoke<String>(
      method: ActionMethod.changeProxy,
      data: json.encode(changeProxyParams),
      timeout: const Duration(seconds: 10),
      onTimeout: () =>
          throw TimeoutException('Core did not acknowledge node selection'),
    );
  }

  @override
  FutureOr<String> getExternalProviders() {
    return invoke<String>(method: ActionMethod.getExternalProviders);
  }

  @override
  FutureOr<String> getExternalProvider(String externalProviderName) {
    return invoke<String>(
      method: ActionMethod.getExternalProvider,
      data: externalProviderName,
    );
  }

  @override
  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return invoke<String>(
      method: ActionMethod.updateGeoData,
      data: json.encode(params),
      timeout: Duration(minutes: 1),
    );
  }

  @override
  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return invoke<String>(
      method: ActionMethod.sideLoadExternalProvider,
      data: json.encode({'providerName': providerName, 'data': data}),
    );
  }

  @override
  Future<String> updateExternalProvider(String providerName) {
    return invoke<String>(
      method: ActionMethod.updateExternalProvider,
      data: providerName,
      timeout: Duration(minutes: 1),
    );
  }

  @override
  Future<String> parseExternalProviderContent(String providerName) {
    return invoke<String>(
      method: ActionMethod.parseExternalProviderContent,
      data: providerName,
    );
  }

  @override
  FutureOr<String> getConnections() {
    return invoke<String>(method: ActionMethod.getConnections);
  }

  @override
  FutureOr<Object?> getConnectionCount() {
    return invoke<Object?>(
      method: ActionMethod.getConnections,
      data: const {'countOnly': true},
    );
  }

  @override
  Future<bool> closeConnections() {
    return invoke<bool>(method: ActionMethod.closeConnections);
  }

  @override
  Future<bool> resetConnections() {
    return invoke<bool>(method: ActionMethod.resetConnections);
  }

  @override
  Future<bool> closeConnection(String id) {
    return invoke<bool>(method: ActionMethod.closeConnection, data: id);
  }

  @override
  FutureOr<String> getTotalTraffic() {
    return invoke<String>(method: ActionMethod.getTotalTraffic);
  }

  @override
  FutureOr<String> getTraffic() {
    return invoke<String>(method: ActionMethod.getTraffic);
  }

  @override
  resetTraffic() {
    clashInvokeAndForget(
      invoke(method: ActionMethod.resetTraffic),
      'resetTraffic',
    );
  }

  @override
  startLog() {
    clashInvokeAndForget(invoke(method: ActionMethod.startLog), 'startLog');
  }

  @override
  stopLog() {
    clashInvokeAndForget(invoke<bool>(method: ActionMethod.stopLog), 'stopLog');
  }

  @override
  getLogs() {
    return invoke<String>(method: ActionMethod.getLogs);
  }

  @override
  clearLogs() {
    return invoke<bool>(method: ActionMethod.clearLogs);
  }

  @override
  Future<bool> startListener() {
    return invoke<bool>(method: ActionMethod.startListener);
  }

  @override
  stopListener() {
    _retireDelayTests();
    return invoke<bool>(method: ActionMethod.stopListener);
  }

  @override
  Future<String> asyncTestDelay(String url, String proxyName) =>
      _testDelay(url, proxyName);

  @override
  Future<String> asyncTestDelays(String params, Duration timeout) =>
      _invoke<String>(
        method: ActionMethod.asyncTestDelays,
        data: params,
        timeout: timeout,
        timeoutAfterSend: true,
        onTimeout: () => '',
      );

  Future<String> asyncTestHopDelay(
    String url,
    String name,
    String provider, {
    required bool Function() isCurrent,
  }) => _testDelay(url, name, provider: provider, isCurrent: isCurrent);

  Future<String> _testDelay(
    String url,
    String proxyName, {
    String? provider,
    bool Function()? isCurrent,
  }) async {
    final epoch = _delayEpoch;
    final requestId = '$epoch.${++_delaySequence}';
    final requestTimer = Stopwatch()..start();
    var queueMs = 0;
    if (_activeDelayTests >= maxConcurrentDelayTests) {
      final queueTimer = Stopwatch()..start();
      final ready = Completer<void>();
      _delayWaiters.add(ready);
      await ready.future;
      queueMs = queueTimer.elapsedMilliseconds;
      if (epoch != _delayEpoch) return '';
    } else {
      _activeDelayTests++;
    }
    final configuredTimeout = globalState.config.healthCheckTimeout;
    final timeout = configuredTimeout > delayTestTimeout.inMilliseconds
        ? Duration(milliseconds: configuredTimeout)
        : delayTestTimeout;
    final rpcDeadline = timeout + const Duration(seconds: 2);
    final delayParams = {
      // An older Core must not silently test the first same-named proxy.
      if (provider == null)
        'proxy-name': proxyName
      else
        'hop': {'name': proxyName, 'provider': provider},
      'timeout': timeout.inMilliseconds,
      'test-url': url,
    };
    final rpcTimer = Stopwatch()..start();
    int? dispatchMs;
    var rpcTimedOut = false;
    try {
      // The picker or its active profile may have changed in the shared queue.
      if (isCurrent != null && !isCurrent()) return '';
      final result = await _invoke<String>(
        method: ActionMethod.asyncTestDelay,
        data: json.encode(delayParams),
        timeout: rpcDeadline,
        timeoutAfterSend: true,
        onRequestSent: (elapsed) => dispatchMs = elapsed.inMilliseconds,
        onTimeout: () {
          rpcTimedOut = true;
          return json.encode(Delay(name: proxyName, value: -1, url: url));
        },
      );
      if (result.isNotEmpty) {
        final delay = Delay.fromJson(
          json.decode(result) as Map<String, Object?>,
        );
        if ((delay.value ?? -1) < 0) {
          final outcome = rpcTimedOut
              ? 'rpc_timeout'
              : delay.timedOut == true
              ? 'core_probe_timeout'
              : 'core_failure_unclassified';
          final rpcElapsedMs = rpcTimer.elapsedMilliseconds;
          final responseWaitMs = dispatchMs == null
              ? -1
              : (rpcElapsedMs - dispatchMs!).clamp(0, rpcElapsedMs);
          commonPrint.log(
            '[DelayProbe] request=$requestId outcome=$outcome queue_ms=$queueMs '
            'dispatch_ms=${dispatchMs ?? -1} response_wait_ms=$responseWaitMs '
            'rpc_elapsed_ms=$rpcElapsedMs total_ms=${requestTimer.elapsedMilliseconds} '
            'timeout_ms=${timeout.inMilliseconds}',
          );
        }
      }
      return result;
    } catch (error) {
      final outcome = dispatchMs == null
          ? error is TimeoutException
                ? 'transport_ready_timeout'
                : 'transport_error'
          : 'response_decode_error';
      commonPrint.log(
        '[DelayProbe] request=$requestId outcome=$outcome '
        'error_type=${error.runtimeType} queue_ms=$queueMs '
        'dispatch_ms=${dispatchMs ?? -1} rpc_elapsed_ms=${rpcTimer.elapsedMilliseconds} '
        'total_ms=${requestTimer.elapsedMilliseconds}',
      );
      rethrow;
    } finally {
      if (epoch == _delayEpoch) {
        if (_delayWaiters.isEmpty) {
          _activeDelayTests--;
        } else {
          _delayWaiters.removeFirst().complete();
        }
      }
    }
  }

  @override
  FutureOr<String> getCountryCode(String ip) {
    return invoke<String>(method: ActionMethod.getCountryCode, data: ip);
  }

  @override
  FutureOr<String> getMemory() {
    return invoke<String>(method: ActionMethod.getMemory);
  }

  @override
  FutureOr<String> getCoreStatus() {
    return invoke<String>(method: ActionMethod.getCoreStatus);
  }

  @override
  FutureOr<bool> flushFakeIP() {
    return invoke<bool>(method: ActionMethod.flushFakeIP);
  }

  @override
  FutureOr<bool> flushDnsCache() {
    return invoke<bool>(method: ActionMethod.flushDnsCache);
  }

  @override
  Future<String> getMode() {
    return invoke<String>(method: ActionMethod.getMode);
  }

  @override
  Future<Map<String, String>> generateAgeKeyPair() async {
    final res = await invoke<Map>(method: ActionMethod.generateAgeKeyPair);
    return res.map((key, value) => MapEntry(key.toString(), value.toString()));
  }

  @override
  Future<Result<String>> convertAgeSecretKeyToPublicKey(
    String secretKey,
  ) async {
    final res = await invoke<Result>(
      method: ActionMethod.convertAgeSecretKeyToPublicKey,
      data: secretKey,
      defaultValue: Result.error('error'),
    );
    return Result<String>(
      data: res.data?.toString(),
      type: res.type,
      message: res.message,
    );
  }
}
