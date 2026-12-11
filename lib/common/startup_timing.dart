import 'package:flutter/foundation.dart';

import 'utils.dart';

/// Monotonic, per-launch timing markers used to separate first-frame latency
/// from Core and profile readiness.
abstract final class StartupTiming {
  static final Stopwatch _clock = Stopwatch();
  static final List<String> _pending = [];
  static void Function(String)? _logger;
  static String _session = '';

  static String get session {
    if (!_clock.isRunning) begin();
    return _session;
  }

  static void begin() {
    _pending.clear();
    _logger = null;
    _session = utils.id;
    _clock
      ..reset()
      ..start();
    mark('app_launch');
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
