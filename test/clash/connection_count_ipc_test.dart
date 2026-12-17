import 'dart:async';
import 'dart:convert';

import 'package:fluxora/clash/interface.dart';
import 'package:fluxora/clash/core.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountOnlyTransport extends ClashHandlerInterface {
  _CountOnlyTransport([this.reply = 37]);

  final Object? reply;
  Action? request;

  @override
  bool get hasLiveProcess => true;

  @override
  FutureOr<void> sendMessage(String message) {
    request = Action.fromJson(jsonDecode(message) as Map<String, dynamic>);
    unawaited(
      handleResult(
        ActionResult(id: request!.id, method: request!.method, data: reply),
      ),
    );
  }

  @override
  FutureOr<void> reStart() {}

  @override
  FutureOr<bool> destroy() => true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected Core operation: ${invocation.memberName}');
}

void main() {
  test('connection count uses the additive count-only query option', () async {
    final transport = _CountOnlyTransport();

    final previous = clashCore.clashInterface;
    clashCore.clashInterface = transport;
    addTearDown(() => clashCore.clashInterface = previous);

    expect(await transport.getConnectionCount(), 37);
    expect(transport.request?.method, ActionMethod.getConnections);
    expect(transport.request?.data, const {'countOnly': true});
  });

  test('connection count accepts legacy empty and snapshot replies', () async {
    final previous = clashCore.clashInterface;
    addTearDown(() => clashCore.clashInterface = previous);

    clashCore.clashInterface = _CountOnlyTransport('');
    expect(await clashCore.getConnectionCount(), 0);

    clashCore.clashInterface = _CountOnlyTransport('{"connections":[{},{}]}');
    expect(await clashCore.getConnectionCount(), 2);
  });
}
