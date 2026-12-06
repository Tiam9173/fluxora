# Fluxora mipstack patch

Source: <https://github.com/MetaCubeX/mipstack/tree/9a80a07eaeb9>

Pinned module: `github.com/metacubex/mipstack v0.0.0-20261019124225-9a80a07eaeb9`.
The upstream source, tests and MPL-2.0 license are retained. Both Core module
entry points replace this version with this directory; no Go module cache is
modified. This directory is source input, not an additional runtime library or
Flutter asset.

## TCP reply followed by immediate Close

The receive actor could deliver a request, wake its reader, and then observe
`userClosed` after that reader had consumed the request, queued a reply and
closed. It incorrectly sent RST for the same, already consumed packet. This
lost valid replies, including through WireGuard with a VLESS PacketAddr front.

`tcp.go` publishes the existing application read counter under the same lock as
`Close`. The receive actor only resets new data after a full close when it was
not delivered, remains unconsumed, or leaves out-of-order bytes. Explicit
`CloseRead`, unread-buffer aborts, FIN, zero-linger and protocol timeouts retain
their existing behavior. No route, node selection, retry or failover is added.

`tcp_reply_close_test.go` verifies repeated IPv4/IPv6 request-reply-close
connections and that genuinely new data after a graceful close still causes
ECONNRESET. Run from this directory:

```sh
go test -race -count=5 -run '^TestTCP(ReplyThenImmediateClose|NewDataAfterCloseResets|Close|ConcurrentClose|SetLinger)'
go test -race -count=1 -timeout=5m ./...
```

On upstream updates, compare `tcp.go` against the pinned revision, reapply only
these receive/close changes if still needed, and run these tests plus the Core
`TestWireGuardCoreX` matrix. Remove the local replacement when an upstream
version fixes this race and passes the same regressions.
