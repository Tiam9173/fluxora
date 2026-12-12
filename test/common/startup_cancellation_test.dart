import 'dart:async';

import 'package:fluxora/common/startup_cancellation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provider snapshot failures are not immediately retried', () {
    expect(
      isProviderSnapshotReadFailure(
        TimeoutException('Provider node read timed out'),
      ),
      isTrue,
    );
    expect(
      isProviderSnapshotReadFailure(
        StateError('cannot download provider nodes'),
      ),
      isTrue,
    );
    expect(
      isProviderSnapshotReadFailure(StateError('invalid provider options')),
      isFalse,
    );
    expect(
      isProviderSnapshotReadFailure(StateError('Core did not become ready')),
      isFalse,
    );
  });
}
