import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:ui';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/startup_cancellation.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/plugins/service.dart';
import 'package:fluxora/state.dart';
import 'package:synchronized/synchronized.dart';

import 'generated/clash_ffi.dart';
import 'interface.dart';

/// Extracts the payload from the `ActionResult` envelope returned by
/// `ClashLibHandler.invokeAction`.
///
/// The raw FFI call returns `{id, method, data, code}`, not the action's data
/// itself. Callers that need the payload (for example `getTraffic`) must unwrap
/// it; parsing the envelope as if it were the payload silently turns every
/// numeric field into zero.
String? decodeActionResultData(String raw) {
  if (raw.isEmpty) return null;
  try {
    final decoded = json.decode(raw);
    if (decoded is! Map) return null;
    final code = decoded['code'];
    if (code is num && code != 0) return null;
    final data = decoded['data'];
    if (data is String) return data;
    if (data is Map || data is List) return json.encode(data);
    return null;
  } catch (_) {
    return null;
  }
}

class ClashLib extends ClashHandlerInterface with AndroidClashInterface {
  // 内核跑在同一进程里，没有独立进程可观察；保持原有行为。
  @override
  bool get hasLiveProcess => true;
  static ClashLib? _instance;
  static const _serviceCallTimeout = Duration(seconds: 2);
  static const _serviceInitTimeout = Duration(seconds: 6);
  Completer<bool> _canSendCompleter = Completer();
  Future<void>? _ipcConnectFuture;
  Future<bool>? _destroyFuture;
  bool _transportStopped = false;
  final _requestPorts = <String, SendPort>{};
  SendPort? sendPort;
  final receiverPort = ReceivePort();

  ClashLib._internal() {
    receiverPort.listen((message) {
      if (message is SendPort) {
        if (_transportStopped) return;
        if (sendPort != message) _retirePort(sendPort);
        if (_canSendCompleter.isCompleted) {
          sendPort = null;
          _canSendCompleter = Completer();
        }
        sendPort = message;
        _canSendCompleter.complete(true);
      } else {
        handleResult(ActionResult.fromJson(json.decode(message)));
      }
    });
    unawaited(
      _connectService().catchError((Object error) {
        commonPrint.log('ClashLib: initial IPC connection failed: $error');
      }),
    );
  }

  @override
  preload() => _canSendCompleter.future;

  Future<void> _connectService() {
    final connecting = _ipcConnectFuture;
    if (connecting != null) return connecting;
    if (_canSendCompleter.isCompleted) _canSendCompleter = Completer();
    final readiness = _canSendCompleter;
    late final Future<void> connection;
    connection = _initService()
        .catchError((Object error, StackTrace stack) {
          if (!readiness.isCompleted) {
            readiness.complete(false);
          }
          if (identical(_ipcConnectFuture, connection)) {
            _ipcConnectFuture = null;
          }
          Error.throwWithStackTrace(error, stack);
        })
        .whenComplete(() {
          if (identical(_ipcConnectFuture, connection)) {
            _ipcConnectFuture = null;
          }
        });
    _ipcConnectFuture = connection;
    return connection;
  }

  Future<void> _initService() async {
    _ensureTransportActive();
    _registerMainPort(receiverPort.sendPort);
    final native = service;
    if (native == null) throw StateError('Android service is unavailable');
    final alreadyRunning = await native.isServiceEngineRunning().timeout(
      _serviceCallTimeout,
    );
    _ensureTransportActive();
    if (alreadyRunning) {
      await native.reconnectIpc().timeout(_serviceCallTimeout);
    } else {
      await native.destroy().timeout(_serviceCallTimeout);
      _ensureTransportActive();
      if (await native.init().timeout(_serviceInitTimeout) != true) {
        throw StateError('Android service initialization was not acknowledged');
      }
    }
    await _waitForIpc();
  }

  Future<void> _waitForIpc() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      _ensureTransportActive();
      final connected = await _canSendCompleter.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      );
      _ensureTransportActive();
      if (connected) return;
      if (attempt < 2) {
        commonPrint.log(
          'ClashLib: IPC attempt ${attempt + 1}/3 failed, retrying...',
        );
        await service?.reconnectIpc().timeout(_serviceCallTimeout);
      }
    }
    throw TimeoutException('Android service IPC failed after 3 attempts');
  }

  void _registerMainPort(SendPort sendPort) {
    IsolateNameServer.removePortNameMapping(mainIsolate);
    IsolateNameServer.registerPortWithName(sendPort, mainIsolate);
  }

  factory ClashLib() {
    _instance ??= ClashLib._internal();
    return _instance!;
  }

  /// A closed SendPort silently drops messages; rebind before a profile apply.
  Future<void> refreshIpc() async {
    final destroying = _destroyFuture;
    if (destroying != null) await destroying;
    final previousConnection = _ipcConnectFuture;
    if (_transportStopped && previousConnection != null) {
      // Keep the stop guard until the old native await has unwound. Otherwise
      // a late "engine absent" reply can destroy/recreate the next session.
      try {
        await previousConnection;
      } catch (_) {
        // Its caller retains the failure; this explicit rebind gets a new try.
      }
    }
    if (globalState.isExiting) throw StateError('Android IPC is shutting down');
    _transportStopped = false;
    _retirePort(sendPort);
    sendPort = null;
    _registerMainPort(receiverPort.sendPort);
    await _connectService();
    if (sendPort == null) await _connectService();
    if (sendPort == null) {
      throw StateError('Unable to reconnect to the VPN service');
    }
  }

  @override
  Future<bool> destroy() {
    final pending = _destroyFuture;
    if (pending != null) return pending;
    _transportStopped = true;
    _retirePort(sendPort);
    sendPort = null;
    if (!_canSendCompleter.isCompleted) _canSendCompleter.complete(false);
    _canSendCompleter = Completer<bool>()..complete(false);
    late final Future<bool> operation;
    operation =
        (() async {
          if (await service?.destroy().timeout(_serviceCallTimeout) != true) {
            throw StateError('Android service shutdown was not acknowledged');
          }
          return true;
        })().whenComplete(() {
          if (identical(_destroyFuture, operation)) _destroyFuture = null;
        });
    return _destroyFuture = operation;
  }

  @override
  reStart() => refreshIpc();

  @override
  Future<bool> get isInit async {
    Future<bool> read() => invoke<bool>(
      method: ActionMethod.getIsInit,
      timeout: _serviceCallTimeout,
      onTimeout: () => throw TimeoutException(
        'Android Core initialization query did not reply',
        _serviceCallTimeout,
      ),
    );
    try {
      return await read();
    } on TimeoutException {
      // A closed SendPort silently accepts messages. Retry only this cheap,
      // read-only query after rebinding; never replay lifecycle commands.
      _ensureTransportActive();
      await refreshIpc();
      return read();
    }
  }

  @override
  Future<Result> getConfig(String path, {String? ageSecretKey}) async {
    try {
      return await super.getConfig(path, ageSecretKey: ageSecretKey);
    } on TimeoutException {
      // A SendPort to an old service isolate drops messages without throwing.
      // Rebind only this read-only request; parsing failures are not retried.
      await refreshIpc();
      return super.getConfig(path, ageSecretKey: ageSecretKey);
    }
  }

  @override
  Future<bool> shutdown() async {
    try {
      return await super.shutdown();
    } finally {
      // Relaunch must not race a still-pending destroy of the previous engine.
      await destroy();
    }
  }

  @override
  Future<void> sendMessage(String message) => _sendMessage(message);

  @override
  Future<void> sendRequest(String id, String message) =>
      _sendMessage(message, requestId: id);

  @override
  void onRequestFinished(String id) => _requestPorts.remove(id);

  void _ensureTransportActive({bool allowExit = false}) {
    if (_transportStopped || (globalState.isExiting && !allowExit)) {
      throw StateError('Android IPC is shutting down');
    }
  }

  void _retirePort(SendPort? port) {
    if (port == null) return;
    for (final entry in _requestPorts.entries.toList()) {
      if (entry.value != port) continue;
      _requestPorts.remove(entry.key);
      final pending = callbackCompleterMap[entry.key];
      if (pending != null && !pending.isCompleted) {
        pending.completeError(StateError('Android Core IPC was disconnected'));
      }
    }
  }

  Future<void> _sendMessage(String message, {String? requestId}) async {
    final method = (json.decode(message) as Map)['method'];
    final closing = method == ActionMethod.shutdown.name;
    _ensureTransportActive(allowExit: closing);
    // Mesh status and commands use only the existing service; a page poll or
    // late operation must not recreate an engine after failed initialization.
    if (method != ActionMethod.trafficInsights.name &&
        method != ActionMethod.meshControl.name) {
      final ready = await _canSendCompleter.future;
      _ensureTransportActive(allowExit: closing);
      if (!ready) {
        // A final shutdown may use a live IPC link, but must never start one.
        if (closing) throw StateError('Android service IPC is not connected');
        commonPrint.log('ClashLib: IPC is unavailable, reconnecting');
        await refreshIpc();
      }
    }
    final currentPort = sendPort;
    if (currentPort == null) {
      throw StateError('Android service IPC is not connected');
    }
    if (requestId != null) {
      final pending = callbackCompleterMap[requestId];
      if (pending == null || pending.isCompleted) return;
      _requestPorts[requestId] = currentPort;
    }
    try {
      currentPort.send(message);
    } catch (e) {
      _retirePort(currentPort);
      rethrow;
    }
  }

  // @override
  // Future<bool> stopTun() {
  //   return invoke<bool>(
  //     method: ActionMethod.stopTun,
  //   );
  // }

  @override
  Future<AndroidVpnOptions?> getAndroidVpnOptions() async {
    final res = await invoke<String>(method: ActionMethod.getAndroidVpnOptions);
    if (res.isEmpty) return null;
    return AndroidVpnOptions.fromJson(json.decode(res));
  }

  @override
  Future<bool> updateDns(String value) {
    return invoke<bool>(method: ActionMethod.updateDns, data: value);
  }

  @override
  Future<DateTime?> getRunTime() async {
    final runTimeString = await invoke<String>(method: ActionMethod.getRunTime);
    if (runTimeString.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  @override
  Future<String> getCurrentProfileName() {
    return invoke<String>(method: ActionMethod.getCurrentProfileName);
  }
}

class ClashLibHandler {
  static ClashLibHandler? _instance;

  @visibleForTesting
  static ClashLibHandler? instanceOverride;

  late final ClashFFI clashFFI;

  late final DynamicLibrary lib;

  @visibleForTesting
  ClashLibHandler.withBindings(
    this.clashFFI, {
    Future<String> Function(String, Duration?)? dispatch,
  }) : _dispatchForTest = dispatch;

  ClashLibHandler._internal() : _dispatchForTest = null {
    lib = DynamicLibrary.open('libclash.so');
    clashFFI = ClashFFI(lib);
    clashFFI.initNativeApiBridge(NativeApi.initializeApiDLData);
  }

  factory ClashLibHandler() {
    if (instanceOverride case final handler?) return handler;
    _instance ??= ClashLibHandler._internal();
    return _instance!;
  }

  final _dnsConfigLock = Lock();
  final Future<String> Function(String, Duration?)? _dispatchForTest;

  Future<String> invokeAction(String actionParams, {Duration? timeout}) {
    final action = jsonDecode(actionParams) as Map<String, dynamic>;
    if (action['method'] == 'setupConfig' ||
        action['method'] == 'updateAndroidPrivateDns') {
      return _dnsConfigLock.synchronized(() async {
        // Serialize UI applies and background updates, and read the provider
        // inside that queue so a slow earlier request cannot restore an old host.
        final host = await utils.requireAndroidPrivateDnsServerName();
        if (action['method'] == 'setupConfig') {
          final params =
              jsonDecode(action['data'] as String) as Map<String, dynamic>;
          params['android-private-dns'] = host;
          action['data'] = jsonEncode(params);
        } else {
          action['data'] = host;
        }
        return _invokeAction(
          jsonEncode(action),
          timeout:
              timeout ??
              Duration(seconds: action['method'] == 'setupConfig' ? 60 : 5),
        );
      });
    }
    return _invokeAction(actionParams, timeout: timeout);
  }

  Future<String> _invokeAction(String actionParams, {Duration? timeout}) {
    if (_dispatchForTest case final dispatch?) {
      return dispatch(actionParams, timeout);
    }
    final completer = Completer<String>();
    final receiver = ReceivePort();
    receiver.listen((message) {
      if (!completer.isCompleted) {
        completer.complete(message);
        receiver.close();
      }
    });
    final actionParamsChar = actionParams.toNativeUtf8().cast<Char>();
    clashFFI.invokeAction(actionParamsChar, receiver.sendPort.nativePort);
    malloc.free(actionParamsChar);
    return timeout == null
        ? completer.future
        : completer.future.timeout(timeout).whenComplete(receiver.close);
  }

  Future<void>? _privateDnsRefresh;
  bool _privateDnsRefreshPending = false;

  Future<void> refreshAndroidPrivateDns() {
    _privateDnsRefreshPending = true;
    return _privateDnsRefresh ??= _refreshAndroidPrivateDns().whenComplete(() {
      _privateDnsRefresh = null;
    });
  }

  Future<void> _refreshAndroidPrivateDns() async {
    while (_privateDnsRefreshPending) {
      _privateDnsRefreshPending = false;
      final response =
          jsonDecode(
                await invokeAction(
                  jsonEncode({
                    'id': 'private-dns-refresh',
                    'method': 'updateAndroidPrivateDns',
                    'data': '', // Read from Android inside the mutation queue.
                  }),
                  timeout: const Duration(seconds: 5),
                ),
              )
              as Map;
      if (response['code'] != 0 || response['data'] != '') {
        throw StateError('Private DNS update failed: ${response['data']}');
      }
    }
  }

  /// Same as [invokeAction], but returns the action payload instead of the
  /// enclosing `ActionResult` JSON.
  Future<String?> invokeActionData(String actionParams) async {
    final raw = await invokeAction(actionParams);
    return decodeActionResultData(raw);
  }

  void attachMessagePort(int messagePort) {
    clashFFI.attachMessagePort(messagePort);
  }

  void updateDns(String dns) {
    final dnsChar = dns.toNativeUtf8().cast<Char>();
    clashFFI.updateDns(dnsChar);
    malloc.free(dnsChar);
  }

  void setState(CoreState state) {
    final stateChar = json.encode(state).toNativeUtf8().cast<Char>();
    clashFFI.setState(stateChar);
    malloc.free(stateChar);
  }

  String getCurrentProfileName() {
    final currentProfileRaw = clashFFI.getCurrentProfileName();
    final currentProfile = currentProfileRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(currentProfileRaw);
    return currentProfile;
  }

  AndroidVpnOptions getAndroidVpnOptions() {
    final vpnOptionsRaw = clashFFI.getAndroidVpnOptions();
    final vpnOptions = json.decode(vpnOptionsRaw.cast<Utf8>().toDartString());
    clashFFI.freeCString(vpnOptionsRaw);
    return AndroidVpnOptions.fromJson(vpnOptions);
  }

  Traffic getTraffic() {
    final trafficRaw = clashFFI.getTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString));
  }

  Traffic getTotalTraffic(bool value) {
    final trafficRaw = clashFFI.getTotalTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString));
  }

  Future<bool> startListener() async {
    final result = await invokeAction(
      '{"id":"startListener","method":"startListener"}',
    );
    return (json.decode(result) as Map)['data'] == true;
  }

  Future<bool> stopListener() async {
    // A synchronous FFI stop blocks this isolate, including its timeout timers.
    final result =
        json.decode(
              await invokeAction(
                '{"id":"stopListener","method":"stopListener"}',
                timeout: const Duration(seconds: 3),
              ),
            )
            as Map;
    return result['code'] == 0 && result['data'] == true;
  }

  DateTime? getRunTime() {
    final runTimeRaw = clashFFI.getRunTime();
    final runTimeString = runTimeRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(runTimeRaw);
    if (runTimeString.isEmpty) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
  }) async {
    final path = await appPath.getProfilePath(id);
    final params = {'path': path, 'age-secret-key': ageSecretKey ?? ''};
    return using((arena) {
      final pathChar = json
          .encode(params)
          .toNativeUtf8(allocator: arena)
          .cast<Char>();
      final configRaw = clashFFI.getConfig(pathChar);
      if (configRaw == nullptr) return <String, dynamic>{};
      try {
        final configString = configRaw.cast<Utf8>().toDartString();
        final decoded = json.decode(configString);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
        return <String, dynamic>{};
      } finally {
        clashFFI.freeCString(configRaw);
      }
    });
  }

  Future<String> quickStart(
    InitParams initParams,
    Future<SetupParams> Function() prepareConfig,
    CoreState state, {
    Completer<void>? cancellation,
  }) async {
    final initialized =
        jsonDecode(
              await invokeAction(
                jsonEncode(
                  Action(
                    id: 'quick-start-init',
                    method: ActionMethod.initClash,
                    data: jsonEncode(initParams),
                  ),
                ),
                timeout: const Duration(seconds: 5),
              ),
            )
            as Map;
    if (initialized['code'] != 0 || initialized['data'] != true) {
      throw StateError('Could not initialize the core configuration directory');
    }
    // Provider expansion needs the same home directory as the foreground core.
    checkStartupCancellation(cancellation);
    final setupParams = await prepareConfig();
    checkStartupCancellation(cancellation);
    return _dnsConfigLock.synchronized(() async {
      final params = json.encode({
        ...setupParams.toJson(),
        'android-private-dns': await utils.requireAndroidPrivateDnsServerName(),
      });
      checkStartupCancellation(cancellation);
      // Allocate the reply port only after fallible platform reads and cancel
      // checks. Keep final publication in the same queue as foreground applies.
      final completer = Completer<String>();
      final receiver = ReceivePort();
      receiver.listen((message) {
        if (!completer.isCompleted) completer.complete(message);
      });
      try {
        using((arena) {
          clashFFI.quickStart(
            json.encode(initParams).toNativeUtf8(allocator: arena).cast<Char>(),
            params.toNativeUtf8(allocator: arena).cast<Char>(),
            json.encode(state).toNativeUtf8(allocator: arena).cast<Char>(),
            receiver.sendPort.nativePort,
          );
        });
        return await completer.future.timeout(const Duration(seconds: 60));
      } finally {
        receiver.close();
      }
    });
  }
}

ClashLib? get clashLib =>
    system.isAndroid && !globalState.isService ? ClashLib() : null;

ClashLibHandler? get clashLibHandler =>
    system.isAndroid && globalState.isService ? ClashLibHandler() : null;
