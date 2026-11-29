package outbound

import (
	"bytes"
	"context"
	"errors"
	"testing"

	wgconn "github.com/metacubex/wireguard-go/conn"
	"github.com/metacubex/wireguard-go/device"
)

type warpRecordingBind struct {
	wgconn.Bind
	packets [][]byte
	err     error
	onSend  func()
}

func (b *warpRecordingBind) Send(bufs [][]byte, _ wgconn.Endpoint) error {
	for _, packet := range bufs {
		b.packets = append(b.packets, append([]byte(nil), packet...))
	}
	if b.onSend != nil {
		b.onSend()
	}
	return b.err
}

func TestWarpCompatibilityPreservesProtocol(t *testing.T) {
	underlying := &warpRecordingBind{}
	bind := &warpCompatBind{Bind: underlying, ctx: context.Background()}
	for _, kind := range []byte{1, 2, 3, 4} {
		packet := bytes.Repeat([]byte{83}, 148)
		packet[0] = kind
		before := append([]byte(nil), packet...)
		underlying.packets = nil
		if err := bind.Send([][]byte{packet}, nil); err != nil {
			t.Fatal(err)
		}
		want := 1
		if kind == 1 {
			want = 5
		}
		if len(underlying.packets) != want || !bytes.Equal(underlying.packets[want-1], before) || !bytes.Equal(packet, before) {
			t.Fatalf("message type %d changed or was padded in place", kind)
		}
	}
}

func TestWarpCompatibilityStopsOnCancellationAndSendFailure(t *testing.T) {
	packet := make([]byte, device.MessageInitiationSize)
	packet[0] = device.MessageInitiationType
	for _, cancelled := range []bool{true, false} {
		ctx, cancel := context.WithCancel(context.Background())
		underlying := &warpRecordingBind{}
		want := errors.New("send failed")
		if cancelled {
			underlying.onSend = cancel
			want = context.Canceled
		} else {
			underlying.err = want
		}
		bind := &warpCompatBind{Bind: underlying, ctx: ctx}
		err := bind.Send([][]byte{packet}, nil)
		cancel()
		if !errors.Is(err, want) || len(underlying.packets) != 1 {
			t.Fatalf("continued handshake after failure: %v, %d packets", err, len(underlying.packets))
		}
	}
}
