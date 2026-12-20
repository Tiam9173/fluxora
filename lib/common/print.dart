import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/cupertino.dart';

import 'diagnostic_redaction.dart';

class CommonPrint {
  static CommonPrint? _instance;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  void log(String? text) {
    final payload = '[APP] ${redactLogText(text ?? '')}';
    debugPrint(payload);
    if (!globalState.isInit) {
      return;
    }
    globalState.appController.addLog(Log.app(payload));
  }
}

final commonPrint = CommonPrint();
