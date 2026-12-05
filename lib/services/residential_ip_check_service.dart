import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart' show CancelToken;
import 'package:fluxora/models/chain_proxy.dart';

/// Availability and IP attribution are separate from credential acceptance.
enum ResidentialIpVerdict {
  usable,
  hosted,
  mismatch,
  authFailed,
  unreachable,
  timedOut,
  targetFailed,
  protocolError,
  unsupported,
  cancelled,
  invalidInput,
  invalidResponse,
  certificateError,
}

enum ProxyAuthentication { notChecked, verified, notRequired, rejected }

class ResidentialIpCheckResult {
  final ResidentialIpVerdict verdict;
  final String message;
  final ProxyAuthentication authentication;
  final bool tunnelEstablished;
  final String? exitIp;
  final String? country;
  final String? isp;
  final bool? looksHosted;
  final int? latencyMs;

  const ResidentialIpCheckResult({
    required this.verdict,
    required this.message,
    this.authentication = ProxyAuthentication.notChecked,
    this.tunnelEstablished = false,
    this.exitIp,
    this.country,
    this.isp,
    this.looksHosted,
    this.latencyMs,
  });

  bool get isUsable => const {
    ResidentialIpVerdict.usable,
    ResidentialIpVerdict.hosted,
    ResidentialIpVerdict.mismatch,
  }.contains(verdict);
}

/// Tests the supplied credentials, including unsaved edits, without loading a
/// Core configuration or changing the selected proxy. No implicit route retry.
class ResidentialIpCheckService {
  const ResidentialIpCheckService({
    this.timeout = const Duration(seconds: 12),
    this.echoUrl = 'https://get.geojs.io/v1/ip/geo.json',
    this.securityContext,
  });

  final Duration timeout;
  final String echoUrl;
  final SecurityContext? securityContext;

  Future<ResidentialIpCheckResult> check(
    LandingProxy proxy, {
    String? expectedIp,
    int? mixedPort,
    CancelToken? cancelToken,
  }) async {
    final session = _ProbeSession(securityContext);
    final watch = Stopwatch()..start();
    var auth = ProxyAuthentication.notChecked;
    var tunnel = false;
    try {
      final uri = Uri.tryParse(echoUrl);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.port < 1 ||
          uri.port > 65535 ||
          uri.userInfo.isNotEmpty ||
          proxy.server.trim().isEmpty ||
          proxy.server.contains(RegExp(r'[\s/\r\n]')) ||
          proxy.port < 1 ||
          proxy.port > 65535 ||
          (mixedPort != null && (mixedPort < 1 || mixedPort > 65535))) {
        throw const _ProbeFailure(ResidentialIpVerdict.invalidInput);
      }
      if (proxy.protocol != ChainProxyProtocol.socks5 &&
          proxy.protocol != ChainProxyProtocol.http) {
        throw const _ProbeFailure(ResidentialIpVerdict.unsupported);
      }
      final user = utf8.encode(proxy.username);
      final pass = utf8.encode(proxy.password);
      if (proxy.protocol == ChainProxyProtocol.socks5 &&
          (user.isNotEmpty || pass.isNotEmpty) &&
          (user.isEmpty ||
              pass.isEmpty ||
              user.length > 255 ||
              pass.length > 255)) {
        throw const _ProbeFailure(ResidentialIpVerdict.invalidInput);
      }
      if (proxy.protocol == ChainProxyProtocol.http &&
          proxy.username.contains(':')) {
        throw const _ProbeFailure(ResidentialIpVerdict.invalidInput);
      }
      if (cancelToken?.isCancelled ?? false) {
        throw const _ProbeFailure(ResidentialIpVerdict.cancelled);
      }

      Future<ResidentialIpCheckResult> run() async {
        Future<_SocketInput> connectProxy() async {
          var socket = await session.connect(
            mixedPort == null ? proxy.server : '127.0.0.1',
            mixedPort ?? proxy.port,
          );
          var input = _SocketInput(socket);
          session.inputs.add(input);
          if (mixedPort != null) {
            // The running rules reach the selected residential server; the
            // residential handshake itself is still performed below.
            await _socksTunnel(input, proxy.server, proxy.port, '', '', (_) {});
          }
          if (proxy.tls) {
            input.pause();
            socket = await session.secure(
              socket,
              proxy.sni?.isNotEmpty == true ? proxy.sni! : proxy.server,
            );
            input = _SocketInput(socket);
            session.inputs.add(input);
          }
          return input;
        }

        var input = await connectProxy();
        if (proxy.protocol == ChainProxyProtocol.socks5) {
          await _socksTunnel(
            input,
            uri.host,
            uri.port,
            proxy.username,
            proxy.password,
            (value) => auth = value,
          );
        } else {
          var reply = await _httpTunnel(input, uri.host, uri.port);
          if (reply.status == HttpStatus.proxyAuthenticationRequired) {
            if (proxy.username.isEmpty && proxy.password.isEmpty) {
              auth = ProxyAuthentication.rejected;
              throw const _ProbeFailure(ResidentialIpVerdict.authFailed);
            }
            if (!RegExp(
              r'^proxy-authenticate:.*\bbasic\b',
              multiLine: true,
              caseSensitive: false,
            ).hasMatch(reply.headers)) {
              throw const _ProbeFailure(ResidentialIpVerdict.unsupported);
            }
            input.socket.destroy();
            input = await connectProxy();
            reply = await _httpTunnel(
              input,
              uri.host,
              uri.port,
              credential: base64Encode(
                utf8.encode('${proxy.username}:${proxy.password}'),
              ),
            );
            if (reply.status == HttpStatus.proxyAuthenticationRequired) {
              auth = ProxyAuthentication.rejected;
              throw const _ProbeFailure(ResidentialIpVerdict.authFailed);
            }
            if (reply.status >= 200 && reply.status < 300) {
              auth = ProxyAuthentication.verified;
            }
          } else if (reply.status >= 200 && reply.status < 300) {
            auth = ProxyAuthentication.notRequired;
          }
          if (reply.status < 200 || reply.status >= 300) {
            throw const _ProbeFailure(ResidentialIpVerdict.targetFailed);
          }
        }
        tunnel = true;
        input.pause();
        // TLS also gives HttpClient a fresh stream after the proxy handshake.
        // The original socket is never listened to twice.
        final secure = await session.secure(input.socket, uri.host);
        final client = HttpClient(context: securityContext);
        session.client = client;
        client.findProxy = (_) => 'DIRECT'; // factory owns the tunneled socket
        var handedOff = false;
        client.connectionFactory = (url, _, _) async {
          if (handedOff) {
            throw const _ProbeFailure(ResidentialIpVerdict.invalidResponse);
          }
          handedOff = true;
          return ConnectionTask.fromSocket(
            Future.value(secure),
            secure.destroy,
          );
        };
        final request = await client.getUrl(uri);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close();
        if (response.statusCode != HttpStatus.ok) {
          throw const _ProbeFailure(ResidentialIpVerdict.invalidResponse);
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response) {
          if (bytes.length + chunk.length > 64 * 1024) {
            throw const _ProbeFailure(ResidentialIpVerdict.invalidResponse);
          }
          bytes.add(chunk);
        }
        final json = jsonDecode(utf8.decode(bytes.takeBytes()));
        if (json is! Map) {
          throw const _ProbeFailure(ResidentialIpVerdict.invalidResponse);
        }
        final ip = json['ip'] ?? json['query'];
        if (ip is! String || InternetAddress.tryParse(ip) == null) {
          throw const _ProbeFailure(ResidentialIpVerdict.invalidResponse);
        }
        final hosting = json['hosting'];
        final isProxy = json['proxy'];
        final hosted = hosting is bool || isProxy is bool
            ? hosting == true || isProxy == true
            : null;
        final verdict = decideVerdict(
          exitIp: ip,
          expectedIp: expectedIp,
          looksHosted: hosted,
        );
        return ResidentialIpCheckResult(
          verdict: verdict,
          message: describeVerdict(verdict),
          authentication: auth,
          tunnelEstablished: tunnel,
          exitIp: ip,
          country: json['country'] is String ? json['country'] as String : null,
          isp: (json['organization_name'] ?? json['isp']) is String
              ? (json['organization_name'] ?? json['isp']) as String
              : null,
          looksHosted: hosted,
          latencyMs: watch.elapsedMilliseconds,
        );
      }

      return await Future.any([
        run(),
        if (cancelToken != null)
          cancelToken.whenCancel.then<ResidentialIpCheckResult>(
            (_) => throw const _ProbeFailure(ResidentialIpVerdict.cancelled),
          ),
      ]).timeout(timeout);
    } catch (error) {
      final verdict = switch (error) {
        _ProbeFailure() => error.verdict,
        TimeoutException() => ResidentialIpVerdict.timedOut,
        HandshakeException() ||
        TlsException() => ResidentialIpVerdict.certificateError,
        FormatException() ||
        HttpException() => ResidentialIpVerdict.invalidResponse,
        _ => ResidentialIpVerdict.unreachable,
      };
      return ResidentialIpCheckResult(
        verdict: verdict,
        message: describeVerdict(verdict),
        authentication: auth,
        tunnelEstablished: tunnel,
        latencyMs: watch.elapsedMilliseconds,
      );
    } finally {
      session.close();
    }
  }

  static ResidentialIpVerdict decideVerdict({
    required String? exitIp,
    String? expectedIp,
    bool? looksHosted,
  }) {
    final address = exitIp == null ? null : InternetAddress.tryParse(exitIp);
    if (address == null) return ResidentialIpVerdict.unreachable;
    final expected = expectedIp?.trim();
    if (expected != null &&
        expected.isNotEmpty &&
        InternetAddress.tryParse(expected)?.address != address.address) {
      return ResidentialIpVerdict.mismatch;
    }
    return looksHosted == true
        ? ResidentialIpVerdict.hosted
        : ResidentialIpVerdict.usable;
  }

  static String describeVerdict(ResidentialIpVerdict verdict) =>
      switch (verdict) {
        ResidentialIpVerdict.usable => '代理可用，已通过 HTTPS 获取出口 IP',
        ResidentialIpVerdict.hosted => '代理可用，IP 数据源将出口标记为机房或代理',
        ResidentialIpVerdict.mismatch => '代理可用，出口 IP 与预期不一致',
        ResidentialIpVerdict.authFailed => '代理拒绝了认证，请核对账号密码及供应商访问权限',
        ResidentialIpVerdict.unreachable => '连接失败或被对端关闭，未能完成检测',
        ResidentialIpVerdict.timedOut => '检测超时，可检查网络或稍后重试',
        ResidentialIpVerdict.targetFailed => '代理无法连接检测目标',
        ResidentialIpVerdict.protocolError => '代理协议响应无效，请核对协议和端口',
        ResidentialIpVerdict.unsupported =>
          '此检测支持 SOCKS5 和 HTTP Basic；其他协议请用内核节点测试',
        ResidentialIpVerdict.cancelled => '检测已取消',
        ResidentialIpVerdict.invalidInput =>
          '地址、端口或认证格式无效；SOCKS5 账号密码须各为 1–255 个 UTF-8 字节',
        ResidentialIpVerdict.invalidResponse => '出口查询服务返回无效响应，可稍后重试',
        ResidentialIpVerdict.certificateError => 'TLS 握手或证书验证失败',
      };
}

class _ProbeFailure implements Exception {
  const _ProbeFailure(this.verdict);
  final ResidentialIpVerdict verdict;
}

/// Owns every stage so timeout/cancel also closes late DNS/TLS connections.
class _ProbeSession {
  _ProbeSession(this.context);
  final SecurityContext? context;
  final sockets = <Socket>[];
  final inputs = <_SocketInput>[];
  final connecting = <ConnectionTask<Socket>>[];
  HttpClient? client;
  bool closed = false;

  Socket own(Socket socket) {
    if (closed) {
      socket.destroy();
      throw const _ProbeFailure(ResidentialIpVerdict.cancelled);
    }
    sockets.add(socket);
    return socket;
  }

  Future<Socket> connect(String host, int port) async {
    if (closed) throw const _ProbeFailure(ResidentialIpVerdict.cancelled);
    final task = await Socket.startConnect(host, port);
    if (closed) {
      task.cancel();
      throw const _ProbeFailure(ResidentialIpVerdict.cancelled);
    }
    connecting.add(task);
    return task.socket.then(own);
  }

  Future<Socket> secure(Socket socket, String host) {
    if (closed) throw const _ProbeFailure(ResidentialIpVerdict.cancelled);
    return SecureSocket.secure(
      socket,
      host: host,
      context: context,
      supportedProtocols: ['http/1.1'],
    ).then(own);
  }

  void close() {
    closed = true;
    client?.close(force: true);
    for (final task in connecting) {
      task.cancel();
    }
    for (final socket in sockets.reversed) {
      socket.destroy();
    }
    for (final input in inputs) {
      input.close();
    }
  }
}

class _SocketInput {
  _SocketInput(this.socket) {
    subscription = socket.listen(
      (data) {
        buffer.addAll(data);
        if (buffer.length > 64 * 1024) {
          error = const _ProbeFailure(ResidentialIpVerdict.protocolError);
          socket.destroy();
        }
        wake();
      },
      onDone: () {
        done = true;
        wake();
      },
      onError: (Object e) {
        error = e;
        wake();
      },
    );
  }
  final Socket socket;
  late final StreamSubscription<Uint8List> subscription;
  final buffer = <int>[];
  Completer<void>? pending;
  Object? error;
  bool done = false;

  void wake() {
    pending?.complete();
    pending = null;
  }

  Future<void> more() {
    if (error != null) return Future.error(error!);
    if (done) {
      return Future.error(const SocketException('Proxy closed connection'));
    }
    pending = Completer<void>();
    return pending!.future;
  }

  Future<List<int>> read(int count) async {
    while (buffer.length < count) {
      await more();
    }
    final result = buffer.sublist(0, count);
    buffer.removeRange(0, count);
    return result;
  }

  Future<String> headers() async {
    while (true) {
      for (var i = 0; i + 3 < buffer.length; i++) {
        if (buffer[i] == 13 &&
            buffer[i + 1] == 10 &&
            buffer[i + 2] == 13 &&
            buffer[i + 3] == 10) {
          if (i + 4 > 16 * 1024) {
            throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
          }
          return ascii.decode(await read(i + 4));
        }
      }
      if (buffer.length > 16 * 1024) {
        throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
      }
      await more();
    }
  }

  void pause() {
    if (buffer.isNotEmpty) {
      throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
    }
    subscription.pause();
  }

  void close() {
    done = true;
    wake();
    unawaited(subscription.cancel());
  }
}

Future<void> _socksTunnel(
  _SocketInput input,
  String host,
  int port,
  String username,
  String password,
  void Function(ProxyAuthentication) onAuth,
) async {
  final hasAuth = username.isNotEmpty || password.isNotEmpty;
  input.socket.add(hasAuth ? [5, 2, 2, 0] : [5, 1, 0]);
  final method = await input.read(2);
  if (method[0] != 5) {
    throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
  }
  if (method[1] == 255) {
    throw const _ProbeFailure(ResidentialIpVerdict.unsupported);
  }
  if (method[1] == 2 && hasAuth) {
    final user = utf8.encode(username), pass = utf8.encode(password);
    input.socket.add([1, user.length, ...user, pass.length, ...pass]);
    final reply = await input.read(2);
    if (reply[0] != 1) {
      throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
    }
    if (reply[1] != 0) {
      onAuth(ProxyAuthentication.rejected);
      throw const _ProbeFailure(ResidentialIpVerdict.authFailed);
    }
    onAuth(ProxyAuthentication.verified);
  } else if (method[1] == 0) {
    onAuth(ProxyAuthentication.notRequired);
  } else {
    throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
  }
  final ip = InternetAddress.tryParse(host);
  final address = ip == null ? utf8.encode(host) : ip.rawAddress;
  if (ip == null && address.length > 255) {
    throw const _ProbeFailure(ResidentialIpVerdict.invalidInput);
  }
  input.socket.add([
    5,
    1,
    0,
    if (ip == null) ...[
      3,
      address.length,
    ] else if (ip.type == InternetAddressType.IPv4)
      1
    else
      4,
    ...address,
    port >> 8,
    port & 255,
  ]);
  final reply = await input.read(4);
  if (reply[0] != 5 || reply[2] != 0) {
    throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
  }
  if (reply[1] != 0) {
    throw const _ProbeFailure(ResidentialIpVerdict.targetFailed);
  }
  final count = switch (reply[3]) {
    1 => 4,
    4 => 16,
    3 => (await input.read(1)).first,
    _ => throw const _ProbeFailure(ResidentialIpVerdict.protocolError),
  };
  await input.read(count + 2);
}

Future<({int status, String headers})> _httpTunnel(
  _SocketInput input,
  String host,
  int port, {
  String? credential,
}) async {
  final authority = '${host.contains(':') ? '[$host]' : host}:$port';
  input.socket.write(
    'CONNECT $authority HTTP/1.1\r\nHost: $authority\r\n'
    '${credential == null ? '' : 'Proxy-Authorization: Basic $credential\r\n'}\r\n',
  );
  final headers = await input.headers();
  final match = RegExp(r'^HTTP/1\.[01] ([0-9]{3})(?: |\r)').firstMatch(headers);
  if (match == null) {
    throw const _ProbeFailure(ResidentialIpVerdict.protocolError);
  }
  return (status: int.parse(match[1]!), headers: headers);
}
