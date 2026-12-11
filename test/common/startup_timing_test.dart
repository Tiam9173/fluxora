import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/startup_timing.dart';

void main() {
  test(
    'startup timing keeps late Core readiness after the first-frame flush',
    () {
      final messages = <String>[];
      StartupTiming.begin();
      final session = StartupTiming.session;
      StartupTiming.mark('local_state_ready');
      StartupTiming.flush(messages.add);
      StartupTiming.mark(
        'core_transport_ready',
        duration: const Duration(milliseconds: 12),
      );
      expect(messages, hasLength(3));
      expect(messages.last, contains('stage=core_transport_ready'));
      expect(messages.last, contains('phase_ms=12'));
      expect(
        messages.every((message) => message.contains('session=$session')),
        isTrue,
      );
      StartupTiming.flush(messages.add);
      expect(messages, hasLength(3));
      StartupTiming.begin();
      expect(StartupTiming.session, isNot(session));
    },
  );
}
