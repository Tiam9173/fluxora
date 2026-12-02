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
typedef DnsQueryRequest =
    Future<Response<dynamic>> Function({
      required Uri controller,
      required String secret,
      required String name,
      required String type,
      required CancelToken cancelToken,
      required Duration timeout,
    });

/// Read-only controller access. No core action/invoke call is needed to resolve
/// readiness, so opening the page or querying a stopped core cannot start it.
class DnsQueryService {
  DnsQueryService({
    DnsControllerLoader? controllerLoader,
    DnsQueryRequest? queryRequest,
    this.timeout = const Duration(seconds: 12),
  }) : _controllerLoader = controllerLoader ?? _loadController,
       _queryRequest = queryRequest ?? request.queryDns;

  final DnsControllerLoader _controllerLoader;
  final DnsQueryRequest _queryRequest;
  final Duration timeout;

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
    CancelToken? cancelToken,
  }) async {
    final String name;
    try {
      name = normalizeDnsQueryName(input);
    } on FormatException {
      throw const DnsQueryException(DnsQueryFailure.invalidName);
    }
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
        final response = await _queryRequest(
          controller: access.uri,
          secret: access.secret,
          name: name,
          type: type.label,
          cancelToken: token,
          timeout: timeout,
        );
        checkCancelled();
        return parseResponse(response, name: name, type: type);
      })();
      final result =
          await Future.any<DnsQueryResult>([
            operation,
            token.whenCancel.then<DnsQueryResult>((_) {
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
  }) {
    final status = response.statusCode;
    if (status == HttpStatus.ok) {
      try {
        return DnsQueryResult.fromJson(response.data, name: name, type: type);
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
      HttpStatus.requestTimeout ||
      HttpStatus.gatewayTimeout => DnsQueryFailure.timeout,
      _ when message.contains('dns section is disabled') =>
        DnsQueryFailure.dnsDisabled,
      _
          when message.contains('deadline exceeded') ||
              message.contains('timeout') =>
        DnsQueryFailure.timeout,
      _ => DnsQueryFailure.serverError,
    };
    throw DnsQueryException(failure, httpStatus: status);
  }
}
