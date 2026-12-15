//go:build with_mesh_easytier && !no_easytier

package outbound

import (
	"context"
	"errors"
	"io"
	"net"
	"net/netip"
	"os"
	"sync"
	"sync/atomic"
	"syscall"
	"testing"
	"time"

	corehost "github.com/easytier/easytier/easytier-go"
	"github.com/easytier/easytier/easytier-go/platform"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

// Only the second test guest can listen. Neither guest receives host DNS,
// UDP, STUN or an unrestricted outbound socket factory.
type loopbackGuest struct {
	easyTierDenyNetwork
	listener net.Listener
	taken    atomic.Bool
}

func (s *loopbackGuest) LookupIP(_ context.Context, q platform.DNSQuery) ([]netip.Addr, error) {
	if q.Host == "127.0.0.1" {
		return []netip.Addr{netip.MustParseAddr(q.Host)}, nil
	}
	return nil, s.deny()
}

func (s *loopbackGuest) ListenTCP(_ context.Context, o platform.TCPListenOptions) (net.Listener, error) {
	if o.Bind.LocalAddr == nil || o.Bind.LocalAddr.String() != s.listener.Addr().String() || !s.taken.CompareAndSwap(false, true) {
		return nil, errEasyTierTestNetwork
	}
	return s.listener, nil
}

type loopbackFront struct {
	isolatedFront
	address   string
	offline   atomic.Bool
	connected atomic.Int64
	last      atomic.Pointer[net.TCPConn]
}

func (f *loopbackFront) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	if address != f.address || (network != "tcp" && network != "tcp4") {
		f.wrong.Store(true)
		return nil, errEasyTierTestNetwork
	}
	f.calls.Add(1)
	if f.offline.Load() {
		return nil, errEasyTierTestNetwork
	}
	c, err := (&net.Dialer{}).DialContext(ctx, "tcp4", f.address)
	if err == nil {
		f.last.Store(c.(*net.TCPConn))
		f.connected.Add(1)
	}
	return c, err
}

func TestManagedEasyTierSourcePortLease(t *testing.T) {
	ctx := context.Background()
	p := &fixedPeer{}
	o := platform.TCPListenOptions{Purpose: platform.TCPListenPortLease}
	o.Bind.LocalAddr = &net.TCPAddr{IP: net.IPv4zero}
	for _, bad := range []platform.TCPListenOptions{
		{Bind: o.Bind, Purpose: platform.TCPListenManual},
		{Bind: o.Bind, Purpose: platform.TCPListenDirect},
		{Purpose: o.Purpose, Bind: platform.TCPBindOptions{LocalAddr: &net.TCPAddr{IP: net.IPv4zero, Port: 8080}}},
	} {
		if _, err := p.ListenTCP(ctx, bad); !errors.Is(err, errNotPeer) {
			t.Fatal("listener permitted")
		}
	}
	cancelled, cancel := context.WithCancel(ctx)
	cancel()
	if _, err := p.ListenTCP(cancelled, o); !errors.Is(err, context.Canceled) {
		t.Fatal(err)
	}
	var wg sync.WaitGroup
	leases := make([]net.Listener, 64)
	for i := range leases {
		wg.Add(1)
		go func(i int) {
			defer wg.Done()
			l, err := p.ListenTCP(ctx, o)
			if err != nil {
				t.Error(err)
				return
			}
			leases[i] = l
		}(i)
	}
	wg.Wait()
	if len(p.ports) != len(leases) {
		t.Fatal("concurrent port collision")
	}
	for _, l := range leases {
		if _, err := l.Accept(); !errors.Is(err, errNotPeer) {
			t.Fatal("lease accepted traffic")
		}
		l.Close()
	}
	reserve := func() net.Listener {
		p.mu.Lock()
		defer p.mu.Unlock()
		l, err := p.leasePort(65535)
		if err != nil {
			t.Fatal(err)
		}
		return l
	}
	last, wrapped := reserve(), reserve()
	if last.Addr().(*net.TCPAddr).Port != 65535 || wrapped.Addr().(*net.TCPAddr).Port != 49152 {
		t.Fatal("source port did not wrap into ephemeral range")
	}
	last.Close()
	wrapped.Close()
	again := reserve()
	if again.Addr().(*net.TCPAddr).Port != 65535 {
		t.Fatal("lease not reusable")
	}
	last.Close()
	for _, l := range leases {
		l.Close()
	}
	if len(p.ports) != 1 {
		t.Fatal("stale close freed another lease")
	}
	again.Close()
	if len(p.ports) != 0 {
		t.Fatal("lease leak")
	}
}

func TestManagedEasyTierLoopback(t *testing.T) {
	if os.Getenv("FLUXORA_EASYTIER_ISOLATED") != "1" {
		t.Skip("opt-in two local WASM guests")
	}
	easyTierHome(t)
	ctx, cancel := context.WithTimeout(context.Background(), 90*time.Second)
	defer cancel()
	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	peer := &loopbackGuest{listener: ln}
	host, err := corehost.New(ctx, corehost.Options{Platform: platform.Services{Sockets: peer, DNS: peer, Environment: peer}})
	if err != nil {
		t.Fatal(err)
	}
	defer host.Close(ctx)
	o := managedEasyTierOption()
	addr := ln.Addr().String()
	cfg, err := corehost.NewInstanceConfigBuilder(o.NetworkName).NetworkSecret(o.NetworkSecret).
		Hostname("isolated-peer").IPv4(netip.MustParsePrefix("10.99.0.2/24")).
		AddListeners("tcp://" + addr).P2P(corehost.P2PPolicy{Disable: true}).Encryption(true).Build()
	if err != nil {
		t.Fatal("peer config rejected")
	}
	guest, err := host.CreateInstance(ctx, cfg)
	if err != nil {
		t.Fatal("peer creation failed")
	}
	defer guest.Close(ctx)
	if err = guest.Start(ctx); err != nil || !peer.taken.Load() {
		t.Fatalf("peer listener did not start, error=%T, denied=%d", err, peer.calls.Load())
	}
	var echo net.Listener
	for {
		echo, err = guest.Listen("tcp4", ":0")
		if err == nil {
			break
		}
		if !errors.Is(err, syscall.ENETUNREACH) || ctx.Err() != nil {
			t.Fatal(err)
		}
		time.Sleep(20 * time.Millisecond)
	}
	defer echo.Close()
	front := &loopbackFront{address: addr}
	o.Peers = []string{"tcp://" + addr}
	o.DialerForAPI = front
	secret := o.NetworkSecret
	o.NetworkSecret = ""
	o.MeshCredentialRef = "14b88520-4a8e-49b3-8a81-eae4cc570e8d"
	p, err := NewManagedEasyTier(o)
	if err != nil {
		t.Fatal(err)
	}
	defer p.Close()
	m := p.(*managedMesh)
	md := &C.Metadata{DstIP: netip.MustParseAddr("10.99.0.2"), DstPort: uint16(echo.Addr().(*net.TCPAddr).Port)}
	var generation uint64
	used := make(map[int]bool)
	checkEcho := func(start time.Time) {
		t.Helper()
		port := checkEasyTierEcho(t, ctx, m, guest, echo, md, front, start)
		if used[port] {
			t.Fatal("immediate source-port reuse across a restart of the same identity")
		}
		used[port] = true
	}
	for cycle, key := range []string{secret, secret + "-mismatch", secret} {
		before := front.connected.Load()
		if err = m.SetMeshRunning(ctx, true); err != nil {
			t.Fatal(err)
		}
		start := time.Now()
		s, err := m.MeshCommand(mesh.WithCredential(ctx, key), "start")
		if err != nil || !s.RuntimeReady || s.Generation <= generation {
			t.Fatal("managed start failed or reused a stopped runtime")
		}
		generation = s.Generation
		runtime, _, err := m.runtime()
		if err != nil {
			t.Fatal(err)
		}
		instance, err := runtime.(*EasyTier).currentInstance()
		if err != nil || instance.ID() != easyTierFixtureID {
			t.Fatal("managed identity changed")
		}
		ports := runtime.(*EasyTier).services.Sockets.(*fixedPeer)
		if key == secret {
			checkEcho(start)
			if cycle == 0 {
				front.offline.Store(true)
				if err := front.last.Load().Close(); err != nil {
					t.Fatal(err)
				}
				deadline := time.Now().Add(15 * time.Second)
				for {
					s, err := m.MeshCommand(ctx, "status")
					if err != nil || s.Generation != generation || !s.RuntimeReady {
						t.Fatal("transport interruption replaced the runtime")
					}
					if s.State == "connecting" {
						break
					}
					if time.Now().After(deadline) {
						t.Fatal("lost peer still marked connected")
					}
					time.Sleep(50 * time.Millisecond)
				}
				before = front.connected.Load()
				front.offline.Store(false)
				checkEcho(time.Now())
				if s, err := m.MeshCommand(ctx, "status"); err != nil || s.Generation != generation {
					t.Fatal("same-peer reconnect replaced the runtime")
				}
				t.Log("same fixed peer reconnected after transport interruption")
			}
		} else {
			checkEasyTierMismatch(t, ctx, m, md, front, before)
		}
		if err = m.SetMeshRunning(ctx, false); err != nil {
			t.Fatal(err)
		}
		count := front.calls.Load()
		ports.mu.Lock()
		pending := len(ports.ports)
		ports.mu.Unlock()
		if pending != 0 {
			t.Fatal("leased source port left after stop")
		}
		if _, err = m.DialContext(ctx, md); err == nil {
			t.Fatal("stopped node accepted traffic")
		}
		time.Sleep(1100 * time.Millisecond)
		if front.connected.Load() <= before || front.wrong.Load() || count != front.calls.Load() {
			t.Fatal("unexpected transport after stop")
		}
		t.Logf("generation=%d identity preserved, leases=0, post-stop calls=0", generation)
	}
}

func checkEasyTierMismatch(t *testing.T, ctx context.Context, m *managedMesh, md *C.Metadata, front *loopbackFront, before int64) {
	t.Helper()
	// Require real TCP connections to the same listening peer. A failed
	// transport or a still-starting WASM must not pass the wrong-key check.
	deadline := time.Now().Add(15 * time.Second)
	for {
		s, err := m.MeshCommand(ctx, "status")
		if err != nil || !s.RuntimeReady || s.State == "connected" {
			t.Fatalf("invalid state with mismatched network secret: state=%s ready=%t devices=%d err=%T", s.State, s.RuntimeReady, len(s.Devices), err)
		}
		if front.connected.Load()-before >= 2 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatal("did not exercise two local TCP connections")
		}
		time.Sleep(50 * time.Millisecond)
	}
	dctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()
	if c, err := m.DialContext(dctx, md); err == nil {
		c.Close()
		t.Fatal("overlay accepted mismatched network secret")
	}
	if s, err := m.MeshCommand(ctx, "status"); err != nil || s.State == "connected" {
		t.Fatal("mismatched network secret reported connected after dial")
	}
	t.Log("mismatched network secret did not join or establish an overlay stream")
}

func checkEasyTierEcho(t *testing.T, ctx context.Context, m *managedMesh, guest *corehost.Instance, echo net.Listener, md *C.Metadata, front *loopbackFront, start time.Time) int {
	t.Helper()
	var s mesh.Status
	var err error
	deadline := time.Now().Add(15 * time.Second)
	for {
		s, err = m.MeshCommand(ctx, "status")
		if err != nil {
			t.Fatal(err)
		}
		routes, err := guest.ListRoute(ctx)
		if err != nil {
			t.Fatal(err)
		}
		if s.State == "connected" && len(s.Devices) == 1 && s.Devices[0].Online && len(routes) == 1 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("state=%s peerCount=%d dialCount=%d", s.State, len(s.Devices), front.calls.Load())
		}
		time.Sleep(50 * time.Millisecond)
	}
	joined := time.Since(start)
	if s.Devices[0].Name != "isolated-peer" || len(s.Devices[0].IPs) != 1 || s.Devices[0].IPs[0] != "10.99.0.2" {
		t.Fatal("peer attribution failed")
	}
	const message = "Fluxora isolated TCP"
	done := make(chan error, 1)
	go func() {
		c, err := echo.Accept()
		if err == nil {
			defer c.Close()
			c.SetDeadline(time.Now().Add(5 * time.Second))
			_, err = io.CopyN(c, c, int64(len(message)))
		}
		done <- err
	}()
	dctx, stop := context.WithTimeout(ctx, 8*time.Second)
	defer stop()
	dialStart := time.Now()
	c, err := m.DialContext(dctx, md)
	if err != nil {
		t.Fatal(err)
	}
	dialTime := time.Since(dialStart)
	defer c.Close()
	c.SetDeadline(time.Now().Add(5 * time.Second))
	if _, err = io.WriteString(c, message); err != nil {
		t.Fatal(err)
	}
	b := make([]byte, len(message))
	if _, err = io.ReadFull(c, b); err != nil || string(b) != message {
		t.Fatal("echo mismatch", err)
	}
	if err = <-done; err != nil {
		t.Fatal(err)
	}
	port := c.LocalAddr().(*net.TCPAddr).Port
	t.Logf("two WASM guests, joined in %v, online peer and address matched, %d bytes echoed via fixed local front, port=%d dial=%v", joined, len(b), port, dialTime)
	return port
}
