import 'package:flutter/foundation.dart';

import 'utils.dart';

/// Monotonic, per-launch timing markers used to separate first-frame latency
/// from Core and profile readiness.
abstract final class StartupTiming {
  static final Stopwatch _clock = Stopwatch();
  static final List<String> _pending = [];
  static void Function(String)? _logger;
  static String _session = '';
  static bool _homeFrameReady = false;
  static bool _launchOverlayRemoved = false;
  static bool _homeInteractive = false;

  static String get session {
    if (!_clock.isRunning) begin();
    return _session;
  }

  static void begin() {
    _pending.clear();
    _logger = null;
    _homeFrameReady = false;
    _launchOverlayRemoved = false;
    _homeInteractive = false;
    _session = utils.id;
    _clock
      ..reset()
      ..start();
    mark('app_launch');
  }

  /// The initialized home has completed a framework frame, which can still be
  /// covered by the launch reveal.
  static void homeFrameReady({void Function(String)? log}) {
    if (!_clock.isRunning) begin();
    if (_homeFrameReady) return;
    _homeFrameReady = true;
    mark('home_frame_ready', log: log);
    _markHomeInteractive(log);
  }

  /// Called after the framework frame that removed the input-blocking overlay.
  /// This is not a measurement of the display's physical presentation time.
  static void launchOverlayRemoved({void Function(String)? log}) {
    if (!_clock.isRunning) begin();
    if (_launchOverlayRemoved) return;
    _launchOverlayRemoved = true;
    mark('launch_overlay_removed', log: log);
    _markHomeInteractive(log);
  }

  static void _markHomeInteractive(void Function(String)? log) {
    if (_homeInteractive || !_homeFrameReady || !_launchOverlayRemoved) return;
    _homeInteractive = true;
    mark('home_interactive', log: log);
  }

  static void mark(
    String stage, {
    void Function(String)? log,
    Duration? duration,
  }) {
    if (!_clock.isRunning) begin();
    final message =
        '[Startup] session=$_session stage=$stage '
        'elapsed_ms=${_clock.elapsedMilliseconds}'
        '${duration == null ? '' : ' phase_ms=${duration.inMilliseconds}'}';
    final write = log ?? _logger;
    if (write == null) {
      _pending.add(message);
      debugPrint('[APP] $message');
    } else {
      write(message);
    }
  }

  static void flush(void Function(String) log) {
    _logger = log;
    if (_pending.isEmpty) return;
    final pending = List<String>.of(_pending);
    _pending.clear();
    for (final message in pending) {
      log(message);
    }
  }
}
