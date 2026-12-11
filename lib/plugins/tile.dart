import 'dart:async';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract mixin class TileListener {
  FutureOr<void> onStart() {}

  FutureOr<void> onStop() {}

  FutureOr<void> onDetached() {}

  FutureOr<void> onReconnectIpc() {}
}

class Tile {
  static final Tile instance = Tile._();

  final _channel = const MethodChannel('tile');
  final _listeners = ObserverList<TileListener>();

  Tile._() {
    _channel.setMethodCallHandler(_methodCallHandler);
  }

  Future<void> _methodCallHandler(MethodCall call) async {
    try {
      for (final listener in List.of(_listeners)) {
        switch (call.method) {
          case 'start':
            await listener.onStart();
          case 'stop':
            await listener.onStop();
          case 'detached':
            await listener.onDetached();
          case 'reconnectIpc':
            await listener.onReconnectIpc();
        }
      }
    } catch (error) {
      final message = redactDiagnosticText(error.formatError);
      commonPrint.log('Tile ${call.method} failed: $message');
      if (globalState.hasAppController && !globalState.isService) {
        globalState.showNotifier(message);
      } else {
        try {
          await app.tipLocalized(
            (_) => redactDiagnosticText(error.formatError),
          );
        } catch (tipError) {
          commonPrint.log('Could not show tile error: ${tipError.runtimeType}');
        }
      }
      // Complete the platform call with an error instead of a false success
      // or an unhandled Future in the UI/headless isolate.
      throw PlatformException(code: 'TILE_ACTION_FAILED', message: message);
    }
  }

  bool get hasListeners => _listeners.isNotEmpty;

  void addListener(TileListener listener) => _listeners.add(listener);

  void removeListener(TileListener listener) => _listeners.remove(listener);
}

final tile = system.isAndroid ? Tile.instance : null;
