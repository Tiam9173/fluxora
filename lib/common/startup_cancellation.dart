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
