import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/chain_proxy.dart';
import 'package:fluxora/models/common.dart';
import 'package:fluxora/models/public_ip_info.dart';
import 'package:fluxora/services/public_ip_service.dart';
import 'package:fluxora/models/chain_telemetry.dart';
import 'package:fluxora/services/chain_telemetry_service.dart';

enum HopRole {
  hop1Entry,
  hop2Relay,
  hop2Exit,
  hop3Exit,
  finalExit;

  String get label => switch (this) {
    hop1Entry => appLocalizations.domainHop1Entry,
    hop2Relay => appLocalizations.domainHop2Relay,
    hop2Exit => appLocalizations.domainHop2Exit,
    hop3Exit => appLocalizations.domainHop3Exit,
    finalExit => appLocalizations.domainFinalExit,
  };
}

enum ChainHealthStatus {
  unknown,
  checking,
  healthy,
  degraded,
  failed,
  unavailable,
  cancelled,

  /// 没有配置这一跳。和 failed 严格区分：链路是完整的，只是没接上这一环，
  /// 标红会让人以为节点坏了，实际是缺配置。
  unconfigured;

  String get label => switch (this) {
    unknown => appLocalizations.domainNotTested,
    checking => appLocalizations.testingHealth,
    healthy => appLocalizations.healthHealthy,
    degraded => appLocalizations.healthWarning,
    failed => appLocalizations.healthError,
    unavailable => appLocalizations.domainUnavailable,
    cancelled => appLocalizations.domainCancelled,
    unconfigured => appLocalizations.domainUnconfigured,
  };

  bool get isHealthy => this == ChainHealthStatus.healthy;
  bool get isDegraded => this == ChainHealthStatus.degraded;
  bool get isFailed => this == ChainHealthStatus.failed;
  bool get isChecking => this == ChainHealthStatus.checking;
  bool get isCancelled => this == ChainHealthStatus.cancelled;
  bool get isUnknown => this == ChainHealthStatus.unknown;
}

class ChainProbeErrorCodes {
  static const String none = 'NONE';
  static const String topologyInvalid = 'TOPOLOGY_INVALID';
  static const String hop1Failed = 'HOP1_FAILED';
  static const String hop1Timeout = 'HOP1_TIMEOUT';
  static const String hop2Failed = 'HOP2_FAILED';
  static const String hop2Timeout = 'HOP2_TIMEOUT';
  static const String exitFailed = 'EXIT_FAILED';
  static const String exitTimeout = 'EXIT_TIMEOUT';
  static const String upstreamFailed = 'UPSTREAM_FAILED';
  static const String internetUnreachable = 'INTERNET_UNREACHABLE';
  static const String ipApiUnavailable = 'IP_API_UNAVAILABLE';
  static const String cancelled = 'CANCELLED';
  static const String unknown = 'UNKNOWN_ERROR';
}

enum HopProbeStatus {
  unknown,
  checking,
  healthy,
  warning,
  failed,
  timeout,
  degraded,
  unavailable,
  cancelled,

  /// 没配置这一跳。和 failed 严格区分：链路是完整的，只是缺配置。
  unconfigured;

  String get label => switch (this) {
    unknown => appLocalizations.unknown,
    checking => appLocalizations.testingHealth,
    healthy => appLocalizations.healthHealthy,
    warning => appLocalizations.domainWarning,
    failed => appLocalizations.chainFailed,
    timeout => appLocalizations.chainTimeout,
    degraded => appLocalizations.healthWarning,
    unavailable => appLocalizations.domainUnavailable,
    cancelled => appLocalizations.domainCancelled,
    unconfigured => appLocalizations.domainUnconfigured,
  };

  ChainHealthStatus toHealthStatus() {
    return switch (this) {
      HopProbeStatus.unconfigured => ChainHealthStatus.unknown,
      HopProbeStatus.unknown => ChainHealthStatus.unknown,
      HopProbeStatus.checking => ChainHealthStatus.checking,
      HopProbeStatus.healthy => ChainHealthStatus.healthy,
      HopProbeStatus.warning ||
      HopProbeStatus.degraded => ChainHealthStatus.degraded,
      HopProbeStatus.failed ||
      HopProbeStatus.timeout => ChainHealthStatus.failed,
      HopProbeStatus.unavailable => ChainHealthStatus.unavailable,
      HopProbeStatus.cancelled => ChainHealthStatus.cancelled,
    };
  }
}

enum IpObservationStatus {
  /// 真实通过探针或该跳对外发出的请求观测到的公网 IP
  observed,

  /// 在当前级联封装下，由于流量直接在隧道内部封装转发，无法直接观测中间跳的公网 IP
  unavailable,

  /// 当前 Mihomo 架构不支持无感提取该跳的独立公网 IP，严禁伪造
  unsupported;

  String get label => switch (this) {
    observed => appLocalizations.domainObserved,
    unavailable => appLocalizations.domainInternalTunnel,
    unsupported => appLocalizations.domainIndependentProbeRequired,
  };
}

class HopProbeState {
  final int hopIndex;
  final HopRole role;
  final String nodeName;
  final String nodeAddress; // 配置中的服务器地址（可能是域名或内部IP）
  final int? nodePort;
  final HopProbeStatus status;
  final ChainHealthStatus healthStatus;
  final int? latencyMs;
  final PublicIpInfo? observedPublicIp;
  final IpObservationStatus ipStatus;
  final String? _ipStatusReason;
  final String? Function()? ipStatusReasonBuilder;
  String? get ipStatusReason =>
      ipStatusReasonBuilder?.call() ?? _ipStatusReason;
  final String? _errorMessage;
  final String? Function()? errorMessageBuilder;
  String? get errorMessage => errorMessageBuilder?.call() ?? _errorMessage;
  final String? errorCode;
  final String? _diagnosticTip;
  final String? Function()? diagnosticTipBuilder;
  String? get diagnosticTip => diagnosticTipBuilder?.call() ?? _diagnosticTip;
  final DateTime? testedAt;

  int? get latency => latencyMs;
  String? get error => errorMessage;
  IpObservationStatus get observationStatus => ipStatus;
  DateTime? get checkedAt => testedAt;

  const HopProbeState({
    required this.hopIndex,
    required this.role,
    required this.nodeName,
    required this.nodeAddress,
    this.nodePort,
    this.status = HopProbeStatus.unknown,
    ChainHealthStatus? healthStatus,
    this.latencyMs,
    this.observedPublicIp,
    this.ipStatus = IpObservationStatus.unavailable,
    String? ipStatusReason,
    this.ipStatusReasonBuilder,
    String? errorMessage,
    this.errorMessageBuilder,
    this.errorCode,
    String? diagnosticTip,
    this.diagnosticTipBuilder,
    this.testedAt,
  }) : _diagnosticTip = diagnosticTip,
       _errorMessage = errorMessage,
       _ipStatusReason = ipStatusReason,
       healthStatus =
           healthStatus ??
           (status == HopProbeStatus.healthy
               ? ChainHealthStatus.healthy
               : (status == HopProbeStatus.checking
                     ? ChainHealthStatus.checking
                     : (status == HopProbeStatus.warning ||
                               status == HopProbeStatus.degraded
                           ? ChainHealthStatus.degraded
                           : (status == HopProbeStatus.failed ||
                                     status == HopProbeStatus.timeout
                                 ? ChainHealthStatus.failed
                                 : (status == HopProbeStatus.cancelled
                                       ? ChainHealthStatus.cancelled
                                       : ChainHealthStatus.unknown)))));

  HopProbeState copyWith({
    int? hopIndex,
    HopRole? role,
    String? nodeName,
    String? nodeAddress,
    int? nodePort,
    HopProbeStatus? status,
    ChainHealthStatus? healthStatus,
    int? latencyMs,
    PublicIpInfo? observedPublicIp,
    IpObservationStatus? ipStatus,
    String? ipStatusReason,
    String? Function()? ipStatusReasonBuilder,
    String? errorMessage,
    String? Function()? errorMessageBuilder,
    String? errorCode,
    String? diagnosticTip,
    String? Function()? diagnosticTipBuilder,
    DateTime? testedAt,
  }) {
    return HopProbeState(
      hopIndex: hopIndex ?? this.hopIndex,
      role: role ?? this.role,
      nodeName: nodeName ?? this.nodeName,
      nodeAddress: nodeAddress ?? this.nodeAddress,
      nodePort: nodePort ?? this.nodePort,
      status: status ?? this.status,
      healthStatus: healthStatus ?? this.healthStatus,
      latencyMs: latencyMs ?? this.latencyMs,
      observedPublicIp: observedPublicIp ?? this.observedPublicIp,
      ipStatus: ipStatus ?? this.ipStatus,
      ipStatusReason: ipStatusReason ?? _ipStatusReason,
      ipStatusReasonBuilder:
          ipStatusReasonBuilder ??
          (ipStatusReason == null ? this.ipStatusReasonBuilder : null),
      errorMessage: errorMessage ?? _errorMessage,
      errorMessageBuilder:
          errorMessageBuilder ??
          (errorMessage == null ? this.errorMessageBuilder : null),
      errorCode: errorCode ?? this.errorCode,
      diagnosticTip: diagnosticTip ?? _diagnosticTip,
      diagnosticTipBuilder:
          diagnosticTipBuilder ??
          (diagnosticTip == null ? this.diagnosticTipBuilder : null),
      testedAt: testedAt ?? this.testedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'hopIndex': hopIndex,
    'role': role.name,
    'nodeName': nodeName,
    'nodeAddress': nodeAddress,
    if (nodePort != null) 'nodePort': nodePort,
    'status': status.name,
    'healthStatus': healthStatus.name,
    if (latencyMs != null) 'latencyMs': latencyMs,
    if (observedPublicIp != null)
      'observedPublicIp': observedPublicIp!.toJson(),
    'ipStatus': ipStatus.name,
    if (ipStatusReason != null) 'ipStatusReason': ipStatusReason,
    if (errorMessage != null) 'errorMessage': errorMessage,
    if (errorCode != null) 'errorCode': errorCode,
    if (diagnosticTip != null) 'diagnosticTip': diagnosticTip,
    if (testedAt != null) 'testedAt': testedAt!.toIso8601String(),
  };

  factory HopProbeState.fromJson(Map<String, dynamic> json) {
    final statusName = json['status']?.toString();
    final status = HopProbeStatus.values.firstWhere(
      (e) => e.name == statusName,
      orElse: () => HopProbeStatus.unknown,
    );
    final healthName = json['healthStatus']?.toString();
    final healthStatus = ChainHealthStatus.values.firstWhere(
      (e) => e.name == healthName,
      orElse: () => status.toHealthStatus(),
    );
    final roleName = json['role']?.toString();
    final role = HopRole.values.firstWhere(
      (e) => e.name == roleName,
      orElse: () => HopRole.hop1Entry,
    );
    final ipStatusName = json['ipStatus']?.toString();
    final ipStatus = IpObservationStatus.values.firstWhere(
      (e) => e.name == ipStatusName,
      orElse: () => IpObservationStatus.unavailable,
    );

    return HopProbeState(
      hopIndex: json['hopIndex'] as int? ?? 1,
      role: role,
      nodeName: json['nodeName']?.toString() ?? '',
      nodeAddress: json['nodeAddress']?.toString() ?? '',
      nodePort: json['nodePort'] as int?,
      status: status,
      healthStatus: healthStatus,
      latencyMs: json['latencyMs'] as int?,
      observedPublicIp: json['observedPublicIp'] is Map<String, dynamic>
          ? PublicIpInfo.fromJson(
              json['observedPublicIp'] as Map<String, dynamic>,
            )
          : null,
      ipStatus: ipStatus,
      ipStatusReason: json['ipStatusReason']?.toString(),
      errorMessage: json['errorMessage']?.toString(),
      errorCode: json['errorCode']?.toString(),
      diagnosticTip: json['diagnosticTip']?.toString(),
      testedAt: DateTime.tryParse(json['testedAt']?.toString() ?? ''),
    );
  }
}

class ChainProbeReport {
  final ChainHopMode mode;
  final bool isOverallHealthy;
  final ChainHealthStatus healthStatus;
  final int? totalChainLatencyMs;
  final List<HopProbeState> hops;
  final HopProbeState? finalExit;
  final String? _rootCauseAnalysis;
  final String? Function()? rootCauseAnalysisBuilder;
  String? get rootCauseAnalysis =>
      rootCauseAnalysisBuilder?.call() ?? _rootCauseAnalysis;
  final int? failureHop;
  final String? errorCode;
  final bool isCancelled;
  final int attemptCount;
  final DateTime timestamp;

  ChainHealthStatus get status => healthStatus;
  int? get totalLatency => totalChainLatencyMs;
  HopProbeState? get exit => finalExit;
  String? get failureReason => rootCauseAnalysis;
  DateTime get checkedAt => timestamp;

  const ChainProbeReport({
    required this.mode,
    required this.isOverallHealthy,
    ChainHealthStatus? healthStatus,
    this.totalChainLatencyMs,
    required this.hops,
    this.finalExit,
    String? rootCauseAnalysis,
    this.rootCauseAnalysisBuilder,
    this.failureHop,
    this.errorCode,
    this.isCancelled = false,
    this.attemptCount = 1,
    required this.timestamp,
  }) : _rootCauseAnalysis = rootCauseAnalysis,
       healthStatus =
           healthStatus ??
           (isCancelled
               ? ChainHealthStatus.cancelled
               : (isOverallHealthy
                     ? ChainHealthStatus.healthy
                     : ChainHealthStatus.failed));

  factory ChainProbeReport.initial(ChainHopMode mode) {
    return ChainProbeReport(
      mode: mode,
      isOverallHealthy: false,
      healthStatus: ChainHealthStatus.unknown,
      hops: const [],
      attemptCount: 0,
      timestamp: DateTime.now(),
    );
  }

  factory ChainProbeReport.cancelled({
    required ChainHopMode mode,
    required DateTime timestamp,
    int attemptCount = 1,
  }) {
    return ChainProbeReport(
      mode: mode,
      isOverallHealthy: false,
      healthStatus: ChainHealthStatus.cancelled,
      hops: const [],
      errorCode: ChainProbeErrorCodes.cancelled,
      rootCauseAnalysisBuilder: () => appLocalizations.domainProbeCancelled,
      isCancelled: true,
      attemptCount: attemptCount,
      timestamp: timestamp,
    );
  }

  ChainProbeReport copyWith({
    ChainHopMode? mode,
    bool? isOverallHealthy,
    ChainHealthStatus? healthStatus,
    int? totalChainLatencyMs,
    List<HopProbeState>? hops,
    HopProbeState? finalExit,
    String? rootCauseAnalysis,
    String? Function()? rootCauseAnalysisBuilder,
    int? failureHop,
    String? errorCode,
    bool? isCancelled,
    int? attemptCount,
    DateTime? timestamp,
  }) {
    return ChainProbeReport(
      mode: mode ?? this.mode,
      isOverallHealthy: isOverallHealthy ?? this.isOverallHealthy,
      healthStatus: healthStatus ?? this.healthStatus,
      totalChainLatencyMs: totalChainLatencyMs ?? this.totalChainLatencyMs,
      hops: hops ?? this.hops,
      finalExit: finalExit ?? this.finalExit,
      rootCauseAnalysis: rootCauseAnalysis ?? _rootCauseAnalysis,
      rootCauseAnalysisBuilder:
          rootCauseAnalysisBuilder ??
          (rootCauseAnalysis == null ? this.rootCauseAnalysisBuilder : null),
      failureHop: failureHop ?? this.failureHop,
      errorCode: errorCode ?? this.errorCode,
      isCancelled: isCancelled ?? this.isCancelled,
      attemptCount: attemptCount ?? this.attemptCount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() => {
    'mode': mode.name,
    'isOverallHealthy': isOverallHealthy,
    'healthStatus': healthStatus.name,
    if (totalChainLatencyMs != null) 'totalChainLatencyMs': totalChainLatencyMs,
    'hops': hops.map((e) => e.toJson()).toList(),
    if (finalExit != null) 'finalExit': finalExit!.toJson(),
    if (rootCauseAnalysis != null) 'rootCauseAnalysis': rootCauseAnalysis,
    if (failureHop != null) 'failureHop': failureHop,
    if (errorCode != null) 'errorCode': errorCode,
    'isCancelled': isCancelled,
    'attemptCount': attemptCount,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChainProbeReport.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode']?.toString();
    final mode = ChainHopMode.values.firstWhere(
      (e) => e.name == modeName,
      orElse: () => ChainHopMode.twoHop,
    );
    final healthName = json['healthStatus']?.toString();
    final healthStatus = ChainHealthStatus.values.firstWhere(
      (e) => e.name == healthName,
      orElse: () => json['isOverallHealthy'] == true
          ? ChainHealthStatus.healthy
          : ChainHealthStatus.failed,
    );
    final hopsList = json['hops'] as List<dynamic>? ?? [];

    return ChainProbeReport(
      mode: mode,
      isOverallHealthy: json['isOverallHealthy'] == true,
      healthStatus: healthStatus,
      totalChainLatencyMs: json['totalChainLatencyMs'] as int?,
      hops: hopsList
          .whereType<Map<String, dynamic>>()
          .map((e) => HopProbeState.fromJson(e))
          .toList(),
      finalExit: json['finalExit'] is Map<String, dynamic>
          ? HopProbeState.fromJson(json['finalExit'] as Map<String, dynamic>)
          : null,
      rootCauseAnalysis: json['rootCauseAnalysis']?.toString(),
      failureHop: json['failureHop'] as int?,
      errorCode: json['errorCode']?.toString(),
      isCancelled: json['isCancelled'] == true,
      attemptCount: json['attemptCount'] as int? ?? 1,
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

typedef ChainHealthResult = ChainProbeReport;
typedef HopHealthState = HopProbeState;

typedef DelayTester = Future<int?> Function(String proxyName, String testUrl);
typedef IpDetector = Future<PublicIpInfo?> Function();

abstract class IChainProbeService {
  Future<ChainProbeReport> probeChain({
    required ChainProxyConfig config,
    String? testUrl,
    bool checkExitPublicIp = true,
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(HopProbeState updatedHop)? onHopUpdate,
    void Function(ChainProbeReport interimReport)? onProgress,
  });
}

/// 诊断日志不能反过来把探针搞挂。
///
/// `commonPrint.log` 最终走 AppController.addLog，那里会 `ref.read`——widget
/// 已经卸载（测试收尾、页面退出）时会抛「Using ref when a widget is about to
/// or has been unmounted」。日志是给人看的，不该让探针因此失败。
void _diag(String message) {
  try {
    commonPrint.log(message);
  } catch (_) {}
}

class ChainProbeService implements IChainProbeService {
  final PublicIpService _ipService;
  final DelayTester? _customDelayTester;
  final IpDetector? _customExitIpDetector;
  DelayTester? customDelayTesterOverride;

  ChainProbeService({
    PublicIpService? ipService,
    DelayTester? customDelayTester,
    IpDetector? customExitIpDetector,
  }) : _ipService = ipService ?? publicIpService,
       _customDelayTester = customDelayTester,
       _customExitIpDetector = customExitIpDetector;

  Future<int?> _testDelay(
    String proxyName,
    String testUrl, {
    Duration? timeout,
    CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) return null;
    final tester = customDelayTesterOverride ?? _customDelayTester;
    try {
      if (tester != null) return await tester(proxyName, testUrl);
      final effectiveTimeout = timeout ?? const Duration(seconds: 4);
      final delayFuture = clashCore.getDelay(testUrl, proxyName);
      final res = await delayFuture.timeout(effectiveTimeout);
      return res.timedOut == true ? null : res.value;
    } on TimeoutException {
      return null;
    } catch (_) {
      return -1;
    }
  }

  @override
  Future<ChainProbeReport> probeChain({
    required ChainProxyConfig config,
    String? testUrl,
    bool checkExitPublicIp = true,
    CancelToken? cancelToken,
    Duration? timeout,
    void Function(HopProbeState updatedHop)? onHopUpdate,
    void Function(ChainProbeReport interimReport)? onProgress,
  }) async {
    final now = DateTime.now();
    final effectiveTestUrl = testUrl ?? 'https://www.gstatic.com/generate_204';
    final mode = config.hopMode;

    chainTelemetryService.record(
      ChainTelemetryEvent(
        type: ChainTelemetryEventType.probeStarted,
        nodeName: config.effectiveHop1,
        role: 'Entry',
        message: '发起 ${mode.label} 链路健康检测',
        metadata: {
          'hopMode': mode.name,
          'hop1': config.effectiveHop1,
          'hop2': config.hop2Node,
          if (mode == ChainHopMode.threeHop) 'hop3': config.hop3Node,
        },
      ),
    );

    // 1. Topology pre-validation check
    final hop1 = config.effectiveHop1;
    // The exit has to be resolved the same way the config generator resolves it.
    // Reading the raw `hop2Node` marks a chain invalid whenever the exit comes
    // from the landing-proxy list instead of that field - the chain then works
    // (its landing proxy passes a delay test) while the probe reports a failure.
    final hop2 = mode == ChainHopMode.threeHop
        ? config.hop2Node
        : config.effectiveExitNode;
    final hop3 = config.hop3Node;

    final validation = ChainTopologyValidator.validate(
      mode: mode,
      hop1: hop1,
      hop2: hop2,
      hop3: mode == ChainHopMode.threeHop ? hop3 : null,
      dedicatedGroupName: config.dedicatedGroupName,
    );

    if (!validation.isValid) {
      final invalidReport = ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.failed,
        hops: const [],
        failureHop: validation.affectedHop,
        errorCode: ChainProbeErrorCodes.topologyInvalid,
        rootCauseAnalysisBuilder: () =>
            appLocalizations.domainProbeTopologyInvalid(validation.message),
        timestamp: now,
      );

      chainTelemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          nodeName: config.effectiveHop1,
          role: 'Entry',
          errorCode: ChainProbeErrorCodes.topologyInvalid,
          message: '探测失败: 链路拓扑非法 (${validation.message})',
          metadata: {'hopMode': mode.name},
        ),
      );

      onProgress?.call(invalidReport);
      return invalidReport;
    }

    // 一次性诊断：探针看到的拓扑 vs 实际生成配置用的拓扑。住宅 IP 在别处
    // 可用、这里却报失败时，先看这两行是否一致，再谈改逻辑。
    _diag(
      '[chain-probe] mode=${mode.name} hop1=$hop1 hop2=$hop2 hop3=$hop3 '
      'frontHops=${config.effectiveFrontHops} '
      'exit=$hop2 (source=${mode == ChainHopMode.threeHop ? 'hop2Node' : 'effectiveExitNode'}) '
      'dedicatedGroup=${config.dedicatedGroupName}',
    );
    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: now);
    }

    // Hops come from the configured front chain plus the exit, so a chain with
    // two front hops renders three nodes instead of silently hiding the middle
    // one. Only the entry can be measured on its own - traffic past it is inside
    // the tunnel - so the rest are reported as unknown rather than invented.
    // A legacy three-hop config still has its relay in `hop2Node` and its exit
    // in `hop3Node`; the front-hop list is empty for those, so the relay has to
    // come back from the old field or the middle hop disappears from the report.
    final bool legacyThreeHop =
        mode == ChainHopMode.threeHop && config.frontHops.isEmpty;
    final frontChain = legacyThreeHop
        ? <String>[hop1, hop2]
        : config.effectiveFrontHops;
    final String exitNode = legacyThreeHop ? hop3 : hop2;

    final hops = <HopProbeState>[
      for (var i = 0; i < frontChain.length; i++)
        HopProbeState(
          hopIndex: i + 1,
          role: i == 0 ? HopRole.hop1Entry : HopRole.hop2Relay,
          nodeName: frontChain[i],
          nodeAddress: frontChain[i],
          status: i == 0 ? HopProbeStatus.checking : HopProbeStatus.unknown,
          healthStatus: i == 0
              ? ChainHealthStatus.checking
              : ChainHealthStatus.unknown,
          ipStatus: IpObservationStatus.unavailable,
          ipStatusReasonBuilder: () => i == 0
              ? appLocalizations.domainEntryIpHidden
              : appLocalizations.domainRelayIpHidden,
          diagnosticTipBuilder: () => i == 0
              ? appLocalizations.domainCheckEntry
              : appLocalizations.domainWaitUpstream,
          testedAt: now,
        ),
      HopProbeState(
        hopIndex: frontChain.length + 1,
        // 出口的跳位由前置跳数量决定：1 个前置跳是第二跳，2 个是第三跳。
        // 写死 hop2Exit 会让三跳链路的诊断数据把出口标成第二跳。
        role: frontChain.length >= 2 ? HopRole.hop3Exit : HopRole.hop2Exit,
        nodeName: exitNode,
        nodeAddress: exitNode,
        status: HopProbeStatus.unknown,
        healthStatus: ChainHealthStatus.unknown,
        ipStatus: IpObservationStatus.unavailable,
        ipStatusReasonBuilder: () => appLocalizations.domainExitIpSeeFinal,
        diagnosticTipBuilder: () => appLocalizations.domainWaitUpstream,
        testedAt: now,
      ),
    ];

    // Index of the exit hop; everything after the front chain is the exit.
    final int exitIndex = frontChain.length;

    onProgress?.call(
      ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.checking,
        hops: List.unmodifiable(hops),
        timestamp: now,
      ),
    );

    // 2. Probe Hop 1
    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: DateTime.now());
    }

    final hop1Delay = await _testDelay(
      hop1,
      effectiveTestUrl,
      timeout: timeout,
      cancelToken: cancelToken,
    );

    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: DateTime.now());
    }

    final bool hop1Timeout = hop1Delay == null;
    final bool hop1Healthy = hop1Delay != null && hop1Delay >= 0;
    final hop1Status = hop1Healthy
        ? HopProbeStatus.healthy
        : (hop1Timeout ? HopProbeStatus.timeout : HopProbeStatus.failed);
    final hop1HealthStatus = hop1Healthy
        ? ChainHealthStatus.healthy
        : ChainHealthStatus.failed;

    hops[0] = hops[0].copyWith(
      status: hop1Status,
      healthStatus: hop1HealthStatus,
      latencyMs: hop1Delay,
      errorMessageBuilder: () => hop1Healthy
          ? null
          : (hop1Timeout
                ? appLocalizations.domainNodeTimeout(hop1)
                : appLocalizations.domainNodeHandshakeFailed(hop1)),
      errorCode: hop1Healthy
          ? ChainProbeErrorCodes.none
          : (hop1Timeout
                ? ChainProbeErrorCodes.hop1Timeout
                : ChainProbeErrorCodes.hop1Failed),
      diagnosticTipBuilder: () => hop1Healthy
          ? appLocalizations.domainEntryHealthy
          : appLocalizations.domainEntryCheckHint,
      testedAt: DateTime.now(),
    );
    onHopUpdate?.call(hops[0]);
    _diag(
      '[chain-probe] hop1 [$hop1] delay=$hop1Delay '
      'healthy=$hop1Healthy timeout=$hop1Timeout',
    );

    if (!hop1Healthy) {
      String failureReason() => hop1Timeout
          ? appLocalizations.domainHopBlockedChain(
              appLocalizations.domainNodeTimeout(hop1),
              1,
            )
          : appLocalizations.domainHopBlockedChain(
              appLocalizations.domainNodeHandshakeFailed(hop1),
              1,
            );

      for (int i = 1; i < hops.length; i++) {
        hops[i] = hops[i].copyWith(
          status: HopProbeStatus.unavailable,
          healthStatus: ChainHealthStatus.unavailable,
          errorMessageBuilder: () =>
              appLocalizations.domainUpstreamInterrupted(1),
          errorCode: ChainProbeErrorCodes.upstreamFailed,
          diagnosticTipBuilder: () => appLocalizations.domainFixUpstream(1),
          testedAt: DateTime.now(),
        );
        onHopUpdate?.call(hops[i]);
      }

      final finalExit = HopProbeState(
        hopIndex: mode.hopCount,
        role: HopRole.finalExit,
        nodeName: mode == ChainHopMode.threeHop ? hop3 : hop2,
        nodeAddress: mode == ChainHopMode.threeHop ? hop3 : hop2,
        status: HopProbeStatus.unavailable,
        healthStatus: ChainHealthStatus.unavailable,
        errorMessageBuilder: () => failureReason(),
        errorCode: hop1Timeout
            ? ChainProbeErrorCodes.hop1Timeout
            : ChainProbeErrorCodes.hop1Failed,
        diagnosticTipBuilder: () => appLocalizations.domainUpstreamFailed,
        testedAt: DateTime.now(),
      );

      final failReport = ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.failed,
        hops: List.unmodifiable(hops),
        finalExit: finalExit,
        failureHop: 1,
        errorCode: hop1Timeout
            ? ChainProbeErrorCodes.hop1Timeout
            : ChainProbeErrorCodes.hop1Failed,
        rootCauseAnalysisBuilder: () => failureReason(),
        timestamp: DateTime.now(),
      );

      chainTelemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          nodeName: hop1,
          role: 'Entry',
          errorCode: hop1Timeout
              ? ChainProbeErrorCodes.hop1Timeout
              : ChainProbeErrorCodes.hop1Failed,
          message: '探测失败: ${failureReason()}',
          metadata: {'hopMode': mode.name},
        ),
      );

      onProgress?.call(failReport);
      return failReport;
    }

    // 2b. Probe every intermediate hop on its own.
    //
    // These used to be reported as unknown with a note that the traffic is
    // inside the tunnel, but the chain reaches each hop through the previous
    // one, so a delay test against the hop's name is a real measurement of that
    // segment. Leaving them blank made a multi-hop chain look half-broken.
    for (var i = 1; i < exitIndex; i++) {
      if (cancelToken?.isCancelled == true) {
        return ChainProbeReport.cancelled(
          mode: mode,
          timestamp: DateTime.now(),
        );
      }
      final intermediateProbeName = legacyThreeHop
          ? ChainProxyConfig.transitShadowName(frontChain[i])
          : ChainProxyConfig.frontHopShadowName(i, frontChain[i]);
      final hopDelay = await _testDelay(
        intermediateProbeName,
        effectiveTestUrl,
        timeout: timeout,
        cancelToken: cancelToken,
      );
      final bool ok = hopDelay != null && hopDelay >= 0;
      hops[i] = hops[i].copyWith(
        status: ok
            ? HopProbeStatus.healthy
            : (hopDelay == null
                  ? HopProbeStatus.timeout
                  : HopProbeStatus.failed),
        healthStatus: ok ? ChainHealthStatus.healthy : ChainHealthStatus.failed,
        latencyMs: ok ? hopDelay : null,
        errorMessageBuilder: () => ok
            ? null
            : (hopDelay == null
                  ? appLocalizations.domainNodeTimeout(frontChain[i])
                  : appLocalizations.domainNodeHandshakeFailed(frontChain[i])),
        errorCode: ok
            ? ChainProbeErrorCodes.none
            : (hopDelay == null
                  ? ChainProbeErrorCodes.hop2Timeout
                  : ChainProbeErrorCodes.hop2Failed),
        diagnosticTipBuilder: () => ok
            ? appLocalizations.domainRelayHealthy
            : appLocalizations.domainRelayCheckHint,
        testedAt: DateTime.now(),
      );
      onHopUpdate?.call(hops[i]);

      // A failed front hop invalidates every hop after it. Returning here
      // prevents a later successful exit probe from marking the chain healthy.
      if (!ok) {
        final int failedHop = i + 1;
        final bool timedOut = hopDelay == null;
        String failureReason() => appLocalizations.domainHopBlockedChain(
          timedOut
              ? appLocalizations.domainNodeTimeout(frontChain[i])
              : appLocalizations.domainNodeHandshakeFailed(frontChain[i]),
          failedHop,
        );

        for (var downstream = i + 1; downstream < hops.length; downstream++) {
          hops[downstream] = hops[downstream].copyWith(
            status: HopProbeStatus.unavailable,
            healthStatus: ChainHealthStatus.unavailable,
            errorMessageBuilder: () =>
                appLocalizations.domainUpstreamInterrupted(failedHop),
            errorCode: ChainProbeErrorCodes.upstreamFailed,
            diagnosticTipBuilder: () =>
                appLocalizations.domainFixUpstream(failedHop),
            testedAt: DateTime.now(),
          );
          onHopUpdate?.call(hops[downstream]);
        }

        final finalExit = HopProbeState(
          hopIndex: exitIndex + 1,
          role: HopRole.finalExit,
          nodeName: exitNode,
          nodeAddress: exitNode,
          status: HopProbeStatus.unavailable,
          healthStatus: ChainHealthStatus.unavailable,
          errorMessageBuilder: () => failureReason(),
          errorCode: ChainProbeErrorCodes.upstreamFailed,
          diagnosticTipBuilder: () => appLocalizations.domainUpstreamFailed,
          testedAt: DateTime.now(),
        );

        final failReport = ChainProbeReport(
          mode: mode,
          isOverallHealthy: false,
          healthStatus: ChainHealthStatus.failed,
          hops: List.unmodifiable(hops),
          finalExit: finalExit,
          failureHop: failedHop,
          errorCode: timedOut
              ? ChainProbeErrorCodes.hop2Timeout
              : ChainProbeErrorCodes.hop2Failed,
          rootCauseAnalysisBuilder: () => failureReason(),
          timestamp: DateTime.now(),
        );

        chainTelemetryService.record(
          ChainTelemetryEvent(
            type: ChainTelemetryEventType.probeFailed,
            nodeName: frontChain[i],
            role: 'Relay',
            errorCode: timedOut
                ? ChainProbeErrorCodes.hop2Timeout
                : ChainProbeErrorCodes.hop2Failed,
            message: '探测失败: ${failureReason()}',
            metadata: {'hopMode': mode.name},
          ),
        );

        onProgress?.call(failReport);
        return failReport;
      }
    }

    // 3. Probe the exit (Hop 1 is healthy)
    hops[exitIndex] = hops[exitIndex].copyWith(
      status: HopProbeStatus.checking,
      healthStatus: ChainHealthStatus.checking,
      diagnosticTipBuilder: () => mode == ChainHopMode.threeHop
          ? appLocalizations.domainCheckRelay
          : appLocalizations.domainCheckExit,
      testedAt: DateTime.now(),
    );
    onHopUpdate?.call(hops[exitIndex]);
    onProgress?.call(
      ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.checking,
        hops: List.unmodifiable(hops),
        timestamp: DateTime.now(),
      ),
    );

    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: DateTime.now());
    }

    // 没配出口不是"探测失败"。以前这里继续往下探，探不通就把结果记成
    // 中转/出口失败，界面上中转明明是好的却标红。
    if (exitNode.trim().isEmpty) {
      hops[exitIndex] = hops[exitIndex].copyWith(
        status: HopProbeStatus.unconfigured,
        healthStatus: ChainHealthStatus.failed,
        diagnosticTipBuilder: () => appLocalizations.domainNoExitRelayWorks,
        errorMessage: null,
        testedAt: DateTime.now(),
      );
      final unconfiguredReport = ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.failed,
        hops: List.unmodifiable(hops),
        finalExit: null,
        errorCode: ChainProbeErrorCodes.none,
        rootCauseAnalysisBuilder: () => appLocalizations.domainNoExit,
        timestamp: DateTime.now(),
      );
      onProgress?.call(unconfiguredReport);
      return unconfiguredReport;
    }

    final landingExit = config.landingProxies.any(
      (proxy) => proxy.enable && proxy.name == exitNode,
    );
    final exitProbeName = landingExit
        ? exitNode
        : ChainProxyConfig.exitProbeName(exitNode);
    final hop2Delay = await _testDelay(
      exitProbeName,
      effectiveTestUrl,
      timeout: timeout,
      cancelToken: cancelToken,
    );

    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: DateTime.now());
    }

    final bool hop2Timeout = hop2Delay == null;
    final bool hop2Healthy = hop2Delay != null && hop2Delay >= 0;
    final hop2Status = hop2Healthy
        ? HopProbeStatus.healthy
        : (hop2Timeout ? HopProbeStatus.timeout : HopProbeStatus.failed);
    final hop2HealthStatus = hop2Healthy
        ? ChainHealthStatus.healthy
        : ChainHealthStatus.failed;

    hops[exitIndex] = hops[exitIndex].copyWith(
      status: hop2Status,
      healthStatus: hop2HealthStatus,
      latencyMs: hop2Delay,
      errorMessageBuilder: () => hop2Healthy
          ? null
          : (mode == ChainHopMode.threeHop
                ? (hop2Timeout
                      ? appLocalizations.domainNodeTimeout(hop2)
                      : appLocalizations.domainNodeHandshakeFailed(hop2))
                : (hop2Timeout
                      ? appLocalizations.domainNodeTimeout(hop2)
                      : appLocalizations.domainNodeHandshakeFailed(hop2))),
      errorCode: hop2Healthy
          ? ChainProbeErrorCodes.none
          : (mode == ChainHopMode.threeHop
                ? (hop2Timeout
                      ? ChainProbeErrorCodes.hop2Timeout
                      : ChainProbeErrorCodes.hop2Failed)
                : (hop2Timeout
                      ? ChainProbeErrorCodes.exitTimeout
                      : ChainProbeErrorCodes.exitFailed)),
      diagnosticTipBuilder: () => hop2Healthy
          ? (mode == ChainHopMode.threeHop
                ? appLocalizations.domainRelayHealthy
                : appLocalizations.domainExitHealthy)
          : (mode == ChainHopMode.threeHop
                ? appLocalizations.domainRelayCheckHint
                : appLocalizations.domainExitCheckHint),
      testedAt: DateTime.now(),
    );
    onHopUpdate?.call(hops[exitIndex]);

    if (!hop2Healthy) {
      String failureReason() => mode == ChainHopMode.threeHop
          ? (hop2Timeout
                ? appLocalizations.domainNodeTimeout(exitNode)
                : appLocalizations.domainNodeHandshakeFailed(exitNode))
          : (hop2Timeout
                ? appLocalizations.domainHopBlockedChain(
                    appLocalizations.domainNodeTimeout(hop2),
                    2,
                  )
                : appLocalizations.domainHopBlockedChain(
                    appLocalizations.domainNodeHandshakeFailed(hop2),
                    2,
                  ));

      final finalExit = HopProbeState(
        hopIndex: exitIndex + 1,
        role: HopRole.finalExit,
        nodeName: exitNode,
        nodeAddress: exitNode,
        status: HopProbeStatus.failed,
        healthStatus: ChainHealthStatus.failed,
        errorMessageBuilder: () => failureReason(),
        // This probe targets exitNode in every topology, so the failure is
        // always an exit failure and the failed index is the exit's own index.
        errorCode: hop2Timeout
            ? ChainProbeErrorCodes.exitTimeout
            : ChainProbeErrorCodes.exitFailed,
        diagnosticTipBuilder: () => appLocalizations.domainExitFailed,
        testedAt: DateTime.now(),
      );

      final failReport = ChainProbeReport(
        mode: mode,
        isOverallHealthy: false,
        healthStatus: ChainHealthStatus.failed,
        hops: List.unmodifiable(hops),
        finalExit: finalExit,
        failureHop: exitIndex + 1,
        errorCode: hop2Timeout
            ? ChainProbeErrorCodes.exitTimeout
            : ChainProbeErrorCodes.exitFailed,
        rootCauseAnalysisBuilder: () => failureReason(),
        timestamp: DateTime.now(),
      );

      chainTelemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          nodeName: exitNode,
          role: 'Exit',
          errorCode: hop2Timeout
              ? ChainProbeErrorCodes.exitTimeout
              : ChainProbeErrorCodes.exitFailed,
          message: '探测失败: ${failureReason()}',
          metadata: {'hopMode': mode.name},
        ),
      );

      onProgress?.call(failReport);
      return failReport;
    }

    // 4. Probe Hop 3 (if threeHop)
    int? hop3Delay;
    HopProbeStatus hop3Status = HopProbeStatus.unknown;

    if (mode == ChainHopMode.threeHop && hops.length > exitIndex + 1) {
      hops[exitIndex + 1] = hops[exitIndex + 1].copyWith(
        status: HopProbeStatus.checking,
        healthStatus: ChainHealthStatus.checking,
        diagnosticTipBuilder: () => appLocalizations.domainCheckExit,
        testedAt: DateTime.now(),
      );
      onHopUpdate?.call(hops[exitIndex + 1]);
      onProgress?.call(
        ChainProbeReport(
          mode: mode,
          isOverallHealthy: false,
          healthStatus: ChainHealthStatus.checking,
          hops: List.unmodifiable(hops),
          timestamp: DateTime.now(),
        ),
      );

      if (cancelToken?.isCancelled == true) {
        return ChainProbeReport.cancelled(
          mode: mode,
          timestamp: DateTime.now(),
        );
      }

      hop3Delay = await _testDelay(
        ChainProxyConfig.exitProbeName(hop3),
        effectiveTestUrl,
        timeout: timeout,
        cancelToken: cancelToken,
      );

      if (cancelToken?.isCancelled == true) {
        return ChainProbeReport.cancelled(
          mode: mode,
          timestamp: DateTime.now(),
        );
      }

      final bool hop3Timeout = hop3Delay == null;
      final bool hop3Healthy = hop3Delay != null && hop3Delay >= 0;
      hop3Status = hop3Healthy
          ? HopProbeStatus.healthy
          : (hop3Timeout ? HopProbeStatus.timeout : HopProbeStatus.failed);
      final hop3HealthStatus = hop3Healthy
          ? ChainHealthStatus.healthy
          : ChainHealthStatus.failed;

      hops[exitIndex + 1] = hops[exitIndex + 1].copyWith(
        status: hop3Status,
        healthStatus: hop3HealthStatus,
        latencyMs: hop3Delay,
        errorMessageBuilder: () => hop3Healthy
            ? null
            : (hop3Timeout
                  ? appLocalizations.domainNodeTimeout(hop3)
                  : appLocalizations.domainNodeAuthFailed(hop3)),
        errorCode: hop3Healthy
            ? ChainProbeErrorCodes.none
            : (hop3Timeout
                  ? ChainProbeErrorCodes.exitTimeout
                  : ChainProbeErrorCodes.exitFailed),
        diagnosticTipBuilder: () => hop3Healthy
            ? appLocalizations.domainExitHealthy
            : appLocalizations.domainExitCheckHint,
        testedAt: DateTime.now(),
      );
      onHopUpdate?.call(hops[exitIndex + 1]);

      if (!hop3Healthy) {
        String failureReason() => hop3Timeout
            ? appLocalizations.domainHopBlockedChain(
                appLocalizations.domainNodeTimeout(hop3),
                3,
              )
            : appLocalizations.domainHopBlockedChain(
                appLocalizations.domainNodeAuthFailed(hop3),
                3,
              );

        final finalExit = HopProbeState(
          hopIndex: 3,
          role: HopRole.finalExit,
          nodeName: hop3,
          nodeAddress: hop3,
          status: HopProbeStatus.failed,
          healthStatus: ChainHealthStatus.failed,
          errorMessageBuilder: () => failureReason(),
          errorCode: hop3Timeout
              ? ChainProbeErrorCodes.exitTimeout
              : ChainProbeErrorCodes.exitFailed,
          diagnosticTipBuilder: () => appLocalizations.domainExitFailed,
          testedAt: DateTime.now(),
        );

        final failReport = ChainProbeReport(
          mode: mode,
          isOverallHealthy: false,
          healthStatus: ChainHealthStatus.failed,
          hops: List.unmodifiable(hops),
          finalExit: finalExit,
          failureHop: 3,
          errorCode: hop3Timeout
              ? ChainProbeErrorCodes.exitTimeout
              : ChainProbeErrorCodes.exitFailed,
          rootCauseAnalysisBuilder: () => failureReason(),
          timestamp: DateTime.now(),
        );

        chainTelemetryService.record(
          ChainTelemetryEvent(
            type: ChainTelemetryEventType.probeFailed,
            nodeName: hop3,
            role: 'Exit',
            errorCode: hop3Timeout
                ? ChainProbeErrorCodes.exitTimeout
                : ChainProbeErrorCodes.exitFailed,
            message: '探测失败: ${failureReason()}',
            metadata: {'hopMode': mode.name},
          ),
        );

        onProgress?.call(failReport);
        return failReport;
      }
    }

    // 5. Final Exit Detection & Public IP Probe
    // The exit probe targets `exitNode`, which is hop3 in a legacy three-hop
    // config and hop2 otherwise, so one source covers both shapes.
    final lastHopStatus = hop2Status;
    final lastHopDelay = hop2Delay;
    final bool isChainFullyConnected = lastHopStatus == HopProbeStatus.healthy;

    PublicIpInfo? exitIpInfo;
    String? Function()? ipProbeError;
    bool ipApiUnavailable = false;

    if (isChainFullyConnected && checkExitPublicIp) {
      if (cancelToken?.isCancelled == true) {
        return ChainProbeReport.cancelled(
          mode: mode,
          timestamp: DateTime.now(),
        );
      }

      if (_customExitIpDetector != null) {
        exitIpInfo = await _customExitIpDetector();
        // 出口 IP 是判断"链路到底通没通"的唯一硬证据：延迟测不出时，
        // 这一行能区分"链路真的断了"和"只是测速目标被拒"。
        _diag(
          '[chain-probe] exit ip detect -> ${exitIpInfo?.ip ?? 'null'} '
          '(${exitIpInfo?.country ?? '-'})',
        );
        if (exitIpInfo == null) {
          ipApiUnavailable = true;
          ipProbeError = () => appLocalizations.domainIpNoData;
        }
      } else {
        final ipRes = await _ipService.fetchPublicIp(
          forceRefresh: true,
          cancelToken: cancelToken,
          timeout: timeout ?? const Duration(seconds: 5),
        );
        if (ipRes.isSuccess && ipRes.data != null) {
          exitIpInfo = ipRes.data;
        } else {
          ipProbeError = () => ipRes.message;
          ipApiUnavailable = true;
        }
      }
    }

    if (cancelToken?.isCancelled == true) {
      return ChainProbeReport.cancelled(mode: mode, timestamp: DateTime.now());
    }

    // Determine final status:
    // If transport is healthy but IP API failed, chain is DEGRADED (transport functional), NOT failed!
    final ChainHealthStatus finalOverallHealth;
    final String? finalErrorCode;
    final String? Function() finalRootCause;
    final HopProbeStatus finalExitProbeStatus;
    final ChainHealthStatus finalExitHealthStatus;
    final IpObservationStatus finalIpStatus;
    final String? Function() finalIpReason;

    if (isChainFullyConnected) {
      if (exitIpInfo != null) {
        finalOverallHealth = ChainHealthStatus.healthy;
        finalErrorCode = ChainProbeErrorCodes.none;
        finalRootCause = () => null;
        finalExitProbeStatus = HopProbeStatus.healthy;
        finalExitHealthStatus = ChainHealthStatus.healthy;
        finalIpStatus = IpObservationStatus.observed;
        finalIpReason = () => appLocalizations.domainIpObserved;
      } else if (ipApiUnavailable) {
        finalOverallHealth = ChainHealthStatus.degraded;
        finalErrorCode = ChainProbeErrorCodes.ipApiUnavailable;
        finalRootCause = () => appLocalizations.domainIpUnavailableTransportOk(
          ipProbeError?.call() ?? appLocalizations.domainRequestNoResponse,
        );
        finalExitProbeStatus = HopProbeStatus.warning;
        finalExitHealthStatus = ChainHealthStatus.degraded;
        finalIpStatus = IpObservationStatus.unavailable;
        finalIpReason = () => appLocalizations.domainIpUnavailableReason;
      } else {
        finalOverallHealth = ChainHealthStatus.healthy;
        finalErrorCode = ChainProbeErrorCodes.none;
        finalRootCause = () => null;
        finalExitProbeStatus = HopProbeStatus.healthy;
        finalExitHealthStatus = ChainHealthStatus.healthy;
        finalIpStatus = IpObservationStatus.unavailable;
        finalIpReason = () => appLocalizations.domainIpNotProbed;
      }
    } else {
      finalOverallHealth = ChainHealthStatus.failed;
      finalErrorCode = ChainProbeErrorCodes.unknown;
      finalRootCause = () => appLocalizations.domainChainInterrupted;
      finalExitProbeStatus = HopProbeStatus.failed;
      finalExitHealthStatus = ChainHealthStatus.failed;
      finalIpStatus = IpObservationStatus.unavailable;
      finalIpReason = () => appLocalizations.domainIpBlockedByChain;
    }

    final finalExit = HopProbeState(
      hopIndex: mode.hopCount,
      role: HopRole.finalExit,
      nodeName: mode == ChainHopMode.threeHop ? hop3 : hop2,
      nodeAddress: mode == ChainHopMode.threeHop ? hop3 : hop2,
      status: finalExitProbeStatus,
      healthStatus: finalExitHealthStatus,
      latencyMs: lastHopDelay,
      observedPublicIp: exitIpInfo,
      ipStatus: finalIpStatus,
      ipStatusReasonBuilder: () => finalIpReason(),
      errorMessageBuilder: () => finalOverallHealth == ChainHealthStatus.failed
          ? finalRootCause()
          : null,
      errorCode: finalErrorCode,
      diagnosticTipBuilder: () =>
          finalOverallHealth == ChainHealthStatus.healthy
          ? appLocalizations.domainChainHealthy
          : (finalOverallHealth == ChainHealthStatus.degraded
                ? appLocalizations.domainTransportOkHint
                : appLocalizations.domainCheckFailedHopsHint),
      testedAt: now,
    );

    final finalReport = ChainProbeReport(
      mode: mode,
      isOverallHealthy: isChainFullyConnected, // Transport health
      healthStatus: finalOverallHealth,
      totalChainLatencyMs: lastHopDelay,
      hops: List.unmodifiable(hops),
      finalExit: finalExit,
      errorCode: finalErrorCode,
      rootCauseAnalysisBuilder: () => finalRootCause(),
      timestamp: now,
    );

    if (finalOverallHealth == ChainHealthStatus.healthy ||
        finalOverallHealth == ChainHealthStatus.degraded) {
      chainTelemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeCompleted,
          nodeName: mode == ChainHopMode.threeHop
              ? config.hop3Node
              : config.hop2Node,
          role: 'Exit',
          message: finalOverallHealth == ChainHealthStatus.degraded
              ? '链路代理连通，但公网 IP 嗅探失败'
              : '链路连通性检测通过',
          errorCode: finalOverallHealth == ChainHealthStatus.degraded
              ? ChainProbeErrorCodes.ipApiUnavailable
              : null,
          metadata: {'hopMode': mode.name, 'latencyMs': lastHopDelay},
        ),
      );
    } else {
      chainTelemetryService.record(
        ChainTelemetryEvent(
          type: ChainTelemetryEventType.probeFailed,
          nodeName: mode == ChainHopMode.threeHop
              ? config.hop3Node
              : config.hop2Node,
          role: 'Exit',
          errorCode: finalErrorCode,
          message: '探测失败: ${finalRootCause()}',
          metadata: {'hopMode': mode.name},
        ),
      );
    }

    onProgress?.call(finalReport);
    return finalReport;
  }
}

final chainProbeService = ChainProbeService();
