import 'dart:async';

class StartupCancelled implements Exception {
  const StartupCancelled();
}

/// Interrupt preparation reads without publishing their late results. Mutating
/// operations (file publication and core apply) must remain serialized.
Future<T> awaitStartupRead<T>(
  Future<T> operation,
  Completer<void>? cancellation,
) async {
  if (cancellation == null) return operation;
  final value = await Future.any<T>([
    operation,
    cancellation.future.then<T>((_) => throw const StartupCancelled()),
  ]);
  checkStartupCancellation(cancellation);
  return value;
}

void checkStartupCancellation(Completer<void>? cancellation) {
  if (cancellation?.isCompleted == true) throw const StartupCancelled();
}

/// A profile restore can fail after a provider snapshot read already spent its
/// network deadline. Retrying the same profile preparation immediately would
/// repeat that wait without changing the cache or selected topology.
bool isProviderSnapshotReadFailure(Object error) {
  final message = switch (error) {
    StateError(:final message) => message,
    TimeoutException(:final message) => message ?? '',
    _ => error.toString(),
  }.toLowerCase();
  return message.contains('provider node read timed out') ||
      message.contains('cannot download provider nodes');
}
