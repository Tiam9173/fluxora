import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';

import 'system.dart';

class Android {
  Future<void> init() async {
    app.onExit = (activityFinishing) async {
      // Activity finishing also covers Recents removal. Only the explicit
      // disconnect/exit commands own the VPN and Core teardown.
      if (globalState.hasAppController && !globalState.isExiting) {
        await globalState.appController.savePreferences();
      }
    };
  }
}

final android = system.isAndroid ? Android() : null;
