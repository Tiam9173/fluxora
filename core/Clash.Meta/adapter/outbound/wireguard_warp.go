package outbound

import (
	"context"
	"crypto/rand"
	"time"

	wgconn "github.com/metacubex/wireguard-go/conn"
	"github.com/metacubex/wireguard-go/device"
)

// WARP accepts separate UDP padding before an unchanged WireGuard handshake.
// Reuse the tunnel bind so the padding and handshake share the same NAT mapping.
type warpCompatBind struct {
	wgconn.Bind
	ctx context.Context
}

func (b *warpCompatBind) Send(bufs [][]byte, ep wgconn.Endpoint) error {
	for _, packet := range bufs {
		if len(packet) != device.MessageInitiationSize || packet[0] != device.MessageInitiationType {
			continue
		}
		for i := 0; i < 4; i++ {
			if err := b.ctx.Err(); err != nil {
				return err
			}
			var padding [192]byte
			if _, err := rand.Read(padding[:]); err != nil {
				return err
			}
			size := 64 + int(padding[0])%129
			padding[0] |= 0x80 // Never impersonate a WireGuard message type.
			if err := b.Bind.Send([][]byte{padding[:size]}, ep); err != nil {
				return err
			}
			timer := time.NewTimer(3 * time.Millisecond)
			select {
			case <-b.ctx.Done():
				timer.Stop()
				return b.ctx.Err()
			case <-timer.C:
			}
		}
	}
	return b.Bind.Send(bufs, ep)
}
