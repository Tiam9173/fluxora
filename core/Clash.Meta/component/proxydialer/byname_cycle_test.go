package proxydialer

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"
	"sync/atomic"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

type cycleTestTunnel struct {
	C.Tunnel
	proxies map[string]C.Proxy
}

func (t *cycleTestTunnel) Proxies() map[string]C.Proxy {
	return t.proxies
}

type cycleTestProxy struct {
	C.Proxy
	next   string
	tunnel C.Tunnel
	depth  *atomic.Int32
}

func (p *cycleTestProxy) DialContext(ctx context.Context, _ *C.Metadata) (C.Conn, error) {
	if p.depth.Add(1) > 16 {
		return nil, errors.New("test recursion limit exceeded")
	}
	defer p.depth.Add(-1)
	if p.next == "" {
		return nil, errors.New("acyclic leaf reached")
	}
	conn, err := NewByName(p.next, p.tunnel).DialContext(ctx, "tcp", "192.0.2.1:443")
	if err != nil {
		return nil, err
	}
	_ = conn.Close()
	return nil, errors.New("cycle unexpectedly reached a dial result")
}

func (p *cycleTestProxy) ListenPacketContext(ctx context.Context, _ *C.Metadata) (C.PacketConn, error) {
	if p.depth.Add(1) > 16 {
		return nil, errors.New("test recursion limit exceeded")
	}
	defer p.depth.Add(-1)
	if p.next == "" {
		return nil, errors.New("acyclic leaf reached")
	}
	_, err := NewByName(p.next, p.tunnel).ListenPacket(ctx, "udp", "", netip.MustParseAddrPort("192.0.2.1:53"))
	return nil, err
}

func TestByNameProxyDialerRejectsRuntimeCycles(t *testing.T) {
	for _, network := range []string{"tcp", "udp"} {
		t.Run(network, func(t *testing.T) {
			var depth atomic.Int32
			tunnel := &cycleTestTunnel{proxies: make(map[string]C.Proxy)}
			tunnel.proxies["G1"] = &cycleTestProxy{next: "G2", tunnel: tunnel, depth: &depth}
			tunnel.proxies["G2"] = &cycleTestProxy{next: "G1", tunnel: tunnel, depth: &depth}

			var err error
			if strings.HasPrefix(network, "udp") {
				_, err = NewByName("G1", tunnel).ListenPacket(context.Background(), network, "", netip.MustParseAddrPort("192.0.2.1:53"))
			} else {
				var conn net.Conn
				conn, err = NewByName("G1", tunnel).DialContext(context.Background(), network, "192.0.2.1:443")
				if conn != nil {
					_ = conn.Close()
				}
			}
			if err == nil || !strings.Contains(err.Error(), "circular dialer-proxy") {
				t.Fatalf("cycle error = %v, want circular dialer-proxy error", err)
			}
			if strings.Contains(err.Error(), "recursion limit exceeded") {
				t.Fatalf("cycle guard was not applied before recursive expansion: %v", err)
			}
		})
	}
}

func TestByNameProxyDialerAllowsAcyclicChain(t *testing.T) {
	var depth atomic.Int32
	tunnel := &cycleTestTunnel{proxies: make(map[string]C.Proxy)}
	tunnel.proxies["LANDING"] = &cycleTestProxy{next: "TRANSIT", tunnel: tunnel, depth: &depth}
	tunnel.proxies["TRANSIT"] = &cycleTestProxy{next: "", tunnel: tunnel, depth: &depth}

	_, err := NewByName("LANDING", tunnel).DialContext(context.Background(), "tcp", "192.0.2.1:443")
	if err == nil || err.Error() != "acyclic leaf reached" {
		t.Fatalf("acyclic chain result = %v, want leaf result", err)
	}
}
