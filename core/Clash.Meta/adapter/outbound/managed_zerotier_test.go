//go:build !no_zerotier

package outbound

import (
	"bytes"
	"context"
	"crypto/aes"
	"crypto/cipher"
	"encoding/base64"
	"errors"
	"net"
	"net/netip"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	ZT "github.com/metacubex/zerotier-go"
	ZTTransport "github.com/metacubex/zerotier-go/transport"
)

const zeroTierFixtureID = "ca5baa20-e5d6-4acc-b825-d88d81d26555"
const zeroTierFixtureRef = "03238958-7680-4692-972b-98d065288fb1"

func zeroTierFixture() ZeroTierOption {
	return ZeroTierOption{
		Name: "mesh:" + zeroTierFixtureID, MeshID: zeroTierFixtureID, MeshCredentialRef: zeroTierFixtureRef,
		Network: "0123456789abcdef", UDP: true,
	}
}

func zeroTierTestHome(t *testing.T) string {
	t.Helper()
	old := C.Path.HomeDir()
	home := t.TempDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(old) })
	return home
}

func TestManagedZeroTierCandidate(t *testing.T) {
	home := zeroTierTestHome(t)
	p, err := NewManagedZeroTier(zeroTierFixture())
	if err != nil {
		t.Fatal(err)
	}
	defer p.Close()
	m := p.(*managedMesh)
	ctx := context.Background()
	if err := m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	if status, err := m.MeshCommand(ctx, "status"); err != nil || status.State != "disconnected" {
		t.Fatal("status started a candidate")
	}
	if _, err := m.MeshCommand(ctx, "login"); !errors.Is(err, C.ErrNotSupport) {
		t.Fatal("unexpected login")
	}
	if _, err := m.DialContext(ctx, &C.Metadata{}); err == nil {
		t.Fatal("probe created runtime")
	}
	if _, err := m.ListenPacketContext(ctx, &C.Metadata{}); err == nil {
		t.Fatal("UDP created runtime")
	}
	if _, err := m.ExchangeDNS(ctx, nil); !errors.Is(err, C.ErrNotSupport) {
		t.Fatal("DNS overrode resolver")
	}
	if _, err := os.Stat(filepath.Join(home, "mesh")); !os.IsNotExist(err) {
		t.Fatal("created state before explicit start")
	}
	for _, value := range []string{"", "synthetic-invalid"} {
		if err := m.SetMeshRunning(ctx, true); err != nil {
			t.Fatal(err)
		}
		if _, err := m.MeshCommand(mesh.WithCredential(ctx, value), "start"); !errors.Is(err, errZeroTierIdentity) {
			t.Fatal("invalid protection key accepted")
		}
	}
	if _, err := mesh.IdentityPath(home, zeroTierFixtureID); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(home, "mesh", "identities", zeroTierFixtureID, zeroTierIdentityFile)); !os.IsNotExist(err) {
		t.Fatal("created an identity with no protection key")
	}
	for name, mutate := range map[string]func(*ZeroTierOption){
		"short":        func(o *ZeroTierOption) { o.Network = "1" },
		"reserved":     func(o *ZeroTierOption) { o.Network = "0000000000001234" },
		"adHoc":        func(o *ZeroTierOption) { o.Network = "ff00000000000001" },
		"external":     func(o *ZeroTierOption) { o.StateDir = "../escape" },
		"provider":     func(o *ZeroTierOption) { o.ProviderName = "source" },
		"noncanonical": func(o *ZeroTierOption) { o.Name = "renamed" },
		"noRef":        func(o *ZeroTierOption) { o.MeshCredentialRef = "" },
		"identity":     func(o *ZeroTierOption) { o.IdentitySecret = "synthetic-invalid" },
		"trace":        func(o *ZeroTierOption) { o.RemoteTraceTarget = "0123456789" },
		"tcpFallback":  func(o *ZeroTierOption) { o.TCPFallbackMode = "auto" },
		"dns":          func(o *ZeroTierOption) { o.RemoteDnsResolve = true },
		"planet":       func(o *ZeroTierOption) { o.Planet = "planet" },
		"orbit":        func(o *ZeroTierOption) { o.Orbit = []ZeroTierOrbitOption{{World: "extra"}} },
	} {
		t.Run(name, func(t *testing.T) {
			opt := zeroTierFixture()
			mutate(&opt)
			p, err := NewManagedZeroTier(opt)
			if err == nil {
				p.Close()
				t.Fatal("invalid option accepted")
			}
			if strings.Contains(err.Error(), "synthetic-invalid") {
				t.Fatal("credential in error")
			}
		})
	}
}

func TestManagedZeroTierAuthorization(t *testing.T) {
	for _, tc := range []struct {
		status                ZT.NetworkStatus
		ready, online, failed bool
		state                 string
	}{
		{ZT.NetworkStatusRequestingConfiguration, true, true, false, "connecting"},
		{ZT.NetworkStatusAccessDenied, true, true, true, "denied"},
		{ZT.NetworkStatusAuthenticationRequired, true, true, true, "needsApproval"},
		{ZT.NetworkStatusNotFound, true, true, true, "failed"},
		{ZT.NetworkStatusOK, true, true, true, "failed"},
		{ZT.NetworkStatusOK, true, false, false, "connecting"},
		{ZT.NetworkStatusOK, false, true, false, "connecting"},
		{ZT.NetworkStatusOK, true, true, false, "connected"},
	} {
		nw := ZT.Network{Status: tc.status, Config: ZT.NetworkConfigData{Assigned: []netip.Prefix{netip.MustParsePrefix("192.0.2.5/24")}, Routes: []ZT.NetworkRoute{{Target: netip.MustParsePrefix("192.0.2.0/24")}}}}
		status := mesh.Status{}
		applyZeroTierStatus(&status, nw, tc.ready, tc.online, tc.failed)
		if status.State != tc.state {
			t.Fatalf("got %s for %s", status.State, tc.status)
		}
		if tc.state == "connected" {
			if len(status.IPs) != 1 || status.IPs[0] != "192.0.2.5" || len(status.Routes) != 1 || status.Routes[0] != "192.0.2.0/24" {
				t.Fatal("incorrect applied configuration")
			}
		} else if len(status.IPs)+len(status.Routes) > 0 {
			t.Fatal("unapproved routes published")
		}
	}
}

// Load zerotier-go's public test vector from the pinned, offline dependency.
// This avoids generating a real device identity or copying a private key here.
func zeroTierFixtureIdentity(t *testing.T) ZT.Identity {
	t.Helper()
	cmd := exec.Command("go", "list", "-mod=readonly", "-find", "-f={{.Dir}}", "github.com/metacubex/zerotier-go")
	cmd.Env = append(os.Environ(), "GOPROXY=off", "GOSUMDB=off")
	location, err := cmd.Output()
	if err != nil {
		t.Fatal("offline ZeroTier test dependency missing", err)
	}
	data, err := os.ReadFile(filepath.Join(strings.TrimSpace(string(location)), "identity_test.go"))
	if err != nil {
		t.Fatal(err)
	}
	_, value, found := strings.Cut(string(data), "const knownGoodIdentity = \"")
	value, _, closed := strings.Cut(value, "\"")
	if !found || !closed {
		t.Fatal("upstream fixture missing")
	}
	identity, err := ZT.ParseIdentity(value)
	if err != nil || !identity.HasPrivate() || identity.Validate() != nil {
		t.Fatal("invalid upstream fixture")
	}
	return identity
}

type denyZeroTierDialer struct {
	udp        atomic.Int32
	unexpected atomic.Int32
}

func (d *denyZeroTierDialer) DialContext(_ context.Context, network, _ string) (net.Conn, error) {
	if network == "udp" {
		d.udp.Add(1)
	} else {
		d.unexpected.Add(1)
	}
	return nil, net.ErrClosed
}
func (d *denyZeroTierDialer) ListenPacket(context.Context, string, string, netip.AddrPort) (net.PacketConn, error) {
	d.unexpected.Add(1)
	return nil, net.ErrClosed
}

func TestManagedZeroTierIsolatedRestart(t *testing.T) {
	home := zeroTierTestHome(t)
	identity := zeroTierFixtureIdentity(t)
	key := bytes.Repeat([]byte{0x42}, 32)
	block, err := aes.NewCipher(key)
	if err != nil {
		t.Fatal(err)
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		t.Fatal(err)
	}
	lease, err := mesh.AcquireIdentity(home, zeroTierFixtureID)
	if err != nil {
		t.Fatal(err)
	}
	file := filepath.Join(lease.Path, zeroTierIdentityFile)
	if err := saveZeroTierIdentity(file, gcm, []byte("fluxora/zerotier/v1/"+zeroTierFixtureID), identity); err != nil {
		t.Fatal(err)
	}
	sealed, err := os.ReadFile(file)
	if err != nil || bytes.Contains(sealed, identity.AppendBinary(nil, true)) || bytes.Contains(sealed, key) {
		t.Fatal("plaintext identity persisted")
	}
	credential := base64.StdEncoding.EncodeToString(key)
	if _, err := managedZeroTierIdentity(lease.Path, zeroTierFixtureRef, credential); !errors.Is(err, errZeroTierIdentity) {
		t.Fatal("moved identity accepted")
	}
	if _, err := managedZeroTierIdentity(lease.Path, zeroTierFixtureID, base64.StdEncoding.EncodeToString(make([]byte, 32))); !errors.Is(err, errZeroTierIdentity) {
		t.Fatal("wrong protection key accepted")
	}
	if err := lease.Close(); err != nil {
		t.Fatal(err)
	}

	deny := new(denyZeroTierDialer)
	opt := zeroTierFixture()
	opt.DialerProxy = "fixed"
	p, err := NewManagedZeroTier(opt)
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	create := m.createWithCredential
	m.createWithCredential = func(path, credential string) (ProxyAdapter, error) {
		p, err := create(path, credential)
		if err != nil {
			return nil, err
		}
		z := p.(*ZeroTier)
		config, err := z.wireTransportConfig()
		if err != nil || config.SharedUDP || config.TCPFallbackMode != ZTTransport.TCPFallbackDisabled || config.Dialer == nil || z.option.DialerProxy != "fixed" {
			t.Fatal("incorrect fixed front")
		}
		z.dialer = deny
		return z, nil
	}
	ctx, cancel := context.WithTimeout(mesh.WithCredential(context.Background(), credential), 60*time.Second)
	defer cancel()
	cycles := 3
	if os.Getenv("FLUXORA_ZEROTIER_STRESS") == "1" {
		cycles = 20
	}
	before := runtime.NumGoroutine()
	for cycle := 0; cycle < cycles; cycle++ {
		if err := m.SetMeshRunning(ctx, true); err != nil {
			t.Fatal(err)
		}
		started := time.Now()
		calls := deny.udp.Load()
		status, err := m.MeshCommand(ctx, "start")
		if err != nil || !status.RuntimeReady || status.State != "connecting" || status.Name != identity.Address().String() {
			t.Fatal("unexpected isolated join", err)
		}
		startUs := time.Since(started).Microseconds()
		adapter, generation, err := m.runtime()
		if err != nil || generation != status.Generation {
			t.Fatal("runtime generation mismatch")
		}
		z := adapter.(*ZeroTier)
		z.stateMu.RLock()
		node := z.runtime.node
		z.stateMu.RUnlock()
		if _, ok := node.Network(z.networkID); !ok {
			t.Fatal("join did not register local network")
		}
		if _, err := mesh.AcquireIdentity(home, zeroTierFixtureID); err == nil {
			t.Fatal("second instance acquired the identity")
		}
		if next, err := m.MeshCommand(ctx, "start"); err != nil || next.Generation != generation {
			t.Fatal("duplicate start rebuilt runtime")
		}
		deadline := time.Now().Add(2 * time.Second)
		for deny.udp.Load() == calls && time.Now().Before(deadline) {
			time.Sleep(time.Millisecond)
		}
		if deny.udp.Load() == calls || deny.unexpected.Load() != 0 {
			t.Fatal("UDP front not exercised or fallback attempted")
		}
		var wg sync.WaitGroup
		for i := 0; i < 6; i++ {
			wg.Add(1)
			go func() { defer wg.Done(); _, _ = m.MeshCommand(ctx, "status") }()
		}
		started = time.Now()
		if err := m.SetMeshRunning(ctx, false); err != nil {
			t.Fatal(err)
		}
		stopUs := time.Since(started).Microseconds()
		wg.Wait()
		if _, ok := node.Network(z.networkID); ok {
			t.Fatal("network was not left")
		}
		calls = deny.udp.Load()
		time.Sleep(25 * time.Millisecond)
		if deny.udp.Load() != calls || deny.unexpected.Load() != 0 {
			t.Fatal("traffic continued after stop")
		}
		t.Logf("ISOLATED cycle=%d start_us=%d stop_us=%d goroutines=%d blocked=%d", cycle, startUs, stopUs, runtime.NumGoroutine(), calls)
	}
	runtime.GC()
	after := runtime.NumGoroutine()
	if after > before+2 {
		t.Fatalf("goroutines before=%d after=%d", before, after)
	}
	if final, err := os.ReadFile(file); err != nil || !bytes.Equal(final, sealed) {
		t.Fatal("identity overwritten")
	}
	if files, err := os.ReadDir(lease.Path); err != nil || len(files) != 1 {
		t.Fatal("unexpected state files")
	}
	t.Logf("ISOLATED completed=%d goroutines_before=%d after=%d", cycles, before, after)
}

func TestManagedZeroTierCancelIdentityLoad(t *testing.T) {
	zeroTierTestHome(t)
	opts := zeroTierFixture()
	opts.DialerProxy = "test"
	p, err := NewManagedZeroTier(opts)
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	entered, release := make(chan struct{}), make(chan struct{})
	deny := new(denyZeroTierDialer)
	var z *ZeroTier
	m.createWithCredential = func(path, _ string) (ProxyAdapter, error) {
		opts.StateDir = path
		z, err = newZeroTier(opts, func() (ZT.Identity, error) {
			close(entered)
			<-release
			return ZT.Identity{}, errZeroTierIdentity
		})
		if err == nil {
			z.dialer = deny
		}
		return z, err
	}
	ctx, cancel := context.WithTimeout(context.Background(), 4*time.Second)
	defer cancel()
	if err := m.SetMeshRunning(ctx, true); err != nil {
		t.Fatal(err)
	}
	started := make(chan error, 1)
	go func() { _, err := m.MeshCommand(ctx, "start"); started <- err }()
	select {
	case <-entered:
	case <-ctx.Done():
		t.Fatal("identity loader not reached")
	}
	stopped := make(chan error, 1)
	go func() { stopped <- m.SetMeshRunning(ctx, false) }()
	select {
	case <-z.ctx.Done():
	case <-ctx.Done():
		close(release)
		t.Fatal("cancellation blocked on identity creation")
	}
	close(release)
	if err := <-stopped; err != nil {
		t.Fatal(err)
	}
	if err := <-started; err == nil {
		t.Fatal("interrupted start reported success")
	}
	if deny.udp.Load()+deny.unexpected.Load() != 0 {
		t.Fatal("cancelled identity opened transport")
	}
}
