import 'package:fluxora/common/app_localizations.dart';
import 'package:fluxora/l10n/l10n.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/services/chain_probe_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const locales = [
    Locale('en'),
    Locale('zh', 'CN'),
    Locale('zh', 'TC'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('fa'),
  ];

  tearDown(() => AppLocalizations.load(const Locale('en')));

  for (final locale in locales) {
    test(
      'cached missing-IP report follows $locale without probing again',
      () async {
        await AppLocalizations.load(const Locale('en'));
        var ipRequests = 0;
        final service = ChainProbeService(
          customDelayTester: (_, _) async => 40,
          customExitIpDetector: () async {
            ipRequests++;
            return null;
          },
        );
        final report = await service.probeChain(
          config: const ChainProxyConfig(
            enable: true,
            hop1Node: 'Entry',
            hop2Node: 'Exit',
          ),
        );
        final cachedCopy = report.copyWith();

        await AppLocalizations.load(locale);

        for (final cached in [report, cachedCopy]) {
          expect(cached.healthStatus, ChainHealthStatus.degraded);
          expect(cached.isOverallHealthy, isTrue);
          expect(cached.errorCode, ChainProbeErrorCodes.ipApiUnavailable);
          expect(cached.failureHop, isNull);
          expect(
            cached.hops.map((hop) => hop.status),
            everyElement(HopProbeStatus.healthy),
          );
          expect(cached.finalExit!.status, HopProbeStatus.warning);
          expect(cached.finalExit!.observedPublicIp, isNull);
          expect(
            cached.rootCauseAnalysis,
            appLocalizations.domainIpUnavailableTransportOk(
              appLocalizations.domainIpNoData,
            ),
          );
          expect(
            cached.finalExit!.ipStatusReason,
            appLocalizations.domainIpUnavailableReason,
          );
          expect(
            cached.finalExit!.diagnosticTip,
            appLocalizations.domainTransportOkHint,
          );
        }
        expect(ipRequests, 1);
      },
    );
  }
}
