import 'dart:async';

import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:flutter/foundation.dart';

class ClashMessage {
  final controller = StreamController<Map<String, Object?>>.broadcast();

  ClashMessage._() {
    controller.stream.listen((message) {
      if (message.isEmpty) return;
      final m = AppMessage.fromJson(message);
      for (final AppMessageListener listener in _listeners) {
        switch (m.type) {
          case AppMessageType.log:
            listener.onLog(Log.fromJson(m.data));
          case AppMessageType.delay:
            listener.onDelay(Delay.fromJson(m.data));
          case AppMessageType.delayBatch:
            if (m.data case {'batchId': String id, 'values': List entries}) {
              listener.onDelayBatch(id, [
                for (final pair in entries)
                  if (pair case [int index, int value] when value != 0)
                    (index, value),
              ]);
            }
          case AppMessageType.request:
            listener.onRequest(TrackerInfo.fromJson(m.data));
          case AppMessageType.loaded:
            listener.onLoaded(m.data);
          case AppMessageType.speedTest:
            listener.onSpeedTest(SpeedTestProgress.fromJson(m.data));
        }
      }
    });
  }

  static final ClashMessage instance = ClashMessage._();

  final ObserverList<AppMessageListener> _listeners =
      ObserverList<AppMessageListener>();

  bool get hasListeners {
    return _listeners.isNotEmpty;
  }

  void addListener(AppMessageListener listener) {
    _listeners.add(listener);
  }

  void removeListener(AppMessageListener listener) {
    _listeners.remove(listener);
  }
}

final clashMessage = ClashMessage.instance;
