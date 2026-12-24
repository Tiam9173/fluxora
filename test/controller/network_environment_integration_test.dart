import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/application.dart';
import 'package:fluxora/controller.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/network_environment.dart';

void main() {
  test('connectivity mapping preserves all reported network types', () {
    expect(
      networkAccessFromConnectivityResults([
        ConnectivityResult.wifi,
        ConnectivityResult.vpn,
        ConnectivityResult.ethernet,
        ConnectivityResult.satellite,
      ]),
      [
        NetworkAccess.wifi,
        NetworkAccess.vpn,
        NetworkAccess.ethernet,
        NetworkAccess.other,
      ],
    );
    expect(networkAccessFromConnectivityResults([ConnectivityResult.none]), [
      NetworkAccess.none,
    ]);
    expect(networkAccessFromConnectivityResults(const []), isEmpty);
  });

  test('Android run-state is evidence of VPN lifecycle only', () {
    expect(vpnEnvironmentValueFromRunState('START'), EnvironmentValue.running);
    expect(
      vpnEnvironmentValueFromRunState('PENDING'),
      EnvironmentValue.pending,
    );
    expect(vpnEnvironmentValueFromRunState('STOP'), EnvironmentValue.stopped);
    expect(
      vpnEnvironmentValueFromRunState('unexpected'),
      EnvironmentValue.unknown,
    );
  });

  test('proxy mode readback maps to actual mode evidence', () {
    expect(environmentValueFromProxyMode(Mode.rule), EnvironmentValue.rule);
    expect(environmentValueFromProxyMode(Mode.global), EnvironmentValue.global);
    expect(environmentValueFromProxyMode(Mode.direct), EnvironmentValue.direct);
  });

  test('app background and foreground are not recorded as sleep and wake', () {
    expect(
      environmentValueFromAppLifecycle(AppLifecycleState.paused),
      EnvironmentValue.background,
    );
    expect(
      environmentValueFromAppLifecycle(AppLifecycleState.resumed),
      EnvironmentValue.foreground,
    );
    expect(environmentValueFromAppLifecycle(null), EnvironmentValue.unknown);
  });
}
