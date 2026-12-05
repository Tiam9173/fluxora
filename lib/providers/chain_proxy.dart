import 'package:fluxora/services/residential_ip_check_service.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/chain_support_package.dart';
import 'package:fluxora/services/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final chainProxyConfigProvider = ChangeNotifierProvider<ChainProxyManager>((
  ref,
) {
  return chainProxyManager;
}, disposeNotifier: false);

final chainProxyDelaysProvider = Provider<Map<String, int?>>((ref) {
  final manager = ref.watch(chainProxyConfigProvider);
  return manager.delays;
});

final chainProxyDelayProvider = Provider.family<int?, String>((ref, proxyId) {
  return ref.watch(
    chainProxyConfigProvider.select((m) => m.getDelayForProxy(proxyId)),
  );
});

final chainProbeReportProvider = Provider<ChainProbeReport?>((ref) {
  final manager = ref.watch(chainProxyConfigProvider);
  return manager.lastProbeReport;
});

final isProbingChainProvider = Provider<bool>((ref) {
  final manager = ref.watch(chainProxyConfigProvider);
  return manager.isProbingChain;
});

final chainTelemetryProvider = Provider<ChainTelemetrySnapshot>((ref) {
  final manager = ref.watch(chainProxyConfigProvider);
  return manager.telemetrySnapshot;
});

final chainDiagnosticExporterProvider = Provider<ChainProxyManager>((ref) {
  return ref.watch(chainProxyConfigProvider);
});

final chainSupportPackageProvider = Provider<ChainSupportPackage?>((ref) {
  return ref.watch(chainProxyConfigProvider).lastGeneratedPackage;
});

final chainProxyHealthProvider = Provider.family<ProxyHealthReport?, String>((
  ref,
  id,
) {
  return ref.watch(
    chainProxyConfigProvider.select((m) => m.getHealthReport(id)),
  );
});

final residentialIpCheckServiceProvider = Provider<ResidentialIpCheckService>((
  ref,
) {
  return const ResidentialIpCheckService();
});
