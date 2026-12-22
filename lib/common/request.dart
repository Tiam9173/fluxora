import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:intl/intl.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/cupertino.dart';

class _DecompressedResponseLimitExceeded extends FormatException {
  const _DecompressedResponseLimitExceeded()
    : super('Decompressed response exceeds 64 MiB');
}

class _ResponseBodyLimitExceeded extends FormatException {
  const _ResponseBodyLimitExceeded()
    : super('HTTP response body exceeds 64 MiB');
}

class _LimitedByteSink extends ByteConversionSinkBase {
  _LimitedByteSink(this.maxBytes, this.limitExceeded);

  final int maxBytes;
  final BytesBuilder _builder = BytesBuilder(copy: false);

  Uint8List takeBytes() => _builder.takeBytes();
  final FormatException limitExceeded;

  @override
  void add(List<int> chunk) {
    if (_builder.length + chunk.length > maxBytes) {
      throw limitExceeded;
    }
    _builder.add(chunk);
  }

  @override
  void close() {}
}

/// IP 检测失败的原因。
///
/// 之前所有失败都显示同一句「请尝试手动刷新」，用户分不清是节点不通、内核
/// 没起来，还是探测地址本身挂了。
enum IpFailureReason {
  /// 探测地址连上了但超时（多半是节点不通或链路很慢）。
  timeout,

  /// 连 127.0.0.1 的代理端口就被拒了（内核没起来 / 端口不对）。
  coreNotReady,
}

class Request {
  static const _maxDecompressedBytes = 64 * 1024 * 1024;
  static const _maxResponseBodyBytes = 64 * 1024 * 1024;

  /// 最近一次 IP 检测失败的原因；成功时为 null。
  IpFailureReason? lastIpFailureReason;
  late final Dio _dio;
  late final Dio _updateDio;
  late final Dio _clashDio;
  Dio? _controllerDio;
  String? userAgent;

  Request({Dio? dio, Dio? controllerDio, Dio? updateDio})
    : _controllerDio = controllerDio {
    _dio = dio ?? Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    if (dio == null) {
      _dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.autoUncompress = false;
          return client;
        },
      );
    }
    _updateDio =
        updateDio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 45),
            headers: {'User-Agent': browserUa},
          ),
        );
    if (updateDio == null) {
      _updateDio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient()
            ..autoUncompress = false
            ..connectionTimeout = const Duration(seconds: 15)
            ..findProxy = FluxoraHttpOverrides.handleFindProxy;
          return client;
        },
      );
    }
    _clashDio = _subscriptionClient();
  }

  Dio _subscriptionClient({bool skipCertVerify = false}) {
    return Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      )
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.autoUncompress = false;
          if (skipCertVerify) {
            client.badCertificateCallback = (_, _, _) => true;
          }
          client.findProxy = (Uri uri) {
            client.userAgent = globalState.ua;
            return FluxoraHttpOverrides.handleFindProxy(uri);
          };
          return client;
        },
      );
  }

  static bool isValidUserAgent(String value) =>
      value.codeUnits.every((unit) => unit >= 0x20 && unit <= 0x7e);

  /// Read-only Mihomo DNS API. Management credentials only travel to a local
  /// controller, directly, and redirects cannot forward them to another host.
  Future<Response<dynamic>> queryDns({
    required Uri controller,
    required String secret,
    required String name,
    required String type,
    String source = 'core',
    String? server,
    required CancelToken cancelToken,
    required Duration timeout,
  }) async {
    return _dnsControllerRequest(
      controller: controller,
      secret: secret,
      path: '/dns/query',
      query: {'name': name, 'type': type, 'source': source, 'server': ?server},
      cancelToken: cancelToken,
      timeout: timeout,
    );
  }

  Future<Response<dynamic>> dnsHistory({
    required Uri controller,
    required String secret,
    required CancelToken cancelToken,
    required Duration timeout,
    bool? enabled,
    bool clear = false,
  }) => _dnsControllerRequest(
    controller: controller,
    secret: secret,
    path: '/dns/events',
    method: clear
        ? 'DELETE'
        : enabled == null
        ? 'GET'
        : 'POST',
    data: enabled == null ? null : {'enabled': enabled},
    cancelToken: cancelToken,
    timeout: timeout,
  );

  Future<Response<dynamic>> readRules({
    required Uri controller,
    required String secret,
    required CancelToken cancelToken,
    required Duration timeout,
  }) {
    if (secret.trim().isEmpty) {
      throw const FormatException('Controller authorization required');
    }
    return _dnsControllerRequest(
      controller: controller,
      secret: secret,
      path: '/rules',
      cancelToken: cancelToken,
      timeout: timeout,
      onProgress: (received, total) {
        const limit = 4 * 1024 * 1024;
        if (total > limit || received > limit) {
          cancelToken.cancel('Rules response too large');
        }
      },
    );
  }

  Future<Response<dynamic>> _dnsControllerRequest({
    ProgressCallback? onProgress,
    required Uri controller,
    required String secret,
    required String path,
    required CancelToken cancelToken,
    required Duration timeout,
    String method = 'GET',
    Map<String, dynamic>? query,
    Map<String, dynamic>? data,
  }) async {
    final address = InternetAddress.tryParse(controller.host);
    if (controller.scheme != 'http' ||
        address == null ||
        !address.isLoopback ||
        controller.userInfo.isNotEmpty ||
        controller.port < 1 ||
        controller.port > 65535 ||
        controller.hasQuery ||
        controller.hasFragment ||
        (controller.path.isNotEmpty && controller.path != '/')) {
      throw const FormatException('Invalid local controller endpoint');
    }
    final client = _controllerDio ??= Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.findProxy = (_) => 'DIRECT';
          client.connectionTimeout = timeout;
          return client;
        },
      );
    return client.request<dynamic>(
      controller.replace(path: path).toString(),
      onReceiveProgress: onProgress,
      queryParameters: query,
      data: data,
      cancelToken: cancelToken,
      options: Options(
        method: method,
        followRedirects: false,
        validateStatus: (_) => true,
        responseType: ResponseType.json,
        receiveTimeout: timeout,
        sendTimeout: timeout,
        headers: {
          'Accept': 'application/json',
          if (secret.isNotEmpty) 'Authorization': 'Bearer $secret',
        },
      ),
    );
  }

  Uint8List _decompressIfNeeded(Uint8List bytes, Headers headers) {
    final encodings =
        headers['content-encoding']?.map((e) => e.toLowerCase()).toList() ?? [];
    final encodingStr = encodings.join(', ');
    var wantGzip = encodingStr.contains('gzip');
    var wantDeflate = encodingStr.contains('deflate');

    var current = bytes;
    for (var i = 0; i < 4; i++) {
      final isGzipMagic =
          current.length >= 2 && current[0] == 0x1f && current[1] == 0x8b;
      if (wantGzip || isGzipMagic) {
        if (!isGzipMagic) {
          if (wantGzip) throw const FormatException('Invalid gzip response');
          break;
        }
        if (current.length < 20) {
          throw const FormatException('Truncated gzip response');
        }
        try {
          current = _decodeWithLimit(gzip.decoder, current);
          wantGzip = false;
          continue;
        } on _DecompressedResponseLimitExceeded {
          rethrow;
        } catch (error) {
          throw FormatException('Invalid gzip response: $error');
        }
      }
      if (wantDeflate) {
        try {
          current = _decodeWithLimit(zlib.decoder, current);
          wantDeflate = false;
          continue;
        } on _DecompressedResponseLimitExceeded {
          rethrow;
        } catch (zlibError) {
          try {
            current = _decodeWithLimit(ZLibDecoder(raw: true), current);
            wantDeflate = false;
            continue;
          } on _DecompressedResponseLimitExceeded {
            rethrow;
          } catch (rawError) {
            throw FormatException(
              'Invalid deflate response: $zlibError; $rawError',
            );
          }
        }
      }
      break;
    }
    return current;
  }

  Uint8List _bytesFromResponse(Response response) {
    final data = response.data;
    if (data is Uint8List) return data;
    return Uint8List.fromList((data as List).cast<int>());
  }

  Uint8List _decodeWithLimit(
    Converter<List<int>, List<int>> decoder,
    Uint8List input,
  ) {
    final sink = _LimitedByteSink(
      _maxDecompressedBytes,
      const _DecompressedResponseLimitExceeded(),
    );
    final inputSink = decoder.startChunkedConversion(sink);
    inputSink.add(input);
    inputSink.close();
    return sink.takeBytes();
  }

  Future<Uint8List> _readResponseBody(
    ResponseBody responseBody, {
    void Function(int received, int total)? onProgress,
  }) async {
    final sink = _LimitedByteSink(
      _maxResponseBodyBytes,
      const _ResponseBodyLimitExceeded(),
    );
    final total = responseBody.contentLength;
    var received = 0;
    try {
      await for (final chunk in responseBody.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress?.call(received, total);
      }
      return sink.takeBytes();
    } finally {
      // Close the adapter response when a size-limit error ends the stream early.
      // ignore: invalid_use_of_internal_member
      responseBody.close();
    }
  }

  Future<Response> _getResponseForUrl(
    String url,
    ResponseType responseType, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
    Dio? client,
    String? userAgent,
  }) async {
    String? userInfo;
    String requestUrl = url;

    if (url.startsWith('http://') || url.startsWith('https://')) {
      final schemeEnd = url.indexOf('://') + 3;
      final slashIndex = url.indexOf('/', schemeEnd);
      final questionIndex = url.indexOf('?', schemeEnd);
      final hashIndex = url.indexOf('#', schemeEnd);
      var authorityEnd = url.length;
      if (slashIndex != -1) authorityEnd = slashIndex;
      if (questionIndex != -1 && questionIndex < authorityEnd) {
        authorityEnd = questionIndex;
      }
      if (hashIndex != -1 && hashIndex < authorityEnd) {
        authorityEnd = hashIndex;
      }
      final atIndex = url.lastIndexOf('@', authorityEnd - 1);
      if (atIndex >= schemeEnd) {
        userInfo = url.substring(schemeEnd, atIndex);
        requestUrl = url.substring(0, schemeEnd) + url.substring(atIndex + 1);
      }
    }

    final headers = <String, dynamic>{'Connection': 'close'};
    if (userAgent != null && userAgent.isNotEmpty) {
      if (!isValidUserAgent(userAgent)) {
        throw const FormatException('Invalid User-Agent header');
      }
      headers['User-Agent'] = userAgent;
    }
    if (userInfo != null && userInfo.isNotEmpty) {
      final auth = base64Encode(utf8.encode(userInfo));
      headers['Authorization'] = 'Basic $auth';
    }

    final response = await (client ?? _clashDio).get<ResponseBody>(
      requestUrl,
      options: Options(responseType: ResponseType.stream, headers: headers),
      cancelToken: cancelToken,
    );

    final body = response.data;
    if (body == null) throw const FormatException('Empty HTTP response body');
    final rawBytes = await _readResponseBody(body, onProgress: onProgress);
    final decompressedBytes = _decompressIfNeeded(rawBytes, response.headers);

    if (responseType == ResponseType.plain) {
      final text = utf8.decode(decompressedBytes, allowMalformed: true);
      return Response(
        requestOptions: response.requestOptions,
        data: text,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        isRedirect: response.isRedirect,
        redirects: response.redirects,
        extra: response.extra,
        headers: response.headers,
      );
    } else {
      return Response(
        requestOptions: response.requestOptions,
        data: decompressedBytes,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        isRedirect: response.isRedirect,
        redirects: response.redirects,
        extra: response.extra,
        headers: response.headers,
      );
    }
  }

  Future<Response> getFileResponseForUrl(
    String url, {
    CancelToken? cancelToken,
    bool skipCertVerify = false,
    String? userAgent,
  }) async {
    // Certificate exceptions belong to this download only. Never change the
    // shared adapter, whose connection pool also serves other subscriptions.
    final client = skipCertVerify
        ? _subscriptionClient(skipCertVerify: true)
        : null;
    try {
      return await _getResponseForUrl(
        url,
        ResponseType.bytes,
        cancelToken: cancelToken,
        client: client,
        userAgent: userAgent,
      );
    } finally {
      client?.close(force: true);
    }
  }

  /// Metadata is fetched only after the user selects an update. GitHub's
  /// published asset digest lets the installer reject tampered or partial
  /// downloads before they reach the operating system.
  Future<Map<String, dynamic>> getReleaseAsset(
    String tag,
    String assetSuffix, {
    CancelToken? cancelToken,
  }) async {
    final response = await _updateDio.get(
      'https://api.github.com/repos/$repository/releases/tags/${Uri.encodeComponent(tag)}',
      cancelToken: cancelToken,
      options: Options(
        responseType: ResponseType.json,
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Accept': 'application/vnd.github+json'},
      ),
    );
    final release = response.data;
    if (release is! Map || release['assets'] is! List) {
      throw const FormatException('GitHub release has no asset list');
    }
    final assets = (release['assets'] as List)
        .whereType<Map>()
        .cast<Map<String, dynamic>>()
        .toList();
    return selectGithubReleaseAsset(assets, assetSuffix, releaseTag: tag);
  }

  Future<File> downloadVerifiedReleaseAsset(
    Map<String, dynamic> asset, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
    @visibleForTesting Directory? tempDirectory,
  }) async {
    final verifiedAsset = validateGithubReleaseAsset(asset);
    final uri = Uri.parse(verifiedAsset['browser_download_url'] as String);
    final name = verifiedAsset['name'] as String;
    final expectedDigest = (verifiedAsset['digest'] as String).substring(7);
    final expectedSize = verifiedAsset['size'] as int;

    final baseDirectory = tempDirectory ?? await appPath.tempDir.future;
    final directory = Directory(p.join(baseDirectory.path, 'fluxora-updates'));
    final target = File(p.join(directory.path, name));
    Object? lastError;
    StackTrace? lastStackTrace;
    final candidateUris = githubReleaseAssetDownloadUris(uri);
    for (var index = 0; index < candidateUris.length; index++) {
      try {
        return await downloadVerifiedFile(
          uri: candidateUris[index],
          target: target,
          expectedSize: expectedSize,
          expectedDigest: expectedDigest,
          cancelToken: cancelToken,
          onProgress: onProgress,
          client: _updateDio,
        );
      } catch (error, stackTrace) {
        if (cancelToken?.isCancelled == true ||
            (error is DioException && error.type == DioExceptionType.cancel)) {
          rethrow;
        }
        if (error is! DioException && error is! FormatException) rethrow;
        lastError = error;
        lastStackTrace = stackTrace;
        if (index + 1 < candidateUris.length) {
          onProgress?.call(0, expectedSize);
        }
      }
    }
    Error.throwWithStackTrace(lastError!, lastStackTrace!);
  }

  /// Download into a sibling staging file; a failed transfer never replaces a
  /// working resource. Callers supply a trusted, pinned digest and byte count.
  Future<File> downloadVerifiedFile({
    required Uri uri,
    required File target,
    required int expectedSize,
    required String expectedDigest,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
    Dio? client,
  }) async {
    if (uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        expectedSize <= 0 ||
        expectedSize > 512 * 1024 * 1024 ||
        !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(expectedDigest)) {
      throw const FormatException('Invalid verified download');
    }
    await target.parent.create(recursive: true);
    final staging = File(
      '${target.path}.${DateTime.now().microsecondsSinceEpoch}.part',
    );
    IOSink? output;
    var received = 0;
    try {
      final response = await (client ?? _dio).get<ResponseBody>(
        uri.toString(),
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      final body = response.data;
      if (body == null) throw const FormatException('Empty update package');
      output = staging.openWrite();
      await for (final chunk in body.stream) {
        received += chunk.length;
        if (received > expectedSize) {
          throw const FormatException(
            'Update package exceeds its published size',
          );
        }
        output.add(chunk);
        onProgress?.call(received, expectedSize);
      }
      await output.flush();
      await output.close();
      output = null;
      if (cancelToken?.isCancelled == true) throw cancelToken!.cancelError!;
      if (received != expectedSize) {
        throw const FormatException('Update package download was incomplete');
      }
      final actualDigest = await sha256.bind(staging.openRead()).first;
      if (actualDigest.toString().toLowerCase() !=
          expectedDigest.toLowerCase()) {
        throw const FormatException('Update package checksum did not match');
      }
      if (cancelToken?.isCancelled == true) throw cancelToken!.cancelError!;
      return await staging.rename(target.path);
    } catch (_) {
      try {
        await output?.close();
        if (await staging.exists()) await staging.delete();
      } on FileSystemException {
        // Preserve the original download, checksum, or cancellation error.
      }
      rethrow;
    }
  }

  /// Resources required to start Core cannot be fetched through that same
  /// not-yet-running proxy. Once ready, use the user's normal proxy path.
  Future<File> downloadOptionalResource({
    required Uri uri,
    required File target,
    required int expectedSize,
    required String expectedDigest,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    final client = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15)))
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final http = HttpClient();
          http.findProxy = (url) {
            final ready =
                globalState.hasAppController &&
                globalState.isStart &&
                globalState.appState.isInit &&
                !globalState.appState.loading;
            return ready ? FluxoraHttpOverrides.handleFindProxy(url) : 'DIRECT';
          };
          return http;
        },
      );
    try {
      return await downloadVerifiedFile(
        uri: uri,
        target: target,
        expectedSize: expectedSize,
        expectedDigest: expectedDigest,
        cancelToken: cancelToken,
        onProgress: onProgress,
        client: client,
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<Response> getTextResponseForUrl(
    String url, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    return _getResponseForUrl(
      url,
      ResponseType.plain,
      cancelToken: cancelToken,
      onProgress: onProgress,
    );
  }

  Future<MemoryImage?> getImage(String url) async {
    if (url.isEmpty) return null;
    final response = await _dio.get<ResponseBody>(
      url,
      options: Options(responseType: ResponseType.stream),
    );
    final body = response.data;
    if (body == null) return null;
    final rawBytes = await _readResponseBody(body);
    final bytes = _decompressIfNeeded(rawBytes, response.headers);
    return MemoryImage(bytes);
  }

  /// Newest release in the requested channel.
  ///
  /// Both channels read the same Atom feed: it lists every release
  /// (pre-releases included), needs no token — the REST API is rate-limited per
  /// IP — and **carries the release notes**, which is exactly what the update
  /// dialog renders. The stable channel simply skips entries whose tag looks
  /// like a pre-release.
  Future<Map<String, dynamic>?> checkForUpdate({
    bool includePrerelease = false,
  }) async {
    try {
      final t = DateTime.now().millisecondsSinceEpoch;
      final response = await _dio.get(
        'https://github.com/$repository/releases.atom?t=$t',
      );
      final xml = response.data.toString();
      final current = globalState.packageInfo.version;
      for (final match in RegExp(
        r'<entry>([\s\S]*?)</entry>',
      ).allMatches(xml)) {
        final entry = match.group(1) ?? '';
        final title = RegExp(
          r'<title>([^<]*)</title>',
        ).firstMatch(entry)?.group(1)?.trim();
        if (title == null || title.isEmpty) continue;
        final isPrerelease = RegExp(
          r'-(rc|beta|alpha|pre|dev)',
          caseSensitive: false,
        ).hasMatch(title);
        if (!includePrerelease && isPrerelease) continue;
        if (utils.compareVersions(title.replaceAll('v', ''), current) <= 0) {
          continue;
        }
        final link = RegExp(
          r'<link[^>]*href="([^"]+)"',
        ).firstMatch(entry)?.group(1);
        final content =
            RegExp(
              r'<content[^>]*>([\s\S]*?)</content>',
            ).firstMatch(entry)?.group(1) ??
            '';
        return {
          'tag_name': title,
          'html_url': link ?? 'https://github.com/$repository/releases',
          'body': releaseNotesFromHtml(content),
        };
      }
    } catch (e) {
      commonPrint.log('Check update failed: ${e.formatErrorLog}');
    }
    return null;
  }

  /// Turns the Atom entry's HTML into the `- ` bullet lines that
  /// `utils.parseReleaseBody` reads, so the dialog shows the real notes instead
  /// of a placeholder sentence.
  static String releaseNotesFromHtml(String html) {
    // GitHub escapes the release body inside <content>, so the markup arrives
    // as entities (&lt;li&gt;). Decoding has to happen *first*: stripping tags
    // before that finds no <li> at all, every bullet is lost, and the dialog
    // shows a version number with no notes under it.
    //
    // It is escaped twice (a body containing "&" arrives as "&amp;amp;"), so
    // one pass leaves a literal "&amp;" in the middle of a sentence.
    String decode(String input) => input
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'")
        .replaceAll('&nbsp;', ' ')
        // Last, so an escaped entity (&amp;lt;) is not decoded twice.
        .replaceAll('&amp;', '&');

    final decoded = decode(decode(html));
    final text = decoded
        .replaceAll(
          RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'<h[1-6]\b[^>]*>', caseSensitive: false), '\n## ')
        .replaceAll(RegExp(r'</h[1-6]\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<li\b[^>]*>', caseSensitive: false), '\n- ')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>|</div>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    final lines = text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // Keep every release and install note. Only omit the repository's separate
    // community, download, feedback, and credit sections.
    const stopMarkers = [
      'telegram',
      'download',
      '下载',
      '下载链接',
      'community',
      'feedback',
      '反馈',
      '致谢',
      '鸣谢',
      'acknowledg',
      '开源协议',
      'license',
      'licence',
    ];
    final notes = <String>[];
    for (final line in lines) {
      final heading = line.startsWith('## ')
          ? line.substring(3).toLowerCase()
          : '';
      if (heading.isNotEmpty && stopMarkers.any(heading.contains)) break;
      notes.add(line);
    }
    return notes.join('\n');
  }

  // Returns the current *built-in* primary IP source for the given locale.
  // Kept as the fallback when the user has not overridden the URL.
  String _builtinPrimaryIpSource() {
    return defaultNetworkDetectionUrl;
  }

  // Reads the user-configured network detection URL (primary source).
  // Falls back to the locale-aware built-in source when unset/empty/invalid,
  // so default behavior is unchanged for existing users.
  String _configuredPrimaryIpSource() {
    try {
      final url = globalState.config.appSetting.networkDetectionUrl;
      if (url.isNotEmpty && url.isUrl) return url;
    } catch (_) {}
    return _builtinPrimaryIpSource();
  }

  List<String> _getPrimaryIpSources() {
    final primary = _configuredPrimaryIpSource();
    return [
      primary,
      'https://get.geojs.io/v1/ip/geo.json',
    ].where((e) => e.isNotEmpty).toSet().toList();
  }

  final List<String> _domesticIpSources = ['https://myip.ipip.net/json'];

  final List<String> _cloudflareIpInfoSources = [
    'https://ip.sb/cdn-cgi/trace',
    'https://api.ip.sb/cdn-cgi/trace',
  ];

  final List<String> _cloudflareDomesticIpSources = [
    'https://www.qualcomm.cn/cdn-cgi/trace',
    'https://www.teamviewer.cn/cdn-cgi/trace',
  ];

  Future<Result<IpInfo?>> _checkIpFromSources(
    List<String> sources,
    CancelToken? cancelToken,
    Duration? timeout, {
    void Function(IpInfo info)? onUpdate,
    void Function(IpInfo info)? onObservation,
    bool preferIpv6 = false,
    bool direct = false,
  }) async {
    final effectiveTimeout = timeout ?? const Duration(seconds: 5);

    final dio = Dio(
      BaseOptions(
        receiveTimeout: effectiveTimeout,
        connectTimeout: effectiveTimeout,
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.autoUncompress = false;
        if (direct) client.findProxy = (_) => 'DIRECT';
        return client;
      },
    );

    final Completer<Result<IpInfo?>> firstCompleter = Completer();
    IpInfo? primaryInfo;
    IpInfo? fallbackInfo;
    IpInfo? publishedInfo;
    int completedCount = 0;
    Timer? cleanupTimer;
    var sawTimeout = false;
    var sawConnectionError = false;
    lastIpFailureReason = null;

    IpInfo? preferredInfo() {
      final primary = primaryInfo;
      final fallback = fallbackInfo;
      if (preferIpv6 &&
          fallback != null &&
          InternetAddress.tryParse(fallback.ip)?.type ==
              InternetAddressType.IPv6 &&
          (primary == null ||
              InternetAddress.tryParse(primary.ip)?.type !=
                  InternetAddressType.IPv6)) {
        return fallback;
      }
      return primary?.withCountryCodeFrom(fallback) ?? fallback;
    }

    void cleanup() {
      cleanupTimer?.cancel();
      cleanupTimer = null;
      dio.close(force: true);
    }

    cleanupTimer = Timer(effectiveTimeout, cleanup);
    cancelToken?.whenCancel.then((_) => cleanup());

    void checkAllFinished() {
      completedCount++;
      if (completedCount == sources.length) {
        if (!firstCompleter.isCompleted) {
          final res = preferredInfo();
          if (res != null) {
            onUpdate?.call(res);
          } else {
            // 全部源都失败：记下原因，UI 据此选提示文案。
            lastIpFailureReason = sawConnectionError
                ? IpFailureReason.coreNotReady
                : (sawTimeout ? IpFailureReason.timeout : null);
            commonPrint.log(
              '[ip] all ${sources.length} sources failed '
              '(connectionError=$sawConnectionError, timeout=$sawTimeout)',
            );
          }
          firstCompleter.complete(Result.success(res));
        }
        cleanup();
      }
    }

    for (int i = 0; i < sources.length; i++) {
      final url = sources[i];
      final isPrimary = i == 0;
      final startedAt = DateTime.now();
      dio
          .get<Uint8List>(
            url,
            cancelToken: cancelToken,
            options: Options(responseType: ResponseType.bytes),
          )
          .then((res) {
            final probeDurationMs = DateTime.now()
                .difference(startedAt)
                .inMilliseconds;
            if (res.statusCode == HttpStatus.ok && res.data != null) {
              try {
                final text = utf8
                    .decode(
                      _decompressIfNeeded(_bytesFromResponse(res), res.headers),
                      allowMalformed: true,
                    )
                    .trim();
                IpInfo? ipInfo;
                if (text.startsWith('{')) {
                  final jsonMap = json.decode(text);
                  if (jsonMap is Map<String, dynamic>) {
                    if (url.contains('ip-api.com') &&
                        jsonMap['status'] != 'success') {
                      ipInfo = null;
                    } else {
                      ipInfo = IpInfo.fromJson(jsonMap);
                    }
                  }
                } else {
                  ipInfo = IpInfo.fromCloudflareTrace(text);
                }

                if (ipInfo != null &&
                    InternetAddress.tryParse(ipInfo.ip) != null) {
                  ipInfo = ipInfo.copyWith(
                    probeDurationMs: probeDurationMs,
                    observedAt: DateTime.now(),
                    source: Uri.parse(url).host,
                  );
                  onObservation?.call(ipInfo);
                  if (isPrimary) {
                    primaryInfo = ipInfo;
                  } else {
                    fallbackInfo = ipInfo;
                  }
                  final info = preferredInfo()!;
                  if (!identical(info, publishedInfo)) {
                    publishedInfo = info;
                    onUpdate?.call(info);
                  }
                  if (!firstCompleter.isCompleted) {
                    firstCompleter.complete(Result.success(info));
                  }
                }
              } catch (_) {}
            }
            checkAllFinished();
          })
          .catchError((e) {
            final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
            commonPrint.log(
              '[ip] lookup failed: ${e.runtimeType} (${elapsed}ms)',
            );
            if (e is DioException) {
              switch (e.type) {
                case DioExceptionType.connectionTimeout:
                case DioExceptionType.receiveTimeout:
                case DioExceptionType.sendTimeout:
                  sawTimeout = true;
                case DioExceptionType.connectionError:
                  sawConnectionError = true;
                case DioExceptionType.cancel:
                  if (!firstCompleter.isCompleted) {
                    firstCompleter.complete(Result.error('cancelled'));
                  }
                default:
                  break;
              }
            }
            checkAllFinished();
          });
    }

    return await firstCompleter.future.timeout(
      effectiveTimeout,
      onTimeout: () {
        final res = preferredInfo();
        if (res == null) {
          lastIpFailureReason = IpFailureReason.timeout;
          commonPrint.log(
            '[ip] overall timeout after ${effectiveTimeout.inSeconds}s',
          );
        }
        return Result.success(res);
      },
    );
  }

  /// Retries a few times before giving up.
  ///
  /// The IP lookup sites (ip-api, geojs) regularly time out for a few seconds
  /// under load. One failure used to leave the card showing "请手动刷新" until
  /// the user tapped it, even though the tunnel was fine and the next attempt
  /// would have worked.
  Future<Result<IpInfo?>> _withRetries(
    Future<Result<IpInfo?>> Function() attempt, {
    int retries = 2,
    CancelToken? cancelToken,
  }) async {
    var result = await attempt();
    for (var i = 1; i <= retries; i++) {
      if (result.data != null) return result;
      if (cancelToken?.isCancelled ?? false) return result;
      await Future.delayed(Duration(milliseconds: 600 * i));
      if (cancelToken?.isCancelled ?? false) return result;
      result = await attempt();
    }
    return result;
  }

  Future<Result<IpInfo?>> checkIp({
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(IpInfo info)? onUpdate,
    void Function(IpInfo info)? onObservation,
    int retries = 2,
    bool direct = false,
  }) async {
    final sources = _getPrimaryIpSources();
    final primary = sources.first;
    final preferIpv6 =
        globalState.config.patchClashConfig.ipv6 &&
        (primary == defaultNetworkDetectionUrl ||
            primary == _builtinPrimaryIpSource());
    return _withRetries(
      () => _checkIpFromSources(
        sources,
        cancelToken,
        timeout,
        onUpdate: onUpdate,
        onObservation: onObservation,
        preferIpv6: preferIpv6,
        direct: direct,
      ),
      retries: retries,
      cancelToken: cancelToken,
    );
  }

  Future<Result<IpInfo?>> checkIpDomestic({
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(IpInfo info)? onUpdate,
    void Function(IpInfo info)? onObservation,
    bool direct = false,
  }) async {
    return _checkIpFromSources(
      _domesticIpSources,
      cancelToken,
      timeout,
      onUpdate: onUpdate,
      onObservation: onObservation,
      direct: direct,
    );
  }

  Future<Result<IpInfo?>> checkIpCloudflare({
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    return _checkIpFromSources(_cloudflareIpInfoSources, cancelToken, timeout);
  }

  Future<Result<IpInfo?>> checkIpDomesticCloudflare({
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    return _checkIpFromSources(
      _cloudflareDomesticIpSources,
      cancelToken,
      timeout,
    );
  }

  static const _ipCacheKey = 'ip_detail_cache';
  static const _cacheDuration = Duration(days: 14);

  Future<IpInfo?> _getValidCachedIp(String cacheKey) async {
    try {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      final cacheStr = prefs?.getString(_ipCacheKey);
      if (cacheStr == null || cacheStr.isEmpty) return null;

      final dynamic decoded = json.decode(cacheStr);
      if (decoded is! Map) return null;

      final rawMap = Map<String, dynamic>.from(decoded);
      final now = DateTime.now().millisecondsSinceEpoch;
      final maxAgeMs = _cacheDuration.inMilliseconds;

      bool hasExpired = false;
      final validEntries = <String, dynamic>{};
      IpInfo? matchedIpInfo;

      // 仅在用户查询时，主动检查并清理所有过期的缓存
      for (final entry in rawMap.entries) {
        final val = entry.value;
        if (val is Map) {
          final valMap = Map<String, dynamic>.from(val);
          final timestamp = valMap['timestamp'] as num?;
          if (timestamp != null && (now - timestamp) < maxAgeMs) {
            validEntries[entry.key] = valMap;
            if (entry.key == cacheKey && valMap['data'] is Map) {
              try {
                matchedIpInfo = IpInfo.fromJson(
                  Map<String, dynamic>.from(valMap['data'] as Map),
                );
              } catch (_) {}
            }
          } else {
            hasExpired = true;
          }
        }
      }

      // 如果有过期的数据被剔除，保存清理后的缓存
      if (hasExpired) {
        await prefs?.setString(_ipCacheKey, json.encode(validEntries));
      }

      return matchedIpInfo;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCachedIp(String cacheKey, IpInfo ipInfo) async {
    try {
      final prefs = await preferences.sharedPreferencesCompleter.future;
      final cacheStr = prefs?.getString(_ipCacheKey);
      final rawMap = (cacheStr != null && cacheStr.isNotEmpty)
          ? Map<String, dynamic>.from(json.decode(cacheStr) as Map)
          : <String, dynamic>{};

      final now = DateTime.now().millisecondsSinceEpoch;
      final maxAgeMs = _cacheDuration.inMilliseconds;

      // 清理已过期数据，并插入新数据
      final validEntries = <String, dynamic>{};
      for (final entry in rawMap.entries) {
        final val = entry.value;
        if (val is Map) {
          final valMap = Map<String, dynamic>.from(val);
          final timestamp = valMap['timestamp'] as num?;
          if (timestamp != null && (now - timestamp) < maxAgeMs) {
            validEntries[entry.key] = valMap;
          }
        }
      }

      validEntries[cacheKey] = {'timestamp': now, 'data': ipInfo.toJson()};

      await prefs?.setString(_ipCacheKey, json.encode(validEntries));
    } catch (_) {}
  }

  Future<Result<IpInfo?>> queryIpDetail(
    String ip, {
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    final isZh = Intl.getCurrentLocale().toLowerCase().startsWith('zh');
    final cacheKey = '${ip}_${isZh ? 'zh' : 'en'}';

    // 1. 检查本地缓存并执行过期清理（有效时长7天）
    final cached = await _getValidCachedIp(cacheKey);
    if (cached != null) {
      return Result.success(cached);
    }

    final effectiveTimeout = timeout ?? const Duration(seconds: 5);
    final url = isZh
        ? 'http://ip-api.com/json/$ip?lang=zh-CN'
        : 'http://ip-api.com/json/$ip';

    try {
      final res = await _dio.get<Map<String, dynamic>>(
        url,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: effectiveTimeout,
          sendTimeout: effectiveTimeout,
        ),
      );

      if (res.statusCode == HttpStatus.ok && res.data != null) {
        final data = res.data!;
        final status = data['status']?.toString();
        if (status == 'fail') {
          final message = data['message']?.toString() ?? 'query failed';
          return Result.error(message);
        }
        final ipInfo = IpInfo.fromJson(data);
        // 2. 写入 7 天有效期的本地缓存
        await _saveCachedIp(cacheKey, ipInfo);
        return Result.success(ipInfo);
      }
      return Result.error('query failed');
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) {
        return Result.error('cancelled');
      }
      return Result.error(e.toString());
    }
  }
}

/// Keeps the official GitHub URL first. Public mirrors only transport the
/// package; every candidate is checked against the digest and size returned by
/// the official GitHub API before it can be handed to a platform installer.
@visibleForTesting
List<Uri> githubReleaseAssetDownloadUris(Uri officialUri) => [
  officialUri,
  for (final host in ['ghproxy.net', 'gh-proxy.com'])
    Uri.parse('https://$host/$officialUri'),
];

/// Validates official GitHub release asset metadata before any download or
/// platform installer sees it.
Map<String, dynamic> validateGithubReleaseAsset(
  Map<String, dynamic> asset, {
  String? assetSuffix,
  String? releaseTag,
}) {
  final uri = Uri.tryParse(asset['browser_download_url'] as String? ?? '');
  final name = asset['name'] as String? ?? '';
  final digest = asset['digest'] as String? ?? '';
  final size = asset['size'];
  final path = uri?.pathSegments ?? const <String>[];
  final isFluxoraRelease =
      path.length == 6 &&
      path[0] == 'Tiam9173' &&
      path[1] == 'fluxora' &&
      path[2] == 'releases' &&
      path[3] == 'download' &&
      path[5] == name &&
      (releaseTag == null || path[4] == releaseTag);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != 'github.com' ||
      uri.userInfo.isNotEmpty ||
      (uri.hasPort && uri.port != 443) ||
      !isFluxoraRelease ||
      !RegExp(r'^[A-Za-z0-9._+-]+$').hasMatch(name) ||
      (assetSuffix != null && !name.endsWith(assetSuffix)) ||
      !RegExp(r'^sha256:[0-9a-fA-F]{64}$').hasMatch(digest) ||
      size is! int ||
      size <= 0 ||
      size > 512 * 1024 * 1024) {
    throw const FormatException('GitHub release asset metadata is invalid');
  }
  return asset;
}

@visibleForTesting
bool matchesGithubReleaseAssetSuffix(String name, String suffix) {
  return _releaseAssetSuffixes(suffix).any(name.endsWith);
}

Iterable<String> _releaseAssetSuffixes(String suffix) sync* {
  String? alias(String value) => switch (value) {
    'x86_64.AppImage' => 'linux-amd64.AppImage',
    'linux-amd64.AppImage' => 'x86_64.AppImage',
    'x86_64-compatible.AppImage' => 'linux-amd64-compatible.AppImage',
    'linux-amd64-compatible.AppImage' => 'x86_64-compatible.AppImage',
    _ => null,
  };
  yield suffix;
  if (alias(suffix) case final oldName?) yield oldName;
  if (_compatibleReleaseAssetSuffix(suffix) case final compatible?) {
    yield compatible;
    if (alias(compatible) case final oldCompatible?) yield oldCompatible;
  }
}

/// Preserve package/CPU selection across the AppImage naming migration.
Map<String, dynamic> selectGithubReleaseAsset(
  List<Map<String, dynamic>> assets,
  String suffix, {
  required String releaseTag,
}) {
  for (final candidate in _releaseAssetSuffixes(suffix)) {
    final selected = assets
        .where((asset) => (asset['name'] as String? ?? '').endsWith(candidate))
        .firstOrNull;
    if (selected != null) {
      return validateGithubReleaseAsset(
        selected,
        assetSuffix: candidate,
        releaseTag: releaseTag,
      );
    }
  }
  throw FormatException('This release has no $suffix package');
}

String? _compatibleReleaseAssetSuffix(String suffix) {
  if ((!suffix.startsWith('macos-') &&
          !suffix.startsWith('linux-') &&
          suffix != 'x86_64.AppImage') ||
      suffix.contains('-compatible.')) {
    return null;
  }
  final extension = suffix.lastIndexOf('.');
  if (extension <= 0) return null;
  return '${suffix.substring(0, extension)}-compatible${suffix.substring(extension)}';
}

/// Selects the Linux package built for the running distribution and CPU.
/// Unknown x86_64 distributions use the portable AppImage release.
String? resolveLinuxUpdateAssetSuffix(String osRelease, String architecture) {
  if (architecture != 'amd64' && architecture != 'arm64') return null;

  final fields = <String, String>{};
  for (final line in osRelease.split('\n')) {
    final separator = line.indexOf('=');
    if (separator <= 0) continue;
    var value = line.substring(separator + 1).trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    fields[line.substring(0, separator)] = value;
  }
  final distroIds = {
    ...?fields['ID']?.split(RegExp(r'\s+')),
    ...?fields['ID_LIKE']?.split(RegExp(r'\s+')),
  }.map((id) => id.toLowerCase());

  const debianBased = {
    'debian',
    'ubuntu',
    'linuxmint',
    'pop',
    'elementary',
    'zorin',
    'kali',
    'raspbian',
    'deepin',
  };
  const rpmBased = {
    'fedora',
    'rhel',
    'centos',
    'rocky',
    'almalinux',
    'opensuse',
    'suse',
    'sles',
    'ol',
    'amzn',
    'mariner',
  };

  if (distroIds.any(debianBased.contains)) return 'linux-$architecture.deb';
  if (architecture == 'amd64' &&
      distroIds.any(
        (id) => rpmBased.contains(id) || id.startsWith('opensuse'),
      )) {
    return 'linux-amd64.rpm';
  }
  if (architecture == 'amd64') return 'x86_64.AppImage';
  return null;
}

final request = Request();
