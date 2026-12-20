import 'dart:async';

import 'package:app_links/app_links.dart';

import 'print.dart';

typedef InstallConfigCallBack = FutureOr<void> Function(String url);

// Keep the entire URI out of diagnostics, even before the confirmation dialog.
// A nested subscription can contain credentials anywhere in its path or query.
Future<void> handleInstallLink(Uri uri, InstallConfigCallBack install) async {
  if (uri.host != 'install-config') return;
  try {
    final url = uri.queryParameters['url'];
    final target = url == null ? null : Uri.tryParse(url);
    if (url == null ||
        target == null ||
        target.host.isEmpty ||
        !const {'http', 'https', 'ftp'}.contains(target.scheme)) {
      commonPrint.log('Install link: invalid destination');
      return;
    }
    commonPrint.log('Install link: confirmation requested');
    await install(url);
  } catch (error) {
    commonPrint.log('Install link: failed (${error.runtimeType})');
  }
}

class LinkManager {
  static LinkManager? _instance;
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? subscription;

  LinkManager._internal();

  Future<void> initAppLinksListen(InstallConfigCallBack install) async {
    destroy();
    subscription = _appLinks.uriLinkStream.listen(
      (uri) => handleInstallLink(uri, install),
      onError: (Object error) {
        commonPrint.log('App link stream: failed (${error.runtimeType})');
      },
    );
  }

  void destroy() {
    subscription?.cancel();
    subscription = null;
  }

  factory LinkManager() {
    _instance ??= LinkManager._internal();
    return _instance!;
  }
}

final linkManager = LinkManager();
