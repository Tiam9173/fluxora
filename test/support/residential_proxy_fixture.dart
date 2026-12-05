import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/services/residential_ip_check_service.dart';

/// Loopback protocol servers; no Core, production config or Internet required.
class ResidentialProxyFixture {
  late HttpServer echo;
  late ServerSocket server;
  final sockets = <Socket>[];
  final targets = <(String, int)>[];
  final credentials = <(String, String)>[];
  final requests = <String>[];
  final connected = Completer<void>();
  String user = 'test-user';
  String password = ' test-password ';
  int method = 2;
  int connectReply = 0;
  int httpStatus = 200;
  bool silent = false;
  bool eof = false;
  bool malformed = false;
  bool fragmented = false;
  bool chunked = true;
  bool ipv6Reply = false;
  bool tlsProxy = false;
  bool forward = false;
  String challenge = 'Basic realm="test"';
  Object payload = {
    'ip': '198.51.100.42',
    'country': 'Test Country',
    'organization_name': 'Test ISP',
  };
  ChainProxyProtocol protocol = ChainProxyProtocol.socks5;
  int echoStatus = HttpStatus.ok;
  int echoRequests = 0;

  SecurityContext get trust => SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificates('test/fixtures/subscription_tls/localhost.pem');
  SecurityContext get identity => SecurityContext()
    ..useCertificateChain('test/fixtures/subscription_tls/localhost.pem')
    ..usePrivateKey('test/fixtures/subscription_tls/localhost-key.pem');

  Future<void> start() async {
    echo = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      identity,
    );
    echo.listen((request) async {
      echoRequests++;
      request.response.statusCode = echoStatus;
      request.response.headers.contentType = ContentType.json;
      final body = payload is String ? payload as String : jsonEncode(payload);
      if (!chunked) request.response.contentLength = utf8.encode(body).length;
      if (chunked) {
        request.response.write(body.substring(0, body.length ~/ 2));
        await request.response.flush();
        request.response.write(body.substring(body.length ~/ 2));
      } else {
        request.response.write(body);
      }
      await request.response.close();
    });
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) async {
      sockets.add(socket);
      try {
        if (tlsProxy) {
          socket = await SecureSocket.secureServer(socket, identity);
          sockets.add(socket);
        }
        if (!connected.isCompleted) connected.complete();
        final input = _Input(socket);
        if (silent) {
          await input.read(100000);
          return;
        }
        if (eof) {
          socket.destroy();
          return;
        }
        if (protocol == ChainProxyProtocol.socks5) {
          await _socks(input);
        } else {
          await _http(input);
        }
      } catch (_) {
        // Failed/cancelled probes intentionally close their connection.
        socket.destroy();
      }
    });
  }

  LandingProxy get proxy => LandingProxy(
    id: 'probe',
    name: 'Residential test',
    server: '127.0.0.1',
    port: server.port,
    username: user,
    password: password,
    protocol: protocol,
    tls: tlsProxy,
    sni: tlsProxy ? 'localhost' : null,
  );

  ResidentialIpCheckService service({
    Duration timeout = const Duration(seconds: 3),
    bool trusted = true,
  }) => ResidentialIpCheckService(
    echoUrl: 'https://localhost:${echo.port}/ip',
    timeout: timeout,
    securityContext: trusted ? trust : null,
  );

  Future<void> send(Socket socket, List<int> bytes) async {
    if (fragmented) {
      for (final byte in bytes) {
        socket.add([byte]);
        await socket.flush();
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    } else {
      socket.add(bytes);
    }
  }

  Future<void> _socks(_Input input) async {
    final hello = await input.read(2);
    await input.read(hello[1]);
    await send(input.socket, [malformed ? 4 : 5, method]);
    if (malformed || method == 255) return;
    if (method == 2) {
      final auth = await input.read(2);
      final username = utf8.decode(await input.read(auth[1]));
      final size = (await input.read(1)).first;
      final pass = utf8.decode(await input.read(size));
      credentials.add((username, pass));
      final ok = username == user && pass == password;
      await send(input.socket, [1, ok ? 0 : 1]);
      if (!ok) return;
    }
    final header = await input.read(4);
    final host = switch (header[3]) {
      1 => InternetAddress.fromRawAddress(
        Uint8List.fromList(await input.read(4)),
      ).address,
      4 => InternetAddress.fromRawAddress(
        Uint8List.fromList(await input.read(16)),
      ).address,
      _ => utf8.decode(await input.read((await input.read(1)).first)),
    };
    final bytes = await input.read(2);
    final port = bytes[0] * 256 + bytes[1];
    targets.add((host, port));
    await send(input.socket, [
      5,
      connectReply,
      0,
      ipv6Reply ? 4 : 1,
      ...List.filled(ipv6Reply ? 16 : 4, 0),
      0,
      0,
    ]);
    if (connectReply == 0) await _bridge(input, host, port);
  }

  Future<void> _http(_Input input) async {
    final header = StringBuffer();
    while (!header.toString().endsWith('\r\n\r\n')) {
      header.writeCharCode((await input.read(1)).first);
    }
    final raw = header.toString();
    requests.add(raw);
    final credential = RegExp(
      r'Proxy-Authorization: Basic ([^\r]+)',
    ).firstMatch(raw)?[1];
    if (method != 0 &&
        credential != base64Encode(utf8.encode('$user:$password'))) {
      input.socket.write(
        'HTTP/1.1 407 Proxy Authentication Required\r\nProxy-Authenticate: $challenge\r\nContent-Length: 0\r\n\r\n',
      );
      return;
    }
    final target = Uri.parse('https://${raw.split(' ')[1]}');
    targets.add((target.host, target.port));
    input.socket.write('HTTP/1.1 $httpStatus Result\r\n\r\n');
    if (httpStatus >= 200 && httpStatus < 300) {
      await _bridge(input, target.host, target.port);
    }
  }

  Future<void> _bridge(_Input input, String host, int port) async {
    final remote = await Socket.connect(
      forward ? host : '127.0.0.1',
      forward ? port : echo.port,
    );
    sockets.add(remote);
    remote.listen(
      input.socket.add,
      onDone: input.socket.destroy,
      onError: (_) => input.socket.destroy(),
    );
    if (input.buffer.isNotEmpty) {
      remote.add(input.buffer);
      input.buffer.clear();
    }
    while (await input.iterator.moveNext()) {
      remote.add(input.iterator.current);
    }
    remote.destroy();
  }

  Future<void> close() async {
    for (final socket in sockets) {
      socket.destroy();
    }
    await server.close();
    await echo.close(force: true);
  }
}

class _Input {
  _Input(this.socket) : iterator = StreamIterator(socket);
  final Socket socket;
  final StreamIterator<Uint8List> iterator;
  final buffer = <int>[];
  Future<List<int>> read(int n) async {
    while (buffer.length < n) {
      if (!await iterator.moveNext()) throw const SocketException('EOF');
      buffer.addAll(iterator.current);
    }
    final bytes = buffer.sublist(0, n);
    buffer.removeRange(0, n);
    return bytes;
  }
}
