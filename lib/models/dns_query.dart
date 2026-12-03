import 'dart:io';

import 'package:punycode_converter/punycode_converter.dart';

enum DnsRecordType {
  a('A', 1),
  aaaa('AAAA', 28),
  cname('CNAME', 5),
  mx('MX', 15),
  txt('TXT', 16),
  ns('NS', 2),
  https('HTTPS', 65),
  srv('SRV', 33),
  soa('SOA', 6);

  const DnsRecordType(this.label, this.code);

  final String label;
  final int code;
}

enum DnsQuerySource { core, system, custom }

String normalizeDnsQueryServer(String input) {
  var server = input.trim();
  if (server.isEmpty ||
      server.length > 2048 ||
      RegExp(r'\s').hasMatch(server)) {
    throw const FormatException('Invalid DNS server');
  }
  if (InternetAddress.tryParse(server)?.type == InternetAddressType.IPv6) {
    server = '[$server]';
  }
  // Uri normalizes port 0 away for schemes without a registered default.
  final authority = server.split('://').last.split('/').first;
  if (RegExp(r':0+$').hasMatch(authority)) {
    throw const FormatException('Invalid DNS server port');
  }
  final uri = Uri.tryParse(server.contains('://') ? server : 'udp://$server');
  if (uri == null ||
      uri.host.isEmpty ||
      uri.authority.contains('@') ||
      uri.hasQuery ||
      uri.hasFragment ||
      !const ['udp', 'tcp', 'tls', 'https', 'quic'].contains(uri.scheme) ||
      (uri.scheme != 'https' && uri.path.isNotEmpty) ||
      (uri.hasPort && (uri.port < 1 || uri.port > 65535))) {
    throw const FormatException('Invalid DNS server');
  }
  return uri.toString();
}

/// Returns an ASCII DNS question name; a single trailing root dot is retained.
/// URLs, IP literals, control characters and invalid/oversized labels are not
/// questions accepted by this domain lookup UI. Underscores support TXT owners
/// such as `_dmarc` and `selector._domainkey`.
String normalizeDnsQueryName(String input) {
  if (input.length > 1024 || RegExp(r'[\x00-\x1f\x7f]').hasMatch(input)) {
    throw const FormatException('Invalid DNS name');
  }
  var name = input.trim().toLowerCase().replaceAll(
    RegExp('[\u3002\uff0e\uff61]'),
    '.',
  );
  final absolute = name.endsWith('.');
  if (absolute) name = name.substring(0, name.length - 1);
  if (name.isEmpty ||
      InternetAddress.tryParse(name) != null ||
      RegExp(r'[\s/:\\@?#%\[\]]').hasMatch(name) ||
      RegExp(
        '[\u200b-\u200f\u202a-\u202e\u2060-\u206f\ufeff]',
      ).hasMatch(name)) {
    throw const FormatException('Invalid DNS name');
  }
  try {
    final unicodeLabel = RegExp(
      r'^[\p{L}\p{N}_][\p{L}\p{N}\p{M}_-]*$',
      unicode: true,
    );
    name = name
        .split('.')
        .map((label) {
          if (!unicodeLabel.hasMatch(label)) {
            throw const FormatException('Invalid DNS label');
          }
          if (label.startsWith('xn--')) {
            final decoded = Punycode.decode(label.substring(4));
            if (!unicodeLabel.hasMatch(decoded) ||
                decoded.runes.every((rune) => rune < 128) ||
                'xn--${Punycode.encode(decoded)}' != label) {
              throw const FormatException('Invalid DNS A-label');
            }
          }
          // The package's domain helper rejects valid digit-leading, single-letter
          // and underscore DNS labels. Reuse its codec with DNS-owner validation.
          return label.runes.any((rune) => rune >= 128)
              ? 'xn--${Punycode.encode(label)}'
              : label;
        })
        .join('.');
  } catch (_) {
    throw const FormatException('Invalid internationalized DNS name');
  }
  final labelPattern = RegExp(r'^[a-z0-9_](?:[a-z0-9_-]*[a-z0-9_])?$');
  if (name.length > 253 ||
      name
          .split('.')
          .any((label) => label.length > 63 || !labelPattern.hasMatch(label))) {
    throw const FormatException('Invalid DNS name');
  }
  return absolute ? '$name.' : name;
}

bool isDnsQueryName(String name) {
  try {
    normalizeDnsQueryName(name);
    return true;
  } on FormatException {
    return false;
  }
}

String dnsRecordTypeLabel(int? type) => switch (type) {
  1 => 'A',
  2 => 'NS',
  5 => 'CNAME',
  6 => 'SOA',
  12 => 'PTR',
  15 => 'MX',
  16 => 'TXT',
  28 => 'AAAA',
  33 => 'SRV',
  41 => 'OPT',
  64 => 'SVCB',
  65 => 'HTTPS',
  null => '—',
  _ => 'TYPE$type',
};

class DnsResourceRecord {
  const DnsResourceRecord({this.name, this.type, this.ttl, this.data});

  final String? name;
  final int? type;
  final int? ttl;
  final String? data;

  factory DnsResourceRecord.fromJson(Map<dynamic, dynamic> json) {
    final name = json['name'];
    final type = json['type'];
    final ttl = json['TTL'];
    final data = json['data'];
    if ((name != null && name is! String) ||
        (type != null && (type is! int || type < 0 || type > 65535)) ||
        (ttl != null && (ttl is! int || ttl < 0 || ttl > 4294967295)) ||
        (data != null && data is! String)) {
      throw const FormatException('Invalid DNS resource record');
    }
    return DnsResourceRecord(name: name, type: type, ttl: ttl, data: data);
  }

  String get copyText =>
      '${name ?? "—"}\t${ttl ?? "—"}\t${dnsRecordTypeLabel(type)}\t${data ?? "—"}';
}

/// One user-triggered lookup, never a passive DNS event. OS address resolution
/// has no wire response code or TTL, so those values remain unknown.
class DnsQueryResult {
  const DnsQueryResult({
    required this.name,
    required this.type,
    required this.rcode,
    this.answers = const [],
    this.authority = const [],
    this.additional = const [],
    this.truncated = false,
    this.source = DnsQuerySource.core,
    this.durationMs,
  });

  final String name;
  final DnsRecordType type;
  final int? rcode;
  final List<DnsResourceRecord> answers;
  final List<DnsResourceRecord> authority;
  final List<DnsResourceRecord> additional;
  final bool truncated;
  final DnsQuerySource source;
  final double? durationMs;

  bool get successful => rcode == 0 || (rcode == null && answers.isNotEmpty);

  String get status => switch (rcode) {
    0 => 'NOERROR',
    1 => 'FORMERR',
    2 => 'SERVFAIL',
    3 => 'NXDOMAIN',
    4 => 'NOTIMP',
    5 => 'REFUSED',
    null => 'UNKNOWN',
    _ => 'RCODE $rcode',
  };

  factory DnsQueryResult.fromJson(
    Object? raw, {
    required String name,
    required DnsRecordType type,
    DnsQuerySource source = DnsQuerySource.core,
  }) {
    if (raw is! Map || raw['Status'] is! int) {
      throw const FormatException('Missing DNS response status');
    }
    final rcode = raw['Status'] as int;
    final duration = raw['DurationMs'];
    if ((raw['Source'] != null && raw['Source'] != source.name) ||
        (duration != null &&
            (duration is! num || !duration.isFinite || duration < 0))) {
      throw const FormatException('Invalid DNS response metadata');
    }
    if (rcode < 0 || rcode > 4095) {
      throw const FormatException('Invalid DNS response status');
    }
    final question = raw['Question'];
    if (question != null) {
      if (question is! List || question.length != 1 || question.first is! Map) {
        throw const FormatException('Invalid DNS response question');
      }
      final first = question.first as Map;
      final questionName = first['Name'] ?? first['name'];
      final questionType = first['Qtype'] ?? first['type'];
      if (questionName is! String ||
          questionName.toLowerCase().replaceFirst(RegExp(r'\.$'), '') !=
              name.toLowerCase().replaceFirst(RegExp(r'\.$'), '') ||
          questionType != type.code) {
        throw const FormatException('Mismatched DNS response question');
      }
    }
    List<DnsResourceRecord> records(String key) {
      final values = raw[key];
      if (values == null) return const [];
      if (values is! List || values.length > 4096) {
        throw const FormatException('Invalid DNS response records');
      }
      return List.unmodifiable(
        values.map((value) {
          if (value is! Map) throw const FormatException('Invalid DNS record');
          return DnsResourceRecord.fromJson(value);
        }),
      );
    }

    return DnsQueryResult(
      name: name,
      type: type,
      rcode: rcode,
      answers: records('Answer'),
      authority: records('Authority'),
      additional: records('Additional'),
      truncated: raw['TC'] == true,
      source: source,
      durationMs: (duration as num?)?.toDouble(),
    );
  }

  String get copyText {
    final lines = <String>['$name ${type.label}', 'Status: $status'];
    lines.add('Source: ${source.name}');
    if (durationMs != null) {
      lines.add('Duration: ${durationMs!.toStringAsFixed(1)} ms');
    }
    for (final section in [
      ('Answer', answers),
      ('Authority', authority),
      ('Additional', additional),
    ]) {
      if (section.$2.isEmpty) continue;
      lines.add('[${section.$1}]');
      lines.addAll(section.$2.map((record) => record.copyText));
    }
    if (truncated) lines.add('TC: true');
    return lines.join('\n');
  }
}

enum DnsQueryFailure {
  invalidName,
  invalidServer,
  unsupportedType,
  coreNotReady,
  controllerUnavailable,
  dnsDisabled,
  unauthorized,
  forbidden,
  timeout,
  cancelled,
  unsupported,
  network,
  invalidResponse,
  serverError,
  systemLookup,
}

class DnsQueryException implements Exception {
  const DnsQueryException(this.failure, {this.httpStatus});

  final DnsQueryFailure failure;
  final int? httpStatus;

  @override
  String toString() => 'DnsQueryException(${failure.name}, $httpStatus)';
}

class DnsQueryEvent {
  const DnsQueryEvent({
    required this.id,
    required this.time,
    required this.name,
    required this.type,
    required this.mode,
    required this.durationMs,
    required this.rcode,
    required this.answers,
    required this.addresses,
    this.cacheHit,
    this.failure,
  });
  final int id;
  final DateTime time;
  final String name;
  final int type;
  final String mode;
  final double durationMs;
  final int rcode;
  final int answers;
  final List<String> addresses;
  final bool? cacheHit;
  final String? failure;
  bool get failed => failure != null || rcode != 0;
  String get status =>
      failure ??
      DnsQueryResult(name: name, type: DnsRecordType.a, rcode: rcode).status;

  factory DnsQueryEvent.fromJson(Object? raw) {
    if (raw is! Map ||
        raw['id'] is! int ||
        (raw['id'] as int) < 1 ||
        raw['time'] is! int ||
        (raw['time'] as int) < 0 ||
        (raw['time'] as int) > 8640000000000000 ||
        raw['name'] is! String ||
        (raw['name'] as String).length > 255 ||
        raw['type'] is! int ||
        (raw['type'] as int) < 0 ||
        (raw['type'] as int) > 65535 ||
        raw['mode'] is! String ||
        !['', 'raw', 'host', 'fakeip'].contains(raw['mode']) ||
        raw['durationMs'] is! num ||
        !(raw['durationMs'] as num).isFinite ||
        (raw['durationMs'] as num) < 0 ||
        raw['rcode'] is! int ||
        (raw['rcode'] as int) < 0 ||
        (raw['rcode'] as int) > 4095 ||
        raw['answers'] is! int ||
        (raw['answers'] as int) < 0 ||
        (raw['answers'] as int) > 65535 ||
        raw['addresses'] is! List ||
        (raw['addresses'] as List).length > 8 ||
        (raw['cacheHit'] != null && raw['cacheHit'] is! bool) ||
        ![
          null,
          'timeout',
          'cancelled',
          'resolver_error',
        ].contains(raw['failure'])) {
      throw const FormatException('Invalid DNS event');
    }
    final addresses = raw['addresses'] as List;
    if (addresses.any(
      (value) => value is! String || InternetAddress.tryParse(value) == null,
    )) {
      throw const FormatException('Invalid DNS event addresses');
    }
    return DnsQueryEvent(
      id: raw['id'],
      time: DateTime.fromMillisecondsSinceEpoch(raw['time']),
      name: raw['name'],
      type: raw['type'],
      mode: raw['mode'],
      durationMs: (raw['durationMs'] as num).toDouble(),
      rcode: raw['rcode'],
      answers: raw['answers'],
      addresses: List<String>.unmodifiable(addresses),
      cacheHit: raw['cacheHit'],
      failure: raw['failure'],
    );
  }
}

class DnsEventSnapshot {
  const DnsEventSnapshot({
    required this.enabled,
    required this.capacity,
    required this.events,
  });
  final bool enabled;
  final int capacity;
  final List<DnsQueryEvent> events;

  factory DnsEventSnapshot.fromJson(Object? raw) {
    if (raw is! Map ||
        raw['enabled'] is! bool ||
        raw['capacity'] is! int ||
        (raw['capacity'] as int) < 1 ||
        (raw['capacity'] as int) > 1000 ||
        raw['events'] is! List ||
        (raw['events'] as List).length > raw['capacity']) {
      throw const FormatException('Invalid DNS event snapshot');
    }
    return DnsEventSnapshot(
      enabled: raw['enabled'],
      capacity: raw['capacity'],
      events: List.unmodifiable(
        (raw['events'] as List).map(DnsQueryEvent.fromJson),
      ),
    );
  }
}
