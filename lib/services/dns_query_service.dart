import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/preferences.dart';
import 'package:fluxora/common/request.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/state.dart';

class DnsControllerAccess {
  const DnsControllerAccess(this.uri, this.secret);

  final Uri uri;
  final String secret;

  static DnsControllerAccess fromEndpoint(String endpoint, String secret) {
    final uri = Uri.tryParse('http://$endpoint');
    if (uri == null ||
        !uri.hasPort ||
        uri.port < 1 ||
        uri.port > 65535 ||
        uri.userInfo.isNotEmpty ||
        uri.path.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        InternetAddress.tryParse(uri.host)?.isLoopback != true) {
      throw const DnsQueryException(DnsQueryFailure.controllerUnavailable);
    }
    return DnsControllerAccess(uri, secret);
  }
}

typedef DnsControllerLoader = Future<DnsControllerAccess?> Function();
typedef DnsSystemLookup =
    Future<List<InternetAddress>> Function(String, InternetAddressType);
typedef DnsHistoryRequest =
    Future<Response<dynamic>> Function({
      required Uri controller,
      required String secret,
      required CancelToken cancelToken,
      required Duration timeout,
      bool? enabled,
      bool clear,
    });
typedef DnsQueryRequest =
    Future<Response<dynamic>> Function({
      required Uri controller,
      required String secret,
      required String name,
      required String type,
      required String source,
      String? server,
      required CancelToken cancelToken,
      required Duration timeout,
    });

/// Local DNS diagnostics. Readiness is checked without core action/invoke calls,
/// so opening the page or querying a stopped core cannot start it.
class DnsQueryService {
  DnsQueryService({
    DnsControllerLoader? controllerLoader,
    DnsQueryRequest? queryRequest,
    DnsHistoryRequest? historyRequest,
    DnsSystemLookup? systemLookup,
    this.timeout = const Duration(seconds: 12),
  }) : _controllerLoader = controllerLoader ?? _loadController,
       _queryRequest = queryRequest ?? request.queryDns,
       _historyRequest = historyRequest ?? request.dnsHistory,
       _systemLookup =
           systemLookup ??
           ((name, type) => InternetAddress.lookup(name, type: type));

  final DnsControllerLoader _controllerLoader;
  final DnsQueryRequest _queryRequest;
  final DnsHistoryRequest _historyRequest;
  final DnsSystemLookup _systemLookup;
  final Duration timeout;

  DnsQuerySource get preferredSource =>
      _isReady() ? DnsQuerySource.core : DnsQuerySource.system;

  // A late start response must finish before a pause or a new page's
  // start reaches the controller. Cancelling the UI wait does not reorder
  // already submitted recording commands.
  static Future<void> _historyPending = Future<void>.value();

  static bool _isReady() =>
      globalState.isInit &&
      globalState.appState.isInit &&
      globalState.appState.runTime != null &&
      !globalState.appState.loading &&
      clashCore.hasLiveProcess;

  static Future<DnsControllerAccess?> _loadController() async {
    if (!_isReady()) return null;
    final prefs = await preferences.sharedPreferencesCompleter.future.timeout(
      const Duration(seconds: 1),
    );
    if (prefs == null) {
      throw const DnsQueryException(DnsQueryFailure.controllerUnavailable);
    }
    // Android's service isolate writes the actual controller and inherited
    // profile secret; do not substitute the optional override's empty secret.
    await prefs.reload();
    if (!_isReady()) return null;
    if (globalState.config.patchClashConfig.externalController ==
            ExternalControllerStatus.close &&
        !(prefs.getBool('force_loopback_controller') ?? true)) {
      throw const DnsQueryException(DnsQueryFailure.controllerUnavailable);
    }
    final endpoint = prefs.getString('core_endpoint');
    final secret = prefs.getString('core_secret');
    if (endpoint == null || secret == null) {
      throw const DnsQueryException(DnsQueryFailure.controllerUnavailable);
    }
    final session = globalState.sessionExternalController;
    if (session != null && session != endpoint) {
      throw const DnsQueryException(DnsQueryFailure.coreNotReady);
    }
    return DnsControllerAccess.fromEndpoint(endpoint, secret);
  }

  Future<DnsQueryResult> query(
    String input, {
    DnsRecordType type = DnsRecordType.a,
    DnsQuerySource source = DnsQuerySource.core,
    String? server,
    CancelToken? cancelToken,
  }) async {
    final String name;
    try {
      name = normalizeDnsQueryName(input);
    } on FormatException {
      throw const DnsQueryException(DnsQueryFailure.invalidName);
    }
    if (source == DnsQuerySource.system &&
        (type == DnsRecordType.a || type == DnsRecordType.aaaa)) {
      return _querySystemAddress(name, type, cancelToken);
    }
    String? queryServer;
    if (source == DnsQuerySource.custom) {
      try {
        queryServer = normalizeDnsQueryServer(server ?? '');
      } on FormatException {
        throw const DnsQueryException(DnsQueryFailure.invalidServer);
      }
    }
    return _withController(cancelToken, (access, token) async {
      final response = await _queryRequest(
        controller: access.uri,
        secret: access.secret,
        name: name,
        type: type.label,
        source: source.name,
        server: queryServer,
        cancelToken: token,
        timeout: timeout,
      );
      if (response.statusCode == HttpStatus.ok &&
          source != DnsQuerySource.core &&
          (response.data is! Map || response.data['Source'] == null)) {
        throw const DnsQueryException(DnsQueryFailure.unsupported);
      }
      return parseResponse(response, name: name, type: type, source: source);
    });
  }

  Future<DnsQueryResult> _querySystemAddress(
    String name,
    DnsRecordType type,
    CancelToken? cancelToken,
  ) async {
    if (cancelToken?.isCancelled == true) {
      throw const DnsQueryException(DnsQueryFailure.cancelled);
    }
    final watch = Stopwatch()..start();
    try {
      final addressType = type == DnsRecordType.a
          ? InternetAddressType.IPv4
          : InternetAddressType.IPv6;
      // The OS owns this lookup and offers no cancellation API. Stop waiting on
      // cancellation and ignore its late result; do not issue follow-up queries.
      final addresses = await Future.any([
        _systemLookup(name, addressType),
        if (cancelToken != null)
          cancelToken.whenCancel.then<List<InternetAddress>>((_) {
            throw const DnsQueryException(DnsQueryFailure.cancelled);
          }),
      ]).timeout(timeout);
      if (cancelToken?.isCancelled == true) {
        throw const DnsQueryException(DnsQueryFailure.cancelled);
      }
      final unique = addresses
          .where((address) => address.type == addressType)
          .map((address) => address.address)
          .toSet();
      if (unique.isEmpty) {
        throw const DnsQueryException(DnsQueryFailure.systemLookup);
      }
      return DnsQueryResult(
        name: name,
        type: type,
        rcode: null,
        source: DnsQuerySource.system,
        durationMs: watch.elapsedMicroseconds / 1000,
        answers: List.unmodifiable(
          unique.map(
            (address) =>
                DnsResourceRecord(name: name, type: type.code, data: address),
          ),
        ),
      );
    } on DnsQueryException {
      rethrow;
    } on TimeoutException {
      throw const DnsQueryException(DnsQueryFailure.timeout);
    } catch (_) {
      throw const DnsQueryException(DnsQueryFailure.systemLookup);
    }
  }

  Future<DnsEventSnapshot> history({
    bool? enabled,
    bool clear = false,
    CancelToken? cancelToken,
  }) {
    final operation = _historyPending.then((_) {
      if (cancelToken?.isCancelled == true) {
        throw const DnsQueryException(DnsQueryFailure.cancelled);
      }
      return _withController(null, (access, token) async {
        if (cancelToken?.isCancelled == true) {
          throw const DnsQueryException(DnsQueryFailure.cancelled);
        }
        final response = await _historyRequest(
          controller: access.uri,
          secret: access.secret,
          enabled: enabled,
          clear: clear,
          cancelToken: token,
          timeout: timeout,
        );
        if (response.statusCode != HttpStatus.ok) {
          parseResponse(response, name: '', type: DnsRecordType.a);
        }
        return DnsEventSnapshot.fromJson(response.data);
      });
    });
    _historyPending = operation.then<void>((_) {}, onError: (Object _) {});
    if (cancelToken == null) return operation;
    return Future.any([
      operation,
      cancelToken.whenCancel.then<DnsEventSnapshot>((_) {
        throw const DnsQueryException(DnsQueryFailure.cancelled);
      }),
    ]);
  }

  /// Shares the exact local-controller access policy with DNS diagnostics.
  Future<Object?> readRules(CancelToken cancelToken) =>
      _withController(cancelToken, (access, token) async {
        final result = await request.readRules(
          controller: access.uri,
          secret: access.secret,
          cancelToken: token,
          timeout: timeout,
        );
        if (result.statusCode != HttpStatus.ok) return null;
        return result.data;
      });

  Future<T> _withController<T>(
    CancelToken? cancelToken,
    Future<T> Function(DnsControllerAccess, CancelToken) action,
  ) async {
    final token = cancelToken ?? CancelToken();
    void checkCancelled() {
      if (token.isCancelled) {
        throw const DnsQueryException(DnsQueryFailure.cancelled);
      }
    }

    try {
      checkCancelled();
      final operation = (() async {
        final access = await _controllerLoader();
        checkCancelled();
        if (access == null) {
          throw const DnsQueryException(DnsQueryFailure.coreNotReady);
        }
        // Also validates injected loaders before any client receives a secret.
        DnsControllerAccess.fromEndpoint(access.uri.authority, access.secret);
        if (access.uri.scheme != 'http' ||
            access.uri.path.isNotEmpty ||
            access.uri.hasQuery ||
            access.uri.hasFragment) {
          throw const DnsQueryException(DnsQueryFailure.controllerUnavailable);
        }
        final result = await action(access, token);
        checkCancelled();
        return result;
      })();
      final result =
          await Future.any<T>([
            operation,
            token.whenCancel.then<T>((_) {
              throw const DnsQueryException(DnsQueryFailure.cancelled);
            }),
          ]).timeout(
            timeout,
            onTimeout: () {
              token.cancel('DNS query timeout');
              throw const DnsQueryException(DnsQueryFailure.timeout);
            },
          );
      return result;
    } on DnsQueryException {
      rethrow;
    } on TimeoutException {
      token.cancel('DNS query timeout');
      throw const DnsQueryException(DnsQueryFailure.timeout);
    } on DioException catch (error) {
      final failure = switch (error.type) {
        DioExceptionType.cancel => DnsQueryFailure.cancelled,
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => DnsQueryFailure.timeout,
        _ => DnsQueryFailure.network,
      };
      throw DnsQueryException(failure);
    } on FormatException {
      throw const DnsQueryException(DnsQueryFailure.invalidResponse);
    } catch (_) {
      // Endpoint data, upstream errors and HTTP exceptions may include secrets.
      // The UI receives a stable category only, never the raw error text.
      throw const DnsQueryException(DnsQueryFailure.network);
    }
  }

  static DnsQueryResult parseResponse(
    Response<dynamic> response, {
    required String name,
    required DnsRecordType type,
    DnsQuerySource source = DnsQuerySource.core,
  }) {
    final status = response.statusCode;
    if (status == HttpStatus.ok) {
      try {
        return DnsQueryResult.fromJson(
          response.data,
          name: name,
          type: type,
          source: source,
        );
      } on FormatException {
        throw const DnsQueryException(DnsQueryFailure.invalidResponse);
      }
    }
    final body = response.data;
    final message = body is Map && body['message'] is String
        ? (body['message'] as String).toLowerCase()
        : '';
    final failure = switch (status) {
      HttpStatus.unauthorized => DnsQueryFailure.unauthorized,
      HttpStatus.forbidden => DnsQueryFailure.forbidden,
      HttpStatus.notFound ||
      HttpStatus.notImplemented => DnsQueryFailure.unsupported,
      HttpStatus.badRequest when message.contains('query type') =>
        DnsQueryFailure.unsupportedType,
      HttpStatus.badRequest when message.contains('query server') =>
        DnsQueryFailure.invalidServer,
      HttpStatus.requestTimeout ||
      HttpStatus.gatewayTimeout => DnsQueryFailure.timeout,
      _ when message.contains('dns section is disabled') =>
        DnsQueryFailure.dnsDisabled,
      _ when message.contains('query cancelled') => DnsQueryFailure.cancelled,
      _
          when message.contains('deadline exceeded') ||
              message.contains('timeout') =>
        DnsQueryFailure.timeout,
      _ => DnsQueryFailure.serverError,
    };
    throw DnsQueryException(failure, httpStatus: status);
  }
}
