import 'package:fluxora/models/dns_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> event() => {
    'id': 1,
    'time': 1796212800000,
    'name': 'example.test.',
    'type': 28,
    'mode': 'raw',
    'cacheHit': null,
    'durationMs': 1.25,
    'rcode': 0,
    'answers': 1,
    'addresses': ['2001:db8::1'],
  };

  test('history preserves unknown cache and immutable observations', () {
    final json = event();
    final snapshot = DnsEventSnapshot.fromJson({
      'enabled': true,
      'capacity': 300,
      'events': [json],
    });
    final observed = snapshot.events.single;
    expect(observed.cacheHit, isNull);
    expect(observed.failed, false);
    expect(observed.durationMs, 1.25);
    expect(observed.time.millisecondsSinceEpoch, json['time']);
    (json['addresses'] as List).clear();
    expect(observed.addresses, ['2001:db8::1']);
    expect(() => snapshot.events.clear(), throwsUnsupportedError);
    expect(() => observed.addresses.clear(), throwsUnsupportedError);
    expect(DnsQueryEvent.fromJson({...event(), 'rcode': 3}).failed, true);
    expect(DnsQueryEvent.fromJson({...event(), 'mode': ''}).mode, '');
  });

  test('malformed controller history is rejected at the boundary', () {
    for (final change in <String, Object?>{
      'id': -1,
      'time': 8640000000000001,
      'name': 'x' * 256,
      'type': 65536,
      'mode': 'https://user:secret@upstream',
      'durationMs': double.nan,
      'rcode': -1,
      'answers': -1,
      'addresses': ['not-an-ip'],
      'cacheHit': 'true',
      'failure': 'private raw error',
    }.entries) {
      expect(
        () => DnsQueryEvent.fromJson({...event(), change.key: change.value}),
        throwsFormatException,
        reason: change.key,
      );
    }
    for (final json in [
      {'enabled': true, 'capacity': 0, 'events': []},
      {'enabled': true, 'capacity': 1001, 'events': []},
      {
        'enabled': true,
        'capacity': 1,
        'events': [event(), event()],
      },
      {
        'enabled': true,
        'capacity': 300,
        'events': ['invalid'],
      },
    ]) {
      expect(() => DnsEventSnapshot.fromJson(json), throwsFormatException);
    }
  });
}
