import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/traffic_insights.dart';
import 'package:path/path.dart' as p;
import 'traffic_app_icons.dart';

class TrafficSnapshot {
  final TrafficLedger? ledger;
  final bool online;
  final String? error;
  const TrafficSnapshot({this.ledger, this.online = false, this.error});
}

abstract interface class TrafficRepository {
  Future<TrafficSnapshot> read();
  Future<TrafficSnapshot> change(String action, {bool? enabled, String? key});
}

TrafficLedger _decodeLedger(String source) => TrafficLedger.fromJson(
  Map<String, dynamic>.from(jsonDecode(source) as Map),
);

/// Read-only fallback never starts Core and never writes a competing checkpoint.
class CoreTrafficRepository implements TrafficRepository, TrafficAppIconSource {
  bool get _connected {
    final bridge = clashCore.clashInterface;
    return switch (bridge) {
      ClashLib() => bridge.sendPort != null,
      ClashService() => bridge.hasReadyTransport,
      _ => bridge.hasLiveProcess,
    };
  }

  @override
  Future<Map<String, String>> iconPaths(Set<String> keys) async {
    if (!_connected || !system.isDesktop || keys.isEmpty) return {};
    final connections = await clashCore
        .getConnections(throwOnError: true)
        .timeout(const Duration(seconds: 2));
    return trafficProcessIconPaths(
      connections.map((c) => c.metadata),
      keys,
      Platform.operatingSystem,
    );
  }

  @override
  Future<TrafficSnapshot> read() async {
    String? sourceError;
    if (_connected) {
      try {
        final value = await _invoke(const {});
        if (value.ledger != null) return value;
        sourceError = value.error;
      } catch (_) {
        // Preserve the last durable checkpoint while the IPC transport is down.
        sourceError = 'read_failed';
      }
    }
    final directory = p.join(await appPath.homeDirPath, 'traffic_insights');
    final fallback = await readTrafficCheckpoint(directory);
    return TrafficSnapshot(
      ledger: fallback.ledger,
      error: fallback.error ?? sourceError,
    );
  }

  @override
  Future<TrafficSnapshot> change(
    String action, {
    bool? enabled,
    String? key,
  }) async {
    if (!_connected) {
      throw StateError('statistics_offline');
    }
    final result = await _invoke({
      'action': action,
      'enabled': ?enabled,
      'key': ?key,
    });
    if (result.error != null || result.ledger == null) {
      throw StateError(result.error ?? 'statistics_unavailable');
    }
    return result;
  }

  Future<TrafficSnapshot> _invoke(Map<String, dynamic> command) async {
    final raw = await clashCore.clashInterface.invoke<String>(
      method: ActionMethod.trafficInsights,
      data: jsonEncode(command),
      timeout: const Duration(seconds: 3),
    );
    if (raw.isEmpty) throw StateError('statistics_unavailable');
    final data = await compute(_decodeResponse, raw);
    final ledger = data.ledger;
    if (ledger != null) {
      trafficSessionCounter.value = ledger.enabled ? ledger.session : null;
    }
    return data;
  }
}

TrafficSnapshot _decodeResponse(String raw) {
  final json = jsonDecode(raw) as Map;
  return TrafficSnapshot(
    ledger: json['ledger'] == null
        ? null
        : TrafficLedger.fromJson(
            Map<String, dynamic>.from(json['ledger'] as Map),
          ),
    online: true,
    error: json['error'] as String?,
  );
}

Future<TrafficSnapshot> readTrafficCheckpoint(String directory) async {
  var damaged = false;
  for (final name in ['history.json', 'history.bak.json']) {
    final file = File(p.join(directory, name));
    try {
      if (!await file.exists()) continue;
      if (await file.length() > 16 * 1024 * 1024) {
        throw const FormatException('Statistics too large');
      }
      final ledger = await compute(_decodeLedger, await file.readAsString());
      return TrafficSnapshot(
        ledger: ledger,
        error: damaged ? 'recovered_checkpoint' : null,
      );
    } catch (_) {
      damaged = true;
    }
  }
  return TrafficSnapshot(error: damaged ? 'storage_unavailable' : null);
}
