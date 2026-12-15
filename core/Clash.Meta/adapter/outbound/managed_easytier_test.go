//go:build with_mesh_easytier && !no_easytier

package outbound

import (
	"context"
	"encoding/json"
	"errors"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	corehost "github.com/easytier/easytier/easytier-go"
	"github.com/easytier/easytier/easytier-go/platform"
	api "github.com/easytier/easytier/easytier-go/proto/api/instance"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
)

const easyTierFixtureID = "9736d8f1-85d0-4d54-ab17-368a0ab85c93"

func managedEasyTierOption() EasyTierOption {
	return EasyTierOption{Name: "mesh:" + easyTierFixtureID, MeshID: easyTierFixtureID, NetworkName: "isolated-private-network", NetworkSecret: "synthetic-private-secret", IPv4: "10.99.0.1/24", Peers: []string{"tcp://127.0.0.1:1"}}
}
func easyTierHome(t *testing.T) string {
	t.Helper()
	previous := C.Path.HomeDir()
	home := t.TempDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(previous) })
	return home
}
func TestManagedEasyTierCandidateAndOptions(t *testing.T) {
	home := easyTierHome(t)
	p, err := NewManagedEasyTier(managedEasyTierOption())
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	if s, err := m.MeshCommand(context.Background(), "status"); err != nil || s.State != "disconnected" {
		t.Fatal(s, err)
	}
	if _, err := m.MeshCommand(context.Background(), "login"); !errors.Is(err, C.ErrNotSupport) {
		t.Fatal("login must not create runtime", err)
	}
	if err := p.Close(); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(home, "mesh")); !os.IsNotExist(err) {
		t.Fatal("candidate created identity", err)
	}
	on, off := true, false
	cases := map[string]func(*EasyTierOption){
		"udpPeer":    func(o *EasyTierOption) { o.Peers = []string{"udp://127.0.0.1:1"} },
		"hostname":   func(o *EasyTierOption) { o.Peers = []string{"tcp://example.invalid:1"} },
		"encryption": func(o *EasyTierOption) { o.EncryptionAlgorithm = "none" },
		"multiple":   func(o *EasyTierOption) { o.Peers = append(o.Peers, "tcp://127.0.0.1:2") },
		"name":       func(o *EasyTierOption) { o.Name = "renamed" }, "provider": func(o *EasyTierOption) { o.ProviderName = "provider" },
		"path": func(o *EasyTierOption) { o.StateDir = "../escape" }, "emptySecret": func(o *EasyTierOption) { o.NetworkSecret = "" },
		"implicitPeer": func(o *EasyTierOption) { o.Peers = nil }, "urlCredentials": func(o *EasyTierOption) { o.Peers = []string{"tcp://user:password@127.0.0.1:1"} },
		"listener": func(o *EasyTierOption) { o.NoListener = &off }, "dns": func(o *EasyTierOption) { o.AcceptDNS = &on },
		"exit": func(o *EasyTierOption) { o.ExitNodes = []string{"10.99.0.2"} }, "subnets": func(o *EasyTierOption) { o.ProxyNetworks = []string{"0.0.0.0/0"} },
		"plaintext": func(o *EasyTierOption) { o.EnableEncryption = &off }, "ephemeralKey": func(o *EasyTierOption) { o.SecureMode = &on },
	}
	for name, change := range cases {
		t.Run(name, func(t *testing.T) {
			o := managedEasyTierOption()
			change(&o)
			p, err := NewManagedEasyTier(o)
			if err == nil {
				p.Close()
				t.Fatal("unsafe candidate accepted")
			}
			if strings.Contains(err.Error(), "password") || strings.Contains(err.Error(), o.NetworkSecret) && o.NetworkSecret != "" {
				t.Fatal("error exposes credential")
			}
		})
	}
}

func TestManagedEasyTierWASMIdentityAndStop(t *testing.T) {
	if os.Getenv("FLUXORA_EASYTIER_ISOLATED") != "1" {
		t.Skip("opt-in real WASM isolation")
	}
	home := easyTierHome(t)
	p, err := NewManagedEasyTier(managedEasyTierOption())
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	makeRuntime := m.factory
	network := new(easyTierDenyNetwork)
	m.factory = func(path string) (ProxyAdapter, error) {
		p, err := makeRuntime(path)
		if err != nil {
			return nil, err
		}
		e := p.(*EasyTier)
		e.newHost = func(ctx context.Context, o corehost.Options) (*corehost.Host, error) {
			o.Platform = network.services()
			return corehost.New(ctx, o)
		}
		return e, nil
	}
	ctx, cancel := context.WithTimeout(context.Background(), 90*time.Second)
	defer cancel()
	for cycle := 0; cycle < 3; cycle++ {
		if err := m.SetMeshRunning(ctx, true); err != nil {
			t.Fatal(err)
		}
		s, err := m.MeshCommand(ctx, "start")
		if err != nil {
			t.Fatal(err)
		}
		if s.State != "connecting" || !s.RuntimeReady || s.Protocol != "easytier" {
			t.Fatal("local WASM claimed network connection", s)
		}
		instance, err := m.current.(*EasyTier).currentInstance()
		if err != nil || instance.ID() != easyTierFixtureID {
			t.Fatal("unstable identity", err)
		}
		var wg sync.WaitGroup
		for i := 0; i < 6; i++ {
			wg.Add(1)
			go func() {
				defer wg.Done()
				other, err := NewManagedEasyTier(managedEasyTierOption())
				if err != nil {
					t.Error(err)
					return
				}
				defer other.Close()
				duplicate := other.(*managedMesh)
				_ = duplicate.SetMeshRunning(ctx, true)
				if _, _, err := duplicate.runtime(); err == nil {
					t.Error("duplicate identity activated")
				}
			}()
		}
		wg.Wait()
		bad := managedEasyTierOption()
		bad.AcceptDNS = new(bool)
		*bad.AcceptDNS = true
		if _, err := NewManagedEasyTier(bad); err == nil {
			t.Fatal("invalid candidate accepted")
		}
		encoded, _ := json.Marshal(s)
		if strings.Contains(string(encoded), "synthetic-private-secret") {
			t.Fatal("secret in status")
		}
		if err := m.SetMeshRunning(ctx, false); err != nil {
			t.Fatal(err)
		}
		calls := network.calls.Load()
		time.Sleep(1100 * time.Millisecond)
		if network.calls.Load() != calls {
			t.Fatal("network work after stop")
		}
		if instance.State() != corehost.StateStopped {
			t.Fatal("runtime did not stop")
		}
		lease, err := mesh.AcquireIdentity(home, easyTierFixtureID)
		if err != nil {
			t.Fatal("identity not released", err)
		}
		lease.Close()
		if _, err := os.Stat(filepath.Join(home, "mesh", "identities", easyTierFixtureID, "instance_id")); !os.IsNotExist(err) {
			t.Fatal("managed UUID must not be regenerated from sidecar", err)
		}
	}
}

type isolatedFront struct {
	calls atomic.Int64
	wrong atomic.Bool
}

func (d *isolatedFront) DialContext(_ context.Context, network, address string) (net.Conn, error) {
	if address != "127.0.0.1:1" || (network != "tcp" && network != "tcp4") {
		d.wrong.Store(true)
	}
	d.calls.Add(1)
	return nil, errEasyTierTestNetwork
}
func (d *isolatedFront) ListenPacket(context.Context, string, string, netip.AddrPort) (net.PacketConn, error) {
	d.wrong.Store(true)
	return nil, errEasyTierTestNetwork
}

func TestManagedEasyTierPeerBoundary(t *testing.T) {
	easyTierHome(t)
	o := managedEasyTierOption()
	if _, err := NewEasyTier(o); err == nil {
		t.Fatal("unleased identity")
	}
	d := new(isolatedFront)
	o.DialerForAPI = d
	p, err := NewManagedEasyTier(o)
	if err != nil {
		t.Fatal(err)
	}
	defer p.Close()
	o.Peers[0] = "tcp://127.0.0.1:2"
	m := p.(*managedMesh)
	ctx := context.Background()
	if err = m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	r, _, err := m.runtime()
	if err != nil {
		t.Fatal(err)
	}
	e := r.(*EasyTier)
	if !strings.Contains(e.configTOML, "tcp://127.0.0.1:1") {
		t.Fatal("caller changed validated peer")
	}
	caps := e.services
	if _, ok := caps.Sockets.(*fixedPeer); !ok {
		t.Fatal("guest has native sockets")
	}
	if _, ok := caps.DNS.(*fixedPeer); !ok {
		t.Fatal("guest has native DNS")
	}
	if _, ok := caps.Environment.(*fixedPeer); !ok {
		t.Fatal("guest has native environment")
	}
	if _, err = caps.Sockets.BindUDP(ctx, platform.UDPBindOptions{Purpose: platform.UDPBindSTUNProbe}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	if _, err = caps.Sockets.ListenTCP(ctx, platform.TCPListenOptions{}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	if _, err = caps.DNS.LookupIP(ctx, platform.DNSQuery{Host: "unlisted.invalid"}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	if _, err = caps.DNS.LookupTXT(ctx, platform.DNSQuery{}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	if _, err = caps.DNS.LookupSRV(ctx, platform.DNSQuery{}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	if _, err = caps.Environment.LocalAddrForRemote(ctx, nil, platform.SocketContext{}); !errors.Is(err, errNotPeer) {
		t.Fatal(err)
	}
	for _, port := range []int{1, 2} {
		a := &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: port}
		_, err = caps.Sockets.ConnectTCP(ctx, platform.TCPConnectOptions{RemoteAddr: a, Purpose: platform.TCPConnectManual})
		if port == 1 && !errors.Is(err, errEasyTierTestNetwork) || port == 2 && !errors.Is(err, errNotPeer) {
			t.Fatal(err)
		}
	}
	if d.calls.Load() != 1 || d.wrong.Load() {
		t.Fatal("unexpected dial")
	}
}

func TestManagedEasyTierWASMFixedFront(t *testing.T) {
	if os.Getenv("FLUXORA_EASYTIER_ISOLATED") != "1" {
		t.Skip("opt-in real WASM isolation")
	}
	easyTierHome(t)
	o := managedEasyTierOption()
	secret := o.NetworkSecret
	o.NetworkSecret = ""
	o.MeshCredentialRef = "14b88520-4a8e-49b3-8a81-eae4cc570e8d"
	d := new(isolatedFront)
	o.DialerForAPI = d
	p, err := NewManagedEasyTier(o)
	if err != nil {
		t.Fatal(err)
	}
	defer p.Close()
	ctx, cancel := context.WithTimeout(context.Background(), 90*time.Second)
	defer cancel()
	m := p.(*managedMesh)
	if err = m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	if _, _, err := m.runtime(); err == nil {
		t.Fatal("data plane opened a credential-bound instance")
	}
	if _, err := m.MeshCommand(ctx, "start"); err == nil || d.calls.Load() != 0 {
		t.Fatal("started without a credential")
	}
	ctx = mesh.WithCredential(ctx, secret)
	r, _, err := m.openRuntime(ctx)
	if err != nil {
		t.Fatal(err)
	}
	e := r.(*EasyTier)
	if e.option.NetworkSecret != secret || m.ProxyAdapter.(*EasyTier).option.NetworkSecret != "" {
		t.Fatal("credential must be injected only in the leased runtime")
	}
	if _, ok := e.services.Sockets.(*fixedPeer); !ok {
		t.Fatal("unrestricted sockets")
	}
	if _, ok := e.services.DNS.(*fixedPeer); !ok {
		t.Fatal("unrestricted DNS")
	}
	if _, ok := e.services.Environment.(*fixedPeer); !ok {
		t.Fatal("unrestricted environment")
	}
	if e.services.Sockets.(*fixedPeer).sockets.Dialer != d {
		t.Fatal("front displaced")
	}
	s, err := m.MeshCommand(ctx, "start")
	if err != nil || !s.RuntimeReady || s.State != "connecting" {
		t.Fatal(s, err)
	}
	encoded, err := json.Marshal(s)
	if err != nil || strings.Contains(string(encoded), secret) || strings.Contains(string(encoded), o.MeshCredentialRef) {
		t.Fatal("unexpected credential data in state")
	}
	deadline := time.Now().Add(4 * time.Second)
	for d.calls.Load() == 0 && time.Now().Before(deadline) {
		time.Sleep(20 * time.Millisecond)
	}
	if d.calls.Load() == 0 || d.wrong.Load() {
		t.Fatal("fixed TCP front not reached exclusively", d.calls.Load())
	}
	if err = m.SetMeshRunning(ctx, false); err != nil {
		t.Fatal(err)
	}
	before := d.calls.Load()
	time.Sleep(1100 * time.Millisecond)
	if d.calls.Load() != before || d.wrong.Load() {
		t.Fatal("post-stop activity")
	}
	t.Logf("guest reached rejecting fixed TCP front %d time(s); post-stop calls=0", before)
}

func TestManagedEasyTierOnlineRequiresMatchingPeer(t *testing.T) {
	peers := []*corehost.PeerInfo{
		nil,
		{PeerId: 1, Conns: []*api.PeerConnInfo{{NetworkName: "other"}}},
		{PeerId: 2},
		{PeerId: 3, Conns: []*api.PeerConnInfo{{NetworkName: "expected"}}},
		{PeerId: 4, Conns: []*api.PeerConnInfo{{NetworkName: "expected", IsClosed: true}}},
	}
	got := onlineEasyTierPeers(peers, "expected")
	if len(got) != 1 || !got[3] {
		t.Fatal(got)
	}
}

func TestManagedEasyTierFailedStartReleasesOnlyItsGeneration(t *testing.T) {
	home := easyTierHome(t)
	p, err := NewManagedEasyTier(managedEasyTierOption())
	if err != nil {
		t.Fatal(err)
	}
	defer p.Close()
	m := p.(*managedMesh)
	ctx := context.Background()
	if err = m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	if _, err := m.ExchangeDNS(ctx, nil); !errors.Is(err, C.ErrNotSupport) || m.current != nil {
		t.Fatal("DNS initialized a managed runtime")
	}
	r, gen, err := m.runtime()
	if err != nil {
		t.Fatal(err)
	}
	r.(*EasyTier).newHost = func(context.Context, corehost.Options) (*corehost.Host, error) {
		return nil, errors.New("synthetic-private-secret")
	}
	if _, err = m.MeshCommand(ctx, "start"); err == nil || strings.Contains(err.Error(), "synthetic-private-secret") {
		t.Fatal("unredacted or missing initialization failure")
	}
	lease, err := mesh.AcquireIdentity(home, easyTierFixtureID)
	if err != nil {
		t.Fatal(err)
	}
	if err = lease.Close(); err != nil {
		t.Fatal(err)
	}
	if err = m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	current, _, err := m.runtime()
	if err != nil {
		t.Fatal(err)
	}
	if err = m.setMeshRunning(ctx, false, gen); !errors.Is(err, context.Canceled) || m.current != current || !m.allowed {
		t.Fatal("old start stopped replacement", err)
	}
}

func TestManagedEasyTierSlowStopRetainsLeaseUntilDrained(t *testing.T) {
	home := easyTierHome(t)
	p, err := NewManagedEasyTier(managedEasyTierOption())
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	ctx := context.Background()
	if err = m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	r, _, err := m.runtime()
	if err != nil {
		t.Fatal(err)
	}
	entered, release := make(chan struct{}), make(chan struct{})
	var once sync.Once
	unblock := func() { once.Do(func() { close(release) }) }
	defer unblock()
	r.(*EasyTier).newHost = func(ctx context.Context, _ corehost.Options) (*corehost.Host, error) {
		close(entered)
		<-release
		return nil, ctx.Err()
	}
	result := make(chan error, 1)
	go func() { _, err := m.MeshCommand(ctx, "start"); result <- err }()
	select {
	case <-entered:
	case <-time.After(5 * time.Second):
		t.Fatal("initializer not entered")
	}
	request, cancel := context.WithTimeout(ctx, 50*time.Millisecond)
	defer cancel()
	if err = m.SetMeshRunning(request, false); !errors.Is(err, context.DeadlineExceeded) {
		t.Fatal(err)
	}
	// Hold the host longer than the non-managed Close budget.
	time.Sleep(C.DefaultTCPTimeout + 100*time.Millisecond)
	if lease, err := mesh.AcquireIdentity(home, easyTierFixtureID); err == nil {
		lease.Close()
		t.Fatal("lease released during init")
	}
	unblock()
	drain, finish := context.WithTimeout(ctx, 3*time.Second)
	defer finish()
	select {
	case <-r.(*EasyTier).loopDone:
	case <-drain.Done():
		t.Fatal("initializer did not drain")
	}
	m.mu.Lock()
	stopped := m.stopping
	m.mu.Unlock()
	if stopped != nil {
		select {
		case <-stopped:
		case <-drain.Done():
			t.Fatal("stop did not finish")
		}
	}
	m.mu.Lock()
	failed := m.stopErr
	m.mu.Unlock()
	if failed != nil {
		t.Fatalf("late completion did not release identity: %v", failed)
	}
	select {
	case err := <-result:
		if err == nil {
			t.Fatal("cancelled startup succeeded")
		}
	case <-drain.Done():
		t.Fatal("start did not finish")
	}
	lease, err := mesh.AcquireIdentity(home, easyTierFixtureID)
	if err != nil {
		t.Fatal(err)
	}
	lease.Close()
}
