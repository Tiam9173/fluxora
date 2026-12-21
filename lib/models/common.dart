import 'package:fluxora/common/localized_format.dart';
// ignore_for_file: invalid_annotation_target

import 'dart:io';
import 'dart:math';

import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'geo_country_code.dart';

part 'generated/common.freezed.dart';
part 'generated/common.g.dart';

@freezed
abstract class NavigationItem with _$NavigationItem {
  const factory NavigationItem({
    required Icon icon,
    required PageLabel label,
    String? description,
    required WidgetBuilder builder,
    @Default(true) bool keep,
    String? path,
    @Default([NavigationItemMode.mobile, NavigationItemMode.desktop])
    List<NavigationItemMode> modes,
  }) = _NavigationItem;
}

@freezed
abstract class Package with _$Package {
  const factory Package({
    required String packageName,
    required String label,
    required bool system,
    required bool internet,
    @Default(0) int firstInstallTime,
    @Default(0) int lastUpdateTime,
  }) = _Package;

  factory Package.fromJson(Map<String, Object?> json) =>
      _$PackageFromJson(json);
}

// Block-bodied decoders need explicit generation for the JSON helpers they use.
@Freezed(fromJson: true, toJson: true)
abstract class Metadata with _$Metadata {
  const factory Metadata({
    @Default(0) int uid,
    @Default('') String network,
    @Default('') String sourceIP,
    @Default('') String sourcePort,
    @Default('') String destinationIP,
    @Default('') String destinationPort,
    @Default('') String host,
    DnsMode? dnsMode,
    @Default('') String process,
    @Default('') String processPath,
    @Default('') String remoteDestination,
    @Default([]) List<String> sourceGeoIP,
    @Default([]) List<String> destinationGeoIP,
    @Default('') String destinationIPASN,
    @Default('') String sourceIPASN,
    @Default('') String specialRules,
    @Default('') String specialProxy,
  }) = _Metadata;

  factory Metadata.fromJson(Map<String, Object?> json) {
    // Optional diagnostics must not discard an entire connection snapshot when
    // a newer core adds a DNS mode or represents a port as a number.
    final normalized = Map<String, Object?>.from(json);
    if (!_$DnsModeEnumMap.containsValue(normalized['dnsMode'])) {
      normalized['dnsMode'] = null;
    }
    for (final key in ['sourcePort', 'destinationPort']) {
      final value = normalized[key];
      if (value is num) normalized[key] = value.toString();
    }
    return _$MetadataFromJson(normalized);
  }
}

@Freezed(fromJson: true, toJson: true)
abstract class TrackerInfo with _$TrackerInfo {
  const factory TrackerInfo({
    required String id,
    @Default(0) int upload,
    @Default(0) int download,
    required DateTime start,
    required Metadata metadata,
    required List<String> chains,
    required String rule,
    required String rulePayload,
    int? downloadSpeed,
    int? uploadSpeed,
  }) = _TrackerInfo;

  factory TrackerInfo.fromJson(Map<String, Object?> json) {
    final normalized = Map<String, Object?>.from(json);
    final start = json['start'];
    normalized['start'] = start is String && DateTime.tryParse(start) != null
        ? start
        : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toIso8601String();
    normalized['metadata'] = json['metadata'] ?? <String, Object?>{};
    normalized['chains'] = json['chains'] ?? <String>[];
    normalized['rule'] = json['rule'] ?? '';
    normalized['rulePayload'] = json['rulePayload'] ?? '';
    return _$TrackerInfoFromJson(normalized);
  }
}

extension TrackerInfoExt on TrackerInfo {
  bool get hasKnownStart => start.millisecondsSinceEpoch != 0;

  String get desc {
    var text = '${metadata.network}://';
    final ips = [
      metadata.host,
      metadata.destinationIP,
    ].where((ip) => ip.isNotEmpty);
    text += ips.join('/');
    text += ':${metadata.destinationPort}';
    return text;
  }

  String get progressText {
    final process = metadata.process;
    final uid = metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }
}

String _logDateTime(dynamic _) {
  return DateTime.now().showFull;
}

final _logModulePattern = RegExp(
  r'^\[([a-zA-Z][a-zA-Z0-9_-]{0,15}(?: [a-zA-Z0-9_-]{1,15})?)\]',
);

// String _logId(_) {
//   return utils.id;
// }

@freezed
abstract class Log with _$Log {
  const factory Log({
    // @JsonKey(fromJson: _logId) required String id,
    @JsonKey(name: 'LogLevel') @Default(LogLevel.error) LogLevel logLevel,
    @JsonKey(name: 'Payload') @Default('') String payload,
    @JsonKey(fromJson: _logDateTime) required String dateTime,
  }) = _Log;

  factory Log.app(String payload) {
    return Log(
      logLevel: LogLevel.info,
      payload: payload.startsWith('[APP]') ? payload : '[APP] $payload',
      dateTime: _logDateTime(null),
      // id: _logId(null),
    );
  }

  factory Log.fromJson(Map<String, Object?> json) => _$LogFromJson(json);
}

extension LogCategory on Log {
  String get message {
    final prefix = _logModulePattern.firstMatch(payload);
    return prefix == null ? payload : payload.substring(prefix.end).trimLeft();
  }

  String get category {
    final module = _logModulePattern
        .firstMatch(payload)
        ?.group(1)
        ?.toUpperCase();
    return switch (module) {
      'DNS SERVER' => 'DNS',
      'METADATA PREHANDLE' => 'METADATA',
      _ => module ?? 'CORE',
    };
  }
}

@freezed
abstract class LogsState with _$LogsState {
  const factory LogsState({
    @Default([]) List<Log> logs,
    @Default([]) List<String> keywords,
    @Default('') String query,
    @Default(false) bool autoScrollToEnd,
  }) = _LogsState;
}

extension LogsStateExt on LogsState {
  List<Log> get list {
    final lowQuery = query.toLowerCase();
    return logs.where((log) {
      final logLevelName = log.logLevel.name;
      return {logLevelName}.containsAll(keywords) &&
          ((log.payload.toLowerCase().contains(lowQuery)) ||
              logLevelName.contains(lowQuery));
    }).toList();
  }
}

@freezed
abstract class TrackerInfosState with _$TrackerInfosState {
  const factory TrackerInfosState({
    @Default([]) List<TrackerInfo> trackerInfos,
    @Default([]) List<String> keywords,
    @Default('') String query,
    @Default(false) bool autoScrollToEnd,
  }) = _TrackerInfosState;
}

extension TrackerInfosStateExt on TrackerInfosState {
  List<TrackerInfo> get list {
    final lowerQuery = query.toLowerCase().trim();
    final lowQuery = query.toLowerCase();
    return trackerInfos.where((trackerInfo) {
      final chains = trackerInfo.chains;
      final process = trackerInfo.metadata.process;
      final networkText = trackerInfo.metadata.network.toLowerCase();
      final hostText = trackerInfo.metadata.host.toLowerCase();
      final destinationIPText = trackerInfo.metadata.destinationIP
          .toLowerCase();
      final processText = trackerInfo.metadata.process.toLowerCase();
      final chainsText = chains.join('').toLowerCase();
      return {...chains, process}.containsAll(keywords) &&
          (networkText.contains(lowerQuery) ||
              hostText.contains(lowerQuery) ||
              destinationIPText.contains(lowQuery) ||
              processText.contains(lowerQuery) ||
              chainsText.contains(lowerQuery));
    }).toList();
  }
}

const defaultDavFileName = 'backup.zip';

@freezed
abstract class DAV with _$DAV {
  const factory DAV({
    required String uri,
    required String user,
    required String password,
    @Default(defaultDavFileName) String fileName,
    @JsonKey(includeIfNull: false) String? credentialRef,
  }) = _DAV;

  factory DAV.fromJson(Map<String, Object?> json) => _$DAVFromJson(json);
}

@freezed
abstract class FileInfo with _$FileInfo {
  const factory FileInfo({required int size, required DateTime lastModified}) =
      _FileInfo;
}

extension FileInfoExt on FileInfo {
  String get desc =>
      '${TrafficValue(value: size).show}  ·  ${lastModified.lastUpdateTimeDesc}';
}

@freezed
abstract class VersionInfo with _$VersionInfo {
  const factory VersionInfo({
    @Default('') String clashName,
    @Default('') String version,
  }) = _VersionInfo;

  factory VersionInfo.fromJson(Map<String, Object?> json) =>
      _$VersionInfoFromJson(json);
}

class Traffic {
  int id;
  TrafficValue up;
  TrafficValue down;

  Traffic({int? up, int? down})
    : id = DateTime.now().millisecondsSinceEpoch,
      up = TrafficValue(value: up),
      down = TrafficValue(value: down);

  num get speed => up.value + down.value;

  factory Traffic.fromMap(Map<String, dynamic> map) {
    return Traffic(up: map['up'], down: map['down']);
  }

  String toSpeedText() {
    return '↑ $up/s   ↓ $down/s';
  }

  @override
  String toString() {
    return '$up↑ $down↓';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Traffic &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          up == other.up &&
          down == other.down;

  @override
  int get hashCode => id.hashCode ^ up.hashCode ^ down.hashCode;
}

@immutable
class TrafficValueShow {
  final double value;
  final TrafficUnit unit;

  const TrafficValueShow({required this.value, required this.unit});
}

@freezed
abstract class Proxy with _$Proxy {
  const factory Proxy({
    required String name,
    required String type,
    String? now,
  }) = _Proxy;

  factory Proxy.fromJson(Map<String, Object?> json) => _$ProxyFromJson(json);
}

@freezed
abstract class Group with _$Group {
  const factory Group({
    required GroupType type,
    @Default([]) List<Proxy> all,
    String? now,
    String? fixed,
    bool? hidden,
    String? testUrl,
    @Default('') String icon,
    required String name,
  }) = _Group;

  factory Group.fromJson(Map<String, Object?> json) => _$GroupFromJson(json);
}

extension GroupsExt on List<Group> {
  Group? getGroup(String groupName) {
    final index = indexWhere((element) => element.name == groupName);
    return index != -1 ? this[index] : null;
  }
}

extension GroupExt on Group {
  String get realNow => now ?? '';

  String getCurrentSelectedName(String proxyName) {
    if (type.isComputedSelected) {
      return realNow.isNotEmpty ? realNow : proxyName;
    }
    return proxyName.isNotEmpty ? proxyName : realNow;
  }
}

@immutable
class TrafficValue {
  final int _value;

  const TrafficValue({int? value}) : _value = value ?? 0;

  int get value => _value;

  String get show => '$showValue $showUnit';

  String get shortShow =>
      '${localizedDecimal(trafficValueShow.value, decimals: 1)} $showUnit';

  String get showValue => localizedDecimal(trafficValueShow.value, decimals: 2);

  String get showUnit => trafficValueShow.unit.name;

  TrafficValueShow get trafficValueShow {
    if (_value > pow(1024, 4)) {
      return TrafficValueShow(
        value: _value / pow(1024, 4),
        unit: TrafficUnit.TB,
      );
    }
    if (_value > pow(1024, 3)) {
      return TrafficValueShow(
        value: _value / pow(1024, 3),
        unit: TrafficUnit.GB,
      );
    }
    if (_value > pow(1024, 2)) {
      return TrafficValueShow(
        value: _value / pow(1024, 2),
        unit: TrafficUnit.MB,
      );
    }
    if (_value > pow(1024, 1)) {
      return TrafficValueShow(
        value: _value / pow(1024, 1),
        unit: TrafficUnit.KB,
      );
    }
    return TrafficValueShow(value: _value.toDouble(), unit: TrafficUnit.B);
  }

  @override
  String toString() {
    return '$showValue$showUnit';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrafficValue &&
          runtimeType == other.runtimeType &&
          _value == other._value;

  @override
  int get hashCode => _value.hashCode;
}

@freezed
abstract class ColorSchemes with _$ColorSchemes {
  const factory ColorSchemes({
    ColorScheme? lightColorScheme,
    ColorScheme? darkColorScheme,
  }) = _ColorSchemes;
}

extension ColorSchemesExt on ColorSchemes {
  ColorScheme getColorSchemeForBrightness(
    Brightness brightness,
    DynamicSchemeVariant schemeVariant,
  ) {
    if (brightness == Brightness.dark) {
      return darkColorScheme != null
          ? ColorScheme.fromSeed(
              seedColor: darkColorScheme!.primary,
              brightness: Brightness.dark,
              dynamicSchemeVariant: schemeVariant,
            )
          : ColorScheme.fromSeed(
              seedColor: Color(defaultPrimaryColor),
              brightness: Brightness.dark,
              dynamicSchemeVariant: schemeVariant,
            );
    }
    return lightColorScheme != null
        ? ColorScheme.fromSeed(
            seedColor: lightColorScheme!.primary,
            dynamicSchemeVariant: schemeVariant,
          )
        : ColorScheme.fromSeed(
            seedColor: Color(defaultPrimaryColor),
            dynamicSchemeVariant: schemeVariant,
          );
  }
}

class IpInfo {
  final String ip;
  final String countryCode;
  final String? country;
  final String? province;
  final String? city;
  final String? isp;
  final String? asn;
  final String? asName;
  final String? asDomain;
  final String? continent;
  final String? continentCode;
  final String? timezone;
  final int? utcOffsetMinutes;

  /// Elapsed milliseconds for the successful public-IP probe that produced
  /// this record. Kept separate from proxy-node latency.
  final int? probeDurationMs;
  final DateTime? observedAt;
  final String? source;

  const IpInfo({
    required this.ip,
    required this.countryCode,
    this.country,
    this.province,
    this.city,
    this.isp,
    this.asn,
    this.asName,
    this.asDomain,
    this.continent,
    this.continentCode,
    this.timezone,
    this.utcOffsetMinutes,
    this.probeDurationMs,
    this.observedAt,
    this.source,
  });

  String? get flagCountryCode =>
      geoCountryCode(countryCode) ?? geoCountryCode(country);

  IpInfo withCountryCodeFrom(IpInfo? fallback) {
    if (fallback == null ||
        ip.isEmpty ||
        ip != fallback.ip ||
        flagCountryCode != null) {
      return this;
    }
    final code = fallback.flagCountryCode;
    return code == null ? this : copyWith(countryCode: code);
  }

  static IpInfo fromJson(Map<String, dynamic> json) {
    final zone =
        json['timezone'] ??
        json['time_zone'] ??
        (json['location'] is Map ? json['location']['timezone'] : null);
    final id = zone is String
        ? zone
        : zone is Map
        ? zone['id']?.toString()
        : null;
    final rawOffset =
        json['utc_offset'] ??
        (zone is Map ? zone['utc'] ?? zone['offset'] : null);
    int? offset;
    if (json['utcOffsetMinutes'] is num) {
      offset = (json['utcOffsetMinutes'] as num).toInt();
    } else if (rawOffset is String) {
      final match = RegExp(
        r'^(?:UTC)?([+-])(\d{2}):?(\d{2})$',
      ).firstMatch(rawOffset);
      if (match != null) {
        final hours = int.parse(match[2]!);
        final minutes = int.parse(match[3]!);
        if (hours <= 14 && minutes < 60 && (hours < 14 || minutes == 0)) {
          offset = (hours * 60 + minutes) * (match[1] == '-' ? -1 : 1);
        }
      }
    }
    if (offset != null && offset.abs() > 14 * 60) offset = null;
    final probeDurationMs = (json['probeDurationMs'] as num?)?.toInt();
    return _fromJson(json).copyWith(
      timezone: id?.trim().isNotEmpty == true ? id!.trim() : null,
      utcOffsetMinutes: offset,
      probeDurationMs: probeDurationMs,
    );
  }

  static IpInfo _fromJson(Map<String, dynamic> json) {
    if (json['ret'] == 'ok' && json['data'] is Map) {
      final data = json['data'] as Map;
      final ip = data['ip']?.toString() ?? '';
      final loc = data['location'];
      if (loc is List && ip.isNotEmpty) {
        final locList = loc.map((e) => e?.toString() ?? '').toList();
        final country = locList.isNotEmpty && locList[0].isNotEmpty
            ? locList[0]
            : null;
        final countryCode =
            geoCountryCode(
              (data['country_code'] ?? data['countryCode'])?.toString(),
            ) ??
            (locList.length > 11 ? geoCountryCode(locList[11]) : null) ??
            geoCountryCode(country) ??
            '';
        final province = locList.length > 1 && locList[1].isNotEmpty
            ? locList[1]
            : null;
        final city = locList.length > 2 && locList[2].isNotEmpty
            ? locList[2]
            : null;
        final last = locList.length > 4 && locList[4].isNotEmpty
            ? locList[4]
            : (locList.length > 3 && locList[3].isNotEmpty ? locList[3] : null);

        String? isp;
        String? asName;
        String? asDomain;
        if (last != null && last.isNotEmpty) {
          if (last.contains('.')) {
            asDomain = last;
            asName = last;
          } else {
            isp = last;
            asName = last;
          }
        }

        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
          isp: isp,
          asName: asName,
          asDomain: asDomain,
        );
      }
    }

    final ip = json['ip']?.toString() ?? '';
    if (json['location'] is Map) {
      final loc = json['location'] as Map;
      final countryCode =
          (loc['country_code'] ?? loc['countryCode'])?.toString() ?? '';
      final country = (loc['country_name'] ?? loc['country'])?.toString();
      final province = loc['province']?.toString();
      final city = loc['city']?.toString();
      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
        );
      }
    }

    if (json['query'] != null ||
        json['countryCode'] != null ||
        json['status'] != null) {
      if (json['status'] != null && json['status'] != 'success') {
        throw FormatException(
          'ip-api.com status not success: ${json['message']}',
        );
      }
      final ip = (json['query'] ?? json['ip'])?.toString() ?? '';
      final countryCode =
          (json['countryCode'] ?? json['country_code'])?.toString() ?? '';
      final country = json['country']?.toString();
      final province =
          (json['regionName'] ?? json['region'] ?? json['province'])
              ?.toString();
      final city = json['city']?.toString();
      final isp = json['isp']?.toString();
      final org = (json['org'] ?? json['asOrganization'])?.toString();
      final asName = org?.isNotEmpty == true
          ? org
          : (json['as_name']?.toString());

      final rawAs = (json['as'] ?? json['asn'])?.toString() ?? '';
      final asnMatch = RegExp(
        r'^(AS\d+)',
        caseSensitive: false,
      ).firstMatch(rawAs.trim());
      final asn = asnMatch != null
          ? asnMatch.group(1)!.toUpperCase()
          : (RegExp(r'^\d+$').hasMatch(rawAs.trim())
                ? 'AS${rawAs.trim()}'
                : (rawAs.isNotEmpty ? rawAs.trim().split(' ').first : null));

      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: countryCode,
          country: country,
          province: province,
          city: city,
          isp: isp,
          asName: asName,
          asn: asn,
        );
      }
    }

    if (json['country_code'] != null && json['country_code3'] != null) {
      final ip = json['ip']?.toString() ?? '';
      final org =
          json['organization_name']?.toString() ??
          json['organization']?.toString();
      final rawAsn = json['asn']?.toString() ?? '';
      final asn = rawAsn.isNotEmpty
          ? (rawAsn.toUpperCase().startsWith('AS')
                ? rawAsn.toUpperCase()
                : 'AS$rawAsn')
          : null;
      if (ip.isNotEmpty) {
        return IpInfo(
          ip: ip,
          countryCode: json['country_code']?.toString() ?? '',
          country: json['country']?.toString(),
          province: json['region']?.toString(),
          city: json['city']?.toString(),
          isp: org,
          asName: org,
          asn: asn,
          continentCode: json['continent_code']?.toString(),
        );
      }
    }

    final countryCode =
        (json['country_code'] ?? json['country'])?.toString() ?? '';
    final country = json['country']?.toString();
    final asn = json['asn']?.toString();
    final asName = json['as_name']?.toString();
    final asDomain = json['as_domain']?.toString();
    final continent = json['continent']?.toString();
    final continentCode = json['continent_code']?.toString();
    if (ip.isNotEmpty) {
      return IpInfo(
        ip: ip,
        countryCode: countryCode,
        country: country,
        asn: asn,
        asName: asName,
        asDomain: asDomain,
        continent: continent,
        continentCode: continentCode,
      );
    }
    throw const FormatException('invalid ip json format');
  }

  static IpInfo fromCloudflareTrace(String traceText) {
    final lines = traceText.split('\n');
    String? ip;
    String? countryCode;

    for (final line in lines) {
      final parts = line.split('=');
      if (parts.length == 2) {
        final key = parts[0].trim();
        final value = parts[1].trim();

        if (key == 'ip') {
          ip = value;
        } else if (key == 'loc') {
          countryCode = value;
        }
      }
    }

    if (ip != null && countryCode != null) {
      return IpInfo(ip: ip, countryCode: countryCode);
    }

    throw const FormatException('invalid cloudflare trace format');
  }

  static bool _hasNonAscii(String? str) {
    if (str == null || str.isEmpty) return false;
    return str.codeUnits.any((c) => c > 127);
  }

  IpInfo merge(IpInfo other, {bool otherIsAuthoritative = false}) {
    final isOtherPrimary =
        otherIsAuthoritative ||
        ((asn == null || asn!.isEmpty) &&
            (other.asn != null && other.asn!.isNotEmpty));

    final primary = isOtherPrimary ? other : this;
    final secondary = isOtherPrimary ? this : other;

    final mergedIp = primary.ip.isNotEmpty ? primary.ip : secondary.ip;
    final bool isSameIp =
        primary.ip.isEmpty ||
        secondary.ip.isEmpty ||
        primary.ip == secondary.ip;

    final primaryCc = primary.countryCode.trim().toUpperCase();
    final secondaryCc = secondary.countryCode.trim().toUpperCase();

    final bool isSameCountry =
        isSameIp &&
        (primaryCc.isEmpty || secondaryCc.isEmpty || primaryCc == secondaryCc);

    final mergedCountryCode = primaryCc.isNotEmpty ? primaryCc : secondaryCc;

    final mergedCountry = () {
      if (isSameCountry) {
        if (_hasNonAscii(primary.country)) return primary.country;
        if (_hasNonAscii(secondary.country)) return secondary.country;
        return (primary.country?.isNotEmpty == true)
            ? primary.country
            : secondary.country;
      }
      return (primary.country?.isNotEmpty == true)
          ? primary.country
          : secondary.country;
    }();

    final mergedProvince = primary.province?.isNotEmpty == true
        ? primary.province
        : (isSameCountry ? secondary.province : null);

    final mergedCity = primary.city?.isNotEmpty == true
        ? primary.city
        : (isSameCountry ? secondary.city : null);

    final mergedAsn = primary.asn?.isNotEmpty == true
        ? primary.asn
        : secondary.asn;
    final mergedAsName = primary.asName?.isNotEmpty == true
        ? primary.asName
        : secondary.asName;
    final mergedAsDomain = primary.asDomain?.isNotEmpty == true
        ? primary.asDomain
        : secondary.asDomain;
    final mergedIsp = primary.isp?.isNotEmpty == true
        ? primary.isp
        : secondary.isp;
    final mergedContinent = primary.continent?.isNotEmpty == true
        ? primary.continent
        : secondary.continent;
    final mergedContinentCode = primary.continentCode?.isNotEmpty == true
        ? primary.continentCode
        : secondary.continentCode;

    return IpInfo(
      ip: mergedIp,
      countryCode: mergedCountryCode,
      country: mergedCountry,
      province: mergedProvince,
      city: mergedCity,
      isp: mergedIsp,
      asn: mergedAsn,
      asName: mergedAsName,
      asDomain: mergedAsDomain,
      continent: mergedContinent,
      continentCode: mergedContinentCode,
      timezone: primary.timezone ?? (isSameIp ? secondary.timezone : null),
      utcOffsetMinutes:
          primary.utcOffsetMinutes ??
          (isSameIp ? secondary.utcOffsetMinutes : null),
      probeDurationMs:
          primary.probeDurationMs ??
          (isSameIp ? secondary.probeDurationMs : null),
      observedAt: primary.observedAt,
      source: primary.source,
    );
  }

  IpInfo copyWith({
    String? ip,
    String? countryCode,
    String? country,
    String? province,
    String? city,
    String? isp,
    String? asn,
    String? asName,
    String? asDomain,
    String? continent,
    String? continentCode,
    String? timezone,
    int? utcOffsetMinutes,
    int? probeDurationMs,
    DateTime? observedAt,
    String? source,
  }) {
    return IpInfo(
      ip: ip ?? this.ip,
      countryCode: countryCode ?? this.countryCode,
      country: country ?? this.country,
      province: province ?? this.province,
      city: city ?? this.city,
      isp: isp ?? this.isp,
      asn: asn ?? this.asn,
      asName: asName ?? this.asName,
      asDomain: asDomain ?? this.asDomain,
      continent: continent ?? this.continent,
      continentCode: continentCode ?? this.continentCode,
      timezone: timezone ?? this.timezone,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      probeDurationMs: probeDurationMs ?? this.probeDurationMs,
      observedAt: observedAt ?? this.observedAt,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ip': ip,
      'countryCode': countryCode,
      if (country != null) 'country': country,
      if (province != null) 'regionName': province,
      if (city != null) 'city': city,
      if (isp != null) 'isp': isp,
      if (asName != null) 'org': asName,
      if (asn != null) 'as': asn,
      if (asDomain != null) 'as_domain': asDomain,
      if (continent != null) 'continent': continent,
      if (continentCode != null) 'continent_code': continentCode,
      if (timezone != null) 'timezone': timezone,
      if (utcOffsetMinutes != null) 'utcOffsetMinutes': utcOffsetMinutes,
      if (probeDurationMs != null) 'probeDurationMs': probeDurationMs,
    };
  }

  @override
  String toString() {
    return 'IpInfo{ip: $ip, countryCode: $countryCode, country: $country, province: $province, city: $city, isp: $isp, asn: $asn, asName: $asName}';
  }
}

@freezed
abstract class HotKeyAction with _$HotKeyAction {
  const factory HotKeyAction({
    required HotAction action,
    int? key,
    @Default({}) Set<KeyboardModifier> modifiers,
  }) = _HotKeyAction;

  factory HotKeyAction.fromJson(Map<String, Object?> json) =>
      _$HotKeyActionFromJson(json);
}

typedef Validator = String? Function(String? value);

@freezed
abstract class Field with _$Field {
  const factory Field({
    required String label,
    required String value,
    Validator? validator,
  }) = _Field;
}

enum PopupMenuItemType { primary, danger }

class PopupMenuItemData {
  const PopupMenuItemData({
    this.icon,
    this.section,
    this.type = PopupMenuItemType.primary,
    required this.label,
    required this.onPressed,
  });

  final String? section;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PopupMenuItemType type;
}

@freezed
abstract class TextPainterParams with _$TextPainterParams {
  const factory TextPainterParams({
    required String? text,
    required double? fontSize,
    required double textScaleFactor,
    @Default(double.infinity) double maxWidth,
    int? maxLines,
  }) = _TextPainterParams;

  factory TextPainterParams.fromJson(Map<String, Object?> json) =>
      _$TextPainterParamsFromJson(json);
}

class CloseWindowIntent extends Intent {
  const CloseWindowIntent();
}

@freezed
abstract class Result<T> with _$Result<T> {
  const factory Result({
    required T? data,
    required ResultType type,
    required String message,
    @Default(false) bool needRestart,
  }) = _Result;

  factory Result.success(T data, {bool needRestart = false}) => Result(
    data: data,
    type: ResultType.success,
    message: '',
    needRestart: needRestart,
  );

  factory Result.error(String message) =>
      Result(data: null, type: ResultType.error, message: message);
}

extension ResultExt on Result {
  bool get isError => type == ResultType.error;

  bool get isSuccess => type == ResultType.success;
}

@freezed
abstract class Script with _$Script {
  const factory Script({
    required String id,
    required String label,
    @Default('') String content,
    String? url,
    @JsonKey(name: 'custom-options') Map<String, bool>? customOptions,
    String? digest,
    @Default(false) bool compatible,
    bool? volatile,
  }) = _Script;

  factory Script.create({required String label, String? url}) {
    return Script(id: utils.uuidV4, label: label, url: url);
  }

  factory Script.fromJson(Map<String, Object?> json) => _$ScriptFromJson(json);
}

/// P1 ② — a script that reads the clock or randomness cannot be cached: its
/// output differs between runs, so reusing a stored config would silently go
/// stale. Detected when the content is stored and kept next to it.
final volatileScriptPattern = RegExp(r'\bDate\b|Math\s*\.\s*random');

extension ScriptExt on Script {
  /// Whether the script opts into Fluxora-only extensions. The marker used to
  /// be scanned out of the content text; it is now persisted at store time.
  bool get isCompatibleWithFluxora => compatible;

  Future<Script> refreshCompatibility() async {
    if (compatible) return this;
    try {
      if (_declaresCustomOptions(await readContent())) {
        return copyWith(compatible: true);
      }
    } on FileSystemException {
      // The next execution reports a missing or unreadable script.
    }
    return this;
  }

  /// Content lives in a side file once stored. Inline content — legacy configs
  /// that have not been migrated yet — still takes precedence.
  Future<String> readContent() async {
    if (content.isNotEmpty) return content;
    final file = File(await appPath.getScriptPath(id));
    if (!await file.exists()) return '';
    return file.readAsString();
  }

  /// Atomic store: write a temp file next to the target, then rename, so a
  /// crash mid-write can never leave a half-written script behind. The config
  /// only keeps the digest afterwards.
  Future<Script> writeContent(String value) async {
    await writeTextAtomically(File(await appPath.getScriptPath(id)), value);
    return copyWith(
      content: '',
      digest: value.toMd5(),
      compatible: _declaresCustomOptions(value),
      volatile: volatileScriptPattern.hasMatch(value),
    );
  }

  Future<void> deleteContent() async {
    final file = File(await appPath.getScriptPath(id));
    if (await file.exists()) {
      await file.delete();
    }
  }

  bool _declaresCustomOptions(String value) {
    return value.contains('Compatible_With_Fluxora') ||
        value.contains('Compatible_With_Bettbox') ||
        RegExp(r'\bruleOptionsEnable\s*(?:=|:)').hasMatch(value);
  }
}
