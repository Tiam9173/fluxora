import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/connection_timezone.dart';
import 'package:fluxora/models/models.dart';

void main() {
  const instant = '2026-12-05T12:00:00Z';
  IpInfo info({String? timezone, int? offset, String country = 'US'}) => IpInfo(
    ip: '192.0.2.1',
    countryCode: country,
    timezone: timezone,
    utcOffsetMinutes: offset,
  );

  test('timezone comes from the API, never from country or abbreviation', () {
    expect(connectionExitTimezone(info(), DateTime.parse(instant)), isNull);
    expect(
      connectionExitTimezone(
        info(timezone: 'Unspecified/City'),
        DateTime.parse(instant),
      ),
      isNull,
    );
    expect(
      connectionExitTimezone(info(timezone: 'CST'), DateTime.parse(instant)),
      isNull,
    );
  });

  test('timezone data can be prewarmed before details are opened', () {
    ensureConnectionTimeZones();
    expect(
      connectionExitTimezone(
        info(timezone: 'America/New_York'),
        DateTime.parse('2026-07-01T12:00:00Z'),
      )?.offset,
      const Duration(hours: -4),
    );
  });

  test('IANA offsets use the same instant on both sides of DST', () {
    final ny = info(timezone: 'America/New_York', offset: 0);
    expect(
      connectionExitTimezone(
        ny,
        DateTime.parse('2026-03-08T06:59:00Z'),
      )?.offset,
      const Duration(hours: -5),
    );
    expect(
      connectionExitTimezone(
        ny,
        DateTime.parse('2026-03-08T07:01:00Z'),
      )?.offset,
      const Duration(hours: -4),
    );
    expect(
      connectionExitTimezone(
        ny,
        DateTime.parse('2026-11-01T06:01:00Z'),
      )?.offset,
      const Duration(hours: -5),
    );
  });

  test(
    'half hours, quarter hours and cross-date differences are preserved',
    () {
      final now = DateTime.parse(instant);
      expect(
        connectionExitTimezone(info(timezone: 'Asia/Kathmandu'), now)?.offset,
        const Duration(hours: 5, minutes: 45),
      );
      expect(
        connectionExitTimezone(info(timezone: 'Asia/Kolkata'), now)?.offset,
        const Duration(hours: 5, minutes: 30),
      );
      final far = connectionExitTimezone(
        info(timezone: 'Pacific/Kiritimati'),
        now,
      )!.offset;
      expect(far - const Duration(hours: -10), const Duration(hours: 24));
      expect(connectionUtcOffset(const Duration(minutes: -210)), 'UTC-03:30');
      expect(connectionUtcOffset(Duration.zero), 'UTC+00:00');
    },
  );

  test('offset-only results are explicitly estimates and reject bad input', () {
    final now = DateTime.parse(instant);
    expect(connectionExitTimezone(info(offset: 345), now), (
      offset: const Duration(minutes: 345),
      estimated: true,
    ));
    expect(connectionExitTimezone(info(offset: 900), now), isNull);
    final parsed = IpInfo.fromJson({
      'ip': '192.0.2.1',
      'country_code': 'NP',
      'utc_offset': '+0545',
    });
    expect(parsed.utcOffsetMinutes, 345);
    expect(
      IpInfo.fromJson({
        'ip': '192.0.2.1',
        'utc_offset': '+1499',
      }).utcOffsetMinutes,
      isNull,
    );
    expect(IpInfo.fromJson(parsed.toJson()).utcOffsetMinutes, 345);
  });

  test('geojs and structured timezone fields survive parsing and masking', () {
    final geo = IpInfo.fromJson({
      'ip': '2001:db8::1',
      'country_code': 'JP',
      'country_code3': 'JPN',
      'timezone': 'Asia/Tokyo',
    });
    expect(geo.copyWith(ip: '***').timezone, 'Asia/Tokyo');
    final nested = IpInfo.fromJson({
      'ip': '192.0.2.1',
      'timezone': {'id': 'America/St_Johns', 'utc': '-03:30'},
    });
    expect(nested.timezone, 'America/St_Johns');
    expect(nested.utcOffsetMinutes, -210);
    expect(
      connectionExitTimezone(nested, DateTime.parse(instant))?.estimated,
      isFalse,
    );
    final merged = info(
      timezone: 'Asia/Tokyo',
    ).merge(const IpInfo(ip: '192.0.2.2', countryCode: 'US', asn: 'AS64500'));
    expect(merged.timezone, isNull);
  });

  test('speed units include exact boundaries and unknown samples', () {
    expect(connectionRate(null), '—');
    expect(connectionRate(-1), '—');
    expect(connectionRate(0), '0 B/s');
    expect(connectionRate(1023), '1023 B/s');
    expect(connectionRate(1024), '1.00 KB/s');
    expect(connectionRate(1024 * 1024), '1.00 MB/s');
  });
}
