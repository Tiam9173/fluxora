import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:yaml/yaml.dart';

const tvPairPrefix = 'fluxora-tv://';
const tvProfileLimit = 1024 * 1024;
const _nonce = 12;
const _mac = 16;
const _maxFrame = tvProfileLimit + 1 + _nonce + _mac;
final _cipher = AesGcm.with256bits();

typedef TvUploadPayload = ({
  bool isFile,
  String url,
  String name,
  String content,
});
typedef TvUploadParse = ({TvUploadPayload? payload, String? error});

/// Compatible input shape for existing callers. File structure is checked
/// separately on the receiving side before offering the confirmation.
TvUploadParse parseTvUploadPayload(Map<String, dynamic> data) {
  if (data['type'] == 'file' || data.containsKey('content')) {
    final content = data['content'];
    if (content is! String || content.trim().isEmpty) {
      return (payload: null, error: 'Content is empty');
    }
    final raw = data['name'];
    final name = raw == null || raw == '' ? 'config.yaml' : raw;
    if (name is! String ||
        !RegExp(
          r'^[^/\\\x00-\x1f]{1,200}\.ya?ml$',
          caseSensitive: false,
        ).hasMatch(name) ||
        content.length > tvProfileLimit ||
        utf8.encode(content).length > tvProfileLimit) {
      return (payload: null, error: 'Invalid request');
    }
    return (
      payload: (isFile: true, url: '', name: name, content: content),
      error: null,
    );
  }
  final url = data['url'] is String ? (data['url'] as String).trim() : '';
  final uri = url.length <= 8192 ? Uri.tryParse(url) : null;
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      RegExp(r'[\x00-\x20\\]').hasMatch(url)) {
    return (payload: null, error: 'Invalid URL');
  }
  return (
    payload: (isFile: false, url: url, name: '', content: ''),
    error: null,
  );
}

bool _yamlProfile(String content) {
  try {
    // Avoid recursively expanding YAML aliases; Core remains authoritative.
    final root = loadYaml(content);
    return root is Map &&
        (root['proxies'] is List ||
            root['proxy-providers'] is Map ||
            root['rules'] is List ||
            root['rule'] is List ||
            root['rule-providers'] is Map ||
            root['proxy-groups'] is List ||
            root['dns'] is Map);
  } catch (_) {
    return false;
  }
}

bool _lan(String address) {
  final ip = InternetAddress.tryParse(address);
  if (ip == null ||
      ip.type != InternetAddressType.IPv4 ||
      ip.address != address) {
    return false;
  }
  final b = ip.rawAddress;
  return b[0] == 10 ||
      (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
      (b[0] == 192 && b[1] == 168);
}

Future<Uint8List> _readBounded(Stream<List<int>> body, int limit) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in body.timeout(const Duration(seconds: 8))) {
    if (bytes.length + chunk.length > limit) throw const FormatException();
    bytes.add(chunk);
  }
  return bytes.takeBytes();
}

/// An optical pairing code, never a browser URL. Neither the endpoint path
/// nor either HTTP message contains the shared key or plaintext credentials.
class TvPairing {
  TvPairing._(this.host, this.port, this._key);
  final String host;
  final int port;
  final SecretKey _key;
  static Future<TvPairing> create(String host, int port) async {
    if (!_lan(host) || port < 1 || port > 65535) throw const FormatException();
    return TvPairing._(host, port, await _cipher.newSecretKey());
  }

  Future<String> code() async =>
      '$tvPairPrefix$host:$port/v1#${base64Url.encode(await _key.extractBytes())}';

  static TvPairing parse(String value) {
    if (value.length > 128 || !value.startsWith(tvPairPrefix)) {
      throw const FormatException();
    }
    final uri = Uri.parse(value);
    if (!_lan(uri.host) ||
        uri.port < 1 ||
        uri.port > 65535 ||
        !uri.hasPort ||
        uri.userInfo.isNotEmpty ||
        uri.path != '/v1' ||
        uri.hasQuery) {
      throw const FormatException();
    }
    final key = base64Url.decode(uri.fragment);
    if (key.length != 32) throw const FormatException();
    return TvPairing._(uri.host, uri.port, SecretKey(key));
  }

  Future<SecretBox> seal(TvUploadPayload payload) => _cipher.encrypt(
    [
      payload.isFile ? 1 : 0,
      ...utf8.encode(payload.isFile ? payload.content : payload.url),
    ],
    secretKey: _key,
    aad: const [1, 0],
  );

  Future<TvUploadPayload> open(SecretBox box) async {
    final bytes = await _cipher.decrypt(
      box,
      secretKey: _key,
      aad: const [1, 0],
    );
    if (bytes.isEmpty || bytes.first > 1 || bytes.length > tvProfileLimit + 1) {
      throw const FormatException();
    }
    final text = utf8.decode(bytes.sublist(1));
    final payload = parseTvUploadPayload({
      if (bytes.first == 1) 'content': text else 'url': text,
    }).payload;
    if (payload == null ||
        (payload.isFile && !await Isolate.run(() => _yamlProfile(text)))) {
      throw const FormatException();
    }
    return payload;
  }

  // Authenticate the verdict against this exact upload. HTTP status alone
  // cannot confirm that the TV completed an import.
  Future<SecretBox> receipt(SecretBox request, bool accepted) =>
      _cipher.encrypt(
        [accepted ? 1 : 0],
        secretKey: _key,
        aad: [1, 1, ...request.mac.bytes],
      );

  Future<bool> verify(SecretBox request, SecretBox reply) async {
    final bytes = await _cipher.decrypt(
      reply,
      secretKey: _key,
      aad: [1, 1, ...request.mac.bytes],
    );
    return bytes.length == 1 && bytes.single == 1;
  }

  Future<bool> send(TvUploadPayload payload) async {
    final box = await seal(payload);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..findProxy = (_) => 'DIRECT';
    try {
      final request = await client.post(host, port, '/v1');
      final frame = box.concatenation();
      request.followRedirects = false;
      request.headers.contentType = ContentType.binary;
      request.contentLength = frame.length;
      request.add(frame);
      final response = await request.close().timeout(
        const Duration(minutes: 2),
      );
      if (response.statusCode != HttpStatus.ok) return false;
      final reply = await _readBounded(response, _nonce + 1 + _mac);
      return await verify(
        box,
        SecretBox.fromConcatenation(
          reply,
          nonceLength: _nonce,
          macLength: _mac,
        ),
      );
    } finally {
      client.close(force: true);
    }
  }
}

class TvReceiver {
  TvReceiver(this.pairing, {Duration lifetime = const Duration(minutes: 2)})
    : _lifetime = lifetime;
  final TvPairing pairing;
  final Duration _lifetime;
  final Stopwatch _age = Stopwatch()..start();
  bool _claimed = false;
  bool _busy = false;
  bool _closed = false;
  bool get expired => _closed || _age.elapsed >= _lifetime;
  void close() {
    _closed = true;
  }

  Future<SecretBox?> receive(
    Stream<List<int>> body,
    Future<bool> Function(TvUploadPayload) confirm,
    Future<void> Function(TvUploadPayload) add,
  ) async {
    if (expired || _busy || _claimed) return null;
    _busy = true;
    try {
      final frame = await _readBounded(
        body,
        _maxFrame,
      ).timeout(const Duration(seconds: 12));
      final box = SecretBox.fromConcatenation(
        frame,
        nonceLength: _nonce,
        macLength: _mac,
      );
      final payload = await pairing.open(box);
      if (expired) return null;
      _claimed = true;
      try {
        if (await confirm(payload) && !expired) {
          await add(payload);
          return await pairing.receipt(box, true);
        }
      } catch (_) {
        // Neither the LAN nor the local dialog needs raw exceptions.
      }
      return await pairing.receipt(box, false);
    } finally {
      _busy = false;
    }
  }
}
