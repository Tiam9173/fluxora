//go:build !no_easytier

package outbound

import (
	"context"
	"encoding/json"
	"errors"
	"net"
	"net/netip"
	"os"
	"runtime"
	"runtime/debug"
	"sync/atomic"
	"testing"
	"time"

	corehost "github.com/easytier/easytier/easytier-go"
	"github.com/easytier/easytier/easytier-go/platform"
)

// All three capabilities must be supplied: omitted capabilities fall back to
// netstd in the dependency. These tests never open even a loopback socket.
type easyTierDenyNetwork struct{ calls atomic.Int64 }

var errEasyTierTestNetwork = errors.New("isolated test denies network")

func (n *easyTierDenyNetwork) deny() error { n.calls.Add(1); return errEasyTierTestNetwork }
func (n *easyTierDenyNetwork) ConnectTCP(context.Context, platform.TCPConnectOptions) (net.Conn, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) BindUDP(context.Context, platform.UDPBindOptions) (net.PacketConn, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) ListenTCP(context.Context, platform.TCPListenOptions) (net.Listener, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) LookupIP(context.Context, platform.DNSQuery) ([]netip.Addr, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) LookupTXT(context.Context, platform.DNSQuery) (string, error) {
	return "", n.deny()
}
func (n *easyTierDenyNetwork) LookupSRV(context.Context, platform.DNSQuery) ([]*net.SRV, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) LocalAddrForRemote(context.Context, *net.UDPAddr, platform.SocketContext) (net.Addr, error) {
	return nil, n.deny()
}
func (n *easyTierDenyNetwork) services() platform.Services {
	return platform.Services{Sockets: n, DNS: n, Environment: n}
}

// Opt-in because this compiles the real embedded WASM and measures process
// resources. It uses synthetic credentials and a fully denied host boundary.
func TestEasyTierWASMIsolatedLifecycle(t *testing.T) {
	if os.Getenv("FLUXORA_EASYTIER_ISOLATED") != "1" {
		t.Skip("opt-in real WASM isolation")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 90*time.Second)
	defer cancel()
	network := new(easyTierDenyNetwork)
	started := time.Now()
	measure := func(phase string, cycle int, elapsed time.Duration) {
		var mem runtime.MemStats
		runtime.ReadMemStats(&mem)
		b, _ := json.Marshal(map[string]any{"phase": phase, "cycle": cycle, "ms": float64(elapsed) / float64(time.Millisecond), "elapsedMs": float64(time.Since(started)) / float64(time.Millisecond), "utc": time.Now().UTC(), "goroutines": runtime.NumGoroutine(), "heapBytes": mem.HeapAlloc, "sysBytes": mem.Sys, "blockedCalls": network.calls.Load()})
		t.Log("MEASURE " + string(b))
	}
	measure("baseline", 0, 0)
	e := isolatedEasyTier(t)
	option := e.option
	var identity string
	for cycle := 0; cycle < 3; cycle++ {
		if cycle > 0 {
			var err error
			e, err = NewEasyTier(option)
			if err != nil {
				t.Fatal(err)
			}
		}
		e.newHost = func(c context.Context, options corehost.Options) (*corehost.Host, error) {
			options.Platform = network.services()
			begin := time.Now()
			h, err := corehost.New(c, options)
			measure("host_new", cycle, time.Since(begin))
			return h, err
		}
		begin := time.Now()
		if err := e.ensureStarted(ctx); err != nil {
			t.Fatal(err)
		}
		measure("instance_ready", cycle, time.Since(begin))
		instance, err := e.currentInstance()
		if err != nil {
			t.Fatal(err)
		}
		if cycle == 0 {
			identity = instance.ID()
		} else if identity != instance.ID() {
			t.Fatal("identity changed on restart")
		}
		peers, err := instance.ListPeer(ctx)
		if err != nil {
			t.Fatal(err)
		}
		if len(peers) != 0 {
			t.Fatal("isolated instance unexpectedly has peers")
		}
		if _, err := instance.ShowNodeInfo(ctx); err != nil {
			t.Fatal(err)
		}
		// A rejected candidate is separate and cannot replace this live host.
		if _, err := e.host.CreateInstanceTOML(ctx, "invalid", "", "[invalid"); err == nil {
			t.Fatal("invalid TOML accepted")
		}
		if instance.State() != corehost.StateRunning {
			t.Fatal("candidate failure stopped live instance")
		}
		begin = time.Now()
		if err := e.Close(); err != nil {
			t.Fatal(err)
		}
		measure("closed", cycle, time.Since(begin))
		count := network.calls.Load()
		time.Sleep(1100 * time.Millisecond) // Exceeds the guest's default connector retry interval.
		if count != network.calls.Load() {
			t.Fatal("network work continued after Close")
		}
		if instance.State() != corehost.StateStopped {
			t.Fatal("guest did not stop")
		}
		debug.FreeOSMemory()
		measure("reclaimed", cycle, 0)
	}
	t.Logf("WASM provenance: %+v; no successful host network calls", corehost.CoreInfo())
}
