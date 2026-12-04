import 'dart:io';

extension NetworkInterfaceExt on NetworkInterface {
  bool get isWifi {
    final nameLowCase = name.toLowerCase();
    if (nameLowCase.contains('wlan') ||
        nameLowCase.contains('wi-fi') ||
        nameLowCase == 'en0' ||
        nameLowCase == 'eth0') {
      return true;
    }

    return false;
  }

  bool get includesIPv4 {
    return addresses.any((addr) => addr.isIPv4);
  }
}

extension InternetAddressExt on InternetAddress {
  bool get isIPv4 {
    return type == InternetAddressType.IPv4;
  }
}

/// Lowest port the fallback search will consider.
///
/// Ports below this are privileged/reserved on most systems, and the well-known
/// ones below 1025 are exactly where a *proxy* must never silently land.
const minFallbackPort = 1025;

/// The next candidate after [port], wrapping back to [minFallbackPort].
///
/// Kept separate so the wrap-around is testable on its own: an out-of-range or
/// exhausted value restarts the scan rather than overflowing.
int nextPortCandidate(int port) {
  if (port < minFallbackPort || port >= 65535) return minFallbackPort;
  return port + 1;
}

/// Find a port to fall back to when [current] is already taken.
///
/// Walks upward from `current + 1`, skipping [reserved] and anything
/// [isAvailable] rejects, wrapping at the top and giving up once the whole range
/// has been tried. **Never returns [current] itself** — the caller is here
/// precisely because that port is unusable, so handing it back would loop.
///
/// Returns null when nothing in the range is free; the caller must treat that as
/// "do not start with a guessed port", not as "keep the current one".
///
/// The predicate is asynchronous because Dart's socket API is: upstream's Rust
/// version can bind synchronously, Dart cannot, so the probe has to be awaited
/// per candidate.
///
/// Ported from clash-verge-rev's `utils/port.rs` (`find_next_available_port`).
Future<int?> findNextAvailablePort(
  int current, {
  Set<int> reserved = const {},
  required Future<bool> Function(int port) isAvailable,
}) async {
  var candidate = nextPortCandidate(current);
  // Bounded by the size of the range, so a pathological `isAvailable` can never
  // spin forever.
  for (var i = minFallbackPort; i <= 65535; i++) {
    if (candidate != current &&
        !reserved.contains(candidate) &&
        await isAvailable(candidate)) {
      return candidate;
    }
    candidate = nextPortCandidate(candidate);
  }
  return null;
}

/// Whether [port] can be bound right now.
///
/// A bind is the only honest test — an OS-level "is it in use" query answers a
/// different question than "can *we* take it". The socket is released immediately
/// either way.
///
/// The caller must use the same bind scope as the service being configured. A
/// successful bind only proves that [address] can be bound at this instant; it
/// cannot reserve the port for the Core or eliminate a race with another process.
/// An existing connection in `TIME_WAIT` may also affect the OS bind result.
Future<bool> isPortAvailable(int port, {InternetAddress? address}) async {
  final target = address ?? InternetAddress.loopbackIPv4;
  try {
    final socket = await ServerSocket.bind(target, port);
    await socket.close();
    return true;
  } on SocketException {
    return false;
  }
}

/// Whether a Mihomo mixed listener can bind both TCP and UDP on every address
/// in [addresses]. Mixed ports accept both transports, so a TCP-only probe can
/// incorrectly choose a port already held by a UDP listener.
Future<bool> isMixedPortAvailable(
  int port, {
  required Iterable<InternetAddress> addresses,
}) async {
  for (final address in addresses) {
    ServerSocket? tcpSocket;
    RawDatagramSocket? udpSocket;
    try {
      tcpSocket = await ServerSocket.bind(address, port);
      udpSocket = await RawDatagramSocket.bind(
        address,
        port,
        reuseAddress: false,
        reusePort: false,
      );
    } on SocketException {
      return false;
    } finally {
      await tcpSocket?.close();
      udpSocket?.close();
    }
  }
  return true;
}
