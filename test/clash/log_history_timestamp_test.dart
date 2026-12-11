import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/clash/interface.dart';

class _LogHistoryCore extends ClashHandlerInterface {
  _LogHistoryCore(this.history);

  final String history;

  @override
  String getLogs() => history;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('history logs preserve the lowercase Go JSON timestamp', () async {
    final recordedAt = DateTime(2026, 12, 10, 13, 45, 55);
    final timestamp = recordedAt.millisecondsSinceEpoch;
    final previous = clashCore.clashInterface;
    clashCore.clashInterface = _LogHistoryCore(
      jsonEncode([
        {
          'LogLevel': 'info',
          'Payload': 'health check complete',
          'time': timestamp,
        },
      ]),
    );
    addTearDown(() => clashCore.clashInterface = previous);

    final logs = await clashCore.getLogs();

    expect(logs, hasLength(1));
    expect(logs.single.dateTime, recordedAt.toString().substring(0, 19));
  });
}
