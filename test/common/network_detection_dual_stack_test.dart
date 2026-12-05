import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

class _LoopbackClient extends Fake implements HttpClient {
  _LoopbackClient(this.client, this.port, {this.onProxyRule});

  final void Function(String)? onProxyRule;
  final HttpClient client;
  final int port;

  @override
  set autoUncompress(bool value) => client.autoUncompress = value;

  @override
  set connectionTimeout(Duration? value) => client.connectionTimeout = value;

  @override
  set findProxy(String Function(Uri)? callback) {
    onProxyRule?.call(callback!(Uri.https('ip.example')));
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      client.openUrl(method, Uri.http('127.0.0.1:$port', '/${url.host}'));

  @override
  void close({bool force = false}) => client.close(force: force);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('direct IP detection overrides the inherited proxy rule', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response.write(
        '{"status":"success","query":"192.0.2.10","countryCode":"US"}',
      );
      await request.response.close();
    });
    final real = FluxoraHttpOverrides().createHttpClient(null)
      ..findProxy = (_) => 'DIRECT';
    final rules = <String>[];

    final result = await HttpOverrides.runZoned(
      () => Request().checkIp(direct: true, retries: 0),
      createHttpClient: (_) =>
          _LoopbackClient(real, server.port, onProxyRule: rules.add),
    );
    expect(result.data?.ip, '192.0.2.10');
    expect(rules, isNotEmpty);
    expect(rules, everyElement('DIRECT'));
  });

  test(
    'the built-in probe displays a late IPv6 result without waiting for it',
    () async {
      final old = globalState.config;
      addTearDown(() => globalState.config = old);
      globalState.config = old.copyWith(
        patchClashConfig: old.patchClashConfig.copyWith(ipv6: true),
        appSetting: old.appSetting.copyWith(
          networkDetectionUrl: defaultNetworkDetectionUrl,
        ),
      );
      final gate = Completer<void>();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async {
        if (!gate.isCompleted) gate.complete();
        await server.close(force: true);
      });
      server.listen((request) async {
        if (request.uri.path == '/get.geojs.io') {
          await gate.future;
          request.response.write('{"ip":"2001:db8::10","country_code":"JP"}');
        } else {
          request.response.write(
            '{"status":"success","query":"192.0.2.10","countryCode":"US"}',
          );
        }
        await request.response.close();
      });
      final real = FluxoraHttpOverrides().createHttpClient(null)
        ..findProxy = (_) => 'DIRECT';
      final update = Completer<IpInfo>();
      await HttpOverrides.runZoned(() async {
        final result = await Request().checkIp(
          retries: 0,
          onUpdate: (info) {
            if (info.ip == '2001:db8::10' && !update.isCompleted) {
              update.complete(info);
            }
          },
        );
        expect(result.data?.ip, '192.0.2.10');
        gate.complete();
        expect(
          (await update.future.timeout(
            const Duration(seconds: 3),
          )).flagCountryCode,
          'JP',
        );
      }, createHttpClient: (_) => _LoopbackClient(real, server.port));
    },
  );
  test(
    'detection retains both families, masks both and rejects cancelled route results',
    () async {
      final previousConfig = globalState.config;
      globalState.appState = AppState(
        isInit: true,
        runTime: 1000,
        viewSize: const Size(400, 800),
        brightness: Brightness.dark,
        requests: FixedList(10),
        version: 1,
        logs: FixedList(10),
        traffics: FixedList(10),
        totalTraffic: Traffic(),
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      globalState.config = previousConfig.copyWith(
        patchClashConfig: previousConfig.patchClashConfig.copyWith(ipv6: true),
        appSetting: previousConfig.appSetting.copyWith(
          networkDetectionUrl: defaultNetworkDetectionUrl,
        ),
      );
      addTearDown(() {
        detectionState.cancel();
        globalState.backgroundMode.value = false;
        globalState.config = previousConfig;
      });
      final firstV6 = Completer<void>();
      final late = Completer<void>();
      final started = Completer<void>();
      var phase = 0;
      var requests = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async {
        if (!firstV6.isCompleted) firstV6.complete();
        if (!late.isCompleted) late.complete();
        await server.close(force: true);
      });
      server.listen((req) async {
        requests++;
        final current = phase;
        if (current == 0 && req.uri.path == '/get.geojs.io') {
          await firstV6.future;
        }
        if (current == 1) {
          if (!started.isCompleted) started.complete();
          await late.future;
        }
        req.response.write(
          current == 0
              ? req.uri.path == '/get.geojs.io'
                    ? '{"ip":"2001:db8::10","country_code":"JP","timezone":"Asia/Tokyo"}'
                    : '{"ip":"192.0.2.10","country_code":"US"}'
              : '{"ip":"192.0.2.99","country_code":"DE"}',
        );
        await req.response.close();
      });
      Future<void> until(bool Function() ready) async {
        if (ready()) return;
        final done = Completer<void>();
        void changed() {
          if (ready() && !done.isCompleted) done.complete();
        }

        detectionState.state.addListener(changed);
        try {
          await done.future.timeout(const Duration(seconds: 4));
        } finally {
          detectionState.state.removeListener(changed);
        }
      }

      await HttpOverrides.runZoned(
        () async {
          detectionState.startCheck(immediate: true);
          await until(
            () =>
                detectionState.state.value.ipv4 != null &&
                !detectionState.state.value.isStale,
          );
          expect(detectionState.state.value.ipInfo?.ip, '192.0.2.10');
          firstV6.complete();
          await until(() => detectionState.state.value.ipv6 != null);
          expect(detectionState.state.value.ipInfo?.ip, '2001:db8::10');
          expect(detectionState.state.value.ipv4?.ip, '192.0.2.10');
          expect(detectionState.state.value.checkedAt, isNotNull);
          expect(detectionState.state.value.ipv6?.source, 'get.geojs.io');
          detectionState.toggleIpPrivacy();
          expect(detectionState.state.value.ipInfo?.ip, '*** *** *** ***');
          expect(detectionState.state.value.ipv4?.ip, '*** *** *** ***');
          expect(detectionState.state.value.ipv6?.ip, '*** *** *** ***');
          detectionState.toggleIpPrivacy();
          phase = 1;
          detectionState.startCheck(immediate: true);
          await started.future.timeout(const Duration(seconds: 3));
          detectionState.cancel();
          late.complete();
          await Future<void>.delayed(const Duration(milliseconds: 100));
          expect(detectionState.state.value.isStale, isTrue);
          expect(detectionState.state.value.isLoading, isFalse);
          expect(detectionState.state.value.ipInfo?.ip, '2001:db8::10');
          expect(detectionState.state.value.ipInfo?.ip, isNot('192.0.2.99'));
          final beforeBackground = requests;
          globalState.backgroundMode.value = true;
          detectionState.startCheck(immediate: true);
          await Future<void>.delayed(const Duration(milliseconds: 50));
          expect(requests, beforeBackground);
          expect(detectionState.state.value.isLoading, isFalse);
          globalState.backgroundMode.value = false;
          detectionState.startCheck(immediate: true);
          await until(() => !detectionState.state.value.isStale);
          expect(detectionState.state.value.ipInfo?.ip, '192.0.2.99');
          expect(detectionState.state.value.ipv6, isNull);
        },
        createHttpClient: (_) => _LoopbackClient(
          FluxoraHttpOverrides().createHttpClient(null)
            ..findProxy = (_) => 'DIRECT',
          server.port,
        ),
      );
    },
  );
}
