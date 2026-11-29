import 'dart:async';
import 'dart:convert';
import 'dart:io';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/warp_config.dart';
import '../support/temp_dir_cleanup.dart';

class _OfflineCore extends Fake implements ClashHandlerInterface {
  @override
  Future<bool> get isInit async => false;
  @override
  bool get hasLiveProcess => false;
}

class _ProbeCore extends _OfflineCore {
  final calls = <Map<String, dynamic>>[];
  bool running = false;
  @override
  bool get hasLiveProcess => running;
  int active = 0, maxActive = 0;
  @override
  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    expect(method, ActionMethod.probeWarp);
    calls.add(jsonDecode(data as String) as Map<String, dynamic>);
    active++;
    if (active > maxActive) maxActive = active;
    await Future<void>.delayed(Duration.zero);
    active--;
    return jsonEncode({'trace': 'warp=on\nip=203.0.113.2', 'latencyMs': 30})
        as T;
  }
}

class _Headers extends Fake implements HttpHeaders {
  final values = <String, Object>{};
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) =>
      values[name] = value;
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.body, {this.statusCode = 200});
  final String body;
  @override
  final int statusCode;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(utf8.encode(body)).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.response);
  final Future<HttpClientResponse> response;
  String body = '';
  @override
  final _Headers headers = _Headers();
  @override
  set followRedirects(bool value) {}
  @override
  void write(Object? value) => body += value.toString();
  @override
  Future<HttpClientResponse> close() => response;
}

class _Client extends Fake implements HttpClient {
  _Client(this.response);
  final Future<HttpClientResponse> response;
  final requests = <_Request>[];
  final urls = <Uri>[];
  bool closed = false;
  @override
  set connectionTimeout(Duration? value) {}
  @override
  set findProxy(String Function(Uri)? value) {}
  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    urls.add(url);
    final request = _Request(response);
    requests.add(request);
    return request;
  }

  @override
  void close({bool force = false}) => closed = true;
}

Map<String, dynamic> account() => {
  'id': 'fixture-device',
  'token': 'fixture-token',
  'account': {'account_type': 'free'},
  'config': {
    'client_id': base64Encode([201, 223, 144]),
    'interface': {
      'addresses': {'v4': '172.16.0.2', 'v6': '2606:4700:110::1234'},
    },
    'peers': [
      {
        'public_key': base64Encode(List.filled(32, 7)),
        'endpoint': {
          'v4': '162.159.193.2:0',
          'host': 'engage.cloudflareclient.com:2408',
          'ports': [500, 2408],
        },
      },
    ],
  },
};

void main() {
  final manager = WarpManager();
  late Directory tmp;
  late ClashHandlerInterface original;
  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('fluxora_warp_registration_');
    WarpManager.configFilePathOverride = '${tmp.path}/warp.json';
    original = clashCore.clashInterface;
    clashCore.clashInterface = _OfflineCore();
    await manager.updateConfig(
      (_) => WarpConfig.generateNew(),
      reloadCore: false,
    );
  });
  tearDown(() async {
    clashCore.clashInterface = original;
    WarpManager.configFilePathOverride = null;
    await deleteTempDirWithRetry(tmp);
  });
  test(
    'HTTP failures do not expose response bodies or discard credentials',
    () async {
      final before = manager.config.toJson();
      final client = _Client(
        Future.value(_Response('private-response-token', statusCode: 429)),
      );
      final ok = await HttpOverrides.runZoned(
        () => manager.registerCloudflareAccount(),
        createHttpClient: (_) => client,
      );
      expect(ok, isFalse);
      expect(manager.registrationError, contains('429'));
      expect(
        manager.registrationError,
        isNot(contains('private-response-token')),
      );
      expect(manager.config.toJson(), before);
      expect(client.closed, isTrue);
    },
  );
  test('stalled registration times out and closes the client', () {
    fakeAsync((clock) {
      final client = _Client(Completer<HttpClientResponse>().future);
      var done = false;
      HttpOverrides.runZoned(() {
        manager.registerCloudflareAccount().then((ok) {
          expect(ok, isFalse);
          done = true;
        });
        clock.flushMicrotasks();
        clock.elapse(const Duration(seconds: 13));
        expect(done, isTrue);
        expect(client.closed, isTrue);
        expect(manager.isRegistering, isFalse);
      }, createHttpClient: (_) => client);
    });
  });
  test(
    'concurrent registrations share one request and disabling wins',
    () async {
      final pending = Completer<HttpClientResponse>();
      final client = _Client(pending.future);
      await HttpOverrides.runZoned(() async {
        final first = manager.setEnable(true);
        final second = manager.registerCloudflareAccount();
        await Future<void>.delayed(Duration.zero);
        await manager.setEnable(false);
        pending.complete(_Response(jsonEncode(account())));
        expect(await first, isFalse);
        expect(await second, isTrue);
        expect(client.requests, hasLength(1));
        expect(manager.config.enable, isFalse);
        expect(manager.config.hasRegisteredIdentity, isTrue);
        expect(client.urls.single.path, '/v0a4471/reg');
        expect(
          client.requests.single.headers.values['CF-Client-Version'],
          'a-6.35-4471',
        );
      }, createHttpClient: (_) => client);
    },
  );
  Future<T> respond<T>(Object body, Future<T> Function() action) =>
      HttpOverrides.runZoned(
        action,
        createHttpClient: (_) =>
            _Client(Future.value(_Response(jsonEncode(body)))),
      );

  test(
    'top-level registration stores server identity and assigned addresses',
    () async {
      expect(
        await respond(account(), () => manager.registerCloudflareAccount()),
        isTrue,
      );
      final c = manager.config;
      expect(c.accountId, 'fixture-device');
      expect(c.accountToken, 'fixture-token');
      expect(c.peerPublicKey, base64Encode(List.filled(32, 7)));
      expect(c.reserved, [201, 223, 144]);
      expect(c.ip, '172.16.0.2/32');
      expect(c.ipv6, '2606:4700:110::1234/128');
      expect(c.server, '162.159.193.2');
      expect(c.port, 2408);
    },
  );
  test(
    'wrapped registration preserves user endpoint and routing choices',
    () async {
      await manager.updateConfig(
        (c) => c.copyWith(
          server: '162.159.195.5',
          port: 500,
          defaultDialerProxy: 'DIRECT',
        ),
        reloadCore: false,
      );
      expect(
        await respond({
          'result': account(),
        }, () => manager.registerCloudflareAccount()),
        isTrue,
      );
      expect(manager.config.server, '162.159.195.5');
      expect(manager.config.port, 500);
      expect(manager.config.defaultDialerProxy, 'DIRECT');
    },
  );
  for (final malformed in ['empty', 'peer', 'reserved', 'address']) {
    test(
      'invalid $malformed response leaves the previous identity intact',
      () async {
        final before = manager.config.toJson();
        final body = account();
        switch (malformed) {
          case 'empty':
            body.clear();
          case 'peer':
            body['config']['peers'][0]['public_key'] = 'invalid';
          case 'reserved':
            body['config']['client_id'] = base64Encode([1, 2]);
          case 'address':
            body['config']['interface']['addresses'] = {'v4': 'invalid'};
        }
        expect(
          await respond(body, () => manager.registerCloudflareAccount()),
          isFalse,
        );
        expect(manager.config.toJson(), before);
      },
    );
  }
  test(
    'enable registers generated keys before publishing enabled state',
    () async {
      final enabledIdentities = <String>[];
      void listener() {
        if (manager.config.enable) {
          enabledIdentities.add(manager.config.accountId);
        }
      }

      manager.addListener(listener);
      try {
        await respond(account(), () => manager.setEnable(true));
        expect(manager.config.enable, isTrue);
        expect(enabledIdentities, isNotEmpty);
        expect(enabledIdentities.every((id) => id == 'fixture-device'), isTrue);
      } finally {
        manager.removeListener(listener);
      }
    },
  );
  test(
    'failed enable and key rotation preserve the usable configuration',
    () async {
      await respond({}, () => manager.setEnable(true));
      expect(manager.config.enable, isFalse);
      await respond(account(), () => manager.registerCloudflareAccount());
      final before = manager.config.toJson();
      await respond({}, () => manager.generateNewKeys());
      expect(manager.config.toJson(), before);
    },
  );
  test(
    'endpoint discovery isolates credentials and serializes tunnels',
    () async {
      final client = _Client(Future.value(_Response(jsonEncode(account()))));
      final core = _ProbeCore();
      clashCore.clashInterface = core;
      await respond(account(), () => manager.registerCloudflareAccount());
      await manager.updateConfig(
        (c) => c.copyWith(routingMode: WarpRoutingMode.direct),
        reloadCore: false,
      );
      final before = manager.config.toJson();
      final file = File(WarpManager.configFilePathOverride!);
      final saved = await file.readAsString();
      core.running = true;
      await HttpOverrides.runZoned(() async {
        await manager.prepareEndpointScan();
        final reports = await Future.wait([
          manager.probeEndpoint('162.159.193.2', 500),
          manager.probeEndpoint('162.159.192.1', 2408),
        ]);
        expect(reports.every((r) => r.isWarpActive), isTrue);
      }, createHttpClient: (_) => client);
      expect(client.requests, hasLength(1));
      expect(core.maxActive, 1);
      final first = core.calls.first['proxy'] as Map;
      expect(first['private-key'], isNot(manager.config.privateKey));
      expect(
        first['private-key'],
        (core.calls.last['proxy'] as Map)['private-key'],
      );
      expect(first['dialer-proxy'], isNull);
      expect(first['server'], '162.159.193.2');
      expect(first['port'], 500);
      expect(first['warp-compat'], isTrue);
      await manager.updateConfig(
        (c) => c.copyWith(handshakeCompatibility: false),
        reloadCore: false,
      );
      await manager.probeEndpoint('188.114.98.14', 987);
      expect(
        (core.calls.last['proxy'] as Map).containsKey('warp-compat'),
        isFalse,
      );
      await manager.updateConfig(
        (c) => c.copyWith(handshakeCompatibility: true),
        reloadCore: false,
      );
      expect(manager.config.toJson(), before);
      expect(await file.readAsString(), saved);
    },
  );
}
